# Brief du projet — SokoPlus Distribution

> *Entreprise et données fictives, créées pour la formation. Toute ressemblance avec une entreprise réelle serait fortuite.*

## L'entreprise
**SokoPlus Distribution** (*soko* = « marché » en swahili) approvisionne des commerçants — boutiques, supermarchés, grossistes, hôtels-restaurants — en produits de grande consommation et en petit équipement, dans **6 capitales** : Kinshasa, Brazzaville, Dakar, Yaoundé, Lomé et Libreville.

- 48 produits répartis en 5 catégories : Alimentaire, Boissons, Hygiène & Entretien, Petit électroménager, Électronique
- 3 canaux de vente : **Commercial terrain**, **WhatsApp**, **Site web**
- Tous les montants sont en **dollars US**

## La demande (message reçu le lundi matin)
> **De :** Mme Ndeye Ba, Directrice commerciale
> **À :** Équipe Data
>
> Bonjour,
> Bonne nouvelle : notre chiffre d'affaires 2026 a nettement progressé. Mauvaise nouvelle : le contrôleur de gestion me dit que notre **rentabilité baisse**. Je présente le bilan au Comité de direction dans deux semaines.
> J'ai besoin de comprendre : **où perdons-nous de la marge, pourquoi, et que faut-il faire en 2027 ?** J'aimerais aussi savoir si nous avons atteint nos objectifs 2026 et **quels clients nous devons protéger en priorité**.
> Enfin, je veux un tableau de bord que je pourrai suivre tous les mois.
> Merci !

## Questions d'analyse (reformulées par l'analyste)
1. Comment ont évolué le CA, la marge et le taux de marge entre 2025 et 2026 ?
2. La baisse du taux de marge est-elle générale ou concentrée (pays, canal, catégorie, période) ?
3. Quelles sont les causes, et combien coûte chacune en dollars ?
4. Les objectifs 2026 par pays sont-ils atteints ?
5. Quels clients concentrent le CA, et lesquels risquent de partir ?

## Livrables
| # | Livrable | Outil |
|---|---|---|
| 1 | Catalogue et objectifs nettoyés | Excel (Power Query) |
| 2 | Base de données propre + analyses | SQL (PostgreSQL) |
| 3 | Analyse approfondie, chiffrage des causes, segmentation clients | Python (pandas, Plotly) |
| 4 | Tableau de bord mensuel (3 pages) | Power BI |
| 5 | Synthèse et recommandations pour le CODIR | Markdown / PDF |
| 6 | Projet versionné et documenté | GitHub |

## Les données reçues
| Fichier | Source | Contenu | Grain |
|---|---|---|---|
| `data/raw/clients.csv` | ERP | client_id, nom_client, type_client, ville, pays, email, date_inscription | 1 ligne = 1 client (en principe…) |
| `data/raw/commandes.csv` | ERP | commande_id, date_commande, client_id, canal, statut | 1 ligne = 1 commande |
| `data/raw/lignes_commande.csv` | ERP | ligne_id, commande_id, produit_id, quantite, prix_unitaire, cout_unitaire, remise_pct | 1 ligne = 1 produit dans une commande |
| `01_excel/produits_brut.xlsx` | Service Achats | code, désignation, catégorie, prix d'achat, prix de vente, fournisseur | 1 ligne = 1 produit |
| `01_excel/objectifs_2026.xlsx` | Direction commerciale | objectif de CA par pays et par mois | 1 ligne = 1 pays, 12 colonnes |

## Définitions validées avec la Direction
- **CA brut** = quantité × prix unitaire
- **CA net** = CA brut × (1 − remise)
- **Marge brute** = CA net − quantité × coût unitaire
- **Taux de marge** = marge brute ÷ CA net
- **Taux de remise** = montant des remises ÷ CA brut
- On analyse uniquement les commandes **livrées** (annulées et retournées exclues).
