-- =====================================================================
-- silver.ncaa_times
-- Times e atletas por ano, divisão, gênero e esporte na NCAA (2000-01 a 2025-26).
-- Fonte: NCAA Sports Sponsorship and Participation.
--
-- * A linha "All Divisions" da fonte fica de fora: é a soma das divisões
--   (mantê-la faria somas contarem tudo duas vezes).
-- * Futebol americano aparece como Football (D2/D3), Football (FBS) e
--   Football (FCS) (D1). Ficam linhas separadas, todas como "Futebol americano".
-- * A partir de 2025-26 a NCAA mudou a metodologia (coluna metodologia_nova):
--   cuidado ao comparar com anos anteriores.
-- =====================================================================

CREATE OR REPLACE TABLE silver.ncaa_times AS
WITH base AS (
    SELECT
        CAST(t.ano_letivo AS INTEGER)               AS ano,
        silver.divisao_ncaa(t.divisao)              AS divisao,
        CASE t.genero
            WHEN 'Men'   THEN 'Masculino'
            WHEN 'Women' THEN 'Feminino'
            WHEN 'Coed'  THEN 'Misto'
        END                                         AS genero,
        t.categoria,
        t.esporte                                   AS esporte_original,
        n.esporte,
        t.metrica,
        CAST(t.valor AS INTEGER)                    AS valor
    FROM bronze.ncaa_times_participantes t
    LEFT JOIN silver.esportes_nomes n
           ON n.nome_base = silver.nome_base_esporte(t.esporte)
    WHERE t.divisao <> 'All Divisions'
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
    categoria,                                       -- Championship / Emerging / Other
    sum(valor) FILTER (WHERE metrica = 'times')          AS times,
    sum(valor) FILTER (WHERE metrica = 'participantes')  AS atletas,
    ano >= 2026                                     AS metodologia_nova
FROM base
GROUP BY ALL;
