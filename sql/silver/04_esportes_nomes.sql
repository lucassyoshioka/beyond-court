-- =====================================================================
-- silver.esportes_nomes
-- Liga o nome "base" de um esporte em qualquer fonte ao esporte oficial
-- (silver.esportes). Escrita à mão a partir dos nomes encontrados na bronze.
--
-- Nome base = nome sem prefixo de gênero e sem "(co-ed)", em minúsculas.
--   "Men's Swim & Dive" -> "swim & dive"     "Rifle (Co-ed)" -> "rifle"
-- As tabelas da silver tiram o prefixo e fazem a ligação por aqui.
--
-- Natação: as fontes às vezes separam natação e saltos, às vezes juntam.
-- Juntamos tudo em "Natação e saltos".
-- Atletismo: indoor, outdoor e cross country têm quase os mesmos atletas;
-- por isso ficam separados (somá-los contaria a mesma pessoa várias vezes).
-- =====================================================================

-- Macros (funções SQL reutilizáveis) usadas pelas tabelas da NCAA:

-- "Men's Swim & Dive" -> "swim & dive"   |   "Rifle (Co-ed)" -> "rifle"
CREATE OR REPLACE MACRO silver.nome_base_esporte(nome) AS
    lower(trim(regexp_replace(
        regexp_replace(nome, '^(Men''s|Women''s) ', ''),
        '\s*\(co-ed\)$', '', 'i')));

-- "Men's Soccer" -> 'Masculino'   |   "Women's Soccer" -> 'Feminino'   |   "Rifle (Co-ed)" -> 'Misto'
CREATE OR REPLACE MACRO silver.genero_do_nome(nome) AS
    CASE
        WHEN nome LIKE 'Men''s %'    THEN 'Masculino'
        WHEN nome LIKE 'Women''s %'  THEN 'Feminino'
        WHEN nome ILIKE '%(co-ed)%'  THEN 'Misto'
    END;

-- 'Division I' -> 'NCAA D1' (mesmo formato da coluna divisao da EADA)
CREATE OR REPLACE MACRO silver.divisao_ncaa(nome) AS
    CASE nome
        WHEN 'Division I'      THEN 'NCAA D1'
        WHEN 'Division II'     THEN 'NCAA D2'
        WHEN 'Division III'    THEN 'NCAA D3'
        WHEN 'Division I + II' THEN 'NCAA D1 + D2'
    END;

-- 2026 -> '2025-2026' (o ano das planilhas da NCAA é o fim do ano letivo)
CREATE OR REPLACE MACRO silver.ano_letivo(ano) AS
    CAST(ano - 1 AS VARCHAR) || '-' || CAST(ano AS VARCHAR);

CREATE OR REPLACE TABLE silver.esportes_nomes AS
SELECT * FROM (VALUES
    -- nome base (minúsculas)                          esporte oficial
    ('basketball',                                     'Basquete'),
    ('volleyball',                                     'Vôlei'),
    ('beach volleyball',                               'Vôlei de praia'),
    ('tennis',                                         'Tênis'),
    ('squash',                                         'Squash'),
    ('badminton',                                      'Badminton'),
    ('table tennis',                                   'Tênis de mesa'),
    ('soccer',                                         'Futebol'),
    ('football',                                       'Futebol americano'),
    ('football (fbs)',                                 'Futebol americano'),
    ('football (fcs)',                                 'Futebol americano'),
    ('flag football',                                  'Flag football'),
    ('baseball',                                       'Beisebol'),
    ('softball',                                       'Softbol'),
    ('track and field and cross country (combined)',   'Atletismo e cross country (combinado)'),
    ('track & field',                                  'Atletismo (combinado)'),
    ('track and field (indoor)',                       'Atletismo indoor'),
    ('track, indoor',                                  'Atletismo indoor'),
    ('indoor track',                                   'Atletismo indoor'),
    ('track and field (outdoor)',                      'Atletismo outdoor'),
    ('track, outdoor',                                 'Atletismo outdoor'),
    ('outdoor track',                                  'Atletismo outdoor'),
    ('cross country',                                  'Cross country'),
    ('swimming and diving (combined)',                 'Natação e saltos'),
    ('swimming and diving',                            'Natação e saltos'),
    ('swim & dive',                                    'Natação e saltos'),
    ('swimming',                                       'Natação e saltos'),
    ('diving',                                         'Natação e saltos'),
    ('synchronized swimming',                          'Nado artístico'),
    ('water polo',                                     'Polo aquático'),
    ('fencing',                                        'Esgrima'),
    ('field hockey',                                   'Hóquei na grama'),
    ('ice hockey',                                     'Hóquei no gelo'),
    ('lacrosse',                                       'Lacrosse'),
    ('golf',                                           'Golfe'),
    ('gymnastics',                                     'Ginástica'),
    ('acrobatics and tumbling',                        'Acrobacia'),
    ('acrobat and tumbling',                           'Acrobacia'),
    ('stunt',                                          'Stunt'),
    ('rifle',                                          'Tiro esportivo'),
    ('archery',                                        'Tiro com arco'),
    ('rowing',                                         'Remo'),
    ('sailing',                                        'Vela'),
    ('skiing',                                         'Esqui'),
    ('wrestling',                                      'Luta olímpica'),
    ('weight lifting',                                 'Levantamento de peso'),
    ('rugby',                                          'Rúgbi'),
    ('triathlon',                                      'Triatlo'),
    ('bowling',                                        'Boliche'),
    ('equestrian',                                     'Hipismo'),
    ('rodeo',                                          'Rodeio'),
    ('other sports',                                   'Outros')
) AS t(nome_base, esporte);
