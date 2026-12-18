<#
  Bouwt de productpagina's (vloersoorten + interieur, behang, raamdecoratie)
  uit een sjabloon. Inhoud staat per pagina in tools/content/<naam>.json;
  dit script schrijft de HTML naar de plek uit het veld "file".
  Gebruik (vanuit de projectmap):
    powershell -NoProfile -ExecutionPolicy Bypass -File tools/build-pages.ps1
  Teksten mogen HTML bevatten (bijv. &amp; of een <a>-link).

  Indeling (nov. 2026, naar knulst.nl): beeld voorop, tekst kort zichtbaar
  en de rest achter "Lees meer" / uitklapvragen. Elke pagina krijgt foto's
  uit een beeldenpool per onderwerp (zie $POOLS); met "gallery": [..] in de
  JSON kun je eigen foto's voorrang geven.
#>
param([string]$Root = (Split-Path -Parent $PSScriptRoot))

$utf8 = New-Object Text.UTF8Encoding($false)

$FLOORS = @(
  @{ label = "PVC vloeren"; href = "/vloeren/pvc.html" },
  @{ label = "Houten vloeren"; href = "/vloeren/hout.html" },
  @{ label = "Laminaat"; href = "/vloeren/laminaat.html" },
  @{ label = "Tegelvloeren"; href = "/vloeren/tegelvloer.html" },
  @{ label = "Vloerbedekking"; href = "/vloeren/vloerbedekking.html" },
  @{ label = "Gietvloeren"; href = "/vloeren/gietvloer.html" },
  @{ label = "Hybride houtenvloeren"; href = "/vloeren/hybride-houtenvloer.html" },
  @{ label = "Traprenovatie"; href = "/vloeren/traprenovatie.html" },
  @{ label = "Totaalverbouwing"; href = "/vloeren/totaalverbouwing.html" }
)
$INTERIOR = @(
  @{ label = "Interieur op maat"; href = "/interieur/index.html" },
  @{ label = "Behang"; href = "/interieur/behang.html" },
  @{ label = "Raamdecoratie"; href = "/interieur/raamdecoratie.html" },
  @{ label = "Alle vloeren"; href = "/vloeren/index.html" }
)
# Onderdelen van Interieur op maat (group "maatwerk"), elk een eigen pagina.
$MAATWERK = @(
  @{ label = "Kasten op maat"; href = "/interieur/kasten-op-maat.html" },
  @{ label = "Deuren en wanden op maat"; href = "/interieur/deuren-en-wanden-op-maat.html" },
  @{ label = "Meubels op maat"; href = "/interieur/meubels-op-maat.html" },
  @{ label = "Alles over interieur op maat"; href = "/interieur/index.html" }
)

# Beeldenpools per onderwerp: hieruit vullen we de foto's die een pagina zelf
# niet heeft (intro, voordelen, inspiratie, vragen).
$U = "https://images.unsplash.com/photo-"
$R = "/assets/img/real/"
$POOLS = @{
  # Beeldtaal (nov. 2026, zie moodboard "Beeldtaal Vloerenspecialist"): warm
  # strijklicht, aardse tinten, materiaal in de hoofdrol. Geen koele,
  # groothoekige catalogus- of vastgoedfoto's toevoegen.
  vloeren = @(
    "$($R)visgraat-detail-1400.jpg", "$($U)1724931498964-a1f392ba9ace", "$($R)visgraat-kastenwand-1800.jpg",
    "$($U)1785333765025-3796bb7d1ce2", "$($U)1722942117261-ec876f53cc5b", "$($U)1562582664-8a8803c031ca",
    "$($U)1716315325541-776e39f9725f", "$($U)1560506267-6dcb84978bf6", "$($U)1586374574216-20c5d3a466ee",
    "$($U)1722942116037-97e84b56c990", "$($U)1546940084-6333670a0666", "$($U)1767634920578-fec1a2580c00",
    "$($U)1795239826280-855c34e787cb", "$($R)tapijt-pouf-1-1800.jpg"
  )
  behang = @(
    "$($R)behang-woonkamer-1800.jpg", "$($U)1780672823907-07fb6661c31a", "$($R)renostuc-bedroom-sage-1600.jpg",
    "$($U)1759774313806-7c564f3bd592", "$($R)renostuc-paneelwand-1800.jpg", "$($U)1783855844295-6a0bcd6de993",
    "$($R)renostuc-bedroom-brown-1600.jpg", "$($U)1788927775194-70e9b280dd79", "$($U)1780672823896-fc266a8d5ecb",
    "$($R)meubels-op-maat-1600.jpg"
  )
  raam = @(
    "$($R)gordijn-linnen-stoel-1800.jpg", "$($R)mv-dawn-1400.jpg", "$($R)gordijn-caramel-tapijt-1800.jpg",
    "$($R)gordijn-wit-sculptuur-1800.jpg", "$($R)raamdecoratie-woonkamer-1800.jpg",
    "$($R)gordijn-sheer-tapijt-blauw-1800.jpg", "$($R)mv-rose-1400.jpg", "$($R)gordijn-linnen-blauw-tapijt-1800.jpg",
    "$($U)1682421938316-4b186e25174c", "$($U)1776972334786-ae17d81b4572", "$($U)1689155627959-03a8e553ef33",
    "$($U)1761281946760-93237ce9e628", "$($U)1623658423238-8307df454e11", "$($R)gordijn-velvet-zwart-1800.jpg"
  )
  maatwerk = @(
    "$($R)raffito-inloopkast-eiken-1800.jpg", "$($R)raffito-taatsdeuren-brons-1800.jpg", "$($R)maatkast-zwart-noten-1800.jpg",
    "$($R)raffito-meubel-walnoot-1800.jpg", "$($R)raffito-schuifdeur-woonkamer-1800.jpg", "$($R)raffito-kast-walnoot-1800.jpg",
    "$($R)bruynzeel-taatsdeur-zwart-1800.jpg", "$($R)raffito-hangmeubel-slaapkamer-1800.jpg", "$($R)raffito-omlijste-deuren-walnoot-1800.jpg",
    "$($R)visgraat-kastenwand-1800.jpg", "$($R)meubels-op-maat-1600.jpg", "$($R)kasten-garderobe-1800.jpg",
    "$($R)raffito-dressoir-eiken-1800.jpg", "$($R)raffito-glaswand-keuken-1800.jpg"
  )
}

