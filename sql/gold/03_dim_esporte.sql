-- =====================================================================
-- gold.dim_esporte
-- Uma linha por esporte, com o grupo usado na comparação central:
--   Quadra  -> foco do Beyond Court
--   Futebol -> o mercado dominante, referência de comparação
--   Outros  -> demais esportes
-- =====================================================================

CREATE OR REPLACE TABLE gold.dim_esporte AS
SELECT
    esporte,
    esporte_en,
    esporte_quadra,
    CASE
        WHEN esporte_quadra       THEN 'Quadra'
        WHEN esporte = 'Futebol'  THEN 'Futebol'
        ELSE 'Outros'
    END                                     AS grupo,
    CASE
        WHEN esporte_quadra       THEN 1
        WHEN esporte = 'Futebol'  THEN 2
        ELSE 3
    END                                     AS grupo_ordem
FROM silver.esportes;
