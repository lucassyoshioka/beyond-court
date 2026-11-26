-- =====================================================================
-- gold.dim_genero
-- Gênero do time (ou da bolsa). "Misto" = times coed.
-- =====================================================================

CREATE OR REPLACE TABLE gold.dim_genero AS
SELECT * FROM (VALUES
    ('Masculino', 'M', 1),
    ('Feminino',  'F', 2),
    ('Misto',     'X', 3)
) AS t(genero, genero_sigla, ordem);
