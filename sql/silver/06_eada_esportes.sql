-- =====================================================================
-- silver.eada_esportes
-- Uma linha por esporte por faculdade (fonte: EADA, schools).
--
-- Quantos atletas e se existe time masculino/feminino em cada esporte.
-- A divisão da faculdade fica em silver.eada_instituicoes (ligar por unitid).
--
-- Na fonte, PARTIC_MEN vazio = não existe time masculino naquele esporte.
-- SUM_PARTIC_MEN = atletas homens no esporte (inclui times mistos), 0 se não há.
-- =====================================================================

CREATE OR REPLACE TABLE silver.eada_esportes AS
SELECT
    CAST(e.unitid AS INTEGER)                       AS unitid,
    e._versao                                       AS ano_letivo,

    -- Esporte padronizado. Se aparecer um nome que não está em
    -- silver.esportes_nomes, o pipeline para com erro (em vez de perder dados).
    CASE
        WHEN n.esporte IS NULL THEN error('Esporte da EADA sem tradução: ' || e.Sports)
        ELSE n.esporte
    END                                             AS esporte,
    e.Sports                                        AS esporte_original,
    CAST(e.SPORTSCODE AS INTEGER)                   AS codigo_esporte_eada,

    -- Existe time?
    e.PARTIC_MEN IS NOT NULL                        AS tem_time_masculino,
    e.PARTIC_WOMEN IS NOT NULL                      AS tem_time_feminino,
    (e.PARTIC_COED_MEN IS NOT NULL
        OR e.PARTIC_COED_WOMEN IS NOT NULL)         AS tem_time_misto,

    -- Quantos atletas (inclui quem joga em time misto)
    CAST(e.SUM_PARTIC_MEN AS INTEGER)               AS atletas_masculino,
    CAST(e.SUM_PARTIC_WOMEN AS INTEGER)             AS atletas_feminino,
    CAST(e.SUM_PARTIC_MEN AS INTEGER)
      + CAST(e.SUM_PARTIC_WOMEN AS INTEGER)         AS atletas_total,

    -- Dinheiro do esporte no ano, em US$
    CAST(e.TOTAL_REVENUE_ALL AS BIGINT)             AS receita_usd,
    CAST(e.TOTAL_EXPENSE_ALL AS BIGINT)             AS despesa_usd
FROM bronze.eada_esportes e
LEFT JOIN silver.esportes_nomes n
       ON n.nome_base = lower(trim(e.Sports));
