# -*- coding: utf-8 -*-
"""
Pipeline de dados — Dashboard PCP MetalPrime (fábrica fictícia)
---------------------------------------------------------------
Lê a base (base.xlsx) e calcula os indicadores do painel de PCP:
avanço das ordens de produção, aderência ao plano, cobertura dos
materiais (em quantos dias cada estoque acaba) e o custo das
compras sugeridas pelo MRP.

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

# Avanço físico de cada OP (%)
ops["avanco_pct"] = (100 * ops["qtd_produzida"] / ops["qtd_total"]).round(1)

# Aderência ao plano: total realizado / total planejado
aderencia = 100 * semanal["realizado"].sum() / semanal["planejado"].sum()

# Cobertura de cada material: quantos dias o estoque dura
materiais["dias_cobertura"] = (materiais["estoque_atual"] / materiais["consumo_por_dia"]).astype(int)
materiais["estoque_acaba_em"] = materiais["dias_cobertura"].apply(lambda d: REF + timedelta(days=int(d)))
materiais["situacao"] = materiais.apply(
    lambda l: "Comprar agora" if l["estoque_atual"] < l["estoque_minimo"] else "OK", axis=1)

print("=== KPIs PCP MetalPrime — Dez/2026 (dados fictícios) ===")
print(f"OPs ativas        : {(ops['status'].isin(['Em andamento', 'Em risco'])).sum()}")
print(f"OPs atrasadas     : {(ops['status'] == 'Atrasada').sum()}")
print(f"Aderência ao plano: {aderencia:.1f}%".replace(".", ","))
print(f"Custo das compras sugeridas: R$ {compras['custo_estimado_brl'].sum():,.2f}".replace(",", "X").replace(".", ",").replace("X", "."))
print()
print("Materiais que precisam de compra agora:")
criticos = materiais[materiais["situacao"] == "Comprar agora"].sort_values("dias_cobertura")
for _, l in criticos.iterrows():
    print(f"  - {l['material']}: cobertura de {l['dias_cobertura']} dias, "
          f"acaba em {l['estoque_acaba_em'].strftime('%d/%m/%Y')}")
