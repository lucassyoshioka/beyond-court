-- =====================================================================
-- silver.ncaa_times_variacao
-- Times criados e encerrados por ano, divisão, gênero e esporte na NCAA.
-- Fonte: NCAA Added/Dropped Sports (2001-02 a 2025-26).
--
-- * Ficam de fora as linhas de total da fonte (esporte "Total" e gênero
--   "Grand Total"): dá para recalcular somando.
-- * Na fonte, célula vazia = zero.
-- * O saldo é recalculado (criados - encerrados). Em 2 linhas de 2025-26 (D2)
--   o "Net Gain" da própria NCAA não bate com essa conta; o valor da fonte
--   fica em saldo_informado_fonte.
-- =====================================================================

CREATE OR REPLACE TABLE silver.ncaa_times_variacao AS
WITH base AS (
    SELECT
        CAST(v.ano_letivo AS INTEGER)               AS ano,
        silver.divisao_ncaa(v.divisao)              AS divisao,
        CASE v.genero
            WHEN 'Men''s'   THEN 'Masculino'
            WHEN 'Women''s' THEN 'Feminino'
            WHEN 'Coed'     THEN 'Misto'
        END                                         AS genero,
        v.categoria,
        v.esporte                                   AS esporte_original,
        n.esporte,
        v.movimento,
        CAST(v.valor AS INTEGER)                    AS valor
    FROM bronze.ncaa_times_criados_encerrados v
    LEFT JOIN silver.esportes_nomes n
           ON n.nome_base = silver.nome_base_esporte(v.esporte)
    WHERE v.esporte <> 'Total'
      AND v.genero <> 'Grand Total'
)
SELECT
    ano,
    silver.ano_letivo(ano)                          AS ano_letivo,
    divisao,
    genero,
    CASE WHEN esporte IS NULL
         THEN error('Esporte da NCAA sem tradução: ' || esporte_original)
         ELSE esporte END                           AS esporte,
    esporte_original,
    categoria,
    coalesce(sum(valor) FILTER (WHERE movimento = 'Added'), 0)    AS times_criados,
    coalesce(sum(valor) FILTER (WHERE movimento = 'Dropped'), 0)  AS times_encerrados,
    times_criados - times_encerrados                              AS saldo,
    coalesce(sum(valor) FILTER (WHERE movimento = 'Net Gain'), 0) AS saldo_informado_fonte
FROM base
GROUP BY ALL;
