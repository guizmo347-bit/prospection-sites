<#
  Trouve des commerces SANS site internet dans OpenStreetMap (gratuit, sans clé API).
  Avec -Refonte : trouve au contraire les commerces QUI ONT un site, pour proposer une refonte.
  Version PowerShell : fonctionne sur tout Windows 10/11 sans rien installer.
  Même logique et même CSV que trouver_commerces.py.

  Si le CSV existe déjà, les nouveaux commerces y sont AJOUTÉS : les lignes existantes (statut,
  notes, ajouts manuels) sont conservées telles quelles.

  Exemples :
    powershell -NoProfile -ExecutionPolicy Bypass -File trouver_commerces.ps1 -Categorie cafe -Ville "Nantes"
    powershell -NoProfile -ExecutionPolicy Bypass -File trouver_commerces.ps1 -Categorie artisan -Ville "Annecy" -Rayon 5000
    powershell -NoProfile -ExecutionPolicy Bypass -File trouver_commerces.ps1 -Categorie restaurant -Ville "Nantes" -Refonte
#>
param(
  [Parameter(Mandatory = $true)]
  [ValidateSet('restaurant', 'cafe', 'artisan', 'artisan-bouche', 'tout')]
  [string]$Categorie,
  [Parameter(Mandatory = $true)][string]$Ville,
  [int]$Rayon = 0,
  [string]$Out = '',
  [switch]$Refonte
)

$ErrorActionPreference = 'Stop'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
try { [Console]::OutputEncoding = [Text.Encoding]::UTF8 } catch {}

$UserAgent = 'prospection-sites-plugin/1.0 (outil open source)'
$Serveurs = @(
  'https://overpass-api.de/api/interpreter',
  'https://overpass.kumi.systems/api/interpreter',
  'https://overpass.private.coffee/api/interpreter'
)

$Categories = @{
  'restaurant'     = @('["amenity"="restaurant"]', '["amenity"="fast_food"]', '["amenity"="ice_cream"]')
  'cafe'           = @('["amenity"="cafe"]', '["shop"="tea"]', '["cuisine"~"(^|;)(matcha|bubble_tea|tea|coffee_shop)(;|$)"]')
  'artisan'        = @('["craft"]')
  'artisan-bouche' = @('["shop"~"^(bakery|pastry|butcher|cheese|chocolate|confectionery|deli|seafood|greengrocer|wine)$"]')
}
$Categories['tout'] = $Categories['restaurant'] + $Categories['cafe'] + $Categories['artisan'] + $Categories['artisan-bouche']

$ClesSite = @('website', 'contact:website', 'url', 'brand:website', 'website:menu')
$ClesChaine = @('brand', 'brand:wikidata', 'operator:wikidata')
# Une chaîne ou une franchise a toujours un site central : écartée dans les deux modes.
# Sans -Refonte, on écarte aussi tout commerce qui a déjà un site.
$ClesExclues = if ($Refonte) { $ClesChaine } else { $ClesSite + $ClesChaine }

# Colonnes du CSV, dans l'ordre. Les dernières servent au suivi (ajouts manuels, refontes).
$Colonnes = @('nom', 'categorie', 'type', 'cuisine', 'adresse', 'code_postal', 'ville', 'telephone', 'email',
  'horaires', 'facebook', 'instagram', 'terrasse', 'vegetarien', 'lat', 'lon', 'osm', 'score',
  'verification_web', 'statut', 'notes', 'source', 'offre', 'site_actuel', 'audit')

