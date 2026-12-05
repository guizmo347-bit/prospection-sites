#!/usr/bin/env python3
"""
Ajoute un commerce choisi par l'utilisateur au CSV de prospects (gratuit, sans clé API).

Cherche le commerce dans OpenStreetMap (Nominatim) pour récupérer adresse, GPS, téléphone,
horaires et réseaux. S'il est introuvable, la ligne est quand même ajoutée avec le nom et la
ville, et la note « introuvable dans OpenStreetMap » : la vérification web la complète.
Même CSV que trouver_commerces.py (colonnes, séparateur ;, utf-8-sig).

Exemples :
  python ajouter_commerce.py --nom "Fromagerie Dupont" --ville "Montpellier"
  python ajouter_commerce.py --nom "Café Joseph" --ville "Montpellier" --lien "https://cafejoseph.fr"
  python ajouter_commerce.py --nom "Plomberie Martin" --ville "Castelnau-le-Lez" --categorie artisan
"""
import argparse
import csv
import json
import os
import re
import sys
import time
import urllib.parse
import urllib.request

USER_AGENT = "prospection-sites-plugin/1.0 (outil open source)"
COLONNES = ["nom", "categorie", "type", "cuisine", "adresse", "code_postal", "ville", "telephone",
            "email", "horaires", "facebook", "instagram", "terrasse", "vegetarien", "lat", "lon", "osm",
            "score", "verification_web", "statut", "notes", "source", "offre", "site_actuel", "audit"]
LIBELLES = {
    "restaurant": "Restaurant", "fast_food": "Restauration rapide", "ice_cream": "Glacier",
    "cafe": "Café", "bar": "Bar", "pub": "Bar", "tea": "Salon de thé", "bakery": "Boulangerie",
    "pastry": "Pâtisserie", "butcher": "Boucherie", "cheese": "Fromagerie", "chocolate": "Chocolatier",
    "confectionery": "Confiserie", "deli": "Épicerie fine", "seafood": "Poissonnerie",
    "greengrocer": "Primeur", "wine": "Caviste",
    "plumber": "Plombier", "electrician": "Électricien", "carpenter": "Menuisier",
    "joiner": "Menuisier", "painter": "Peintre", "locksmith": "Serrurier",
    "hvac": "Chauffagiste / climatisation", "roofer": "Couvreur", "tiler": "Carreleur",
    "plasterer": "Plâtrier", "stonemason": "Tailleur de pierre", "glaziery": "Vitrier",
    "shoemaker": "Cordonnier", "upholsterer": "Tapissier", "blacksmith": "Ferronnier",
    "cabinet_maker": "Ébéniste", "builder": "Maçon", "gardener": "Paysagiste",
}
SHOPS_BOUCHE = {"bakery", "pastry", "butcher", "cheese", "chocolate", "confectionery", "deli",
                "seafood", "greengrocer", "wine"}


def chercher(nom, ville):
    params = {"q": f"{nom}, {ville}", "format": "jsonv2", "addressdetails": 1, "extratags": 1,
              "limit": 5, "countrycodes": "fr,be,ch,lu,ca", "accept-language": "fr"}
    url = "https://nominatim.openstreetmap.org/search?" + urllib.parse.urlencode(params)
    try:
        req = urllib.request.Request(url, headers={"User-Agent": USER_AGENT})
        with urllib.request.urlopen(req, timeout=60) as r:
            res = json.loads(r.read().decode("utf-8"))
    except Exception as e:
        print(f"Nominatim injoignable : {e}", file=sys.stderr)
        res = []
    time.sleep(1)  # politesse envers Nominatim (1 requête/seconde)
    return next((r for r in res if r.get("category") in ("amenity", "shop", "craft")), None)


def categorie_de(el):
    cat, typ = el.get("category"), el.get("type")
    if cat == "craft":
        return "artisan"
    if typ in ("cafe", "bar", "pub") or (cat == "shop" and typ == "tea"):
        return "cafe"
    if typ in ("restaurant", "fast_food", "ice_cream"):
        return "restaurant"
    if cat == "shop" and typ in SHOPS_BOUCHE:
        return "artisan-bouche"
    return ""


def premier(d, cles):
    return next((d[c] for c in cles if d.get(c)), "")


