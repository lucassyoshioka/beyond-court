-- =====================================================================
-- silver.ncaa_atletas_demografia
-- Atletas por ano, divisão, esporte, gênero e raça/etnia na NCAA (2011-12 a 2024-25).
-- Fonte: NCAA Demographics Database (por esporte).
--
-- * Só atletas (os dados de técnicos ficam de fora).
-- * Dois gêneros diferentes:
--     genero_time   = do nome do esporte ("Men's Basketball" -> Masculino)
--     genero_atleta = do próprio atleta (coluna M/W da fonte)
--   Eles nem sempre coincidem: há mulheres em times masculinos (sobretudo
--   tiro esportivo, atletismo e golfe) e homens em times femininos
--   (ex.: "practice players" que treinam com o basquete feminino).
-- * "Internacional" na NCAA = quem não é cidadão dos EUA e está no país
--   com visto. (A planilha por país usa outro critério: endereço de origem.)
-- * A aba "All Divisions" não foi carregada; somar as divisões dá o total.
-- =====================================================================

CREATE OR REPLACE TABLE silver.ncaa_atletas_demografia AS
WITH base AS (
    SELECT
        CAST(d.ano AS INTEGER)                      AS ano,
        silver.divisao_ncaa(d.divisao)              AS divisao,
        silver.genero_do_nome(d.esporte)            AS genero_time,
        CASE d.genero
            WHEN 'M' THEN 'Masculino'
            WHEN 'W' THEN 'Feminino'
            ELSE error('Gênero de atleta inesperado: ' || d.genero)
        END                                         AS genero_atleta,
        d.esporte                                   AS esporte_original,
        n.esporte,
        d.raca_etnia,
        CAST(d.valor AS INTEGER)                    AS valor
    FROM bronze.ncaa_demografia d
    LEFT JOIN silver.esportes_nomes n
           ON n.nome_base = silver.nome_base_esporte(d.esporte)
    WHERE d.grupo = 'Student-Athlete'
)
SELECT
    ano,
    silver.ano_letivo(ano)                          AS ano_letivo,
    divisao,
    CASE WHEN esporte IS NULL
         THEN error('Esporte da NCAA sem tradução: ' || esporte_original)
         ELSE esporte END                           AS esporte,
    esporte_original,
    genero_time,
    genero_atleta,
    CASE raca_etnia
        WHEN 'International'                    THEN 'Internacional'
        WHEN 'White'                            THEN 'Branco'
        WHEN 'Black'                            THEN 'Negro'
        WHEN 'Hispanic/Latino'                  THEN 'Hispânico/latino'
        WHEN 'Asian'                            THEN 'Asiático'
        WHEN 'American Indian/Alaska Native'    THEN 'Indígena americano/nativo do Alasca'
        WHEN 'Native Hawaiian/Pacific Islander' THEN 'Nativo do Havaí/ilhas do Pacífico'
        WHEN 'Two or More Races'                THEN 'Duas ou mais raças'
        WHEN 'Unknown'                          THEN 'Desconhecido'
        ELSE error('Raça/etnia sem tradução: ' || raca_etnia)
    END                                             AS raca_etnia,
    raca_etnia = 'International'                    AS internacional,
    sum(valor)                                      AS atletas
FROM base
GROUP BY ALL;
