---
name: trame-appel
description: Rédige une trame d'appel téléphonique personnalisée pour vendre un site internet à un commerce précis (restaurant, café, matcha bar, artisan), avec accroche, questions de découverte, présentation de la maquette, réponses aux objections et conclusion. À utiliser quand l'utilisateur veut un script d'appel, un pitch ou une trame de prospection pour un commerce.
---

# Trame d'appel pour vendre un site

## Entrées
- La fiche du commerce (ligne du CSV, `notes` de la vérification web).
- L'URL de la maquette publiée, si elle existe (sinon prévoir « je vous l'envoie par SMS »).
- L'offre de l'utilisateur : prix, abonnement, délais. **Si elle est inconnue, la demander**
  une fois, puis la noter dans `offre.md` à la racine du dossier de travail pour les fois suivantes.
  Lire `offre.md` s'il existe.

## Principes
- Ton : simple, local, respectueux du temps du commerçant. Ne jamais appeler pendant le
  service (restaurants : éviter 11h30-14h30 et 18h30-22h ; cafés : éviter le rush du matin ;
  artisans : tôt le matin ou en fin de journée). Indiquer le **meilleur créneau** en tête de trame.
- Personnaliser avec des **faits réels** issus de la vérification : avis, spécialité,
  horaires, quartier. N'inventer aucun fait.
- L'atout principal : **la maquette est déjà faite**. On ne vend pas une idée, on montre son site.
- Proposer une petite étape facile (« je vous envoie le lien par SMS ? »), pas une signature immédiate.

## Arguments selon le métier
- **Restaurant** : carte consultable avant de venir, apparaître sur « restaurant + quartier »,
  réservations sans commission (contrairement à TheFork), menu du jour facile à mettre à jour.
- **Café / matcha bar** : clientèle jeune qui cherche sur Google Maps et Instagram, un site
  donne de la crédibilité, carte des boissons, privatisation, événements, vente de matcha à emporter.
- **Artisan** : les clients comparent 3 devis et choisissent celui qui inspire confiance ;
  photos de réalisations, zone d'intervention, formulaire de devis = demandes même pendant
  les chantiers ; mettre en avant certifications, garantie décennale, RGE…

## Format de sortie : `trame-appel.md` dans le dossier du commerce
```
# Trame d'appel — <Nom>
**Tél.** … · **Meilleur créneau** … · **Maquette** <url>
**Ce que je sais** : 3 puces (avis, spécialité, présence actuelle)

## 1. Ouverture (15 s)
## 2. Accroche personnalisée
## 3. Questions de découverte (3 max)
## 4. Présentation de la maquette
## 5. Objections → réponses
  (au moins : « J'ai déjà Facebook/Instagram », « Pas le temps », « Trop cher »,
   « Mon neveu peut le faire », « Les clients me trouvent déjà », « Envoyez-moi un mail »,
   + 1 ou 2 propres au métier)
## 6. Conclusion et prochaine étape
## 7. Si répondeur : message vocal (20 s max)
## 8. SMS de suivi (avec lien de la maquette)
## 9. Mention RGPD (à dire si on demande d'où viennent les coordonnées)
```
Écrire les répliques à la première personne, prêtes à être lues, avec des variantes entre
crochets si utile. Rester naturel : phrases courtes, pas de jargon (« référencement » plutôt que « SEO »).

### Mention RGPD
« J'ai trouvé vos coordonnées professionnelles dans des annuaires publics (OpenStreetMap). Si vous ne
souhaitez plus être contacté, je vous retire tout de suite de ma liste. » Si la personne refuse,
mettre `statut` = `ne_pas_contacter` dans le CSV.
