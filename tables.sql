DROP TABLE IF EXISTS 
Utilisateur, 
Compte, 
Compte_facebook, 
Compte_fnac, 
Amitie, 
Groupe_facebook, 
Appartenance_groupe, 
Achat, 
Produit, 
Profil_BigMatch, 
Message, 
Interaction, 
Participation, 
Evenement, 
Lieu, 
Genre, 
Orientation, 
Compatibilite, 
Tag;

CREATE TABLE Compte (
    email VARCHAR(255) PRIMARY KEY
);

CREATE TABLE Utilisateur (
    id_Utilisateur SERIAL PRIMARY KEY,
    email VARCHAR(255) UNIQUE NOT NULL,
    nom VARCHAR(100),
    prenom VARCHAR(100),
    date_naissance DATE CHECK (date_naissance <= CURRENT_DATE - INTERVAL '18 years'),
    nationalite VARCHAR(100),
    ville VARCHAR(100),
    orientation VARCHAR(100),
    genre VARCHAR(50),
    taille DECIMAL(5,2),
    yeux VARCHAR(50),
    FOREIGN KEY (email) REFERENCES Compte(email) ON DELETE CASCADE
);

CREATE TABLE Compte_facebook (
    id_Compte SERIAL PRIMARY KEY,
    email VARCHAR(255) UNIQUE NOT NULL,
    pseudonyme VARCHAR(100) UNIQUE,
    nb_amis INTEGER CHECK(nb_amis>=0),
    date_creation_compte DATE,
    FOREIGN KEY (email) REFERENCES Compte(email) ON DELETE CASCADE
);

CREATE TABLE Compte_fnac (
    id_Client SERIAL PRIMARY KEY,
    pseudonyme VARCHAR(100) UNIQUE,
    email VARCHAR(255) UNIQUE NOT NULL,
    points_fidelite INTEGER CHECK(points_fidelite>=0),
    date_creation_compte DATE,
    FOREIGN KEY (email) REFERENCES Compte(email) ON DELETE CASCADE
);

CREATE TABLE Amitie (
    user1 INTEGER NOT NULL,
    user2 INTEGER NOT NULL,
    PRIMARY KEY (user1, user2),
    FOREIGN KEY (user1) REFERENCES Compte_facebook(id_Compte) ON DELETE CASCADE,
    FOREIGN KEY (user2) REFERENCES Compte_facebook(id_Compte) ON DELETE CASCADE
);

CREATE TABLE Groupe_facebook (
    id_Groupe SERIAL PRIMARY KEY,
    capacite_max INTEGER CHECK (capacite_max>=2),
    statut VARCHAR(50)
);


CREATE TABLE Appartenance_groupe (
    id_Compte INTEGER NOT NULL,
    id_Groupe INTEGER NOT NULL,
    PRIMARY KEY (id_Compte, id_Groupe),
    FOREIGN KEY (id_Compte) REFERENCES Compte_facebook(id_Compte) ON DELETE CASCADE,
    FOREIGN KEY (id_Groupe) REFERENCES Groupe_facebook(id_Groupe) ON DELETE CASCADE
);

CREATE TABLE Produit(
    id SERIAL PRIMARY KEY,
    type_produit VARCHAR(100),
    titre VARCHAR(100),
    auteur VARCHAR(100),
    genre VARCHAR(100),
    prix DECIMAL(5,2) CHECK (prix>=0)
);

CREATE TABLE Achat(
    id_Client INTEGER NOT NULL,
    id_Produit INTEGER NOT NULL,
    PRIMARY KEY (id_Client, id_Produit),
    FOREIGN KEY (id_Client) REFERENCES Compte_fnac(id_Client) ON DELETE CASCADE,
    FOREIGN KEY (id_Produit) REFERENCES Produit(id) ON DELETE CASCADE
);

CREATE TABLE Profil_BigMatch(
    pseudonyme VARCHAR(100) PRIMARY KEY,
    pseudo_facebook VARCHAR(100) UNIQUE,
    pseudo_fnac VARCHAR(100) UNIQUE,
    email VARCHAR(255) UNIQUE NOT NULL,
    premium BOOLEAN,
    description_utilisateur VARCHAR(500),
    date_inscription DATE NOT NULL,
    FOREIGN KEY (pseudo_facebook) REFERENCES Compte_facebook(pseudonyme) ON DELETE CASCADE,
    FOREIGN KEY (pseudo_fnac) REFERENCES Compte_fnac(pseudonyme) ON DELETE CASCADE
);