# Echte Google-reviews (bedrijfsprofiel, nov. 2026); zelfde selectie als de
# homepage. Alleen voornaam + initiaal. Cijfer bijwerken als het verandert.
$GOOGLE_REVIEWS = "https://share.google/7Lkc1Gba8safAnbRU"
$QUOTES = @(
  @{ q = "Echt een mooi bedrijf. Duidelijke offerte, snelle levering, goede communicatie en een mooie pvc-vloer met vloerverwarming. Alles was goed op elkaar afgestemd en het had echt niet beter of sneller gekund. Helemaal top!"; who = "Sergio M." },
  @{ q = "Ik ben zeer tevreden over de service en de visgraat vloer die bij mij gelegd is. Echt vakwerk."; who = "Thijs v.d. B." },
  @{ q = "Fijn geholpen, goede uitleg gehad over verschillende opties. Denken met je mee."; who = "Yvonne B." },
  @{ q = "Hier kun je gerust langsgaan! Had redelijke spoed maar was geen probleem en uiteindelijk vakwerk dus een echte aanrader!"; who = "Tim K." },
  @{ q = "De vloer ligt er perfect in en de werknemers hadden ook nog nuttige tips. Dus al bij al een aanrader."; who = "Jo P." }
)

$CHECK = '<svg viewBox="0 0 24 24" aria-hidden="true"><path d="M5 12.5l4.2 4.2L19 7" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round"/></svg>'

function Img([string]$src, [int]$w) {
  if ($src -like "*images.unsplash.com*") { return "$src" + "?q=75&amp;auto=format&amp;fit=crop&amp;w=$w" }
  if ($src -like "*images.pexels.com*") { return ($src -replace "\?.*$", "") + "?auto=compress&amp;cs=tinysrgb&amp;w=$w" }
  if ($w -le 900) {
    if ($src -like "*-1800.jpg") { return $src -replace "-1800\.jpg$", "-900.jpg" }
    if ($src -like "*-1400.jpg") { return $src -replace "-1400\.jpg$", "-600.jpg" }
  }
  return $src
}
function Key([string]$src) { return ($src -replace "\?.*$", "" -replace "-(600|900|1400|1600|1800)\.jpg$", "" -replace "visgraat-detail", "visgraat-keuken" -replace "tapijt-pouf-2", "tapijt-pouf-1") }
function Paras($list) { ($list | ForEach-Object { "<p>$_</p>" }) -join "`n          " }

