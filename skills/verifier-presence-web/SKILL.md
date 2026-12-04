---
name: verifier-presence-web
description: Vérifie par recherche web si des commerces repérés (liste ou CSV de prospects) ont réellement un site internet, et les classe par potentiel de vente. À utiliser après trouver-commerces, ou quand l'utilisateur demande de vérifier si un commerce a déjà un site.
---

# Vérifier la présence web des prospects

OpenStreetMap ne connaît pas tous les sites. Cette étape élimine les faux positifs
avant tout appel. Elle utilise l'outil de recherche web intégré à Claude (WebSearch),
sans service payant.

## Méthode, pour chaque commerce (par défaut les 15 premiers du CSV, par score)
1. Rechercher `"<nom>" <ville>` (ajouter le type si le nom est générique, ex. `"Le Comptoir" restaurant Nantes`).
2. Examiner les résultats et classer le commerce :

| `verification_web` | Signification | Priorité |
|---|---|---|
| `site_propre` | un vrai site au nom du commerce (domaine propre, Wix, WordPress…) | **Écarter** |
| `site_obsolete` | site existant mais visiblement ancien, cassé ou non adapté au mobile | Moyenne (refonte) |
| `reseaux_seulement` | seulement Facebook / Instagram / fiche Google | **Haute** : idéal |
| `plateformes_seulement` | seulement TheFork, Uber Eats, Deliveroo, Planity, PagesJaunes… | **Haute** |
| `rien` | aucune présence trouvée | Moyenne (vérifier que le commerce existe) |
| `ferme` | indiqué « fermé définitivement » | **Écarter** |

Un mini-site sur une plateforme de réservation ou de livraison ne compte pas comme un site propre.

3. Récupérer au passage les infos utiles à la maquette et à l'appel :
   - note et nombre d'avis Google / TripAdvisor, et 2 ou 3 points forts cités par les clients ;
   - spécialités, plats phares, prestations ;
   - lien Instagram / Facebook, s'il manque au CSV ;
   - nom du gérant, s'il est public (presse locale, page Facebook).

## Sortie
- Mettre à jour le CSV : colonnes `verification_web`, `statut` (`a_appeler` ou `ecarte`)
  et ajouter une colonne `notes` (avis, points forts, liens). Garder le séparateur `;` et l'encodage `utf-8-sig`.
- Afficher un tableau des prospects retenus, du plus prometteur au moins prometteur,
  avec une phrase sur ce qui rend chacun intéressant.
- Proposer de passer à la maquette pour le meilleur prospect.

Ne jamais inventer un résultat : si la recherche n'a rien donné de clair, mettre `rien`
et le signaler.