CREATE TABLE Message(
    expediteur VARCHAR(100) NOT NULL,
    destinataire VARCHAR(100) NOT NULL,
    contenu TEXT,
    date_message TIMESTAMP,
    PRIMARY KEY(expediteur,destinataire),
    FOREIGN KEY (expediteur) REFERENCES Profil_BigMatch(pseudonyme) ON DELETE CASCADE,
    FOREIGN KEY (destinataire) REFERENCES Profil_BigMatch(pseudonyme) ON DELETE CASCADE
);

CREATE TABLE Interaction(
    user1 VARCHAR(100) NOT NULL,
    user2 VARCHAR(100) NOT NULL,
    valeur VARCHAR(4) NOT NULL CHECK(valeur IN ('Like','Nope')),
    date_interaction TIMESTAMP,
    PRIMARY KEY(user1,user2),
    FOREIGN KEY (user1) REFERENCES Profil_BigMatch(pseudonyme) ON DELETE CASCADE,
    FOREIGN KEY (user2) REFERENCES Profil_BigMatch(pseudonyme) ON DELETE CASCADE
);

CREATE TABLE Lieu(
    id SERIAL PRIMARY KEY,
    nom VARCHAR(100),
    ville VARCHAR(100),
    accessibilitePMR BOOLEAN,
    nbParking INTEGER CHECK (nbParking>=0),
    adresse VARCHAR(100),
    UNIQUE(adresse,ville,nom)
); 

CREATE TABLE Evenement(
    id_Evenement SERIAL PRIMARY KEY,
    lieu INTEGER,
    date_evenement DATE,
    horaire TIME,
    type_evenement VARCHAR(10) NOT NULL,
    nom VARCHAR(100) NOT NULL,
    capacite_max INTEGER CHECK (capacite_max>=0),
    prix DECIMAL(5,2) CHECK (prix>=0),
    description_evenement VARCHAR(500),
    FOREIGN KEY (lieu) REFERENCES Lieu(id) ON DELETE CASCADE,
    UNIQUE (lieu,date_evenement,horaire)
);

CREATE TABLE Participation(
    pseudonyme VARCHAR(100) NOT NULL,
    id_Evenement INTEGER NOT NULL,
    statut VARCHAR(50) NOT NULL CHECK(statut IN('Interesse','Inscrit')),
    date_inscription DATE,
    site_inscription VARCHAR(50) NOT NULL CHECK(site_inscription IN('Facebook','Fnac','BigMatch')),
    PRIMARY KEY (pseudonyme,id_Evenement),
    FOREIGN KEY (pseudonyme) REFERENCES Profil_BigMatch(pseudonyme) ON DELETE CASCADE,
    FOREIGN KEY (id_Evenement) REFERENCES Evenement(id_Evenement) ON DELETE CASCADE
);

CREATE TABLE Genre (
    id SERIAL PRIMARY KEY,
    libelle VARCHAR(50) NOT NULL UNIQUE,
    pronom VARCHAR(20)
);

CREATE TABLE Orientation (
    id SERIAL PRIMARY KEY,
    libelle VARCHAR(50) NOT NULL UNIQUE,
    explication TEXT
);

CREATE TABLE Compatibilite (
    orientation_ID INT REFERENCES Orientation(id),
    genre_source_ID INT REFERENCES Genre(id),
    genre_cible_ID INT REFERENCES Genre(id),
    compatibilite BOOLEAN NOT NULL,
    PRIMARY KEY (orientation_ID, genre_source_ID, genre_cible_ID)
);

CREATE TABLE Tag (
    table_concernee VARCHAR(50) NOT NULL CHECK (
        table_concernee IN (
            'Profil_BigMatch',
            'Evenement',
            'Produit',
            'Compte_Facebook',
            'Groupe_Facebook'
        )
    ),
    id_Taggeur VARCHAR(100) NOT NULL,
    nom VARCHAR(100) NOT NULL,
    PRIMARY KEY(table_concernee, id_taggeur, nom)
);

