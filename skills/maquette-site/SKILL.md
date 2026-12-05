---
name: maquette-site
description: Génère une maquette de site vitrine de 5 pages pour un commerce réel (restaurant, café, matcha bar, bar, fromagerie, épicerie fine, caviste, boucherie, boulangerie, artisan du bâtiment ou d'art), avec une vraie identité visuelle conçue par le skill Hallmark et un plan de pages propre à chaque famille de commerce, navigable en local et prête à publier gratuitement (Netlify, GitHub Pages, Cloudflare Pages). À utiliser dès que l'utilisateur veut créer une maquette, un site de démonstration ou un site vitrine pour un commerce, même s'il ne cite pas Hallmark.
---

# Maquette de site 5 pages, conçue avec Hallmark

Trois sources, chacune pour ce qu'elle sait faire :
- **la fiche de famille** (`familles/*.md` de ce skill) dit *quoi* mettre sur chaque page : sections,
  bouton principal, formulaire, thèmes autorisés. Ces plans ont été validés par l'utilisateur :
  les suivre tels quels ;
- **Hallmark** (skill `hallmark`, installé à part) décide de la *forme* : identité, mise en page, contrôle qualité ;
- **ce skill** apporte les faits du commerce, les garde-fous de prospection et la publication.

Pourquoi : une maquette qui ressemble à un modèle générique ne vend pas, le commerçant doit
reconnaître *son* commerce dès le premier écran. Mais un plan de pages stable par famille évite
de tout réinventer à chaque prospect et garantit qu'il ne manque rien (horaires, formulaire, carte).

## Déroulé

1. Préparer (section 0) et rassembler les faits (section 1).
2. Détecter la famille et le sous-type (section 2), lire sa fiche.
3. Choisir le thème parmi ceux de la famille (section 3).
4. Construire l'**accueil** avec Hallmark, parcours complet (section 4).
5. **Verrouiller le style** dans `design.md` (section 5).
6. Construire les **4 autres pages** dans ce style, selon la fiche (section 6).
7. Contrôler les 5 pages (section 9).

## 0. Préparer

1. **Hallmark** apparaît dans la liste des skills sous le nom `hallmark`. S'il n'y est pas,
   prévenir l'utilisateur et suivre la méthode de secours (section 11).
2. **Node.js** sert aux scripts de Hallmark (`theme.mjs`, `sloplint.mjs`). Tester `node --version`.
   Sous Windows, si `node` est introuvable alors qu'il vient d'être installé, la session l'a lancé
   avant la mise à jour du chemin : préfixer la commande, en PowerShell,
   `$env:Path = "C:\Program Files\nodejs;" + $env:Path`. Sans Node, Hallmark se fait à la main ;
   le dire dans le récapitulatif.
3. Lire `offre.md` à la racine du dossier de travail s'il existe : il donne le nom du pied de page.

## 1. Rassembler les faits

Depuis la ligne du CSV et les `notes` de vérification web : nom, adresse, téléphone, horaires
(`opening_hours` OSM), coordonnées GPS, type, réseaux, note et nombre d'avis, spécialités, et
pour un artisan les certifications et la zone. Si des infos importantes manquent, faire une ou
deux recherches web ciblées (carte, produits, prestations, devanture).

Aucun chiffre, avis, nom, date ou certification inventé : ce qui n'est pas trouvé reste absent,
ou figure dans un commentaire HTML `[à confirmer]`.

**Refonte** (`offre` = `refonte` dans le CSV) : le site actuel (`site_actuel`) est la meilleure
source. Y reprendre la carte, les prix, les horaires, les prestations et les textes de présentation :
ce sont des faits donnés par le commerce, ils remplacent les « prix indicatifs ». Le plan des pages
reste celui de la famille. La maquette doit corriger les défauts relevés dans `audit` (lisible sur
mobile, infos à jour, bouton d'appel...) : ce sont eux que la trame d'appel mettra en avant. Les
photos du site actuel appartiennent au commerce : règle de la version privée (section 7).

## 2. Famille et sous-type

| Commerce | Fiche | Catégorie de recherche |
|---|---|---|
| Restaurant, brasserie, bar à tapas, café, matcha bar, salon de thé, bar | `familles/restauration.md` | `restaurant`, `cafe` |
| Fromagerie, épicerie fine, caviste, boucherie, charcuterie, boulangerie, pâtisserie | `familles/epicerie-fine.md` | `artisan-bouche` |
| Plombier, électricien, couvreur, maçon, peintre, serrurier, menuisier, ébéniste... | `familles/artisans.md` | `artisan` |

Lire la fiche en entier. Le sous-type change certains points (un café n'a pas de réservation,
un métier d'art a droit au thème `atelier`) : les appliquer.

## 3. Choisir le thème

Le thème se choisit **dans la liste de la fiche**, jamais en dehors.
1. Lire `.hallmark/log.json` à la **racine du dossier de travail** (pas dans la maquette), s'il existe.
2. Écarter le thème de la maquette précédente, pour que deux prospects à la suite n'aient pas le même site.
3. Parmi les autres, prendre celui qui va le mieux au commerce : l'ambiance de la devanture, la
   couleur dominante, le public. Le fichier `references/themes/<slug>.md` de Hallmark et son
   image `<slug>.jpg` décrivent chaque thème.
4. Le donner à Hallmark par son nom : il le construit tel quel (« by request »).

## 4. L'accueil, avec Hallmark

Invoquer le skill `hallmark` avec une demande qui **répond déjà à ses quatre questions**
(matière, public, action, ton) : il construit alors sans interroger l'utilisateur. Modèle :

```
Page d'accueil de <Nom>, <sous-type> au <adresse>, <ville>. Thème : <slug>.
Mot d'action : <book | visit | hire, donné par la fiche>. Bouton principal : <celui de la fiche>.
Matière : <faits réels : spécialités, note Google X/5 (N avis), horaires, quartier, ambiance>.
Photos : <section 7 : photos libres de Hallmark | photos fournies dans assets/img/>.
Absent : <ce qu'on n'a pas : avis nommés, logo, chiffres, certifications non vérifiées...>.
Public : <habitants du quartier, bureaux du midi, propriétaires, touristes...>.
Sections, dans cet ordre : <les sections « Accueil » de la fiche, pour ce sous-type>.
Construire dans maquettes/<slug>/index.html, HTML et CSS statiques, sans framework.
Journal : --log <dossier de travail>/.hallmark/log.json
```

Hallmark suit son parcours complet (encart des choix, héros d'abord, contrôle). Il a la main sur
la mise en page, l'ordre visuel et le traitement des photos. Il garde les sections de la fiche,
le socle commun (section 8) et les garde-fous (section 10).

## 5. Verrouiller le style

Une fois l'accueil validé par le contrôle, demander à Hallmark **« lock the system »**. Il écrit
`maquettes/<slug>/design.md` à partir de `tokens.css` : couleurs, typos, espacements, boutons,
traitement des photos. Tant que ce fichier existe, Hallmark ne tire plus de thème et toutes les
pages partagent ce système.

## 6. Les 4 autres pages

Ne pas relancer Hallmark en entier pour chaque page : ce serait quatre fois plus long, avec le
risque que la navigation ou le style dérivent. Construire chaque page **dans le système de
`design.md`**, en réutilisant `tokens.css`, `base.css` et `style.css` de l'accueil :
- même navigation, même pied de page, mêmes boutons, mêmes cadres photo ;
- les sections de la fiche pour cette page, dans les compositions que l'accueil a établies ;
- un nouvel élément propre à une page (tableau des horaires, liste de prix, formulaire) se
  dessine avec les tokens existants. S'il faut vraiment une variante, l'ajouter à `design.md`
  dans une section `## Variants` plutôt que d'improviser un style local.

## 7. Photos : version publiable ou version privée

- **Par défaut, photos libres** : Hallmark place des photos de sa bibliothèque
  (`theme.mjs photos "<sujet>"`), créditées en pied de page. La maquette est **publiable** sur
  Netlify pour le lien du SMS.
- **Version privée avec les photos du commerce** (Google, Instagram, Privateaser...) : seulement
  si l'utilisateur le demande, après lui avoir rappelé que ces photos appartiennent au commerce.
  Cette version se **montre en rendez-vous ou en partage d'écran, et ne se publie pas** sans
  l'accord du commerçant. Ajouter dans le `<head>` de chaque page
  `<!-- PHOTOS : celles du commerce, ne pas publier sans son accord -->` et créditer
  « Photographies : <Nom> » en pied de page.

Garder les mêmes noms de fichiers dans `assets/img/` (`devanture.jpg`, `plat-1.jpg`,
`chantier-1-avant.jpg`...) : on passe d'une version à l'autre en remplaçant les fichiers.

## 8. Socle commun aux 3 familles

Ces éléments sont présents quelle que soit la mise en page, parce que la prospection et la
publication en dépendent :

- **Navigation** identique sur les 5 pages : logo, 4 liens, le bouton principal de la fiche, et
  « Appeler » (`tel:+33...`) visible sur mobile. Liens **relatifs** (`index.html`, jamais `/`)
  pour fonctionner en double-clic.
- **Pied de page** identique : adresse, horaires résumés, téléphone, réseaux, mentions légales
  (« SIRET à compléter »), crédits photos, « Site réalisé par <nom de offre.md> ».
- **JSON-LD** dans l'accueil (`Restaurant`, `BarOrPub`, `CafeOrCoffeeShop`, `Bakery`,
  `FoodEstablishment`, `Store`, `Plumber`, `Electrician`, `HomeAndConstructionBusiness`...) avec
  l'adresse, la position GPS, le téléphone et les horaires réels.
- **Titres et méta-descriptions** uniques par page, avec le métier et la ville.
- **Contact** :
  - tableau des horaires, chaque ligne avec `data-day` (1 = lundi … 7 = dimanche), converti depuis
    l'OSM (`Mo-Fr 09:00-19:00`) ;
  - carte OSM en `iframe` sur les vraies coordonnées (bbox = lat ± 0,003 / lon ± 0,005,
    `marker=lat,lon`) ;
  - le formulaire de la fiche, en Netlify Forms : `name`, `method="POST"`, `data-netlify="true"`,
    `netlify-honeypot="bot-field"`, le champ caché `form-name`, des `label` liés et `autocomplete`.
- **Galerie** : chaque cadre porte la classe `ph`, et la page contient
  `<div class="lightbox" aria-hidden="true"><img alt=""></div>`.
- **Script** : copier `template/assets/script.js` de ce skill dans `assets/`. Il gère le menu mobile
  (`.menu-toggle`, `.nav-links.open`), le jour courant des horaires (`.hours tr[data-day]`), la
  galerie (`.gallery .ph img`, `.lightbox`) et l'année (`.year`). Garder ces classes dans le HTML.

## 9. Vérifier

1. `node <dossier de hallmark>/scripts/sloplint.mjs maquettes/<slug>/*.html --render` : corriger
   chaque `FAIL`. Si le contrôle visuel ne tourne pas (« no puppeteer-core found »), proposer
   `npm i -g puppeteer-core` ; en attendant, contrôle statique seul et rendu dans le navigateur.
2. Ouvrir `index.html` (`start` sous Windows, `open` sur Mac), en largeur ordinateur (1280 px) et
   mobile (390 px). Pour un aperçu local, préférer `file://` : le petit serveur Python tronque
   parfois les grosses photos.
3. Vérifier que les 5 pages se lient entre elles, que les images existent, que chaque section de
   la fiche est présente et que le formulaire a les bons champs (obligatoires compris).

## 10. Garde-fous (obligatoires)

- Garder `<meta name="robots" content="noindex, nofollow">` et un bandeau `.demo-banner`
  « Maquette de démonstration réalisée pour <Nom>. Ce site n'est pas encore officiel. ».
  La maquette ne doit être ni indexée, ni prise pour le site officiel avant l'accord du commerçant.
- Prix inventés : toujours le commentaire `<!-- PRIX INDICATIFS À VALIDER -->`.
- Rien dans `maquettes/<slug>/` qui ne doive être publié : le journal `.hallmark/` va à la
  racine du dossier de travail, pas de `launch.json`. `trame-appel.md` se retire avant publication.

## 11. Secours sans Hallmark

Copier le dossier `template/` de ce skill dans `maquettes/<slug>/` et réécrire **tout** le contenu
en suivant la fiche de famille et les sections 1, 8 et 10. Choisir l'ambiance avec
`<html data-theme="restaurant|cafe|artisan">` et ajuster `--primary` et `--accent`. Contrôler
qu'il ne reste rien de l'exemple : `grep -ril "kōcha\|kocha\|02 40 00 00 00" maquettes/<slug>/`.

## 12. Publier gratuitement

- **Netlify Drop**, le plus simple : https://app.netlify.com/drop. Glisser le dossier de la
  maquette (sans `trame-appel.md`), le lien est immédiat. Avec un compte gratuit, renommer en
  `<slug>.netlify.app`. Les formulaires (photos comprises) fonctionnent tels quels.
- **Cloudflare Pages** ou **GitHub Pages**, aussi gratuits. Le formulaire passe alors par
  Formspree : remplacer `data-netlify` par `action="https://formspree.io/f/<id>"`.
- **Version privée** (photos du commerce) : ne pas publier, la montrer depuis l'ordinateur.

Une fois le site vendu : retirer le bandeau et la balise `noindex`, compléter les mentions légales
(SIRET, hébergeur) et brancher le nom de domaine du client.

## Sortie

Donner à l'utilisateur :
- le dossier de la maquette et le lien vers les 5 pages ;
- la famille, le sous-type et le thème choisi, avec la raison en une phrase ;
- la version des photos (libres et publiable, ou privée et à ne pas publier) ;
- le résultat du contrôle (`sloplint`), en précisant ce qui n'a pas pu tourner ;
- ce qui reste **à valider** avec le commerçant : prix indicatifs, textes `[à confirmer]`,
  horaires douteux, garanties non vérifiées.

Proposer ensuite d'enchaîner avec **trame-appel**.
