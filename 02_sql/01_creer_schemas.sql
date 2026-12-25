-- =============================================================================
-- SokoPlus Distribution — Étape SQL 1 : base et schémas
-- Moteur : PostgreSQL (15+)     Outil : VS Code (extension SQLTools ou PostgreSQL)
-- -----------------------------------------------------------------------------
-- Avant ce script, créer la base une seule fois (depuis la base "postgres") :
--     CREATE DATABASE sokoplus;
-- Puis se connecter à la base "sokoplus" et exécuter ce fichier.
--
-- Organisation en 3 couches, comme en entreprise :
--   raw       -> les fichiers tels qu'on les reçoit (tout en TEXT, on ne perd rien)
--   clean     -> les données nettoyées et typées (modèle en étoile)
--   analytics -> les vues prêtes pour Power BI et Python
-- =============================================================================

DROP SCHEMA IF EXISTS analytics CASCADE;
DROP SCHEMA IF EXISTS clean     CASCADE;
DROP SCHEMA IF EXISTS raw       CASCADE;

CREATE SCHEMA raw;
CREATE SCHEMA clean;
CREATE SCHEMA analytics;

-- ---------------------------------------------------------------- couche RAW
-- Tout en TEXT : un export ERP contient des erreurs de format.
-- Si on type trop tôt, le chargement échoue au premier "12,50".
CREATE TABLE raw.clients (
    client_id        TEXT,
    nom_client       TEXT,
    type_client      TEXT,
    ville            TEXT,
    pays             TEXT,
    email            TEXT,
    date_inscription TEXT
);

CREATE TABLE raw.commandes (
    commande_id   TEXT,
    date_commande TEXT,
    client_id     TEXT,
    canal         TEXT,
    statut        TEXT
);

CREATE TABLE raw.lignes_commande (
    ligne_id      TEXT,
    commande_id   TEXT,
    produit_id    TEXT,
    quantite      TEXT,
    prix_unitaire TEXT,
    cout_unitaire TEXT,
    remise_pct    TEXT
);

-- Fichiers déjà nettoyés dans Excel (Power Query) par l'analyste
CREATE TABLE raw.produits_excel (
    produit_id  TEXT,
    nom_produit TEXT,
    categorie   TEXT,
    prix_achat  TEXT,
    prix_vente  TEXT,
    fournisseur TEXT
);

CREATE TABLE raw.objectifs_excel (
    pays        TEXT,
    ville       TEXT,
    mois        TEXT,
    objectif_ca TEXT
);
