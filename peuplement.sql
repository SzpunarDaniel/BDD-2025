INSERT INTO Orientation (libelle, explication) VALUES
    ('Hétérosexuel(le)', 'Attirance pour les genres différents du sien'),
    ('Homosexuel(le)', 'Attirance pour le même genre'),
    ('Bisexuel(le)', 'Attirance pour deux genres ou plus'),
    ('Pansexuel(le)', 'Attirance indépendante du genre'),
;

INSERT INTO Genre (libelle, pronom) VALUES
    ('Femme', 'elle'),
    ('Homme', 'il'),
    ('Non-binaire', 'iel'),
    ('Genderfluid', NULL),
    ('Agenre', NULL),
;

-- Hétérosexuel(le) : attirance pour les genres différents du sien
INSERT INTO Compatibilite (orientation_ID, genre_1_ID, genre_2_ID, compatibilite) VALUES
    (1, 1, 2, TRUE), -- Femme --> Homme
    (1, 2, 1, TRUE), -- Homme --> Femme

-- Homosexuel(le) : attirance pour le même genre
INSERT INTO Compatibilite (orientation_ID, genre_1_ID, genre_2_ID, compatibilite) VALUES
    (2, 1, 1, TRUE), -- Femme --> Femme
    (2, 2, 2, TRUE), -- Homme --> Homme
    (2, 3, 3, TRUE), -- Non-binaire --> Non-binaire
    (2, 4, 4, TRUE), -- Genderfluid --> Genderfluid
    (2, 5, 5, TRUE); -- Agenre --> Agenre

-- Bisexuel(le) : attirance pour deux genres ou plus
-- Ici je considère une attirance pour Femme, Homme et Non-binaire
INSERT INTO Compatibilite (orientation_ID, genre_1_ID, genre_2_ID, compatibilite) VALUES
    (3, 1, 1, TRUE), (3, 1, 2, TRUE), (3, 1, 3, TRUE), -- Femme --> Femme, Homme, Non-binaire
    (3, 2, 1, TRUE), (3, 2, 2, TRUE), (3, 2, 3, TRUE), -- Homme --> Femme, Homme, Non-binaire
    (3, 3, 1, TRUE), (3, 3, 2, TRUE), (3, 3, 3, TRUE); -- Non-binaire --> Femme, Homme, Non-binaire

-- Pansexuel(le) : attirance indépendante du genre (toutes combinaisons possibles)
INSERT INTO Compatibilite (orientation_ID, genre_1_ID, genre_2_ID, compatibilite) VALUES
    (4, 1, 1, TRUE), (4, 1, 2, TRUE), (4, 1, 3, TRUE), (4, 1, 4, TRUE), (4, 1, 5, TRUE), -- Femme --> Femme, Homme, Non-binaire, Genderfluid, Agenre
    (4, 2, 1, TRUE), (4, 2, 2, TRUE), (4, 2, 3, TRUE), (4, 2, 4, TRUE), (4, 2, 5, TRUE), -- Homme --> Femme, Homme, Non-binaire, Genderfluid, Agenre
    (4, 3, 1, TRUE), (4, 3, 2, TRUE), (4, 3, 3, TRUE), (4, 3, 4, TRUE), (4, 3, 5, TRUE), -- Non-binaire --> Femme, Homme, Non-binaire, Genderfluid, Agenre
    (4, 4, 1, TRUE), (4, 4, 2, TRUE), (4, 4, 3, TRUE), (4, 4, 4, TRUE), (4, 4, 5, TRUE), -- Genderfluid --> Femme, Homme, Non-binaire, Genderfluid, Agenre
    (4, 5, 1, TRUE), (4, 5, 2, TRUE), (4, 5, 3, TRUE), (4, 5, 4, TRUE), (4, 5, 5, TRUE); -- Agenre --> Femme, Homme, Non-binaire, Genderfluid, Agenre