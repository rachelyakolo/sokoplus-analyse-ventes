-- =============================================================================
-- SokoPlus Distribution — Étape SQL 2 : charger les fichiers
-- -----------------------------------------------------------------------------
-- À lancer depuis la RACINE du projet, dans le terminal de VS Code :
--     psql -U postgres -d sokoplus -f 02_sql/02_charger_donnees.sql
--
-- \copy lit le fichier sur VOTRE ordinateur (contrairement à COPY qui le lit
-- sur le serveur) : c'est la méthode qui marche partout, sans droits spéciaux.
-- Alternative sans terminal : pgAdmin > clic droit sur la table > Import/Export.
-- =============================================================================

TRUNCATE raw.clients, raw.commandes, raw.lignes_commande, raw.produits_excel, raw.objectifs_excel;

\copy raw.clients         FROM 'data/raw/clients.csv'                    WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
\copy raw.commandes       FROM 'data/raw/commandes.csv'                  WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
\copy raw.lignes_commande FROM 'data/raw/lignes_commande.csv'            WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
\copy raw.produits_excel  FROM 'data/processed/produits_clean.csv'       WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
\copy raw.objectifs_excel FROM 'data/processed/objectifs_2026_long.csv'  WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')

-- ⚠️ Excel en français enregistre les CSV avec des POINTS-VIRGULES.
-- Si vous chargez VOS fichiers exportés d'Excel, remplacez les 2 lignes ci-dessus par :
-- \copy raw.produits_excel  FROM 'data/processed/produits_clean.csv'      WITH (FORMAT csv, HEADER true, DELIMITER ';', ENCODING 'UTF8')
-- \copy raw.objectifs_excel FROM 'data/processed/objectifs_2026_long.csv' WITH (FORMAT csv, HEADER true, DELIMITER ';', ENCODING 'UTF8')

-- Vérification immédiate : combien de lignes chargées ?
SELECT 'clients' AS table_source, COUNT(*) AS nb_lignes FROM raw.clients
UNION ALL SELECT 'commandes',       COUNT(*) FROM raw.commandes
UNION ALL SELECT 'lignes_commande', COUNT(*) FROM raw.lignes_commande
UNION ALL SELECT 'produits_excel',  COUNT(*) FROM raw.produits_excel
UNION ALL SELECT 'objectifs_excel', COUNT(*) FROM raw.objectifs_excel;
