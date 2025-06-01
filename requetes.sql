-- 1. Requête qui porte sur au moins trois tables

    --Tout les évenements qui ont lieu dans ta ville dans le prochain mois trié par prix
PREPARE evenement_a_venir(INTEGER) AS
SELECT nom
FROM Evenement e
JOIN Lieu l ON e.lieu = l.id
WHERE e.date_evenement <= CURRENT_DATE + INTERVAL '30 days' 
AND e.date_evenement >= CURRENT_DATE
AND l.ville=(
    SELECT ville 
    FROM Utilisateur
    WHERE id_Utilisateur = $1
)
ORDER BY e.prix ASC;

-- 2. Auto-jointure ou jointure réflexive (jointure de deux copies d'une même table)

    -- Matchs
PREPARE all_match AS
SELECT i1.user1 AS utilisateur1, i2.user1 AS utilisateur2
FROM Interaction i1
JOIN Interaction i2 ON i1.user1 = i2.user2 AND i1.user2 = i2.user1
WHERE i1.valeur = 'Like' AND i2.valeur = 'Like';

-- 3. Sous-requête corrélée

    -- Evenement avec que des moins de 30 ans
PREPARE evenement_moins_trentre_ans AS
SELECT e.id_Evenement, e.nom, e.date_evenement
FROM Evenement e
WHERE NOT EXISTS (
    SELECT 1
    FROM Participation p
    JOIN Profil_BigMatch pb ON p.pseudonyme = pb.pseudonyme
    JOIN Utilisateur u ON pb.email = u.email
    WHERE p.id_Evenement = e.id_Evenement
    AND EXTRACT(YEAR FROM AGE(u.date_naissance)) >= 30
)
AND e.date_evenement > CURRENT_DATE
GROUP BY e.id_Evenement;

-- 4. Sous-requête dans le FROM
    
    --Trouver la moyenne des likes reçus par les utilisateurs par tranche d'âge.
PREPARE moyenne_tranche_age AS
SELECT tranche_age, AVG(nb_likes) AS moyenne_likes
FROM (
    SELECT 
        pb.pseudonyme,
        EXTRACT(YEAR FROM AGE(u.date_naissance)) AS age,
        CASE 
            WHEN EXTRACT(YEAR FROM AGE(u.date_naissance)) BETWEEN 18 AND 25 THEN '18-25'
            WHEN EXTRACT(YEAR FROM AGE(u.date_naissance)) BETWEEN 26 AND 35 THEN '26-35'
            WHEN EXTRACT(YEAR FROM AGE(u.date_naissance)) BETWEEN 36 AND 45 THEN '36-45'
            ELSE '45+'
        END AS tranche_age,
        COUNT(i.user2) AS nb_likes
    FROM Profil_BigMatch pb
    JOIN Utilisateur u ON pb.email = u.email
    LEFT JOIN Interaction i ON pb.pseudonyme = i.user2 AND i.valeur = 'Like'
    GROUP BY pb.pseudonyme, u.date_naissance
) AS stats_age
GROUP BY tranche_age
ORDER BY tranche_age;

-- 5. Sous-requête dans le WHERE

    -- Evénements dont le prix est inférieur à la moyenne des événements du même type.
PREPARE evenement_prix_inferieur AS
SELECT e.id_Evenement, e.nom, e.type_evenement, e.prix
FROM Evenement e
WHERE e.prix < (
    SELECT AVG(e2.prix)
    FROM Evenement e2
    WHERE e2.type_evenement = e.type_evenement
)
ORDER BY e.type_evenement, e.prix;

-- 6. Deux agrégats nécessitant GROUP BY et HAVING

    -- Evénements qui ont atteint au moins 80% de leur capacité maximale.
PREPARE presque_capacite_max AS
SELECT 
    e.id_Evenement, 
    e.nom, 
    e.capacite_max, 
    COUNT(p.pseudonyme) AS participants,
    ROUND(COUNT(p.pseudonyme) * 100.0 / e.capacite_max, 1) AS pourcentage_remplissage
FROM Evenement e
JOIN Participation p ON e.id_Evenement = p.id_Evenement
WHERE p.statut = 'Inscrit'
GROUP BY e.id_Evenement, e.nom, e.capacite_max
HAVING COUNT(p.pseudonyme) * 100.0 / e.capacite_max >= 80
ORDER BY pourcentage_remplissage DESC;

-- 7. Requête impliquant le calcul de deux agrégats (par exemple, les moyennes d'un ensemble de maximums)

    -- 10 personnes qui ont le meilleur rapport entre likes et matchs
PREPARE meilleur_rapport AS
SELECT 
    user1 AS utilisateur, -- L'ID de l'utilisateur
    COUNT(*) AS total_likes_envoyes, -- Nombre total de personnes likées par l'utilisateur
    SUM(CASE WHEN est_match THEN 1 ELSE 0 END) AS total_matchs, -- Nombre de matchs réussis
    ROUND(100.0 * SUM(CASE WHEN est_match THEN 1 ELSE 0 END) / COUNT(*), 2) AS taux_reussite -- Pourcentage
FROM (
    SELECT 
        i1.user1,
        i1.user2,
        EXISTS (
            SELECT 1 
            FROM Interaction i2 
            WHERE i2.user1 = i1.user2 
            AND i2.user2 = i1.user1
            AND i2.valeur = 'Like'
        ) AS est_match
    FROM Interaction i1
    WHERE i1.valeur = 'Like'
) AS likes_et_matchs
GROUP BY user1
HAVING COUNT(*) >= 5  -- Au moins 5 likes envoyés
ORDER BY taux_reussite DESC, total_matchs DESC
LIMIT 10;

-- 8. Jointure externe (LEFT JOIN, RIGHT JOIN ou FULL JOIN)

    --Selectionne les fantômes : personnes n'ayant aucune interaction et aucune participation à un évenement 
PREPARE fantome AS
SELECT u.prenom, u.nom
FROM Utilisateur u
JOIN Profil_BigMatch p ON u.email = p.email
LEFT JOIN Interaction i ON p.pseudonyme = i.user1
LEFT JOIN Participation pa ON p.pseudonyme = pa.pseudonyme
WHERE i.user1 IS NULL 
  AND pa.pseudonyme IS NULL;

-- 9. Deux requêtes équivalentes exprimant une condition de totalité:
    -- Les utilisateurs dont tous les évènements intéréssés ont le même tag
--    a) Avec des sous-requêtes corrélées
PREPARE interesse_meme_tag_a AS
SELECT DISTINCT 
    pb.pseudonyme,
    t.tag AS tag_commun
FROM Profil_BigMatch pb
JOIN Participation p ON pb.pseudonyme = p.pseudonyme AND p.statut = 'Interesse'
JOIN Tag t ON t.table_concernee = 'Evenement' AND t.id_Taggeur = p.id_Evenement
WHERE NOT EXISTS (
    -- Vérifie qu'il n'existe pas d'événement intéressé qui n'a pas ce tag
    SELECT 1
    FROM Participation p2
    JOIN Tag t2 ON t2.table_concernee = 'Evenement' AND t2.id_Taggeur = p2.id_Evenement
    WHERE p2.pseudonyme = pb.pseudonyme
    AND p2.statut = 'Interesse'
    AND NOT EXISTS (
        SELECT 1
        FROM Tag t3
        WHERE t3.table_concernee = 'Evenement' 
        AND t3.id_Taggeur = p2.id_Evenement
        AND t3.tag = t.tag
    )
)
AND EXISTS (
    -- Vérifie que l'utilisateur a au moins un événement intéressé
    SELECT 1
    FROM Participation p3
    WHERE p3.pseudonyme = pb.pseudonyme
    AND p3.statut = 'Interesse'
)
ORDER BY pb.pseudonyme;

--    b) Avec de l'agrégation
PREPARE interesse_meme_tag_b AS
WITH tags_par_utilisateur AS (
    SELECT 
        pb.pseudonyme,
        t.tag,
        COUNT(DISTINCT p.id_Evenement) AS nb_evenements_avec_tag,
        COUNT(DISTINCT p2.id_Evenement) AS nb_evenements_total
    FROM Profil_BigMatch pb
    JOIN Participation p ON pb.pseudonyme = p.pseudonyme AND p.statut = 'Interesse'
    JOIN Tag t ON t.table_concernee = 'Evenement' AND t.id_Taggeur = p.id_Evenement
    JOIN Participation p2 ON pb.pseudonyme = p2.pseudonyme AND p2.statut = 'Interesse'
    GROUP BY pb.pseudonyme, t.tag
    HAVING COUNT(DISTINCT p.id_Evenement) > 0
)
SELECT 
    pseudonyme,
    tag AS tag_commun
