---
description: Génère une maquette de site 5 pages + trame d'appel pour un commerce précis
argument-hint: <nom du commerce> <ville>  (ou un n° de ligne du CSV de prospects)
---

Commerce : **$ARGUMENTS**

Si c'est un nom, cherche-le d'abord dans les CSV `prospects-*.csv` du dossier courant ; sinon
fais une vérification web rapide (skill `verifier-presence-web`) pour récupérer ses infos.
Puis utilise le skill `maquette-site` : il confie le design au skill `hallmark` (une identité
propre à ce commerce) et garde les garde-fous de la maquette. Enfin, utilise le skill `trame-appel`.
