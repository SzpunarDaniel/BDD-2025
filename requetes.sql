-- 1. Requête qui porte sur au moins trois tables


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
    AND DATE_PART('year', AGE(u.date_naissance)) >= 30
)
AND e.date_evenement > CURRENT_DATE;

-- 4. Sous-requête dans le FROM


-- 5. Sous-requête dans le WHERE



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

-- personne qui a le meilleur rapport entre ses likes et ses matchs
SELECT 


-- 8. Jointure externe (LEFT JOIN, RIGHT JOIN ou FULL JOIN)


-- 9. Deux requêtes équivalentes exprimant une condition de totalité:
    -- Les utilisateurs dont tous les évènements intéréssés ont le même tag
--    a) Avec des sous-requêtes corrélées


--    b) Avec de l'agrégation


-- 10. Deux requêtes qui renverraient le même résultat sans NULLs mais donnent des résultats différents avec NULLs:
--     a) Première version
    -- Version 1: Compte uniquement les 'Nope'
    SELECT COUNT(*)
    FROM Interaction
    WHERE valeur = 'Nope';

--     b) Deuxième version (donne un résultat différent à cause des NULLs)
    -- Version 2: Compte tout ce qui n'est pas 'Like' (y compris NULL si la colonne peut être NULL)
        SELECT COUNT(*)
        FROM Interaction
        WHERE valeur <> 'Like' OR valeur IS NULL;


--     c) Version modifiée pour que les deux requêtes retournent le même résultat


-- 11. Requête récursive (par exemple pour calculer la prochaine date disponible pour un lieu très demandé)


-- 12. Requête utilisant du fenêtrage (par exemple le top 10 des personnes les plus nopées par mois)

-- Évolution mensuelle du nbre de matchs par ville (à faire)

-- Rab : Match Parfait (tous les tags exactement parfaits, au - 5 eventements en commun intéréssés
-- Rencontres manquées
-- Acheteurs compulsifs
-- comparaison entre trancs d'ages (qui match le plus ?)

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