FROM tags_par_utilisateur
WHERE nb_evenements_avec_tag = nb_evenements_total
ORDER BY pseudonyme;

-- 10. Deux requêtes qui renverraient le même résultat sans NULLs mais donnent des résultats différents avec NULLs:
--     a) Première version
-- Compter uniquement les dates de naissance non NULL
PREPARE nb_date_naissance_a AS
SELECT g.ville, COUNT(u.date_naissance) AS utilisateurs_avec_date_naissance
FROM Utilisateur u
RIGHT JOIN Lieu g ON u.ville = g.ville
GROUP BY g.ville;

--     b) Deuxième version (donne un résultat différent à cause des NULLs)

-- Compter toutes les lignes, même avec date_naissance NULL
PREPARE nb_date_naissance_b AS
SELECT g.ville, COUNT(*) AS total_utilisateurs
FROM Utilisateur u
RIGHT JOIN Lieu g ON u.ville = g.ville
GROUP BY g.ville;

--     c) Version modifiée pour que les deux requêtes retournent le même résultat : not null ?

-- 11. Requête récursive (par exemple pour calculer la prochaine date disponible pour un lieu très demandé)

    --Plus courte distance d'amitié entre deux personnes Facebook
PREPARE distance(INTEGER,INTEGER) AS
WITH RECURSIVE parcours(current_id, chemin, distance) AS (
  SELECT user1 AS current_id,
    ARRAY[user1] AS chemin,
    0 AS distance
  FROM Amitie
  WHERE user1 = $1

  UNION

  SELECT 
    CASE 
      WHEN a.user1 = p.current_id THEN a.user2
      ELSE a.user1
    END AS current_id,
    chemin || CASE 
                WHEN a.user1 = p.current_id THEN a.user2
                ELSE a.user1
              END,
    distance + 1
  FROM parcours p
  JOIN Amitie a ON a.user1 = p.current_id OR a.user2 = p.current_id
  WHERE NOT (
    CASE 
      WHEN a.user1 = p.current_id THEN a.user2
      ELSE a.user1
    END = ANY(chemin)
  )
)
SELECT distance
FROM parcours
WHERE current_id = $2
ORDER BY distance
LIMIT 1;

