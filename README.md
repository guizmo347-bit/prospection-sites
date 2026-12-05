# Plugin « prospection-sites » pour Claude Code

Trouve des commerces **sans site internet** (restaurants, cafés et matcha bars, artisans),
génère une **maquette de site de 5 pages** prête à publier, puis une **trame d'appel** pour la vendre.
100 % gratuit : OpenStreetMap, recherche web de Claude, HTML statique et hébergement Netlify gratuit.

## Installation (Windows, Claude Code dans l'application de bureau)
Rien à installer : sous Windows, la recherche utilise PowerShell, déjà présent sur le système
(sur Mac et Linux, c'est Python 3 qui est utilisé, généralement déjà présent).

1. Dans une session Claude Code, taper :
   ```
   /plugin marketplace add guizmo347-bit/prospection-sites
   /plugin install prospection-sites@prospection-sites
   ```
   puis redémarrer la session. Pour récupérer une nouvelle version plus tard :
   `/plugin marketplace update prospection-sites`.
2. (Sans GitHub) On peut aussi télécharger le zip du dépôt, le dézipper et remplacer
   `guizmo347-bit/prospection-sites` par le chemin du dossier, ex. `C:\Users\<vous>\plugins\prospection-sites`.
3. **Design avec Hallmark** (recommandé) : installer le skill `hallmark` dans vos skills
   (`~/.claude/skills/hallmark`) et Node.js (https://nodejs.org). Chaque maquette reçoit alors
   sa propre identité visuelle et passe le contrôle qualité de Hallmark. Pour son contrôle
   visuel, ajouter `npm i -g puppeteer-core`. Sans Hallmark, le plugin utilise son modèle intégré.
4. Ouvrir la session sur un dossier de travail dédié, par exemple `Documents\Prospection` :
   les CSV et les maquettes y seront créés.

## Utilisation
| Commande | Rôle |
|---|---|
| `/offre` | À faire une fois : votre nom, vos prix, ce qui est inclus |
| `/prospecter cafe Nantes` | Chaîne complète : recherche → vérification → maquette → trame |
| `/prospecter restaurant "Lyon 7e Arrondissement"` | Idem, sur un arrondissement |
| `/prospecter artisan Annecy` | Plombiers, électriciens, menuisiers… |
| `/maquette "Chez Lulu" Nantes` | Maquette et trame pour un commerce précis |
| `/trame "Chez Lulu"` | Régénère seulement la trame d'appel |

Catégories : `restaurant`, `cafe` (cafés, salons de thé, matcha, bubble tea), `artisan`,
`artisan-bouche` (boulangerie, boucherie, fromagerie…), `tout`.

On peut aussi parler normalement : « trouve-moi des matcha bars sans site à Bordeaux ».

## Trois familles de maquettes
Chaque maquette suit le plan de pages de sa famille (`skills/maquette-site/familles/`), avec des
thèmes Hallmark adaptés :
| Famille | Commerces | Bouton principal | Formulaire |
|---|---|---|---|
| Restauration | restaurant, café, matcha bar, bar | Réserver (restaurant) ou Venir (café, bar) | réservation (date, heure, personnes) ou question |
| Épicerie fine | fromagerie, épicerie fine, caviste, boucherie, boulangerie | Venir | commande (téléphone obligatoire, date de retrait) |
| Artisans | bâtiment, dépannage, métiers d'art | Devis gratuit | devis (téléphone obligatoire, photos) |

L'accueil est conçu par Hallmark, puis le style est verrouillé (`design.md`) et appliqué aux 4 autres pages.

## Ce qui est produit
```
Prospection/
├── offre.md
├── prospects-cafe-nantes.csv          ← ouvrable dans Excel, colonne "statut" pour le suivi
└── maquettes/matcha-mood/
    ├── index.html  a-propos.html  services.html  galerie.html  contact.html
    ├── assets/  (style.css, script.js, img/)
    └── trame-appel.md
```
Double-cliquer sur `index.html` pour voir le site. Pour le publier : https://app.netlify.com/drop,
puis glisser le dossier de la maquette.

## À savoir
- OpenStreetMap est incomplet : certains commerces n'y figurent pas, d'autres ont un site non
  renseigné. C'est pourquoi la vérification web existe. Les villes moyennes et grandes sont
  les mieux couvertes.
- Les maquettes contiennent un bandeau « Maquette de démonstration » et ne sont pas indexées
  par Google. Ne les retirez qu'une fois le site vendu.
- Démarchage B2B : autorisé par téléphone pour une offre liée à l'activité du commerçant.
  Respectez tout refus (`statut` = `ne_pas_contacter`) et ne conservez pas le fichier indéfiniment (RGPD).
