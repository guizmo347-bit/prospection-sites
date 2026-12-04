#!/usr/bin/env python3
"""
Trouve des commerces SANS site internet dans OpenStreetMap (gratuit, sans clé API).

Sources : Nominatim (géocodage) + Overpass API (requête des commerces).
Uniquement la bibliothèque standard Python : aucun `pip install` nécessaire.

Exemples :
  python trouver_commerces.py --categorie restaurant --ville "Nantes"
  python trouver_commerces.py --categorie cafe --ville "Lyon 3e Arrondissement" --out cafes.csv
  python trouver_commerces.py --categorie artisan --ville "Annecy" --rayon 5000
  python trouver_commerces.py --categorie tout --ville "Bordeaux"
"""
import argparse
import csv
import json
import os
import sys
import time
import urllib.parse
import urllib.request

USER_AGENT = "prospection-sites-plugin/1.0 (outil open source)"
NOMINATIM = "https://nominatim.openstreetmap.org/search"
OVERPASS_SERVEURS = [
    "https://overpass-api.de/api/interpreter",
    "https://overpass.kumi.systems/api/interpreter",
    "https://overpass.private.coffee/api/interpreter",
]

# Filtres OSM par catégorie. Chaque entrée = un sélecteur Overpass.
CATEGORIES = {
    "restaurant": [
        '["amenity"="restaurant"]',
        '["amenity"="fast_food"]',
        '["amenity"="ice_cream"]',
    ],
    "cafe": [
        '["amenity"="cafe"]',
        '["shop"="tea"]',
        '["cuisine"~"(^|;)(matcha|bubble_tea|tea|coffee_shop)(;|$)"]',
    ],
    "artisan": [
        '["craft"]',
    ],
    "artisan-bouche": [
        '["shop"~"^(bakery|pastry|butcher|cheese|chocolate|confectionery|deli|seafood|greengrocer|wine)$"]',
    ],
}
CATEGORIES["tout"] = sum(CATEGORIES.values(), [])

# Clés OSM indiquant que le commerce a DÉJÀ un site.
CLES_SITE = ["website", "contact:website", "url", "brand:website", "website:menu"]
# Clés indiquant une chaîne / franchise (qui a forcément un site central).
CLES_CHAINE = ["brand", "brand:wikidata", "operator:wikidata"]

# Libellés FR pour les types les plus courants.
LIBELLES = {
    "restaurant": "Restaurant", "fast_food": "Restauration rapide", "ice_cream": "Glacier",
    "cafe": "Café", "tea": "Salon de thé", "bakery": "Boulangerie", "pastry": "Pâtisserie",
    "butcher": "Boucherie", "cheese": "Fromagerie", "chocolate": "Chocolatier",
    "confectionery": "Confiserie", "deli": "Épicerie fine", "seafood": "Poissonnerie",
    "greengrocer": "Primeur", "wine": "Caviste",
    "plumber": "Plombier", "electrician": "Électricien", "carpenter": "Menuisier",
    "joiner": "Menuisier", "painter": "Peintre", "locksmith": "Serrurier",
    "hvac": "Chauffagiste / climatisation", "roofer": "Couvreur", "tiler": "Carreleur",
    "plasterer": "Plâtrier", "stonemason": "Tailleur de pierre", "glaziery": "Vitrier",
    "shoemaker": "Cordonnier", "tailor": "Couturier / retouches", "dressmaker": "Couturier",
    "jeweller": "Bijoutier", "watchmaker": "Horloger", "photographer": "Photographe",
    "gardener": "Paysagiste", "builder": "Maçon", "upholsterer": "Tapissier",
    "key_cutter": "Reproduction de clés", "blacksmith": "Ferronnier", "cabinet_maker": "Ébéniste",
    "floorer": "Poseur de sols", "window_construction": "Menuiserie fenêtres",
    "metal_construction": "Métallerie", "electronics_repair": "Réparation électronique",
}


