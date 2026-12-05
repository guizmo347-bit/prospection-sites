<#
  Ajoute un commerce choisi par l'utilisateur au CSV de prospects (gratuit, sans clé API).
  Cherche le commerce dans OpenStreetMap (Nominatim) pour récupérer adresse, GPS, téléphone,
  horaires et réseaux. S'il est introuvable, la ligne est quand même ajoutée avec le nom et la
  ville, et la note « introuvable dans OpenStreetMap » : la vérification web la complète.
  Même CSV que trouver_commerces.ps1 (colonnes, séparateur ;, UTF-8 avec BOM).

  Exemples :
    powershell -NoProfile -ExecutionPolicy Bypass -File ajouter_commerce.ps1 -Nom "Fromagerie Dupont" -Ville "Montpellier"
    powershell -NoProfile -ExecutionPolicy Bypass -File ajouter_commerce.ps1 -Nom "Café Joseph" -Ville "Montpellier" -Lien "https://cafejoseph.fr"
    powershell -NoProfile -ExecutionPolicy Bypass -File ajouter_commerce.ps1 -Nom "Plomberie Martin" -Ville "Castelnau-le-Lez" -Categorie artisan
#>
param(
  [Parameter(Mandatory = $true)][string]$Nom,
  [Parameter(Mandatory = $true)][string]$Ville,
  [ValidateSet('', 'restaurant', 'cafe', 'artisan', 'artisan-bouche')]
  [string]$Categorie = '',
  [string]$Lien = '',
  [string]$Out = ''
)

$ErrorActionPreference = 'Stop'
$Cat = $Categorie  # copie modifiable : le paramètre, lui, est limité à la liste ValidateSet
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
try { [Console]::OutputEncoding = [Text.Encoding]::UTF8 } catch {}
$UserAgent = 'prospection-sites-plugin/1.0 (outil open source)'

$Colonnes = @('nom', 'categorie', 'type', 'cuisine', 'adresse', 'code_postal', 'ville', 'telephone', 'email',
  'horaires', 'facebook', 'instagram', 'terrasse', 'vegetarien', 'lat', 'lon', 'osm', 'score',
  'verification_web', 'statut', 'notes', 'source', 'offre', 'site_actuel', 'audit')

$Libelles = @{
  'restaurant' = 'Restaurant'; 'fast_food' = 'Restauration rapide'; 'ice_cream' = 'Glacier'
  'cafe' = 'Café'; 'bar' = 'Bar'; 'pub' = 'Bar'; 'tea' = 'Salon de thé'; 'bakery' = 'Boulangerie'
  'pastry' = 'Pâtisserie'; 'butcher' = 'Boucherie'; 'cheese' = 'Fromagerie'; 'chocolate' = 'Chocolatier'
  'confectionery' = 'Confiserie'; 'deli' = 'Épicerie fine'; 'seafood' = 'Poissonnerie'
  'greengrocer' = 'Primeur'; 'wine' = 'Caviste'
  'plumber' = 'Plombier'; 'electrician' = 'Électricien'; 'carpenter' = 'Menuisier'
  'joiner' = 'Menuisier'; 'painter' = 'Peintre'; 'locksmith' = 'Serrurier'
  'hvac' = 'Chauffagiste / climatisation'; 'roofer' = 'Couvreur'; 'tiler' = 'Carreleur'
  'plasterer' = 'Plâtrier'; 'stonemason' = 'Tailleur de pierre'; 'glaziery' = 'Vitrier'
  'shoemaker' = 'Cordonnier'; 'upholsterer' = 'Tapissier'; 'blacksmith' = 'Ferronnier'
  'cabinet_maker' = 'Ébéniste'; 'builder' = 'Maçon'; 'gardener' = 'Paysagiste'
}
$ShopsBouche = @('bakery', 'pastry', 'butcher', 'cheese', 'chocolate', 'confectionery', 'deli', 'seafood', 'greengrocer', 'wine')

