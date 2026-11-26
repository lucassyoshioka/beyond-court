-- =====================================================================
-- silver.faculdades
-- Uma linha por faculdade dos EUA (fonte: College Scorecard).
--
-- O que muda em relação à bronze:
--   * nomes de colunas em português;
--   * texto "NA" vira vazio (NULL) e números viram números;
--   * códigos viram descrições (ex.: CONTROL 1 -> 'Pública');
--   * nova coluna custo_anual_internacional_usd (explicada abaixo).
-- =====================================================================

CREATE OR REPLACE TABLE silver.faculdades AS
SELECT
    -- Identificação
    CAST(UNITID AS INTEGER)                         AS unitid,      -- ID do IPEDS (liga com a EADA)
    INSTNM                                          AS nome,
    CITY                                            AS cidade,
    STABBR                                          AS uf,
    ZIP                                             AS cep,
    NULLIF(INSTURL, 'NA')                           AS site,

    -- Tipo de faculdade
    CASE CONTROL
        WHEN '1' THEN 'Pública'
        WHEN '2' THEN 'Privada sem fins lucrativos'
        WHEN '3' THEN 'Privada com fins lucrativos'
    END                                             AS tipo_controle,
    CASE ICLEVEL
        WHEN '1' THEN '4 anos ou mais'
        WHEN '2' THEN '2 anos'
        WHEN '3' THEN 'Menos de 2 anos'
    END                                             AS duracao_cursos,
    CURROPER = '1'                                  AS em_operacao,
    MAIN = '1'                                      AS campus_principal,

    -- Tamanho e seletividade
    CAST(NULLIF(UGDS, 'NA') AS INTEGER)             AS alunos_graduacao,
    CAST(NULLIF(ADM_RATE, 'NA') AS DOUBLE)          AS taxa_admissao,  -- 0 a 1

    -- Custos por ano letivo, em dólares
    CAST(NULLIF(COSTT4_A, 'NA') AS INTEGER)         AS custo_anual_total_usd,       -- anuidade + moradia + livros + outros (residente)
    CAST(NULLIF(TUITIONFEE_IN, 'NA') AS INTEGER)    AS anuidade_residente_usd,      -- quem mora no estado
    CAST(NULLIF(TUITIONFEE_OUT, 'NA') AS INTEGER)   AS anuidade_nao_residente_usd,  -- de fora do estado (inclui estrangeiros)
    CAST(NULLIF(ROOMBOARD_ON, 'NA') AS INTEGER)     AS moradia_alimentacao_usd,     -- morando no campus

    -- Custo para um estudante internacional:
    -- o custo total do Scorecard usa a anuidade de RESIDENTE. Um brasileiro paga
    -- a de NÃO residente, então trocamos uma pela outra.
    -- (Nas privadas as duas costumam ser iguais, então nada muda.)
    CAST(NULLIF(COSTT4_A, 'NA') AS INTEGER)
      - CAST(NULLIF(TUITIONFEE_IN, 'NA') AS INTEGER)
      + CAST(NULLIF(TUITIONFEE_OUT, 'NA') AS INTEGER) AS custo_anual_internacional_usd,

    -- Localização
    CAST(NULLIF(LATITUDE, 'NA') AS DOUBLE)          AS latitude,
    CAST(NULLIF(LONGITUDE, 'NA') AS DOUBLE)         AS longitude,

    -- Controle
    _versao                                         AS versao_fonte
FROM bronze.college_scorecard;
