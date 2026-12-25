-- =============================================================================
-- SokoPlus Distribution — Étape SQL 8 (optionnelle) : exporter les vues en CSV
-- Utile pour qui n'a pas PostgreSQL : le notebook Python et Power BI savent
-- aussi lire ces fichiers. À lancer depuis la racine du projet :
--     psql -U postgres -d sokoplus -f 02_sql/08_exporter_csv_optionnel.sql
-- =============================================================================
\copy (SELECT * FROM analytics.v_ventes   ORDER BY ligne_id)   TO 'data/processed/ventes.csv'    WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
\copy (SELECT * FROM analytics.v_clients  ORDER BY client_id)  TO 'data/processed/clients.csv'   WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
\copy (SELECT * FROM analytics.v_produits ORDER BY produit_id) TO 'data/processed/produits.csv'  WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
\copy (SELECT * FROM analytics.v_objectifs ORDER BY pays, mois) TO 'data/processed/objectifs.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
