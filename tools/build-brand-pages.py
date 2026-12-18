"""Herbouwt alle merkpagina's (merken/<slug>.html) in de opmaak van de productpagina's.
Leest naam, categorie, lead, tekst, kenmerken en vervolglink uit de bestaande pagina."""
import re, json, html, os  # gebruik: python tools/build-brand-pages.py (vanuit projectmap)
from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__))) + '/'
R = '/assets/img/real/'
U = 'https://images.unsplash.com/photo-'
SIZES = json.load(open(ROOT + 'tools/image-sizes.json', encoding='utf-8-sig'))
CHECK = '<svg viewBox="0 0 24 24" aria-hidden="true"><path d="M5 12.5l4.2 4.2L19 7" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round"/></svg>'

def dims(src):
    if src.startswith(U):
        w, h = SIZES['unsplash:' + src[len(U):]]
        return w, h
    return Image.open(ROOT + src.lstrip('/')).size

def small(src):
    for a, b in (('-1800.jpg', '-900.jpg'), ('-1400.jpg', '-600.jpg'), ('-1600.jpg', None)):
        if src.endswith(a) and b and os.path.exists(ROOT + (src[:-len(a)] + b).lstrip('/')):
            return src[:-len(a)] + b
    return None

def img(src, w_css, sizes, alt='', cls='', eager=False):
    """img-tag; lokale foto's met srcset (900/1800), Unsplash met breedteparameter."""
    c = f' class="{cls}"' if cls else ''
    load = 'eager' if eager else 'lazy'
    a = html.escape(alt, quote=True)
    if src.startswith(U):
        w, h = dims(src)
        tw = min(w, w_css)
        th = round(h * tw / w)
        return f'<img{c} src="{src}?q=75&amp;auto=format&amp;fit=crop&amp;w={tw}" width="{tw}" height="{th}" alt="{a}" loading="{load}">'
    w, h = dims(src)
    s = small(src)
    if s:
        sw, sh = dims(s)
        if sw != w:
            return f'<img{c} src="{src}" srcset="{s} {sw}w, {src} {w}w" sizes="{sizes}" width="{w}" height="{h}" alt="{a}" loading="{load}">'
    return f'<img{c} src="{src}" width="{w}" height="{h}" alt="{a}" loading="{load}">'

# ---- beeldpools per onderwerp (alleen bestaande foto's) ----
UV = [U + x for x in ['1716315325541-776e39f9725f', '1722942117261-ec876f53cc5b', '1560506267-6dcb84978bf6',
                      '1586374574216-20c5d3a466ee', '1767634920578-fec1a2580c00', '1785333765025-3796bb7d1ce2',
                      '1724931498964-a1f392ba9ace', '1546940084-6333670a0666', '1795239826280-855c34e787cb']]
PVC = [R + x for x in ['pvc-hongaarse-punt-natuur-eiken-1800.jpg', 'pvc-credenza-eiken-stripwood-1800.jpg',
                       'pvc-visgraat-slaapkamer-1800.jpg', 'pvc-visgraat-hal-trap-1800.jpg',
                       'pvc-tegel-betonlook-beige-1800.jpg', 'pvc-tegel-betonlook-grijs-1800.jpg',
                       'visgraat-detail-1400.jpg', 'traprenovatie-pvc-cashew-oak-hal-1800.jpg',
                       'traprenovatie-floer-overzettreden-eiken-1800.jpg']] + UV
HOUT = [R + 'visgraat-detail-1400.jpg', U + '1722942117261-ec876f53cc5b', U + '1785333765025-3796bb7d1ce2',
        U + '1560506267-6dcb84978bf6', R + 'pvc-credenza-eiken-stripwood-1800.jpg', U + '1586374574216-20c5d3a466ee',
        U + '1724931498964-a1f392ba9ace', R + 'traprenovatie-floer-overzettreden-eiken-1800.jpg',
        R + 'pvc-hongaarse-punt-natuur-eiken-1800.jpg', U + '1716315325541-776e39f9725f']
