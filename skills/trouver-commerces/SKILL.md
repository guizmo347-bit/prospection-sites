---
name: trouver-commerces
description: Trouve des commerces sans site internet (restaurants, cafés/matcha bars/salons de thé, artisans du bâtiment, artisans de bouche) dans une ville, à partir d'OpenStreetMap, gratuitement et sans clé API. À utiliser quand l'utilisateur veut prospecter, chercher des commerces sans site, ou dresser une liste de prospects dans une ville ou un quartier.
---

# Trouver des commerces sans site internet

## Outil
Le script `scripts/trouver_commerces.py` (dans le dossier de ce skill) interroge
OpenStreetMap (Nominatim + Overpass). Il n'utilise que la bibliothèque standard Python.

Lancer depuis le dossier de travail de l'utilisateur (le CSV y sera créé) :

```bash
python "<dossier du skill>/scripts/trouver_commerces.py" --categorie <cat> --ville "<ville>" [--rayon 3000] [--out fichier.csv]
```

Sous Windows, si `python` n'existe pas, essayer `py`. Si aucun des deux n'est
installé, dire à l'utilisateur d'installer Python depuis python.org (gratuit, cocher
« Add Python to PATH »), ou à défaut d'utiliser `curl` sur l'API Overpass à la main.

### Catégories
| Catégorie | Contenu |
|---|---|
| `restaurant` | restaurants, restauration rapide, glaciers |
| `cafe` | cafés, salons de thé, matcha bars, bubble tea, coffee shops |
| `artisan` | tous les métiers `craft=*` : plombier, électricien, menuisier, peintre, serrurier, couvreur, cordonnier… |
| `artisan-bouche` | boulangerie, pâtisserie, boucherie, fromagerie, chocolatier, caviste… |
| `tout` | tout ce qui précède |

### Conseils
- Pour une grande ville, cibler un arrondissement ou un quartier (`"Lyon 3e Arrondissement"`)
  ou utiliser `--rayon 1500` pour éviter des centaines de résultats.
- Si Overpass répond « timeout » ou « 429 », le script essaie d'autres serveurs ; sinon
  attendre une minute et relancer.
- Le script exclut d'office : commerces sans nom, chaînes/franchises (`brand`),
  commerces fermés (`disused`), et ceux qui ont déjà un site renseigné dans OSM.

## Résultat
Un CSV (séparateur `;`, ouvrable dans Excel) trié par `score` décroissant : le
téléphone, les horaires, l'adresse et une présence sur les réseaux sociaux augmentent le score.

Le script affiche un résumé JSON. Présenter à l'utilisateur un tableau des 10 meilleurs
prospects (nom, type, adresse, téléphone) et le chemin du CSV.

## Important
OSM est incomplet : « pas de site dans OSM » ne veut PAS dire « pas de site ».
Toujours enchaîner avec le skill **verifier-presence-web** avant de démarcher.