CREATE OR REPLACE FUNCTION nettoyage_tags_apres_supp()
RETURNS TRIGGER AS $$
BEGIN
    IF TG_TABLE_NAME = 'Profil_Bigmatch' THEN
        DELETE FROM Tag WHERE table_concernee = 'Profil_BigMatch' AND id_Taggeur = OLD.pseudonyme;
    ELSIF TG_TABLE_NAME = 'Evenement' THEN
        DELETE FROM Tag WHERE table_concernee = 'Evenement' AND id_Taggeur = OLD.id_Evenement::INTEGER;
    ELSIF TG_TABLE_NAME = 'Produit' THEN
        DELETE FROM Tag WHERE table_concernee = 'Produit' AND id_Taggeur = OLD.id::INTEGER;
    ELSIF TG_TABLE_NAME = 'Compte_Facebook' THEN
        DELETE FROM Tag WHERE table_concernee = 'Compte_Facebook' AND id_Taggeur = OLD.id_Compte::INTEGER;
    ELSIF TG_TABLE_NAME = 'Groupe_Facebook' THEN
        DELETE FROM Tag WHERE table_concernee = 'Groupe_Facebook' AND id_Taggeur = OLD.id_Groupe::INTEGER;
    END IF;
    RETURN OLD;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE FUNCTION check_tag_referential_integrity()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.table_concernee = 'Profil_BigMatch' THEN
        IF NOT EXISTS (SELECT 1 FROM Profil_BigMatch WHERE pseudonyme = NEW.id_Taggeur) THEN
            RAISE EXCEPTION 'ID % n''existe pas dans Profil_BigMatch', NEW.id_Taggeur;
        END IF;
    ELSIF NEW.table_concernee = 'Evenement' THEN
        IF NOT EXISTS (SELECT 1 FROM Evenement WHERE id_Evenement = NEW.id_Taggeur::INTEGER) THEN
            RAISE EXCEPTION 'ID % n''existe pas dans Evenement', NEW.id_Taggeur;
        END IF;
    ELSIF NEW.table_concernee = 'Produit' THEN
        IF NOT EXISTS (SELECT 1 FROM Produit WHERE id = NEW.id_Taggeur::INTEGER) THEN
            RAISE EXCEPTION 'ID % n''existe pas dans Produit', NEW.id_Taggeur;
        END IF;
    ELSIF NEW.table_concernee = 'Compte_Facebook' THEN
        IF NOT EXISTS (SELECT 1 FROM Compte_facebook WHERE id_Compte = NEW.id_Taggeur::INTEGER) THEN
            RAISE EXCEPTION 'ID % n''existe pas dans Compte_Facebook', NEW.id_Taggeur;
        END IF;
    ELSIF NEW.table_concernee = 'Groupe_Facebook' THEN
        IF NOT EXISTS (SELECT 1 FROM Groupe_facebook WHERE id_Groupe = NEW.id_Taggeur::INTEGER) THEN
            RAISE EXCEPTION 'ID % n''existe pas dans Groupe_Facebook', NEW.id_Taggeur;
        END IF;
    ELSE
        RAISE EXCEPTION 'Table concernée invalide: %', NEW.table_concernee;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Trigger pour les INSERT
CREATE TRIGGER trg_check_tag_insert
BEFORE INSERT ON Tag
FOR EACH ROW
EXECUTE FUNCTION check_tag_referential_integrity();

-- Trigger pour les UPDATE
CREATE TRIGGER trg_check_tag_update
BEFORE UPDATE OF table_concernee, id_Taggeur ON Tag
FOR EACH ROW
EXECUTE FUNCTION check_tag_referential_integrity();

-- Trigger avant de DELETE
CREATE TRIGGER trg_clean_profil_tags
BEFORE DELETE ON Profil_BigMatch
FOR EACH ROW EXECUTE FUNCTION nettoyage_tags_apres_supp();

CREATE TRIGGER trg_clean_evenement_tags
BEFORE DELETE ON Evenement
FOR EACH ROW EXECUTE FUNCTION nettoyage_tags_apres_supp();

CREATE TRIGGER trg_clean_produit_tags
BEFORE DELETE ON Produit
FOR EACH ROW EXECUTE FUNCTION nettoyage_tags_apres_supp();

CREATE TRIGGER trg_clean_compte_facebook_tags
BEFORE DELETE ON Compte_Facebook
FOR EACH ROW EXECUTE FUNCTION nettoyage_tags_apres_supp();

CREATE TRIGGER trg_clean_groupe_facebook_tags
BEFORE DELETE ON Groupe_Facebook
FOR EACH ROW EXECUTE FUNCTION nettoyage_tags_apres_supp();