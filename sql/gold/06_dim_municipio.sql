-- =====================================================================
-- gold.dim_municipio
-- Uma linha por município brasileiro, com faixas prontas para filtrar.
--
-- quintil_renda: 1 (20% de menor renda) a 5 (20% de maior renda), pela renda
--   mediana per capita. Calculado por pontos de corte (percentis 20/40/60/80),
--   para que municípios com a MESMA renda fiquem sempre no MESMO quintil.
--   (Por isso os grupos podem ter tamanhos um pouco diferentes.)
-- porte: pela população estimada.
-- =====================================================================

CREATE OR REPLACE TABLE gold.dim_municipio AS
WITH cortes AS (
    SELECT quantile_cont(renda_mediana_per_capita, [0.2, 0.4, 0.6, 0.8]) AS p
    FROM silver.municipios
)
SELECT
    m.municipio_id,
    m.municipio,
    m.uf,
    m.regiao,
    m.municipio || ' - ' || m.uf                AS municipio_uf,    -- rótulo para gráficos
    m.populacao_estimada,
    m.renda_mediana_per_capita,
    m.renda_media_per_capita,

    CASE
        WHEN m.populacao_estimada < 20000    THEN '1. Pequeno (até 20 mil)'
        WHEN m.populacao_estimada < 100000   THEN '2. Médio (20-100 mil)'
        WHEN m.populacao_estimada < 500000   THEN '3. Grande (100-500 mil)'
        ELSE                                      '4. Metrópole (500 mil+)'
    END                                         AS porte,

    CASE
        WHEN m.renda_mediana_per_capita IS NULL THEN NULL
        WHEN m.renda_mediana_per_capita <= c.p[1] THEN 1
        WHEN m.renda_mediana_per_capita <= c.p[2] THEN 2
        WHEN m.renda_mediana_per_capita <= c.p[3] THEN 3
        WHEN m.renda_mediana_per_capita <= c.p[4] THEN 4
        ELSE 5
    END                                         AS quintil_renda
FROM silver.municipios m
CROSS JOIN cortes c;
