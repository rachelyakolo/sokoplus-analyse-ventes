# Les prompts IA du projet

L'IA (Claude, ChatGPT, Copilot…) accélère chaque étape. Trois règles d'un analyste senior :

1. **Donner le contexte** : noms exacts des colonnes, outil, version, langue des paramètres régionaux.
2. **Demander une explication**, pas seulement du code : on doit pouvoir défendre chaque ligne devant un manager.
3. **Toujours vérifier** : un total de contrôle, un cas testé à la main. L'IA écrit le premier jet, l'analyste signe le résultat.

> ⚠️ Ne jamais coller de données clients réelles (noms, e-mails, téléphones) dans un assistant IA public : on décrit la **structure**, pas le contenu.

## Cadrage
> « Je suis data analyst dans une entreprise de distribution. La Directrice commerciale m'écrit : [coller le message]. Reformule sa demande en 5 questions d'analyse mesurables, et propose pour chacune l'indicateur et le découpage (pays, canal, période…) qui permettraient d'y répondre. »

## Excel / Power Query
> « Dans Power Query (Excel, paramètres français), ma colonne de prix contient du texte comme `"1 234,50 $"`. Donne-moi les étapes, et le code M équivalent, pour la convertir en nombre décimal. »

> « En Power Query, j'ai une colonne texte avec les mois abrégés en français (Janv, Févr, Mars…). Écris une colonne personnalisée en M qui renvoie le 1er jour du mois en 2026. »

## SQL
> « PostgreSQL. Table `raw.commandes(date_commande TEXT)` qui contient des dates au format `2026-03-15` et d'autres au format `15/03/2026`. Écris l'expression qui convertit les deux en DATE, avec une expression régulière. »

> « PostgreSQL. Tables `clean.fact_ventes(client_id, ca_net, date_commande)`. Écris une requête avec des fonctions de fenêtrage qui calcule combien de clients représentent 80 % du CA 2026 (loi de Pareto). Commente chaque étape. »

> « Relis ma requête SQL suivante comme un analyste senior : erreurs possibles, doubles comptages, performance, lisibilité. [coller la requête] »

## Python
> « J'ai un DataFrame pandas `df` avec les colonnes `pays`, `canal`, `trimestre`, `montant_remise`, `ca_brut`. Écris le code Plotly Express d'une heatmap du taux de remise (somme des remises / somme du CA brut) avec les couples pays–canal en lignes et les trimestres en colonnes, valeurs affichées en %. »

> « Écris une fonction pandas qui calcule, pour chaque ligne de vente 2026, l'excédent de remise par rapport au taux de remise moyen 2025 du même canal, en montant (USD), sans valeurs négatives. »

> « À partir d'un DataFrame de ventes (client_id, commande_id, date_commande, ca_net), écris en pandas un calcul RFM avec une date de référence au 01/01/2027, des scores de 1 à 5 par quintiles (5 = meilleur), et une fonction qui attribue les segments Champions, Fidèles, À potentiel, À risque, Perdus. Explique chaque règle. »

## Power BI
> « Dans Power BI, j'ai une table Ventes (ca_net, marge_brute, date_commande) et une table Date marquée comme table de dates. Écris les mesures DAX : taux de marge, taux de marge de l'année précédente et écart en points. Explique pourquoi utiliser DIVIDE. »

> « Je construis un rapport Power BI pour une Directrice commerciale. Question : pourquoi la marge baisse alors que le CA monte. Propose la disposition de 3 pages (visuels, champs, ordre de lecture en Z) en restant sobre : 6 visuels maximum par page. »

## Restitution et GitHub
> « Voici mes résultats chiffrés [coller les tableaux]. Rédige pour une Directrice commerciale une synthèse de 5 lignes maximum : constat, 2 causes chiffrées, 3 recommandations actionnables. Ton factuel, sans jargon. »

> « Voici l'arborescence de mon projet et mes résultats. Rédige le README.md GitHub d'un projet de portfolio data analyst : contexte, question, outils, architecture, résultats clés, comment reproduire. Style professionnel, en français. »
