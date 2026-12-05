---
description: Liste les commandes et les skills du plugin prospection-sites, avec une explication rapide
argument-hint: "[commande ou skill]"
---

Affiche l'aide du plugin **prospection-sites**. N'exécute rien, ne lis aucun fichier : recopie
simplement le texte ci-dessous, tel quel, en français.

Si `$ARGUMENTS` nomme une commande ou un skill (ex. `ajouter`, `refonte`, `maquette`), n'affiche
que la partie qui le concerne, puis ajoute 2 ou 3 lignes d'explication et un exemple.

---

# Aide : prospection-sites

Trouver des commerces sans site (ou avec un site à refaire), leur préparer une maquette de site,
puis les appeler avec une trame toute prête.

## Les commandes
| Commande | À quoi elle sert |
|---|---|
| `/prospecter <catégorie> <ville>` | La chaîne complète : recherche des commerces sans site → vérification sur le web → vous choisissez un commerce → maquette → trame d'appel |
| `/prospecter <catégorie> <ville> refonte` | Pareil, mais pour des commerces qui **ont déjà un site** : chaque site est noté sur 10, on garde ceux qui méritent d'être refaits |
| `/ajouter "<nom>" <ville> [lien]` | Ajoute au CSV un commerce que vous connaissez, puis le vérifie aussitôt (et audite son site s'il en a un). Le lien peut être son site, sa page Facebook/Instagram ou sa fiche Google |
| `/maquette "<nom>" <ville>` | Maquette de site 5 pages + trame d'appel pour un commerce précis |
| `/trame "<nom>"` | Régénère seulement la trame d'appel d'un commerce |
| `/prospection-sites:help [sujet]` | Cette aide |

Catégories : `restaurant`, `cafe` (cafés, salons de thé, matcha, bubble tea), `artisan`,
`artisan-bouche` (boulangerie, boucherie, fromagerie, épicerie fine, caviste…), `tout`.

## Les skills (utilisés par les commandes, ou en parlant normalement)
| Skill | Ce qu'il fait |
|---|---|
| `trouver-commerces` | Cherche dans OpenStreetMap (gratuit) les commerces d'une ville et les range dans `prospects-<catégorie>-<ville>.csv`. Relancer une recherche complète le fichier sans rien écraser |
| `ajouter-commerce` | Ajoute à la main un commerce au bon CSV, en complétant adresse, téléphone et horaires quand OpenStreetMap les connaît |
| `verifier-presence-web` | Vérifie sur le web si le commerce a vraiment un site, note ses avis et points forts, audite le site s'il existe, et met à jour `statut` (`a_appeler` ou `ecarte`) |
| `maquette-site` | Construit un site vitrine de 5 pages selon la famille du commerce (restauration, épicerie fine, artisans), avec une identité visuelle conçue par Hallmark |
| `trame-appel` | Rédige le script d'appel : accroche, questions, présentation de la maquette, réponses aux objections, SMS de suivi |

## Bon à savoir
- Vos prix et votre nom sont demandés une seule fois, puis gardés dans `offre.md`.
- Le CSV s'ouvre dans Excel : gardez le séparateur `;` et enregistrez en « CSV UTF-8 ».
- On peut aussi parler normalement : « trouve-moi des fromageries sans site à Lyon »,
  « ajoute la boulangerie Martin à Nantes », « refais la trame du Bar du Marché ».
- Pour publier une maquette : https://app.netlify.com/drop, puis glisser le dossier de la maquette.