# Afbeeldingsattributen (nov. 2026):
# - width/height op elke foto, zodat de browser ruimte vrijhoudt en de pagina
#   niet verspringt. Lokale foto's meten we zelf; voor Unsplash/Pexels staat
#   de beeldverhouding in tools/image-sizes.json (nieuwe foto? voeg hem daar toe).
# - lokale foto's die in meerdere formaten bestaan (naam-900.jpg + naam-1800.jpg)
#   krijgen srcset + sizes, zodat telefoons de kleine versie laden.
# - sizes per plek in het sjabloon, gemeten op 390/600/820/1100/1440 px breed.
# Breedte/hoogte uit de bestandskop lezen (JPEG/PNG), zodat het script ook
# zonder System.Drawing draait (bijv. PowerShell op macOS/Linux).
function ReadImageSize([string]$path) {
  $b = [IO.File]::ReadAllBytes($path)
  if ($b.Length -gt 24 -and $b[0] -eq 0x89 -and $b[1] -eq 0x50) {
    return @((([int]$b[16] -shl 24) -bor ([int]$b[17] -shl 16) -bor ([int]$b[18] -shl 8) -bor $b[19]), (([int]$b[20] -shl 24) -bor ([int]$b[21] -shl 16) -bor ([int]$b[22] -shl 8) -bor $b[23]))
  }
  if ($b.Length -lt 4 -or $b[0] -ne 0xFF -or $b[1] -ne 0xD8) { return $null }
  $i = 2
  while ($i + 9 -lt $b.Length) {
    if ([int]$b[$i] -ne 0xFF) { $i++; continue }
    $m = $b[$i + 1]
    if ($m -eq 0xD8 -or $m -eq 0x01 -or ($m -ge 0xD0 -and $m -le 0xD7) -or $m -eq 0xFF) { $i++; continue }
    $len = ([int]$b[$i + 2] -shl 8) -bor $b[$i + 3]
    if (($m -ge 0xC0 -and $m -le 0xCF) -and $m -ne 0xC4 -and $m -ne 0xC8 -and $m -ne 0xCC) {
      return @((([int]$b[$i + 7] -shl 8) -bor $b[$i + 8]), (([int]$b[$i + 5] -shl 8) -bor $b[$i + 6]))
    }
    $i += 2 + $len
  }
  return $null
}
$REMOTE_DIMS = @{}
(Get-Content (Join-Path $PSScriptRoot "image-sizes.json") -Raw -Encoding UTF8 | ConvertFrom-Json).PSObject.Properties | ForEach-Object { $REMOTE_DIMS[$_.Name] = $_.Value }
$LOCAL_DIMS = @{}
function LocalDims([string]$url) {
  if (-not $LOCAL_DIMS.ContainsKey($url)) {
    $f = Join-Path $Root $url.TrimStart("/")
    if (Test-Path -LiteralPath $f) { $LOCAL_DIMS[$url] = ReadImageSize $f }
    else { $LOCAL_DIMS[$url] = $null }
  }
  return $LOCAL_DIMS[$url]
}
function Dims([string]$src, [string]$url, [int]$w) {
  if ($src -match "images\.unsplash\.com/photo-([\w-]+)") { $k = "unsplash:" + $Matches[1] }
  elseif ($src -match "pexels-photo-(\d+)") { $k = "pexels:" + $Matches[1] }
  else { return LocalDims $url }
  $r = $REMOTE_DIMS[$k]
  if (-not $r) { Write-Warning "Geen maten bekend voor $k - voeg hem toe aan tools/image-sizes.json"; return $null }
  if ($w -gt $r[0]) { $w = $r[0] }  # wordt niet groter geleverd dan het origineel
  return @($w, [int][math]::Round($w * $r[1] / $r[0]))
}
function Variants([string]$url) {
  if ($url -notmatch "^/assets/img/real/(.+)-\d+\.jpg$") { return @() }
  $name = $Matches[1]
  # Alleen versies met een echt andere breedte tellen mee: sommige "-1800"
  # bestanden zijn even groot als hun "-900" broertje; dan geen srcset.
  $widths = @{}
  return @(Get-ChildItem -LiteralPath (Join-Path $Root "assets/img/real") -Filter "$name-*.jpg" |
    Where-Object { $_.Name -match ("^" + [regex]::Escape($name) + "-\d+\.jpg$") } |
    ForEach-Object { "/assets/img/real/$($_.Name)" } |
    Sort-Object @{ Expression = { (LocalDims $_)[0] } }, @{ Expression = { $_ -ne $url } } |
    Where-Object { $vw = (LocalDims $_)[0]; if ($widths.ContainsKey($vw)) { $false } else { $widths[$vw] = 1; $true } })
}
# Verhouding (breedte/hoogte) van elk fotovak zoals het op desktop en mobiel getoond wordt.
# Een liggende foto in een staand vak wordt bijgesneden en dus ingezoomd; dan moet de
# browser een groter bestand kiezen dan de breedte van het vak doet vermoeden.
$SLOT_RATIO = @{ introBig = 1.25; introSmall = 0.75; feature = 1.33; split = 0.8; mosaicBig = 0.85; mosaic = 0.88; mosaicWide = 1.67; faq = 1.33; cta = 0.67 }
function ScaleSizes([string]$sizes, [double]$f) {
  if ($f -le 1.01) { return $sizes }
  return (($sizes -split ",\s*") | ForEach-Object {
    if ($_ -match "^(.*?)(\d+(?:\.\d+)?)(px|vw)$") { "$($Matches[1])$([int][math]::Ceiling([double]$Matches[2] * $f))$($Matches[3])" } else { $_ }
  }) -join ", "
}
function ImgAttrs([string]$src, [int]$w, [string]$sizes, [string]$slot = "") {
  $url = Img $src $w
  $a = "src=""$url"""
  $vs = Variants $url
  if ($slot -and $SLOT_RATIO.ContainsKey($slot) -and $vs.Count -gt 1) {
    $big = LocalDims $vs[-1]
    if ($big) { $sizes = ScaleSizes $sizes ((($big[0] / $big[1]) / $SLOT_RATIO[$slot])) }
  }
  if ($vs.Count -gt 1 -and $sizes) {
    $a += " srcset=""" + (($vs | ForEach-Object { "$_ $((LocalDims $_)[0])w" }) -join ", ") + """ sizes=""$sizes"""
  }
  $d = Dims $src $url $w
  if ($d) { $a += " width=""$($d[0])"" height=""$($d[1])""" }
  return $a
}
$SZ = @{
  hero       = "100vw"
  introBig   = "(max-width: 900px) 75vw, 590px"
  introSmall = "(max-width: 900px) 40vw, 280px"
  type       = "(max-width: 640px) 70vw, (max-width: 1100px) 50vw, 440px"
  feature    = "(max-width: 900px) 92vw, 840px"
  split      = "(max-width: 900px) 92vw, 650px"
  mosaicBig  = "(max-width: 900px) 92vw, 600px"
  mosaic     = "(max-width: 900px) 45vw, 390px"
  mosaicWide = "(max-width: 900px) 92vw, 790px"
  faq        = "500px"
  cta        = "(max-width: 900px) 92vw, 810px"
  rel        = "(max-width: 640px) 40vw, (max-width: 1100px) 45vw, 280px"
}