function Get-Json([string]$Url) {
  $r = Invoke-WebRequest -Uri $Url -UserAgent $UserAgent -UseBasicParsing -TimeoutSec 60
  return ConvertFrom-Json -InputObject ([Text.Encoding]::UTF8.GetString($r.RawContentStream.ToArray()))
}
function Tag($tags, [string]$cle) {
  if (-not $tags) { return '' }
  $p = $tags.PSObject.Properties[$cle]
  if ($p) { return [string]$p.Value } else { return '' }
}
function Premier($tags, [string[]]$cles) {
  foreach ($c in $cles) { $v = Tag $tags $c; if ($v) { return $v } }
  return ''
}

# 1. Recherche du commerce (Nominatim, avec ses détails OSM)
$q = [uri]::EscapeDataString("$Nom, $Ville")
$res = @()
try {
  $res = @(Get-Json "https://nominatim.openstreetmap.org/search?q=$q&format=jsonv2&addressdetails=1&extratags=1&limit=5&countrycodes=fr,be,ch,lu,ca&accept-language=fr")
} catch { [Console]::Error.WriteLine("Nominatim injoignable : $($_.Exception.Message)") }
Start-Sleep -Seconds 1  # politesse envers Nominatim (1 requête/seconde)
$el = $res | Where-Object { @('amenity', 'shop', 'craft') -contains $_.category } | Select-Object -First 1

$ligne = [ordered]@{}
foreach ($c in $Colonnes) { $ligne[$c] = '' }
$ligne.nom = $Nom
$ligne.ville = $Ville
$ligne.statut = 'a_verifier'
$ligne.source = 'manuel'

if ($el) {
  $t = $el.extratags; $a = $el.address
  $ligne.nom = if ($el.name) { $el.name } else { $Nom }
  $ligne.type = if ($Libelles.ContainsKey($el.type)) { $Libelles[$el.type] } else { (Get-Culture).TextInfo.ToTitleCase(([string]$el.type).Replace('_', ' ')) }
  $ligne.cuisine = (Tag $t 'cuisine').Replace(';', ', ')
  $ligne.adresse = ((Tag $a 'house_number') + ' ' + (Tag $a 'road')).Trim()
  $ligne.code_postal = Tag $a 'postcode'
  $v = Premier $a @('city', 'town', 'village', 'municipality')
  if ($v) { $ligne.ville = $v }
  $ligne.telephone = Premier $t @('phone', 'contact:phone')
  $ligne.email = Premier $t @('email', 'contact:email')
  $ligne.horaires = Tag $t 'opening_hours'
  $ligne.facebook = Premier $t @('contact:facebook', 'facebook')
  $ligne.instagram = Premier $t @('contact:instagram', 'instagram')
  $ligne.terrasse = Tag $t 'outdoor_seating'
  $ligne.vegetarien = Tag $t 'diet:vegetarian'
  $ligne.lat = $el.lat; $ligne.lon = $el.lon
  $ligne.osm = "https://www.openstreetmap.org/$($el.osm_type)/$($el.osm_id)"
  $ligne.site_actuel = Premier $t @('website', 'contact:website', 'url')
  if (-not $Cat) {
    if ($el.category -eq 'craft') { $Cat = 'artisan' }
    elseif (@('cafe', 'bar', 'pub') -contains $el.type -or ($el.category -eq 'shop' -and $el.type -eq 'tea')) { $Cat = 'cafe' }
    elseif (@('restaurant', 'fast_food', 'ice_cream') -contains $el.type) { $Cat = 'restaurant' }
    elseif ($el.category -eq 'shop' -and $ShopsBouche -contains $el.type) { $Cat = 'artisan-bouche' }
  }
} else {
  $ligne.notes = 'introuvable dans OpenStreetMap : à compléter par la vérification web'
}
if (-not $Cat) { $Cat = 'autre' }
$ligne.categorie = $Cat

