-- =====================================================================
-- silver.ncaa_pais_totais
-- Total de atletas por país de origem, divisão e ano (NCAA D1 e D2, 2014-15 a 2021-22).
-- Fonte: planilhas "Country of Origin" da NCAA, recuperadas do Wayback Machine.
--
-- * Há duas versões da planilha (2022 e 2023) com anos repetidos, e a NCAA
--   recalcula os anos antigos a cada versão. Regra: para cada ano, usar a
--   versão MAIS RECENTE que tem aquele ano.
-- * País de origem = endereço de origem do atleta (critério diferente do
--   "International" da demografia).
-- * Use esta tabela para contar atletas de um país: a soma por esporte
--   (silver.ncaa_pais_esporte) conta duas vezes quem joga dois esportes.
-- * A versão 2022 tem algumas linhas repetidas para o mesmo país
--   (ex.: SAMOA aparece duas vezes em 2015 e 2016). Elas são somadas.
-- =====================================================================

CREATE OR REPLACE TABLE silver.ncaa_pais_totais AS
WITH base AS (
    SELECT
        CAST(versao_planilha AS INTEGER)            AS versao_planilha,
        silver.divisao_ncaa(divisao)                AS divisao,
        pais,
        CAST(ano AS INTEGER)                        AS ano,
        CAST(valor AS INTEGER)                      AS atletas
    FROM bronze.ncaa_pais_totais
),
versao_escolhida AS (
    -- Para cada divisão e ano, a versão mais recente que traz aquele ano
    SELECT divisao, ano, max(versao_planilha) AS versao_planilha
    FROM base
    GROUP BY ALL
)
SELECT
    b.ano,
    silver.ano_letivo(b.ano)                        AS ano_letivo,
    b.divisao,                                      -- NCAA D1, NCAA D2 ou NCAA D1 + D2
    b.pais,
    b.pais = 'BRAZIL'                               AS brasil,
    b.pais LIKE 'UNITED STATES%'                    AS eua,
    sum(b.atletas)                                  AS atletas,   -- soma linhas repetidas da fonte
    b.versao_planilha
FROM base b
JOIN versao_escolhida v USING (divisao, ano, versao_planilha)
GROUP BY ALL;
