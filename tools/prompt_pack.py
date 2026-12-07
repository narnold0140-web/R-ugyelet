#!/usr/bin/env python3
"""A Rautópálya képgenerálási promptcsomagja (I. felvonás) – egyetlen adattáblából.

A képeket a felhasználó KÉZZEL generálja a ChatGPT-ben (nincs API). Ez a szkript:
  - a lenti ITEMS táblából és az art/STYLE.md közös stílusalapjából megírja az art/PROMPTS_PACK.md-t;
  - ugyanezt a táblát használja a tools/import_art.py (fájlnév → hely, arány, háttér, szél-szabály).

Használat:
  python tools/prompt_pack.py            # PROMPTS_PACK.md újragenerálása
  python tools/prompt_pack.py --check    # a tábla ellenőrzése + a PROMPTS_PACK.md naprakész-e
"""
from __future__ import annotations

import os
import re
import sys

ROOT = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
STYLE_MD = os.path.join(ROOT, "art", "STYLE.md")
PACK_MD = os.path.join(ROOT, "art", "PROMPTS_PACK.md")

# ---------------------------------------------------------------------------------------------
# Formátumok: a ChatGPT képgenerátor három méretet ad.
# ---------------------------------------------------------------------------------------------
ASPECTS = {
    "2:3": (1024, 1536, "álló", "portrait orientation"),
    "3:2": (1536, 1024, "fekvő", "landscape orientation"),
    "1:1": (1024, 1024, "négyzet", "square"),
}

# bg: sheet = referencialap semleges háttéren; scene = teljes jelenet; transparent = átlátszó;
#     key = jelenet, az ablaküveg tiszta zöld (#00FF00), mögé kerül a kinti réteg és a Köd.
BG_HU = {
    "sheet": "referencialap, semleges szürke háttér (nem kerül a játékba)",
    "scene": "teljes jelenet, a szélekig festve",
    "transparent": "átlátszó (PNG alfa); ha nem megy: tiszta zöld #00FF00 háttér, az import kivágja",
    "key": "teljes jelenet, de az ablaküveg tiszta zöld #00FF00 (az import átlátszóvá teszi)",
}

DEST = {
    "ref": "art/rp/ref",
    "hands": "art/rp/hands",
    "char": "art/rp/characters",
    "fulke": "art/rp/env/fulke",
    "ugyelet": "art/rp/env/ugyelet",
    "fegyver": "art/rp/env/fegyver",
    "torony": "art/rp/env/torony",
    "ui": "art/rp/ui",
}

# ---------------------------------------------------------------------------------------------
# Szereplők: a leírás minden képen szó szerint ugyanaz (egységesség).
# ---------------------------------------------------------------------------------------------
CHARS = {
    "szabo": dict(
        name="Szabó Gergely százados keze (első személy)",
        en="the hands of Captain Gergely Szabó, a Hungarian border guard officer in his early thirties, seen in "
           "first person: lean male hands, short clean nails, a faint yellow nicotine stain on the right index and "
           "middle fingers, a plain thin gold wedding ring on the left ring finger, a worn steel wristwatch with a "
           "plain dial on the left wrist, the cuffs of an olive-grey winter uniform jacket",
        hu="Szabó Gergely százados keze, egy harmincas évei elején járó magyar határőrtiszté, első személyből: "
           "szikár férfikéz, rövid, tiszta köröm, halvány sárga nikotinfolt a jobb mutató- és középujjon, "
           "vékony, sima arany jegygyűrű a bal gyűrűsujjon, kopott acél karóra egyszerű számlappal a bal "
           "csuklón, olajzöld-szürke téli egyenruhakabát ujjvége",
    ),
    "kovacs": dict(
        name="Kovács Béla törzszászlós (52)",
        en="Béla Kovács, a 52-year-old Hungarian border guard warrant officer: stocky and broad-shouldered, a "
           "weathered ruddy face with deep lines around the eyes, a short grey crew cut thinning on top, a thick "
           "greying moustache, heavy-lidded patient grey eyes; olive-grey winter uniform: a wool service sweater "
           "with shoulder patches over a shirt and tie, plain subdued shoulder boards with no readable insignia; "
           "a flathead screwdriver with a worn red wooden handle always in his breast pocket or turning in his "
           "fingers; folded reading glasses in the same pocket",
        hu="Kovács Béla, 52 éves magyar határőr törzszászlós: zömök, széles vállú, viharvert, pirospozsgás arc, "
           "mély ráncok a szeme körül, rövid, felül ritkuló ősz hajú, vastag, őszülő bajusz, nehéz szemhéjú, "
           "türelmes szürke szem; olajzöld-szürke téli egyenruha: vállfoltos gyapjú szolgálati pulóver ing és "
           "nyakkendő fölött, egyszerű, visszafogott vállap olvasható jelzés nélkül; lapos csavarhúzó kopott "
           "piros fanyéllel, mindig a mellzsebében vagy az ujjai között forgatva; összehajtott olvasószemüveg "
           "ugyanabban a zsebben",
    ),
    "kardos": dict(
        name="Kardos Ilona (falusi tanítónő, 1978 óta nem öregedett)",
        en="Ilona Kardos, a stern village schoolteacher who looks exactly as she did in 1978 and has not aged a "
           "day: thin, about sixty, with an unnaturally straight, too-still posture; grey hair pinned in a loose "
           "bun with stray strands, round black-rimmed glasses, a long hand-knitted red wool scarf wound around "
           "her neck, a buttoned olive-grey wool coat, a worn brown leather briefcase held in both hands",
        hu="Kardos Ilona, szigorú falusi tanítónő, aki pontosan úgy néz ki, mint 1978-ban, egy napot sem "
           "öregedett: vékony, hatvan körüli, természetellenesen egyenes, túl mozdulatlan tartás; laza kontyba "
           "tűzött ősz haj kilógó tincsekkel, kerek, fekete keretes szemüveg, hosszú, kézzel kötött piros "
           "gyapjúsál a nyaka köré tekerve, begombolt olajzöld-szürke gyapjúkabát, kopott barna bőr aktatáska "
           "két kézben",
    ),
    "mirko": dict(
        name="Mirko (jugoszláv kamionsofőr)",
        en="Mirko, a cheerful Yugoslav long-haul truck driver around forty: thick dark curly hair, a full dark "
           "moustache, warm laugh lines, a big easy grin; a faded denim jacket with a sheepskin collar over a "
           "checked flannel shirt, a cigarette tucked behind one ear, a cassette tape peeking out of the chest "
           "pocket",
        hu="Mirko, jókedvű jugoszláv kamionsofőr, negyven körül: sűrű, sötét, göndör haj, dús sötét bajusz, "
           "meleg nevetőráncok, széles, könnyed vigyor; kifakult farmerdzseki báránybunda gallérral kockás "
           "flanelling fölött, egy szál cigaretta a füle mögé tűzve, a mellzsebéből egy magnókazetta kandikál ki",
    ),
    "bodone": dict(
        name="Bodóné (Ferike anyja, 1977 óta a Ködben)",
        en="Mrs Bodó, a village woman in her thirties from the 1970s Hungarian countryside: a dark headscarf, a "
           "long dark wool coat over a work apron, rubber boots",
        hu="Bodóné, harmincas éveiben járó falusi asszony az 1970-es évek magyar vidékéről: sötét fejkendő, "
           "hosszú sötét gyapjúkabát munkaköpeny fölött, gumicsizma",
    ),
    "dezso": dict(
        name="Dezső (Fokos 2511, az idősebb)",
        en="Dezső, the older half of the border guard patrol 'Fokos 2511': mid-forties, heavy-set, slow and calm, "
           "a broad wind-burnt face from the Great Hungarian Plain, a drooping moustache, small patient eyes; a "
           "grey-green winter uniform greatcoat, a fur winter cap with the ear flaps tied up",
        hu="Dezső, a „Fokos 2511” határőr-járőr idősebb fele: negyvenes évei közepén, testes, lassú és nyugodt, "
           "széles, szélcserzett alföldi arc, lecsüngő bajusz, kicsi, türelmes szem; szürkészöld téli "
           "egyenruha-köpeny, felkötött fülvédős szőrmesapka",
    ),
    "peter": dict(
        name="Péter (Fokos 2511, a fiatalabb)",
        en="Péter, the younger half of the border guard patrol 'Fokos 2511': mid-twenties, thin and restless, "
           "sharp nervous features, clean-shaven, quick eyes, a Budapest city boy; the same grey-green winter "
           "greatcoat worn carelessly open at the collar, fur cap pushed back on his head",
        hu="Péter, a „Fokos 2511” határőr-járőr fiatalabb fele: húszas évei közepén, vékony, nyugtalan, éles, "
           "ideges vonások, borotvált arc, gyors szem, pesti fiú; ugyanaz a szürkészöld téli köpeny, hanyagul "
           "nyitott gallérral, a szőrmesapka hátratolva",
    ),
    "ellenor": dict(
        name="Az Osztály-ellenőr (zöld kabát, arc nélkül)",
        en="the Inspector of the Isolated Department: a tall, perfectly still figure in a long dark green leather "
           "official's coat with the collar turned up and a dark fedora; where the face should be there is only "
           "deep shadow under the brim and an empty collar: no face is ever visible, no eyes, no features; black "
           "leather gloves holding a clipboard with blank papers",
        hu="az Elkülönített Osztály ellenőre: magas, tökéletesen mozdulatlan alak hosszú, sötétzöld hivatali "
           "bőrkabátban, felhajtott gallérral, sötét kalapban; ahol az arcnak kellene lennie, ott csak mély "
           "árnyék van a karima alatt és egy üres gallér: arc soha nem látszik, se szem, se vonás; fekete "
           "bőrkesztyűs kéz, benne írótábla üres lapokkal",
    ),
}

