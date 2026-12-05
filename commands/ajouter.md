---
description: Ajoute un ou plusieurs commerces à la liste de prospects, puis les vérifie aussitôt (et audite leur site s'ils en ont un)
argument-hint: "<nom>" <ville> [lien]   (plusieurs commerces séparés par des virgules)
---

Commerces à ajouter : **$ARGUMENTS**

Utilise le skill `ajouter-commerce` pour chacun : ajout au CSV de sa ville et de sa catégorie,
puis vérification web immédiate (skill `verifier-presence-web`), avec l'audit du site actuel
s'il en a un. Si la ville d'un commerce manque, demande-la.
