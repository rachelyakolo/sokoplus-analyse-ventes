-- =============================================================================
-- SokoPlus Distribution — Étape SQL 6 : répondre aux questions de la Direction
-- « Nos ventes ont fortement progressé en 2026, mais notre rentabilité baisse.
--   Où perdons-nous de la marge, et que faire en 2027 ? »
-- =============================================================================

-- Q1. Les indicateurs par année et leur évolution
--     LAG va chercher la valeur de l'année précédente.
WITH annuel AS (
    SELECT EXTRACT(YEAR FROM date_commande)::INT AS annee,
           SUM(ca_net) AS ca_net,
           SUM(marge_brute) AS marge,
           COUNT(DISTINCT commande_id) AS commandes,
           COUNT(DISTINCT client_id) AS clients
    FROM clean.fact_ventes
    GROUP BY 1
)
SELECT annee,
       ROUND(ca_net) AS ca_net,
       ROUND(100 * (ca_net / LAG(ca_net) OVER (ORDER BY annee) - 1), 1) AS evol_ca_pct,
       ROUND(marge) AS marge_brute,
       ROUND(100 * (marge / LAG(marge) OVER (ORDER BY annee) - 1), 1) AS evol_marge_pct,
       ROUND(100 * marge / ca_net, 1) AS taux_marge_pct,
       ROUND(ca_net / commandes, 2) AS panier_moyen,
       clients AS clients_actifs
FROM annuel
ORDER BY annee;

-- Q2. Taux de marge par pays, 2025 et 2026 côte à côte
WITH t AS (
    SELECT c.pays,
           100 * SUM(v.marge_brute) FILTER (WHERE v.date_commande <  '2026-01-01')
               / SUM(v.ca_net)      FILTER (WHERE v.date_commande <  '2026-01-01') AS taux_2025,
           100 * SUM(v.marge_brute) FILTER (WHERE v.date_commande >= '2026-01-01')
               / SUM(v.ca_net)      FILTER (WHERE v.date_commande >= '2026-01-01') AS taux_2026
    FROM clean.fact_ventes v
    JOIN clean.dim_client c USING (client_id)
    GROUP BY c.pays
)
SELECT pays,
       ROUND(taux_2025, 1) AS taux_marge_2025,
       ROUND(taux_2026, 1) AS taux_marge_2026,
       ROUND(taux_2026 - taux_2025, 1) AS ecart_points
FROM t
ORDER BY ecart_points;

-- Q3. Piste n°1, les remises : combinaisons pays / canal / semestre au-dessus de 8 %
SELECT c.pays,
       v.canal,
       EXTRACT(YEAR FROM v.date_commande) || '-S' ||
           CASE WHEN EXTRACT(MONTH FROM v.date_commande) <= 6 THEN 1 ELSE 2 END AS semestre,
       ROUND(100 * SUM(v.montant_remise) / SUM(v.ca_brut), 1) AS taux_remise_pct,
       ROUND(SUM(v.montant_remise)) AS remises_usd
FROM clean.fact_ventes v
JOIN clean.dim_client c USING (client_id)
GROUP BY 1, 2, 3
HAVING SUM(v.montant_remise) / SUM(v.ca_brut) > 0.08
ORDER BY taux_remise_pct DESC;

-- Q4. Piste n°2, les coûts : taux de marge par catégorie et par trimestre
SELECT p.categorie,
       TO_CHAR(v.date_commande, 'YYYY-"T"Q') AS trimestre,
       ROUND(100 * SUM(v.marge_brute) / SUM(v.ca_net), 1) AS taux_marge_pct
FROM clean.fact_ventes v
JOIN clean.dim_produit p USING (produit_id)
GROUP BY 1, 2
ORDER BY 1, 2;

