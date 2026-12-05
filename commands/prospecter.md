---
description: Trouve des commerces sans site dans une ville, vérifie, puis génère maquette + trame d'appel pour le meilleur prospect
argument-hint: <restaurant|cafe|artisan|artisan-bouche|tout> <ville ou quartier>
---

Lance la chaîne de prospection complète pour : **$ARGUMENTS**

1. **Trouver** : utilise le skill `trouver-commerces` (premier mot = catégorie, reste = ville).
   Si les arguments manquent, demande la catégorie et la ville.
2. **Vérifier** : utilise le skill `verifier-presence-web` sur les 15 meilleurs résultats.
3. **Choisir** : montre le tableau des prospects retenus et **demande à l'utilisateur** lequel
   traiter (propose le n°1 par défaut). Ne génère rien avant sa réponse.
4. **Maquette** : utilise le skill `maquette-site` pour le commerce choisi. Il détecte la famille
   (restauration, épicerie fine, artisans), fait concevoir l'accueil par le skill `hallmark` avec un
   thème de cette famille, verrouille le style, puis construit les 4 autres pages selon le plan de
   la famille.
5. **Trame** : utilise le skill `trame-appel`, et enregistre `trame-appel.md` dans le dossier de la maquette.
6. Mets à jour `statut` dans le CSV (`maquette_prete`) et termine par un récapitulatif :
   dossier de la maquette, comment l'ouvrir, comment la publier sur Netlify Drop, et le
   meilleur créneau d'appel.
