# Famille Artisans

Catégorie de recherche : `artisan`.

- **Bâtiment et dépannage** : plombier, électricien, chauffagiste, couvreur, maçon, peintre,
  carreleur, serrurier, vitrier.
- **Métiers d'art et d'atelier** : menuisier, ébéniste, tapissier, cordonnier, ferronnier.

Le client compare plusieurs devis et choisit l'artisan qui inspire le plus confiance : le site
montre des chantiers réels et des garanties vérifiées. Bouton principal **Devis gratuit**,
« Appeler » juste à côté. Mot d'action pour Hallmark (`--job`) : `hire`.

## Thèmes Hallmark autorisés

- `formwork` : chantier, béton, robuste.
- `blueprint` : plan technique, rénovation, intérieurs.
- `terrazzo` : matériaux, carrelage, finitions.
- `ink` : très sobre, artisan de quartier.
- `atelier` : métiers d'art et d'atelier seulement, plus raffiné.

## Accueil (conçu par Hallmark, 6 sections)

1. **Héros** : une photo de réalisation ; le métier et sa zone (« Plombier chauffagiste à
   Montpellier et 20 km autour ») ; « Devis gratuit » et « Appeler » ; l'urgence 7j/7 seulement
   si elle existe vraiment.
2. **Prestations** : 4 à 6 prestations en lignes, « à partir de » ou « sur devis » ; lien vers la page.
3. **Réalisations** : 3 chantiers en avant / après, avec le type de travaux et la ville.
4. **Les garanties** : décennale, RGE, Qualibat, devis gratuit, déplacement. Seulement celles
   qui ont été vérifiées ; les autres restent dans un commentaire `[à confirmer]`.
5. **Avis** : note Google et nombre d'avis ; 1 ou 2 avis réels cités s'ils ont été trouvés.
6. **Zone d'intervention** : communes ou rayon couverts, et bandeau avec le bouton « Devis gratuit ».

## L'entreprise (`a-propos.html`)

- Un parcours général ; les faits inconnus (année de création, diplômes) dans `[à confirmer]`.
- Le savoir-faire.
- Les engagements : chantier propre, ponctualité, devis détaillé.
- Les certifications vérifiées.
- L'équipe, seulement si un nom est public.

## Prestations (`services.html`)

- Rubriques Installation, Rénovation, Dépannage, Entretien (à adapter au métier), chaque
  prestation avec « à partir de » ou « sur devis ».
- Bandeau Urgence, seulement si l'artisan propose ce service.
- Pas de bloc « Comment ça se passe » en étapes.
- Commentaire `<!-- PRIX INDICATIFS À VALIDER -->` si les prix ne viennent pas de l'artisan.

## Réalisations (`galerie.html`)

6 à 8 chantiers en avant / après, légende avec le type de travaux et la ville, agrandissement au
clic. Sans photos du chantier : photos libres du métier, clairement en attente des vraies.

## Contact (`contact.html`)

Socle commun (coordonnées, horaires, carte OSM), plus la zone d'intervention et un
**formulaire de devis** :

- `nom` (obligatoire) ;
- `telephone` (`type="tel"`, **obligatoire**) ;
- `email` (`type="email"`, facultatif) ;
- `commune` : commune du chantier ;
- `travaux` : liste des prestations du métier ;
- `urgent` : oui / non ;
- `description` ;
- `photos` : `<input type="file" name="photos" accept="image/*" multiple>`. Le `<form>` porte
  alors `enctype="multipart/form-data"` : Netlify reçoit les fichiers sur son offre gratuite.
