-- =====================================================================
-- silver.ncaa_pais_esporte
-- Atletas por país de origem, esporte, gênero, divisão e ano
-- (NCAA D1 e D2, 2014-15 a 2021-22). Fonte: planilhas "Country of Origin"
-- da NCAA, recuperadas do Wayback Machine.
--
-- * Mesma regra de versão de silver.ncaa_pais_totais: para cada ano,
--   a versão mais recente da planilha.
-- * ATENÇÃO: quem joga dois esportes aparece nos dois. Para o total de
--   atletas de um país, use silver.ncaa_pais_totais.
-- * A versão 2022 tem linhas repetidas para o mesmo país e esporte
--   (ex.: "Rifle (co-ed)" dos EUA duas vezes, provavelmente homens e
--   mulheres). Elas são somadas.
-- =====================================================================

CREATE OR REPLACE TABLE silver.ncaa_pais_esporte AS
WITH base AS (
    SELECT
        CAST(p.versao_planilha AS INTEGER)          AS versao_planilha,
        silver.divisao_ncaa(p.divisao)              AS divisao,
        CAST(p.ano AS INTEGER)                      AS ano,
        p.esporte                                   AS esporte_original,
        n.esporte,
        silver.genero_do_nome(p.esporte)            AS genero,
        p.pais,
        CAST(p.valor AS INTEGER)                    AS atletas
    FROM bronze.ncaa_pais_esporte p
    LEFT JOIN silver.esportes_nomes n
           ON n.nome_base = silver.nome_base_esporte(p.esporte)
),
versao_escolhida AS (
    SELECT divisao, ano, max(versao_planilha) AS versao_planilha
    FROM base
    GROUP BY ALL
)
SELECT
    b.ano,
    silver.ano_letivo(b.ano)                        AS ano_letivo,
    b.divisao,
    CASE WHEN b.esporte IS NULL
         THEN error('Esporte da NCAA sem tradução: ' || b.esporte_original)
         ELSE b.esporte END                         AS esporte,
    b.esporte_original,
    b.genero,
    b.pais,
    b.pais = 'BRAZIL'                               AS brasil,
    b.pais LIKE 'UNITED STATES%'                    AS eua,
    sum(b.atletas)                                  AS atletas,   -- soma linhas repetidas da fonte
    b.versao_planilha
FROM base b
JOIN versao_escolhida v USING (divisao, ano, versao_planilha)
GROUP BY ALL;
