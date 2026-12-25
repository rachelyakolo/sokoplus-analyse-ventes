-- =============================================================================
-- SokoPlus Distribution — Étape SQL 5 : contrôler le nettoyage
-- Un analyste prouve que ses chiffres sont justes AVANT de les présenter.
-- =============================================================================

-- 1. Ce que le nettoyage a retiré
SELECT 1 AS ordre, 'clients bruts' AS etape, COUNT(*) AS nb FROM raw.clients
UNION ALL SELECT 2, 'clients uniques',      COUNT(*) FROM clean.dim_client
UNION ALL SELECT 3, 'commandes brutes',     COUNT(*) FROM raw.commandes
UNION ALL SELECT 4, 'commandes rattachées', COUNT(*) FROM clean.commandes
UNION ALL SELECT 5, 'commandes livrées',    COUNT(*) FROM clean.commandes WHERE statut = 'Livrée'
UNION ALL SELECT 6, 'lignes brutes',        COUNT(*) FROM raw.lignes_commande
UNION ALL SELECT 7, 'lignes retenues',      COUNT(*) FROM clean.fact_ventes
ORDER BY ordre;
-- Attendu : 900 clients uniques, 32 641 lignes retenues

-- 2. Il ne doit rester que 6 villes et 3 canaux
SELECT 'ville' AS colonne, ville AS valeur, COUNT(*) AS nb FROM clean.dim_client GROUP BY ville
UNION ALL
SELECT 'canal', canal, COUNT(*) FROM clean.commandes GROUP BY canal
ORDER BY colonne, valeur;

-- 3. Aucune date vide, période du 01/01/2025 au 31/12/2026
SELECT COUNT(*) FILTER (WHERE date_commande IS NULL) AS dates_vides,
       MIN(date_commande) AS premiere_date,
       MAX(date_commande) AS derniere_date
FROM clean.commandes;

-- 4. CA brut - remises = CA net (un petit écart vient des arrondis)
SELECT SUM(ca_brut) AS ca_brut,
       SUM(montant_remise) AS remises,
       SUM(ca_net) AS ca_net,
       SUM(ca_brut) - SUM(montant_remise) - SUM(ca_net) AS ecart
FROM clean.fact_ventes;

-- 5. Les chiffres de référence par année
SELECT EXTRACT(YEAR FROM date_commande) AS annee,
       ROUND(SUM(ca_net))      AS ca_net,
       ROUND(SUM(marge_brute)) AS marge_brute,
       COUNT(DISTINCT commande_id) AS nb_commandes
FROM clean.fact_ventes
GROUP BY 1
ORDER BY 1;
-- Attendu : CA net 2025 = 1 750 572 ; CA net 2026 = 2 166 163
