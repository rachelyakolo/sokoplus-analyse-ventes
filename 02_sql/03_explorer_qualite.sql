-- =============================================================================
-- SokoPlus Distribution — Étape SQL 3 : profiler les données brutes
-- Règle d'or : on ne nettoie JAMAIS sans avoir d'abord mesuré les problèmes.
-- Ce script ne modifie rien : il ne fait que compter.
-- =============================================================================

-- Combien de lignes dans chaque table brute ?
SELECT 'clients' AS table_source, COUNT(*) AS nb FROM raw.clients
UNION ALL SELECT 'commandes', COUNT(*) FROM raw.commandes
UNION ALL SELECT 'lignes_commande', COUNT(*) FROM raw.lignes_commande;

-- 1. Les clients présents plusieurs fois
--    GROUP BY regroupe par client, HAVING garde les groupes de plus d'une ligne.
SELECT client_id, COUNT(*) AS nb
FROM raw.clients
GROUP BY client_id
HAVING COUNT(*) > 1
ORDER BY client_id;
-- Résultat : 914 lignes pour 900 clients, soit 14 lignes en trop.

-- 2. Les différentes écritures des villes (les crochets montrent les espaces cachés)
SELECT '[' || ville || ']' AS ville_brute, COUNT(*) AS nb
FROM raw.clients
GROUP BY ville
ORDER BY ville;
-- Résultat : 25 écritures différentes pour 6 villes réelles.

-- 3. Types de client et e-mails vides
SELECT
    COUNT(*) FILTER (WHERE COALESCE(TRIM(type_client), '') = '') AS type_vide,
    COUNT(*) FILTER (WHERE COALESCE(TRIM(email), '') = '')       AS email_vide
FROM raw.clients;

-- 4. Les formats de date : AAAA-MM-JJ ou JJ/MM/AAAA
SELECT
    COUNT(*) FILTER (WHERE date_commande ~ '^\d{4}-\d{2}-\d{2}$') AS format_aaaa_mm_jj,
    COUNT(*) FILTER (WHERE date_commande ~ '^\d{2}/\d{2}/\d{4}$') AS format_jj_mm_aaaa
FROM raw.commandes;
-- Résultat : 13 385 et 841. Il y a deux formats.

-- 5. Les valeurs des colonnes statut et canal
SELECT 'statut' AS colonne, statut AS valeur, COUNT(*) AS nb FROM raw.commandes GROUP BY statut
UNION ALL
SELECT 'canal', canal, COUNT(*) FROM raw.commandes GROUP BY canal
ORDER BY colonne, valeur;

-- 6. Les commandes « orphelines » : leur client n'existe pas
SELECT COUNT(*) AS commandes_orphelines
FROM raw.commandes c
LEFT JOIN raw.clients cl ON cl.client_id = c.client_id
WHERE cl.client_id IS NULL;
-- Résultat : 9.

-- 7. Les lignes de commande en double
SELECT COUNT(*) - COUNT(DISTINCT ligne_id) AS lignes_en_double
FROM raw.lignes_commande;
-- Résultat : 150.

-- 8. Quantités impossibles, prix avec virgule, remises vides
SELECT
    COUNT(*) FILTER (WHERE quantite::INT <= 0)            AS quantites_nulles_ou_negatives,
    COUNT(*) FILTER (WHERE quantite::INT >= 1000)         AS quantites_aberrantes,
    COUNT(*) FILTER (WHERE prix_unitaire LIKE '%,%')      AS prix_avec_virgule,
    COUNT(*) FILTER (WHERE COALESCE(remise_pct, '') = '') AS remises_vides
FROM raw.lignes_commande;

-- SYNTHÈSE : les règles de nettoyage appliquées à l'étape 4
--   * garder une seule ligne par client
--   * écrire les 6 villes, les 3 canaux et les 3 statuts d'une seule façon
--   * type de client vide -> « Non renseigné »
--   * convertir les deux formats de date
--   * retirer les commandes sans client connu
--   * supprimer les lignes en double
--   * remplacer la virgule par un point dans les prix ; remise vide = 0
--   * ne garder que les commandes livrées et les quantités de 1 à 999