def http_get_json(url, params=None, data=None, timeout=120):
    if params:
        url = url + "?" + urllib.parse.urlencode(params)
    body = urllib.parse.urlencode({"data": data}).encode() if data else None
    req = urllib.request.Request(url, data=body, headers={"User-Agent": USER_AGENT})
    with urllib.request.urlopen(req, timeout=timeout) as r:
        return json.loads(r.read().decode("utf-8"))


def geocoder(ville):
    """Retourne (filtre_zone_overpass, description, lat, lon)."""
    res = http_get_json(NOMINATIM, {
        "q": ville, "format": "json", "limit": 5, "countrycodes": "fr,be,ch,lu,ca",
        "accept-language": "fr",
    })
    if not res:
        raise SystemExit(f"Lieu introuvable : « {ville} ». Essayez avec le code postal, ex. « Nantes 44000 ».")
    # On privilégie une limite administrative (relation) pour chercher dans toute la commune.
    for r in res:
        if r.get("osm_type") == "relation":
            area_id = 3600000000 + int(r["osm_id"])
            return f"area({area_id})", r["display_name"], r["lat"], r["lon"]
    r = res[0]
    return None, r["display_name"], r["lat"], r["lon"]


def construire_requete(selecteurs, zone, lat, lon, rayon):
    portee = f"(area.zone)" if zone and not rayon else f"(around:{rayon or 2000},{lat},{lon})"
    entete = f"{zone}->.zone;\n" if zone and not rayon else ""
    blocs = []
    for s in selecteurs:
        # Exclut d'emblée les objets ayant un site ou une marque.
        exclusions = "".join(f'[!"{k}"]' for k in ["website", "contact:website", "url", "brand"])
        blocs.append(f'  nwr{s}["name"]{exclusions}{portee};')
    return f"[out:json][timeout:90];\n{entete}(\n" + "\n".join(blocs) + "\n);\nout center tags;"


def interroger_overpass(requete):
    derniere_erreur = None
    # 3 tours sur tous les serveurs, avec une attente croissante : les serveurs gratuits saturent parfois.
    for tour in range(3):
        if tour:
            print(f"Serveurs OpenStreetMap saturés, nouvel essai dans {30 * tour} s…", file=sys.stderr)
            time.sleep(30 * tour)
        for serveur in OVERPASS_SERVEURS:
            try:
                rep = http_get_json(serveur, data=requete, timeout=180)
                # Overpass peut répondre "200 OK" avec une erreur dans "remark" (timeout, mémoire).
                if "remark" in rep and not rep.get("elements"):
                    raise RuntimeError(rep["remark"])
                return rep
            except Exception as e:  # serveur saturé (page d'erreur au lieu du JSON), timeout, etc.
                derniere_erreur = e
                time.sleep(3)
    raise SystemExit("Les serveurs OpenStreetMap sont saturés pour le moment. Réessayez dans "
                     f"quelques minutes, ou réduisez la zone (rayon). Détail : {derniere_erreur}")


def type_commerce(tags):
    for cle in ["craft", "shop", "amenity"]:
        if cle in tags:
            v = tags[cle]
            return LIBELLES.get(v, v.replace("_", " ").capitalize())
    return ""


def categorie_de(tags):
    if "craft" in tags:
        return "artisan"
    if tags.get("amenity") == "cafe" or tags.get("shop") == "tea":
        return "cafe"
    if tags.get("amenity") in ("restaurant", "fast_food", "ice_cream"):
        return "restaurant"
    if "shop" in tags:
        return "artisan-bouche"
    return "autre"


def adresse(tags):
    rue = " ".join(x for x in [tags.get("addr:housenumber", ""), tags.get("addr:street", "")] if x)
    return rue.strip()


def score(tags):
    """Plus le score est haut, plus le prospect est intéressant / joignable."""
    s = 0
    if tags.get("phone") or tags.get("contact:phone"):
        s += 3
    if tags.get("opening_hours"):
        s += 1  # commerce actif et bien renseigné
    if tags.get("addr:street"):
        s += 1
    if tags.get("contact:facebook") or tags.get("contact:instagram") or tags.get("facebook"):
        s += 2  # présent sur les réseaux mais pas de site = cible idéale
    if tags.get("email") or tags.get("contact:email"):
        s += 1
    return s


