# Famille Épicerie fine

Fromagerie, épicerie fine, caviste, boucherie, charcuterie, boulangerie, pâtisserie, chocolatier,
primeur. Catégorie de recherche : `artisan-bouche`.

Le client vient en boutique, et commande parfois un plateau, un coffret ou un gâteau. Le bouton
principal est **Venir / Itinéraire** (lien Google Maps), la commande vient en second.
Mot d'action pour Hallmark (`--job`) : `visit`.

## Thèmes Hallmark autorisés

- `vellum` : cave, épicerie de tradition, boulangerie, parchemin.
- `spore` : affinage, vins nature, ambiance sombre.
- `solstice` : produits du terroir, chaleureux.
- `squeeze` : primeur, épicerie de quartier, plus vif.
- `garden` : bio, miel, producteurs locaux.
- `hedgerow` : spiritueux, bières, cueillette.

## Prix

Tous les produits, plateaux et coffrets affichent **« à partir de … € »**. Les prix au kilo
changent souvent ; la présentation exacte se règle ensuite avec le commerçant. Sans prix connus :
prix réalistes pour la ville et commentaire `<!-- PRIX INDICATIFS À VALIDER -->`.

## Accueil (conçu par Hallmark, 6 sections)

1. **Héros** : la vitrine ou l'étal en grande photo ; le nom ; une accroche (spécialité et
   quartier) ; « Venir » et « Appeler » ; les horaires du jour.
2. **La sélection** : 4 à 6 produits phares en tuiles (photo, nom, origine, « à partir de ») ;
   lien « Voir nos produits ».
3. **D'où ça vient** : les producteurs ou les régions, seulement s'ils sont connus. Sinon le
   savoir-faire (affinage, sélection, cave, fournil).
4. **Plateaux, coffrets et commandes** : ce qui se commande (plateaux, coffrets cadeaux,
   commandes de fêtes, gâteaux) ; bouton « Commander » vers le formulaire.
5. **Avis** : note Google et nombre d'avis ; 1 ou 2 avis réels cités s'ils ont été trouvés.
6. **Infos pratiques** : bandeau avec horaires, adresse et « Venir ».

## La maison (`a-propos.html`)

- Une histoire générale ; les faits inconnus dans un commentaire `[à confirmer]`.
- Le métier : affinage, sélection, cuisson, découpe, conseil, selon le commerce.
- L'engagement : circuits courts, petits producteurs, fait maison (seulement s'il est avéré).
- L'équipe, seulement si un nom est public.

## Nos produits (`services.html`)

- Un rayon par catégorie, chaque produit avec « à partir de » :
  - fromagerie : chèvres, pâtes molles, pâtes pressées, persillés ;
  - caviste : rouges, blancs, bulles, spiritueux ;
  - épicerie fine : salé, sucré, huiles et condiments ;
  - boucherie-charcuterie : bœuf, veau, agneau, volaille, charcuterie maison, traiteur ;
  - boulangerie-pâtisserie : pains, viennoiseries, pâtisseries, gâteaux sur commande.
- Plateaux et coffrets dans un encadré.
- Dégustations ou ateliers, seulement si le commerce en propose.

## La boutique (`galerie.html`)

6 à 8 photos (vitrine, étal, produits en gros plan, cave ou fournil), agrandissement au clic ;
lien Instagram ou Facebook.

## Contact (`contact.html`)

Socle commun (coordonnées, horaires, carte OSM), plus un **formulaire de commande** :

- `nom` (obligatoire) ;
- `telephone` (`type="tel"`, **obligatoire**) ;
- `email` (`type="email"`, facultatif) ;
- `type` : Plateau, Coffret, Commande spéciale, Question ;
- `date-retrait` (`type="date"`) ;
- `personnes` (`type="number"`, min 1) ;
- `message`.