-- 12. Requête utilisant du fenêtrage

-- Résumer l'activité des messages d'un utilisateur
PREPARE resumer AS
SELECT 
    p.pseudonyme,
    p.date_inscription,
    COUNT(m.expediteur) AS nombre_messages_envoyes,
    COUNT(i.user1) AS nombre_likes_envoyes,
    COUNT(DISTINCT part.id_evenement) AS nombre_evenements_participes,
    -- Classement des utilisateurs par nombre de messages
    RANK() OVER (ORDER BY COUNT(m.expediteur) DESC) AS classement_activite_messagerie,
    -- Pourcentage des messages par rapport au total
    ROUND(COUNT(m.expediteur) * 100.0 / SUM(COUNT(m.expediteur)) OVER (), 2) AS pourcentage_messages_totaux,
    -- Comparaison avec la moyenne des messages par utilisateur
    COUNT(m.expediteur) - AVG(COUNT(m.expediteur)) OVER () AS difference_moyenne_messages
FROM 
    Profil_BigMatch p
LEFT JOIN 
    Message m ON p.pseudonyme = m.expediteur
LEFT JOIN 
    Interaction i ON p.pseudonyme = i.user1 AND i.valeur = 'Like'
LEFT JOIN 
    Participation part ON p.pseudonyme = part.pseudonyme
GROUP BY 
    p.pseudonyme, p.date_inscription
ORDER BY 
    nombre_messages_envoyes DESC;

--------------------------------------------------------------------------------------------------------------------------------------------------
-- Match Parfait (tous les tags exactement identiques + au moins 5 événements en commun intéressés)
PREPARE match_parfait(VARCHAR) AS

WITH 
-- Tags de l'utilisateur cible
tags_utilisateur AS (
    SELECT tag 
    FROM Tag 
    WHERE table_concernee = 'Profil_BigMatch' 
    AND id_Taggeur = $1
),

-- Informations sur l'utilisateur cible (orientation et genre)
utilisateur_cible AS (
    SELECT 
        u.id_Utilisateur,
        o.id AS orientation_id,
        g.id AS genre_id
    FROM Profil_BigMatch p
    JOIN Utilisateur u ON p.email = u.email
    JOIN Orientation o ON u.orientation = o.libelle
    JOIN Genre g ON u.genre = g.libelle
    WHERE p.pseudonyme = $1
),

