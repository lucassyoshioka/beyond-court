-- =====================================================================
-- silver.escolas
-- Uma linha por escola de educação básica do Brasil (fonte: INEP, Censo Escolar).
-- Junta a tabela de escolas com a de matrículas (desde 2025 elas vêm separadas).
--
-- Códigos conferidos no dicionário oficial do INEP (Anexo I do Censo).
-- Atenção a duas armadilhas da fonte:
--   * Escolas paralisadas/extintas não têm infraestrutura preenchida:
--     tem_quadra fica vazio (NULL = sem informação), não "false".
--   * IN_COMUM_MEDIO_MEDIO NÃO significa "oferece ensino médio" (trata de
--     alunos com deficiência em classes comuns). Usamos o número de matrículas.
-- A versão 2025 dos microdados não traz endereço nem telefone das escolas.
-- =====================================================================

-- '1' -> true, '0' -> false, vazio -> NULL; qualquer outro valor é erro
CREATE OR REPLACE MACRO silver.sim_nao(x) AS
    CASE
        WHEN x = '1'    THEN true
        WHEN x = '0'    THEN false
        WHEN x IS NULL  THEN NULL
        ELSE error('Valor sim/não inesperado: ' || x)
    END;

CREATE OR REPLACE TABLE silver.escolas AS
SELECT
    -- Identificação
    CAST(e.CO_ENTIDADE AS INTEGER)                  AS escola_id,
    e.NO_ENTIDADE                                   AS nome,
    e.CO_MUNICIPIO                                  AS municipio_id,   -- liga com silver.municipios
    e.NO_MUNICIPIO                                  AS municipio,
    e.SG_UF                                         AS uf,
    e.NO_DISTRITO                                   AS distrito,       -- divisão dentro do município
    NULLIF(e.NU_CNPJ_ESCOLA_PRIVADA, '')            AS cnpj,           -- só escolas privadas

    -- Tipo de escola
    CASE e.TP_DEPENDENCIA
        WHEN '1' THEN 'Federal'
        WHEN '2' THEN 'Estadual'
        WHEN '3' THEN 'Municipal'
        WHEN '4' THEN 'Privada'
        ELSE error('TP_DEPENDENCIA inesperado: ' || e.TP_DEPENDENCIA)
    END                                             AS rede,
    CASE e.TP_CATEGORIA_ESCOLA_PRIVADA
        WHEN '1' THEN 'Particular'
        WHEN '2' THEN 'Comunitária'
        WHEN '3' THEN 'Confessional'
        WHEN '4' THEN 'Filantrópica'
    END                                             AS categoria_privada,  -- vazio nas públicas
    CASE e.TP_LOCALIZACAO
        WHEN '1' THEN 'Urbana'
        WHEN '2' THEN 'Rural'
    END                                             AS localizacao,
    CASE e.TP_SITUACAO_FUNCIONAMENTO
        WHEN '1' THEN 'Em atividade'
        WHEN '2' THEN 'Paralisada'
        WHEN '3' THEN 'Extinta (ano do Censo)'
        WHEN '4' THEN 'Extinta em anos anteriores'
        ELSE error('TP_SITUACAO_FUNCIONAMENTO inesperado: ' || e.TP_SITUACAO_FUNCIONAMENTO)
    END                                             AS situacao,
    e.TP_SITUACAO_FUNCIONAMENTO = '1'               AS em_atividade,

    -- Infraestrutura esportiva (NULL = sem informação: escola não está em atividade)
    silver.sim_nao(e.IN_QUADRA_ESPORTES)            AS tem_quadra,
    silver.sim_nao(e.IN_QUADRA_ESPORTES_COBERTA)    AS tem_quadra_coberta,
    silver.sim_nao(e.IN_QUADRA_ESPORTES_DESCOBERTA) AS tem_quadra_descoberta,
    silver.sim_nao(e.IN_PISCINA)                    AS tem_piscina,
    silver.sim_nao(e.IN_MATERIAL_PED_DESPORTIVA)    AS tem_material_esportivo,

    -- Matrículas (NULL = escola sem linha na tabela de matrículas)
    CAST(m.QT_MAT_BAS AS INTEGER)                   AS matriculas_educacao_basica,
    CAST(m.QT_MAT_FUND_AF AS INTEGER)               AS matriculas_fundamental_anos_finais,  -- 6º ao 9º ano
    CAST(m.QT_MAT_MED AS INTEGER)                   AS matriculas_ensino_medio,             -- ensino médio regular
    coalesce(CAST(m.QT_MAT_MED AS INTEGER), 0) > 0  AS oferece_ensino_medio,

    CAST(e.NU_ANO_CENSO AS INTEGER)                 AS ano_censo
FROM bronze.inep_escolas e
LEFT JOIN bronze.inep_matriculas m USING (CO_ENTIDADE);
