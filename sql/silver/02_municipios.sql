-- =====================================================================
-- silver.municipios
-- Uma linha por município brasileiro (fonte: IBGE).
--
-- Na bronze o IBGE vem "longo": uma linha por município E por variável.
-- Aqui viramos para "largo": uma linha por município, uma coluna por variável.
-- Também separamos o nome ("Ji-Paraná - RO") em município e UF.
-- =====================================================================

CREATE OR REPLACE TABLE silver.municipios AS
WITH populacao AS (
    SELECT
        municipio_id,
        municipio                               AS nome_com_uf,
        CAST(valor AS INTEGER)                  AS populacao_estimada,
        CAST(periodo AS INTEGER)                AS ano_populacao
    FROM bronze.ibge_populacao
    WHERE variavel_id = '9324'
),
renda AS (
    SELECT
        municipio_id,
        -- "max(...) FILTER (WHERE ...)" pega o valor de uma variável específica
        max(CAST(valor AS DOUBLE)) FILTER (WHERE variavel_id = '13431') AS renda_media_per_capita,
        max(CAST(valor AS DOUBLE)) FILTER (WHERE variavel_id = '13534') AS renda_mediana_per_capita,
        max(CAST(valor AS INTEGER)) FILTER (WHERE variavel_id = '13604') AS moradores_pesquisa_renda,
        max(CAST(periodo AS INTEGER))           AS ano_renda
    FROM bronze.ibge_renda
    GROUP BY municipio_id
)
SELECT
    p.municipio_id,                                                    -- código IBGE de 7 dígitos (liga com o INEP)
    regexp_replace(p.nome_com_uf, ' - [A-Z]{2}$', '')  AS municipio,   -- "Ji-Paraná - RO" -> "Ji-Paraná"
    right(p.nome_com_uf, 2)                            AS uf,          -- "Ji-Paraná - RO" -> "RO"
    -- O 1º dígito do código IBGE indica a região
    CASE left(p.municipio_id, 1)
        WHEN '1' THEN 'Norte'
        WHEN '2' THEN 'Nordeste'
        WHEN '3' THEN 'Sudeste'
        WHEN '4' THEN 'Sul'
        WHEN '5' THEN 'Centro-Oeste'
    END                                                AS regiao,
    p.populacao_estimada,
    p.ano_populacao,
    r.renda_media_per_capita,      -- R$ por mês, Censo 2022
    r.renda_mediana_per_capita,    -- R$ por mês, Censo 2022 (preferir esta: menos afetada por extremos)
    r.moradores_pesquisa_renda,
    r.ano_renda
FROM populacao p
LEFT JOIN renda r USING (municipio_id);   -- LEFT JOIN: mantém municípios sem renda (criados depois de 2022)