-- Tags des autres utilisateurs compatibles
tags_autres_utilisateurs AS (
    SELECT 
        p.pseudonyme,
        t.tag,
        COUNT(*) OVER (PARTITION BY p.pseudonyme) AS nb_tags,
        g.id AS genre_id
    FROM Profil_BigMatch p
    JOIN Tag t ON t.id_Taggeur = p.pseudonyme AND t.table_concernee = 'Profil_BigMatch'
    JOIN Utilisateur u ON p.email = u.email
    JOIN Genre g ON u.genre = g.libelle
    JOIN utilisateur_cible uc ON 1=1
    JOIN Compatibilite c ON (
        c.orientation_ID = uc.orientation_id
        AND c.genre_1_ID = uc.genre_id
        AND c.genre_2_ID = g.id
        AND c.compatibilite = TRUE
    )
    WHERE p.pseudonyme != $1
),

-- Utilisateurs avec exactement les mêmes tags
utilisateurs_memes_tags AS (
    SELECT 
        a.pseudonyme,
        a.genre_id
    FROM tags_autres_utilisateurs a
    LEFT JOIN tags_utilisateur u ON a.tag = u.tag
    GROUP BY a.pseudonyme, a.nb_tags, a.genre_id
    HAVING COUNT(u.tag) = (SELECT COUNT(*) FROM tags_utilisateur)
    AND COUNT(a.tag) = (SELECT COUNT(*) FROM tags_utilisateur)
),

-- Événements communs intéressés
evenements_communs AS (
    SELECT 
        p1.pseudonyme AS user1,
        p2.pseudonyme AS user2,
        p1.id_Evenement,
        COUNT(*) OVER (PARTITION BY p1.pseudonyme, p2.pseudonyme) AS nb_evenements_communs
    FROM Participation p1
    JOIN Participation p2 ON p1.id_Evenement = p2.id_Evenement
    JOIN utilisateurs_memes_tags umt ON p2.pseudonyme = umt.pseudonyme
    WHERE p1.statut = 'Interesse'
    AND p2.statut = 'Interesse'
    AND p1.pseudonyme = $1
)

-- Résultat final enrichi
SELECT 
    u.pseudonyme,
    u.description_utilisateur,
    g.libelle AS genre,
    g.pronom,
    ec.nb_evenements_communs,
    (SELECT STRING_AGG(e.nom, ', ' ORDER BY e.date_evenement)
    FROM Participation p
    JOIN Evenement e ON p.id_Evenement = e.id_Evenement
    WHERE p.pseudonyme = u.pseudonyme
    AND p.statut = 'Interesse'
    AND p.id_Evenement IN (
        SELECT p2.id_Evenement
        FROM Participation p2
        WHERE p2.pseudonyme = $1
        AND p2.statut = 'Interesse'
    )
) AS evenements_communs_liste
FROM Profil_BigMatch u
JOIN evenements_communs ec ON u.pseudonyme = ec.user2
JOIN Utilisateur ut ON u.email = ut.email
JOIN Genre g ON ut.genre = g.libelle
WHERE ec.nb_evenements_communs >= 5
ORDER BY ec.nb_evenements_communs DESC, u.pseudonyme;
--------------------------------------------------------------------------------------------------------------------------------------------------
-- Rencontres manquées
PREPARE rencontres_manquees AS

WITH 
-- Informations sur les orientations et genres
orientation_info AS (
    SELECT 
        o.id AS orientation_id,
        o.libelle AS orientation,
        g1.id AS genre1_id,
        g1.libelle AS genre1,
        g2.id AS genre2_id,
        g2.libelle AS genre2
    FROM Compatibilite c
    JOIN Orientation o ON c.orientation_ID = o.id
    JOIN Genre g1 ON c.genre_1_ID = g1.id
    JOIN Genre g2 ON c.genre_2_ID = g2.id
    WHERE c.compatibilite = TRUE
),

-- Paires d'utilisateurs ayant participé aux mêmes événements et compatibles
paires_evenements_compatibles AS (
    SELECT DISTINCT
        p1.pseudonyme AS user1,
        p2.pseudonyme AS user2,
        p1.id_Evenement,
        u1.orientation AS orientation1,
        u2.orientation AS orientation2,
        u1.genre AS genre1,
        u2.genre AS genre2
    FROM Participation p1
    JOIN Participation p2 ON p1.id_Evenement = p2.id_Evenement
    JOIN Utilisateur u1 ON p1.email = u1.email
    JOIN Utilisateur u2 ON p2.email = u2.email
    WHERE p1.pseudonyme < p2.pseudonyme
    AND p1.statut = 'Inscrit'
    AND p2.statut = 'Inscrit'
    AND EXISTS (
        SELECT 1 FROM orientation_info oi
        WHERE oi.orientation = u1.orientation
        AND oi.genre1 = u1.genre
        AND oi.genre2 = u2.genre
    )
    AND EXISTS (
        SELECT 1 FROM orientation_info oi
        WHERE oi.orientation = u2.orientation
        AND oi.genre1 = u2.genre
        AND oi.genre2 = u1.genre
    )
),

