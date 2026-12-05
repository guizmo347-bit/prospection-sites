---
name: trouver-commerces
description: Trouve des commerces sans site internet (restaurants, cafés/matcha bars/salons de thé, artisans du bâtiment, artisans de bouche) dans une ville, à partir d'OpenStreetMap, gratuitement et sans clé API ; ou, quand l'utilisateur le demande, des commerces qui ont déjà un site à refaire (mode refonte). À utiliser quand l'utilisateur veut prospecter, chercher des commerces sans site ou des sites à refaire, ou dresser une liste de prospects dans une ville ou un quartier.
---

# Trouver des commerces sans site internet

## Outil
Deux versions du même script, dans `scripts/` (dossier de ce skill). Elles produisent le même CSV :
- **Windows** : `trouver_commerces.ps1` (PowerShell, déjà présent dans Windows, **rien à installer**) ;
- **Mac / Linux** : `trouver_commerces.py` (Python 3, bibliothèque standard uniquement).

Lancer depuis le dossier de travail de l'utilisateur (le CSV y sera créé).

Windows (fonctionne aussi depuis Git Bash) :
```bash
powershell -NoProfile -ExecutionPolicy Bypass -File "<dossier du skill>/scripts/trouver_commerces.ps1" -Categorie <cat> -Ville "<ville>" [-Rayon 3000] [-Out fichier.csv] [-Refonte]
```

Mac / Linux :
```bash
python3 "<dossier du skill>/scripts/trouver_commerces.py" --categorie <cat> --ville "<ville>" [--rayon 3000] [--out fichier.csv] [--refonte]
```

### Mode refonte (`-Refonte` / `--refonte`)
Seulement quand l'utilisateur le demande (« cherche des sites à refaire », `/prospecter ... refonte`).
Le script garde alors **uniquement** les commerces qui ont un site dans OSM (hors chaînes), avec
`offre` = `refonte` et l'adresse du site dans `site_actuel`. Sans cette option, rien ne change :
on cherche les commerces sans site.

### Le CSV existant est complété, jamais écrasé
Si `prospects-<cat>-<ville>.csv` existe déjà, le script y **ajoute** les nouveaux commerces et
garde les lignes présentes telles quelles (statut, notes, ajouts manuels). Même fiche OSM, ou
même nom et même adresse = même commerce. On peut donc relancer une recherche, ou faire une recherche refonte
dans la même ville, sans perdre le suivi.

Si le script PowerShell échoue sous Windows et que Python est installé (`python` ou `py`), essayer
la version Python. Si une erreur persiste, montrer le message exact à l'utilisateur.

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
  ou utiliser un rayon (`-Rayon 1500` / `--rayon 1500`) pour éviter des centaines de résultats.
- Si Overpass répond « timeout » ou « 429 », le script essaie d'autres serveurs ; sinon
  attendre une minute et relancer.
- Le script exclut d'office : commerces sans nom, chaînes/franchises (`brand`),
  commerces fermés (`disused`), et, hors mode refonte, ceux qui ont déjà un site renseigné dans OSM.
- Un commerce précis manque à la liste ? Utiliser le skill **ajouter-commerce** (`/ajouter`).

## Résultat
Un CSV (séparateur `;`, ouvrable dans Excel) trié par `score` décroissant : le
téléphone, les horaires, l'adresse et une présence sur les réseaux sociaux augmentent le score.
Colonnes de suivi en fin de ligne : `source` (`osm` ou `manuel`), `offre` (`creation` ou
`refonte`), `site_actuel`, `audit`.

Le script affiche un résumé JSON : `trouves`, `ajoutes` (nouveaux dans le CSV), `deja_presents`,
`total_fichier`. Présenter à l'utilisateur un tableau des 10 meilleurs nouveaux prospects (nom,
type, adresse, téléphone, et site actuel en mode refonte) et le chemin du CSV.

## Important
OSM est incomplet : « pas de site dans OSM » ne veut PAS dire « pas de site ».
Toujours enchaîner avec le skill **verifier-presence-web** avant de démarcher. En mode refonte,
c'est lui qui audite chaque site et garde seulement ceux qui méritent d'être refaits.