# Eerst alle pagina's lezen: hun hoofdfoto gebruiken we voor de "Bekijk ook"-tegels.
$HERO = @{}
Get-ChildItem (Join-Path $PSScriptRoot "content\*.json") | ForEach-Object {
  $j = Get-Content $_.FullName -Raw -Encoding UTF8 | ConvertFrom-Json
  $HERO["/$($j.file)"] = $j.heroImg
}
$HERO["/vloeren/index.html"] = "$($U)1724931498964-a1f392ba9ace"

Get-ChildItem (Join-Path $PSScriptRoot "content\*.json") | ForEach-Object {
  $file = $_
  $d = Get-Content $file.FullName -Raw -Encoding UTF8 | ConvertFrom-Json
  $inheritFrom = $d.inherit
  # Subpagina's kunnen gedeelde blokken (voordelen, tips, merken, kom-langs,
  # uitgelicht) overnemen van hun hoofdpagina: "inherit": "behang.json".
  if ($d.inherit) {
    $p = Get-Content (Join-Path $PSScriptRoot "content\$($d.inherit)") -Raw -Encoding UTF8 | ConvertFrom-Json
    foreach ($k in @("feature", "benefits", "info", "brands", "cta")) {
      if (-not $d.$k -and $p.$k) { $d | Add-Member -NotePropertyName $k -NotePropertyValue $p.$k }
    }
  }
  $out = Join-Path $Root $d.file
  $isFloor = $d.group -eq "vloeren"
  $isMaatwerk = $d.group -eq "maatwerk"

  # ---- Beeld voor deze pagina: eigen foto's eerst, dan de pool ----
  $poolName = "maatwerk"
  if ($isFloor) { $poolName = "vloeren" }
  elseif ($d.file -match "behang|renostuc" -or $inheritFrom -eq "behang.json") { $poolName = "behang" }
  elseif ($d.file -match "raamdecoratie|gordijn|jaloezie" -or $inheritFrom -eq "raamdecoratie.json") { $poolName = "raam" }
  $used = @{}
  foreach ($s in @($d.heroImg, $d.feature.img, $d.featureImg, $d.cta.img, $d.introImg, $d.introSmallImg, $d.benefitsImg, $d.infoImg) + @($d.mosaic)) { if ($s) { $used[(Key $s)] = 1 } }
  $cands = @()
  if ($d.gallery) { $cands += $d.gallery }
  if ($d.types) { $d.types.items | Where-Object { $_.img } | ForEach-Object { $used[(Key $_.img)] = 1 } }
  $cands += $POOLS[$poolName]
  # Interieurpaginas lenen bij elkaar als hun eigen pool op is.
  $BORROW = @{ behang = @("maatwerk", "raam"); raam = @("maatwerk", "behang"); maatwerk = @("behang", "raam") }
  if (-not $isFloor) { foreach ($pn in $BORROW[$poolName]) { $cands += $POOLS[$pn] } }
  $queue = New-Object System.Collections.ArrayList
  foreach ($c in $cands) { $k = Key $c; if (-not $used.ContainsKey($k)) { $used[$k] = 1; [void]$queue.Add($c) } }
  $script:qi = 0
  function NextImg { if ($queue.Count -eq 0) { return $d.heroImg }; $v = $queue[$script:qi % $queue.Count]; $script:qi++; return $v }
  $alt = $d.heroAlt

  # Kruimelpad
  $crumb = '<a href="/index.html">Home</a><span class="sep">/</span>'
  if ($isFloor) { $crumb += '<a href="/vloeren/index.html">Vloeren</a><span class="sep">/</span>' }
  if ($isMaatwerk) { $crumb += '<a href="/interieur/index.html">Interieur op maat</a><span class="sep">/</span>' }
  if ($d.parent) { $crumb += "<a href=""$($d.parent.href)"">$($d.parent.label)</a><span class=""sep"">/</span>" }
  $crumb += "<span aria-current=""page"">$($d.name)</span>"

  # ---- 2 - Intro: twee foto's links, korte tekst rechts, rest achter "Lees meer" ----
  # Vaste foto's per blok (introImg, introSmallImg, benefitsImg, mosaic[]) gaan voor de automatische wachtrij.
  $introBig = if ($d.introImg) { $d.introImg } else { NextImg }
  $introSmall = if ($d.introSmallImg) { $d.introSmallImg } else { NextImg }
  $introAlt = if ($d.introAlt) { $d.introAlt } else { $alt }
  $aboutFirst = $d.about.paras | Select-Object -First 1
  $aboutRest = @($d.about.paras | Select-Object -Skip 1)
  $aboutMore = ""
  if ($aboutRest.Count -gt 0) {
    $aboutMore = @"

          <details class="pr-more">
            <summary><span class="pr-more-open">Lees meer</span><span class="pr-more-close">Minder lezen</span></summary>
            $(Paras $aboutRest)
          </details>
"@
  }

  # ---- 3 - Soorten: fotokaarten (elke soort krijgt een foto) ----
  $typesSection = ""
  if ($d.types -and $d.types.items.Count -gt 0) {
  $types = ($d.types.items | ForEach-Object {
    $id = if ($_.id) { " id=""$($_.id)""" } else { "" }
    $src = if ($_.img) { $_.img } else { NextImg }
    $talt = if ($_.alt) { $_.alt } else { "$($_.title) &mdash; $($d.name)" }
    $tags = if ($_.tags) { '<div class="tag-row">' + (($_.tags | ForEach-Object { "<span class=""tag"">$_</span>" }) -join "") + '</div>' } else { "" }
    $moreLabel = if ($_.more) { $_.more } else { "Meer over $($_.title.ToLower())" }
    $more = if ($_.href) { "<a class=""btn-text pr-type-more"" href=""$($_.href)"">$moreLabel <span class=""arrow"">&rarr;</span></a>" } else { "" }
    @"
        <article class="pr-type"$id>
          <div class="pr-type-media"><img $(ImgAttrs $src 900 $SZ.type) alt="$talt" loading="lazy"></div>
          <div class="pr-type-body">
            <h3>$($_.title)</h3>
            <p>$($_.text)</p>
            $tags$more
          </div>
        </article>
"@
  }) -join "`n"
  $cols = [Math]::Min($d.types.items.Count, 4)
  if ($d.types.items.Count -eq 5) { $cols = 3 }
  $typesSection = @"

  <!-- 3 - Soorten: fotokaarten -->
  <section class="pr-section is-surface" data-review-id="soorten" data-review-label="Soorten">
    <div class="wrap">
      <div class="pr-head">
        <div>
          <h2>$($d.types.h2)</h2>
          <p class="eyebrow">$($d.types.eyebrow)</p>
        </div>
        <p class="pr-head-text">$($d.types.text)</p>
      </div>
      <div class="pr-types" style="--cols: $cols">
$types
      </div>
    </div>
  </section>
"@
  }

  # ---- 4 - Uitgelicht ----
  $featureSection = ""
  if ($d.feature) {
    # "featureImg"/"featureAlt": eigen foto voor Uitgelicht, ook als het blok wordt overgenomen van de hoofdpagina.
    $ftImg = if ($d.featureImg) { $d.featureImg } else { $d.feature.img }
    $ftAlt = if ($d.featureAlt) { $d.featureAlt } elseif ($d.featureImg) { $alt } else { $d.feature.alt }
    $featureSection = @"

  <!-- 4 - Uitgelicht: grote foto op een beige vlak -->
  <section class="pr-feature" data-review-id="uitgelicht" data-review-label="Uitgelicht">
    <div class="wrap pr-feature-grid">
      <div class="pr-feature-media">
        <img $(ImgAttrs $ftImg 1600 $SZ.feature "feature") alt="$ftAlt" loading="lazy">
      </div>
      <div class="pr-feature-copy">
        <p class="eyebrow">$($d.feature.eyebrow)</p>
        <h2>$($d.feature.h2)</h2>
        <p>$($d.feature.text)</p>
        <a class="btn btn-outline" href="/afspraak.html">Plan uw showroombezoek</a>
      </div>
    </div>
  </section>
"@
  }

  # ---- 5 - Voordelen: foto links, korte lijst met vinkjes rechts ----
  $benefitsSection = ""
  if ($d.benefits) {
    $bImg = if ($d.benefitsImg) { $d.benefitsImg } else { NextImg }
    $bAlt = if ($d.benefitsAlt) { $d.benefitsAlt } else { $alt }
    $benefits = ($d.benefits.items | ForEach-Object {
      "          <li class=""pr-benefit""><span class=""pr-benefit-ico"">$CHECK</span><div><h3>$($_.title)</h3><p>$($_.text)</p></div></li>"
    }) -join "`n"
    $benefitsSection = @"

  <!-- 5 - Voordelen: foto + vinkjes -->
  <section class="pr-section pr-split-sec" data-review-id="voordelen" data-review-label="Voordelen">
    <div class="wrap pr-split">
      <div class="pr-split-media">
        <img $(ImgAttrs $bImg 1400 $SZ.split "split") alt="$bAlt" loading="lazy">
        <p class="pr-split-note">Liever zelf voelen en vergelijken? <a href="/showroom.html">Kom langs in de showroom</a></p>
      </div>
      <div class="pr-split-copy">
        <h2>$($d.benefits.h2)</h2>
        <p class="eyebrow">Voordelen</p>
        <ul class="pr-benefits">
$benefits
        </ul>
      </div>
    </div>
  </section>
"@
  }

  # ---- 6 - Inspiratie: fotomozaiek ----
  $m = @(0..3 | ForEach-Object { if ($d.mosaic -and $d.mosaic[$_]) { $d.mosaic[$_] } else { NextImg } })
  $mosaic = @"

  <!-- 6 - Inspiratie: fotomozaiek -->
  <section class="pr-section pr-inspire" data-review-id="inspiratie" data-review-label="Inspiratie">
    <div class="wrap">
      <div class="pr-head">
        <div>
          <h2>Laat u inspireren</h2>
          <p class="eyebrow">Binnenkijken</p>
        </div>
        <p class="pr-head-text">Een greep uit wat er mogelijk is met $($d.name.ToLower()). In onze showroom ziet u alles op ware grootte, in complete woonopstellingen. <a class="btn-text" href="/inspiratie/projecten.html">Bekijk projecten <span class="arrow">&rarr;</span></a></p>
      </div>
      <div class="pr-mosaic">
        <figure class="is-big"><img $(ImgAttrs $m[0] 1400 $SZ.mosaicBig "mosaicBig") alt="$alt" loading="lazy"></figure>
        <figure><img $(ImgAttrs $m[1] 900 $SZ.mosaic "mosaic") alt="$alt" loading="lazy"></figure>
        <figure><img $(ImgAttrs $m[2] 900 $SZ.mosaic "mosaic") alt="$alt" loading="lazy"></figure>
        <figure class="is-wide"><img $(ImgAttrs $m[3] 1400 $SZ.mosaicWide "mosaicWide") alt="$alt" loading="lazy"></figure>
      </div>
    </div>
  </section>
"@

  # ---- 7 - Reacties van klanten: een grote quote tegelijk (quotes.js) ----
  $first = $true
  $reviewItems = ($QUOTES | ForEach-Object {
    $on = if ($first) { " is-on" } else { "" }
    $first = $false
    "          <figure class=""q-slide$on""><blockquote>$($_.q)</blockquote><figcaption><b>$($_.who)</b> <span>&ndash; Google-review</span></figcaption></figure>"
  }) -join "`n"
  $reviews = @"

  <!-- 7 - Wat klanten zeggen (ref. knulst.nl) -->
  <section class="pr-section pr-quotes" data-review-id="reviews" data-review-label="Reviews">
    <div class="wrap">
      <p class="pr-quotes-score"><span aria-hidden="true">&#9733;&#9733;&#9733;&#9733;&#9733;</span> 4,6 uit 5 op Google &middot; <a href="$GOOGLE_REVIEWS" target="_blank" rel="noopener">28 reviews</a></p>
      <div class="q-slider" data-quotes>
        <div class="q-track">
$reviewItems
        </div>
        <div class="q-dots" role="tablist" aria-label="Kies een review"></div>
      </div>
    </div>
  </section>
"@

  # ---- 8 - Goed om te weten: uitklapvragen met een foto ernaast ----
  $infoSection = ""
  if ($d.info -and $d.info.rows.Count -gt 0) {
    # "infoImg": vaste foto bij Meer weten, anders de volgende uit de wachtrij.
    $fImg = if ($d.infoImg) { $d.infoImg } else { NextImg }
    $fAlt = if ($d.infoAlt) { $d.infoAlt } else { $alt }
    $first = $true
    $info = ($d.info.rows | ForEach-Object {
      $id = if ($_.id) { " id=""$($_.id)""" } else { "" }
      $open = if ($first) { " open" } else { "" }
      $first = $false
      @"
        <details class="pr-faq-item"$id$open>
          <summary><h3>$($_.title)</h3><span class="pr-faq-plus" aria-hidden="true"></span></summary>
          <div class="pr-faq-body">
          $(Paras $_.paras)
          </div>
        </details>
"@
    }) -join "`n"
    $infoSection = @"

  <!-- 8 - Goed om te weten: uitklapvragen -->
  <section class="pr-section is-surface" data-review-id="meer-weten" data-review-label="Meer weten">
    <div class="wrap pr-faq-grid">
      <div class="pr-faq-aside">
        <h2>$($d.info.h2)</h2>
        <p class="eyebrow">Goed om te weten</p>
        <div class="pr-faq-media"><img $(ImgAttrs $fImg 900 $SZ.faq "faq") alt="$fAlt" loading="lazy"></div>
        <p class="pr-faq-ask">Staat uw vraag er niet bij? Bel <a href="tel:+31135368598">013 - 536 85 98</a> of <a href="/contact.html">stuur ons een bericht</a>.</p>
      </div>
      <div class="pr-faq">
$info
      </div>
    </div>
  </section>
"@
  }

  # ---- 8b - Film (optioneel): stille sfeervideo met link naar een merk ----
  # "film": { "eyebrow", "h2", "text", "src", "poster", "href", "link" }
  $film = ""
  if ($d.film) {
    $film = @"

  <!-- 8b - Film -->
  <section class="pr-section pr-film" data-review-id="film" data-review-label="Film">
    <div class="wrap pr-film-grid">
      <div class="pr-film-media">
        <video controls muted loop playsinline preload="metadata" data-inview-autoplay poster="$($d.film.poster)" width="1920" height="1080">
          <source src="$($d.film.src)" type="video/mp4">
        </video>
      </div>
      <div class="pr-film-copy">
        <p class="eyebrow">$($d.film.eyebrow)</p>
        <h2>$($d.film.h2)</h2>
        <p>$($d.film.text)</p>
        <a class="btn-text" href="$($d.film.href)">$($d.film.link) <span class="arrow">&rarr;</span></a>
      </div>
    </div>
  </section>
"@
  }

  # ---- 9 - Merken (optioneel) ----
  # Per merk een rij (naam, ondertitel, tekst, knop). Foto alleen met "img" in de
  # JSON, en alleen een foto waarvan vaststaat dat hij van dat merk is; anders een naamtegel.
  $brands = ""
  if ($d.brands -and $d.brands.items.Count -gt 0 -and -not $d.brands.items[0].text) {
    # Oude weergave: alleen merknamen als knoppen (interieur, behang, raamdecoratie)
    $pills = ($d.brands.items | ForEach-Object { "<a class=""pr-brand"" href=""$($_.href)"">$($_.label)</a>" }) -join "`n        "
    $brands = @"

  <!-- 9 - Merken -->
  <section class="pr-section" data-review-id="merken" data-review-label="Merken">
    <div class="wrap">
      <div class="pr-head">
        <div>
          <h2>$($d.brands.h2)</h2>
          <p class="eyebrow">Merken</p>
        </div>
        <p class="pr-head-text">$($d.brands.text)</p>
      </div>
      <div class="pr-brands">
        $pills
      </div>
    </div>
  </section>
"@
  } elseif ($d.brands -and $d.brands.items.Count -gt 0) {
    $rows = ($d.brands.items | ForEach-Object {
      $slugHref = $_.href
      if ($_.img) {
        $media = "<div class=""pr-brandrow-media""><img src=""$($_.img)"" alt=""Vloer van $($_.label)"" loading=""lazy""></div>"
      } else {
        $media = "<div class=""pr-brandrow-media pr-brandrow-tile"" aria-hidden=""true""><span>$($_.label)</span></div>"
      }
      @"
        <article class="pr-brandrow">
          $media
          <div class="pr-brandrow-copy">
            <h3>$($_.label)</h3>
            <p class="eyebrow">$($d.brands.sub)</p>
            <p>$($_.text)</p>
            <a class="btn btn-outline" href="$slugHref">Lees en bekijk meer over $($_.label)</a>
          </div>
        </article>
"@
    }) -join "`n"
    $brands = @"

  <!-- 9 - Merken -->
  <section class="pr-section" data-review-id="merken" data-review-label="Merken">
    <div class="wrap">
      <div class="pr-head">
        <div>
          <h2>$($d.brands.h2)</h2>
          <p class="eyebrow">Merken</p>
        </div>
        <p class="pr-head-text">$($d.brands.text) <a class="btn-text" href="/merken/index.html">Alle merken <span class="arrow">&rarr;</span></a></p>
      </div>
      <div class="pr-brandrows">
$rows
      </div>
    </div>
  </section>
"@
  }

  # ---- 11 - Verder kijken: fototegels ----
  $relSet = if ($d.related) { $d.related } elseif ($isFloor) { $FLOORS } elseif ($isMaatwerk) { $MAATWERK } else { $INTERIOR }
  $related = ($relSet | Where-Object { $_.href -ne "/$($d.file)" } | ForEach-Object {
    $rs = $HERO[$_.href]
    $ri = if ($rs) { "<span class=""pr-rel-img""><img $(ImgAttrs $rs 600 $SZ.rel) alt="""" loading=""lazy""></span>" } else { "" }
    "        <a href=""$($_.href)"">$ri<span class=""pr-rel-label"">$($_.label) <span class=""arrow"" aria-hidden=""true"">&rarr;</span></span></a>"
  }) -join "`n"
  $relTitle = if ($isFloor) { "Bekijk ook de andere vloersoorten" } else { "Bekijk ook" }

  $html = @"
<!DOCTYPE html>
<html lang="nl">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>$($d.title) &mdash; Vloerenspecialist Tilburg</title>
<meta name="description" content="$($d.metaDesc)">
<link rel="icon" href="data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 64 64'%3E%3Crect width='64' height='64' rx='14' fill='%23e20e18'/%3E%3Ctext x='32' y='43' font-family='Georgia,serif' font-size='30' fill='%23fffdf9' text-anchor='middle'%3EV%3C/text%3E%3C/svg%3E">

<link rel="preconnect" href="https://fonts.googleapis.com">
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
<link rel="preconnect" href="https://images.unsplash.com">
<link href="https://fonts.googleapis.com/css2?family=Lora:ital,wght@1,500;1,600&family=Work+Sans:wght@300;400;500;600;700&display=swap" rel="stylesheet">

<link rel="stylesheet" href="/assets/css/tokens.css">
<link rel="stylesheet" href="/assets/css/base.css">
<link rel="stylesheet" href="/assets/css/header.css">
<link rel="stylesheet" href="/assets/css/footer.css">
<link rel="stylesheet" href="/assets/css/review-mode.css">
<link rel="stylesheet" href="/assets/css/feedback-mode.css">
<link rel="stylesheet" href="/assets/css/page.css">
<link rel="stylesheet" href="/assets/css/product.css">

<script src="https://cdn.jsdelivr.net/npm/@supabase/supabase-js@2/dist/umd/supabase.js" defer></script>

<script src="/assets/js/components/mega-icons.js" defer></script>
<script src="/assets/js/components/header.js" defer></script>
<script src="/assets/js/components/footer.js" defer></script>
<script src="/assets/js/modules/wishlist.js" defer></script>
<script src="/assets/js/modules/review-mode.js" defer></script>
<script src="/assets/js/modules/feedback-mode.js" defer></script>
<script src="/assets/js/modules/nav.js" defer></script>
<script src="/assets/js/modules/open-status.js" defer></script>
<script src="/assets/js/modules/product-motion.js" defer></script>
<script src="/assets/js/modules/depth.js" defer></script>
<script src="/assets/js/modules/quotes.js" defer></script>
<script src="/assets/js/modules/video-inview.js" defer></script>
<script src="/assets/js/modules/intro-loader.js"></script>
</head>
<body data-page="sub">
<!-- Gegenereerd door tools/build-pages.ps1 uit tools/content/$($file.Name) - pas de inhoud daar aan. -->

<a class="skip-link" href="#main">Naar de inhoud</a>
<div id="site-header"></div>

<main id="main">

  <!-- 1 - Hero (ref. knulst.nl): bijna schermvullende foto met lijnkader.
       Titel, eyebrow en de hoofdknop staan ín de foto (onderaan, op een
       donkere verloop), zodat bezoekers direct zien waar ze zijn; de
       introtekst en zekerheden volgen eronder. -->
  <section class="pr-hero pr-hero-wide" data-review-id="hero" data-review-label="Hero">
    <div class="pr-hero-wrap">
      <nav class="crumb" aria-label="Kruimelpad">$crumb</nav>
      <div class="pr-hero-media">
        <img $(ImgAttrs $d.heroImg 2200 $SZ.hero) alt="$($d.heroAlt)" loading="eager">
        <div class="pr-hero-title">
          <p class="eyebrow">$($d.eyebrow) in Tilburg</p>
          <h1>$($d.h1)</h1>
          <div class="pr-hero-actions">
            <a class="btn btn-primary" href="/afspraak.html">Plan uw showroombezoek</a>
            <a class="btn-text" href="/contact.html">Vraag advies aan <span class="arrow">&rarr;</span></a>
          </div>
        </div>
      </div>
    </div>
    <div class="wrap pr-hero-head">
      <p class="pr-hero-lead">$($d.lead)</p>
      <ul class="pr-hero-usps" aria-label="Waarom Vloerenspecialist Tilburg">
        <li>$CHECK Showroom van 1.800 m&sup2;</li>
        <li>$CHECK Eigen team plaatst alles</li>
        <li>$CHECK 4,6 uit 5 op Google</li>
      </ul>
    </div>
  </section>

  <!-- 2 - Intro: foto's + korte tekst -->
  <section class="pr-section pr-intro" data-review-id="over" data-review-label="Over $($d.name)">
    <div class="wrap pr-intro-grid">
      <div class="pr-intro-media">
        <img class="pr-intro-big" $(ImgAttrs $introBig 1400 $SZ.introBig "introBig") alt="$introAlt" loading="lazy">
        <img class="pr-intro-small" $(ImgAttrs $introSmall 900 $SZ.introSmall "introSmall") alt="" loading="lazy">
      </div>
      <div class="pr-intro-copy">
        <h2>$($d.about.h2)</h2>
        <p class="eyebrow">$($d.about.eyebrow)</p>
        <div class="pr-about-text">
          <p>$aboutFirst</p>$aboutMore
        </div>
      </div>
    </div>
  </section>
$typesSection$featureSection$benefitsSection$mosaic$reviews$infoSection$film$brands

  <!-- 10 - Kom langs -->
  <section class="pr-cta" data-review-id="kom-langs" data-review-label="Kom langs">
    <div class="wrap pr-cta-grid">
      <div class="pr-cta-copy">
        <span class="open-pill" data-open-status></span>
        <h2>$($d.cta.h2)</h2>
        <p>$($d.cta.text)</p>
        <p class="pr-cta-address">Jules Verneweg 7a, 5015 BD Tilburg &middot; Gratis parkeren</p>
        <div class="pr-hero-actions">
          <a class="btn btn-primary" href="/afspraak.html">Plan uw showroombezoek</a>
          <a class="btn-text" href="https://www.google.com/maps/dir/?api=1&amp;destination=Jules+Verneweg+7a,+5015+BD+Tilburg" target="_blank" rel="noopener">Route plannen <span class="arrow">&rarr;</span></a>
        </div>
      </div>
      <div class="pr-cta-media">
        <img $(ImgAttrs $d.cta.img 1400 $SZ.cta "cta") alt="$($d.cta.alt)" loading="lazy">
      </div>
    </div>
  </section>

  <!-- 11 - Verder kijken: fototegels -->
  <section class="pr-section is-surface" data-review-id="verder-kijken" data-review-label="Verder kijken">
    <div class="wrap">
      <div class="pr-head">
        <div>
          <h2>$relTitle</h2>
        </div>
      </div>
      <nav class="pr-related" aria-label="$relTitle">
$related
      </nav>
    </div>
  </section>
</main>

<div id="site-footer"></div>
</body>
</html>
"@
  [IO.File]::WriteAllText($out, $html, $utf8)
  Write-Output "geschreven: $($d.file)"
}