TAPIJT = [R + x for x in ['vloerbedekking-belakos-home-envy-1800.jpg', 'tapijt-pouf-1-1800.jpg', 'gordijn-caramel-tapijt-1800.jpg',
                          'traprenovatie-tapijt-1800.jpg', 'tapijt-pouf-2-1800.jpg', 'gordijn-sheer-tapijt-blauw-1800.jpg',
                          'pvc-visgraat-slaapkamer-1800.jpg', 'pvc-credenza-eiken-stripwood-1800.jpg']] + [U + '1716315325541-776e39f9725f']
TEGEL = [R + 'tegelvloer-klantfoto-hond-1800.jpg', U + '1767634920578-fec1a2580c00', R + 'pvc-tegel-betonlook-grijs-1800.jpg',
         U + '1795239826280-855c34e787cb', R + 'pvc-tegel-betonlook-beige-1800.jpg', R + 'traprenovatie-beton-antraciet-open-trap-1800.jpg',
         R + 'traprenovatie-pvc-beton-hal-1800.jpg', U + '1546940084-6333670a0666']
GORDIJN = [R + x for x in ['gordijn-linnen-stoel-1800.jpg', 'gordijn-caramel-tapijt-1800.jpg', 'gordijn-wit-sculptuur-1800.jpg',
                           'raamdecoratie-woonkamer-1800.jpg', 'gordijn-sheer-tapijt-blauw-1800.jpg', 'gordijn-linnen-blauw-tapijt-1800.jpg',
                           'gordijn-velvet-zwart-1800.jpg', 'raamdecoratie-vitrage-hal-1800.jpg', 'raamdecoratie-velours-bruin-1800.jpg',
                           'raamdecoratie-improve-vitrage-1800.jpg', 'stoffen-stalen-whisper-1800.jpg']]
ZONWERING = [R + x for x in ['plisse-splendid-woonkamer-1800.jpg', 'jaloezieen-hout-eetkamer-1800.jpg', 'rolgordijn-woonkamer-1800.jpg',
                             'plisse-duette-slaapkamer-1800.jpg', 'jaloezieen-woonkamer-haard-1800.jpg', 'plisse-keuken-battente-1800.jpg',
                             'rolgordijn-screen-schuifpui-1800.jpg', 'plisse-dakraam-loft-1800.jpg', 'jaloezieen-keuken-eiland-1800.jpg',
                             'plisse-woonkamer-tuin-1800.jpg', 'rolgordijn-zithoek-bos-1800.jpg']]
MV = [R + x for x in ['raamdecoratie-mart-visser-blauw-1800.jpg', 'mv-dawn-1400.jpg', 'mv-rose-1400.jpg']]
BEHANG = [R + x for x in ['behang-woonkamer-1800.jpg', 'behang-bladeren-fauteuil-1800.jpg', 'behang-hyppolytushoef-eetkamer-1800.jpg',
                          'behang-bloemen-vitrinekast-1800.jpg', 'behang-palm-fauteuil-1800.jpg', 'behang-chinese-vazen-1800.jpg',
                          'behang-landschap-slaapkamer-1800.jpg', 'behang-structuur-dressoir-1800.jpg', 'behang-bladeren-roze-1800.jpg',
                          'behang-stalen-rollen-1800.jpg', 'behang-woonkamer-abcoude-1800.jpg']]

