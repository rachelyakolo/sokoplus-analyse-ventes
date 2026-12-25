# SokoPlus Distribution : pourquoi la marge baisse quand les ventes montent ?

**Projet de data analyst de bout en bout : Excel · SQL (PostgreSQL) · Python · Power BI**

> Projet de fin de bootcamp DataLendo. Entreprise et données fictives.

![Tableau de bord, page 1](images/dashboard_page1.png)

## Le contexte
SokoPlus Distribution approvisionne des commerçants dans 6 capitales africaines. En 2026 les ventes progressent fortement, mais la rentabilité baisse. La Directrice commerciale demande où la marge se perd, pourquoi, et que faire en 2027 ([brief](00_brief/brief_projet.md)).

## Les résultats en 30 secondes
| Constat | Chiffre |
|---|---|
| Croissance du CA 2026 | +23,7 % (2 166 163 $) |
| Taux de marge | de 20,8 % à 19,6 % |
| Cause 1 : remises terrain au Sénégal et au Cameroun | environ 33 900 $ |
| Cause 2 : coûts alimentaires non répercutés | environ 27 300 $ |
| Pays ayant atteint leur objectif 2026 | 2 sur 6 |
| Clients qui font 80 % du CA 2026 | 202 sur 847 |

**Recommandations 2027 :** plafonner les remises terrain, revoir les prix de l'Alimentaire, rappeler les clients à risque, suivre ces indicateurs chaque mois → [synthèse complète](05_rapport/synthese.md)

## Le tableau de bord
**Les deux causes de la baisse de marge**

![Tableau de bord, page 2](images/dashboard_page2.png)

**Les clients à protéger**

![Tableau de bord, page 3](images/dashboard_page3.png)

## L'analyse Python
![Marge par catégorie](images/marge_par_categorie.png)
![Remises](images/heatmap_remises.png)

## Contenu du dépôt
| Dossier | Contenu |
|---|---|
| `00_brief/` | La demande métier |
| `01_excel/` | Nettoyage du catalogue et des objectifs (Power Query) |
| `02_sql/` | Scripts PostgreSQL : chargement, nettoyage, modèle en étoile, analyses |
| `03_python/` | Visualisation, chiffrage des causes, segmentation RFM |
| `04_powerbi/` | Tableau de bord (3 pages), mesures DAX, thème |
| `05_rapport/` | Synthèse et recommandations |
| `data/` | Exports bruts et fichiers nettoyés |
| `images/` | Graphiques et captures |

## Reproduire l'analyse Python
```bash
python -m venv .venv
.venv\Scripts\activate
pip install -r requirements.txt
```
Ouvrir ensuite `03_python/analyse_sokoplus.ipynb`. Sans PostgreSQL, le notebook lit les CSV de `data/processed/`.

## Limites
Les pertes sont des estimations. Les scripts SQL n'ont pas encore été exécutés de bout en bout.

## Auteur
[rachelyakolo](https://github.com/rachelyakolo)
