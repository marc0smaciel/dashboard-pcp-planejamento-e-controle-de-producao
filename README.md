# Dashboard PCP — MetalPrime Componentes Industriais (modelo)

Painel de **Planejamento e Controle de Produção** de uma fábrica fictícia de
componentes (rolamentos, eixos e engrenagens), em Jundiaí/SP: ordens de produção,
tempos de ciclo e setup, OEE por linha, estoque de materiais e compras sugeridas
pelo MRP. **Empresa, peças, ordens e estoques são fictícios** (modelo demonstrativo).
Data de referência dos dados: **dezembro/2026**.

## Arquivos deste pacote
| Arquivo | O que é |
|---|---|
| `base.xlsx` | Base de dados em Excel (uma aba por tabela) |
| `consultas.sql` | Criação das tabelas + consultas SQL dos KPIs, comentadas |
| `pipeline.py` | Script Python (pandas) que lê a base e calcula os indicadores |
| `medidas_dax.txt` | Medidas DAX equivalentes, prontas para colar no Power BI |
| `README.md` | Este arquivo |

## Tabelas da base
- **ordens_producao** — OP, peça, linha, quantidades, datas e status.
- **tempos_producao** — ciclo padrão × real, setup e lote médio por peça.
- **materiais** — estoque atual, estoque mínimo e consumo/dia.
- **ordens_compra_sugeridas** — sugestões do MRP com fornecedor, lead time e custo.
- **oee_linhas** — OEE (%) por linha de produção.
- **producao_semanal** — planejado × realizado das últimas 6 semanas.
- **etapas_processo** — tempo por etapa da peça de maior volume.
- **motivos_parada** — Pareto de paradas (horas no mês).

## Como rodar o Python
```bash
pip install pandas openpyxl
python pipeline.py
```

## Como montar o .pbix no Power BI Desktop
1. **Obter dados → Excel** → `base.xlsx`, marcando todas as abas.
2. Crie a coluna de cobertura no Power Query ou com as medidas de `medidas_dax.txt`.
3. Visuais: cartões (OPs ativas/atrasadas, OEE, aderência), barras planejado × realizado,
   tabela de OPs com avanço, tabela de materiais com cobertura e data de ruptura.
4. Salve como `pcp-metalprime.pbix`.

## Frase de portfólio sugerida
> "Dashboard de PCP para indústria (modelo demonstrativo): ordens de produção, tempos
> de ciclo, OEE e MRP — base em Excel, consultas SQL, script Python (pandas) e
> visualização em estilo Power BI com medidas DAX."