# ---------------------------------------------------------------------------------------------
# A csomag tételei. Sorrend = gyártási sorrend. A: referencialapok, B: szereplők a játékba,
# C: hátterek parallax-rétegekben (KÖD NÉLKÜL – a Ködöt a shader rajzolja).
# edges: mely képszéleken szabad a figurának kifutnia (b = alul, l = bal, r = jobb, t = fent).
# ---------------------------------------------------------------------------------------------
def _i(id, title, use, file, dest, aspect, bg, en, hu, char=None, attach=(), edges="", crop=None):
    return dict(id=id, title=title, use=use, file=file, dest=dest, aspect=aspect, bg=bg, en=en, hu=hu,
                char=char, attach=list(attach), edges=edges, crop=crop)


R2 = "az R2-portré"

# Torony panoráma-állapotok panelenként (bal: autópálya, közép: falu, jobb: holtág és a 2-es átkelő).
# Alakok soha nincsenek rajta: Bodóné és a többiek külön sprite-ként kerülnek rá (tower.gd).
PANO_STATE = {
    "alap": {
        "bal": ("Normal night traffic: a few trucks waiting, the canopy brightly lit.",
                "Szokásos éjszakai forgalom: néhány várakozó kamion, az előtető fényesen kivilágítva."),
        "kozep": ("Scattered lit windows in the village.", "A faluban néhány ablak világít."),
        "jobb": ("The reeds still, the water black, the old booth dark.",
                 "A nádas mozdulatlan, a víz fekete, a régi fülke sötét."),
    },
    "tiszta": {
        "bal": ("A clear, quiet night: the motorway almost deserted, one lone truck.",
                "Tiszta, csendes éjszaka: az autópálya szinte néptelen, egyetlen kamion."),
        "kozep": ("A clear, quiet night: the village dark and asleep, stars above the spire.",
                  "Tiszta, csendes éjszaka: a falu sötét és alszik, csillagok a templomtorony fölött."),
        "jobb": ("A clear, quiet night: the oxbow empty and calm, starlight on the water.",
                 "Tiszta, csendes éjszaka: a holtág üres és nyugodt, csillagfény a vízen."),
    },
    "eszkalalt": {
        "bal": ("A TIR truck stands on the hard shoulder with its lights on, its cab door open and no driver.",
                "Egy TIR-kamion áll a leállósávban égő lámpákkal, nyitott fülkeajtóval, sofőr nélkül."),
        "kozep": ("Every single window in the village is lit at once, in the middle of the night.",
                  "A faluban az éjszaka közepén egyszerre ég minden egyes ablak."),
        "jobb": ("A single light burns inside the abandoned old booth that should be dark.",
                 "Az elhagyott régi fülkében, ahol sötétnek kellene lennie, egyetlen lámpa ég."),
    },
}

