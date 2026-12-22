# PCP Dashboard — MetalPrime Componentes Industriais (template)

**Production Planning and Control** dashboard for a fictional factory of
components (bearings, shafts and gears), in Jundiaí/SP: production orders,
cycle times (setup, per part), OEE by line, and materials stock and purchases suggested
by MRP. **The company, parts, orders and stock are fictional** (portfolio demonstration template).
Data reference date: **December 2026**.

## Files in this package
| File | What it is |
|---|---|
| `base.xlsx` | Excel database (one sheet per table) |
| `consultas.sql` | Table creation + commented SQL queries for the KPIs |
| `pipeline.py` | Python script (pandas) that reads the database and calculates the indicators |
| `medidas_dax.txt` | Equivalent DAX measures, ready to paste into Power BI |
| `README.md` | This file |

## Database tables
- **ordens_producao** — PO, part, line, quantities, dates and status.
- **tempos_producao** — standard × actual cycle, setup and average batch per part.
- **materiais** — current stock, minimum stock and consumption/day.
- **ordens_compra_sugeridas** — MRP suggestions with supplier, lead time and cost.
- **oee_linhas** — OEE (%) by production line.
- **producao_semanal** — planned × actual for the last 6 weeks.
- **etapas_processo** — time per step for the highest-volume part.
- **motivos_parada** — Pareto of stoppages (hours in the month).

## How to run the Python script
```bash
pip install pandas openpyxl
python pipeline.py
```

## How to build the .pbix in Power BI Desktop
1. **Get data → Excel** → `base.xlsx`, ticking all sheets.
2. Create the calculated columns and measures in `medidas_dax.txt`.
3. Visuals: cards (critical items, stock value, open orders, average
   coverage), production order table ordered by stock-out date, coverage bars per
   item, monthly purchase columns and ABC donut of stock value.
4. Save as `pcp-metalprime.pbix`.

## Suggested portfolio line
> "Production planning and control (PCP) dashboard (demonstration template): production orders, cycle time and OEE, with MRP-suggested purchases — Excel database, SQL queries, Python script (pandas) and Power BI-style visualisation with DAX measures."