-- Q5. Tendance mensuelle : CA, cumul de l'année, moyenne mobile sur 3 mois
WITH mensuel AS (
    SELECT DATE_TRUNC('month', date_commande)::DATE AS mois, SUM(ca_net) AS ca
    FROM clean.fact_ventes
    GROUP BY 1
)
SELECT mois,
       ROUND(ca) AS ca_net,
       ROUND(SUM(ca) OVER (PARTITION BY EXTRACT(YEAR FROM mois) ORDER BY mois)) AS cumul_annuel,
       ROUND(AVG(ca) OVER (ORDER BY mois ROWS BETWEEN 2 PRECEDING AND CURRENT ROW)) AS moyenne_3_mois
FROM mensuel
ORDER BY mois;

-- Q6. Les 3 produits qui rapportent le plus de marge dans chaque catégorie en 2026
WITH classement AS (
    SELECT p.categorie,
           p.nom_produit,
           SUM(v.marge_brute) AS marge,
           RANK() OVER (PARTITION BY p.categorie ORDER BY SUM(v.marge_brute) DESC) AS rang
    FROM clean.fact_ventes v
    JOIN clean.dim_produit p USING (produit_id)
    WHERE v.date_commande >= '2026-01-01'
    GROUP BY p.categorie, p.nom_produit
)
SELECT categorie, rang, nom_produit, ROUND(marge) AS marge_brute
FROM classement
WHERE rang <= 3
ORDER BY categorie, rang;

-- Q7. Pareto : combien de clients font 80 % du CA 2026 ?
WITH ca_client AS (
    SELECT client_id, SUM(ca_net) AS ca
    FROM clean.fact_ventes
    WHERE date_commande >= '2026-01-01'
    GROUP BY client_id
),
cumul AS (
    SELECT client_id,
           ca,
           SUM(ca) OVER (ORDER BY ca DESC, client_id) AS ca_cumule,
           SUM(ca) OVER () AS ca_total
    FROM ca_client
)
SELECT COUNT(*) FILTER (WHERE ca_cumule - ca < 0.8 * ca_total) AS clients_pour_80_pct,
       COUNT(*) AS clients_actifs_2026,
       ROUND(100.0 * COUNT(*) FILTER (WHERE ca_cumule - ca < 0.8 * ca_total) / COUNT(*), 1) AS part_des_clients_pct
FROM cumul;

-- Q8. Clients à risque : actifs en 2025, plus rien depuis le 1er juillet 2026
--     On affiche les 20 plus importants, avec le nombre total.
SELECT v.client_id,
       c.nom_client,
       c.pays,
       MAX(v.date_commande) AS derniere_commande,
       ROUND(SUM(v.ca_net) FILTER (WHERE v.date_commande < '2026-01-01')) AS ca_2025,
       COUNT(*) OVER () AS nb_total_clients_a_risque
FROM clean.fact_ventes v
JOIN clean.dim_client c USING (client_id)
GROUP BY v.client_id, c.nom_client, c.pays
HAVING MAX(v.date_commande) < '2026-07-01'
   AND MIN(v.date_commande) < '2026-01-01'
ORDER BY ca_2025 DESC
LIMIT 20;

-- Q9. Réalisé 2026 contre objectif 2026, par pays
--     On additionne chaque côté séparément, puis on les rapproche.
WITH realise AS (
    SELECT c.pays, SUM(v.ca_net) AS ca
    FROM clean.fact_ventes v
    JOIN clean.dim_client c USING (client_id)
    WHERE v.date_commande >= '2026-01-01'
    GROUP BY c.pays
),
objectif AS (
    SELECT pays, SUM(objectif_ca) AS objectif
    FROM clean.objectifs
    GROUP BY pays
)
SELECT o.pays,
       ROUND(r.ca) AS realise,
       ROUND(o.objectif) AS objectif,
       ROUND(100 * r.ca / o.objectif, 1) AS atteinte_pct,
       CASE WHEN r.ca >= o.objectif THEN 'atteint' ELSE 'non atteint' END AS statut
FROM objectif o
LEFT JOIN realise r USING (pays)
ORDER BY atteinte_pct DESC;
