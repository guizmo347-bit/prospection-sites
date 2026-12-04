---
name: maquette-site
description: Génère une maquette de site vitrine de 5 pages (Accueil, À propos, Carte/Prestations, Galerie/Réalisations, Contact), navigable en local et prête à publier gratuitement (Netlify, GitHub Pages, Cloudflare Pages), personnalisée pour un commerce réel (restaurant, café, matcha bar, salon de thé, artisan). À utiliser quand l'utilisateur veut créer une maquette, un site de démonstration ou un site vitrine pour un commerce.
---

# Maquette de site 5 pages

## Point de départ
Le dossier `template/` de ce skill est un site complet et fonctionnel (exemple fictif
« Maison Kōcha », un matcha bar). **Le copier** dans `maquettes/<slug-du-commerce>/` du dossier
de travail, puis réécrire **tout** le contenu. Ne jamais laisser de texte de l'exemple.

HTML et CSS purs, sans compilation ni dépendance. Garder la structure, les classes CSS,
`assets/script.js` et le comportement mobile.

## 1. Rassembler les infos
Depuis la ligne du CSV et les `notes` de vérification web : nom, adresse, téléphone, horaires,
coordonnées GPS, type, cuisine, réseaux, avis, spécialités. Si des infos importantes manquent,
faire une ou deux recherches web ciblées (carte, prestations, histoire).

## 2. Choisir l'ambiance (`<html data-theme="...">` sur les 5 pages)
| Commerce | `data-theme` | Page 3 (`services.html`) | Page 4 (`galerie.html`) |
|---|---|---|---|
| Restaurant, brasserie, pizzeria, glacier | `restaurant` | « La carte » : entrées / plats / desserts, menu du midi | « Galerie » |
| Café, matcha bar, salon de thé, coffee shop, boulangerie, pâtisserie | `cafe` | « La carte » : boissons / douceurs / formules | « Galerie » |
| Artisan (plombier, électricien, menuisier, peintre, couvreur…) | `artisan` | « Prestations » : cartes de services avec « à partir de » ou « sur devis » | « Réalisations » (avant / après) |

Ajuster les couleurs si le commerce a une identité connue (devanture, logo Instagram) en
surchargeant les variables CSS `--primary` et `--accent` dans un `<style>` du `<head>`. Garder un
contraste lisible. Changer l'emoji du favicon (🍽️, ☕, 🍵, 🔧, 🪚, 🥖…).

## 3. Adapter le contenu page par page
- **Navigation et pied de page** : identiques sur les 5 pages. Libellés adaptés au métier.
  Bouton « Appeler » avec le vrai `tel:` (format `+33…`). Pour un artisan, ajouter « Devis gratuit ».
- **index.html** : accroche spécifique (spécialité + quartier), 3 atouts, 3 avis **réels**
  (prénom + source) ou, s'il n'y en a pas, remplacer la section par « Nos engagements ».
  Badges : note Google réelle, horaires, un chiffre fort (années d'expérience, zone d'intervention…).
  Mettre à jour le JSON-LD : `Restaurant`, `CafeOrCoffeeShop`, `Bakery`, `Plumber`, `Electrician`,
  `HomeAndConstructionBusiness`…, avec adresse, géo, téléphone et horaires réels.
- **a-propos.html** : histoire plausible mais **sans faits inventés** (pas de date de création,
  de nom de fondateur ni de diplôme inventé). S'ils sont inconnus, rester général et marquer
  `[à confirmer]` dans un commentaire HTML.
- **services.html** : vraie carte ou vraies prestations si on les trouve. Sinon une carte type
  du métier avec des prix réalistes pour la ville, et un commentaire HTML
  `<!-- PRIX INDICATIFS À VALIDER -->`.
- **galerie.html** : 6 à 8 visuels.
- **contact.html** : horaires depuis `opening_hours` OSM (convertir `Mo-Fr 09:00-19:00` en
  tableau ; `data-day` 1 = lundi … 7 = dimanche), carte OSM centrée sur les coordonnées réelles
  (bbox = lat ± 0,003 / lon ± 0,005, `marker=lat,lon`), formulaire avec des objets adaptés
  (réservation / privatisation / devis). Pour un artisan, ajouter la zone d'intervention.
- **Titres et méta-descriptions** : uniques par page, avec métier + ville (référencement local).

## 4. Photos (gratuites)
Par défaut, les blocs `.ph` affichent un dégradé aux couleurs du thème avec une légende
(`data-label`). C'est propre et suffisant pour une maquette.
Pour mieux vendre, ajouter de vraies photos libres de droits :
1. Chercher sur Unsplash ou Pexels (recherche web : `site:unsplash.com matcha latte`).
2. Télécharger dans `assets/img/` avec `curl -L -o assets/img/hero.jpg "<url image>"`
   (paramètre `?w=1600` sur Unsplash pour limiter le poids).
3. Insérer `<img src="assets/img/hero.jpg" alt="description précise" loading="lazy">` dans le bloc `.ph`.
4. Créditer les photographes en pied de page.
Ne **jamais** reprendre les photos Instagram ou Google du commerce sans son accord.

## 5. Garde-fous (obligatoires)
- Garder le bandeau `.demo-banner` et `<meta name="robots" content="noindex, nofollow">` :
  la maquette ne doit pas être indexée ni prise pour le site officiel avant l'accord du commerçant.
- Remplacer `[Votre nom]` dans le pied de page par le nom de l'utilisateur ou de son entreprise
  (lire `offre.md` s'il existe).
- Tous les liens internes relatifs (`index.html`, pas `/`) pour fonctionner en double-clic local.

## 6. Vérifier
Ouvrir `index.html` dans le navigateur (`start index.html` sous Windows, `open` sur Mac).
Si Playwright est disponible, faire une capture desktop (1280 px) et mobile (390 px). Contrôler
qu'il ne reste aucune trace de « Kōcha », « Nantes » ni « 02 40 00 00 00 » :
`grep -ril "kōcha\|kocha\|02 40 00 00 00" maquettes/<slug>/`.

## 7. Publier gratuitement
Expliquer à l'utilisateur l'option la plus simple :
- **Netlify Drop** (le plus simple) : https://app.netlify.com/drop, glisser le dossier, lien
  immédiat. Avec un compte gratuit, renommer en `<slug>.netlify.app`. Le formulaire de contact
  fonctionne tel quel (Netlify Forms).
- **Cloudflare Pages** ou **GitHub Pages** : également gratuits. Le formulaire nécessite alors
  Formspree (offre gratuite) : remplacer `data-netlify` par `action="https://formspree.io/f/<id>"`.

Une fois vendu : retirer le bandeau et la balise `noindex`, compléter les mentions légales
(SIRET, hébergeur), brancher le nom de domaine du client.

## Sortie
Afficher le chemin du dossier, la liste des 5 pages, ce qui est **à valider** avec le client
(prix indicatifs, textes `[à confirmer]`), et proposer d'enchaîner avec **trame-appel**.