TYPE = {  # slug: (pool, soort)
    'floer': (PVC, 'vloer'), 'belakos': (PVC, 'vloer'), 'floor-life': (PVC, 'vloer'), 'amtico': (PVC, 'vloer'),
    'moduleo': (PVC, 'vloer'), 'coretec': (PVC, 'vloer'), 'tfd-floortile': (PVC, 'vloer'), 'lvlnine': (PVC, 'vloer'),
    'beautifloor': (PVC, 'vloer'), 'castell': (PVC, 'vloer'), 'tarkett': (PVC, 'vloer'), 'identity-flooring': (PVC, 'vloer'),
    'meister': (HOUT, 'vloer'), 'hebeta': (HOUT, 'vloer'),
    'ambiant': (TAPIJT, 'vloer'), 'gelasta': (TAPIJT, 'vloer'), 'cerdomus': (TEGEL, 'vloer'),
    'multisol': (ZONWERING, 'raam'), 'keje': (ZONWERING[::2] + GORDIJN[::2], 'raam'),
    'lifestyle-gordijnen': (GORDIJN, 'raam'), 'jab': (GORDIJN[3:] + TAPIJT[:2] + GORDIJN[:3], 'raam'),
    'mart-visser': (MV + GORDIJN, 'raam'), 'eijffinger': (BEHANG, 'behang'),
}
for k, (pool, _) in TYPE.items():
    for s in pool: dims(s)  # controleer dat alles bestaat

def is_land(s):
    w, h = dims(s); return w / h > 1.15
def is_port(s):
    w, h = dims(s); return h / w > 1.1

def pick(pool, off):
    """Kies 8 verschillende beelden: hero (liggend), introBig (liggend), introSmall (staand), mozaïek (staand, x, x, liggend), cta."""
    p = pool[off % len(pool):] + pool[:off % len(pool)]
    used = []
    def take(test):
        for s in p:
            if s not in used and test(s):
                used.append(s); return s
        for s in p:
            if s not in used:
                used.append(s); return s
        return p[0]
    hero = take(is_land); ibig = take(is_land); ismall = take(is_port)
    mbig = take(is_port); m2 = take(lambda s: True); m3 = take(lambda s: True); mwide = take(is_land)
    cta = take(is_land)
    return dict(hero=hero, ibig=ibig, ismall=ismall, mosaic=[mbig, m2, m3, mwide], cta=cta)

# ---- inhoud uit bestaande pagina ----
def parse(slug):
    s = open(ROOT + f'merken/{slug}.html', encoding='utf-8').read()
    g = lambda pat: re.search(pat, s, re.S).group(1).strip()
    d = dict(
        title=g(r'<title>(.*?)</title>'), desc=g(r'<meta name="description" content="(.*?)">'),
        name=g(r'<span aria-current="page">(.*?)</span>'), cat=g(r'<span class="cat">(.*?)</span>'),
        h1=g(r'<h1[^>]*>(.*?)</h1>'), lead=g(r'<p class="lead">(.*?)</p>'),
        body=g(r'line-height:1.75">(.*?)</p>'),
        kenmerken=re.findall(r'<div class="item">(.*?)</div>', s),
    )
    m = re.search(r'<a class="btn-text" href="([^"]+)">([^<]+?)\s*<span class="arrow">', s)
    d['more_href'], d['more_text'] = m.group(1), m.group(2).strip()
    return d

idx = open(ROOT + 'merken/index.html', encoding='utf-8').read()
CARDS = re.findall(r'href="/merken/([a-z0-9-]+)\.html" data-cat="([^"]+)"[^>]*>\s*<div><span class="cat">[^<]*</span><h3 class="brand-name">([^<]+)</h3>', idx)
ORDER = [c[0] for c in CARDS]

