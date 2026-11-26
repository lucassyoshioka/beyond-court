-- =====================================================================
-- gold.fato_brasileiros                               (pergunta 2)
-- Uma linha por ano × divisão × esporte × gênero, NCAA D1 e D2
-- (2014-15 a 2021-22). Fonte: planilhas por país de origem (Wayback).
--
-- Números (todos da MESMA planilha, para as porcentagens serem coerentes):
--   atletas              = todos os atletas
--   atletas_estrangeiros = atletas com país de origem diferente dos EUA
--   atletas_brasileiros  = atletas com país de origem Brasil
-- Atenção: quem joga dois esportes conta nos dois (limitação da fonte).
-- Ligações: ano -> dim_ano | divisao -> dim_divisao |
--           esporte -> dim_esporte | genero -> dim_genero
-- =====================================================================

CREATE OR REPLACE TABLE gold.fato_brasileiros AS
SELECT
    ano,
    divisao,
    esporte,
    genero,
    sum(atletas)                                        AS atletas,
    coalesce(sum(atletas) FILTER (WHERE NOT eua), 0)    AS atletas_estrangeiros,
    coalesce(sum(atletas) FILTER (WHERE brasil), 0)     AS atletas_brasileiros
FROM silver.ncaa_pais_esporte
GROUP BY ALL;
