-- =============================================================================
-- SokoPlus Distribution — Étape SQL 4 : nettoyer et construire le modèle en étoile
-- -----------------------------------------------------------------------------
--            dim_client           dim_produit
--                  \                 /
--                    fact_ventes  (1 ligne = 1 produit vendu dans une commande livrée)
--                         |
--                  objectifs (par pays et par mois, venant d'Excel)
-- =============================================================================

-- ------------------------------------------------------------- dim_client
DROP TABLE IF EXISTS clean.dim_client CASCADE;
CREATE TABLE clean.dim_client AS
WITH dedoublonne AS (
    -- Une seule ligne par client_id (on préfère celle qui a un e-mail)
    SELECT DISTINCT ON (client_id) *
    FROM raw.clients
    ORDER BY client_id, NULLIF(TRIM(email), '') NULLS LAST
)
SELECT
    client_id,
    TRIM(nom_client)                                         AS nom_client,
    COALESCE(NULLIF(TRIM(type_client), ''), 'Non renseigné') AS type_client,
    -- Les 6 villes écrites proprement. LIKE 'kin%' = « commence par kin »
    CASE
        WHEN LOWER(TRIM(ville)) LIKE 'kin%'    THEN 'Kinshasa'
        WHEN LOWER(TRIM(ville)) LIKE 'brazza%' THEN 'Brazzaville'
        WHEN LOWER(TRIM(ville)) LIKE 'dakar%'  THEN 'Dakar'
        WHEN LOWER(TRIM(ville)) LIKE 'yaound%' THEN 'Yaoundé'
        WHEN LOWER(TRIM(ville)) LIKE 'lom%'    THEN 'Lomé'
        WHEN LOWER(TRIM(ville)) LIKE 'libre%'  THEN 'Libreville'
    END                                                      AS ville,
    TRIM(pays)                                               AS pays,
    NULLIF(TRIM(email), '')                                  AS email,
    date_inscription::DATE                                   AS date_inscription
FROM dedoublonne;

ALTER TABLE clean.dim_client ADD PRIMARY KEY (client_id);

-- ------------------------------------------------------------ dim_produit (fourni)
-- Le catalogue a déjà été nettoyé dans Excel : on le type.
-- REPLACE(',', '.') : un CSV enregistré par un Excel français écrit "12,5"
DROP TABLE IF EXISTS clean.dim_produit CASCADE;
CREATE TABLE clean.dim_produit AS
SELECT
    TRIM(produit_id)                             AS produit_id,
    TRIM(nom_produit)                            AS nom_produit,
    TRIM(categorie)                              AS categorie,
    REPLACE(prix_achat, ',', '.')::NUMERIC(10,2) AS prix_achat_catalogue,
    REPLACE(prix_vente, ',', '.')::NUMERIC(10,2) AS prix_vente_catalogue,
    TRIM(fournisseur)                            AS fournisseur
FROM raw.produits_excel;

ALTER TABLE clean.dim_produit ADD PRIMARY KEY (produit_id);

-- -------------------------------------------------------------- commandes
DROP TABLE IF EXISTS clean.commandes CASCADE;
CREATE TABLE clean.commandes AS
SELECT
    c.commande_id,
    -- Deux formats de date dans le fichier brut
    CASE
        WHEN c.date_commande ~ '^\d{4}-\d{2}-\d{2}$' THEN TO_DATE(c.date_commande, 'YYYY-MM-DD')
        WHEN c.date_commande ~ '^\d{2}/\d{2}/\d{4}$' THEN TO_DATE(c.date_commande, 'DD/MM/YYYY')
    END AS date_commande,
    c.client_id,
    CASE
        WHEN LOWER(TRIM(c.canal)) LIKE '%terrain' THEN 'Commercial terrain'
        WHEN LOWER(TRIM(c.canal)) = 'whatsapp'    THEN 'WhatsApp'
        WHEN LOWER(TRIM(c.canal)) = 'site web'    THEN 'Site web'
    END AS canal,
    CASE
        WHEN LOWER(TRIM(c.statut)) LIKE 'livr%'   THEN 'Livrée'
        WHEN LOWER(TRIM(c.statut)) LIKE 'annul%'  THEN 'Annulée'
        WHEN LOWER(TRIM(c.statut)) LIKE 'retour%' THEN 'Retournée'
    END AS statut
FROM raw.commandes c
-- La jointure retire les commandes dont le client n'existe pas
JOIN clean.dim_client cl ON cl.client_id = c.client_id;

ALTER TABLE clean.commandes ADD PRIMARY KEY (commande_id);

-- ------------------------------------------------------------ fact_ventes
DROP TABLE IF EXISTS clean.fact_ventes CASCADE;
CREATE TABLE clean.fact_ventes AS
WITH lignes AS (
    SELECT DISTINCT ON (ligne_id)                         -- supprime les doublons
        ligne_id::INT                                     AS ligne_id,
        commande_id,
        produit_id,
        quantite::INT                                     AS quantite,
        -- "12,50" devient 12.50
        REPLACE(prix_unitaire, ',', '.')::NUMERIC(10,2)   AS prix_unitaire,
        cout_unitaire::NUMERIC(10,2)                      AS cout_unitaire,
        -- une remise vide vaut 0
        COALESCE(NULLIF(TRIM(remise_pct), ''), '0')::NUMERIC(5,2) AS remise_pct
    FROM raw.lignes_commande
    ORDER BY ligne_id
)
SELECT
    l.ligne_id,
    l.commande_id,
    c.date_commande,
    c.client_id,
    l.produit_id,
    c.canal,
    l.quantite,
    l.prix_unitaire,
    l.cout_unitaire,
    l.remise_pct,
    -- Les définitions validées dans le brief
    ROUND(l.quantite * l.prix_unitaire, 2)                        AS ca_brut,
    ROUND(l.quantite * l.prix_unitaire * l.remise_pct, 2)         AS montant_remise,
    ROUND(l.quantite * l.prix_unitaire * (1 - l.remise_pct), 2)   AS ca_net,
    ROUND(l.quantite * l.cout_unitaire, 2)                        AS cout_total,
    ROUND(l.quantite * l.prix_unitaire * (1 - l.remise_pct)
          - l.quantite * l.cout_unitaire, 2)                      AS marge_brute
FROM lignes l
JOIN clean.commandes   c ON c.commande_id = l.commande_id
JOIN clean.dim_produit p ON p.produit_id  = l.produit_id
-- On garde les ventes réelles et les quantités plausibles
WHERE c.statut = 'Livrée'
  AND l.quantite BETWEEN 1 AND 999;

ALTER TABLE clean.fact_ventes ADD PRIMARY KEY (ligne_id);
ALTER TABLE clean.fact_ventes ADD FOREIGN KEY (client_id)  REFERENCES clean.dim_client(client_id);
ALTER TABLE clean.fact_ventes ADD FOREIGN KEY (produit_id) REFERENCES clean.dim_produit(produit_id);
CREATE INDEX idx_fact_date ON clean.fact_ventes (date_commande);

-- -------------------------------------------------------------- objectifs (fourni)
DROP TABLE IF EXISTS clean.objectifs CASCADE;
CREATE TABLE clean.objectifs AS
SELECT
    TRIM(pays)  AS pays,
    TRIM(ville) AS ville,
    CASE                                    -- Excel peut exporter 2026-01-01 ou 01/01/2026
        WHEN mois ~ '^\d{4}-\d{2}-\d{2}' THEN TO_DATE(LEFT(mois, 10), 'YYYY-MM-DD')
        ELSE TO_DATE(LEFT(mois, 10), 'DD/MM/YYYY')
    END AS mois,
    REPLACE(REPLACE(objectif_ca, ' ', ''), ',', '.')::NUMERIC(12,2) AS objectif_ca
FROM raw.objectifs_excel;