ITEMS = [
    # --- A: referencialapok ------------------------------------------------------------------
    _i("A01", "Szabó keze – referencialap", "A kéz minden első személyű képének referenciája.",
       "szabo_kezek_lap.png", "ref", "3:2", "sheet",
       "Reference sheet of one pair of hands, shown four times side by side: both hands resting palms down; "
       "both palms up; the right hand loosely holding a pen; the left hand in a relaxed half-fist showing the "
       "watch and wedding ring.",
       "Kéz-referencialap, ugyanaz a kézpár négyszer egymás mellett: mindkét kéz tenyérrel lefelé pihen; "
       "mindkét tenyér felfelé; a jobb kéz lazán tart egy tollat; a bal kéz laza félökölben, látszik az óra és "
       "a jegygyűrű.", char="szabo"),
    _i("A02", "Kovács Béla – karakterlap (elöl, félprofil)", "Kovács minden képének referenciája.",
       "kovacs_lap.png", "ref", "3:2", "sheet",
       "Character turnaround of the same man, full body, standing side by side: front view and three-quarter "
       "view, neutral expression, arms relaxed, the screwdriver visible in the breast pocket.",
       "Karakterlap ugyanarról a férfiról, teljes alak, egymás mellett: elölnézet és félprofil, semleges arc, "
       "lazán lógó kar, a csavarhúzó látszik a mellzsebben.", char="kovacs"),
    _i("A03", "Kovács Béla – arckifejezések (5)", "Kovács öt hangulatának referenciája (bizalom és történet szerint).",
       "kovacs_arcok_lap.png", "ref", "3:2", "sheet",
       "Expression sheet of the same man: five head-and-shoulders studies in a row, same lighting: (1) dry, "
       "deadpan, one eyebrow slightly raised; (2) tired, eyes half closed, shoulders sunk; (3) angry but "
       "contained, jaw set, looking straight ahead; (4) laughing, a rare open laugh, eyes creased; (5) "
       "grieving, looking down, very still.",
       "Arckifejezés-lap ugyanarról a férfiról: öt fej-váll tanulmány egy sorban, azonos fénnyel: (1) száraz, "
       "rezzenéstelen, egyik szemöldöke kissé felhúzva; (2) fáradt, félig lehunyt szem, beesett váll; "
       "(3) dühös, de visszafogott, összeszorított állkapocs, egyenesen előre néz; (4) nevet, ritka, nyílt "
       "nevetés, ráncba szaladt szem; (5) gyászol, lefelé néz, egészen mozdulatlan.",
       char="kovacs", attach=["kovacs_lap.png (A02, jóváhagyott)"]),
    _i("A04", "Kardos Ilona – karakterlap", "Kardos Ilona referenciája (1. éj).",
       "kardos_lap.png", "ref", "3:2", "sheet",
       "Character sheet of the same woman: on the left full body front view and three-quarter view; on the "
       "right three head-and-shoulders expressions: a polite, slightly frozen smile; stern and impatient; a "
       "blank stare held a moment too long.",
       "Karakterlap ugyanarról a nőről: balra teljes alak elölnézetben és félprofilban; jobbra három fej-váll "
       "arckifejezés: udvarias, kissé megfagyott mosoly; szigorú, türelmetlen; egy pillanattal túl hosszan "
       "kitartott üres tekintet.",
       char="kardos", attach=["art/characters/kardos_ilona.png (" + R2 + "; ugyanaz az arc, sál, szemüveg)"]),
    _i("A05", "Mirko – karakterlap", "Mirko referenciája (2. éjtől).",
       "mirko_lap.png", "ref", "3:2", "sheet",
       "Character sheet of the same man: on the left full body front view and three-quarter view; on the right "
       "three head-and-shoulders expressions: a big grin; innocent 'who, me?' with raised palms; a sly, "
       "conspiratorial half-smile.",
       "Karakterlap ugyanarról a férfiról: balra teljes alak elölnézetben és félprofilban; jobbra három "
       "fej-váll arckifejezés: széles vigyor; ártatlan „ki, én?” felemelt tenyérrel; ravasz, cinkos félmosoly.",
       char="mirko"),
    _i("A06", "Fokos 2511 – Dezső karakterlap", "Dezső referenciája (rádió).",
       "fokos_dezso_lap.png", "ref", "3:2", "sheet",
       "Character sheet of the same man: on the left full body front view and three-quarter view; on the right "
       "three head-and-shoulders expressions: calm, about to deliver a slow country saying; annoyed at his "
       "partner, eyes rolled sideways; serious and formal while reporting on the radio.",
       "Karakterlap ugyanarról a férfiról: balra teljes alak elölnézetben és félprofilban; jobbra három "
       "fej-váll arckifejezés: nyugodt, épp egy lassú alföldi mondásba kezd; bosszús a társára, oldalra "
       "forgatott szem; komoly, hivatalos, ahogy rádión jelent.", char="dezso"),
    _i("A07", "Fokos 2511 – Péter karakterlap", "Péter referenciája (rádió).",
       "fokos_peter_lap.png", "ref", "3:2", "sheet",
       "Character sheet of the same young man: on the left full body front view and three-quarter view; on the "
       "right three head-and-shoulders expressions: talking fast with a raised finger; exasperated, palm to "
       "forehead; suddenly uneasy, looking over his shoulder.",
       "Karakterlap ugyanarról a fiatal férfiról: balra teljes alak elölnézetben és félprofilban; jobbra három "
       "fej-váll arckifejezés: hadar, felemelt mutatóujjal; elkeseredett, tenyér a homlokán; hirtelen nyugtalan, "
       "hátranéz a válla fölött.", char="peter"),
    _i("A08", "Az Osztály-ellenőr – karakterlap", "Az ellenőr referenciája (4. reggel, ellenőrzés).",
       "ellenor_lap.png", "ref", "3:2", "sheet",
       "Character sheet of the same figure: full body front view and three-quarter view, plus three head "
       "studies from slightly different angles (front, three-quarter, low angle). In every view the face is "
       "only shadow: it never resolves into features, whatever the angle.",
       "Karakterlap ugyanarról az alakról: teljes alak elölnézetben és félprofilban, plusz három fejtanulmány "
       "kissé eltérő szögből (elöl, félprofil, alulról). Minden nézetben az arc csak árnyék: semmilyen szögből "
       "nem áll össze vonásokká.",
       char="ellenor", attach=["art/characters/zold_kabatos.png (" + R2 + ")"]),

    # --- B: szereplők a játékba -----------------------------------------------------------------
    _i("B01", "Szabó keze – pihen", "Fülke és ügyelet: alapállás, a két kéz a pult szélén.",
       "kez_pihen.png", "hands", "3:2", "transparent",
       "First-person view looking down: both hands resting on an unseen desk edge, entering the image from "
       "the bottom, relaxed, slightly cold. Warm desk-lamp light from the upper left, cold green bounce from "
       "below.",
       "Első személyű nézet lefelé: a két kéz egy nem látszó asztal szélén pihen, a kép aljáról nyúlik be, "
       "lazán, kissé fázósan. Meleg asztali lámpafény balról felülről, hideg zöldes derítés alulról.",
       char="szabo", attach=["szabo_kezek_lap.png (A01)"], edges="lrb"),
    _i("B02", "Szabó keze – toll", "Jelentés és fegyverkönyv: aláírás, kitöltés.",
       "kez_toll.png", "hands", "3:2", "transparent",
       "First-person view: the right hand holding a plain dark ballpoint pen as if about to sign, the left hand "
       "flat holding down an unseen sheet; both enter from the bottom edge. Warm desk-lamp light from the "
       "upper left.",
       "Első személyű nézet: a jobb kéz egyszerű sötét golyóstollat tart, mintha épp aláírna, a bal kéz "
       "laposan leszorít egy nem látszó lapot; mindkettő a kép aljáról nyúlik be. Meleg asztali lámpafény "
       "balról felülről.", char="szabo", attach=["szabo_kezek_lap.png (A01)"], edges="lrb"),
    _i("B03", "Szabó keze – cigaretta", "Cigiszünet, Kováccsal közös cigi.",
       "kez_cigi.png", "hands", "3:2", "transparent",
       "First-person view: the right hand holding a lit filterless cigarette between index and middle finger, "
       "a thin thread of smoke rising, the left hand resting; both enter from the bottom edge. Cold night "
       "light with a small warm glow from the ember.",
       "Első személyű nézet: a jobb kéz mutató- és középujja között égő, filter nélküli cigaretta, vékony "
       "füstszál száll fel belőle, a bal kéz pihen; mindkettő a kép aljáról nyúlik be. Hideg éjszakai fény, "
       "a parázs kis meleg fényével.", char="szabo", attach=["szabo_kezek_lap.png (A01)"], edges="lrb"),
    _i("B04", "Szabó keze – pecsét", "Pecsételés (a lenyomatot a shader rajzolja, a kéz csak tart).",
       "kez_pecset.png", "hands", "3:2", "transparent",
       "First-person view: the right hand gripping the turned wooden handle of an office rubber stamp, held "
       "upright just above an unseen paper, the rubber face pointing down and not visible; the left hand "
       "steadying the paper. Both enter from the bottom edge. Warm desk-lamp light from the upper left.",
       "Első személyű nézet: a jobb kéz egy hivatali gumibélyegző esztergált fa nyelét markolja, függőlegesen "
       "egy nem látszó papír fölött tartja, a gumilap lefelé néz, nem látszik; a bal kéz a papírt tartja. "
       "Mindkettő a kép aljáról nyúlik be. Meleg asztali lámpafény balról felülről.",
       char="szabo", attach=["szabo_kezek_lap.png (A01)"], edges="lrb"),
    _i("B05", "Szabó keze – pisztoly", "Fegyverszoba: PA-63 kiadás és visszavétel (nem célzás).",
       "kez_pisztoly.png", "hands", "3:2", "transparent",
       # A ChatGPT néha elutasítja; ilyenkor új beszélgetésben, a „fictional video game” bevezetővel próbáld.
       "First-person view: both hands holding a Hungarian PA-63 semi-automatic pistol (compact, aluminium "
       "frame, black grips) pointing up and to the side at a safe angle, finger straight along the frame, off "
       "the trigger; the empty magazine is out and held in the left hand. Both enter from the bottom edge. "
       "Restrained, procedural, no drama. Cold fluorescent light.",
       "Első személyű nézet: a két kéz egy magyar PA-63 félautomata pisztolyt tart (kompakt, alumínium tok, "
       "fekete markolat), felfelé és oldalra, biztonságos szögben, a mutatóujj kinyújtva a tokon, nem a "
       "ravaszon; az üres tár kivéve, a bal kézben. Mindkettő a kép aljáról nyúlik be. Visszafogott, "
       "eljárásszerű, nincs dráma. Hideg neonfény.",
       char="szabo", attach=["szabo_kezek_lap.png (A01)"], edges="lrb"),
    _i("B16", "Szabó keze – fegyverkönyv", "Fegyverszoba: a kiadás és a visszavétel aláírása.",
       "kez_fegyverkonyv.png", "hands", "3:2", "transparent",
       "First-person view of an armory counter, like a quiet still life: an unloaded, holstered service pistol "
       "in a brown leather holster lies flat on the counter next to an open weapons logbook and a few loose "
       "cartridges standing upright in a row. The right hand signs the logbook with a plain dark ballpoint "
       "pen, the left hand rests flat beside the book. The hands do not touch the pistol. Both hands enter "
       "from the bottom edge. Restrained, procedural, bureaucratic. Cold fluorescent light.",
       "Első személyű nézet egy fegyverszobai pultra, mint egy csendes csendélet: egy üres, bőrtokba tett "
       "szolgálati pisztoly fekszik laposan a pulton egy nyitott fegyverkönyv mellett, előtte néhány töltény "
       "állva, sorban. A jobb kéz egy egyszerű sötét golyóstollal aláírja a fegyverkönyvet, a bal kéz laposan "
       "pihen a könyv mellett. A kezek nem érnek a pisztolyhoz. Mindkét kéz a kép aljáról nyúlik be. "
       "Visszafogott, eljárásszerű, hivatali. Hideg neonfény.",
       char="szabo", attach=["szabo_kezek_lap.png (A01)"], edges="lrb"),
    _i("B06", "Kovács – száraz", "Alap arc: szolgálatátvétel, rövid megjegyzések.",
       "kovacs_szaraz.png", "char", "2:3", "transparent",
       "Waist-up portrait, three-quarter view, dry deadpan expression, one eyebrow slightly raised, turning the "
       "red-handled screwdriver in his fingers. Lit like the booth: sodium orange from the upper left, cold "
       "green-grey fill.",
       "Derékig érő portré, félprofil, száraz, rezzenéstelen arc, egyik szemöldöke kissé felhúzva, a piros "
       "nyelű csavarhúzót forgatja az ujjai között. Fény, mint a fülkében: nátriumnarancs balról felülről, "
       "hideg zöldesszürke derítés.", char="kovacs",
       attach=["kovacs_lap.png (A02)", "kovacs_arcok_lap.png (A03)"], edges="b"),
    _i("B07", "Kovács – fáradt", "Késő éjjel, alacsony bizalomnál, hajnal felé.",
       "kovacs_faradt.png", "char", "2:3", "transparent",
       "Waist-up portrait, front view, tired: eyes half closed, shoulders sunk, holding a chipped enamel tea mug "
       "in both hands. Same lighting as the booth.",
       "Derékig érő portré, elölnézet, fáradt: félig lehunyt szem, beesett váll, két kézben csorba zománcos "
       "teásbögre. A fülke fénye.", char="kovacs",
       attach=["kovacs_lap.png (A02)", "kovacs_arcok_lap.png (A03)"], edges="b"),
    _i("B08", "Kovács – dühös", "Ha hazudsz neki, vagy ÁTVÉVE-kérés teljesítése után.",
       "kovacs_duhos.png", "char", "2:3", "transparent",
       "Waist-up portrait, front view, angry but contained: jaw set, looking straight at the viewer, the "
       "screwdriver gripped still in one fist. Same lighting as the booth.",
       "Derékig érő portré, elölnézet, dühös, de visszafogott: összeszorított állkapocs, egyenesen a nézőre "
       "néz, a csavarhúzó mozdulatlanul az öklében. A fülke fénye.", char="kovacs",
       attach=["kovacs_lap.png (A02)", "kovacs_arcok_lap.png (A03)"], edges="b"),
    _i("B09", "Kovács – nevet", "Magas bizalom, kettesben (Fokos-poénok, paprika).",
       "kovacs_nevet.png", "char", "2:3", "transparent",
       "Waist-up portrait, three-quarter view, laughing: a rare, open laugh, eyes creased, head tilted back a "
       "little. Same lighting as the booth.",
       "Derékig érő portré, félprofil, nevet: ritka, nyílt nevetés, ráncba szaladt szem, a fej kissé hátrabillen. "
       "A fülke fénye.", char="kovacs", attach=["kovacs_lap.png (A02)", "kovacs_arcok_lap.png (A03)"], edges="b"),
    _i("B10", "Kovács – gyászol", "Vida és 1978 szóba kerülésekor.",
       "kovacs_gyaszol.png", "char", "2:3", "transparent",
       "Waist-up portrait, three-quarter view, grieving: looking down, very still, the screwdriver lying "
       "forgotten in his open palm. Same lighting as the booth, a little darker.",
       "Derékig érő portré, félprofil, gyászol: lefelé néz, egészen mozdulatlan, a csavarhúzó elfeledve fekszik "
       "a nyitott tenyerében. A fülke fénye, kissé sötétebben.", char="kovacs",
       attach=["kovacs_lap.png (A02)", "kovacs_arcok_lap.png (A03)"], edges="b"),
    _i("B11", "Kardos Ilona (átkelő, 1. éj)", "Fülke, az ablak mögött: az első átkelő, aki nem öregedett.",
       "kardos_ilona_1986.png", "char", "2:3", "transparent",
       "Waist-up portrait, front view, standing at a border booth window at night, holding her papers out "
       "with both hands, a polite, slightly frozen smile. No breath vapour is visible in the cold air. Sodium "
       "orange light from the upper left, cold green-grey fill.",
       "Derékig érő portré, elölnézet, éjszaka egy határfülke ablakánál áll, két kézzel nyújtja az iratait, "
       "udvarias, kissé megfagyott mosoly. A hideg levegőben nem látszik a lehelete. Nátriumnarancs fény "
       "balról felülről, hideg zöldesszürke derítés.",
       char="kardos", attach=["kardos_lap.png (A04)", "art/characters/kardos_ilona.png (" + R2 + ")"], edges="b"),
    _i("B12", "Mirko (átkelő, 2. éjtől)", "Fülke, az ablak mögött: minden éjjel új kifogás.",
       "mirko.png", "char", "2:3", "transparent",
       "Waist-up portrait, three-quarter view, leaning toward a border booth window at night with an innocent "
       "grin, papers in one hand, visible breath vapour in the cold. Sodium orange light from the upper left, "
       "cold green-grey fill.",
       "Derékig érő portré, félprofil, éjszaka a határfülke ablakához hajol ártatlan vigyorral, egyik kezében "
       "az iratok, a hidegben látszik a lehelete. Nátriumnarancs fény balról felülről, hideg zöldesszürke derítés.",
       char="mirko", attach=["mirko_lap.png (A05)"], edges="b"),
    _i("B13", "Fokos 2511 – Dezső (rádiós keret)", "Rádióforgalmazás: a rádiós keretben jelenik meg.",
       "fokos_dezso.png", "char", "1:1", "scene",
       "Head-and-shoulders portrait inside the dark cab of a UAZ patrol jeep at night, holding a radio handset "
       "to his mouth, calm, mid-sentence. Only the green glow of the radio set and a little sodium light "
       "through the wet windscreen.",
       "Fej-váll portré egy UAZ járőrterepjáró sötét fülkéjében, éjjel, a rádió kézibeszélőjét a szájához "
       "tartja, nyugodt, épp beszél. Csak a rádió zöldes fénye és egy kevés nátriumfény a vizes szélvédőn át.",
       char="dezso", attach=["fokos_dezso_lap.png (A06)"]),
    _i("B14", "Fokos 2511 – Péter (rádiós keret)", "Rádióforgalmazás: a rádiós keretben jelenik meg.",
       "fokos_peter.png", "char", "1:1", "scene",
       "Head-and-shoulders portrait inside the dark cab of a UAZ patrol jeep at night, in the passenger seat, "
       "leaning toward the radio and talking fast with a raised finger. Only the green glow of the radio set "
       "and a little sodium light through the wet windscreen.",
       "Fej-váll portré egy UAZ járőrterepjáró sötét fülkéjében, éjjel, az anyósülésen, a rádió felé hajol és "
       "hadar, felemelt mutatóujjal. Csak a rádió zöldes fénye és egy kevés nátriumfény a vizes szélvédőn át.",
       char="peter", attach=["fokos_peter_lap.png (A07)", "fokos_dezso.png (B13, ugyanaz a fülke)"]),
    _i("B15", "Az Osztály-ellenőr (4. reggel)", "Reggeli Osztály-ellenőrzés: az ügyeleti szobában áll.",
       "ellenor.png", "char", "2:3", "transparent",
       "Full-length figure, front view, standing perfectly still and upright, clipboard held against the chest. "
       "The face is only shadow. Cold grey morning light from a window on the left, no sodium light.",
       "Teljes alak, elölnézet, tökéletesen mozdulatlanul, egyenesen áll, az írótáblát a mellkasához tartja. "
       "Az arc csak árnyék. Hideg, szürke reggeli fény balról egy ablakból, nátriumfény nélkül.",
       char="ellenor", attach=["ellenor_lap.png (A08)"]),
    _i("B17", "Bodóné – az integető alak (távoli)", "Őrtorony: a holtágnál álló alak; a torony éjjelente máshová teszi.",
       "bodone_alak.png", "char", "2:3", "transparent",
       "Seen from far away at night, full figure: she stands perfectly still and upright, her right arm half "
       "raised as if waving or calling someone. Almost a silhouette, faintly rim-lit in sodium orange from "
       "behind; her face is not readable at this distance. Standing on nothing.",
       "Messziről nézve éjjel, teljes alak: tökéletesen mozdulatlanul, egyenesen áll, jobb karját félig "
       "felemeli, mintha integetne vagy hívna valakit. Szinte sziluett, hátulról halvány nátriumnarancs "
       "peremfény; az arca ekkora távolságból nem olvasható. Nem áll semmin.", char="bodone"),

    # --- C: hátterek – parallax-rétegek, köd nélkül --------------------------------------------
    _i("C01", "Fülke – L0: kint (autópálya-átkelő)", "A fülke ablakán át látszó külső tér; mögötte és előtte a Köd-rétegek.",
       "fulke_l0_kint.png", "fulke", "3:2", "scene",
       "View from inside a border control booth through its large window (the window itself is not shown): "
       "the E5 motorway border crossing at Röszke at night, a wide concrete canopy with sodium lamps, wet "
       "asphalt with long orange reflections, a red-and-white barrier pole, a queue of TIR trucks and a "
       "Trabant waiting in the dark, lane markings, a dark flat horizon. No people in focus.",
       "Kilátás egy határellenőrző fülke belsejéből, a nagy ablakán át (maga az ablak nem látszik): a röszkei "
       "E5-ös autópálya-határátkelő éjjel, széles beton előtető nátriumlámpákkal, vizes aszfalt hosszú narancs "
       "tükröződésekkel, piros-fehér sorompó, TIR-kamionok sora és egy Trabant várakozik a sötétben, "
       "sávjelölések, sötét, lapos horizont. Élesen látszó ember nincs.", crop="16:9"),
    _i("C02", "Fülke – L1: belső (ablak kulcsolva)", "A fülke belseje; az ablakon át az L0 és a Köd látszik.",
       "fulke_l1_belso.png", "fulke", "3:2", "key",
       "First-person view from the officer's chair inside a small 1980s border control booth at night: one "
       "large window straight ahead in the middle of the wall, a sliding document hatch under it, walls with "
       "pinned circulars and a wall calendar (no readable text), a black bakelite telephone, a small electric "
       "heater, a metal filing tray. Lit by a single desk lamp and the orange spill from outside.",
       "Első személyű nézet a tiszti székből egy kis, 1980-as évekbeli határellenőrző fülke belsejében, éjjel: "
       "egy nagy ablak szemben, a fal közepén, alatta tolóablakos iratnyílás, a falakon kitűzött körlevelek és "
       "falinaptár (olvasható szöveg nélkül), fekete bakelit telefon, kis elektromos hősugárzó, fém iratpolc. "
       "Egyetlen asztali lámpa és a kintről beömlő narancs fény világítja.",
       attach=["fulke_l0_kint.png (C01, a fény és a nézőpont miatt)"], crop="16:9"),
    _i("C03", "Fülke – L2: pult (előtér)", "Az előtér: a pult széle, ide kerülnek az iratok és a kezek.",
       "fulke_l2_pult.png", "fulke", "3:2", "transparent",
       "Foreground element only: the front edge of a worn wooden document counter seen from the seated "
       "officer, running across the full width of the bottom third, with an ink pad, a wooden rubber stamp "
       "lying on its side, a pencil and a ceramic ashtray. Everything above the counter is empty.",
       "Csak előtér-elem: egy kopott fa iratpult első széle, az ülő tiszt szemszögéből, a kép alsó harmadában "
       "teljes szélességben, rajta bélyegzőpárna, egy oldalára fektetett fa bélyegző, ceruza és kerámia "
       "hamutál. A pult fölött minden üres.",
       attach=["fulke_l1_belso.png (C02)"], edges="lrb", crop="16:9"),
    _i("C04", "Ügyeleti szoba – L0: kint", "Az ügyeleti szoba ablakán át: az udvar és a kerítés.",
       "ugyelet_l0_kint.png", "ugyelet", "3:2", "scene",
       "View through a window at night onto the yard of a border guard station: a parked UAZ jeep and a Lada "
       "police car, a single sodium lamp on a concrete pole, a wire fence, puddles on cracked concrete, the "
       "motorway crossing glowing orange in the distance.",
       "Kilátás éjjel egy ablakon át egy határőr-laktanya udvarára: parkoló UAZ terepjáró és egy Lada "
       "rendőrautó, egyetlen nátriumlámpa betonoszlopon, drótkerítés, tócsák repedezett betonon, a távolban "
       "narancsban izzik az autópálya-átkelő.", crop="16:9"),
    _i("C05", "Ügyeleti szoba – L1: szoba (ablak kulcsolva)", "Az ügyelet: telex balra, rádió jobbra, napló, jelentés.",
       "ugyelet_l1_szoba.png", "ugyelet", "3:2", "key",
       "Interior of a small 1980s border guard duty room at night, seen from behind the duty desk: a telex "
       "machine with paper tape on a stand to the left, a large military radio set with dials to the right, a "
       "wall map of sectors with pins, a window in the back wall with three potted pepper plants on the sill, "
       "a wall clock (no readable numbers), a coat rack with a greatcoat. In the foreground the near edge of "
       "the worn duty desk with an open logbook, a stack of blank forms, an enamel tea mug and a heavy black "
       "telephone. Lit by a green-shaded desk lamp and a cold fluorescent tube.",
       "Egy kis, 1980-as évekbeli határőr ügyeleti szoba belseje éjjel, az ügyeleti asztal mögül: balra "
       "állványon telexgép papírszalaggal, jobbra nagy katonai rádió tárcsákkal, a falon szektortérkép "
       "tűkkel, a hátsó falon ablak, a párkányon három cserép paprikapalánta, falióra (olvasható számok "
       "nélkül), fogas egy köpennyel. Zöld ernyős asztali lámpa és egy hideg neoncső világítja.",
       attach=["ugyelet_l0_kint.png (C04)"], crop="16:9"),
    _i("C06", "Ügyeleti szoba – L2: asztal (előtér)", "Előtér: az ügyeleti asztal, ide kerül a jelentés-űrlap.",
       "ugyelet_l2_asztal.png", "ugyelet", "3:2", "transparent",
       "Foreground element only: the near edge of a worn duty desk across the full width of the bottom third, "
       "with an open logbook, a stack of blank forms, an enamel tea mug, a ballpoint pen and a heavy black "
       "desk telephone at the right. Everything above the desk is empty.",
       "Csak előtér-elem: egy kopott ügyeleti asztal közeli széle a kép alsó harmadában, teljes szélességben, "
       "rajta nyitott napló, üres űrlapok kötege, zománcos teásbögre, golyóstoll, jobbra nehéz fekete asztali "
       "telefon. Az asztal fölött minden üres.",
       attach=["ugyelet_l1_szoba.png (C05)"], edges="lrb", crop="16:9"),
    _i("C07", "Fegyverszoba – L0: szoba (szekrény zárva)", "Fegyverszoba alapállapot: zárt fegyverszekrény.",
       "fegyver_l0_szoba.png", "fegyver", "3:2", "scene",
       "Interior of a small, windowless 1980s border guard armoury at night: a tall grey steel weapon cabinet "
       "with closed double doors and a padlock hasp against the back wall, a wall-mounted rifle rack behind "
       "locked wire mesh holding a row of AMD-65 assault rifles standing upright with folded stocks, a single "
       "caged ceiling lamp, painted concrete walls with damp stains. A small "
       "grey-and-white kitten sleeps on top of the cabinet. In the foreground the near edge of a wooden issue "
       "counter with an open, thick, cloth-bound weapons register (blank pages) and a small enamel tray.",
       "Egy kis, ablaktalan, 1980-as évekbeli határőr fegyverszoba belseje éjjel: a hátsó falnál magas, szürke "
       "acél fegyverszekrény zárt kétszárnyú ajtóval és lakatpánttal, keskeny fa kiadópult, a falon "
       "dróthálós (üres) fegyverállvány, egyetlen rácsos mennyezeti lámpa, festett betonfal nyirkos foltokkal. "
       "A szekrény tetején egy kis szürke-fehér kiscica alszik.", crop="16:9"),
    _i("C08", "Fegyverszoba – L0 változat: szekrény nyitva", "Kiadáskor és visszavételkor a nyitott szekrény.",
       "fegyver_l0_szoba_nyitva.png", "fegyver", "3:2", "scene",
       "The exact same armoury image, unchanged in every detail, except that the steel cabinet's double doors "
       "now stand open: inside, a row of PA-63 pistols in numbered slots and two AMD-65 rifles upright, "
       "cardboard ammunition boxes on a shelf. The kitten still sleeps on top.",
       "Pontosan ugyanaz a fegyverszoba-kép, minden részletében változatlanul, csak az acélszekrény "
       "kétszárnyú ajtaja most nyitva áll: bent egy sor PA-63 pisztoly számozott helyeken, két AMD-65 gépkarabély "
       "függőlegesen, a polcon kartondoboz lőszer. A kiscica továbbra is a tetején alszik.",
       attach=["fegyver_l0_szoba.png (C07) – „szerkeszd ezt a képet”"], crop="16:9"),
    _i("C09", "Fegyverszoba – L2: pult (előtér)", "Előtér: a fegyverkönyv és a lőszertálca a kiadópulton.",
       "fegyver_l2_pult.png", "fegyver", "3:2", "transparent",
       "Foreground element only: the near edge of a wooden issue counter across the full width of the bottom "
       "third, with an open, thick, cloth-bound weapons register, a small enamel tray with seven loose 9 mm "
       "cartridges, and an empty pistol magazine. Everything above the counter is empty.",
       "Csak előtér-elem: egy fa kiadópult közeli széle a kép alsó harmadában, teljes szélességben, rajta "
       "nyitott, vastag, vászonkötésű fegyverkönyv, kis zománctálca hét darab, szabadon fekvő 9 mm-es "
       "tölténnyel, és egy üres pisztolytár. A pult fölött minden üres.",
       attach=["fegyver_l0_szoba.png (C07)"], edges="lrb", crop="16:9"),
    _i("C10", "Torony – L2: ablakkeret (előtér, kulcsolva)", "A torony belseje: ablakkeret és távcső; mögötte a panoráma és a Köd.",
       "torony_l2_keret.png", "torony", "3:2", "key",
       "First-person view from inside a concrete border watchtower cabin at night: a wide window band with "
       "thin steel mullions across the middle of the image, a heavy pair of binoculars on a swivel mount on "
       "the sill, a field telephone, a switch for the sector floodlight. The view outside is not painted.",
       "Első személyű nézet egy beton határőrtorony fülkéjéből éjjel: széles ablaksáv vékony acél "
       "osztóbordákkal a kép közepén, a párkányon forgatható tartón nehéz távcső, tábori telefon, a "
       "szektor-fényszóró kapcsolója. A kinti kilátás nincs megfestve.", crop="16:9"),
] + [
    # Torony panoráma: 3 állapot × 3 panel. Az „alap” közép a referencia; a többi ugyanaz a nézet.
    _i(f"C{11 + si * 3 + pi}", f"Torony panoráma – {state_hu}, {panel_hu}",
       f"A torony panorámája ({state_use}); a Köd-szint választja ki az állapotot. "
       f"A három panel egymás mellé kerül, kb. 15% átfedéssel.",
       f"torony_{state}_{panel}.png", "torony", "3:2", "scene",
       f"Night view from a 15-metre-high border watchtower, looking slightly down over the flat border "
       f"landscape near Röszke; the horizon line sits exactly one third from the top of the image, {panel_en}. "
       f"{PANO_STATE[state][panel][0]} No people or figures anywhere in the image (the game places them "
       f"separately). Same horizon height across all panels; leave about 15% overlap at the side edges for joining.",
       f"Éjszakai kilátás egy 15 méter magas határőrtoronyból, enyhén lefelé nézve a Röszke melletti sík "
       f"határvidékre; a horizont pontosan a kép felső harmadánál van, {panel_hu_desc}. "
       f"{PANO_STATE[state][panel][1]} Sehol nincs ember vagy alak a képen (azokat a játék külön teszi rá). "
       f"A horizont minden panelen ugyanott van; az oldalsó szélekhez kb. 15% átfedést hagyj az illesztéshez.",
       attach=attach, crop=None)
    for si, (state, state_hu, state_use) in enumerate([
        ("alap", "alap", "3. éj, a megnyitás"),
        ("tiszta", "tiszta", "deszkaláció, jó döntések után"),
        ("eszkalalt", "eszkalált", "eszkaláció, magas Köd-szint"),
    ])
    for pi, (panel, panel_hu, panel_en, panel_hu_desc, attach) in enumerate([
        ("bal", "bal panel", "left panel: the E5 motorway and the border crossing canopy with its sodium lamps "
         "and a queue of trucks", "bal panel: az E5-ös autópálya és az átkelő előtetője nátriumlámpákkal, "
         "kamionsorral", ["torony_alap_kozep.png (C11; „folytasd balra”)"]),
        ("kozep", "középső panel", "centre panel: flat winter fields, the rooftops and church spire of Röszke "
         "village", "középső panel: sík téli földek, Röszke falu háztetői és templomtornya", []),
        ("jobb", "jobb panel", "right panel: the dark Tisza oxbow with reeds; on its near bank the ruin of the "
         "abandoned old border crossing No. 2 (a small booth and a broken barrier), and behind the barrier an old "
         "wooden bridge over the water whose middle span is missing, the two broken ends reaching toward each "
         "other over black water",
         "jobb panel: a sötét tiszai holtág nádassal; az innenső parton az elhagyott régi 2-es átkelő romja (kis "
         "fülke és törött sorompó), a sorompó mögött régi fahíd a víz fölött, amelynek hiányzik a középső része, "
         "a két törött vége a fekete víz fölött nyúlik egymás felé", ["torony_alap_kozep.png (C11; „folytasd jobbra”)"]),
    ])
]


