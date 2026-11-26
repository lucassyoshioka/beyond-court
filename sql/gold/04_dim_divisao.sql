-- =====================================================================
-- gold.dim_divisao
-- Uma linha por divisão esportiva (EADA + NCAA).
--
-- em_escopo = divisões que oferecem bolsa atlética: o mercado do Beyond Court.
-- Divisões fora do escopo continuam aqui para comparação.
-- =====================================================================

CREATE OR REPLACE TABLE gold.dim_divisao AS
WITH divisoes AS (
    -- Divisões das faculdades (EADA)
    SELECT DISTINCT divisao, associacao, oferece_bolsa_atletica
    FROM silver.eada_instituicoes
    UNION
    -- Divisões que aparecem só nas tabelas da NCAA (todas as da NCAA já estão na EADA,
    -- mas o UNION garante que nenhuma fique de fora)
    SELECT DISTINCT divisao, 'NCAA', divisao IN ('NCAA D1', 'NCAA D2')
    FROM silver.ncaa_times
)
SELECT
    divisao,
    associacao,
    -- NJCAA, CCCAA e NWAC são de "community colleges" (cursos de 2 anos)
    CASE
        WHEN associacao IN ('NJCAA', 'CCCAA', 'NWAC') THEN '2 anos (community college)'
        ELSE '4 anos'
    END                                     AS tipo_faculdade,
    oferece_bolsa_atletica,
    coalesce(oferece_bolsa_atletica, false) AS em_escopo,
    -- Ordem para os gráficos: NCAA, NAIA, NJCAA, depois as demais
    CASE divisao
        WHEN 'NCAA D1'  THEN 1  WHEN 'NCAA D2'  THEN 2  WHEN 'NCAA D3'  THEN 3
        WHEN 'NAIA D1'  THEN 4  WHEN 'NAIA D2'  THEN 5
        WHEN 'NJCAA D1' THEN 6  WHEN 'NJCAA D2' THEN 7  WHEN 'NJCAA D3' THEN 8
        ELSE 9
    END                                     AS ordem
FROM divisoes;
