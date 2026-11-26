-- =====================================================================
-- gold.fato_escolas                                   (pergunta 4)
-- Uma linha por escola EM ATIVIDADE no Brasil (Censo Escolar 2025).
-- Escolas paralisadas/extintas ficam de fora: não têm alunos nem infraestrutura.
--
-- perfil_alvo = escola privada + com quadra + com ensino médio.
-- O critério "renda alta" é do MUNICÍPIO: combine perfil_alvo com
-- dim_municipio.quintil_renda (ex.: quintil 5) no Power BI.
--
-- Números: escolas (sempre 1, para contar), matrículas.
-- Ligação: municipio_id -> dim_municipio
-- =====================================================================

CREATE OR REPLACE TABLE gold.fato_escolas AS
SELECT
    escola_id,
    municipio_id,
    nome,
    distrito,
    cnpj,
    rede,
    categoria_privada,
    localizacao,
    tem_quadra,
    tem_quadra_coberta,
    tem_piscina,
    oferece_ensino_medio,
    (rede = 'Privada' AND tem_quadra AND oferece_ensino_medio)  AS perfil_alvo,
    1                                                           AS escolas,
    coalesce(matriculas_ensino_medio, 0)                        AS matriculas_ensino_medio,
    coalesce(matriculas_fundamental_anos_finais, 0)             AS matriculas_fundamental_anos_finais,
    coalesce(matriculas_educacao_basica, 0)                     AS matriculas_educacao_basica,
    ano_censo                                                   AS ano
FROM silver.escolas
WHERE em_atividade;
