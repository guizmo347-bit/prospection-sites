---
name: maquette-site
description: Génère une maquette de site vitrine de 5 pages (Accueil, À propos, Carte/Prestations, Galerie/Réalisations, Contact) pour un commerce réel (restaurant, café, matcha bar, salon de thé, artisan), avec une vraie identité visuelle conçue par le skill Hallmark, navigable en local et prête à publier gratuitement (Netlify, GitHub Pages, Cloudflare Pages). À utiliser dès que l'utilisateur veut créer une maquette, un site de démonstration ou un site vitrine pour un commerce, même s'il ne cite pas Hallmark.
---

# Maquette de site 5 pages, conçue avec Hallmark

Le design est confié au skill **Hallmark** (installé à part, dans les skills de l'utilisateur) :
c'est lui qui choisit l'identité (couleurs, typographies, mise en page) et qui contrôle la qualité.
Ce skill-ci apporte ce que Hallmark ne sait pas : les **faits du commerce**, le **contenu des 5 pages**,
les **garde-fous de prospection** (bandeau, noindex, aucun fait inventé) et la **publication**.

Pourquoi Hallmark : une maquette qui ressemble à un modèle générique ne vend pas. Le commerçant
doit reconnaître *son* commerce dès le premier écran. Hallmark donne aussi une identité différente
à chaque maquette, ce qui évite que deux prospects voient le même site.

## 0. Préparer

1. **Hallmark est-il disponible ?** Il apparaît dans la liste des skills sous le nom `hallmark`.
   S'il n'y est pas, prévenir l'utilisateur, puis suivre la méthode de secours (section 8).
2. **Node.js** sert aux scripts de Hallmark (`theme.mjs`, `sloplint.mjs`). Tester `node --version`.
   Sous Windows, si `node` est introuvable alors qu'il vient d'être installé, la session l'a
   souvent lancé avant la mise à jour du chemin. Le préfixer pour la commande, en PowerShell :
   `$env:Path = "C:\Program Files\nodejs;" + $env:Path`. Sans Node, Hallmark se fait à la main
   (thème choisi dans `themes/index.json`, `deal: manual`). Le dire dans le récapitulatif.
3. Lire `offre.md` à la racine du dossier de travail s'il existe : il donne le nom à mettre en pied de page.

## 1. Rassembler les faits

Depuis la ligne du CSV et les `notes` de vérification web : nom, adresse, téléphone, horaires
(`opening_hours` OSM), coordonnées GPS, type, cuisine, réseaux, note et nombre d'avis, spécialités.
Si des infos importantes manquent, faire une ou deux recherches web ciblées (carte, prestations,
devanture, ambiance).

Hallmark n'invente jamais un chiffre, un avis ni un logo, et ce skill non plus. Ce qui n'est pas
trouvé reste absent, ou figure dans un commentaire HTML `[à confirmer]`.

## 2. Lancer Hallmark avec une demande complète

Invoquer le skill `hallmark` en lui donnant une demande qui **répond déjà à ses quatre questions**
(matière, public, action, ton). Il construit alors sans interroger l'utilisateur, ce qui garde la
prospection fluide. Le seul arrêt prévu reste la question des photos (section 3).

Modèle de demande, à remplir avec les faits réels :

```
Site vitrine de 5 pages pour <Nom>, <type> au <adresse>, <ville>.
Matière : <faits réels : spécialités, note Google X/5 (N avis), horaires, quartier, ambiance>.
Photos : <voir section 3 : photos libres de Hallmark | photos fournies dans assets/img/>.
Absent : <ce qu'on n'a pas : avis nommés, logo, chiffres...>.
Public : <habitants du quartier, étudiants, bureaux du midi, touristes...>.
Action : <appeler / réserver une table / demander un devis>.
Ton : <voir tableau ci-dessous, ou plus juste si la devanture ou l'Instagram l'indiquent>.
Construire dans maquettes/<slug>/. Pages : index.html, a-propos.html, services.html,
galerie.html, contact.html. HTML et CSS statiques, sans framework ni compilation.
```

| Commerce | Ton de départ | Action principale | Page 3 (`services.html`) | Page 4 (`galerie.html`) |
|---|---|---|---|---|
| Restaurant, brasserie, bar à tapas, pizzeria | éditorial chaleureux (bistrot, papier, grand serif) | Réserver / Appeler | « La carte » : entrées, plats, desserts, menu du midi | « Galerie » |
| Café, matcha bar, salon de thé, boulangerie, pâtisserie | doux ou éditorial, selon la devanture | Venir / Appeler | « La carte » : boissons, douceurs, formules | « Galerie » |
| Artisan (plombier, électricien, menuisier, couvreur...) | utilitaire, sobre, rassurant | Demander un devis | « Prestations » : « à partir de » ou « sur devis » | « Réalisations » |

Le ton est un point de départ. Si la devanture a une couleur forte (un auvent bordeaux, une façade
verte), la donner à Hallmark comme couleur d'ancrage.

**Hallmark conçoit une page, le site en a cinq.** Le faire travailler ainsi :
- l'**accueil** suit tout le parcours de Hallmark (tirage du thème, encart des choix, héros d'abord, contrôle) ;
- les **4 autres pages** reprennent le même système : mêmes `tokens.css`, `base.css`, `style.css`,
  même navigation et même pied de page. Seul le contenu change de composition ;