def _fix_panorama_order() -> None:
    """A panoráma-tételek: az „alap” közép legyen elöl (C11), a többi állapot az alapra hivatkozzon."""
    pano = [it for it in ITEMS if it["file"].startswith("torony_") and it["file"] != "torony_l2_keret.png"]
    rest = [it for it in ITEMS if it not in pano]
    order = {"kozep": 0, "bal": 1, "jobb": 2}
    states = ["alap", "tiszta", "eszkalalt"]
    pano.sort(key=lambda it: (states.index(it["file"].split("_")[1]), order[it["file"].split("_")[2][:-4]]))
    for n, it in enumerate(pano):
        it["id"] = f"C{11 + n:02d}"
        state = it["file"].split("_")[1]
        panel = it["file"].split("_")[2][:-4]
        if state != "alap":
            it["attach"] = [f"torony_alap_{panel}.png (ugyanaz a nézet; csak a leírt tartalom változik)"]
        elif panel != "kozep":
            it["attach"] = ["torony_alap_kozep.png (C11; " + ("„folytasd balra”)" if panel == "bal" else "„folytasd jobbra”)")]
    ITEMS[:] = rest + pano


_fix_panorama_order()

# Az előtér-pultok (L2) kimaradnak: a ChatGPT a szobaképre (L1/L0) eleve rárajzolja az asztalt.
DROPPED = {"fulke_l2_pult.png", "ugyelet_l2_asztal.png", "fegyver_l2_pult.png"}
ITEMS[:] = [it for it in ITEMS if it["file"] not in DROPPED]


