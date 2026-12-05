# Famille Restauration

Restaurant, brasserie, bar à tapas, pizzeria, crêperie ; café, coffee shop, matcha bar, salon de thé,
bubble tea ; bar. Catégories de recherche : `restaurant`, `cafe`.

## Sous-types et ce qui change

| | Restaurant, brasserie, bar à tapas | Café, matcha bar, salon de thé, bar |
|---|---|---|
| Bouton principal | **Réserver** (vers le formulaire de contact) | **Venir / Itinéraire** (lien Google Maps vers l'adresse) |
| Mot d'action pour Hallmark (`--job`) | `book` | `visit` |
| Section « Les moments » sur l'accueil | oui | non |
| Bandeau Privatisation sur la carte | oui | non |
| Formulaire de contact | réservation | petit formulaire « Une question ? » |

On ne réserve pas dans un café ou un bar : leur proposer un formulaire de réservation promettrait
un service qu'ils n'assurent pas.

## Thèmes Hallmark autorisés

- `solstice` : bistrot chaleureux, papier crème, grand serif.
- `vellum` : coffee shop, torréfacteur, pâtisserie.
- `spore` : bar à vins, ambiance sombre.
- `halftone` : boissons, street food, couleurs vives.
- `garden` : matcha, cuisine végétale, bio.
- `atelier` : salon de thé ou adresse plus chic.
- `overprint` : bar avec concerts ou soirées.

## Accueil (conçu par Hallmark, 5 ou 6 sections)

1. **Héros** : la devanture, la salle ou la terrasse en grande photo ; le nom ; une accroche
   (spécialité et quartier) ; le bouton principal et « Appeler » ; les horaires du jour.
2. **À la carte** : 3 ou 4 plats ou boissons phares en photo avec leur prix ; lien « Voir la carte ».
3. **Ce qui nous distingue** : 3 atouts réels (fait maison, bio, local...), en lignes, sans icônes.
4. **Avis** : note Google et nombre d'avis ; 1 ou 2 avis réels cités (prénom et source) s'ils
   ont été trouvés, sinon la note seule.
5. **Les moments** (restaurants seulement) : midi, apéro, soirée, privatisation, selon le lieu.
6. **Infos pratiques** : bandeau avec horaires, adresse et bouton principal.

## Le lieu (`a-propos.html`)

- Une photo de la salle et une histoire générale. Les faits inconnus (date d'ouverture, gérants)
  sont dans un commentaire `[à confirmer]`.
- « Ce qui nous tient à cœur » en 3 lignes.
- Le quartier et la terrasse.
- L'équipe, seulement si un nom est public.

## La carte (`services.html`)

- Rubriques selon le sous-type :
  - restaurant : Midi / Le soir / Desserts, avec la formule du midi dans un encadré ;
  - café, matcha bar, salon de thé : Boissons / Douceurs / Salé ;
  - bar : À partager / À boire.
- Prix alignés à droite, étiquettes (Maison, Végé, Bio), une photo par rubrique.
- Mention allergènes (« Liste des allergènes disponible sur demande »).
- Restaurants : bandeau Privatisation avec un lien vers le formulaire.
- Sans vraie carte trouvée : carte type du métier, prix réalistes pour la ville, commentaire
  `<!-- PRIX INDICATIFS À VALIDER -->`.

## Galerie (`galerie.html`)

6 à 8 photos en mosaïque (salle, terrasse, assiettes, comptoir), agrandissement au clic ; lien
Instagram ou Facebook.

## Contact (`contact.html`)

Socle commun (coordonnées, horaires, carte OSM), plus :

- **Restaurant : formulaire de réservation**
  - `nom` (obligatoire) ;
  - `contact` : téléphone ou e-mail (obligatoire, le téléphone n'est pas imposé) ;
  - `date` (`type="date"`), `heure` (`type="time"`), `personnes` (`type="number"`, min 1) ;
  - `objet` : Réservation, Privatisation, Question ;
  - `message`.
- **Café, matcha bar, bar : formulaire « Une question ? »**
  - `nom`, `contact` (téléphone ou e-mail), `message`.