def main():
    p = argparse.ArgumentParser(description="Ajoute un commerce au CSV de prospects")
    p.add_argument("--nom", required=True)
    p.add_argument("--ville", required=True)
    p.add_argument("--categorie", default="", choices=["", "restaurant", "cafe", "artisan", "artisan-bouche"])
    p.add_argument("--lien", default="", help="Site actuel, Facebook, Instagram ou fiche Google")
    p.add_argument("--out", default="")
    a = p.parse_args()

    ligne = {c: "" for c in COLONNES}
    ligne.update(nom=a.nom, ville=a.ville, statut="a_verifier", source="manuel")
    categorie = a.categorie
    el = chercher(a.nom, a.ville)
    if el:
        t, ad = el.get("extratags") or {}, el.get("address") or {}
        typ = el.get("type", "")
        ligne.update(
            nom=el.get("name") or a.nom,
            type=LIBELLES.get(typ, typ.replace("_", " ").capitalize()),
            cuisine=t.get("cuisine", "").replace(";", ", "),
            adresse=" ".join(x for x in [ad.get("house_number", ""), ad.get("road", "")] if x),
            code_postal=ad.get("postcode", ""),
            ville=premier(ad, ["city", "town", "village", "municipality"]) or a.ville,
            telephone=premier(t, ["phone", "contact:phone"]),
            email=premier(t, ["email", "contact:email"]),
            horaires=t.get("opening_hours", ""),
            facebook=premier(t, ["contact:facebook", "facebook"]),
            instagram=premier(t, ["contact:instagram", "instagram"]),
            terrasse=t.get("outdoor_seating", ""),
            vegetarien=t.get("diet:vegetarian", ""),
            lat=el.get("lat", ""), lon=el.get("lon", ""),
            osm=f"https://www.openstreetmap.org/{el.get('osm_type')}/{el.get('osm_id')}",
            site_actuel=premier(t, ["website", "contact:website", "url"]),
        )
        categorie = categorie or categorie_de(el)
    else:
        ligne["notes"] = "introuvable dans OpenStreetMap : à compléter par la vérification web"
    categorie = categorie or "autre"
    ligne["categorie"] = categorie

    # Lien donné par l'utilisateur : réseau social, fiche Google ou site actuel
    lien = a.lien
    if lien:
        if "facebook.com" in lien:
            ligne["facebook"] = lien
        elif "instagram.com" in lien:
            ligne["instagram"] = lien
        elif re.search(r"google\.|goo\.gl|maps\.app", lien):
            ligne["notes"] = (ligne["notes"] + " ; fiche Google : " + lien).strip(" ;")
        else:
            ligne["site_actuel"] = lien
    ligne["offre"] = "refonte" if ligne["site_actuel"] else "creation"
    ligne["score"] = str(3 * bool(ligne["telephone"]) + bool(ligne["horaires"]) + bool(ligne["adresse"])
                         + 2 * bool(ligne["facebook"] or ligne["instagram"]) + bool(ligne["email"]))

    # Ajout au CSV de la ville et de la catégorie (créé s'il n'existe pas), sans doublon
    # Métier inconnu : on n'écrit rien, il faut relancer avec --categorie
    if categorie == "autre" and not a.out:
        print(json.dumps({
            "trouve_osm": bool(el), "categorie_requise": True,
            "message": "Métier non reconnu : relancer avec --categorie restaurant|cafe|artisan|artisan-bouche",
            "ligne": ligne,
        }, ensure_ascii=False, indent=2))
        return
    out = a.out or f"prospects-{categorie}-{a.ville.split(',')[0].strip().lower().replace(' ', '-')}.csv"
    existantes = []
    if os.path.exists(out):
        with open(out, newline="", encoding="utf-8-sig") as f:
            existantes = list(csv.DictReader(f, delimiter=";"))
    nom_min, adr_min = ligne["nom"].strip().lower(), ligne["adresse"].strip().lower()
    def meme(e):
        # même fiche OSM, ou même nom et adresses compatibles (l'une vide ou contenue dans l'autre)
        if ligne["osm"] and e.get("osm") == ligne["osm"]:
            return True
        if (e.get("nom") or "").strip().lower() != nom_min:
            return False
        ea = (e.get("adresse") or "").strip().lower()
        return not ea or not adr_min or ea in adr_min or adr_min in ea
    doublon = next((e for e in existantes if meme(e)), None)
    if not doublon:
        toutes = []
        for l in existantes + [ligne]:
            l = {k: ("" if v is None else str(v)) for k, v in l.items()}
            l["source"] = l.get("source") or "osm"
            l["offre"] = l.get("offre") or "creation"
            toutes.append(l)
        autres = [k for l in toutes for k in l if k not in COLONNES]
        with open(out, "w", newline="", encoding="utf-8-sig") as f:
            w = csv.DictWriter(f, fieldnames=COLONNES + list(dict.fromkeys(autres)), delimiter=";", restval="")
            w.writeheader()
            w.writerows(toutes)

    print(json.dumps({
        "trouve_osm": bool(el), "deja_present": bool(doublon),
        "statut_existant": doublon.get("statut") if doublon else None,
        "fichier": os.path.abspath(out), "ligne": doublon or ligne,
    }, ensure_ascii=False, indent=2))


if __name__ == "__main__":
    main()
