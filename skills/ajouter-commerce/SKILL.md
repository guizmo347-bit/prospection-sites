---
name: ajouter-commerce
description: Ajoute à la liste de prospects (CSV) un ou plusieurs commerces que l'utilisateur a en tête, puis lance aussitôt la vérification web et, s'ils ont déjà un site, l'audit de refonte. À utiliser dès que l'utilisateur veut ajouter un commerce précis à sa liste, signale un commerce qu'il connaît (« il y a aussi la fromagerie X », « ajoute le café Y »), ou donne le nom ou le lien d'un commerce à prospecter, même s'il ne parle pas de CSV.
---

# Ajouter un commerce à la liste de prospects

L'utilisateur connaît des commerces que la recherche OpenStreetMap n'a pas trouvés, ou qui ont
déjà un site à refaire. Ce skill les fait entrer dans le même CSV que les autres, avec les mêmes
colonnes, pour qu'ils suivent la même chaîne (vérification, maquette, trame d'appel).

## Entrées

Pour chaque commerce : le **nom** et la **ville**. En option :
- un **lien** : site actuel, page Facebook ou Instagram, fiche Google. Il évite de confondre deux
  commerces du même nom, et un site donné signale une refonte ;
- la **catégorie** (`restaurant`, `cafe`, `artisan`, `artisan-bouche`), si le nom ne suffit pas à la
  deviner (« Martin » peut être un plombier ou une boulangerie).

Si la ville manque, la demander. Plusieurs commerces peuvent être donnés d'un coup.

## 1. Ajouter au CSV

Lancer le script une fois par commerce, depuis le dossier de travail.

Windows :
```bash
powershell -NoProfile -ExecutionPolicy Bypass -File "<dossier du skill>/scripts/ajouter_commerce.ps1" -Nom "<nom>" -Ville "<ville>" [-Lien "<url>"] [-Categorie <cat>]
```
Mac / Linux :
```bash
python3 "<dossier du skill>/scripts/ajouter_commerce.py" --nom "<nom>" --ville "<ville>" [--lien "<url>"] [--categorie <cat>]
```

Le script :
- cherche le commerce dans OpenStreetMap (adresse, GPS, téléphone, horaires, réseaux, site) ;
- l'ajoute au CSV de sa ville et de sa catégorie (`prospects-cafe-montpellier.csv`...), créé s'il
  n'existe pas, avec `source` = `manuel`. L'organisation des fichiers ne change pas ;
- ne crée pas de doublon : même fiche OSM, ou même nom avec la même adresse (ou une adresse
  vide) = même commerce (`deja_present` = true) ;
- met `offre` = `refonte` s'il a un site, `creation` sinon.

Lire le JSON qu'il affiche :
- `trouve_osm` = false : le commerce n'est pas dans OpenStreetMap. La ligne existe quand même avec
  le nom et la ville ; la vérification web (étape 2) doit trouver l'adresse, le téléphone et les
  horaires. Si l'OSM a trouvé un autre commerce que celui voulu (autre ville, autre métier),
  relancer avec le `-Lien` ou une ville plus précise.
- `categorie_requise` = true : le métier n'a pas été reconnu et **rien n'a été écrit**. Le déduire
  du nom (« Fromagerie… » = `artisan-bouche`, « Café… » = `cafe`) ou d'une recherche web, sinon le
  demander à l'utilisateur, puis relancer le script avec `-Categorie` / `--categorie`.
  Astuce : quand l'utilisateur donne le métier dans sa demande, passer `-Categorie` dès le premier lancement.
- `deja_present` = true : le dire à l'utilisateur avec le `statut_existant`, ne rien refaire.

## 2. Vérifier aussitôt

Sans attendre, appliquer le skill **verifier-presence-web** aux commerces ajoutés (et seulement
à eux) : recherche web, compléments d'infos, et **audit du site actuel** s'il en a un. C'est ce qui
décide de la suite : `a_appeler` (création ou refonte) ou `ecarte`.

## Sortie

Un tableau des commerces ajoutés : nom, ville, CSV, offre (création ou refonte), statut, et une
phrase sur ce qui rend chacun intéressant (ou pourquoi il est écarté). Proposer ensuite la maquette
pour le plus prometteur.