INTRO_EXTRA = {
    'vloer': 'In onze showroom van 1.800 m² liggen de collecties naast elkaar, zodat u kleur, structuur en legpatroon in het echt kunt vergelijken. Ons eigen team legt de vloer daarna ook voor u.',
    'raam': 'In onze showroom bekijkt u de stoffen en stalen in het echte daglicht. Wij meten gratis bij u thuis in en ons eigen team hangt alles op maat op.',
    'behang': 'In onze showroom bladert u door de stalenboeken en ziet u dessins op de wand. Ons eigen team brengt het behang daarna vakkundig voor u aan.',
}
CTA_TEXT = {
    'vloer': 'Leg de collecties naast elkaar, voel de structuur en bekijk de legpatronen op ware grootte. Loop gewoon binnen of plan een afspraak voor uitgebreid advies.',
    'raam': 'Voel de stoffen, bekijk de kleuren in daglicht en laat u adviseren over maat en bediening. Loop gewoon binnen of plan een afspraak.',
    'behang': 'Blader door de stalenboeken en zie de dessins op ware grootte. Loop gewoon binnen of plan een afspraak voor advies over uw wand.',
}
EYEBROW = {'vloer': 'Vloerenmerk', 'raam': 'Raamdecoratie', 'behang': 'Behang &amp; raamdecoratie'}

QUOTES = open(ROOT + 'vloeren/pvc.html', encoding='utf-8').read()
QUOTES = re.search(r'(  <section class="pr-section pr-quotes".*?</section>\n)', QUOTES, re.S).group(1)
HEAD_TPL = open(ROOT + 'vloeren/pvc.html', encoding='utf-8').read().split('<body', 1)[0]

AMTICO_EXTRA = '''
  <section class="pr-section pr-split-sec" data-review-id="legpatronen" data-review-label="Legpatronen">
    <div class="wrap pr-split">
      <div class="pr-split-media">
        {img}
        <p class="pr-split-note">Liever zelf zien welk patroon past? <a href="/showroom.html">Kom langs in de showroom</a></p>
      </div>
      <div class="pr-split-copy">
        <h2>Eén vloer, veel legpatronen</h2>
        <p class="eyebrow">Legpatronen van Amtico</p>
        <p class="pr-split-intro">Waar Amtico zich echt mee onderscheidt, is de vrijheid in het legpatroon. Met dezelfde dessins maakt u een rustige vloer of juist een echte blikvanger.</p>
        <ul class="pr-benefits">
          <li class="pr-benefit"><span class="pr-benefit-ico">{c}</span><div><h3>Planken</h3><p>Rechte planken in verschillende breedtes en lengtes. Rustig, tijdloos en ruimtelijk.</p></div></li>
          <li class="pr-benefit"><span class="pr-benefit-ico">{c}</span><div><h3>Visgraat</h3><p>Korte stroken in een zigzagpatroon: de klassieker die elke ruimte karakter geeft.</p></div></li>
          <li class="pr-benefit"><span class="pr-benefit-ico">{c}</span><div><h3>Hongaarse punt</h3><p>Stroken met schuin gezaagde kopse kanten die een doorlopende punt vormen. Strakker en eleganter dan visgraat.</p></div></li>
          <li class="pr-benefit"><span class="pr-benefit-ico">{c}</span><div><h3>Tegels</h3><p>Steenlook in vierkante of rechthoekige tegels, recht of in verband gelegd.</p></div></li>
          <li class="pr-benefit"><span class="pr-benefit-ico">{c}</span><div><h3>Eigen patroon</h3><p>Combineer hout en steen, of kies een sierrand langs de wand. Zo wordt de vloer helemaal van u.</p></div></li>
        </ul>
      </div>
    </div>
  </section>

  <section class="pr-section pr-film" data-review-id="film" data-review-label="Amtico in beeld">
    <div class="wrap pr-film-grid">
      <div class="pr-film-media">
        <video controls preload="none" playsinline poster="/assets/video/amtico-signature.jpg" width="1920" height="1080">
          <source src="/assets/video/amtico-signature.mp4" type="video/mp4">
        </video>
      </div>
      <div class="pr-film-copy">
        <p class="eyebrow">Film</p>
        <h2 id="amtico-film">Amtico in beeld</h2>
        <p>Een korte film van Amtico over de Signature-collectie (Engels gesproken). Klik op de film om hem af te spelen.</p>
      </div>
    </div>
  </section>

  <section class="pr-feature" data-review-id="patronen" data-review-label="Patronen uit historische huizen">
    <div class="wrap pr-feature-grid">
      <div class="pr-feature-media">
        <video class="vs-loop" autoplay muted loop playsinline preload="metadata" poster="/assets/video/amtico-national-trust-loop.jpg" width="1280" height="720" aria-hidden="true" style="width:100%;height:100%;object-fit:cover;display:block">
          <source src="/assets/video/amtico-national-trust-loop.mp4" type="video/mp4">
        </video>
      </div>
      <div class="pr-feature-copy">
        <p class="eyebrow">Amtico Décor &times; National Trust</p>
        <h2>Patronen uit historische huizen</h2>
        <p>In samenwerking met de Britse National Trust bracht Amtico vijf nieuwe hout- en steendessins uit, geïnspireerd op vloeren in historische landhuizen. Vraag in de showroom naar de mogelijkheden.</p>
        <a class="btn btn-outline" href="/afspraak.html">Plan uw showroombezoek</a>
      </div>
    </div>
  </section>
'''

