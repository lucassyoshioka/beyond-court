-- =====================================================================
-- gold.fato_esporte_faculdade                         (pergunta 1)
-- Uma linha por faculdade × esporte × gênero, no ano letivo mais recente
-- da EADA (2024-25). Cobre todas as associações: NCAA, NAIA, NJCAA...
--
-- Números:
--   times   = 1 se a faculdade tem time daquele gênero no esporte
--   atletas = atletas no elenco = VAGAS (medida usada para "vagas")
--
-- Times mistos (coed): os atletas já estão somados em masculino/feminino
-- na fonte, então não há linha "Misto" aqui (evita contar duas vezes).
-- Algumas faculdades informam natação (Swimming) e saltos (Diving) em
-- separado; como os dois viram "Natação e saltos", os atletas são somados
-- e o time conta uma vez só (max).
-- Ligações: unitid -> dim_faculdade | esporte -> dim_esporte |
--           genero -> dim_genero    | ano -> dim_ano
-- =====================================================================

CREATE OR REPLACE TABLE gold.fato_esporte_faculdade AS
WITH por_genero AS (
    SELECT unitid, ano_letivo, esporte, 'Masculino' AS genero,
           tem_time_masculino AS tem_time, atletas_masculino AS atletas
    FROM silver.eada_esportes
    UNION ALL
    SELECT unitid, ano_letivo, esporte, 'Feminino',
           tem_time_feminino, atletas_feminino
    FROM silver.eada_esportes
)
SELECT
    unitid,
    esporte,
    genero,
    CAST(right(ano_letivo, 4) AS INTEGER)               AS ano,        -- '2024-2025' -> 2025
    max(CASE WHEN tem_time THEN 1 ELSE 0 END)           AS times,
    CAST(sum(atletas) AS INTEGER)                       AS atletas  -- CAST: soma vira INTEGER (tipo que o Power BI entende)
FROM por_genero
WHERE tem_time OR atletas > 0          -- sem time e sem atleta = linha vazia, não entra
GROUP BY ALL;