# ---------------------------------------------------------------------------------------------
# D) Az I. felvonás többi átkelője: egy portré szereplőnként, a fájlnév = a characters.json id-ja.
# Lehelet sosem kerül a képre (a játék rajzolja; a kép különben elárulná a hasonmást).
# (id, cím, éj, külső EN, külső HU, póz EN, póz HU)
# ---------------------------------------------------------------------------------------------
PASSERS = [
    ("takacs_gyula", "Takács Gyula, MÁV-lakatos", 1,
     "a 38-year-old Hungarian railway fitter, broad hands with black-rimmed nails, a short brown moustache, a "
     "quilted dark blue work anorak over a checked flannel shirt, a knitted grey cap",
     "38 éves magyar MÁV-lakatos, széles kéz, olajos szélű köröm, rövid barna bajusz, steppelt sötétkék "
     "munkásdzseki kockás flanelling fölött, kötött szürke sapka",
     "standing at the booth window, passport in hand, a sheepish smile, a set of car keys on a Trabant key ring in "
     "his other hand",
     "a fülkeablaknál áll, kezében az útlevél, kissé zavart mosollyal, a másik kezében Trabant-kulcstartós "
     "slusszkulcs"),
    ("petrovic_dragoljub", "Dragoljub Petrovic, nyugdíjas mozdonyvezető", 1,
     "a 64-year-old Yugoslav retired locomotive driver, upright and dignified, white hair combed back, a neat "
     "grey moustache, a brown wool overcoat over a suit and tie, a railwayman's pin on the lapel",
     "64 éves jugoszláv nyugdíjas mozdonyvezető, egyenes tartás, hátrafésült ősz haj, ápolt szürke bajusz, "
     "barna gyapjúkabát öltöny és nyakkendő fölött, vasutasjelvény a hajtókán",
     "standing at the booth window, holding out two passports with formal courtesy",
     "a fülkeablaknál áll, két útlevelet nyújt át ünnepélyes udvariassággal"),
    ("varga_imre", "Varga Imre, Hungarocamion-sofőr", 1,
     "a 40-year-old Hungarian long-haul truck driver, a heavy face with stubble, short dark hair, a sheepskin-"
     "lined brown leather jacket of an early-1980s cut, a crumpled logbook under his arm",
     "40 éves magyar kamionsofőr, nehéz arc borostával, rövid sötét haj, birkabundás bélésű barna bőrdzseki "
     "nyolcvanas évek eleji szabással, gyűrött menetlevél a hóna alatt",
     "standing at the booth window, friendly and talkative, one hand resting on the sill",
     "a fülkeablaknál áll, barátságos és beszédes, egyik keze a párkányon"),
    ("bognar_sandor", "Bognár Sándor, vendégmunkás", 2,
     "a 42-year-old Vojvodina Hungarian guest worker returning from Stuttgart, a round cheerful face, thinning "
     "hair, a new West German quilted jacket with a fur collar, a plastic shopping bag from a German store",
     "42 éves vajdasági magyar vendégmunkás Stuttgartból, kerek, vidám arc, ritkuló haj, új nyugatnémet "
     "steppelt dzseki szőrmegallérral, német áruházi műanyag szatyor",
     "at the booth window, holding his passport proudly, a little homesick smile",
     "a fülkeablaknál, büszkén tartja az útlevelét, kis honvágyas mosollyal"),
    ("bako_rozalia", "Bakó Rozália, nádvágó asszony", 2,
     "a 46-year-old village woman who cuts reeds for the cooperative, a weathered face, a dark headscarf "
     "knotted under the chin, a padded work jacket, rubber boots, a reed-cutting sickle tied to her belt",
     "46 éves falusi asszony, a szövetkezetnek vágja a nádat, viharvert arc, áll alatt megkötött sötét "
     "fejkendő, vattakabát, gumicsizma, övére kötött nádvágó sarló",
     "standing very still at the booth window, holding her border-zone card with both hands",
     "nagyon mozdulatlanul áll a fülkeablaknál, két kézzel tartja a határterületi igazolványát"),
    ("kowalski_zbigniew", "Zbigniew Kowalski, lengyel utazó", 2,
     "a 54-year-old Polish traveller and small-time trader, a sly kind face, a grey flat cap, horn-rimmed "
     "glasses, a long beige raincoat over a thick sweater, an unlit cigarette between his fingers",
     "54 éves lengyel utazó és kis kereskedő, ravasz, de kedves arc, szürke svájcisapka, szarukeretes "
     "szemüveg, hosszú drapp ballonkabát vastag pulóver fölött, meggyújtatlan cigaretta az ujjai között",
     "leaning toward the booth window, asking for a light with the cigarette raised",
     "a fülkeablakhoz hajol, felemelt cigarettával tüzet kér"),
    ("racz_ernone", "Rácz Ernőné (Teca néni)", 2,
     "a 66-year-old village grandmother, small and round, a black headscarf, a dark wool coat, a wicker basket "
     "covered with a chequered kitchen towel on her arm",
     "66 éves falusi nagymama, kicsi és gömbölyű, fekete fejkendő, sötét gyapjúkabát, a karján kockás "
     "konyharuhával letakart vesszőkosár",
     "at the booth window, warm and chatty, holding out her local border-traffic card",
     "a fülkeablaknál, kedves és beszédes, a kishatárforgalmi igazolványát nyújtja"),
    ("petrov_georgi", "Georgi Petrov, bolgár kamionsofőr", 3,
     "a 51-year-old Bulgarian international truck driver, a lean tired face, a grey stubble, a dark knitted "
     "watch cap, a navy quilted jacket with a SOMAT-style blank company patch, a thick bundle of CMR papers",
     "51 éves bolgár nemzetközi kamionsofőr, szikár, fáradt arc, szürke borosta, sötét kötött sapka, "
     "sötétkék steppelt dzseki felirat nélküli vállalati folttal, vastag köteg fuvarlevél",
     "at the booth window, terse, handing over the bundle of papers",
     "a fülkeablaknál, szűkszavúan átadja a papírköteget"),
    ("hegedus_tamas", "Hegedűs Tamás, gépészmérnök", 3,
     "a 45-year-old Budapest mechanical engineer on a work trip, neat side-parted hair, thin metal-rimmed "
     "glasses, a camel wool overcoat over a suit and tie, a leather briefcase",
     "45 éves budapesti gépészmérnök kiküldetésen, gondosan oldalra fésült haj, vékony fémkeretes szemüveg, "
     "teveszőr gyapjúkabát öltöny és nyakkendő fölött, bőr aktatáska",
     "at the booth window, very correct and composed, offering his service passport",
     "a fülkeablaknál, nagyon korrekt és összeszedett, a szolgálati útlevelét nyújtja"),
    ("csizmadia_lajos", "Csizmadia Lajos, nyugdíjas gazda", 3,
     "an 80-year-old farmer, thin and stooped, a deeply lined face, a black felt hat, a heavy old sheepskin "
     "coat, a wooden walking stick, a black mourning ribbon on his lapel",
     "80 éves gazda, sovány és hajlott, mélyen barázdált arc, fekete kalap, nehéz, régi bekecs, fa sétabot, "
     "fekete gyászszalag a hajtókán",
     "standing at the booth window, shivering slightly, leaning on his stick",
     "a fülkeablaknál áll, kissé didereg, a botjára támaszkodik"),
    ("markovic_jelena", "Jelena Markovic, ápolónő", 3,
     "a 26-year-old nurse from Horgos who works nights at the Szeged surgical clinic, dark hair in a bun, a "
     "practical navy coat with a white nurse's collar showing at the neck, a plain shoulder bag",
     "26 éves horgosi ápolónő, a szegedi sebészeten éjszakázik, kontyba fogott sötét haj, praktikus sötétkék "
     "kabát, a nyakánál kilátszik a fehér nővérgallér, egyszerű válltáska",
     "at the booth window, anxious and honest, holding her work ID card",
     "a fülkeablaknál, idegesen és őszintén, a munkáltatói igazolványát tartja"),
    ("kiss_laszlo", "Kiss László és családja", 3,
     "a 33-year-old Szeged father, a tired good-humoured face, a short beard, a brown corduroy jacket, a "
     "child's knitted mitten sticking out of his pocket",
     "33 éves szegedi apa, fáradt, de jókedvű arc, rövid szakáll, barna kordbársony zakó, a zsebéből "
     "kilóg egy gyerek kötött kesztyűje",
     "standing at the booth window, holding out three passports fanned in one hand",
     "a fülkeablaknál áll, egyik kezében legyezőszerűen három útlevelet nyújt"),
    ("palinkas_maria", "Pálinkás Mária, postai hivatalvezető-helyettes", 4,
     "a 37-year-old village post-office deputy manager, a sensible short perm, a dark green wool coat, a "
     "string shopping bag with medicine boxes and a letter",
     "37 éves falusi postai hivatalvezető-helyettes, praktikus rövid dauer, sötétzöld gyapjúkabát, "
     "gyógyszeresdobozokkal és egy levéllel teli hálós szatyor",
     "at the booth window, polite and a little worried, passport in hand",
     "a fülkeablaknál, udvariasan és kissé aggódva, kezében az útlevél"),
    ("sipos_ferenc", "Sipos Ferenc, Hungarocamion-sofőr", 4,
     "a 47-year-old Hungarian long-haul truck driver, a big kind tired face, greying hair, a sheepskin-lined "
     "leather jacket, an orange crate label stuck to his sleeve",
     "47 éves magyar kamionsofőr, nagy, kedves, fáradt arc, őszülő haj, birkabundás bélésű bőrdzseki, a "
     "kabátujjára ragadt narancsosláda-címke",
     "at the booth window, weary but friendly, offering his logbook",
     "a fülkeablaknál, fáradtan, de barátságosan nyújtja a menetlevelét"),
    ("fazekas_zoltan", "Fazekas Zoltán, egyetemi hallgató", 4,
     "a 23-year-old Szeged university student, longish messy hair, a denim jacket over a hooded sweatshirt, a "
     "long striped scarf, a cassette walkman with foam headphones around his neck",
     "23 éves szegedi egyetemista, hosszabb, kócos haj, farmerdzseki kapucnis pulóver fölött, hosszú csíkos "
     "sál, a nyakában szivacsos fejhallgatós kazettás walkman",
     "at the booth window, apologetic and boyish, holding out his ID card",
     "a fülkeablaknál, bocsánatkérően és kamaszosan nyújtja a személyijét"),
    ("halmos_bela", "Halmos Béla, nyugdíjas traktoros", 4,
     "a 72-year-old retired tractor driver, a red-cheeked mischievous face, a flat cap, a padded quilted "
     "jacket, a worn pack of Hungarian playing cards peeking from his breast pocket",
     "72 éves nyugdíjas traktoros, piros arcú, huncut tekintetű, svájcisapka, vattakabát, a mellzsebéből "
     "kikandikál egy kopott magyar kártyapakli",
     "at the booth window, grinning conspiratorially",
     "a fülkeablaknál, cinkos vigyorral"),
    ("bodnar_lajos", "Bodnár Lajos és Kati", 4,
     "a 42-year-old talkative father from Subotica, a moustache, a brown leather jacket; beside him his "
     "10-year-old daughter Kati in a red knitted hat, holding a scarf against her swollen cheek",
     "42 éves beszédes szabadkai apa, bajusz, barna bőrdzseki; mellette 10 éves lánya, Kati piros kötött "
     "sapkában, a dagadt arcához sálat szorít",
     "both at the booth window, the father talking non-stop, the girl miserable",
     "mindketten a fülkeablaknál, az apa megállás nélkül beszél, a kislány nyomorúságos"),
]

