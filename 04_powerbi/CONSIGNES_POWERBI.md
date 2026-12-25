# Étape 4 — Power BI : le tableau de bord de la Direction

**Objectif :** un rapport de **3 pages** que la Directrice commerciale ouvre chaque mois, sans vous appeler. **Une page = une question.**

## TODO 1 — Se connecter
`Obtenir des données` → **Base de données PostgreSQL** → serveur `localhost`, base `sokoplus`, mode **Importer**.
Importez **uniquement** le schéma `analytics` : `v_ventes`, `v_clients`, `v_produits`, `v_objectifs`, `segments_clients`. Renommez-les `Ventes`, `Clients`, `Produits`, `Objectifs`, `Segments`.

*Sans PostgreSQL :* `Texte/CSV` → les fichiers de `data/processed/`.

## TODO 2 — Construire le modèle en étoile
- Créez une **table de dates** en DAX (2025-01-01 → 2026-12-31) avec Année, Mois, Trimestre… et **marquez-la comme table de dates**.
- Créez une table **Pays** = valeurs distinctes de `Clients[pays]`.
- Reliez : Date → Ventes, Clients → Ventes, Produits → Ventes, Pays → Clients, Pays → Objectifs, Date → Objectifs, Clients ↔ Segments (1-1).

💡 *Pourquoi une table Pays ?* Les objectifs sont par pays, les ventes passent par les clients : il faut un filtre commun aux deux.

## TODO 3 — Écrire les mesures DAX
Rangez-les dans une table `_Mesures`. Au minimum :

| Mesure | Indice |
|---|---|
| CA Net, Marge Brute, Remises, CA Brut | `SUM` |
| Nb Commandes, Clients Actifs | `DISTINCTCOUNT` |
| Taux de Marge, Taux de Remise, Panier Moyen | toujours `DIVIDE` |
| CA N-1, Taux de Marge N-1 | `CALCULATE` + `SAMEPERIODLASTYEAR` |
| Évol CA %, Écart Taux de Marge (pts) | à partir des précédentes |
| Objectif CA, Atteinte Objectif % | `SUM(Objectifs[objectif_ca])` |

✅ **Contrôle (Année = 2026) :** CA Net = **2 166 163**. Si vous ne le retrouvez pas, ne construisez pas les visuels : corrigez d'abord.

## TODO 4 — Les 3 pages

**Page 1 — « Vue d'ensemble » : *Est-ce qu'on va bien ?***
Segments (année, pays, canal), cartes KPI avec l'évolution, **graphique combiné CA / taux de marge par mois**, atteinte des objectifs par pays.

**Page 2 — « Diagnostic de la marge » : *Où perd-on de l'argent ?***
Une **matrice pays × canal** du taux de remise avec mise en forme conditionnelle, le taux de marge par catégorie et par trimestre, le taux de marge par pays N vs N-1.

**Page 3 — « Clients » : *Qui faut-il protéger ?***
Treemap des segments, nombre de clients à risque, **tableau des clients à risque** triés par montant.

## TODO 5 — Soigner et publier
- Appliquez le thème : `Affichage` → `Thèmes` → `Parcourir` → `theme_sokoplus.json`.
- Titres qui disent ce qu'on voit (« Dakar et Yaoundé : remises × 3 »), pas « Graphique 1 ».
- Enregistrez `SokoPlus_Dashboard.pbix` dans ce dossier et exportez une capture de chaque page dans `images/` pour votre README.

> 🤖 Prompts DAX et mise en page : voir `docs/prompts_ia.md`, section Power BI.
