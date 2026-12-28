# Dashboard PCP — MetalPrime Componentes Industriais (modelo)

Painel de **Planejamento e Controle de Produção** de uma fábrica fictícia de
componentes (rolamentos, eixos e engrenagens), em Jundiaí/SP: ordens de produção,
tempos de ciclo e setup, OEE por linha, estoque de materiais e compras sugeridas
pelo MRP. **Empresa, peças, ordens e estoques são fictícios** (modelo demonstrativo).
Data de referência dos dados: **17/12/2026**.

> **Aviso sobre os fornecedores:** os nomes de fornecedores citados na base
> (Gerdau, Schaeffler, Sabó, Klabin, White Martins e a marca SKF num material)
> são **marcas reais usadas apenas como referência ilustrativa**. Quantidades,
> preços, lead times e sugestões de compra são **simulados** — não há nenhuma
> relação comercial real entre a MetalPrime (empresa fictícia) e essas marcas.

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
- **ordens_compra_sugeridas** — sugestões do MRP com fornecedor, lead time,
  data-limite de compra (`comprar_ate`), custo, prioridade e alerta.
- **oee_linhas** — OEE (%) por linha de produção + linha consolidada
  "Fábrica (geral)".
- **producao_semanal** — planejado × realizado das últimas 6 semanas
  (a **Sem 6 é parcial**, até 17/12/2026 — por isso seus valores são menores).
- **etapas_processo** — tempo por etapa da peça de maior volume.
- **motivos_parada** — Pareto de paradas (horas no mês).

## Regras de cálculo (coerência do painel)
- **Cobertura** = estoque atual ÷ consumo por dia (dias inteiros). A data de
  fim do estoque é 17/12/2026 + cobertura.
- **MRP — `comprar_ate`** = data de fim do estoque − lead time do fornecedor.
  Comprar depois dessa data significa chegar após a ruptura.
- **Alerta "Ruptura prevista"**: quando a data-limite já passou e, mesmo
  comprando em 17/12/2026, a entrega cai depois do fim do estoque. É o caso do
  **Aço SAE 52100** (limite 15/12; entrega cairia em 29/12, estoque acaba
  27/12) e das **Esferas de aço G20** (limite 08/12; entrega em 04/01, estoque
  acaba 26/12). Nos demais itens a compra dentro do prazo evita a ruptura —
  o **Nitrogênio** é o único com folga confortável (limite 25/12; a
  Embalagem, por exemplo, tem só 1 dia de folga).
- **Prioridade da compra**: Alta = data-limite vencida ou em até 1 dia da data
  de referência; Média = 2 a 5 dias; Baixa = mais de 5 dias. Por essa regra, a
  **Embalagem** (estoque que acaba primeiro, em 25/12, limite 18/12) e o
  **Retentor** (limite no próprio dia 17/12) são prioridade Alta.
- **Status "Atrasada"** = avanço físico mais de 10 p.p. abaixo do
  percentual do prazo já decorrido — não exige vencimento passado. Ex.: a
  **OP-2487** tem 28,0% de avanço com 45% do prazo decorrido (5 de 11 dias,
  de 12/12 a 23/12), ou seja, 17,5 p.p. abaixo do ritmo: está atrasada.
  Desvios menores (até 10 p.p.) seguem como "Em andamento" — é o caso das
  OP-2481 e OP-2490 (−8,9 p.p.) e da OP-2485 (−2,3 p.p.).
- **Status "Em risco"** = sinalização manual do PCP, independente do
  ritmo — é o caso da **OP-2495**, marcada pelo planejamento por risco
  percebido na linha, mesmo com o avanço dentro do ritmo esperado.
- **OEE geral** = valor da linha "Fábrica (geral)" da tabela `oee_linhas`
  (**79%**), e não a média das linhas (a média incluindo a linha de total
  daria 78,25%; a média só das 3 linhas de produção é 78,0%).
- **Escopo da produção**: a `producao_semanal` conta peças acabadas
  liberadas; já o `qtd_produzida` das OPs é o apontamento da ordem,
  incluindo peças ainda em processo. São visões diferentes da produção —
  os totais das duas tabelas **não são comparáveis diretamente**.

## KPIs do painel (17/12/2026)
- OPs ativas: **5** · OPs atrasadas: **1** (OP-2487, pela regra dos 10 p.p. acima)
- Aderência ao plano: **97,8%** · OEE geral: **79%**
- Compras sugeridas pelo MRP: **R$ 125.500** · Materiais abaixo do mínimo: **5**

## Como rodar o Python
```bash
pip install pandas openpyxl
python pipeline.py
```

## Como montar o .pbix no Power BI Desktop
1. **Obter dados → Excel** → `base.xlsx`, marcando todas as abas.
2. Na tabela `materiais`, crie a cobertura em **Nova coluna** (coluna
   calculada `Dias Cobertura`, fórmula em `medidas_dax.txt`) — não é uma
   medida. As demais fórmulas do arquivo entram como medidas.
3. Visuais: cartões (OPs ativas/atrasadas, OEE, aderência), barras planejado × realizado,
   tabela de OPs com avanço, tabela de materiais com cobertura e data de ruptura.
4. Salve como `pcp-metalprime.pbix`.

## Frase de portfólio sugerida
> "Dashboard de PCP para indústria (modelo demonstrativo): ordens de produção, tempos
> de ciclo, OEE e MRP — base em Excel, consultas SQL, script Python (pandas) e
> visualização em estilo Power BI com medidas DAX."
