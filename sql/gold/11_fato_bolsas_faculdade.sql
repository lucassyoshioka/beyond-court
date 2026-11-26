-- =====================================================================
-- gold.fato_bolsas_faculdade                          (pergunta 3)
-- Uma linha por faculdade × gênero, no ano letivo mais recente da EADA.
--
-- Números:
--   bolsa_atletica_usd = total de bolsa atlética paga no ano (US$)
--   atletas            = atletas únicos (sem contar duas vezes quem joga 2 esportes)
-- A EADA NÃO separa a bolsa por esporte: só por gênero.
--
-- Bolsa média por atleta = bolsa_atletica_usd / atletas. É a média sobre TODOS
-- os atletas, inclusive os que não têm bolsa ("walk-ons"): ela mostra quanto
-- a faculdade investe por atleta, não o valor da bolsa de um bolsista.
-- No Power BI, calcule a média como soma(bolsa) / soma(atletas),
-- nunca como média das médias.
-- "Misto": só a bolsa (a fonte não traz atletas únicos de times mistos).
-- Ligações: unitid -> dim_faculdade | genero -> dim_genero | ano -> dim_ano
-- =====================================================================

CREATE OR REPLACE TABLE gold.fato_bolsas_faculdade AS
WITH por_genero AS (
    SELECT unitid, ano_letivo, 'Masculino' AS genero,
           bolsa_atletica_masculino_usd AS bolsa, atletas_unicos_masculino AS atletas
    FROM silver.eada_instituicoes
    UNION ALL
    SELECT unitid, ano_letivo, 'Feminino',
           bolsa_atletica_feminino_usd, atletas_unicos_feminino
    FROM silver.eada_instituicoes
    UNION ALL
    SELECT unitid, ano_letivo, 'Misto',
           bolsa_atletica_misto_usd, NULL
    FROM silver.eada_instituicoes
)
SELECT
    unitid,
    genero,
    CAST(right(ano_letivo, 4) AS INTEGER)       AS ano,
    bolsa                                       AS bolsa_atletica_usd,
    atletas
FROM por_genero
WHERE coalesce(bolsa, 0) > 0 OR coalesce(atletas, 0) > 0;