for _n, (_id, _title, _night, _len, _lhu, _pen, _phu) in enumerate(PASSERS, 1):
    ITEMS.append(_i(
        f"D{_n:02d}", _title, f"Fülke, az ablak mögött ({_night}. éj).", f"{_id}.png", "char", "2:3",
        "transparent",
        f"Subject: {_len}, February 1986. Waist-up portrait, three-quarter view, {_pen}. Sodium orange light "
        "from the upper left, cold green-grey fill. Do not paint any breath vapour (the game adds it).",
        f"Szereplő: {_lhu}, 1986 február. Derékig érő portré, félprofil, {_phu}. Nátriumnarancs fény balról "
        "felülről, hideg zöldesszürke derítés. Leheletpárát ne fess (a játék adja hozzá).",
        edges="b"))

ITEMS.append(_i(
    "E01", "Alkalmazásikon", "Főképernyő-ikon (iPhone, Android) és böngészőfül; a betöltéskor is ez látszik.",
    "app_icon.png", "ui", "1:1", "scene",
    "App icon artwork, square, full-bleed, a single bold image that still reads at 60 pixels: at night, a red-"
    "and-white striped border barrier pole crosses the frame diagonally from lower left to upper right, lit from "
    "above by one sodium-vapour street lamp that glows deep amber in the upper right; behind and below it, flat "
    "horizontal bands of cold green-grey fog lie in layers, like stacked sheets of paper, swallowing the light. "
    "Deep green-black night sky. Keep everything important inside the central 80% (the phone rounds the corners). "
    "Simple, strong shapes and high contrast; no people, no vehicles, no buildings.",
    "Alkalmazásikon, négyzetes, a széléig kifestve, egyetlen erős kép, ami 60 pixelen is olvasható: éjszaka egy "
    "piros-fehér csíkos határsorompó rúdja átlósan keresztezi a képet balra lentről jobbra fel, felülről egyetlen "
    "nátriumgőz-lámpa világítja meg, ami jobbra fent mély borostyánszínben izzik; mögötte és alatta hideg "
    "zöldesszürke köd fekszik lapos, vízszintes rétegekben, mint egymásra rakott papírlapok, és elnyeli a fényt. "
    "Mély zöldesfekete éjszakai ég. Minden lényeges a kép középső 80%-án belül legyen (a telefon lekerekíti a "
    "sarkokat). Egyszerű, erős formák, nagy kontraszt; ember, jármű, épület nélkül."))

