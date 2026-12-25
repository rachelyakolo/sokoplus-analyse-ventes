# SokoPlus Distribution — Pourquoi la marge baisse quand les ventes montent ?

**Projet de data analyst de bout en bout : Excel · SQL (PostgreSQL) · Python · Power BI · GitHub**

> Projet de fin de bootcamp DataLendo. Entreprise et données fictives.

![Capture du tableau de bord](images/dashboard_page1.png)

## Le contexte
*[2-3 phrases : l'entreprise, la demande de la Directrice.]*

## Les résultats en 30 secondes
| Constat | Chiffre |
|---|---|
| Croissance du CA 2026 | |
| Évolution du taux de marge | |
| Marge perdue — cause n°1 | |
| Marge perdue — cause n°2 | |
| Pays ayant atteint leur objectif | |
| Clients qui font 80 % du CA | |

**Recommandations 2027 :** *[3-4 actions en une ligne chacune]* → [synthèse complète](05_rapport/synthese.md)

## La démarche
```mermaid
flowchart LR
    A[ERP<br/>CSV bruts] --> C[(PostgreSQL<br/>raw → clean → analytics)]
    B[Fichiers Excel] -->|Power Query| C
    C --> D[Python<br/>pandas · Plotly · RFM]
    D -->|segments| C
    C --> E[Power BI]
    E --> F[Recommandations]
```

| Étape | Outil | Ce que j'ai fait |
|---|---|---|
| 1 | Excel | |
| 2 | SQL | |
| 3 | Python | |
| 4 | Power BI | |

## Aperçu
*[2 ou 3 graphiques de votre dossier images/]*

## Reproduire le projet
*[Prérequis + commandes, voir le README du kit]*

## Compétences démontrées
- *[…]*

## Auteur
**[Votre nom]** — [LinkedIn](https://linkedin.com/in/...) · [GitHub](https://github.com/...)
