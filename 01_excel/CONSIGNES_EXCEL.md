# Étape 1 — Excel : préparer les fichiers métiers avec Power Query

Une partie des données n'est pas dans l'ERP : le **service Achats** tient le catalogue dans Excel, la **Direction commerciale** fixe ses objectifs dans Excel. Votre travail : les nettoyer **de façon reproductible** (Power Query, jamais de retouche à la main) et les transmettre à la base de données.

> Règle d'or : **ouvrez d'abord le fichier brut et listez les problèmes** avant de cliquer sur quoi que ce soit.

---

## Tâche A — Le catalogue produits (`produits_brut.xlsx`)

**TODO A1.** Ouvrez le fichier tel quel et notez tous les défauts que vous voyez. *(Il y en a au moins 6.)*

**TODO A2.** Dans un **nouveau classeur**, importez le fichier avec Power Query (`Données` → `Obtenir des données` → `À partir d'un classeur`) et corrigez chaque défaut :
- 💡 le vrai tableau ne commence pas à la ligne 1 ;
- 💡 certaines cellules ont des espaces en trop ;
- 💡 une même catégorie est écrite de plusieurs façons : il doit en rester **5** exactement (*Alimentaire, Boissons, Hygiène & Entretien, Petit électroménager, Électronique*) ;
- 💡 deux produits n'ont pas de catégorie : regardez leur nom (le service Achats confirme qu'il s'agit d'**Électronique**) ;
- 💡 les prix sont du texte (`24,30 $`) : il faut des **nombres décimaux** (pensez aux *paramètres régionaux*) ;
- 💡 un produit apparaît deux fois.

**TODO A3.** Renommez les colonnes exactement ainsi (ce sont les noms attendus par PostgreSQL) :
`produit_id`, `nom_produit`, `categorie`, `prix_achat`, `prix_vente`, `fournisseur`

✅ **Contrôle :** 48 produits, 5 catégories, aucune valeur vide, des prix numériques.

**TODO A4 (mini-analyse).** Ajoutez une colonne `taux_marge_catalogue = (prix_vente − prix_achat) / prix_vente`, puis un **tableau croisé dynamique** : taux de marge moyen par catégorie. Quelle catégorie a la marge la plus faible ? Notez-le : vous en aurez besoin plus tard.

## Tâche B — Les objectifs 2026 (`objectifs_2026.xlsx`)

Le fichier est au format « large » : un mois par colonne. Une base de données et Power BI veulent **une ligne par pays et par mois**.

**TODO B1.** Importez la feuille avec Power Query, retirez le titre, la ligne `TOTAL` et la colonne `Total`.

**TODO B2.** Transformez le tableau pour obtenir les colonnes `pays`, `ville`, `mois`, `objectif_ca`.
- 💡 cherchez la commande qui fait l'inverse d'un tableau croisé dynamique ;
- 💡 `mois` doit être une **vraie date** (le 1er jour du mois, en 2026). Une colonne personnalisée en langage M peut le faire : demandez de l'aide à l'IA (prompt dans `docs/prompts_ia.md`).

✅ **Contrôle :** 72 lignes (6 villes × 12 mois).

## Tâche C — Exporter vers le projet

**TODO C1.** Enregistrez chaque table en **CSV UTF-8** :
- `data/processed/produits_clean.csv`
- `data/processed/objectifs_2026_long.csv`

> ⚠️ Un Excel en français enregistre souvent les CSV avec des **points-virgules**. Si c'est votre cas, utilisez la variante `DELIMITER ';'` prévue (en commentaire) dans `02_sql/02_charger_donnees.sql`.

🆘 *Bloqué ?* `python scripts/sorties_excel_equivalent.py` produit les deux fichiers pour que vous puissiez continuer. Revenez ensuite faire l'étape dans Excel : c'est elle qui compte.

## Tâche D — (après l'étape SQL) Le contrôle croisé

**TODO D1.** Ouvrez `data/processed/ventes.csv` (produit par le script SQL 08) dans Excel et retrouvez, avec un tableau croisé dynamique, le **CA net par année**. Vous devez obtenir les chiffres de contrôle du README.
