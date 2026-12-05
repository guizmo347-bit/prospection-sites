---
name: verifier-presence-web
description: Vérifie par recherche web si des commerces repérés (liste ou CSV de prospects) ont réellement un site internet, audite le site de ceux qui en ont un pour savoir s'il mérite une refonte, et les classe par potentiel de vente. À utiliser après trouver-commerces ou ajouter-commerce, ou quand l'utilisateur demande de vérifier si un commerce a déjà un site ou si son site est à refaire.
---

# Vérifier la présence web des prospects

OpenStreetMap ne connaît pas tous les sites. Cette étape élimine les faux positifs avant tout
appel, et repère les sites qui méritent d'être refaits. Elle utilise la recherche web intégrée à
Claude (WebSearch) et la lecture de pages, sans service payant.

## Quels commerces

- Après `trouver-commerces` : par défaut les 15 premiers du CSV par score, parmi ceux dont le
  `statut` est `a_verifier`.
- Après `ajouter-commerce` : seulement les commerces qui viennent d'être ajoutés.
- Ne jamais toucher aux lignes déjà traitées (`a_appeler`, `maquette_prete`, `ecarte`,
  `ne_pas_contacter`...) sauf demande de l'utilisateur.

## 1. Chercher la présence web

Rechercher `"<nom>" <ville>` (ajouter le type si le nom est générique, ex.
`"Le Comptoir" restaurant Nantes`). Si `site_actuel` est déjà rempli, vérifier que ce site est
bien celui du commerce et qu'il répond.

| `verification_web` | Signification | Suite |
|---|---|---|
| `site_propre` | un vrai site au nom du commerce, **correct** d'après l'audit (note < 4) | **Écarter** |
| `site_obsolete` | un site au nom du commerce, **à refaire** d'après l'audit (note ≥ 4) | **Refonte** : à appeler |
| `reseaux_seulement` | seulement Facebook / Instagram / fiche Google | **Haute** : idéal |
| `plateformes_seulement` | seulement TheFork, Uber Eats, Deliveroo, Planity, PagesJaunes... | **Haute** |
| `rien` | aucune présence trouvée | Moyenne (vérifier que le commerce existe) |
| `ferme` | indiqué « fermé définitivement » | **Écarter** |

Un mini-site sur une plateforme de réservation ou de livraison ne compte pas comme un site propre.
Une chaîne ou une franchise (site central de l'enseigne) est écartée.

## 2. Auditer le site actuel (s'il en a un)

Un commerce qui a un site n'est plus écarté d'office : on regarde d'abord si son site le sert
bien. Lire la page d'accueil (outil de lecture web, ou `curl -sL <url>` pour le HTML) et, si un
navigateur est disponible, l'afficher en largeur mobile. Compter les défauts **constatés** :

| Défaut | Points | Comment le voir |
|---|---|---|
| Pas adapté au mobile | 3 | pas de `<meta name="viewport">`, texte minuscule ou page à zoomer en 390 px |
| Infos clés absentes ou périmées | 2 | pas d'horaires, de carte, de prestations ou de prix ; horaires ou menu d'une autre saison |
| Pas de HTTPS | 1 | l'adresse reste en `http://`, ou certificat en erreur |
| Pas de contact direct | 1 | ni lien `tel:`, ni formulaire, ni bouton de réservation ou de devis |
| Marque d'une offre gratuite | 1 | bandeau « Créé avec Wix / Jimdo / Webnode », adresse en `wixsite.com`, `site-solocal`... |
| Site daté | 1 | copyright de plus de 3 ans, actualités figées, Flash, mise en page des années 2000 |
| Site lent ou cassé | 1 | pages en erreur, images manquantes, liens morts, chargement très long |

Note sur 10 :
- **4 ou plus** → `verification_web` = `site_obsolete`, `offre` = `refonte`, `statut` = `a_appeler` ;
- **moins de 4** → `site_propre`, `statut` = `ecarte` : le site fait le travail, une refonte serait
  difficile à vendre.

Remplir `audit` avec la note et les défauts, du plus parlant au moins parlant, en mots simples
que l'utilisateur peut répéter au téléphone :
`6/10 : illisible sur téléphone ; horaires absents ; bandeau « Créé avec Wix »`.
Remplir `site_actuel` avec l'adresse du site. Ne noter que ce qui a été constaté : si la page n'a
pas pu être lue, le dire dans `notes` plutôt que de deviner.

## 3. Récupérer les infos utiles

Pour la maquette et l'appel :
- note et nombre d'avis Google / TripAdvisor, et 2 ou 3 points forts cités par les clients ;
- spécialités, plats phares, produits, prestations ;
- lien Instagram / Facebook, s'il manque au CSV ;
- nom du gérant, s'il est public (presse locale, page Facebook) ;
- pour un commerce ajouté à la main et introuvable dans OpenStreetMap : adresse, code postal,
  téléphone, horaires et, si possible, coordonnées GPS ;
- pour une refonte : ce que le site actuel contient de réutilisable (carte, horaires, textes).

## Sortie

- Mettre à jour le CSV : `verification_web`, `statut` (`a_appeler` ou `ecarte`), `notes` (avis,
  points forts, liens), et pour les sites audités `offre`, `site_actuel` et `audit`. Si le CSV n'a
  pas encore les colonnes `source`, `offre`, `site_actuel` et `audit` (ancien fichier), les ajouter
  en fin de ligne, avec `source` = `osm` et `offre` = `creation` pour les lignes existantes.
  Garder le séparateur `;` et l'encodage `utf-8-sig`, et ne pas toucher aux autres lignes.
- Afficher un tableau des prospects retenus, du plus prometteur au moins prometteur, avec l'offre
  (création ou refonte) et une phrase sur ce qui rend chacun intéressant (pour une refonte : les
  2 ou 3 défauts les plus parlants).
- Proposer de passer à la maquette pour le meilleur prospect.

Ne jamais inventer un résultat : si la recherche n'a rien donné de clair, mettre `rien` et le
signaler.
