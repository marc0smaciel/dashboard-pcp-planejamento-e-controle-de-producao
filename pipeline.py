# -*- coding: utf-8 -*-
"""
Pipeline de dados — Dashboard PCP MetalPrime (fábrica fictícia)
---------------------------------------------------------------
Lê a base (base.xlsx) e calcula os indicadores do painel de PCP:
avanço das ordens de produção, aderência ao plano, OEE por linha
e geral, cobertura dos materiais (em quantos dias cada estoque
acaba) e as compras sugeridas pelo MRP com data-limite e alerta
de ruptura.

Regras do MRP (ver README):
  comprar_ate = data de fim do estoque - lead time do fornecedor;
  alerta 'Ruptura prevista' quando, comprando na data de
  referência, a entrega cai depois do fim do estoque.

Data de referência dos dados: 17/12/2026.
Como rodar:  python pipeline.py
Requer:      pandas e openpyxl  ->  pip install pandas openpyxl
"""
import pandas as pd
from datetime import date, timedelta

REF = date(2026, 12, 17)  # "hoje" no painel

ops = pd.read_excel("base.xlsx", sheet_name="ordens_producao")
materiais = pd.read_excel("base.xlsx", sheet_name="materiais")
semanal = pd.read_excel("base.xlsx", sheet_name="producao_semanal")
compras = pd.read_excel("base.xlsx", sheet_name="ordens_compra_sugeridas")
oee = pd.read_excel("base.xlsx", sheet_name="oee_linhas")

# Avanço físico de cada OP (%)
ops["avanco_pct"] = (100 * ops["qtd_produzida"] / ops["qtd_total"]).round(1)

# Aderência ao plano: total realizado / total planejado
aderencia = 100 * semanal["realizado"].sum() / semanal["planejado"].sum()

# OEE geral: valor consolidado da linha 'Fábrica (geral)' da base
# (não é a média das linhas — a média incluindo o total daria 78,25)
oee_geral = oee.loc[oee["linha"] == "Fábrica (geral)", "oee_pct"].iloc[0]

# Cobertura de cada material: quantos dias o estoque dura
materiais["dias_cobertura"] = (materiais["estoque_atual"] / materiais["consumo_por_dia"]).astype(int)
materiais["estoque_acaba_em"] = materiais["dias_cobertura"].apply(lambda d: REF + timedelta(days=int(d)))
materiais["situacao"] = materiais.apply(
    lambda l: "Comprar agora" if l["estoque_atual"] < l["estoque_minimo"] else "OK", axis=1)

# MRP calculado: comprar_ate e o alerta são DERIVADOS de estoque,
# consumo e lead time (a regra funcionando, não só lidos da base):
#   comprar_ate = fim do estoque - lead time do fornecedor
#   alerta = 'Ruptura prevista' quando, comprando na data de
#            referência, a entrega (REF + lead time) cai depois
#            do fim do estoque; senão, 'Sem alerta'.
_fim_estoque = materiais.set_index("material")["estoque_acaba_em"]
compras["estoque_acaba_em"] = compras["material"].map(_fim_estoque)
compras["comprar_ate_calc"] = compras.apply(
    lambda l: l["estoque_acaba_em"] - timedelta(days=int(l["lead_time_dias"])), axis=1)
compras["alerta_calc"] = compras.apply(
    lambda l: "Ruptura prevista"
    if REF + timedelta(days=int(l["lead_time_dias"])) > l["estoque_acaba_em"]
    else "Sem alerta", axis=1)

# Conferência: o cálculo tem que reproduzir os valores da base
assert (pd.to_datetime(compras["comprar_ate"]).dt.date == compras["comprar_ate_calc"]).all(), \
    "comprar_ate calculado diverge da base"
assert (compras["alerta"] == compras["alerta_calc"]).all(), \
    "alerta calculado diverge da base"

print("=== KPIs PCP MetalPrime — 17/12/2026 (dados fictícios) ===")
print(f"OPs ativas        : {(ops['status'].isin(['Em andamento', 'Em risco'])).sum()}")
print(f"OPs atrasadas     : {(ops['status'] == 'Atrasada').sum()}")
print(f"Aderência ao plano: {aderencia:.1f}%".replace(".", ","))
print(f"OEE geral         : {oee_geral}%")
print(f"Custo das compras sugeridas: R$ {compras['custo_estimado_brl'].sum():,.2f}".replace(",", "X").replace(".", ",").replace("X", "."))
print()
print("Avanço das ordens de produção:")
for _, l in ops.sort_values("avanco_pct").iterrows():
    print(f"  - {l['op']} ({l['peca']}): {l['avanco_pct']:.1f}%".replace(".", ",") +
          f" — {l['status']}")
print()
print("OEE por linha:")
for _, l in oee.iterrows():
    print(f"  - {l['linha']}: {l['oee_pct']}%")
print()
print("Materiais que precisam de compra agora:")
criticos = materiais[materiais["situacao"] == "Comprar agora"].sort_values("dias_cobertura")
for _, l in criticos.iterrows():
    print(f"  - {l['material']}: cobertura de {l['dias_cobertura']} dias, "
          f"acaba em {l['estoque_acaba_em'].strftime('%d/%m/%Y')}")
print()
print("Compras sugeridas pelo MRP (comprar_ate = fim do estoque - lead time):")
for _, l in compras.sort_values("comprar_ate_calc").iterrows():
    print(f"  - {l['material']}: comprar até {l['comprar_ate_calc'].strftime('%d/%m/%Y')} "
          f"({l['fornecedor']}, lead time {l['lead_time_dias']} dias) "
          f"— prioridade {l['prioridade']}, {l['alerta_calc']}")
