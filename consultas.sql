-- ============================================================
-- Base PCP MetalPrime (fábrica fictícia) — criação das tabelas
-- e consultas dos KPIs do painel.
-- Data de referência dos dados: 17/12/2026.
-- Regras de coerência aplicadas (ver README):
--  * comprar_ate (MRP) = data de fim do estoque - lead time.
--  * alerta = 'Ruptura prevista' quando, comprando na data de
--    referência, a entrega cai depois do fim do estoque.
--  * Status 'Atrasada' = avanço físico mais de 10 p.p. abaixo
--    do % do prazo já decorrido (não exige vencimento passado).
--  * Status 'Em risco' = sinalização manual do PCP,
--    independente do ritmo da OP.
-- ============================================================

DROP TABLE IF EXISTS ordens_producao;
CREATE TABLE ordens_producao (
    op TEXT,
    peca TEXT,
    linha TEXT,
    qtd_total INTEGER,
    qtd_produzida INTEGER,
    data_inicio TEXT,
    data_prevista TEXT,
    status TEXT
);
INSERT INTO ordens_producao (op, peca, linha, qtd_total, qtd_produzida, data_inicio, data_prevista, status) VALUES ('OP-2481', 'Rolamento 6204-2RS', 'Usinagem CNC', 12000, 8748, '2026-12-08', '2026-12-19', 'Em andamento');
INSERT INTO ordens_producao (op, peca, linha, qtd_total, qtd_produzida, data_inicio, data_prevista, status) VALUES ('OP-2482', 'Eixo de transmissão Ø40', 'Usinagem CNC', 3500, 3500, '2026-12-05', '2026-12-16', 'Concluída');
INSERT INTO ordens_producao (op, peca, linha, qtd_total, qtd_produzida, data_inicio, data_prevista, status) VALUES ('OP-2485', 'Engrenagem helicoidal M3', 'Tratamento Térmico', 5200, 2912, '2026-12-10', '2026-12-22', 'Em andamento');
INSERT INTO ordens_producao (op, peca, linha, qtd_total, qtd_produzida, data_inicio, data_prevista, status) VALUES ('OP-2487', 'Rolamento 6308-ZZ', 'Montagem e Acabamento', 8000, 2240, '2026-12-12', '2026-12-23', 'Atrasada');
INSERT INTO ordens_producao (op, peca, linha, qtd_total, qtd_produzida, data_inicio, data_prevista, status) VALUES ('OP-2490', 'Anel interno 7205', 'Tratamento Térmico', 6400, 5120, '2026-12-09', '2026-12-18', 'Em andamento');
INSERT INTO ordens_producao (op, peca, linha, qtd_total, qtd_produzida, data_inicio, data_prevista, status) VALUES ('OP-2493', 'Pinhão cônico 18 dentes', 'Usinagem CNC', 2100, 420, '2026-12-15', '2026-12-29', 'Em andamento');
INSERT INTO ordens_producao (op, peca, linha, qtd_total, qtd_produzida, data_inicio, data_prevista, status) VALUES ('OP-2495', 'Conjunto montado GBX-90', 'Montagem e Acabamento', 950, 190, '2026-12-15', '2026-12-30', 'Em risco');

DROP TABLE IF EXISTS tempos_producao;
CREATE TABLE tempos_producao (
    codigo TEXT,
    peca TEXT,
    linha TEXT,
    ciclo_padrao_min REAL,
    ciclo_real_min REAL,
    setup_min INTEGER,
    lote_medio INTEGER
);
INSERT INTO tempos_producao (codigo, peca, linha, ciclo_padrao_min, ciclo_real_min, setup_min, lote_medio) VALUES ('RL-6204', 'Rolamento 6204-2RS', 'Usinagem CNC', 2.4, 2.55, 38, 2000);
INSERT INTO tempos_producao (codigo, peca, linha, ciclo_padrao_min, ciclo_real_min, setup_min, lote_medio) VALUES ('EX-040', 'Eixo de transmissão Ø40', 'Usinagem CNC', 6.8, 6.45, 55, 500);
INSERT INTO tempos_producao (codigo, peca, linha, ciclo_padrao_min, ciclo_real_min, setup_min, lote_medio) VALUES ('EN-M3', 'Engrenagem helicoidal M3', 'Tratamento Térmico', 4.2, 5.1, 72, 800);
INSERT INTO tempos_producao (codigo, peca, linha, ciclo_padrao_min, ciclo_real_min, setup_min, lote_medio) VALUES ('RL-6308', 'Rolamento 6308-ZZ', 'Montagem e Acabamento', 3.1, 3.85, 44, 1200);
INSERT INTO tempos_producao (codigo, peca, linha, ciclo_padrao_min, ciclo_real_min, setup_min, lote_medio) VALUES ('AN-7205', 'Anel interno 7205', 'Tratamento Térmico', 1.9, 1.95, 30, 1500);
INSERT INTO tempos_producao (codigo, peca, linha, ciclo_padrao_min, ciclo_real_min, setup_min, lote_medio) VALUES ('PN-18', 'Pinhão cônico 18 dentes', 'Usinagem CNC', 8.6, 8.2, 64, 300);
INSERT INTO tempos_producao (codigo, peca, linha, ciclo_padrao_min, ciclo_real_min, setup_min, lote_medio) VALUES ('CJ-GBX90', 'Conjunto montado GBX-90', 'Montagem e Acabamento', 14.5, 16.9, 95, 150);

