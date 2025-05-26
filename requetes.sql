-- 1. Requête qui porte sur au moins trois tables

<<<<<<< HEAD
=======
    --Tout les évenements qui ont lieu dans ta ville dans la prochaine semaine trié par prix
PREPARE evenement_a_venir(INTEGER) AS
SELECT nom
FROM Evenement e
JOIN Lieu l ON e.lieu = l.id
JOIN Utilisateur u ON u.ville = l.ville 
WHERE u.id_Utilisateur = $1 
AND e.date_evenement <= CURRENT_DATE + INTERVAL '7 days' 
AND e.date_evenement >= CURRENT_DATE
ORDER BY e.prix ASC;

>>>>>>> d867a1d4e8bfee16593e322ce844cbc0fcf3cf37
-- 2. Auto-jointure ou jointure réflexive (jointure de deux copies d'une même table)

    -- Matchs
SELECT i1.user1 AS utilisateur1, i2.user1 AS utilisateur2
FROM Interaction i1
JOIN Interaction i2 ON i1.user1 = i2.user2 AND i1.user2 = i2.user1
WHERE i1.valeur = 'Like' AND i2.valeur = 'Like';

-- 3. Sous-requête corrélée

    -- Evenement avec que des moins de 30 ans
SELECT e.id_Evenement, e.nom, e.date_evenement
FROM Evenement e
WHERE NOT EXISTS (
    SELECT 1
    FROM Participation p
    JOIN Profil_BigMatch pb ON p.pseudonyme = pb.pseudonyme
    JOIN Utilisateur u ON p.email = u.email
    WHERE p.id_Evenement = e.id_Evenement
    AND EXTRACT(YEAR FROM AGE(u.date_naissance)) >= 30
)
AND e.date_evenement > CURRENT_DATE;

-- 4. Sous-requête dans le FROM
    
    --Trouver la moyenne des likes reçus par les utilisateurs par tranche d'âge.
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

    -- 10 personnes qui ont le meilleur rapport entre likes et matchs (fenêtrage ?)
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

<<<<<<< HEAD
SELECT u.id_Utilisateur
FROM Utilisateur u
JOIN Profil_BigMatch p ON u.email = p.email
LEFT JOIN Interaction i ON p.pseudonyme = i.user1
LEFT JOIN Message m ON p.pseudonyme = m.expediteur
LEFT JOIN Participation pa ON p.pseudonyme = pa.pseudonyme
WHERE i.user1 IS NULL 
  AND m.expediteur IS NULL 
  AND pa.pseudonyme IS NULL;
=======
    --
>>>>>>> d867a1d4e8bfee16593e322ce844cbc0fcf3cf37

-- 9. Deux requêtes équivalentes exprimant une condition de totalité:
    -- Les utilisateurs dont tous les évènements intéréssés ont le même tag
--    a) Avec des sous-requêtes corrélées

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

SELECT u.id_Utilisateur, u.email
FROM Utilisateur u
JOIN Compte_facebook cf ON u.email = cf.email
WHERE cf.nb_amis > 1
UNION
SELECT u.id_Utilisateur, u.email
FROM Utilisateur u
JOIN Compte_fnac cn ON u.email = cn.email
WHERE cn.points_fidelite > 1;

--     b) Deuxième version (donne un résultat différent à cause des NULLs)

SELECT u.id_Utilisateur, u.email
FROM Utilisateur u
JOIN Compte_facebook cf ON u.email = cf.email
WHERE cf.nb_amis > 100
UNION ALL
SELECT u.id_Utilisateur, u.email
FROM Utilisateur u
JOIN Compte_fnac cn ON u.email = cn.email
WHERE cn.points_fidelite > 500;

--     c) Version modifiée pour que les deux requêtes retournent le même résultat

SELECT DISTINCT u.id_Utilisateur, u.email
FROM (
    SELECT u.id_Utilisateur, u.email
    FROM Utilisateur u
    JOIN Compte_facebook cf ON u.email = cf.email
    WHERE cf.nb_amis > 100
    UNION ALL
    SELECT u.id_Utilisateur, u.email
    FROM Utilisateur u
    JOIN Compte_fnac cn ON u.email = cn.email
    WHERE cn.points_fidelite > 500
) AS combined_results;

-- 11. Requête récursive (par exemple pour calculer la prochaine date disponible pour un lieu très demandé)

-- 12. Requête utilisant du fenêtrage

-- Évolution mensuelle du nbre de matchs par ville (à faire)

------------------------------------------------------------------------------------------------------------------
-- Rab : Match Parfait (tous les tags exactement parfaits, au - 5 eventements en commun intéréssés
-- Rencontres manquées
-- Acheteurs compulsifs
-- comparaison entre trancs d'ages (qui match le plus ?)
-- tags les plus "attirants"
-- tags les plus "repoussants"

-- Rab : Trouver les 5 meilleurs matchs potentiels en fonction des tags
WITH tags_utilisateur AS (
    SELECT tag FROM Tag 
    WHERE table_concernee = 'Profil_BigMatch' AND id_Taggeur = (
        SELECT pseudonyme FROM Profil_BigMatch WHERE pseudonyme = 'Alice'
    )
)
SELECT p.pseudonyme, COUNT(t.tag) AS tags_communs
FROM Profil_BigMatch p
JOIN Tag t ON t.id_Taggeur = p.pseudonyme AND t.table_concernee = 'Profil_BigMatch'
JOIN tags_utilisateur tu ON t.tag = tu.tag
WHERE p.pseudonyme != 'Alice'
GROUP BY p.pseudonyme
ORDER BY tags_communs DESC
LIMIT 5;