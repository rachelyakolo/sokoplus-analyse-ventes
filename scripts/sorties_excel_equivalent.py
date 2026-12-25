"""
Filet de sécurité : reproduit en Python les transformations Power Query
de l'étape Excel (01_excel/GUIDE_EXCEL.md), pour obtenir les deux fichiers
attendus dans data/processed/ si l'on veut sauter l'étape Excel.

Usage :  python scripts/sorties_excel_equivalent.py
"""
from pathlib import Path
import pandas as pd

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "data" / "processed"
OUT.mkdir(parents=True, exist_ok=True)

# --- Catalogue produits ------------------------------------------------------
p = pd.read_excel(ROOT / "01_excel" / "produits_brut.xlsx", header=3)
p.columns = ["produit_id", "nom_produit", "categorie", "prix_achat", "prix_vente", "fournisseur"]
p["nom_produit"] = p["nom_produit"].str.strip()
canon = {c.lower(): c for c in ["Alimentaire", "Boissons", "Hygiène & Entretien", "Petit électroménager", "Électronique"]}
p["categorie"] = p["categorie"].str.strip().str.lower().map(canon)
p["categorie"] = p["categorie"].fillna("Électronique")  # confirmé par le service Achats
for c in ["prix_achat", "prix_vente"]:
    p[c] = (p[c].str.replace("$", "", regex=False).str.replace(" ", "", regex=False)
                .str.replace(",", ".", regex=False).astype(float))
p = p.drop_duplicates()
p.to_csv(OUT / "produits_clean.csv", index=False)

# --- Objectifs 2026 : format large -> format long (Unpivot) -------------------
mois = ["Janv", "Févr", "Mars", "Avr", "Mai", "Juin", "Juil", "Août", "Sept", "Oct", "Nov", "Déc"]
o = pd.read_excel(ROOT / "01_excel" / "objectifs_2026.xlsx", header=2)
o = o[o["Pays"] != "TOTAL"]
o = o.melt(id_vars=["Pays", "Ville"], value_vars=mois, var_name="mois", value_name="objectif_ca")
o["mois"] = o["mois"].map({m: f"2026-{i + 1:02d}-01" for i, m in enumerate(mois)})
o.columns = ["pays", "ville", "mois", "objectif_ca"]
o.sort_values(["pays", "mois"]).to_csv(OUT / "objectifs_2026_long.csv", index=False)

print(f"produits_clean.csv : {len(p)} produits | objectifs_2026_long.csv : {len(o)} lignes")