def build(slug, i):
    d = parse(slug)
    pool, kind = TYPE[slug]
    im = pick(pool, i * 3)
    name = d['name']
    alt = f'Sfeerbeeld bij {html.unescape(name)}'
    crumb = f'<nav class="crumb" aria-label="Kruimelpad"><a href="/index.html">Home</a><span class="sep">/</span><a href="/merken/index.html">Merken</a><span class="sep">/</span><span aria-current="page">{name}</span></nav>'
    usps = ''.join(f'\n        <li>{CHECK} {k}</li>' for k in d['kenmerken'])
    cat_of = dict((c[0], c[1]) for c in CARDS)
    mygroup = set(cat_of.get(slug, 'vloeren').split())
    others = [c for c in CARDS if c[0] != slug and set(c[1].split()) & mygroup]
    pills = ''.join(f'\n        <a class="brand-pill" href="/merken/{c[0]}.html">{c[2]}</a>' for c in others)
    mos = im['mosaic']
    mosaic = (f'\n        <figure class="is-big">{img(mos[0], 1080, "(max-width: 900px) 92vw, 600px", alt)}</figure>'
              f'\n        <figure>{img(mos[1], 900, "(max-width: 900px) 46vw, 400px", alt)}</figure>'
              f'\n        <figure>{img(mos[2], 900, "(max-width: 900px) 46vw, 400px", alt)}</figure>'
              f'\n        <figure class="is-wide">{img(mos[3], 1400, "(max-width: 900px) 92vw, 820px", alt)}</figure>')
    extra = AMTICO_EXTRA.format(img=img(R + 'pvc-hongaarse-punt-natuur-eiken-1800.jpg', 1200, '(max-width: 900px) 92vw, 650px', 'PVC-vloer in Hongaarse punt'), c=CHECK) if slug == 'amtico' else ''
    head = HEAD_TPL
    head = re.sub(r'<title>.*?</title>', f'<title>{d["title"]}</title>', head, flags=re.S)
    head = re.sub(r'<meta name="description" content=".*?">', f'<meta name="description" content="{d["desc"]}">', head)
    page = f'''{head}<body data-page="sub">
<a class="skip-link" href="#main">Naar de inhoud</a>
<div id="site-header"></div>
<main id="main">
  <section class="pr-hero pr-hero-wide" data-review-id="hero" data-review-label="Hero">
    <div class="pr-hero-wrap">
      {crumb}
      <div class="pr-hero-media">
        {img(im['hero'], 2200, '100vw', alt, eager=True)}
        <div class="pr-hero-title">
          <p class="eyebrow">{EYEBROW[kind]}</p>
          <h1>{d['h1']}</h1>
          <div class="pr-hero-actions">
            <a class="btn btn-primary" href="/afspraak.html">Plan uw showroombezoek</a>
            <a class="btn-text" href="{d['more_href']}">{d['more_text']} <span class="arrow">&rarr;</span></a>
          </div>
        </div>
      </div>
    </div>
    <div class="wrap pr-hero-head">
      <p class="pr-hero-lead">{d['lead']}</p>
      <ul class="pr-hero-usps" aria-label="Kenmerken van {name}">{usps}
      </ul>
    </div>
  </section>

  <section class="pr-section pr-intro" data-review-id="over" data-review-label="Over {name}">
    <div class="wrap pr-intro-grid">
      <div class="pr-intro-media">
        {img(im['ibig'], 1400, '(max-width: 900px) 75vw, 590px', alt, cls='pr-intro-big')}
        {img(im['ismall'], 900, '(max-width: 900px) 40vw, 280px', '', cls='pr-intro-small')}
      </div>
      <div class="pr-intro-copy">
        <h2>Over {name}</h2>
        <p class="eyebrow">Het merk</p>
        <div class="pr-about-text">
          <p>{d['body']}</p>
          <p>{INTRO_EXTRA[kind]}</p>
        </div>
      </div>
    </div>
  </section>
{extra}
{QUOTES}
  <section class="pr-section pr-inspire" data-review-id="inspiratie" data-review-label="Inspiratie">
    <div class="wrap">
      <div class="pr-head">
        <div>
          <h2>Laat u inspireren</h2>
          <p class="eyebrow">Binnenkijken</p>
        </div>
        <p class="pr-head-text">Een greep uit wat er mogelijk is. In onze showroom ziet u alles op ware grootte, in complete woonopstellingen. <a class="btn-text" href="/inspiratie/projecten.html">Bekijk projecten <span class="arrow">&rarr;</span></a></p>
      </div>
      <div class="pr-mosaic">{mosaic}
      </div>
    </div>
  </section>

  <section class="pr-cta" data-review-id="kom-langs" data-review-label="Kom langs">
    <div class="wrap pr-cta-grid">
      <div class="pr-cta-copy">
        <span class="open-pill" data-open-status></span>
        <h2>Bekijk {name} in onze showroom</h2>
        <p>{CTA_TEXT[kind]}</p>
        <p class="pr-cta-address">Jules Verneweg 7a, 5015 BD Tilburg &middot; Gratis parkeren</p>
        <div class="pr-hero-actions">
          <a class="btn btn-primary" href="/afspraak.html">Plan uw showroombezoek</a>
          <a class="btn-text" href="https://www.google.com/maps/dir/?api=1&amp;destination=Jules+Verneweg+7a,+5015+BD+Tilburg" target="_blank" rel="noopener">Route plannen <span class="arrow">&rarr;</span></a>
        </div>
      </div>
      <div class="pr-cta-media">
        {img(im['cta'], 1400, '(max-width: 900px) 92vw, 640px', 'Showroom van Vloerenspecialist Tilburg')}
      </div>
    </div>
  </section>

  <section class="pr-section is-surface" data-review-id="meer-merken" data-review-label="Meer merken">
    <div class="wrap">
      <div class="pr-head">
        <div>
          <h2>Meer merken in onze showroom</h2>
          <p class="eyebrow">62+ merken</p>
        </div>
        <p class="pr-head-text">Naast {name} voeren wij nog veel meer merken. <a class="btn-text" href="/merken/index.html">Bekijk alle merken <span class="arrow">&rarr;</span></a></p>
      </div>
      <div class="brand-strip">{pills}
      </div>
    </div>
  </section>
</main>

<div id="site-footer"></div>
</body>
</html>
'''
    open(ROOT + f'merken/{slug}.html', 'w', encoding='utf-8').write(page)

slugs = [s for s in ORDER if os.path.exists(ROOT + f'merken/{s}.html')]
assert len(slugs) == 23, slugs
parsed = {s: parse(s) for s in slugs}  # eerst alles lezen
for i, s in enumerate(slugs):
    build(s, i)
print('klaar', len(slugs))
