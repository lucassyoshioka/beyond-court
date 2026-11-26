-- =====================================================================
-- gold.dim_faculdade
-- Uma linha por faculdade com programa esportivo (as 2.037 da EADA),
-- com a divisão esportiva e os custos do College Scorecard.
--
-- Faculdades sem programa esportivo não entram: não fazem parte do mercado.
-- 4 faculdades da EADA não existem no College Scorecard: ficam sem custos.
-- =====================================================================

CREATE OR REPLACE TABLE gold.dim_faculdade AS
SELECT
    i.unitid,
    i.nome,
    i.cidade,
    i.uf,
    i.divisao,                                          -- liga com gold.dim_divisao
    i.setor,
    f.tipo_controle,                                    -- Pública / Privada sem fins / Privada com fins
    f.duracao_cursos,
    i.alunos_total,
    f.taxa_admissao,

    -- Custos por ano, em US$ (College Scorecard)
    f.anuidade_nao_residente_usd,
    f.moradia_alimentacao_usd,
    f.custo_anual_internacional_usd,                    -- o que um estudante brasileiro pagaria por ano
    CASE
        WHEN f.custo_anual_internacional_usd IS NULL      THEN 'Sem informação'
        WHEN f.custo_anual_internacional_usd < 20000      THEN '1. Até US$ 20 mil'
        WHEN f.custo_anual_internacional_usd < 35000      THEN '2. US$ 20-35 mil'
        WHEN f.custo_anual_internacional_usd < 50000      THEN '3. US$ 35-50 mil'
        WHEN f.custo_anual_internacional_usd < 65000      THEN '4. US$ 50-65 mil'
        ELSE                                                   '5. Acima de US$ 65 mil'
    END                                                 AS faixa_custo,

    f.site,
    f.latitude,
    f.longitude,
    f.unitid IS NOT NULL                                AS tem_dados_scorecard
FROM silver.eada_instituicoes i
LEFT JOIN silver.faculdades f USING (unitid);