- le journal de Hallmark (`--log`) va à la **racine du dossier de travail** (`.hallmark/log.json`),
  pas dans la maquette. Ainsi, deux maquettes à la suite ne tirent pas le même thème, et le
  dossier publié reste propre.

## 3. Photos : version publiable ou version privée

Les photos font vendre, mais celles du commerce lui appartiennent. Deux cas :

- **Par défaut, photos libres** : Hallmark place des photos de sa bibliothèque
  (`theme.mjs photos "<sujet>"`), créditées en pied de page. La maquette est alors **publiable**
  sur Netlify pour le lien du SMS.
- **Version privée avec les photos du commerce** (Google, Instagram, Privateaser...) : seulement
  si l'utilisateur le demande, après lui avoir rappelé que ces photos appartiennent au commerce.
  Il doit alors savoir que cette version se **montre en rendez-vous ou en partage d'écran, et ne se
  publie pas** sans l'accord du commerçant. Ajouter dans le `<head>` de chaque page le commentaire
  `<!-- PHOTOS : celles du commerce, ne pas publier sans son accord -->`, et créditer
  « Photographies : <Nom> » en pied de page.

Dans les deux cas, garder les mêmes noms de fichiers dans `assets/img/` (`devanture.jpg`,
`plat-1.jpg`...) : on passe d'une version à l'autre en remplaçant les fichiers.

## 4. Contenu et branchements à conserver

Hallmark décide de la forme. Ces éléments-là doivent être présents quelle que soit la mise en page,
parce que la prospection et la publication en dépendent :

- **Navigation et pied de page** identiques sur les 5 pages, liens **relatifs** (`index.html`,
  jamais `/`) pour fonctionner en double-clic. Un lien « Appeler » avec le vrai `tel:+33...`.
  Artisan : un lien « Devis gratuit ».
- **index.html** : accroche sur la spécialité et le quartier, les atouts réels, la note Google réelle
  si elle existe. Les avis cités sont **réels** (prénom et source) ou absents. Le JSON-LD est à jour
  (`Restaurant`, `BarOrPub`, `CafeOrCoffeeShop`, `Bakery`, `Plumber`, `Electrician`,
  `HomeAndConstructionBusiness`...), avec l'adresse, la position GPS, le téléphone et les horaires réels.
- **a-propos.html** : une histoire générale **sans fait inventé** (ni date de création, ni nom de
  fondateur, ni diplôme). Si ces faits manquent, ajouter un commentaire HTML `[à confirmer]`.
- **services.html** : la vraie carte si on la trouve. Sinon une carte type du métier avec des prix
  réalistes pour la ville, et le commentaire `<!-- PRIX INDICATIFS À VALIDER -->`.
- **galerie.html** : 6 à 8 photos, cliquables. Chaque cadre porte la classe `ph` et la page contient
  `<div class="lightbox" aria-hidden="true"><img alt=""></div>`.