DROP TABLE IF EXISTS materiais;
CREATE TABLE materiais (
    material TEXT,
    unidade TEXT,
    estoque_atual INTEGER,
    estoque_minimo INTEGER,
    consumo_por_dia REAL
);
INSERT INTO materiais (material, unidade, estoque_atual, estoque_minimo, consumo_por_dia) VALUES ('Aço SAE 52100 (barra Ø50)', 'kg', 4200, 6000, 385);
INSERT INTO materiais (material, unidade, estoque_atual, estoque_minimo, consumo_por_dia) VALUES ('Aço SAE 8620 (barra Ø80)', 'kg', 9150, 5000, 290);
INSERT INTO materiais (material, unidade, estoque_atual, estoque_minimo, consumo_por_dia) VALUES ('Esferas de aço G20 (milheiro)', 'mil', 64, 80, 7);
INSERT INTO materiais (material, unidade, estoque_atual, estoque_minimo, consumo_por_dia) VALUES ('Gaiola de poliamida 6204', 'pç', 18500, 12000, 940);
INSERT INTO materiais (material, unidade, estoque_atual, estoque_minimo, consumo_por_dia) VALUES ('Retentor NBR 40×62×7', 'pç', 3900, 6000, 410);
INSERT INTO materiais (material, unidade, estoque_atual, estoque_minimo, consumo_por_dia) VALUES ('Óleo de corte sintético', 'L', 1150, 800, 46);
INSERT INTO materiais (material, unidade, estoque_atual, estoque_minimo, consumo_por_dia) VALUES ('Graxa SKF LGMT 2 (balde 18 kg)', 'un', 22, 15, 1.1);
INSERT INTO materiais (material, unidade, estoque_atual, estoque_minimo, consumo_por_dia) VALUES ('Embalagem caixa 6204 (kit c/ 10)', 'kit', 860, 1000, 96);
INSERT INTO materiais (material, unidade, estoque_atual, estoque_minimo, consumo_por_dia) VALUES ('Pastilha de corte CNMG 120408', 'pç', 340, 250, 18);
INSERT INTO materiais (material, unidade, estoque_atual, estoque_minimo, consumo_por_dia) VALUES ('Gás nitrogênio (cilindro 10 m³)', 'cil', 9, 12, 0.8);

