-- =====================================================================
-- gold.dim_ano
-- Uma linha por ano letivo, de 2000-01 a 2025-26.
-- ano = ano de TÉRMINO do ano letivo (2025 = 2024-25), como nas fontes.
-- =====================================================================

CREATE OR REPLACE TABLE gold.dim_ano AS
SELECT
    ano,
    silver.ano_letivo(ano)                  AS ano_letivo,          -- '2024-2025'
    right(CAST(ano - 1 AS VARCHAR), 2) || '/' || right(CAST(ano AS VARCHAR), 2)
                                            AS ano_letivo_curto,    -- '24/25' (bom para eixos de gráfico)
    ano >= 2026                             AS metodologia_nova_ncaa   -- NCAA mudou a forma de contar em 2025-26
FROM range(2001, 2027) AS t(ano);
