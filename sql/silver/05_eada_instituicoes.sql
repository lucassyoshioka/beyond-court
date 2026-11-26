-- =====================================================================
-- silver.eada_instituicoes
-- Uma linha por faculdade com programa esportivo (fonte: EADA, instLevel).
--
-- Traz a divisão esportiva da faculdade e os valores de bolsa atlética.
-- A bolsa atlética só existe separada por masculino/feminino/misto,
-- não por esporte (limitação da fonte).
-- =====================================================================

CREATE OR REPLACE TABLE silver.eada_instituicoes AS
WITH base AS (
    SELECT *, CAST(ClassificationCode AS INTEGER) AS codigo_classificacao
    FROM bronze.eada_instituicoes
)
SELECT
    CAST(unitid AS INTEGER)                         AS unitid,          -- liga com silver.faculdades
    institution_name                                AS nome,
    city_txt                                        AS cidade,
    state_cd                                        AS uf,
    _versao                                         AS ano_letivo,       -- ex.: '2024-2025'

    -- Classificação esportiva
    codigo_classificacao,
    trim(classification_name)                       AS classificacao_original,
    CASE
        WHEN codigo_classificacao BETWEEN 1 AND 7   THEN 'NCAA'
        WHEN codigo_classificacao IN (9, 10)        THEN 'NAIA'
        WHEN codigo_classificacao IN (12, 13, 14)   THEN 'NJCAA'
        WHEN codigo_classificacao IN (15, 16)       THEN 'NCCAA'
        WHEN codigo_classificacao = 17              THEN 'CCCAA'
        WHEN codigo_classificacao = 19              THEN 'NWAC'
        WHEN codigo_classificacao = 20              THEN 'USCAA'
        WHEN codigo_classificacao = 18              THEN 'Independente'
        ELSE 'Outra'
    END                                             AS associacao,
    CASE codigo_classificacao
        WHEN 1  THEN 'NCAA D1'   WHEN 2  THEN 'NCAA D1'   WHEN 3  THEN 'NCAA D1'
        WHEN 4  THEN 'NCAA D2'   WHEN 5  THEN 'NCAA D2'
        WHEN 6  THEN 'NCAA D3'   WHEN 7  THEN 'NCAA D3'
        WHEN 9  THEN 'NAIA D1'   WHEN 10 THEN 'NAIA D2'
        WHEN 12 THEN 'NJCAA D1'  WHEN 13 THEN 'NJCAA D2'  WHEN 14 THEN 'NJCAA D3'
        WHEN 15 THEN 'NCCAA D1'  WHEN 16 THEN 'NCCAA D2'
        WHEN 17 THEN 'CCCAA'     WHEN 19 THEN 'NWAC'      WHEN 20 THEN 'USCAA'
        WHEN 18 THEN 'Independente'
        ELSE 'Outra'
    END                                             AS divisao,
    -- Bolsa atlética permitida pela divisão.
    -- NULL = ainda não verificado (pendência registrada no README).
    CASE
        WHEN codigo_classificacao IN (1, 2, 3, 4, 5, 9, 10, 12, 13) THEN true
        WHEN codigo_classificacao IN (6, 7, 14, 17)                 THEN false
        ELSE NULL
    END                                             AS oferece_bolsa_atletica,

    -- Tipo de faculdade
    sector_name                                     AS setor,

    -- Alunos (todos, não só atletas)
    CAST(EFTotalCount AS INTEGER)                   AS alunos_total,
    CAST(EFMaleCount AS INTEGER)                    AS alunos_masculino,
    CAST(EFFemaleCount AS INTEGER)                  AS alunos_feminino,

    -- Atletas sem contar duas vezes quem joga mais de um esporte
    CAST(UNDUP_CT_PARTIC_MEN AS INTEGER)            AS atletas_unicos_masculino,
    CAST(UNDUP_CT_PARTIC_WOMEN AS INTEGER)          AS atletas_unicos_feminino,

    -- Bolsa atlética total paga no ano, em US$ (vazio = não informado)
    CAST(STUDENTAID_MEN AS BIGINT)                  AS bolsa_atletica_masculino_usd,
    CAST(STUDENTAID_WOMEN AS BIGINT)                AS bolsa_atletica_feminino_usd,
    CAST(STUDENTAID_COED AS BIGINT)                 AS bolsa_atletica_misto_usd,
    CAST(STUDENTAID_TOTAL AS BIGINT)                AS bolsa_atletica_total_usd,

    -- Gasto com recrutamento de atletas, em US$
    CAST(RECRUITEXP_TOTAL AS BIGINT)                AS recrutamento_total_usd
FROM base;