DROP TABLE IF EXISTS ordens_compra_sugeridas;
CREATE TABLE ordens_compra_sugeridas (
    material TEXT,
    qtd_sugerida INTEGER,
    unidade TEXT,
    fornecedor TEXT,
    lead_time_dias INTEGER,
    comprar_ate TEXT,
    custo_estimado_brl INTEGER,
    prioridade TEXT,
    alerta TEXT
);
-- comprar_ate = fim do estoque (17/12/2026 + cobertura) - lead time:
--   Aço 52100: acaba 27/12, lead 12 -> 15/12 (vencida; comprando em 17/12
--              a entrega cai em 29/12 -> RUPTURA PREVISTA)
--   Esferas:   acaba 26/12, lead 18 -> 08/12 (vencida; entrega em 04/01
--              -> RUPTURA PREVISTA)
--   Retentor:  acaba 26/12, lead  9 -> 17/12 (comprar hoje; entrega 26/12)
--   Embalagem: acaba 25/12, lead  7 -> 18/12 (estoque que acaba primeiro)
--   Nitrogênio: acaba 28/12, lead 3 -> 25/12 (único com folga confortável)
-- Prioridade: Alta = data-limite vencida ou em até 1 dia da referência;
--             Média = 2 a 5 dias; Baixa = mais de 5 dias.
INSERT INTO ordens_compra_sugeridas (material, qtd_sugerida, unidade, fornecedor, lead_time_dias, comprar_ate, custo_estimado_brl, prioridade, alerta) VALUES ('Aço SAE 52100 (barra Ø50)', 6000, 'kg', 'Gerdau Aços Especiais', 12, '2026-12-15', 68400, 'Alta', 'Ruptura prevista');
INSERT INTO ordens_compra_sugeridas (material, qtd_sugerida, unidade, fornecedor, lead_time_dias, comprar_ate, custo_estimado_brl, prioridade, alerta) VALUES ('Esferas de aço G20 (milheiro)', 120, 'mil', 'Schaeffler Brasil', 18, '2026-12-08', 31200, 'Alta', 'Ruptura prevista');
INSERT INTO ordens_compra_sugeridas (material, qtd_sugerida, unidade, fornecedor, lead_time_dias, comprar_ate, custo_estimado_brl, prioridade, alerta) VALUES ('Retentor NBR 40×62×7', 8000, 'pç', 'Sabó Ind. e Comércio', 9, '2026-12-17', 14800, 'Alta', 'Sem alerta');
INSERT INTO ordens_compra_sugeridas (material, qtd_sugerida, unidade, fornecedor, lead_time_dias, comprar_ate, custo_estimado_brl, prioridade, alerta) VALUES ('Embalagem caixa 6204 (kit c/ 10)', 1500, 'kit', 'Klabin Embalagens', 7, '2026-12-18', 6900, 'Alta', 'Sem alerta');
INSERT INTO ordens_compra_sugeridas (material, qtd_sugerida, unidade, fornecedor, lead_time_dias, comprar_ate, custo_estimado_brl, prioridade, alerta) VALUES ('Gás nitrogênio (cilindro 10 m³)', 15, 'cil', 'White Martins', 3, '2026-12-25', 4200, 'Baixa', 'Sem alerta');

DROP TABLE IF EXISTS oee_linhas;
CREATE TABLE oee_linhas (
    linha TEXT,
    oee_pct INTEGER
);
INSERT INTO oee_linhas (linha, oee_pct) VALUES ('Usinagem CNC', 82);
INSERT INTO oee_linhas (linha, oee_pct) VALUES ('Tratamento Térmico', 74);
INSERT INTO oee_linhas (linha, oee_pct) VALUES ('Montagem e Acabamento', 78);
INSERT INTO oee_linhas (linha, oee_pct) VALUES ('Fábrica (geral)', 79);

DROP TABLE IF EXISTS producao_semanal;
CREATE TABLE producao_semanal (
    semana TEXT,
    planejado INTEGER,
    realizado INTEGER
);
INSERT INTO producao_semanal (semana, planejado, realizado) VALUES ('Sem 1', 8200, 7950);
INSERT INTO producao_semanal (semana, planejado, realizado) VALUES ('Sem 2', 8450, 8310);
INSERT INTO producao_semanal (semana, planejado, realizado) VALUES ('Sem 3', 8600, 8120);
INSERT INTO producao_semanal (semana, planejado, realizado) VALUES ('Sem 4', 8500, 8660);
INSERT INTO producao_semanal (semana, planejado, realizado) VALUES ('Sem 5', 8700, 8490);
-- Sem 6 é a semana corrente, parcial até a data de referência (17/12/2026);
-- por isso planejado/realizado são menores que os das semanas completas.
INSERT INTO producao_semanal (semana, planejado, realizado) VALUES ('Sem 6 (parcial)', 6120, 5980);

DROP TABLE IF EXISTS etapas_processo;
CREATE TABLE etapas_processo (
    etapa TEXT,
    tempo_min_por_peca REAL,
    peca TEXT
);
INSERT INTO etapas_processo (etapa, tempo_min_por_peca, peca) VALUES ('Torneamento', 0.85, 'Rolamento 6204-2RS');
INSERT INTO etapas_processo (etapa, tempo_min_por_peca, peca) VALUES ('Retífica', 0.62, 'Rolamento 6204-2RS');
INSERT INTO etapas_processo (etapa, tempo_min_por_peca, peca) VALUES ('Trat. térmico', 0.48, 'Rolamento 6204-2RS');
INSERT INTO etapas_processo (etapa, tempo_min_por_peca, peca) VALUES ('Montagem', 0.35, 'Rolamento 6204-2RS');
INSERT INTO etapas_processo (etapa, tempo_min_por_peca, peca) VALUES ('Inspeção', 0.25, 'Rolamento 6204-2RS');