-- Paires qui ne se sont pas likées
paires_sans_like AS (
    SELECT 
        pec.user1,
        pec.user2,
        COUNT(pec.id_Evenement) AS nb_evenements_communs,
        pec.orientation1,
        pec.orientation2,
        pec.genre1,
        pec.genre2
    FROM paires_evenements_compatibles pec
    WHERE NOT EXISTS (
        SELECT 1 FROM Interaction i 
        WHERE (i.user1 = pec.user1 AND i.user2 = pec.user2)
        OR (i.user1 = pec.user2 AND i.user2 = pec.user1)
    )
    GROUP BY pec.user1, pec.user2, pec.orientation1, pec.orientation2, pec.genre1, pec.genre2
    HAVING COUNT(pec.id_Evenement) >= 2
)

-- Résultat final enrichi
SELECT 
    ps.user1,
    u1.description_utilisateur AS desc_user1,
    ps.orientation1,
    ps.genre1,
    ps.user2,
    u2.description_utilisateur AS desc_user2,
    ps.orientation2,
    ps.genre2,
    ps.nb_evenements_communs,
    STRING_AGG(e.nom, ', ' ORDER BY e.date_evenement) AS evenements_communs,
    -- Score de compatibilité basé sur les événements communs et tags communs
    (
        SELECT COUNT(*) 
        FROM Tag t1
        JOIN Tag t2 ON t1.tag = t2.tag
        WHERE t1.id_Taggeur = ps.user1 AND t1.table_concernee = 'Profil_BigMatch'
        AND t2.id_Taggeur = ps.user2 AND t2.table_concernee = 'Profil_BigMatch'
    ) AS tags_communs
FROM paires_sans_like ps
JOIN Profil_BigMatch u1 ON ps.user1 = u1.pseudonyme
JOIN Profil_BigMatch u2 ON ps.user2 = u2.pseudonyme
JOIN Participation p1 ON ps.user1 = p1.pseudonyme
JOIN Participation p2 ON ps.user2 = p2.pseudonyme AND p1.id_Evenement = p2.id_Evenement
JOIN Evenement e ON p1.id_Evenement = e.id_Evenement
GROUP BY 
    ps.user1, u1.description_utilisateur, ps.orientation1, ps.genre1,
    ps.user2, u2.description_utilisateur, ps.orientation2, ps.genre2,
    ps.nb_evenements_communs
ORDER BY 
    ps.nb_evenements_communs DESC,
    tags_communs DESC
LIMIT 20;
--------------------------------------------------------------------------------------------------------------------------------------------------
-- classement des tags des plus "attirants" aux plus repoussants
PREPARE classement_tag AS

WITH 
interactions_positives AS ( -- Interactions positives (likes et matchs)
    SELECT 
        t.tag,
        COUNT(*) AS nb_positifs
    FROM Interaction i
    JOIN Tag t ON t.id_Taggeur = i.user2 AND t.table_concernee = 'Profil_BigMatch'
    WHERE i.valeur = 'Like'
    GROUP BY t.tag
),
interactions_negatives AS ( -- Interactions négatives (dislikes)
    SELECT 
        t.tag,
        COUNT(*) AS nb_negatifs
    FROM Interaction i
    JOIN Tag t ON t.id_Taggeur = i.user2 AND t.table_concernee = 'Profil_BigMatch'
    WHERE i.valeur = 'Dislike'
    GROUP BY t.tag
),
tags_stats AS ( -- Tags avec statistiques
    SELECT 
        t.tag,
        COALESCE(ip.nb_positifs, 0) AS nb_positifs,
        COALESCE(in_.nb_negatifs, 0) AS nb_negatifs,
        COALESCE(ip.nb_positifs, 0) + COALESCE(in_.nb_negatifs, 0) AS nb_total,
        CASE 
            WHEN COALESCE(ip.nb_positifs, 0) + COALESCE(in_.nb_negatifs, 0) = 0 THEN 0
            ELSE COALESCE(ip.nb_positifs, 0) * 100.0 / (COALESCE(ip.nb_positifs, 0) + COALESCE(in_.nb_negatifs, 0))
        END AS taux_positif
    FROM (SELECT DISTINCT tag FROM Tag WHERE table_concernee = 'Profil_BigMatch') t
    LEFT JOIN interactions_positives ip ON t.tag = ip.tag
    LEFT JOIN interactions_negatives in_ ON t.tag = in_.tag
)
SELECT -- Résultat final 
    tag,
    nb_positifs,
    nb_negatifs,
    nb_total,
    ROUND(taux_positif, 1) AS taux_positif_pourcentage,
    CASE 
        WHEN nb_total < 10 THEN 'Peu de données'
        WHEN taux_positif >= 70 THEN 'Très attirant'
        WHEN taux_positif BETWEEN 55 AND 70 THEN 'Attirant'
        WHEN taux_positif BETWEEN 45 AND 55 THEN 'Neutre'
        WHEN taux_positif BETWEEN 30 AND 45 THEN 'Repoussant'
        ELSE 'Très repoussant'
    END AS classification