$Libelles = @{
  'restaurant' = 'Restaurant'; 'fast_food' = 'Restauration rapide'; 'ice_cream' = 'Glacier'
  'cafe' = 'Café'; 'tea' = 'Salon de thé'; 'bakery' = 'Boulangerie'; 'pastry' = 'Pâtisserie'
  'butcher' = 'Boucherie'; 'cheese' = 'Fromagerie'; 'chocolate' = 'Chocolatier'
  'confectionery' = 'Confiserie'; 'deli' = 'Épicerie fine'; 'seafood' = 'Poissonnerie'
  'greengrocer' = 'Primeur'; 'wine' = 'Caviste'
  'plumber' = 'Plombier'; 'electrician' = 'Électricien'; 'carpenter' = 'Menuisier'
  'joiner' = 'Menuisier'; 'painter' = 'Peintre'; 'locksmith' = 'Serrurier'
  'hvac' = 'Chauffagiste / climatisation'; 'roofer' = 'Couvreur'; 'tiler' = 'Carreleur'
  'plasterer' = 'Plâtrier'; 'stonemason' = 'Tailleur de pierre'; 'glaziery' = 'Vitrier'
  'shoemaker' = 'Cordonnier'; 'tailor' = 'Couturier / retouches'; 'dressmaker' = 'Couturier'
  'jeweller' = 'Bijoutier'; 'watchmaker' = 'Horloger'; 'photographer' = 'Photographe'
  'gardener' = 'Paysagiste'; 'builder' = 'Maçon'; 'upholsterer' = 'Tapissier'
  'key_cutter' = 'Reproduction de clés'; 'blacksmith' = 'Ferronnier'; 'cabinet_maker' = 'Ébéniste'
  'floorer' = 'Poseur de sols'; 'window_construction' = 'Menuiserie fenêtres'
  'metal_construction' = 'Métallerie'; 'electronics_repair' = 'Réparation électronique'
}

# Lit une page web et décode TOUJOURS en UTF-8 (sinon les accents sont abîmés sous PowerShell 5.1).
function Get-Json([string]$Url, [hashtable]$Body = $null) {
  if ($Body) {
    $r = Invoke-WebRequest -Uri $Url -Method Post -Body $Body -UserAgent $UserAgent -UseBasicParsing -TimeoutSec 180
  } else {
    $r = Invoke-WebRequest -Uri $Url -UserAgent $UserAgent -UseBasicParsing -TimeoutSec 60
  }
  $texte = [Text.Encoding]::UTF8.GetString($r.RawContentStream.ToArray())
  $obj = ConvertFrom-Json -InputObject $texte
  return $obj
}

function Tag($tags, [string]$cle) {
  $p = $tags.PSObject.Properties[$cle]
  if ($p) { return [string]$p.Value } else { return '' }
}
function Premier($tags, [string[]]$cles) {
  foreach ($c in $cles) { $v = Tag $tags $c; if ($v) { return $v } }
  return ''
}

# 1. Géocodage (Nominatim)
$q = [uri]::EscapeDataString($Ville)
$res = @(Get-Json "https://nominatim.openstreetmap.org/search?q=$q&format=json&limit=5&countrycodes=fr,be,ch,lu,ca&accept-language=fr")
if ($res.Count -eq 0) { throw "Lieu introuvable : « $Ville ». Essayez avec le code postal, ex. « Nantes 44000 »." }
$rel = $res | Where-Object { $_.osm_type -eq 'relation' } | Select-Object -First 1
$ref = if ($rel) { $rel } else { $res[0] }
[Console]::Error.WriteLine("Zone : $($ref.display_name)")
Start-Sleep -Seconds 1  # politesse envers Nominatim