def main():
    p = argparse.ArgumentParser(description="Commerces sans site internet (OpenStreetMap)")
    p.add_argument("--categorie", required=True, choices=sorted(CATEGORIES))
    p.add_argument("--ville", required=True, help="Ville, arrondissement ou quartier")
    p.add_argument("--rayon", type=int, default=0,
                   help="Rayon en mètres autour du centre (sinon : toute la commune)")
    p.add_argument("--out", default="", help="Fichier CSV de sortie")
    p.add_argument("--json-entree", default="", help=argparse.SUPPRESS)  # tests hors-ligne
    a = p.parse_args()

    if a.json_entree:
        with open(a.json_entree, encoding="utf-8") as f:
            donnees, lieu = json.load(f), a.ville
    else:
        zone, lieu, lat, lon = geocoder(a.ville)
        print(f"Zone : {lieu}", file=sys.stderr)
        time.sleep(1)  # politesse envers Nominatim (1 requête/seconde max)
        requete = construire_requete(CATEGORIES[a.categorie], zone, lat, lon, a.rayon)
        donnees = interroger_overpass(requete)

    vus, lignes = set(), []
    for el in donnees.get("elements", []):
        t = el.get("tags", {})
        if not t.get("name") or any(t.get(k) for k in CLES_SITE + CLES_CHAINE):
            continue
        if t.get("disused") or t.get("abandoned") or "disused:shop" in t or "was:amenity" in t:
            continue
        cle = (t["name"].lower(), adresse(t).lower())
        if cle in vus:
            continue
        vus.add(cle)
        lat = el.get("lat") or el.get("center", {}).get("lat", "")
        lon = el.get("lon") or el.get("center", {}).get("lon", "")
        lignes.append({
            "nom": t["name"],
            "categorie": categorie_de(t),
            "type": type_commerce(t),
            "cuisine": t.get("cuisine", "").replace(";", ", "),
            "adresse": adresse(t),
            "code_postal": t.get("addr:postcode", ""),
            "ville": t.get("addr:city", ""),
            "telephone": t.get("phone") or t.get("contact:phone", ""),
            "email": t.get("email") or t.get("contact:email", ""),
            "horaires": t.get("opening_hours", ""),
            "facebook": t.get("contact:facebook") or t.get("facebook", ""),
            "instagram": t.get("contact:instagram") or t.get("instagram", ""),
            "terrasse": t.get("outdoor_seating", ""),
            "vegetarien": t.get("diet:vegetarian", ""),
            "lat": lat, "lon": lon,
            "osm": f"https://www.openstreetmap.org/{el['type']}/{el['id']}",
            "score": score(t),
            "verification_web": "",   # rempli par le skill verifier-presence-web
            "statut": "a_verifier",
        })

    lignes.sort(key=lambda l: (-l["score"], l["nom"]))
    out = a.out or f"prospects-{a.categorie}-{a.ville.split(',')[0].strip().lower().replace(' ', '-')}.csv"
    if lignes:
        with open(out, "w", newline="", encoding="utf-8-sig") as f:  # utf-8-sig : lisible dans Excel
            w = csv.DictWriter(f, fieldnames=list(lignes[0].keys()), delimiter=";")
            w.writeheader()
            w.writerows(lignes)
    print(json.dumps({
        "zone": lieu, "categorie": a.categorie, "trouves": len(lignes),
        "avec_telephone": sum(1 for l in lignes if l["telephone"]),
        "fichier": os.path.abspath(out) if lignes else None,
        "top10": [{k: l[k] for k in ("nom", "type", "adresse", "telephone", "score")} for l in lignes[:10]],
    }, ensure_ascii=False, indent=2))


if __name__ == "__main__":
    main()