- **contact.html** :
  - un tableau des horaires dont chaque ligne porte `data-day` (1 = lundi … 7 = dimanche), converti
    depuis l'OSM (`Mo-Fr 09:00-19:00`) ;
  - une carte OSM en `iframe` centrée sur les vraies coordonnées (bbox = lat ± 0,003 / lon ± 0,005,
    `marker=lat,lon`) ;
  - un formulaire Netlify : `data-netlify="true"`, `netlify-honeypot="bot-field"`, le champ caché
    `form-name`, et des objets adaptés au métier (réservation, privatisation, devis). Artisan :
    ajouter la zone d'intervention.
- **Titres et méta-descriptions** uniques par page, avec le métier et la ville.
- **Script** : copier `template/assets/script.js` de ce skill dans `assets/`. Il gère le menu mobile
  (`.menu-toggle`, `.nav-links.open`), le jour courant dans les horaires, la galerie et l'année
  (`.year`). Garder ces classes dans le HTML conçu par Hallmark.

## 5. Garde-fous (obligatoires)

- Garder `<meta name="robots" content="noindex, nofollow">` et un bandeau `.demo-banner`
  « Maquette de démonstration réalisée pour <Nom>. Ce site n'est pas encore officiel. ».
  La maquette ne doit être ni indexée, ni prise pour le site officiel avant l'accord du commerçant.
  Hallmark l'intègre dans son système, il ne le supprime pas.
- Remplacer `[Votre nom]` en pied de page par le nom de `offre.md`, s'il existe.
- Ne rien mettre dans `maquettes/<slug>/` qui ne doive pas être publié : pas de `.hallmark/`,
  pas de `launch.json`. Avant une publication, retirer `trame-appel.md` du dossier glissé sur Netlify.

## 6. Vérifier

1. Lancer `node <dossier de hallmark>/scripts/sloplint.mjs maquettes/<slug>/*.html --render`
   et corriger chaque `FAIL`. Si le contrôle visuel ne tourne pas (« no puppeteer-core found »),
   proposer à l'utilisateur `npm i -g puppeteer-core`. En attendant, faire le contrôle statique seul
   et regarder le rendu dans le navigateur.
2. Ouvrir `index.html` dans le navigateur (`start` sous Windows, `open` sur Mac). Contrôler en
   largeur ordinateur (1280 px) et mobile (390 px). Pour un aperçu local, préférer `file://` :
   le petit serveur Python tronque parfois les grosses photos.
3. Vérifier que les chemins des images existent et que les 5 pages se lient entre elles.

## 7. Publier gratuitement

- **Netlify Drop**, le plus simple : https://app.netlify.com/drop. Glisser le dossier de la maquette
  (sans `trame-appel.md`), et le lien est immédiat. Avec un compte gratuit, renommer en
  `<slug>.netlify.app`. Le formulaire fonctionne tel quel.
- **Cloudflare Pages** ou **GitHub Pages**, aussi gratuits. Le formulaire passe alors par Formspree :
  remplacer `data-netlify` par `action="https://formspree.io/f/<id>"`.
- **Version privée** (photos du commerce) : ne pas publier. La montrer depuis l'ordinateur.

Une fois le site vendu : retirer le bandeau et la balise `noindex`, compléter les mentions légales
(SIRET, hébergeur) et brancher le nom de domaine du client.

## 8. Secours sans Hallmark

Si Hallmark n'est pas installé, copier le dossier `template/` de ce skill dans `maquettes/<slug>/`
et réécrire **tout** le contenu en suivant les sections 1, 4 et 5. Choisir l'ambiance avec
`<html data-theme="restaurant|cafe|artisan">` et ajuster `--primary` et `--accent`. Contrôler qu'il ne
reste rien de l'exemple : `grep -ril "kōcha\|kocha\|02 40 00 00 00" maquettes/<slug>/`.

## Sortie

Donner à l'utilisateur :
- le dossier de la maquette et le lien vers les 5 pages ;
- l'identité choisie par Hallmark, en une phrase (thème, couleurs, typo, ce qu'on voit en premier) ;
- la version des photos (libres et publiable, ou privée et à ne pas publier) ;
- le résultat du contrôle (`sloplint`), en précisant ce qui n'a pas pu tourner ;
- ce qui reste **à valider** avec le commerçant : les prix indicatifs, les textes `[à confirmer]`,
  les horaires douteux.

Proposer ensuite d'enchaîner avec **trame-appel**.