# 2. Requête Overpass
if ($rel -and $Rayon -eq 0) {
  $areaId = 3600000000 + [int64]$rel.osm_id
  $entete = "area($areaId)->.zone;`n"
  $portee = '(area.zone)'
} else {
  $r = if ($Rayon -gt 0) { $Rayon } else { 2000 }
  $entete = ''
  $portee = "(around:$r,$($ref.lat),$($ref.lon))"
}
if ($Refonte) {
  # Seulement les commerces qui ont un site (clé website ou contact:website), hors chaînes.
  $blocs = foreach ($s in $Categories[$Categorie]) {
    "  nwr$s[`"name`"][`"website`"][!`"brand`"]$portee;"
    "  nwr$s[`"name`"][`"contact:website`"][!`"brand`"]$portee;"
  }
} else {
  $exclusions = '[!"website"][!"contact:website"][!"url"][!"brand"]'
  $blocs = $Categories[$Categorie] | ForEach-Object { "  nwr$_[`"name`"]$exclusions$portee;" }
}
$requete = "[out:json][timeout:90];`n$entete(`n" + ($blocs -join "`n") + "`n);`nout center tags;"

$donnees = $null; $erreur = $null
# 3 tours sur tous les serveurs, avec une attente croissante : les serveurs gratuits saturent parfois.
foreach ($tour in 0..2) {
  if ($tour -gt 0) {
    [Console]::Error.WriteLine("Serveurs OpenStreetMap saturés, nouvel essai dans $(30 * $tour) s...")
    Start-Sleep -Seconds (30 * $tour)
  }
  foreach ($s in $Serveurs) {
    try {
      $rep = Get-Json $s @{ data = $requete }
      # Overpass peut répondre "200 OK" avec une erreur dans "remark" (timeout, mémoire).
      if ($rep.PSObject.Properties['remark'] -and @($rep.elements).Count -eq 0) { throw $rep.remark }
      $donnees = $rep; break
    }
    catch { $erreur = $_; Start-Sleep -Seconds 3 }  # serveur saturé (page d'erreur au lieu du JSON), timeout...
  }
  if ($donnees) { break }
}
if (-not $donnees) {
  throw "Les serveurs OpenStreetMap sont saturés pour le moment. Réessayez dans quelques minutes, ou réduisez la zone (-Rayon). Détail : $erreur"
}

# 3. Filtrage et mise en forme
$vus = @{}
$lignes = New-Object System.Collections.Generic.List[object]
foreach ($el in $donnees.elements) {
  $t = $el.tags
  if (-not $t) { continue }
  $nom = Tag $t 'name'
  if (-not $nom) { continue }
  if ($ClesExclues | Where-Object { Tag $t $_ }) { continue }
  if ((Tag $t 'disused') -or (Tag $t 'abandoned') -or (Tag $t 'disused:shop') -or (Tag $t 'was:amenity')) { continue }

  $adresse = ((Tag $t 'addr:housenumber') + ' ' + (Tag $t 'addr:street')).Trim()
  $cle = ($nom + '|' + $adresse).ToLower()
  if ($vus.ContainsKey($cle)) { continue }
  $vus[$cle] = $true

  $type = ''
  foreach ($k in 'craft', 'shop', 'amenity') {
    $v = Tag $t $k
    if ($v) { $type = if ($Libelles.ContainsKey($v)) { $Libelles[$v] } else { (Get-Culture).TextInfo.ToTitleCase($v.Replace('_', ' ')) }; break }
  }
  $amenity = Tag $t 'amenity'; $shop = Tag $t 'shop'
  $cat = 'autre'
  if (Tag $t 'craft') { $cat = 'artisan' }
  elseif ($amenity -eq 'cafe' -or $shop -eq 'tea') { $cat = 'cafe' }
  elseif (@('restaurant', 'fast_food', 'ice_cream') -contains $amenity) { $cat = 'restaurant' }
  elseif ($shop) { $cat = 'artisan-bouche' }

  $tel = Premier $t @('phone', 'contact:phone')
  $fb = Premier $t @('contact:facebook', 'facebook')
  $insta = Premier $t @('contact:instagram', 'instagram')
  $mail = Premier $t @('email', 'contact:email')
  $score = 0
  if ($tel) { $score += 3 }
  if (Tag $t 'opening_hours') { $score += 1 }
  if (Tag $t 'addr:street') { $score += 1 }
  if ($fb -or $insta) { $score += 2 }
  if ($mail) { $score += 1 }

  $lat = if ($el.PSObject.Properties['lat']) { $el.lat } elseif ($el.center) { $el.center.lat } else { '' }
  $lon = if ($el.PSObject.Properties['lon']) { $el.lon } elseif ($el.center) { $el.center.lon } else { '' }

  $lignes.Add([pscustomobject][ordered]@{
    nom = $nom; categorie = $cat; type = $type
    cuisine = (Tag $t 'cuisine').Replace(';', ', ')
    adresse = $adresse; code_postal = Tag $t 'addr:postcode'; ville = Tag $t 'addr:city'
    telephone = $tel; email = $mail; horaires = Tag $t 'opening_hours'
    facebook = $fb; instagram = $insta
    terrasse = Tag $t 'outdoor_seating'; vegetarien = Tag $t 'diet:vegetarian'
    lat = $lat; lon = $lon
    osm = "https://www.openstreetmap.org/$($el.type)/$($el.id)"
    score = $score; verification_web = ''; statut = 'a_verifier'; notes = ''
    source = 'osm'
    offre = if ($Refonte) { 'refonte' } else { 'creation' }
    site_actuel = Premier $t @('website', 'contact:website', 'url')
    audit = ''
  })
}

# 4. Fusion avec le CSV existant : on garde les lignes déjà présentes (statut, notes, ajouts manuels)
#    et on n'ajoute que les nouveaux commerces (même nom + même adresse = même commerce).
if (-not $Out) {
  $slug = ($Ville.Split(',')[0].Trim().ToLower() -replace '\s+', '-')
  $Out = "prospects-$Categorie-$slug.csv"
}
$existantes = @()
if (Test-Path $Out) {
  $existantes = @(Get-Content -Path $Out -Encoding UTF8 -Raw | ConvertFrom-Csv -Delimiter ';')
}
$connus = @{}
$osmConnus = @{}
foreach ($e in $existantes) {
  $connus[(($e.nom + '|' + $e.adresse).ToLower())] = $true
  if ($e.osm) { $osmConnus[$e.osm] = $true }
}
# Déjà présent = même fiche OSM (même si l'adresse a été corrigée à la main) ou même nom + adresse
$nouvelles = @($lignes | Where-Object {
  -not ($_.osm -and $osmConnus.ContainsKey($_.osm)) -and -not $connus.ContainsKey((($_.nom + '|' + $_.adresse).ToLower()))
})

$toutes = New-Object System.Collections.Generic.List[object]
foreach ($l in @($existantes) + $nouvelles) {
  $o = [ordered]@{}
  foreach ($c in $Colonnes) { $p = $l.PSObject.Properties[$c]; $o[$c] = if ($p -and $null -ne $p.Value) { [string]$p.Value } else { '' } }
  # Colonnes ajoutées après coup (autres que les nôtres) : conservées en fin de ligne.
  foreach ($p in $l.PSObject.Properties) { if (-not $o.Contains($p.Name)) { $o[$p.Name] = [string]$p.Value } }
  if (-not $o['source']) { $o['source'] = 'osm' }
  if (-not $o['offre']) { $o['offre'] = 'creation' }
  $toutes.Add([pscustomobject]$o)
}
$tries = @($toutes | Sort-Object @{ Expression = { [int]('0' + ($_.score -replace '\D', '')) }; Descending = $true }, @{ Expression = 'nom'; Descending = $false })

# 5. Export CSV (séparateur ; et UTF-8 avec BOM pour Excel)
$chemin = $null
if ($tries.Count -gt 0) {
  $enc = if ($PSVersionTable.PSVersion.Major -ge 6) { 'utf8BOM' } else { 'UTF8' }
  $tries | Export-Csv -Path $Out -Delimiter ';' -NoTypeInformation -Encoding $enc
  $chemin = (Resolve-Path $Out).Path
}

[pscustomobject][ordered]@{
  zone = $ref.display_name
  categorie = $Categorie
  mode = if ($Refonte) { 'refonte' } else { 'creation' }
  trouves = $lignes.Count
  ajoutes = $nouvelles.Count
  deja_presents = $lignes.Count - $nouvelles.Count
  total_fichier = $tries.Count
  avec_telephone = @($nouvelles | Where-Object { $_.telephone }).Count
  fichier = $chemin
  top10_ajoutes = @($nouvelles | Sort-Object @{ Expression = 'score'; Descending = $true } | Select-Object -First 10 | ForEach-Object {
      [pscustomobject][ordered]@{ nom = $_.nom; type = $_.type; adresse = $_.adresse; telephone = $_.telephone; site_actuel = $_.site_actuel; score = $_.score } })
} | ConvertTo-Json -Depth 4
