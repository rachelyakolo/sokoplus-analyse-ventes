-- =============================================================================
-- SokoPlus Distribution — Étape SQL 7 : vues pour Power BI et Python
-- Power BI et Python se connectent UNIQUEMENT au schéma analytics : si demain on
-- change le nettoyage, le rapport ne casse pas.
-- =============================================================================

-- EXEMPLE (fourni)
CREATE OR REPLACE VIEW analytics.v_objectifs AS
SELECT pays, ville, mois, objectif_ca
FROM clean.objectifs;

-- Les ventes : toute la table de faits
CREATE OR REPLACE VIEW analytics.v_ventes AS
SELECT * FROM clean.fact_ventes;

-- Les clients, SANS l'e-mail : une donnée personnelle inutile au rapport
CREATE OR REPLACE VIEW analytics.v_clients AS
SELECT client_id, nom_client, type_client, ville, pays, date_inscription
FROM clean.dim_client;

-- Les produits
CREATE OR REPLACE VIEW analytics.v_produits AS
SELECT produit_id, nom_produit, categorie, fournisseur,
       prix_achat_catalogue, prix_vente_catalogue
FROM clean.dim_produit;

-- Table remplie par le notebook Python (segmentation RFM) — fournie
CREATE TABLE IF NOT EXISTS analytics.segments_clients (
    client_id   TEXT PRIMARY KEY,
    recence_j   INT,
    frequence   INT,
    montant     NUMERIC(12,2),
    score_rfm   TEXT,
    segment     TEXT
);
