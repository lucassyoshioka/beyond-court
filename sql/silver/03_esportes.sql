-- =====================================================================
-- silver.esportes
-- Lista oficial de esportes do projeto (escrita à mão, não vem de fonte).
--
-- esporte_quadra: esportes jogados em quadra, o foco do Beyond Court.
--   Inclui vôlei de praia (quadra de areia) e tênis de mesa (indoor).
--   Futsal e handebol não existem no esporte universitário dos EUA.
-- Atenção: "Futebol americano" (Football) NÃO é o nosso futebol (Soccer).
-- =====================================================================

CREATE OR REPLACE TABLE silver.esportes AS
SELECT * FROM (VALUES
    -- esporte (pt)                         esporte (en)                         quadra
    ('Basquete',                            'Basketball',                        true),
    ('Vôlei',                               'Volleyball',                        true),
    ('Vôlei de praia',                      'Beach Volleyball',                  true),
    ('Tênis',                               'Tennis',                            true),
    ('Squash',                              'Squash',                            true),
    ('Badminton',                           'Badminton',                         true),
    ('Tênis de mesa',                       'Table Tennis',                      true),
    ('Futebol',                             'Soccer',                            false),
    ('Futebol americano',                   'Football',                          false),
    ('Flag football',                       'Flag Football',                     false),
    ('Beisebol',                            'Baseball',                          false),
    ('Softbol',                             'Softball',                          false),
    ('Atletismo e cross country (combinado)', 'Track and Field and Cross Country', false),
    ('Atletismo (combinado)',               'Track and Field',                   false),
    ('Atletismo indoor',                    'Indoor Track and Field',            false),
    ('Atletismo outdoor',                   'Outdoor Track and Field',           false),
    ('Cross country',                       'Cross Country',                     false),
    ('Natação e saltos',                    'Swimming and Diving',               false),
    ('Nado artístico',                      'Synchronized Swimming',             false),
    ('Polo aquático',                       'Water Polo',                        false),
    ('Esgrima',                             'Fencing',                           false),
    ('Hóquei na grama',                     'Field Hockey',                      false),
    ('Hóquei no gelo',                      'Ice Hockey',                        false),
    ('Lacrosse',                            'Lacrosse',                          false),
    ('Golfe',                               'Golf',                              false),
    ('Ginástica',                           'Gymnastics',                        false),
    ('Acrobacia',                           'Acrobatics and Tumbling',           false),
    ('Stunt',                               'Stunt',                             false),
    ('Tiro esportivo',                      'Rifle',                             false),
    ('Tiro com arco',                       'Archery',                           false),
    ('Remo',                                'Rowing',                            false),
    ('Vela',                                'Sailing',                           false),
    ('Esqui',                               'Skiing',                            false),
    ('Luta olímpica',                       'Wrestling',                         false),
    ('Levantamento de peso',                'Weight Lifting',                    false),
    ('Rúgbi',                               'Rugby',                             false),
    ('Triatlo',                             'Triathlon',                         false),
    ('Boliche',                             'Bowling',                           false),
    ('Hipismo',                             'Equestrian',                        false),
    ('Rodeio',                              'Rodeo',                             false),
    ('Outros',                              'Other Sports',                      false)
) AS t(esporte, esporte_en, esporte_quadra);
