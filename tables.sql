CREATE TABLE Utilisateur (
    id_Utilisateur SERIAL PRIMARY KEY,
    email VARCHAR(255),
    nom VARCHAR(100),
    prenom VARCHAR(100),
    date_naissance DATE,
    nationalité VARCHAR(100),
    ville VARCHAR(100),
    orientation VARCHAR(100),
    genre VARCHAR(50),
    taille DECIMAL(5,2),
    yeux VARCHAR(50)
    FOREIGN KEY (email) REFERENCES compte(email)
);

CREATE TABLE Compte (
    email
);

CREATE TABLE Compte_facebook {
    id_Compte
    email
    pseudonyme
    nb_amis
};

CREATE TABLE Compte_fnac {
    id_Client
    email
    points_fidelite
    date_creation_compte
};

CREATE TABLE Utilisateur (
    ID_Utilisateur SERIAL PRIMARY KEY,
    Email VARCHAR(255),
    Nom VARCHAR(100),
    Prénom VARCHAR(100),
    Date_naissance DATE,
    Nationalité VARCHAR(100),
    Ville VARCHAR(100),
    Orientation VARCHAR(100),
    Genre VARCHAR(50),
    Taille DECIMAL(5,2),
    Yeux VARCHAR(50)
);

CREATE TABLE Compte_Facebook (
    ID_Compte SERIAL PRIMARY KEY,
    Pseudonyme VARCHAR(100),
    Nb_Amis INT
);

CREATE TABLE Amitie (
    user1 INT,
    user2 INT,
    PRIMARY KEY (user1, user2),
    FOREIGN KEY (user1) REFERENCES Compte_Facebook(id_Compte),
    FOREIGN KEY (user2) REFERENCES Compte_Facebook(id_Compte)
);

CREATE TABLE Groupe_facebook (
    id_groupe SERIAL PRIMARY KEY,
    capacite_max INTEGER,
    statut VARCHAR(50)
);

CREATE TABLE Utilisateur (
    ID_Utilisateur SERIAL PRIMARY KEY,
    Email VARCHAR(255),
    Nom VARCHAR(100),
    Prénom VARCHAR(100),
    Date_naissance DATE,
    Nationalité VARCHAR(100),
    Ville VARCHAR(100),
    Orientation VARCHAR(100),
    Genre VARCHAR(50),
    Taille DECIMAL(5,2),
    Yeux VARCHAR(50)
);

CREATE TABLE Compte_Facebook (
    ID_Compte SERIAL PRIMARY KEY,
    Pseudonyme VARCHAR(100),
    Nb_Amis INTEGER
);

CREATE TABLE Amitié_Facebook (
    user1 INTEGER,
    user2 INTEGER,
    PRIMARY KEY (user1, user2),
    FOREIGN KEY (user1) REFERENCES Compte_Facebook(ID_Compte),
    FOREIGN KEY (user2) REFERENCES Compte_Facebook(ID_Compte)
);

CREATE TABLE Groupe_Facebook (
    ID_groupe SERIAL PRIMARY KEY,
    capacite_max INTEGER,
    statut VARCHAR(50)
);

CREATE TABLE Appartenance_groupe (
    id_Compte INTEGER,
    id_groupe INTEGER,
    PRIMARY KEY (id_Compte, id_groupe),
    FOREIGN KEY (id_Compte) REFERENCES Compte_facebook(id_Compte),
    FOREIGN KEY (id_groupe) REFERENCES Groupes_facebook(id_groupe)
);

CREATE TABLE Achat{
    id_Client
    id_Produit
};

CREATE TABLE Produit{
    id
    type_produit
    titre
    auteur
    genre
    prix
};

CREATE TABLE Profil_BigMatch{
    pseudonyme
    pseudo_facebook
    pseudo_fnac
    email
    premium
    description_utilisateur
    date_inscription
};

CREATE TABLE Message{
    expediteur
    destinataire
    contenu
};

CREATE TABLE Interaction{
    user1
    user2
    valeur
};

CREATE TABLE Participation{
    pseudonyme
    id_Evenement
    statut
    date_inscription
    site_inscription
};

CREATE TABLE Evenement{
    id_Evenement
    lieu
    date_evenement
    horaire
    type_evenement
    nom
    organisateur    
    capacite_max
    prix
    description_evenement
};

CREATE TABLE Lieu{
    id
    nom
    ville
    accessibilitePMR
    nbParking
    adresse
};

CREATE TABLE Tag (
    table_concernee VARCHAR(50) NOT NULL CHECK (
        Table_concernée IN (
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