# 2. Lien donné par l'utilisateur : réseau social, fiche Google ou site actuel
if ($Lien) {
  if ($Lien -match 'facebook\.com') { $ligne.facebook = $Lien }
  elseif ($Lien -match 'instagram\.com') { $ligne.instagram = $Lien }
  elseif ($Lien -match 'google\.|goo\.gl|maps\.app') { $ligne.notes = (($ligne.notes + ' ; fiche Google : ' + $Lien).Trim(' ', ';')) }
  else { $ligne.site_actuel = $Lien }
}
$ligne.offre = if ($ligne.site_actuel) { 'refonte' } else { 'creation' }

$score = 0
if ($ligne.telephone) { $score += 3 }
if ($ligne.horaires) { $score += 1 }
if ($ligne.adresse) { $score += 1 }
if ($ligne.facebook -or $ligne.instagram) { $score += 2 }
if ($ligne.email) { $score += 1 }
$ligne.score = $score

# 3. Ajout au CSV de la ville et de la catégorie (créé s'il n'existe pas), sans doublon
# Métier inconnu : on n'écrit rien, il faut relancer avec -Categorie
if ($Cat -eq 'autre' -and -not $Out) {
  [pscustomobject][ordered]@{
    trouve_osm = [bool]$el
    categorie_requise = $true
    message = 'Métier non reconnu : relancer avec -Categorie restaurant|cafe|artisan|artisan-bouche'
    ligne = [pscustomobject]$ligne
  } | ConvertTo-Json -Depth 4
  exit 0
}
if (-not $Out) {
  $slug = ($Ville.Split(',')[0].Trim().ToLower() -replace '\s+', '-')
  $Out = "prospects-$Cat-$slug.csv"
}
$existantes = @()
if (Test-Path $Out) { $existantes = @(Get-Content -Path $Out -Encoding UTF8 -Raw | ConvertFrom-Csv -Delimiter ';') }
$nomMin = $ligne.nom.Trim().ToLower()
$adrMin = ([string]$ligne.adresse).Trim().ToLower()
# Même fiche OSM, ou même nom et adresses compatibles (l'une vide ou contenue dans l'autre)
$doublon = $existantes | Where-Object {
  ($ligne.osm -and $_.osm -eq $ligne.osm) -or (
    ([string]$_.nom).Trim().ToLower() -eq $nomMin -and (
      -not $_.adresse -or -not $adrMin -or
      ([string]$_.adresse).Trim().ToLower().Contains($adrMin) -or $adrMin.Contains(([string]$_.adresse).Trim().ToLower())))
} | Select-Object -First 1

if (-not $doublon) {
  $toutes = New-Object System.Collections.Generic.List[object]
  foreach ($l in @($existantes) + @([pscustomobject]$ligne)) {
    $o = [ordered]@{}
    foreach ($c in $Colonnes) { $p = $l.PSObject.Properties[$c]; $o[$c] = if ($p -and $null -ne $p.Value) { [string]$p.Value } else { '' } }
    foreach ($p in $l.PSObject.Properties) { if (-not $o.Contains($p.Name)) { $o[$p.Name] = [string]$p.Value } }
    if (-not $o['source']) { $o['source'] = 'osm' }
    if (-not $o['offre']) { $o['offre'] = 'creation' }
    $toutes.Add([pscustomobject]$o)
  }
  $enc = if ($PSVersionTable.PSVersion.Major -ge 6) { 'utf8BOM' } else { 'UTF8' }
  $toutes | Export-Csv -Path $Out -Delimiter ';' -NoTypeInformation -Encoding $enc
}

[pscustomobject][ordered]@{
  trouve_osm = [bool]$el
  deja_present = [bool]$doublon
  statut_existant = if ($doublon) { $doublon.statut } else { $null }
  fichier = (Resolve-Path $Out).Path
  ligne = if ($doublon) { $doublon } else { [pscustomobject]$ligne }
} | ConvertTo-Json -Depth 4