FROM tags_stats
WHERE nb_total > 0
ORDER BY taux_positif DESC, nb_total DESC;

--------------------------------------------------------------------------------------------------------------------------------------------------
-- Trouver les 10 meilleurs matchs potentiels en fonction des tags
PREPARE top_match AS

PREPARE meilleurs_matchs(VARCHAR) AS
WITH 
tags_utilisateur AS ( -- Tags de l'utilisateur cible
    SELECT tag 
    FROM Tag 
    WHERE table_concernee = 'Profil_BigMatch' 
    AND id_Taggeur = $1
),
utilisateur_infos AS ( -- Informations sur l'utilisateur cible (orientation et genre)
    SELECT 
        u.id_Utilisateur,
        u.orientation,
        u.genre AS genre_utilisateur,
        o.id AS orientation_id,
        g.id AS genre_id
    FROM Profil_BigMatch p
    JOIN Utilisateur u ON p.email = u.email
    JOIN Orientation o ON u.orientation = o.libelle
    JOIN Genre g ON u.genre = g.libelle
    WHERE p.pseudonyme = $1
)
SELECT -- Résultats avec filtrage par compatibilité
    p.pseudonyme, 
    COUNT(DISTINCT t.tag) AS tags_communs,
    u.description_utilisateur,
    u.ville,
    EXTRACT(YEAR FROM AGE(u.date_naissance)) AS age,
    g.libelle AS genre,
    g.pronom
FROM Profil_BigMatch p
JOIN Tag t ON t.id_Taggeur = p.pseudonyme AND t.table_concernee = 'Profil_BigMatch'
JOIN tags_utilisateur tu ON t.tag = tu.tag
JOIN Utilisateur u ON p.email = u.email
JOIN Genre g ON u.genre = g.libelle
JOIN utilisateur_infos ui ON 1=1
JOIN Compatibilite c ON (
    c.orientation_ID = ui.orientation_id
    AND c.genre_1_ID = ui.genre_id
    AND c.genre_2_ID = g.id
    AND c.compatibilite = TRUE
)
WHERE p.pseudonyme != $1
GROUP BY 
    p.pseudonyme, 
    u.description_utilisateur, 
    u.ville, 
    u.date_naissance,
    g.libelle,
    g.pronom
ORDER BY tags_communs DESC
LIMIT 10;


-------------------------------- Trouver les lieux qui ont accueilli des événements avec une capacité maximale supérieure à 100 et qui sont accessibles aux PMR.
PREPARE lieu_max_accessibles AS
SELECT l.nom, l.ville, COUNT(e.id_Evenement) AS nb_evenements
FROM Lieu l
JOIN Evenement e ON l.id = e.lieu
JOIN Participation p ON e.id_Evenement = p.id_Evenement
WHERE e.capacite_max > 100
AND l.accessibilitePMR = TRUE
GROUP BY l.id, l.nom, l.ville
ORDER BY nb_evenements DESC;


------------------------------------ Trouver les paires d'utilisateurs qui se sont envoyés des messages mutuellement.
PREPARE discussion AS
SELECT m1.expediteur, m1.destinataire
FROM Message m1
JOIN Message m2 ON m1.expediteur = m2.destinataire AND m1.destinataire = m2.expediteur
WHERE m1.expediteur < m1.destinataire;  -- Évite les doublons