CREATE TABLE Utilisateur (
    id_Utilisateur SERIAL PRIMARY KEY,
    email VARCHAR(255) UNIQUE NOT NULL,
    nom VARCHAR(100),
    prenom VARCHAR(100),
    date_naissance DATE,
    nationalité VARCHAR(100),
    ville VARCHAR(100),
    orientation VARCHAR(100),
    genre VARCHAR(50),
    taille DECIMAL(5,2),
    yeux VARCHAR(50),
    FOREIGN KEY (email) REFERENCES compte(email) ON DELETE CASCADE
);

CREATE TABLE Compte (
    email VARCHAR(255) PRIMARY KEY
);

CREATE TABLE Compte_facebook (
    id_Compte SERIAL PRIMARY KEY,
    email VARCHAR(255) UNIQUE NOT NULL,
    pseudonyme VARCHAR(100) UNIQUE,
    nb_amis INTEGER CHECK(nb_amis>=0),
    FOREIGN KEY (email) REFERENCES compte(email) ON DELETE CASCADE
);

CREATE TABLE Compte_fnac (
    id_Client SERIAL PRIMARY KEY,
    pseudonyme VARCHAR(100) UNIQUE,
    email VARCHAR(255) UNIQUE NOT NULL,
    points_fidelite INTEGER CHECK(points_fidelite>=0),
    date_creation_compte DATE,
    FOREIGN KEY (email) REFERENCES compte(email) ON DELETE CASCADE
);

CREATE TABLE Amitie (
    user1 INTEGER NOT NULL,
    user2 INTEGER NOT NULL,
    PRIMARY KEY (user1, user2),
    FOREIGN KEY (user1) REFERENCES Compte_Facebook(id_Compte) ON DELETE CASCADE,
    FOREIGN KEY (user2) REFERENCES Compte_Facebook(id_Compte) ON DELETE CASCADE
);

CREATE TABLE Groupe_facebook (
    id_groupe SERIAL PRIMARY KEY,
    capacite_max INTEGER CHECK (capacite_max>=2),
    statut VARCHAR(50)
);


CREATE TABLE Appartenance_groupe (
    id_Compte INTEGER NOT NULL,
    id_groupe INTEGER NOT NULL,
    PRIMARY KEY (id_Compte, id_groupe),
    FOREIGN KEY (id_Compte) REFERENCES Compte_facebook(id_Compte) ON DELETE CASCADE,
    FOREIGN KEY (id_groupe) REFERENCES Groupes_facebook(id_groupe) ON DELETE CASCADE
);

CREATE TABLE Achat(
    id_Client INTEGER NOT NULL,
    id_Produit INTEGER NOT NULL,
    PRIMARY KEY (id_Client, id_Produit),
    FOREIGN KEY (id_Client) REFERENCES Compte_fnac(id_Client) ON DELETE CASCADE,
    FOREIGN KEY (id_Produit) REFERENCES Produit(id) ON DELETE CASCADE
);

CREATE TABLE Produit(
    id SERIAL PRIMARY,
    type_produit VARCHAR(100),
    titre VARCHAR(100),
    auteur VARCHAR(100),
    genre VARCHAR(100),
    prix DECIMAL(5,2) CHECK (prix>=0)
);

CREATE TABLE Profil_BigMatch(
    pseudonyme VARCHAR(100) PRIMARY KEY,
    pseudo_facebook VARCHAR(100) UNIQUE,
    pseudo_fnac VARCHAR(100) UNIQUE,
    email VARCHAR(255) UNIQUE NOT UNIQUE,
    premium BOOLEAN,
    description_utilisateur VARCHAR(500),
    date_inscription DATE NOT NULL,
    FOREIGN KEY (pseudo_facebook) REFERENCES Compte_facebook(pseudonyme) ON DELETE CASCADE,
    FOREIGN KEY (pseudo_fnac) REFERENCES Compte_fnac(pseudonyme) ON DELETE CASCADE
);

CREATE TABLE Message(
    expediteur VARCHAR(100) NOT NULL,
    destinataire VARCHAR(100) NOT NULL,
    contenu VARCHAR(500),
    PRIMARY KEY(expediteur,destinataire),
    FOREIGN KEY (expediteur) REFERENCES Profil_BigMatch(pseudonyme) ON DELETE CASCADE,
    FOREIGN KEY (destinataire) REFERENCES Profil_BigMatch(pseudonyme) ON DELETE CASCADE
);

CREATE TABLE Interaction(
    user1 VARCHAR(100) NOT NULL,
    user2 VARCHAR(100) NOT NULL,
    valeur VARCHAR(4) NOT NULL CHECK(valeur IN ('Like','Nope')),
    PRIMARY KEY(user1,user2),
    FOREIGN KEY (user1) REFERENCES Profil_BigMatch(pseudonyme) ON DELETE CASCADE,
    FOREIGN KEY (user2) REFERENCES Profil_BigMatch(pseudonyme) ON DELETE CASCADE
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

CREATE TABLE Lieu(
    id SERIAL PRIMARY KEY,
    nom VARCHAR(100),
    ville VARCHAR(100),
    accessibilitePMR BOOLEAN,
    nbParking INTEGER CHECK (nbParking>=0),
    adresse VARCHAR(100),
    UNIQUE(adresse,ville,nom)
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
    id_Taggeur INTEGER NOT NULL,
    nom VARCHAR(100) NOT NULL,
    
    -- Contrainte d'intégrité conditionnelle
    CONSTRAINT fk_taggeur CHECK (
        (Table_concernée = 'Profil_BigMatch' AND id_Taggeur IN (SELECT id_Profil FROM Profil_BigMatch)) OR
        (Table_concernée = 'Evenement' AND id_Taggeur IN (SELECT id_Evenement FROM Evenement)) OR
        (Table_concernée = 'Produit' AND id_Taggeur IN (SELECT id FROM Produit)) OR
        (Table_concernée = 'Compte_Facebook' AND id_Taggeur IN (SELECT id_Compte FROM Compte_facebook)) OR
        (Table_concernée = 'Groupe_Facebook' AND id_Taggeur IN (SELECT id_Groupe FROM Groupe_facebook))
    )

    PRIMARY KEY(table_concernee, id_taggeur)
);