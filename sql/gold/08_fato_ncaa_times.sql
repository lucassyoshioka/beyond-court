-- =====================================================================
-- gold.fato_ncaa_times                                (pergunta 1, histórico)
-- Uma linha por ano × divisão × esporte × gênero na NCAA (2000-01 a 2025-26).
--
-- Junta o número de times e atletas com os times criados e encerrados.
-- Futebol americano FBS/FCS/demais é somado em uma linha só.
-- Atenção: em 2025-26 a NCAA mudou a metodologia (dim_ano.metodologia_nova_ncaa).
-- Ligações: ano -> dim_ano | divisao -> dim_divisao |
--           esporte -> dim_esporte | genero -> dim_genero
-- =====================================================================

CREATE OR REPLACE TABLE gold.fato_ncaa_times AS
WITH times AS (
    -- CAST: o DuckDB faz somas no tipo HUGEINT, que o Power BI não entende
    SELECT ano, divisao, esporte, genero,
           CAST(sum(times) AS INTEGER) AS times, CAST(sum(atletas) AS INTEGER) AS atletas
    FROM silver.ncaa_times
    GROUP BY ALL
),
variacao AS (
    SELECT ano, divisao, esporte, genero,
           CAST(sum(times_criados) AS INTEGER) AS times_criados,
           CAST(sum(times_encerrados) AS INTEGER) AS times_encerrados
    FROM silver.ncaa_times_variacao
    GROUP BY ALL
)
SELECT
    ano, divisao, esporte, genero,
    t.times,
    t.atletas,
    v.times_criados,             -- vazio em 2000-01 (a série de variação começa em 2001-02)
    v.times_encerrados,
    v.times_criados - v.times_encerrados   AS saldo_times
FROM times t
FULL JOIN variacao v USING (ano, divisao, esporte, genero);
