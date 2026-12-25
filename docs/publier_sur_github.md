# Publier le projet sur GitHub

Un projet qui reste sur votre ordinateur ne prouve rien à un recruteur. Sur GitHub, il devient **une pièce de portfolio** : le code, la démarche et les résultats sont visibles en un clic.

## 1. Préparer (une seule fois)
- Installer Git : <https://git-scm.com/downloads>
- Se présenter à Git :
  ```bash
  git config --global user.name "Votre Nom"
  git config --global user.email "vous@exemple.com"
  ```
- Créer un compte sur <https://github.com>

## 2. Vérifier ce qui NE doit PAS partir
Le fichier `.gitignore` exclut déjà : mots de passe (`.env`), environnements virtuels, fichiers temporaires d'Excel (`~$*.xlsx`) et de Jupyter.
**Règle d'or : jamais de mot de passe ni de donnée personnelle réelle dans un dépôt.** Ici, la connexion PostgreSQL est lue dans une variable d'environnement (voir `.env.example`).

## 3. Créer le dépôt local et faire des commits par étape
Depuis la racine du projet, dans le terminal de VS Code :

```bash
git init
git branch -M main

git add README.md .gitignore requirements.txt .env.example 00_brief docs scripts data/raw
git commit -m "Cadrage du projet et données brutes"

git add 01_excel data/processed/produits_clean.csv data/processed/objectifs_2026_long.csv
git commit -m "Excel : nettoyage du catalogue et des objectifs (Power Query)"

git add 02_sql
git commit -m "SQL : modèle en étoile, contrôles qualité et analyses"

git add 03_python images data/processed
git commit -m "Python : chiffrage des causes et segmentation RFM"

git add 04_powerbi
git commit -m "Power BI : tableau de bord 3 pages"

git add 05_rapport
git commit -m "Synthèse et recommandations"
```
> Des commits petits et bien nommés racontent votre démarche. Un seul commit « projet final » ne raconte rien.

## 4. Envoyer sur GitHub
1. Sur github.com : **New repository** → nom `sokoplus-analyse-ventes` → *Public* → **ne pas** cocher « Add a README » → *Create repository*.
2. Copier l'adresse proposée, puis :
   ```bash
   git remote add origin https://github.com/VOTRE-COMPTE/sokoplus-analyse-ventes.git
   git push -u origin main
   ```
   (Avec le GitHub CLI : `gh repo create sokoplus-analyse-ventes --public --source=. --push`)

## 5. Soigner la vitrine
- **About** (roue dentée à droite) : une phrase de description + sujets : `data-analysis` `sql` `postgresql` `python` `power-bi` `excel` `portfolio`.
- **Épingler** le dépôt sur votre profil (*Customize your pins*).
- Ajouter les captures du tableau de bord dans `images/` et vérifier qu'elles s'affichent dans le README.
- Partager le lien sur LinkedIn avec 3 lignes : la question, ce que vous avez trouvé, les outils.

## 6. Mettre à jour ensuite
```bash
git status            # qu'est-ce qui a changé ?
git add .
git commit -m "Ajoute les captures du dashboard"
git push
```