ITEMS.append(_i(
    "E02", "A pult közelképe (Szabó kezének színpada)",
    "Minden kézzel végzett cselekvés (pecsételés, aláírás, cigi, fegyver) ezen a közelképen játszódik.",
    "pult_kozeli.png", "fulke", "3:2", "scene",
    "First-person view looking down at the top of a worn wooden counter in a border control booth at night, as "
    "if the viewer were seated at it with lowered eyes. A large faded green felt desk blotter fills the centre; "
    "the centre of the blotter is completely empty and clear (a sheet of paper will be placed there). Along the "
    "right edge an open tin box with a dark ink pad, and a shallow wooden paper tray; the lower right corner of "
    "the counter is bare wood. NO rubber stamp anywhere (Szabó's hand brings it in). Along the left edge a cheap "
    "ballpoint pen and a glass ashtray. One warm desk-lamp pool of light from the upper left, the rest falling "
    "off into darkness. No hands, no people, no papers, no text.",
    "Első személyű nézet: lefelé nézünk egy határfülke kopott fapultjának tetejére éjszaka, mintha leszegett "
    "szemmel ülnénk előtte. Középen nagy, kifakult zöld filc íróalátét; az alátét közepe teljesen üres és "
    "szabad (oda kerül majd egy papírlap). A jobb szélen nyitott bádogdobozban sötét bélyegzőpárna és egy "
    "lapos fa papírtálca; a pult jobb alsó sarka csupasz fa. Bélyegző SEHOL (azt Szabó keze hozza). A bal "
    "szélen olcsó golyóstoll és üveg hamutartó. Egyetlen meleg asztali lámpafény-folt balról felülről, a többi "
    "sötétbe vész. Kéz, ember, papír, felirat nélkül. (Ha a meglévő képet szerkeszted: csak a fa bélyegzőt "
    "töröld, a helyén csupasz pultfa legyen, minden más maradjon változatlan.)", crop="16:9"))

ITEMS.append(_i(
    "B04b", "Szabó jobb keze – kerek pecsét", "Pecsételés: a jobb kéz külön mozog (tintapárna → lap); a bal "
    "kéz a régi B04 képből marad. A kerek talp a kerek Röszke-lenyomathoz illik.",
    "kez_pecset_jobb.png", "hands", "3:2", "transparent",
    "First-person view: ONLY the right hand, gripping the turned wooden knob handle of an office rubber stamp "
    "with a ROUND base (a flat round wooden disc with the round rubber face underneath, about one and a half "
    "times the width of the handle), held upright, the rubber face pointing down and not visible. The hand and "
    "stamp sit in the upper-left third of the frame; the forearm in an olive-green uniform sleeve runs "
    "diagonally down and leaves the frame through the bottom-right corner, so no edge of the arm is visible. "
    "No left hand, no watch, no paper, no desk. Warm desk-lamp light from the upper left; same skin, sleeve "
    "and brushwork as the attached reference. Solid pure green #00FF00 background.",
    "Első személyű nézet: CSAK a jobb kéz, amely egy hivatali gumibélyegző esztergált fagombos nyelét "
    "markolja. A bélyegző talpa KEREK (lapos, kerek fakorong, alatta a kerek gumilap, kb. a nyél "
    "másfélszerese), függőlegesen tartva, a gumilap lefelé néz, nem látszik. A kéz és a bélyegző a kép bal "
    "felső harmadában; az alkar olívzöld egyenruha-ujjban átlósan lefelé fut, és a jobb alsó sarokban lép ki "
    "a képből, így a kar vége sehol nem látszik. Bal kéz, óra, papír, asztal nélkül. Meleg asztali lámpafény "
    "balról felülről; a bőr, az ujj és az ecsetkezelés olyan, mint a csatolt mintán. Egyszínű, tiszta zöld "
    "#00FF00 háttér.", char="szabo", attach=["kez_pecset.png (B04)"], edges="rb"))

SECTIONS_EXTRA = {"D": ("D) Átkelők portréi – I. felvonás",
                        "Egy kép szereplőnként, referencialap nélkül (egyszeri szereplők). Új beszélgetésben "
                        "érdemes egy korábbi portrét (pl. `mirko.png`) csak stílusmintának csatolni."),
                  "E": ("E) Alkalmazás",
                        "Az ikonból készül a főképernyő-ikon (iPhone: Megosztás → Főképernyőhöz adás) és a "
                        "böngészőfül ikonja. Itt a köd a kép része (nem shader adja).")}


# ---------------------------------------------------------------------------------------------
# Prompt-összeállítás
# ---------------------------------------------------------------------------------------------
def read_base(lang: str) -> str:
    with open(STYLE_MD, encoding="utf-8") as f:
        text = f.read()
    m = re.search(rf"<!-- base:{lang} -->\s*(.*?)\s*<!-- /base:{lang} -->", text, re.S)
    if not m:
        raise SystemExit(f"HIBA: az art/STYLE.md-ből hiányzik a base:{lang} blokk")
    return " ".join(m.group(1).split())


def format_en(it: dict) -> str:
    w, h, _, orient = ASPECTS[it["aspect"]]
    lines = [f"Format: {orient}, aspect ratio {it['aspect']} ({w}x{h})."]
    bg = it["bg"]
    if bg == "sheet":
        lines.append("Reference sheet on a plain, flat, neutral mid-grey background, every view lit identically "
                     "by the same sodium-orange key light from the upper left and a cold green-grey fill. No text "
                     "labels, no numbers, no grid lines.")
    elif bg == "transparent":
        edge = {"b": "the bottom edge", "lrb": "the left, right and bottom edges"}.get(it["edges"], "")
        # A ChatGPT átlátszó kérésre fehér vagy festett sakktábla hátteret ad; a tiszta zöld kivágható.
        lines.append("Background: a perfectly flat, pure chroma green (#00FF00) with no shading, no gradient, "
                     "no floor shadow, no backdrop, and no green reflected on the subject. Not white, not "
                     "transparent, not a checkerboard.")
        if edge:
            lines.append(f"The subject may run off {edge} only; keep a clear empty margin at every other edge.")
            if it["edges"] == "b":  # a ChatGPT különben a vállat/könyököt oldalt levágja
                lines.append("Both shoulders, both elbows and both hands must fit inside the image, with at least "
                             "60 pixels of pure green margin on the left and on the right.")
        else:
            lines.append("The whole figure must fit inside the image with a clear empty margin on every side: "
                         "nothing (hair, elbows, shoes, coat) may touch or cross the image edges.")
    elif bg == "key":
        lines.append("Fill every window-glass area with a perfectly flat, pure chroma green (#00FF00): no "
                     "reflections, no raindrops, no frame shadow on it. Everything else is fully painted to the "
                     "edges.")
    else:
        lines.append("Full-bleed scene painted to every edge.")
    if it["dest"] not in ("ref", "hands", "char", "ui"):  # az ikonon a köd maga a motívum
        lines.append("Absolutely no fog, mist or haze in the image (the game adds its own fog in layers). No "
                     "people unless described.")
    if it["crop"] == "16:9":
        lines.append("Composition: the image will be cropped to 16:9 from the centre, so keep everything "
                     "important out of the top and bottom 8%.")
    # A „same face” megfogalmazást a ChatGPT valódi ember másolásának veheti és elutasítja.
    if it["attach"] and it["dest"] in ("ref", "hands", "char"):
        lines.append("This is an original fictional character from my own video game; the attached image is a "
                     "character sheet I generated earlier. Keep the same character design as the attached sheet: "
                     "same costume, props, hairstyle, colours and painting style.")
    elif it["attach"]:
        lines.append("Keep the same location, viewpoint, horizon, lighting and painting style as the attached "
                     "image.")
    return " ".join(lines)


