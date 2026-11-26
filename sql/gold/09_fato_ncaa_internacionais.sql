-- =====================================================================
-- gold.fato_ncaa_internacionais                       (pergunta 2)
-- Uma linha por ano × divisão × esporte × gênero do time na NCAA
-- (2011-12 a 2024-25).
--
-- Números:
--   atletas                 = todos os atletas
--   atletas_internacionais  = não cidadãos dos EUA, com visto (definição da NCAA)
-- O gênero é o do TIME (genero_time), para combinar com os outros fatos.
-- Ligações: ano -> dim_ano | divisao -> dim_divisao |
--           esporte -> dim_esporte | genero -> dim_genero
-- =====================================================================

CREATE OR REPLACE TABLE gold.fato_ncaa_internacionais AS
SELECT
    ano,
    divisao,
    esporte,
    genero_time                                     AS genero,
    -- CAST: o DuckDB faz somas no tipo HUGEINT, que o Power BI não entende
    CAST(sum(atletas) AS INTEGER)                   AS atletas,
    CAST(coalesce(sum(atletas) FILTER (WHERE internacional), 0) AS INTEGER) AS atletas_internacionais
FROM silver.ncaa_atletas_demografia
GROUP BY ALL;