DROP TABLE IF EXISTS motivos_parada;
CREATE TABLE motivos_parada (
    motivo TEXT,
    horas_no_mes INTEGER
);
INSERT INTO motivos_parada (motivo, horas_no_mes) VALUES ('Setup / troca de ferramenta', 96);
INSERT INTO motivos_parada (motivo, horas_no_mes) VALUES ('Manutenção corretiva', 61);
INSERT INTO motivos_parada (motivo, horas_no_mes) VALUES ('Falta de material', 34);
INSERT INTO motivos_parada (motivo, horas_no_mes) VALUES ('Aguardando inspeção', 22);
INSERT INTO motivos_parada (motivo, horas_no_mes) VALUES ('Falta de operador', 14);


-- ============================================================
-- CONSULTAS DOS KPIs DO PAINEL (MetalPrime — PCP)
-- Data de referência dos dados: 17/12/2026.
-- ============================================================

-- KPI 1: OPs ativas e atrasadas
SELECT COUNT(*) AS ops_ativas
FROM ordens_producao
WHERE status IN ('Em andamento', 'Em risco');

SELECT COUNT(*) AS ops_atrasadas
FROM ordens_producao
WHERE status = 'Atrasada';

-- KPI 2: Aderência ao plano de produção (realizado / planejado, em %)
SELECT ROUND(100.0 * SUM(realizado) / SUM(planejado), 1) AS aderencia_pct
FROM producao_semanal;

-- KPI 3: Avanço físico de cada ordem de produção (%)
-- Regra do status 'Atrasada': avanço mais de 10 p.p. abaixo do
-- % do prazo decorrido. Ex.: OP-2487 tem 28,0% de avanço com
-- 45% do prazo decorrido (05 de 11 dias entre 12/12 e 23/12)
-- -> 17,5 p.p. abaixo do ritmo, mesmo com o vencimento ainda
-- no futuro. Desvios de até 10 p.p. seguem 'Em andamento'.
-- 'Em risco' é sinalização manual do PCP, independente do ritmo.
SELECT op, peca,
       ROUND(100.0 * qtd_produzida / qtd_total, 1) AS avanco_pct,
       status
FROM ordens_producao
ORDER BY avanco_pct;

-- KPI 4: OEE por linha (meta: 85%) e OEE geral da fábrica
-- O OEE geral é o valor da linha 'Fábrica (geral)' (79%), NÃO a média
-- das linhas: a média incluindo essa linha daria 78,25%.
SELECT linha, oee_pct
FROM oee_linhas
ORDER BY oee_pct DESC;

SELECT oee_pct AS oee_geral
FROM oee_linhas
WHERE linha = 'Fábrica (geral)';

-- KPI 5: Materiais abaixo do estoque mínimo -> lista "Comprar agora"
SELECT material, estoque_atual, estoque_minimo, consumo_por_dia
FROM materiais
WHERE estoque_atual < estoque_minimo;

-- KPI 6: Dias de cobertura e data estimada de fim do estoque
-- Cobertura = estoque atual / consumo médio por dia.
-- A data soma a cobertura à data de referência (17/12/2026).
SELECT material,
       CAST(estoque_atual / consumo_por_dia AS INTEGER) AS dias_cobertura,
       date('2026-12-17', '+' || CAST(estoque_atual / consumo_por_dia AS INTEGER) || ' days') AS estoque_acaba_em
FROM materiais
ORDER BY dias_cobertura;

-- KPI 7: Custo total das ordens de compra sugeridas pelo MRP -> R$ 125.500
SELECT SUM(custo_estimado_brl) AS custo_total_compras
FROM ordens_compra_sugeridas;

-- KPI 8: Sugestões do MRP com data-limite de compra e alerta de ruptura
-- comprar_ate = fim do estoque - lead time (ver criação da tabela).
SELECT material, fornecedor, lead_time_dias, comprar_ate, prioridade, alerta
FROM ordens_compra_sugeridas
ORDER BY comprar_ate;

-- Desvio de ciclo: peças com ciclo real mais de 5% acima do padrão
-- (mede desvio de tempo de ciclo, não gargalo de capacidade)
SELECT codigo, peca,
       ROUND(100.0 * (ciclo_real_min - ciclo_padrao_min) / ciclo_padrao_min, 1) AS desvio_pct,
       setup_min
FROM tempos_producao
WHERE ciclo_real_min > ciclo_padrao_min * 1.05
ORDER BY desvio_pct DESC;

-- Pareto de motivos de parada (horas no mês)
SELECT motivo, horas_no_mes
FROM motivos_parada
ORDER BY horas_no_mes DESC;