def format_hu(it: dict) -> str:
    w, h, orient, _ = ASPECTS[it["aspect"]]
    lines = [f"Formátum: {orient}, {it['aspect']} képarány ({w}×{h})."]
    bg = it["bg"]
    if bg == "sheet":
        lines.append("Referencialap sima, egyszínű, semleges középszürke háttéren; minden nézetet ugyanaz a "
                     "balról felülről jövő nátriumnarancs fő fény és hideg zöldesszürke derítés világít meg. "
                     "Nincs felirat, szám, rácsvonal.")
    elif bg == "transparent":
        edge = {"b": "csak az alsó szélen", "lrb": "csak a bal, a jobb és az alsó szélen"}.get(it["edges"], "")
        lines.append("Háttér: tökéletesen egyszínű, tiszta zöld (#00FF00), árnyalás és színátmenet nélkül, "
                     "padlóárnyék és háttérfal nélkül, a témán ne legyen zöld visszaverődés. Ne fehér, ne "
                     "átlátszó, ne sakktábla.")
        if edge:
            lines.append(f"A téma {edge} futhat ki a képből; a többi szélnél maradjon üres sáv.")
            if it["edges"] == "b":
                lines.append("Mindkét váll, mindkét könyök és mindkét kéz férjen bele a képbe, bal és jobb oldalon "
                             "legalább 60 pixel tiszta zöld sávval.")
        else:
            lines.append("Az egész alak férjen bele a képbe, minden oldalon üres sávval: semmi (haj, könyök, "
                         "cipő, kabát) nem érhet a kép széléhez, és nem lóghat ki.")
    elif bg == "key":
        lines.append("Minden ablaküveg-felület legyen tökéletesen egyszínű, tiszta zöld (#00FF00): tükröződés, "
                     "esőcsepp, keretárnyék nélkül. Minden más a szélekig ki van festve.")
    else:
        lines.append("Teljes jelenet, minden szélig kifestve.")
    if it["dest"] not in ("ref", "hands", "char", "ui"):
        lines.append("A képen semmilyen köd, pára vagy homály ne legyen (a játék rétegekben maga adja a ködöt). "
                     "Ember csak akkor, ha a leírás kéri.")
    if it["crop"] == "16:9":
        lines.append("Kompozíció: a képet középről 16:9-re vágjuk, ezért a lényeg ne kerüljön a felső és alsó 8%-ba.")
    if it["attach"] and it["dest"] in ("ref", "hands", "char"):
        lines.append("Ez egy kitalált szereplő a saját videojátékomból; a csatolt kép egy korábban generált "
                     "karakterlap. Tartsd meg a csatolt lap szerinti karaktertervet: ugyanaz a ruha, kellék, "
                     "frizura, színek és festésmód.")
    elif it["attach"]:
        lines.append("Tartsd meg a csatolt kép helyszínét, nézőpontját, horizontját, fényeit és festésmódját.")
    return " ".join(lines)


def prompt(it: dict, lang: str, base: str) -> str:
    char = CHARS.get(it["char"]) if it["char"] else None
    subject = it[lang]
    who = ""
    if char:
        who = ("Subject: " if lang == "en" else "Szereplő: ") + char[lang] + "."
    fmt = format_en(it) if lang == "en" else format_hu(it)
    return "\n\n".join(p for p in [base, who, subject, fmt] if p)


def target_path(it: dict) -> str:
    return f"{DEST[it['dest']]}/{it['file']}"


def items() -> list[dict]:
    """A tételek (az import_art.py is ezt használja), kiegészítve a cél-úttal és a mérettel."""
    out = []
    for it in ITEMS:
        w, h, _, _ = ASPECTS[it["aspect"]]
        out.append(dict(it, target=target_path(it), width=w, height=h))
    return out


# ---------------------------------------------------------------------------------------------
# Markdown
# ---------------------------------------------------------------------------------------------
SECTIONS = {
    "A": ("A) Karakter-referencialapok – ELŐSZÖR ezek",
          "Ezek a referenciák. Készítsd el, nézd át, hagyd jóvá őket; onnantól minden további képhez a megadott "
          "lapot csatold. Szereplőnként külön ChatGPT-beszélgetés. **Erika** csak hang (telefon), portré nem "
          "készül róla."),
    "B": ("B) Szereplők a játékba",
          "A jóváhagyott lapokkal. Az átlátszó hátterűeket az import kivágja/ellenőrzi."),
    "C": ("C) Hátterek – parallax-rétegek, KÖD NÉLKÜL",
          "Helyszínenként rétegek: L0 = távoli (kint), L1 = szoba, L2 = előtér. A Köd a rétegek közé kerül, "
          "shaderből (`shaders/rp_fog_card.gdshader`), ezért a képekre semmilyen köd nem kerülhet. A torony "
          "panorámája Köd-állapotonként (alap, tiszta, eszkalált) három panelből áll."),
}
SECTIONS.update(SECTIONS_EXTRA)


def build_markdown() -> str:
    base_en, base_hu = read_base("en"), read_base("hu")
    its = items()
    out = [
        "# Promptcsomag – I. felvonás (1–4. éjszaka)",
        "",
        "> Generálva: `python tools/prompt_pack.py` (ne szerkeszd kézzel; az adat a szkriptben, a stílusalap az "
        "`art/STYLE.md`-ben van).",
        "",
        "**Menet:** blokkonként bemásolod a promptot (angol VAGY magyar, mindkettő teljes) a ChatGPT-be, csatolod a "
        "megadott referenciát, a képet **pontosan a megadott fájlnéven** az `art/inbox/` mappába mented, majd: "
        "`python tools/import_art.py`. Az import a helyére teszi, ellenőrzi (arány, levágott szél, sakktábla-hamis "
        "átlátszóság), és frissíti az `art/manifest.json`-t. Amíg egy kép hiányzik, a játék helyőrzőt mutat.",
        "",
        f"Összesen **{len(its)} kép**: " + ", ".join(
            f"{k}: {sum(1 for i in its if i['id'].startswith(k))}" for k in SECTIONS) + ".",
        "",
        "## Áttekintő",
        "",
        "| # | Fájlnév | Hely | Arány | Háttér |",
        "|---|---|---|---|---|",
    ]
    for it in its:
        out.append(f"| {it['id']} | `{it['file']}` | `{DEST[it['dest']]}/` | {it['aspect']} | {it['bg']} |")
    for key, (title, intro) in SECTIONS.items():
        out += ["", f"## {title}", "", intro]
        for it in (i for i in its if i["id"].startswith(key)):
            w, h, orient, _ = ASPECTS[it["aspect"]]
            attach = "; ".join(it["attach"]) if it["attach"] else "nincs (ez az első kép ebből)"
            edge = {"b": "alul kifuthat", "lrb": "balra, jobbra, alul kifuthat"}.get(it["edges"], "")
            out += [
                "",
                f"### {it['id']} · {it['title']}",
                "",
                f"- **Cél / hely a játékban:** {it['use']}",
                f"- **Fájlnév:** `{it['file']}` → `{it['target']}`",
                f"- **Méretarány:** {it['aspect']} {orient} ({w}×{h})"
                + (", a játék középről 16:9-re vágja" if it["crop"] == "16:9" else ""),
                f"- **Háttér:** {BG_HU[it['bg']]}" + (f"; széle: {edge}" if edge else ""),
                f"- **Melléklet a ChatGPT-be:** {attach}",
                "",
                "**Prompt (EN):**",
                "",
                "```text",
                prompt(it, "en", base_en),
                "```",
                "",
                "**Prompt (HU):**",
                "",
                "```text",
                prompt(it, "hu", base_hu),
                "```",
            ]
    out.append("")
    return "\n".join(out)


def validate() -> list[str]:
    errs = []
    seen_files, seen_ids = set(), set()
    for it in ITEMS:
        if it["id"] in seen_ids:
            errs.append(f"ismétlődő azonosító: {it['id']}")
        if it["file"] in seen_files:
            errs.append(f"ismétlődő fájlnév: {it['file']}")
        seen_ids.add(it["id"])
        seen_files.add(it["file"])
        if not re.fullmatch(r"[a-z0-9_]+\.png", it["file"]):
            errs.append(f"{it['id']}: a fájlnév csak kisbetű/szám/aláhúzás lehet, .png: {it['file']}")
        if it["aspect"] not in ASPECTS:
            errs.append(f"{it['id']}: ismeretlen arány {it['aspect']}")
        if it["bg"] not in BG_HU:
            errs.append(f"{it['id']}: ismeretlen háttér {it['bg']}")
        if it["dest"] not in DEST:
            errs.append(f"{it['id']}: ismeretlen hely {it['dest']}")
        if it["char"] and it["char"] not in CHARS:
            errs.append(f"{it['id']}: ismeretlen szereplő {it['char']}")
        if it["edges"] and it["bg"] != "transparent":
            errs.append(f"{it['id']}: szél-kivétel csak átlátszó képnél értelmes")
        for a in it["attach"]:
            ref = a.split(" ")[0]
            if ref.startswith("art/"):
                if not os.path.exists(os.path.join(ROOT, ref)):
                    errs.append(f"{it['id']}: a melléklet nem létezik: {ref}")
            elif ref not in seen_files:
                errs.append(f"{it['id']}: a melléklet ({ref}) nem egy korábbi tétel")
    # Az első rész a karakterlapok legyen.
    if not ITEMS[0]["id"].startswith("A"):
        errs.append("az első tételek a karakter-referencialapok legyenek")
    return errs


def main(argv: list[str]) -> int:
    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(errors="replace")
    errs = validate()
    for e in errs:
        print("HIBA:", e)
    if errs:
        return 1
    md = build_markdown()
    if "--check" in argv:
        current = open(PACK_MD, encoding="utf-8").read() if os.path.exists(PACK_MD) else ""
        if current != md:
            print("HIBA: az art/PROMPTS_PACK.md elavult – futtasd: python tools/prompt_pack.py")
            return 1
        print(f"OK: {len(ITEMS)} tétel, a PROMPTS_PACK.md naprakész")
        return 0
    with open(PACK_MD, "w", encoding="utf-8", newline="\n") as f:
        f.write(md)
    print(f"OK: art/PROMPTS_PACK.md ({len(ITEMS)} tétel)")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
