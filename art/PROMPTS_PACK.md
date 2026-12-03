# Promptcsomag – I. felvonás (1–4. éjszaka)

> Generálva: `python tools/prompt_pack.py` (ne szerkeszd kézzel; az adat a szkriptben, a stílusalap az `art/STYLE.md`-ben van).

**Menet:** blokkonként bemásolod a promptot (angol VAGY magyar, mindkettő teljes) a ChatGPT-be, csatolod a megadott referenciát, a képet **pontosan a megadott fájlnéven** az `art/inbox/` mappába mented, majd: `python tools/import_art.py`. Az import a helyére teszi, ellenőrzi (arány, levágott szél, sakktábla-hamis átlátszóság), és frissíti az `art/manifest.json`-t. Amíg egy kép hiányzik, a játék helyőrzőt mutat.

Összesen **44 kép**: A: 8, B: 17, C: 19.

## Áttekintő

| # | Fájlnév | Hely | Arány | Háttér |
|---|---|---|---|---|
| A01 | `szabo_kezek_lap.png` | `art/rp/ref/` | 3:2 | sheet |
| A02 | `kovacs_lap.png` | `art/rp/ref/` | 3:2 | sheet |
| A03 | `kovacs_arcok_lap.png` | `art/rp/ref/` | 3:2 | sheet |
| A04 | `kardos_lap.png` | `art/rp/ref/` | 3:2 | sheet |
| A05 | `mirko_lap.png` | `art/rp/ref/` | 3:2 | sheet |
| A06 | `fokos_dezso_lap.png` | `art/rp/ref/` | 3:2 | sheet |
| A07 | `fokos_peter_lap.png` | `art/rp/ref/` | 3:2 | sheet |
| A08 | `ellenor_lap.png` | `art/rp/ref/` | 3:2 | sheet |
| B01 | `kez_pihen.png` | `art/rp/hands/` | 3:2 | transparent |
| B02 | `kez_toll.png` | `art/rp/hands/` | 3:2 | transparent |
| B03 | `kez_cigi.png` | `art/rp/hands/` | 3:2 | transparent |
| B04 | `kez_pecset.png` | `art/rp/hands/` | 3:2 | transparent |
| B05 | `kez_pisztoly.png` | `art/rp/hands/` | 3:2 | transparent |
| B16 | `kez_fegyverkonyv.png` | `art/rp/hands/` | 3:2 | transparent |
| B06 | `kovacs_szaraz.png` | `art/rp/characters/` | 2:3 | transparent |
| B07 | `kovacs_faradt.png` | `art/rp/characters/` | 2:3 | transparent |
| B08 | `kovacs_duhos.png` | `art/rp/characters/` | 2:3 | transparent |
| B09 | `kovacs_nevet.png` | `art/rp/characters/` | 2:3 | transparent |
| B10 | `kovacs_gyaszol.png` | `art/rp/characters/` | 2:3 | transparent |
| B11 | `kardos_ilona_1986.png` | `art/rp/characters/` | 2:3 | transparent |
| B12 | `mirko.png` | `art/rp/characters/` | 2:3 | transparent |
| B13 | `fokos_dezso.png` | `art/rp/characters/` | 1:1 | scene |
| B14 | `fokos_peter.png` | `art/rp/characters/` | 1:1 | scene |
| B15 | `ellenor.png` | `art/rp/characters/` | 2:3 | transparent |
| B17 | `bodone_alak.png` | `art/rp/characters/` | 2:3 | transparent |
| C01 | `fulke_l0_kint.png` | `art/rp/env/fulke/` | 3:2 | scene |
| C02 | `fulke_l1_belso.png` | `art/rp/env/fulke/` | 3:2 | key |
| C03 | `fulke_l2_pult.png` | `art/rp/env/fulke/` | 3:2 | transparent |
| C04 | `ugyelet_l0_kint.png` | `art/rp/env/ugyelet/` | 3:2 | scene |
| C05 | `ugyelet_l1_szoba.png` | `art/rp/env/ugyelet/` | 3:2 | key |
| C06 | `ugyelet_l2_asztal.png` | `art/rp/env/ugyelet/` | 3:2 | transparent |
| C07 | `fegyver_l0_szoba.png` | `art/rp/env/fegyver/` | 3:2 | scene |
| C08 | `fegyver_l0_szoba_nyitva.png` | `art/rp/env/fegyver/` | 3:2 | scene |
| C09 | `fegyver_l2_pult.png` | `art/rp/env/fegyver/` | 3:2 | transparent |
| C10 | `torony_l2_keret.png` | `art/rp/env/torony/` | 3:2 | key |
| C11 | `torony_alap_kozep.png` | `art/rp/env/torony/` | 3:2 | scene |
| C12 | `torony_alap_bal.png` | `art/rp/env/torony/` | 3:2 | scene |
| C13 | `torony_alap_jobb.png` | `art/rp/env/torony/` | 3:2 | scene |
| C14 | `torony_tiszta_kozep.png` | `art/rp/env/torony/` | 3:2 | scene |
| C15 | `torony_tiszta_bal.png` | `art/rp/env/torony/` | 3:2 | scene |
| C16 | `torony_tiszta_jobb.png` | `art/rp/env/torony/` | 3:2 | scene |
| C17 | `torony_eszkalalt_kozep.png` | `art/rp/env/torony/` | 3:2 | scene |
| C18 | `torony_eszkalalt_bal.png` | `art/rp/env/torony/` | 3:2 | scene |
| C19 | `torony_eszkalalt_jobb.png` | `art/rp/env/torony/` | 3:2 | scene |

## A) Karakter-referencialapok – ELŐSZÖR ezek

Ezek a referenciák. Készítsd el, nézd át, hagyd jóvá őket; onnantól minden további képhez a megadott lapot csatold. Szereplőnként külön ChatGPT-beszélgetés. **Erika** csak hang (telefon), portré nem készül róla.

### A01 · Szabó keze – referencialap

- **Cél / hely a játékban:** A kéz minden első személyű képének referenciája.
- **Fájlnév:** `szabo_kezek_lap.png` → `art/rp/ref/szabo_kezek_lap.png`
- **Méretarány:** 3:2 fekvő (1536×1024)
- **Háttér:** referencialap, semleges szürke háttér (nem kerül a játékba)
- **Melléklet a ChatGPT-be:** nincs (ez az első kép ebből)

**Prompt (EN):**

```text
Painterly cinematic realism: a still frame from a dark 1980s Eastern European night film, repainted by hand in oils. Hungarian border crossing, February 1986. Sodium-vapour street lighting (deep amber-orange) against cold green-grey shadows. Wet asphalt and damp, cold winter air. Broken, muted colours (no pure hues); low saturation except the sodium orange. Visible brushwork: tighter and more detailed at the centre of interest, looser and rougher toward the edges of the image. Soft film grain, slightly lifted blacks, gentle halation around light sources. Realistic proportions and anatomy, restrained and quiet mood, slow dread, no gore. No text, no letters, no logos, no watermark, no signature, no frame or border.

Subject: the hands of Captain Gergely Szabó, a Hungarian border guard officer in his early thirties, seen in first person: lean male hands, short clean nails, a faint yellow nicotine stain on the right index and middle fingers, a plain thin gold wedding ring on the left ring finger, a worn steel wristwatch with a plain dial on the left wrist, the cuffs of an olive-grey winter uniform jacket.

Reference sheet of one pair of hands, shown four times side by side: both hands resting palms down; both palms up; the right hand loosely holding a pen; the left hand in a relaxed half-fist showing the watch and wedding ring.

Format: landscape orientation, aspect ratio 3:2 (1536x1024). Reference sheet on a plain, flat, neutral mid-grey background, every view lit identically by the same sodium-orange key light from the upper left and a cold green-grey fill. No text labels, no numbers, no grid lines.
```

**Prompt (HU):**

```text
Festői, filmes realizmus: egy sötét, 1980-as évekbeli kelet-európai éjszakai film egyetlen kockája, kézzel, olajjal átfestve. Magyar határátkelő, 1986. február. Nátriumgőz-lámpák mély borostyán-narancs fénye, hideg zöldesszürke árnyékok. Nedves aszfalt, nyirkos, hideg téli levegő. Tört, tompa színek (nincs tiszta szín); alacsony telítettség, kivéve a nátriumnarancsot. Látható ecsetkezelés: a kép közepén, a lényegnél pontosabb és részletesebb, a kép szélei felé lazább, durvább. Finom filmszemcse, kissé emelt feketék, enyhe fényudvar a fényforrások körül. Valósághű arányok és anatómia, visszafogott, csendes hangulat, lassú rettegés, vér és erőszak nélkül. Nincs felirat, betű, logó, vízjel, aláírás, keret.

Szereplő: Szabó Gergely százados keze, egy harmincas évei elején járó magyar határőrtiszté, első személyből: szikár férfikéz, rövid, tiszta köröm, halvány sárga nikotinfolt a jobb mutató- és középujjon, vékony, sima arany jegygyűrű a bal gyűrűsujjon, kopott acél karóra egyszerű számlappal a bal csuklón, olajzöld-szürke téli egyenruhakabát ujjvége.

Kéz-referencialap, ugyanaz a kézpár négyszer egymás mellett: mindkét kéz tenyérrel lefelé pihen; mindkét tenyér felfelé; a jobb kéz lazán tart egy tollat; a bal kéz laza félökölben, látszik az óra és a jegygyűrű.

Formátum: fekvő, 3:2 képarány (1536×1024). Referencialap sima, egyszínű, semleges középszürke háttéren; minden nézetet ugyanaz a balról felülről jövő nátriumnarancs fő fény és hideg zöldesszürke derítés világít meg. Nincs felirat, szám, rácsvonal.
```

### A02 · Kovács Béla – karakterlap (elöl, félprofil)

- **Cél / hely a játékban:** Kovács minden képének referenciája.
- **Fájlnév:** `kovacs_lap.png` → `art/rp/ref/kovacs_lap.png`
- **Méretarány:** 3:2 fekvő (1536×1024)
- **Háttér:** referencialap, semleges szürke háttér (nem kerül a játékba)
- **Melléklet a ChatGPT-be:** nincs (ez az első kép ebből)

**Prompt (EN):**

```text
Painterly cinematic realism: a still frame from a dark 1980s Eastern European night film, repainted by hand in oils. Hungarian border crossing, February 1986. Sodium-vapour street lighting (deep amber-orange) against cold green-grey shadows. Wet asphalt and damp, cold winter air. Broken, muted colours (no pure hues); low saturation except the sodium orange. Visible brushwork: tighter and more detailed at the centre of interest, looser and rougher toward the edges of the image. Soft film grain, slightly lifted blacks, gentle halation around light sources. Realistic proportions and anatomy, restrained and quiet mood, slow dread, no gore. No text, no letters, no logos, no watermark, no signature, no frame or border.

Subject: Béla Kovács, a 52-year-old Hungarian border guard warrant officer: stocky and broad-shouldered, a weathered ruddy face with deep lines around the eyes, a short grey crew cut thinning on top, a thick greying moustache, heavy-lidded patient grey eyes; olive-grey winter uniform: a wool service sweater with shoulder patches over a shirt and tie, plain subdued shoulder boards with no readable insignia; a flathead screwdriver with a worn red wooden handle always in his breast pocket or turning in his fingers; folded reading glasses in the same pocket.

Character turnaround of the same man, full body, standing side by side: front view and three-quarter view, neutral expression, arms relaxed, the screwdriver visible in the breast pocket.

Format: landscape orientation, aspect ratio 3:2 (1536x1024). Reference sheet on a plain, flat, neutral mid-grey background, every view lit identically by the same sodium-orange key light from the upper left and a cold green-grey fill. No text labels, no numbers, no grid lines.
```

**Prompt (HU):**

```text
Festői, filmes realizmus: egy sötét, 1980-as évekbeli kelet-európai éjszakai film egyetlen kockája, kézzel, olajjal átfestve. Magyar határátkelő, 1986. február. Nátriumgőz-lámpák mély borostyán-narancs fénye, hideg zöldesszürke árnyékok. Nedves aszfalt, nyirkos, hideg téli levegő. Tört, tompa színek (nincs tiszta szín); alacsony telítettség, kivéve a nátriumnarancsot. Látható ecsetkezelés: a kép közepén, a lényegnél pontosabb és részletesebb, a kép szélei felé lazább, durvább. Finom filmszemcse, kissé emelt feketék, enyhe fényudvar a fényforrások körül. Valósághű arányok és anatómia, visszafogott, csendes hangulat, lassú rettegés, vér és erőszak nélkül. Nincs felirat, betű, logó, vízjel, aláírás, keret.

Szereplő: Kovács Béla, 52 éves magyar határőr törzszászlós: zömök, széles vállú, viharvert, pirospozsgás arc, mély ráncok a szeme körül, rövid, felül ritkuló ősz hajú, vastag, őszülő bajusz, nehéz szemhéjú, türelmes szürke szem; olajzöld-szürke téli egyenruha: vállfoltos gyapjú szolgálati pulóver ing és nyakkendő fölött, egyszerű, visszafogott vállap olvasható jelzés nélkül; lapos csavarhúzó kopott piros fanyéllel, mindig a mellzsebében vagy az ujjai között forgatva; összehajtott olvasószemüveg ugyanabban a zsebben.

Karakterlap ugyanarról a férfiról, teljes alak, egymás mellett: elölnézet és félprofil, semleges arc, lazán lógó kar, a csavarhúzó látszik a mellzsebben.

Formátum: fekvő, 3:2 képarány (1536×1024). Referencialap sima, egyszínű, semleges középszürke háttéren; minden nézetet ugyanaz a balról felülről jövő nátriumnarancs fő fény és hideg zöldesszürke derítés világít meg. Nincs felirat, szám, rácsvonal.
```

### A03 · Kovács Béla – arckifejezések (5)

- **Cél / hely a játékban:** Kovács öt hangulatának referenciája (bizalom és történet szerint).
- **Fájlnév:** `kovacs_arcok_lap.png` → `art/rp/ref/kovacs_arcok_lap.png`
- **Méretarány:** 3:2 fekvő (1536×1024)
- **Háttér:** referencialap, semleges szürke háttér (nem kerül a játékba)
- **Melléklet a ChatGPT-be:** kovacs_lap.png (A02, jóváhagyott)

**Prompt (EN):**

```text
Painterly cinematic realism: a still frame from a dark 1980s Eastern European night film, repainted by hand in oils. Hungarian border crossing, February 1986. Sodium-vapour street lighting (deep amber-orange) against cold green-grey shadows. Wet asphalt and damp, cold winter air. Broken, muted colours (no pure hues); low saturation except the sodium orange. Visible brushwork: tighter and more detailed at the centre of interest, looser and rougher toward the edges of the image. Soft film grain, slightly lifted blacks, gentle halation around light sources. Realistic proportions and anatomy, restrained and quiet mood, slow dread, no gore. No text, no letters, no logos, no watermark, no signature, no frame or border.

Subject: Béla Kovács, a 52-year-old Hungarian border guard warrant officer: stocky and broad-shouldered, a weathered ruddy face with deep lines around the eyes, a short grey crew cut thinning on top, a thick greying moustache, heavy-lidded patient grey eyes; olive-grey winter uniform: a wool service sweater with shoulder patches over a shirt and tie, plain subdued shoulder boards with no readable insignia; a flathead screwdriver with a worn red wooden handle always in his breast pocket or turning in his fingers; folded reading glasses in the same pocket.

Expression sheet of the same man: five head-and-shoulders studies in a row, same lighting: (1) dry, deadpan, one eyebrow slightly raised; (2) tired, eyes half closed, shoulders sunk; (3) angry but contained, jaw set, looking straight ahead; (4) laughing, a rare open laugh, eyes creased; (5) grieving, looking down, very still.

Format: landscape orientation, aspect ratio 3:2 (1536x1024). Reference sheet on a plain, flat, neutral mid-grey background, every view lit identically by the same sodium-orange key light from the upper left and a cold green-grey fill. No text labels, no numbers, no grid lines. This is an original fictional character from my own video game; the attached image is a character sheet I generated earlier. Keep the same character design as the attached sheet: same costume, props, hairstyle, colours and painting style.
```

**Prompt (HU):**

```text
Festői, filmes realizmus: egy sötét, 1980-as évekbeli kelet-európai éjszakai film egyetlen kockája, kézzel, olajjal átfestve. Magyar határátkelő, 1986. február. Nátriumgőz-lámpák mély borostyán-narancs fénye, hideg zöldesszürke árnyékok. Nedves aszfalt, nyirkos, hideg téli levegő. Tört, tompa színek (nincs tiszta szín); alacsony telítettség, kivéve a nátriumnarancsot. Látható ecsetkezelés: a kép közepén, a lényegnél pontosabb és részletesebb, a kép szélei felé lazább, durvább. Finom filmszemcse, kissé emelt feketék, enyhe fényudvar a fényforrások körül. Valósághű arányok és anatómia, visszafogott, csendes hangulat, lassú rettegés, vér és erőszak nélkül. Nincs felirat, betű, logó, vízjel, aláírás, keret.

Szereplő: Kovács Béla, 52 éves magyar határőr törzszászlós: zömök, széles vállú, viharvert, pirospozsgás arc, mély ráncok a szeme körül, rövid, felül ritkuló ősz hajú, vastag, őszülő bajusz, nehéz szemhéjú, türelmes szürke szem; olajzöld-szürke téli egyenruha: vállfoltos gyapjú szolgálati pulóver ing és nyakkendő fölött, egyszerű, visszafogott vállap olvasható jelzés nélkül; lapos csavarhúzó kopott piros fanyéllel, mindig a mellzsebében vagy az ujjai között forgatva; összehajtott olvasószemüveg ugyanabban a zsebben.

Arckifejezés-lap ugyanarról a férfiról: öt fej-váll tanulmány egy sorban, azonos fénnyel: (1) száraz, rezzenéstelen, egyik szemöldöke kissé felhúzva; (2) fáradt, félig lehunyt szem, beesett váll; (3) dühös, de visszafogott, összeszorított állkapocs, egyenesen előre néz; (4) nevet, ritka, nyílt nevetés, ráncba szaladt szem; (5) gyászol, lefelé néz, egészen mozdulatlan.

Formátum: fekvő, 3:2 képarány (1536×1024). Referencialap sima, egyszínű, semleges középszürke háttéren; minden nézetet ugyanaz a balról felülről jövő nátriumnarancs fő fény és hideg zöldesszürke derítés világít meg. Nincs felirat, szám, rácsvonal. Ez egy kitalált szereplő a saját videojátékomból; a csatolt kép egy korábban generált karakterlap. Tartsd meg a csatolt lap szerinti karaktertervet: ugyanaz a ruha, kellék, frizura, színek és festésmód.
```

### A04 · Kardos Ilona – karakterlap

- **Cél / hely a játékban:** Kardos Ilona referenciája (1. éj).
- **Fájlnév:** `kardos_lap.png` → `art/rp/ref/kardos_lap.png`
- **Méretarány:** 3:2 fekvő (1536×1024)
- **Háttér:** referencialap, semleges szürke háttér (nem kerül a játékba)
- **Melléklet a ChatGPT-be:** art/characters/kardos_ilona.png (az R2-portré; ugyanaz az arc, sál, szemüveg)

**Prompt (EN):**

```text
Painterly cinematic realism: a still frame from a dark 1980s Eastern European night film, repainted by hand in oils. Hungarian border crossing, February 1986. Sodium-vapour street lighting (deep amber-orange) against cold green-grey shadows. Wet asphalt and damp, cold winter air. Broken, muted colours (no pure hues); low saturation except the sodium orange. Visible brushwork: tighter and more detailed at the centre of interest, looser and rougher toward the edges of the image. Soft film grain, slightly lifted blacks, gentle halation around light sources. Realistic proportions and anatomy, restrained and quiet mood, slow dread, no gore. No text, no letters, no logos, no watermark, no signature, no frame or border.

Subject: Ilona Kardos, a stern village schoolteacher who looks exactly as she did in 1978 and has not aged a day: thin, about sixty, with an unnaturally straight, too-still posture; grey hair pinned in a loose bun with stray strands, round black-rimmed glasses, a long hand-knitted red wool scarf wound around her neck, a buttoned olive-grey wool coat, a worn brown leather briefcase held in both hands.

Character sheet of the same woman: on the left full body front view and three-quarter view; on the right three head-and-shoulders expressions: a polite, slightly frozen smile; stern and impatient; a blank stare held a moment too long.

Format: landscape orientation, aspect ratio 3:2 (1536x1024). Reference sheet on a plain, flat, neutral mid-grey background, every view lit identically by the same sodium-orange key light from the upper left and a cold green-grey fill. No text labels, no numbers, no grid lines. This is an original fictional character from my own video game; the attached image is a character sheet I generated earlier. Keep the same character design as the attached sheet: same costume, props, hairstyle, colours and painting style.
```

**Prompt (HU):**

```text
Festői, filmes realizmus: egy sötét, 1980-as évekbeli kelet-európai éjszakai film egyetlen kockája, kézzel, olajjal átfestve. Magyar határátkelő, 1986. február. Nátriumgőz-lámpák mély borostyán-narancs fénye, hideg zöldesszürke árnyékok. Nedves aszfalt, nyirkos, hideg téli levegő. Tört, tompa színek (nincs tiszta szín); alacsony telítettség, kivéve a nátriumnarancsot. Látható ecsetkezelés: a kép közepén, a lényegnél pontosabb és részletesebb, a kép szélei felé lazább, durvább. Finom filmszemcse, kissé emelt feketék, enyhe fényudvar a fényforrások körül. Valósághű arányok és anatómia, visszafogott, csendes hangulat, lassú rettegés, vér és erőszak nélkül. Nincs felirat, betű, logó, vízjel, aláírás, keret.

Szereplő: Kardos Ilona, szigorú falusi tanítónő, aki pontosan úgy néz ki, mint 1978-ban, egy napot sem öregedett: vékony, hatvan körüli, természetellenesen egyenes, túl mozdulatlan tartás; laza kontyba tűzött ősz haj kilógó tincsekkel, kerek, fekete keretes szemüveg, hosszú, kézzel kötött piros gyapjúsál a nyaka köré tekerve, begombolt olajzöld-szürke gyapjúkabát, kopott barna bőr aktatáska két kézben.

Karakterlap ugyanarról a nőről: balra teljes alak elölnézetben és félprofilban; jobbra három fej-váll arckifejezés: udvarias, kissé megfagyott mosoly; szigorú, türelmetlen; egy pillanattal túl hosszan kitartott üres tekintet.

Formátum: fekvő, 3:2 képarány (1536×1024). Referencialap sima, egyszínű, semleges középszürke háttéren; minden nézetet ugyanaz a balról felülről jövő nátriumnarancs fő fény és hideg zöldesszürke derítés világít meg. Nincs felirat, szám, rácsvonal. Ez egy kitalált szereplő a saját videojátékomból; a csatolt kép egy korábban generált karakterlap. Tartsd meg a csatolt lap szerinti karaktertervet: ugyanaz a ruha, kellék, frizura, színek és festésmód.
```

### A05 · Mirko – karakterlap

- **Cél / hely a játékban:** Mirko referenciája (2. éjtől).
- **Fájlnév:** `mirko_lap.png` → `art/rp/ref/mirko_lap.png`
- **Méretarány:** 3:2 fekvő (1536×1024)
- **Háttér:** referencialap, semleges szürke háttér (nem kerül a játékba)
- **Melléklet a ChatGPT-be:** nincs (ez az első kép ebből)

**Prompt (EN):**

```text
Painterly cinematic realism: a still frame from a dark 1980s Eastern European night film, repainted by hand in oils. Hungarian border crossing, February 1986. Sodium-vapour street lighting (deep amber-orange) against cold green-grey shadows. Wet asphalt and damp, cold winter air. Broken, muted colours (no pure hues); low saturation except the sodium orange. Visible brushwork: tighter and more detailed at the centre of interest, looser and rougher toward the edges of the image. Soft film grain, slightly lifted blacks, gentle halation around light sources. Realistic proportions and anatomy, restrained and quiet mood, slow dread, no gore. No text, no letters, no logos, no watermark, no signature, no frame or border.

Subject: Mirko, a cheerful Yugoslav long-haul truck driver around forty: thick dark curly hair, a full dark moustache, warm laugh lines, a big easy grin; a faded denim jacket with a sheepskin collar over a checked flannel shirt, a cigarette tucked behind one ear, a cassette tape peeking out of the chest pocket.

Character sheet of the same man: on the left full body front view and three-quarter view; on the right three head-and-shoulders expressions: a big grin; innocent 'who, me?' with raised palms; a sly, conspiratorial half-smile.

Format: landscape orientation, aspect ratio 3:2 (1536x1024). Reference sheet on a plain, flat, neutral mid-grey background, every view lit identically by the same sodium-orange key light from the upper left and a cold green-grey fill. No text labels, no numbers, no grid lines.
```

**Prompt (HU):**

```text
Festői, filmes realizmus: egy sötét, 1980-as évekbeli kelet-európai éjszakai film egyetlen kockája, kézzel, olajjal átfestve. Magyar határátkelő, 1986. február. Nátriumgőz-lámpák mély borostyán-narancs fénye, hideg zöldesszürke árnyékok. Nedves aszfalt, nyirkos, hideg téli levegő. Tört, tompa színek (nincs tiszta szín); alacsony telítettség, kivéve a nátriumnarancsot. Látható ecsetkezelés: a kép közepén, a lényegnél pontosabb és részletesebb, a kép szélei felé lazább, durvább. Finom filmszemcse, kissé emelt feketék, enyhe fényudvar a fényforrások körül. Valósághű arányok és anatómia, visszafogott, csendes hangulat, lassú rettegés, vér és erőszak nélkül. Nincs felirat, betű, logó, vízjel, aláírás, keret.

Szereplő: Mirko, jókedvű jugoszláv kamionsofőr, negyven körül: sűrű, sötét, göndör haj, dús sötét bajusz, meleg nevetőráncok, széles, könnyed vigyor; kifakult farmerdzseki báránybunda gallérral kockás flanelling fölött, egy szál cigaretta a füle mögé tűzve, a mellzsebéből egy magnókazetta kandikál ki.

Karakterlap ugyanarról a férfiról: balra teljes alak elölnézetben és félprofilban; jobbra három fej-váll arckifejezés: széles vigyor; ártatlan „ki, én?” felemelt tenyérrel; ravasz, cinkos félmosoly.

Formátum: fekvő, 3:2 képarány (1536×1024). Referencialap sima, egyszínű, semleges középszürke háttéren; minden nézetet ugyanaz a balról felülről jövő nátriumnarancs fő fény és hideg zöldesszürke derítés világít meg. Nincs felirat, szám, rácsvonal.
```

### A06 · Fokos 2511 – Dezső karakterlap

- **Cél / hely a játékban:** Dezső referenciája (rádió).
- **Fájlnév:** `fokos_dezso_lap.png` → `art/rp/ref/fokos_dezso_lap.png`
- **Méretarány:** 3:2 fekvő (1536×1024)
- **Háttér:** referencialap, semleges szürke háttér (nem kerül a játékba)
- **Melléklet a ChatGPT-be:** nincs (ez az első kép ebből)

**Prompt (EN):**

```text
Painterly cinematic realism: a still frame from a dark 1980s Eastern European night film, repainted by hand in oils. Hungarian border crossing, February 1986. Sodium-vapour street lighting (deep amber-orange) against cold green-grey shadows. Wet asphalt and damp, cold winter air. Broken, muted colours (no pure hues); low saturation except the sodium orange. Visible brushwork: tighter and more detailed at the centre of interest, looser and rougher toward the edges of the image. Soft film grain, slightly lifted blacks, gentle halation around light sources. Realistic proportions and anatomy, restrained and quiet mood, slow dread, no gore. No text, no letters, no logos, no watermark, no signature, no frame or border.

Subject: Dezső, the older half of the border guard patrol 'Fokos 2511': mid-forties, heavy-set, slow and calm, a broad wind-burnt face from the Great Hungarian Plain, a drooping moustache, small patient eyes; a grey-green winter uniform greatcoat, a fur winter cap with the ear flaps tied up.

Character sheet of the same man: on the left full body front view and three-quarter view; on the right three head-and-shoulders expressions: calm, about to deliver a slow country saying; annoyed at his partner, eyes rolled sideways; serious and formal while reporting on the radio.

Format: landscape orientation, aspect ratio 3:2 (1536x1024). Reference sheet on a plain, flat, neutral mid-grey background, every view lit identically by the same sodium-orange key light from the upper left and a cold green-grey fill. No text labels, no numbers, no grid lines.
```

**Prompt (HU):**

```text
Festői, filmes realizmus: egy sötét, 1980-as évekbeli kelet-európai éjszakai film egyetlen kockája, kézzel, olajjal átfestve. Magyar határátkelő, 1986. február. Nátriumgőz-lámpák mély borostyán-narancs fénye, hideg zöldesszürke árnyékok. Nedves aszfalt, nyirkos, hideg téli levegő. Tört, tompa színek (nincs tiszta szín); alacsony telítettség, kivéve a nátriumnarancsot. Látható ecsetkezelés: a kép közepén, a lényegnél pontosabb és részletesebb, a kép szélei felé lazább, durvább. Finom filmszemcse, kissé emelt feketék, enyhe fényudvar a fényforrások körül. Valósághű arányok és anatómia, visszafogott, csendes hangulat, lassú rettegés, vér és erőszak nélkül. Nincs felirat, betű, logó, vízjel, aláírás, keret.

Szereplő: Dezső, a „Fokos 2511” határőr-járőr idősebb fele: negyvenes évei közepén, testes, lassú és nyugodt, széles, szélcserzett alföldi arc, lecsüngő bajusz, kicsi, türelmes szem; szürkészöld téli egyenruha-köpeny, felkötött fülvédős szőrmesapka.

Karakterlap ugyanarról a férfiról: balra teljes alak elölnézetben és félprofilban; jobbra három fej-váll arckifejezés: nyugodt, épp egy lassú alföldi mondásba kezd; bosszús a társára, oldalra forgatott szem; komoly, hivatalos, ahogy rádión jelent.

Formátum: fekvő, 3:2 képarány (1536×1024). Referencialap sima, egyszínű, semleges középszürke háttéren; minden nézetet ugyanaz a balról felülről jövő nátriumnarancs fő fény és hideg zöldesszürke derítés világít meg. Nincs felirat, szám, rácsvonal.
```

### A07 · Fokos 2511 – Péter karakterlap

- **Cél / hely a játékban:** Péter referenciája (rádió).
- **Fájlnév:** `fokos_peter_lap.png` → `art/rp/ref/fokos_peter_lap.png`
- **Méretarány:** 3:2 fekvő (1536×1024)
- **Háttér:** referencialap, semleges szürke háttér (nem kerül a játékba)
- **Melléklet a ChatGPT-be:** nincs (ez az első kép ebből)

**Prompt (EN):**

```text
Painterly cinematic realism: a still frame from a dark 1980s Eastern European night film, repainted by hand in oils. Hungarian border crossing, February 1986. Sodium-vapour street lighting (deep amber-orange) against cold green-grey shadows. Wet asphalt and damp, cold winter air. Broken, muted colours (no pure hues); low saturation except the sodium orange. Visible brushwork: tighter and more detailed at the centre of interest, looser and rougher toward the edges of the image. Soft film grain, slightly lifted blacks, gentle halation around light sources. Realistic proportions and anatomy, restrained and quiet mood, slow dread, no gore. No text, no letters, no logos, no watermark, no signature, no frame or border.

Subject: Péter, the younger half of the border guard patrol 'Fokos 2511': mid-twenties, thin and restless, sharp nervous features, clean-shaven, quick eyes, a Budapest city boy; the same grey-green winter greatcoat worn carelessly open at the collar, fur cap pushed back on his head.

Character sheet of the same young man: on the left full body front view and three-quarter view; on the right three head-and-shoulders expressions: talking fast with a raised finger; exasperated, palm to forehead; suddenly uneasy, looking over his shoulder.

Format: landscape orientation, aspect ratio 3:2 (1536x1024). Reference sheet on a plain, flat, neutral mid-grey background, every view lit identically by the same sodium-orange key light from the upper left and a cold green-grey fill. No text labels, no numbers, no grid lines.
```

**Prompt (HU):**

```text
Festői, filmes realizmus: egy sötét, 1980-as évekbeli kelet-európai éjszakai film egyetlen kockája, kézzel, olajjal átfestve. Magyar határátkelő, 1986. február. Nátriumgőz-lámpák mély borostyán-narancs fénye, hideg zöldesszürke árnyékok. Nedves aszfalt, nyirkos, hideg téli levegő. Tört, tompa színek (nincs tiszta szín); alacsony telítettség, kivéve a nátriumnarancsot. Látható ecsetkezelés: a kép közepén, a lényegnél pontosabb és részletesebb, a kép szélei felé lazább, durvább. Finom filmszemcse, kissé emelt feketék, enyhe fényudvar a fényforrások körül. Valósághű arányok és anatómia, visszafogott, csendes hangulat, lassú rettegés, vér és erőszak nélkül. Nincs felirat, betű, logó, vízjel, aláírás, keret.

Szereplő: Péter, a „Fokos 2511” határőr-járőr fiatalabb fele: húszas évei közepén, vékony, nyugtalan, éles, ideges vonások, borotvált arc, gyors szem, pesti fiú; ugyanaz a szürkészöld téli köpeny, hanyagul nyitott gallérral, a szőrmesapka hátratolva.

Karakterlap ugyanarról a fiatal férfiról: balra teljes alak elölnézetben és félprofilban; jobbra három fej-váll arckifejezés: hadar, felemelt mutatóujjal; elkeseredett, tenyér a homlokán; hirtelen nyugtalan, hátranéz a válla fölött.

Formátum: fekvő, 3:2 képarány (1536×1024). Referencialap sima, egyszínű, semleges középszürke háttéren; minden nézetet ugyanaz a balról felülről jövő nátriumnarancs fő fény és hideg zöldesszürke derítés világít meg. Nincs felirat, szám, rácsvonal.
```

### A08 · Az Osztály-ellenőr – karakterlap

- **Cél / hely a játékban:** Az ellenőr referenciája (4. reggel, ellenőrzés).
- **Fájlnév:** `ellenor_lap.png` → `art/rp/ref/ellenor_lap.png`
- **Méretarány:** 3:2 fekvő (1536×1024)
- **Háttér:** referencialap, semleges szürke háttér (nem kerül a játékba)
- **Melléklet a ChatGPT-be:** art/characters/zold_kabatos.png (az R2-portré)

**Prompt (EN):**

```text
Painterly cinematic realism: a still frame from a dark 1980s Eastern European night film, repainted by hand in oils. Hungarian border crossing, February 1986. Sodium-vapour street lighting (deep amber-orange) against cold green-grey shadows. Wet asphalt and damp, cold winter air. Broken, muted colours (no pure hues); low saturation except the sodium orange. Visible brushwork: tighter and more detailed at the centre of interest, looser and rougher toward the edges of the image. Soft film grain, slightly lifted blacks, gentle halation around light sources. Realistic proportions and anatomy, restrained and quiet mood, slow dread, no gore. No text, no letters, no logos, no watermark, no signature, no frame or border.

Subject: the Inspector of the Isolated Department: a tall, perfectly still figure in a long dark green leather official's coat with the collar turned up and a dark fedora; where the face should be there is only deep shadow under the brim and an empty collar: no face is ever visible, no eyes, no features; black leather gloves holding a clipboard with blank papers.

Character sheet of the same figure: full body front view and three-quarter view, plus three head studies from slightly different angles (front, three-quarter, low angle). In every view the face is only shadow: it never resolves into features, whatever the angle.

Format: landscape orientation, aspect ratio 3:2 (1536x1024). Reference sheet on a plain, flat, neutral mid-grey background, every view lit identically by the same sodium-orange key light from the upper left and a cold green-grey fill. No text labels, no numbers, no grid lines. This is an original fictional character from my own video game; the attached image is a character sheet I generated earlier. Keep the same character design as the attached sheet: same costume, props, hairstyle, colours and painting style.
```

**Prompt (HU):**

```text
Festői, filmes realizmus: egy sötét, 1980-as évekbeli kelet-európai éjszakai film egyetlen kockája, kézzel, olajjal átfestve. Magyar határátkelő, 1986. február. Nátriumgőz-lámpák mély borostyán-narancs fénye, hideg zöldesszürke árnyékok. Nedves aszfalt, nyirkos, hideg téli levegő. Tört, tompa színek (nincs tiszta szín); alacsony telítettség, kivéve a nátriumnarancsot. Látható ecsetkezelés: a kép közepén, a lényegnél pontosabb és részletesebb, a kép szélei felé lazább, durvább. Finom filmszemcse, kissé emelt feketék, enyhe fényudvar a fényforrások körül. Valósághű arányok és anatómia, visszafogott, csendes hangulat, lassú rettegés, vér és erőszak nélkül. Nincs felirat, betű, logó, vízjel, aláírás, keret.

Szereplő: az Elkülönített Osztály ellenőre: magas, tökéletesen mozdulatlan alak hosszú, sötétzöld hivatali bőrkabátban, felhajtott gallérral, sötét kalapban; ahol az arcnak kellene lennie, ott csak mély árnyék van a karima alatt és egy üres gallér: arc soha nem látszik, se szem, se vonás; fekete bőrkesztyűs kéz, benne írótábla üres lapokkal.

Karakterlap ugyanarról az alakról: teljes alak elölnézetben és félprofilban, plusz három fejtanulmány kissé eltérő szögből (elöl, félprofil, alulról). Minden nézetben az arc csak árnyék: semmilyen szögből nem áll össze vonásokká.

Formátum: fekvő, 3:2 képarány (1536×1024). Referencialap sima, egyszínű, semleges középszürke háttéren; minden nézetet ugyanaz a balról felülről jövő nátriumnarancs fő fény és hideg zöldesszürke derítés világít meg. Nincs felirat, szám, rácsvonal. Ez egy kitalált szereplő a saját videojátékomból; a csatolt kép egy korábban generált karakterlap. Tartsd meg a csatolt lap szerinti karaktertervet: ugyanaz a ruha, kellék, frizura, színek és festésmód.
```

## B) Szereplők a játékba

A jóváhagyott lapokkal. Az átlátszó hátterűeket az import kivágja/ellenőrzi.

### B01 · Szabó keze – pihen

- **Cél / hely a játékban:** Fülke és ügyelet: alapállás, a két kéz a pult szélén.
- **Fájlnév:** `kez_pihen.png` → `art/rp/hands/kez_pihen.png`
- **Méretarány:** 3:2 fekvő (1536×1024)
- **Háttér:** átlátszó (PNG alfa); ha nem megy: tiszta zöld #00FF00 háttér, az import kivágja; széle: balra, jobbra, alul kifuthat
- **Melléklet a ChatGPT-be:** szabo_kezek_lap.png (A01)

**Prompt (EN):**

```text
Painterly cinematic realism: a still frame from a dark 1980s Eastern European night film, repainted by hand in oils. Hungarian border crossing, February 1986. Sodium-vapour street lighting (deep amber-orange) against cold green-grey shadows. Wet asphalt and damp, cold winter air. Broken, muted colours (no pure hues); low saturation except the sodium orange. Visible brushwork: tighter and more detailed at the centre of interest, looser and rougher toward the edges of the image. Soft film grain, slightly lifted blacks, gentle halation around light sources. Realistic proportions and anatomy, restrained and quiet mood, slow dread, no gore. No text, no letters, no logos, no watermark, no signature, no frame or border.

Subject: the hands of Captain Gergely Szabó, a Hungarian border guard officer in his early thirties, seen in first person: lean male hands, short clean nails, a faint yellow nicotine stain on the right index and middle fingers, a plain thin gold wedding ring on the left ring finger, a worn steel wristwatch with a plain dial on the left wrist, the cuffs of an olive-grey winter uniform jacket.

First-person view looking down: both hands resting on an unseen desk edge, entering the image from the bottom, relaxed, slightly cold. Warm desk-lamp light from the upper left, cold green bounce from below.

Format: landscape orientation, aspect ratio 3:2 (1536x1024). Background: a perfectly flat, pure chroma green (#00FF00) with no shading, no gradient, no floor shadow, no backdrop, and no green reflected on the subject. Not white, not transparent, not a checkerboard. The subject may run off the left, right and bottom edges only; keep a clear empty margin at every other edge. This is an original fictional character from my own video game; the attached image is a character sheet I generated earlier. Keep the same character design as the attached sheet: same costume, props, hairstyle, colours and painting style.
```

**Prompt (HU):**

```text
Festői, filmes realizmus: egy sötét, 1980-as évekbeli kelet-európai éjszakai film egyetlen kockája, kézzel, olajjal átfestve. Magyar határátkelő, 1986. február. Nátriumgőz-lámpák mély borostyán-narancs fénye, hideg zöldesszürke árnyékok. Nedves aszfalt, nyirkos, hideg téli levegő. Tört, tompa színek (nincs tiszta szín); alacsony telítettség, kivéve a nátriumnarancsot. Látható ecsetkezelés: a kép közepén, a lényegnél pontosabb és részletesebb, a kép szélei felé lazább, durvább. Finom filmszemcse, kissé emelt feketék, enyhe fényudvar a fényforrások körül. Valósághű arányok és anatómia, visszafogott, csendes hangulat, lassú rettegés, vér és erőszak nélkül. Nincs felirat, betű, logó, vízjel, aláírás, keret.

Szereplő: Szabó Gergely százados keze, egy harmincas évei elején járó magyar határőrtiszté, első személyből: szikár férfikéz, rövid, tiszta köröm, halvány sárga nikotinfolt a jobb mutató- és középujjon, vékony, sima arany jegygyűrű a bal gyűrűsujjon, kopott acél karóra egyszerű számlappal a bal csuklón, olajzöld-szürke téli egyenruhakabát ujjvége.

Első személyű nézet lefelé: a két kéz egy nem látszó asztal szélén pihen, a kép aljáról nyúlik be, lazán, kissé fázósan. Meleg asztali lámpafény balról felülről, hideg zöldes derítés alulról.

Formátum: fekvő, 3:2 képarány (1536×1024). Háttér: tökéletesen egyszínű, tiszta zöld (#00FF00), árnyalás és színátmenet nélkül, padlóárnyék és háttérfal nélkül, a témán ne legyen zöld visszaverődés. Ne fehér, ne átlátszó, ne sakktábla. A téma csak a bal, a jobb és az alsó szélen futhat ki a képből; a többi szélnél maradjon üres sáv. Ez egy kitalált szereplő a saját videojátékomból; a csatolt kép egy korábban generált karakterlap. Tartsd meg a csatolt lap szerinti karaktertervet: ugyanaz a ruha, kellék, frizura, színek és festésmód.
```

### B02 · Szabó keze – toll

- **Cél / hely a játékban:** Jelentés és fegyverkönyv: aláírás, kitöltés.
- **Fájlnév:** `kez_toll.png` → `art/rp/hands/kez_toll.png`
- **Méretarány:** 3:2 fekvő (1536×1024)
- **Háttér:** átlátszó (PNG alfa); ha nem megy: tiszta zöld #00FF00 háttér, az import kivágja; széle: balra, jobbra, alul kifuthat
- **Melléklet a ChatGPT-be:** szabo_kezek_lap.png (A01)

**Prompt (EN):**

```text
Painterly cinematic realism: a still frame from a dark 1980s Eastern European night film, repainted by hand in oils. Hungarian border crossing, February 1986. Sodium-vapour street lighting (deep amber-orange) against cold green-grey shadows. Wet asphalt and damp, cold winter air. Broken, muted colours (no pure hues); low saturation except the sodium orange. Visible brushwork: tighter and more detailed at the centre of interest, looser and rougher toward the edges of the image. Soft film grain, slightly lifted blacks, gentle halation around light sources. Realistic proportions and anatomy, restrained and quiet mood, slow dread, no gore. No text, no letters, no logos, no watermark, no signature, no frame or border.

Subject: the hands of Captain Gergely Szabó, a Hungarian border guard officer in his early thirties, seen in first person: lean male hands, short clean nails, a faint yellow nicotine stain on the right index and middle fingers, a plain thin gold wedding ring on the left ring finger, a worn steel wristwatch with a plain dial on the left wrist, the cuffs of an olive-grey winter uniform jacket.

First-person view: the right hand holding a plain dark ballpoint pen as if about to sign, the left hand flat holding down an unseen sheet; both enter from the bottom edge. Warm desk-lamp light from the upper left.

Format: landscape orientation, aspect ratio 3:2 (1536x1024). Background: a perfectly flat, pure chroma green (#00FF00) with no shading, no gradient, no floor shadow, no backdrop, and no green reflected on the subject. Not white, not transparent, not a checkerboard. The subject may run off the left, right and bottom edges only; keep a clear empty margin at every other edge. This is an original fictional character from my own video game; the attached image is a character sheet I generated earlier. Keep the same character design as the attached sheet: same costume, props, hairstyle, colours and painting style.
```

**Prompt (HU):**

```text
Festői, filmes realizmus: egy sötét, 1980-as évekbeli kelet-európai éjszakai film egyetlen kockája, kézzel, olajjal átfestve. Magyar határátkelő, 1986. február. Nátriumgőz-lámpák mély borostyán-narancs fénye, hideg zöldesszürke árnyékok. Nedves aszfalt, nyirkos, hideg téli levegő. Tört, tompa színek (nincs tiszta szín); alacsony telítettség, kivéve a nátriumnarancsot. Látható ecsetkezelés: a kép közepén, a lényegnél pontosabb és részletesebb, a kép szélei felé lazább, durvább. Finom filmszemcse, kissé emelt feketék, enyhe fényudvar a fényforrások körül. Valósághű arányok és anatómia, visszafogott, csendes hangulat, lassú rettegés, vér és erőszak nélkül. Nincs felirat, betű, logó, vízjel, aláírás, keret.

Szereplő: Szabó Gergely százados keze, egy harmincas évei elején járó magyar határőrtiszté, első személyből: szikár férfikéz, rövid, tiszta köröm, halvány sárga nikotinfolt a jobb mutató- és középujjon, vékony, sima arany jegygyűrű a bal gyűrűsujjon, kopott acél karóra egyszerű számlappal a bal csuklón, olajzöld-szürke téli egyenruhakabát ujjvége.

Első személyű nézet: a jobb kéz egyszerű sötét golyóstollat tart, mintha épp aláírna, a bal kéz laposan leszorít egy nem látszó lapot; mindkettő a kép aljáról nyúlik be. Meleg asztali lámpafény balról felülről.

Formátum: fekvő, 3:2 képarány (1536×1024). Háttér: tökéletesen egyszínű, tiszta zöld (#00FF00), árnyalás és színátmenet nélkül, padlóárnyék és háttérfal nélkül, a témán ne legyen zöld visszaverődés. Ne fehér, ne átlátszó, ne sakktábla. A téma csak a bal, a jobb és az alsó szélen futhat ki a képből; a többi szélnél maradjon üres sáv. Ez egy kitalált szereplő a saját videojátékomból; a csatolt kép egy korábban generált karakterlap. Tartsd meg a csatolt lap szerinti karaktertervet: ugyanaz a ruha, kellék, frizura, színek és festésmód.
```

### B03 · Szabó keze – cigaretta

- **Cél / hely a játékban:** Cigiszünet, Kováccsal közös cigi.
- **Fájlnév:** `kez_cigi.png` → `art/rp/hands/kez_cigi.png`
- **Méretarány:** 3:2 fekvő (1536×1024)
- **Háttér:** átlátszó (PNG alfa); ha nem megy: tiszta zöld #00FF00 háttér, az import kivágja; széle: balra, jobbra, alul kifuthat
- **Melléklet a ChatGPT-be:** szabo_kezek_lap.png (A01)

**Prompt (EN):**

```text
Painterly cinematic realism: a still frame from a dark 1980s Eastern European night film, repainted by hand in oils. Hungarian border crossing, February 1986. Sodium-vapour street lighting (deep amber-orange) against cold green-grey shadows. Wet asphalt and damp, cold winter air. Broken, muted colours (no pure hues); low saturation except the sodium orange. Visible brushwork: tighter and more detailed at the centre of interest, looser and rougher toward the edges of the image. Soft film grain, slightly lifted blacks, gentle halation around light sources. Realistic proportions and anatomy, restrained and quiet mood, slow dread, no gore. No text, no letters, no logos, no watermark, no signature, no frame or border.

Subject: the hands of Captain Gergely Szabó, a Hungarian border guard officer in his early thirties, seen in first person: lean male hands, short clean nails, a faint yellow nicotine stain on the right index and middle fingers, a plain thin gold wedding ring on the left ring finger, a worn steel wristwatch with a plain dial on the left wrist, the cuffs of an olive-grey winter uniform jacket.

First-person view: the right hand holding a lit filterless cigarette between index and middle finger, a thin thread of smoke rising, the left hand resting; both enter from the bottom edge. Cold night light with a small warm glow from the ember.

Format: landscape orientation, aspect ratio 3:2 (1536x1024). Background: a perfectly flat, pure chroma green (#00FF00) with no shading, no gradient, no floor shadow, no backdrop, and no green reflected on the subject. Not white, not transparent, not a checkerboard. The subject may run off the left, right and bottom edges only; keep a clear empty margin at every other edge. This is an original fictional character from my own video game; the attached image is a character sheet I generated earlier. Keep the same character design as the attached sheet: same costume, props, hairstyle, colours and painting style.
```

**Prompt (HU):**

```text
Festői, filmes realizmus: egy sötét, 1980-as évekbeli kelet-európai éjszakai film egyetlen kockája, kézzel, olajjal átfestve. Magyar határátkelő, 1986. február. Nátriumgőz-lámpák mély borostyán-narancs fénye, hideg zöldesszürke árnyékok. Nedves aszfalt, nyirkos, hideg téli levegő. Tört, tompa színek (nincs tiszta szín); alacsony telítettség, kivéve a nátriumnarancsot. Látható ecsetkezelés: a kép közepén, a lényegnél pontosabb és részletesebb, a kép szélei felé lazább, durvább. Finom filmszemcse, kissé emelt feketék, enyhe fényudvar a fényforrások körül. Valósághű arányok és anatómia, visszafogott, csendes hangulat, lassú rettegés, vér és erőszak nélkül. Nincs felirat, betű, logó, vízjel, aláírás, keret.

Szereplő: Szabó Gergely százados keze, egy harmincas évei elején járó magyar határőrtiszté, első személyből: szikár férfikéz, rövid, tiszta köröm, halvány sárga nikotinfolt a jobb mutató- és középujjon, vékony, sima arany jegygyűrű a bal gyűrűsujjon, kopott acél karóra egyszerű számlappal a bal csuklón, olajzöld-szürke téli egyenruhakabát ujjvége.

Első személyű nézet: a jobb kéz mutató- és középujja között égő, filter nélküli cigaretta, vékony füstszál száll fel belőle, a bal kéz pihen; mindkettő a kép aljáról nyúlik be. Hideg éjszakai fény, a parázs kis meleg fényével.

Formátum: fekvő, 3:2 képarány (1536×1024). Háttér: tökéletesen egyszínű, tiszta zöld (#00FF00), árnyalás és színátmenet nélkül, padlóárnyék és háttérfal nélkül, a témán ne legyen zöld visszaverődés. Ne fehér, ne átlátszó, ne sakktábla. A téma csak a bal, a jobb és az alsó szélen futhat ki a képből; a többi szélnél maradjon üres sáv. Ez egy kitalált szereplő a saját videojátékomból; a csatolt kép egy korábban generált karakterlap. Tartsd meg a csatolt lap szerinti karaktertervet: ugyanaz a ruha, kellék, frizura, színek és festésmód.
```

### B04 · Szabó keze – pecsét

- **Cél / hely a játékban:** Pecsételés (a lenyomatot a shader rajzolja, a kéz csak tart).
- **Fájlnév:** `kez_pecset.png` → `art/rp/hands/kez_pecset.png`
- **Méretarány:** 3:2 fekvő (1536×1024)
- **Háttér:** átlátszó (PNG alfa); ha nem megy: tiszta zöld #00FF00 háttér, az import kivágja; széle: balra, jobbra, alul kifuthat
- **Melléklet a ChatGPT-be:** szabo_kezek_lap.png (A01)

**Prompt (EN):**

```text
Painterly cinematic realism: a still frame from a dark 1980s Eastern European night film, repainted by hand in oils. Hungarian border crossing, February 1986. Sodium-vapour street lighting (deep amber-orange) against cold green-grey shadows. Wet asphalt and damp, cold winter air. Broken, muted colours (no pure hues); low saturation except the sodium orange. Visible brushwork: tighter and more detailed at the centre of interest, looser and rougher toward the edges of the image. Soft film grain, slightly lifted blacks, gentle halation around light sources. Realistic proportions and anatomy, restrained and quiet mood, slow dread, no gore. No text, no letters, no logos, no watermark, no signature, no frame or border.

Subject: the hands of Captain Gergely Szabó, a Hungarian border guard officer in his early thirties, seen in first person: lean male hands, short clean nails, a faint yellow nicotine stain on the right index and middle fingers, a plain thin gold wedding ring on the left ring finger, a worn steel wristwatch with a plain dial on the left wrist, the cuffs of an olive-grey winter uniform jacket.

First-person view: the right hand gripping the turned wooden handle of an office rubber stamp, held upright just above an unseen paper, the rubber face pointing down and not visible; the left hand steadying the paper. Both enter from the bottom edge. Warm desk-lamp light from the upper left.

Format: landscape orientation, aspect ratio 3:2 (1536x1024). Background: a perfectly flat, pure chroma green (#00FF00) with no shading, no gradient, no floor shadow, no backdrop, and no green reflected on the subject. Not white, not transparent, not a checkerboard. The subject may run off the left, right and bottom edges only; keep a clear empty margin at every other edge. This is an original fictional character from my own video game; the attached image is a character sheet I generated earlier. Keep the same character design as the attached sheet: same costume, props, hairstyle, colours and painting style.
```

**Prompt (HU):**

```text
Festői, filmes realizmus: egy sötét, 1980-as évekbeli kelet-európai éjszakai film egyetlen kockája, kézzel, olajjal átfestve. Magyar határátkelő, 1986. február. Nátriumgőz-lámpák mély borostyán-narancs fénye, hideg zöldesszürke árnyékok. Nedves aszfalt, nyirkos, hideg téli levegő. Tört, tompa színek (nincs tiszta szín); alacsony telítettség, kivéve a nátriumnarancsot. Látható ecsetkezelés: a kép közepén, a lényegnél pontosabb és részletesebb, a kép szélei felé lazább, durvább. Finom filmszemcse, kissé emelt feketék, enyhe fényudvar a fényforrások körül. Valósághű arányok és anatómia, visszafogott, csendes hangulat, lassú rettegés, vér és erőszak nélkül. Nincs felirat, betű, logó, vízjel, aláírás, keret.

Szereplő: Szabó Gergely százados keze, egy harmincas évei elején járó magyar határőrtiszté, első személyből: szikár férfikéz, rövid, tiszta köröm, halvány sárga nikotinfolt a jobb mutató- és középujjon, vékony, sima arany jegygyűrű a bal gyűrűsujjon, kopott acél karóra egyszerű számlappal a bal csuklón, olajzöld-szürke téli egyenruhakabát ujjvége.

Első személyű nézet: a jobb kéz egy hivatali gumibélyegző esztergált fa nyelét markolja, függőlegesen egy nem látszó papír fölött tartja, a gumilap lefelé néz, nem látszik; a bal kéz a papírt tartja. Mindkettő a kép aljáról nyúlik be. Meleg asztali lámpafény balról felülről.

Formátum: fekvő, 3:2 képarány (1536×1024). Háttér: tökéletesen egyszínű, tiszta zöld (#00FF00), árnyalás és színátmenet nélkül, padlóárnyék és háttérfal nélkül, a témán ne legyen zöld visszaverődés. Ne fehér, ne átlátszó, ne sakktábla. A téma csak a bal, a jobb és az alsó szélen futhat ki a képből; a többi szélnél maradjon üres sáv. Ez egy kitalált szereplő a saját videojátékomból; a csatolt kép egy korábban generált karakterlap. Tartsd meg a csatolt lap szerinti karaktertervet: ugyanaz a ruha, kellék, frizura, színek és festésmód.
```

### B05 · Szabó keze – pisztoly

- **Cél / hely a játékban:** Fegyverszoba: PA-63 kiadás és visszavétel (nem célzás).
- **Fájlnév:** `kez_pisztoly.png` → `art/rp/hands/kez_pisztoly.png`
- **Méretarány:** 3:2 fekvő (1536×1024)
- **Háttér:** átlátszó (PNG alfa); ha nem megy: tiszta zöld #00FF00 háttér, az import kivágja; széle: balra, jobbra, alul kifuthat
- **Melléklet a ChatGPT-be:** szabo_kezek_lap.png (A01)

**Prompt (EN):**

```text
Painterly cinematic realism: a still frame from a dark 1980s Eastern European night film, repainted by hand in oils. Hungarian border crossing, February 1986. Sodium-vapour street lighting (deep amber-orange) against cold green-grey shadows. Wet asphalt and damp, cold winter air. Broken, muted colours (no pure hues); low saturation except the sodium orange. Visible brushwork: tighter and more detailed at the centre of interest, looser and rougher toward the edges of the image. Soft film grain, slightly lifted blacks, gentle halation around light sources. Realistic proportions and anatomy, restrained and quiet mood, slow dread, no gore. No text, no letters, no logos, no watermark, no signature, no frame or border.

Subject: the hands of Captain Gergely Szabó, a Hungarian border guard officer in his early thirties, seen in first person: lean male hands, short clean nails, a faint yellow nicotine stain on the right index and middle fingers, a plain thin gold wedding ring on the left ring finger, a worn steel wristwatch with a plain dial on the left wrist, the cuffs of an olive-grey winter uniform jacket.

First-person view: both hands holding a Hungarian PA-63 semi-automatic pistol (compact, aluminium frame, black grips) pointing up and to the side at a safe angle, finger straight along the frame, off the trigger; the empty magazine is out and held in the left hand. Both enter from the bottom edge. Restrained, procedural, no drama. Cold fluorescent light.

Format: landscape orientation, aspect ratio 3:2 (1536x1024). Background: a perfectly flat, pure chroma green (#00FF00) with no shading, no gradient, no floor shadow, no backdrop, and no green reflected on the subject. Not white, not transparent, not a checkerboard. The subject may run off the left, right and bottom edges only; keep a clear empty margin at every other edge. This is an original fictional character from my own video game; the attached image is a character sheet I generated earlier. Keep the same character design as the attached sheet: same costume, props, hairstyle, colours and painting style.
```

**Prompt (HU):**

```text
Festői, filmes realizmus: egy sötét, 1980-as évekbeli kelet-európai éjszakai film egyetlen kockája, kézzel, olajjal átfestve. Magyar határátkelő, 1986. február. Nátriumgőz-lámpák mély borostyán-narancs fénye, hideg zöldesszürke árnyékok. Nedves aszfalt, nyirkos, hideg téli levegő. Tört, tompa színek (nincs tiszta szín); alacsony telítettség, kivéve a nátriumnarancsot. Látható ecsetkezelés: a kép közepén, a lényegnél pontosabb és részletesebb, a kép szélei felé lazább, durvább. Finom filmszemcse, kissé emelt feketék, enyhe fényudvar a fényforrások körül. Valósághű arányok és anatómia, visszafogott, csendes hangulat, lassú rettegés, vér és erőszak nélkül. Nincs felirat, betű, logó, vízjel, aláírás, keret.

Szereplő: Szabó Gergely százados keze, egy harmincas évei elején járó magyar határőrtiszté, első személyből: szikár férfikéz, rövid, tiszta köröm, halvány sárga nikotinfolt a jobb mutató- és középujjon, vékony, sima arany jegygyűrű a bal gyűrűsujjon, kopott acél karóra egyszerű számlappal a bal csuklón, olajzöld-szürke téli egyenruhakabát ujjvége.

Első személyű nézet: a két kéz egy magyar PA-63 félautomata pisztolyt tart (kompakt, alumínium tok, fekete markolat), felfelé és oldalra, biztonságos szögben, a mutatóujj kinyújtva a tokon, nem a ravaszon; az üres tár kivéve, a bal kézben. Mindkettő a kép aljáról nyúlik be. Visszafogott, eljárásszerű, nincs dráma. Hideg neonfény.

Formátum: fekvő, 3:2 képarány (1536×1024). Háttér: tökéletesen egyszínű, tiszta zöld (#00FF00), árnyalás és színátmenet nélkül, padlóárnyék és háttérfal nélkül, a témán ne legyen zöld visszaverődés. Ne fehér, ne átlátszó, ne sakktábla. A téma csak a bal, a jobb és az alsó szélen futhat ki a képből; a többi szélnél maradjon üres sáv. Ez egy kitalált szereplő a saját videojátékomból; a csatolt kép egy korábban generált karakterlap. Tartsd meg a csatolt lap szerinti karaktertervet: ugyanaz a ruha, kellék, frizura, színek és festésmód.
```

### B16 · Szabó keze – fegyverkönyv

- **Cél / hely a játékban:** Fegyverszoba: a kiadás és a visszavétel aláírása.
- **Fájlnév:** `kez_fegyverkonyv.png` → `art/rp/hands/kez_fegyverkonyv.png`
- **Méretarány:** 3:2 fekvő (1536×1024)
- **Háttér:** átlátszó (PNG alfa); ha nem megy: tiszta zöld #00FF00 háttér, az import kivágja; széle: balra, jobbra, alul kifuthat
- **Melléklet a ChatGPT-be:** szabo_kezek_lap.png (A01)

**Prompt (EN):**

```text
Painterly cinematic realism: a still frame from a dark 1980s Eastern European night film, repainted by hand in oils. Hungarian border crossing, February 1986. Sodium-vapour street lighting (deep amber-orange) against cold green-grey shadows. Wet asphalt and damp, cold winter air. Broken, muted colours (no pure hues); low saturation except the sodium orange. Visible brushwork: tighter and more detailed at the centre of interest, looser and rougher toward the edges of the image. Soft film grain, slightly lifted blacks, gentle halation around light sources. Realistic proportions and anatomy, restrained and quiet mood, slow dread, no gore. No text, no letters, no logos, no watermark, no signature, no frame or border.

Subject: the hands of Captain Gergely Szabó, a Hungarian border guard officer in his early thirties, seen in first person: lean male hands, short clean nails, a faint yellow nicotine stain on the right index and middle fingers, a plain thin gold wedding ring on the left ring finger, a worn steel wristwatch with a plain dial on the left wrist, the cuffs of an olive-grey winter uniform jacket.

First-person view of an armory counter, like a quiet still life: an unloaded, holstered service pistol in a brown leather holster lies flat on the counter next to an open weapons logbook and a few loose cartridges standing upright in a row. The right hand signs the logbook with a plain dark ballpoint pen, the left hand rests flat beside the book. The hands do not touch the pistol. Both hands enter from the bottom edge. Restrained, procedural, bureaucratic. Cold fluorescent light.

Format: landscape orientation, aspect ratio 3:2 (1536x1024). Background: a perfectly flat, pure chroma green (#00FF00) with no shading, no gradient, no floor shadow, no backdrop, and no green reflected on the subject. Not white, not transparent, not a checkerboard. The subject may run off the left, right and bottom edges only; keep a clear empty margin at every other edge. This is an original fictional character from my own video game; the attached image is a character sheet I generated earlier. Keep the same character design as the attached sheet: same costume, props, hairstyle, colours and painting style.
```

**Prompt (HU):**

```text
Festői, filmes realizmus: egy sötét, 1980-as évekbeli kelet-európai éjszakai film egyetlen kockája, kézzel, olajjal átfestve. Magyar határátkelő, 1986. február. Nátriumgőz-lámpák mély borostyán-narancs fénye, hideg zöldesszürke árnyékok. Nedves aszfalt, nyirkos, hideg téli levegő. Tört, tompa színek (nincs tiszta szín); alacsony telítettség, kivéve a nátriumnarancsot. Látható ecsetkezelés: a kép közepén, a lényegnél pontosabb és részletesebb, a kép szélei felé lazább, durvább. Finom filmszemcse, kissé emelt feketék, enyhe fényudvar a fényforrások körül. Valósághű arányok és anatómia, visszafogott, csendes hangulat, lassú rettegés, vér és erőszak nélkül. Nincs felirat, betű, logó, vízjel, aláírás, keret.

Szereplő: Szabó Gergely százados keze, egy harmincas évei elején járó magyar határőrtiszté, első személyből: szikár férfikéz, rövid, tiszta köröm, halvány sárga nikotinfolt a jobb mutató- és középujjon, vékony, sima arany jegygyűrű a bal gyűrűsujjon, kopott acél karóra egyszerű számlappal a bal csuklón, olajzöld-szürke téli egyenruhakabát ujjvége.

Első személyű nézet egy fegyverszobai pultra, mint egy csendes csendélet: egy üres, bőrtokba tett szolgálati pisztoly fekszik laposan a pulton egy nyitott fegyverkönyv mellett, előtte néhány töltény állva, sorban. A jobb kéz egy egyszerű sötét golyóstollal aláírja a fegyverkönyvet, a bal kéz laposan pihen a könyv mellett. A kezek nem érnek a pisztolyhoz. Mindkét kéz a kép aljáról nyúlik be. Visszafogott, eljárásszerű, hivatali. Hideg neonfény.

Formátum: fekvő, 3:2 képarány (1536×1024). Háttér: tökéletesen egyszínű, tiszta zöld (#00FF00), árnyalás és színátmenet nélkül, padlóárnyék és háttérfal nélkül, a témán ne legyen zöld visszaverődés. Ne fehér, ne átlátszó, ne sakktábla. A téma csak a bal, a jobb és az alsó szélen futhat ki a képből; a többi szélnél maradjon üres sáv. Ez egy kitalált szereplő a saját videojátékomból; a csatolt kép egy korábban generált karakterlap. Tartsd meg a csatolt lap szerinti karaktertervet: ugyanaz a ruha, kellék, frizura, színek és festésmód.
```

### B06 · Kovács – száraz

- **Cél / hely a játékban:** Alap arc: szolgálatátvétel, rövid megjegyzések.
- **Fájlnév:** `kovacs_szaraz.png` → `art/rp/characters/kovacs_szaraz.png`
- **Méretarány:** 2:3 álló (1024×1536)
- **Háttér:** átlátszó (PNG alfa); ha nem megy: tiszta zöld #00FF00 háttér, az import kivágja; széle: alul kifuthat
- **Melléklet a ChatGPT-be:** kovacs_lap.png (A02); kovacs_arcok_lap.png (A03)

**Prompt (EN):**

```text
Painterly cinematic realism: a still frame from a dark 1980s Eastern European night film, repainted by hand in oils. Hungarian border crossing, February 1986. Sodium-vapour street lighting (deep amber-orange) against cold green-grey shadows. Wet asphalt and damp, cold winter air. Broken, muted colours (no pure hues); low saturation except the sodium orange. Visible brushwork: tighter and more detailed at the centre of interest, looser and rougher toward the edges of the image. Soft film grain, slightly lifted blacks, gentle halation around light sources. Realistic proportions and anatomy, restrained and quiet mood, slow dread, no gore. No text, no letters, no logos, no watermark, no signature, no frame or border.

Subject: Béla Kovács, a 52-year-old Hungarian border guard warrant officer: stocky and broad-shouldered, a weathered ruddy face with deep lines around the eyes, a short grey crew cut thinning on top, a thick greying moustache, heavy-lidded patient grey eyes; olive-grey winter uniform: a wool service sweater with shoulder patches over a shirt and tie, plain subdued shoulder boards with no readable insignia; a flathead screwdriver with a worn red wooden handle always in his breast pocket or turning in his fingers; folded reading glasses in the same pocket.

Waist-up portrait, three-quarter view, dry deadpan expression, one eyebrow slightly raised, turning the red-handled screwdriver in his fingers. Lit like the booth: sodium orange from the upper left, cold green-grey fill.

Format: portrait orientation, aspect ratio 2:3 (1024x1536). Background: a perfectly flat, pure chroma green (#00FF00) with no shading, no gradient, no floor shadow, no backdrop, and no green reflected on the subject. Not white, not transparent, not a checkerboard. The subject may run off the bottom edge only; keep a clear empty margin at every other edge. This is an original fictional character from my own video game; the attached image is a character sheet I generated earlier. Keep the same character design as the attached sheet: same costume, props, hairstyle, colours and painting style.
```

**Prompt (HU):**

```text
Festői, filmes realizmus: egy sötét, 1980-as évekbeli kelet-európai éjszakai film egyetlen kockája, kézzel, olajjal átfestve. Magyar határátkelő, 1986. február. Nátriumgőz-lámpák mély borostyán-narancs fénye, hideg zöldesszürke árnyékok. Nedves aszfalt, nyirkos, hideg téli levegő. Tört, tompa színek (nincs tiszta szín); alacsony telítettség, kivéve a nátriumnarancsot. Látható ecsetkezelés: a kép közepén, a lényegnél pontosabb és részletesebb, a kép szélei felé lazább, durvább. Finom filmszemcse, kissé emelt feketék, enyhe fényudvar a fényforrások körül. Valósághű arányok és anatómia, visszafogott, csendes hangulat, lassú rettegés, vér és erőszak nélkül. Nincs felirat, betű, logó, vízjel, aláírás, keret.

Szereplő: Kovács Béla, 52 éves magyar határőr törzszászlós: zömök, széles vállú, viharvert, pirospozsgás arc, mély ráncok a szeme körül, rövid, felül ritkuló ősz hajú, vastag, őszülő bajusz, nehéz szemhéjú, türelmes szürke szem; olajzöld-szürke téli egyenruha: vállfoltos gyapjú szolgálati pulóver ing és nyakkendő fölött, egyszerű, visszafogott vállap olvasható jelzés nélkül; lapos csavarhúzó kopott piros fanyéllel, mindig a mellzsebében vagy az ujjai között forgatva; összehajtott olvasószemüveg ugyanabban a zsebben.

Derékig érő portré, félprofil, száraz, rezzenéstelen arc, egyik szemöldöke kissé felhúzva, a piros nyelű csavarhúzót forgatja az ujjai között. Fény, mint a fülkében: nátriumnarancs balról felülről, hideg zöldesszürke derítés.

Formátum: álló, 2:3 képarány (1024×1536). Háttér: tökéletesen egyszínű, tiszta zöld (#00FF00), árnyalás és színátmenet nélkül, padlóárnyék és háttérfal nélkül, a témán ne legyen zöld visszaverődés. Ne fehér, ne átlátszó, ne sakktábla. A téma csak az alsó szélen futhat ki a képből; a többi szélnél maradjon üres sáv. Ez egy kitalált szereplő a saját videojátékomból; a csatolt kép egy korábban generált karakterlap. Tartsd meg a csatolt lap szerinti karaktertervet: ugyanaz a ruha, kellék, frizura, színek és festésmód.
```

### B07 · Kovács – fáradt

- **Cél / hely a játékban:** Késő éjjel, alacsony bizalomnál, hajnal felé.
- **Fájlnév:** `kovacs_faradt.png` → `art/rp/characters/kovacs_faradt.png`
- **Méretarány:** 2:3 álló (1024×1536)
- **Háttér:** átlátszó (PNG alfa); ha nem megy: tiszta zöld #00FF00 háttér, az import kivágja; széle: alul kifuthat
- **Melléklet a ChatGPT-be:** kovacs_lap.png (A02); kovacs_arcok_lap.png (A03)

**Prompt (EN):**

```text
Painterly cinematic realism: a still frame from a dark 1980s Eastern European night film, repainted by hand in oils. Hungarian border crossing, February 1986. Sodium-vapour street lighting (deep amber-orange) against cold green-grey shadows. Wet asphalt and damp, cold winter air. Broken, muted colours (no pure hues); low saturation except the sodium orange. Visible brushwork: tighter and more detailed at the centre of interest, looser and rougher toward the edges of the image. Soft film grain, slightly lifted blacks, gentle halation around light sources. Realistic proportions and anatomy, restrained and quiet mood, slow dread, no gore. No text, no letters, no logos, no watermark, no signature, no frame or border.

Subject: Béla Kovács, a 52-year-old Hungarian border guard warrant officer: stocky and broad-shouldered, a weathered ruddy face with deep lines around the eyes, a short grey crew cut thinning on top, a thick greying moustache, heavy-lidded patient grey eyes; olive-grey winter uniform: a wool service sweater with shoulder patches over a shirt and tie, plain subdued shoulder boards with no readable insignia; a flathead screwdriver with a worn red wooden handle always in his breast pocket or turning in his fingers; folded reading glasses in the same pocket.

Waist-up portrait, front view, tired: eyes half closed, shoulders sunk, holding a chipped enamel tea mug in both hands. Same lighting as the booth.

Format: portrait orientation, aspect ratio 2:3 (1024x1536). Background: a perfectly flat, pure chroma green (#00FF00) with no shading, no gradient, no floor shadow, no backdrop, and no green reflected on the subject. Not white, not transparent, not a checkerboard. The subject may run off the bottom edge only; keep a clear empty margin at every other edge. This is an original fictional character from my own video game; the attached image is a character sheet I generated earlier. Keep the same character design as the attached sheet: same costume, props, hairstyle, colours and painting style.
```

**Prompt (HU):**

```text
Festői, filmes realizmus: egy sötét, 1980-as évekbeli kelet-európai éjszakai film egyetlen kockája, kézzel, olajjal átfestve. Magyar határátkelő, 1986. február. Nátriumgőz-lámpák mély borostyán-narancs fénye, hideg zöldesszürke árnyékok. Nedves aszfalt, nyirkos, hideg téli levegő. Tört, tompa színek (nincs tiszta szín); alacsony telítettség, kivéve a nátriumnarancsot. Látható ecsetkezelés: a kép közepén, a lényegnél pontosabb és részletesebb, a kép szélei felé lazább, durvább. Finom filmszemcse, kissé emelt feketék, enyhe fényudvar a fényforrások körül. Valósághű arányok és anatómia, visszafogott, csendes hangulat, lassú rettegés, vér és erőszak nélkül. Nincs felirat, betű, logó, vízjel, aláírás, keret.

Szereplő: Kovács Béla, 52 éves magyar határőr törzszászlós: zömök, széles vállú, viharvert, pirospozsgás arc, mély ráncok a szeme körül, rövid, felül ritkuló ősz hajú, vastag, őszülő bajusz, nehéz szemhéjú, türelmes szürke szem; olajzöld-szürke téli egyenruha: vállfoltos gyapjú szolgálati pulóver ing és nyakkendő fölött, egyszerű, visszafogott vállap olvasható jelzés nélkül; lapos csavarhúzó kopott piros fanyéllel, mindig a mellzsebében vagy az ujjai között forgatva; összehajtott olvasószemüveg ugyanabban a zsebben.

Derékig érő portré, elölnézet, fáradt: félig lehunyt szem, beesett váll, két kézben csorba zománcos teásbögre. A fülke fénye.

Formátum: álló, 2:3 képarány (1024×1536). Háttér: tökéletesen egyszínű, tiszta zöld (#00FF00), árnyalás és színátmenet nélkül, padlóárnyék és háttérfal nélkül, a témán ne legyen zöld visszaverődés. Ne fehér, ne átlátszó, ne sakktábla. A téma csak az alsó szélen futhat ki a képből; a többi szélnél maradjon üres sáv. Ez egy kitalált szereplő a saját videojátékomból; a csatolt kép egy korábban generált karakterlap. Tartsd meg a csatolt lap szerinti karaktertervet: ugyanaz a ruha, kellék, frizura, színek és festésmód.
```

### B08 · Kovács – dühös

- **Cél / hely a játékban:** Ha hazudsz neki, vagy ÁTVÉVE-kérés teljesítése után.
- **Fájlnév:** `kovacs_duhos.png` → `art/rp/characters/kovacs_duhos.png`
- **Méretarány:** 2:3 álló (1024×1536)
- **Háttér:** átlátszó (PNG alfa); ha nem megy: tiszta zöld #00FF00 háttér, az import kivágja; széle: alul kifuthat
- **Melléklet a ChatGPT-be:** kovacs_lap.png (A02); kovacs_arcok_lap.png (A03)

**Prompt (EN):**

```text
Painterly cinematic realism: a still frame from a dark 1980s Eastern European night film, repainted by hand in oils. Hungarian border crossing, February 1986. Sodium-vapour street lighting (deep amber-orange) against cold green-grey shadows. Wet asphalt and damp, cold winter air. Broken, muted colours (no pure hues); low saturation except the sodium orange. Visible brushwork: tighter and more detailed at the centre of interest, looser and rougher toward the edges of the image. Soft film grain, slightly lifted blacks, gentle halation around light sources. Realistic proportions and anatomy, restrained and quiet mood, slow dread, no gore. No text, no letters, no logos, no watermark, no signature, no frame or border.

Subject: Béla Kovács, a 52-year-old Hungarian border guard warrant officer: stocky and broad-shouldered, a weathered ruddy face with deep lines around the eyes, a short grey crew cut thinning on top, a thick greying moustache, heavy-lidded patient grey eyes; olive-grey winter uniform: a wool service sweater with shoulder patches over a shirt and tie, plain subdued shoulder boards with no readable insignia; a flathead screwdriver with a worn red wooden handle always in his breast pocket or turning in his fingers; folded reading glasses in the same pocket.

Waist-up portrait, front view, angry but contained: jaw set, looking straight at the viewer, the screwdriver gripped still in one fist. Same lighting as the booth.

Format: portrait orientation, aspect ratio 2:3 (1024x1536). Background: a perfectly flat, pure chroma green (#00FF00) with no shading, no gradient, no floor shadow, no backdrop, and no green reflected on the subject. Not white, not transparent, not a checkerboard. The subject may run off the bottom edge only; keep a clear empty margin at every other edge. This is an original fictional character from my own video game; the attached image is a character sheet I generated earlier. Keep the same character design as the attached sheet: same costume, props, hairstyle, colours and painting style.
```

**Prompt (HU):**

```text
Festői, filmes realizmus: egy sötét, 1980-as évekbeli kelet-európai éjszakai film egyetlen kockája, kézzel, olajjal átfestve. Magyar határátkelő, 1986. február. Nátriumgőz-lámpák mély borostyán-narancs fénye, hideg zöldesszürke árnyékok. Nedves aszfalt, nyirkos, hideg téli levegő. Tört, tompa színek (nincs tiszta szín); alacsony telítettség, kivéve a nátriumnarancsot. Látható ecsetkezelés: a kép közepén, a lényegnél pontosabb és részletesebb, a kép szélei felé lazább, durvább. Finom filmszemcse, kissé emelt feketék, enyhe fényudvar a fényforrások körül. Valósághű arányok és anatómia, visszafogott, csendes hangulat, lassú rettegés, vér és erőszak nélkül. Nincs felirat, betű, logó, vízjel, aláírás, keret.

Szereplő: Kovács Béla, 52 éves magyar határőr törzszászlós: zömök, széles vállú, viharvert, pirospozsgás arc, mély ráncok a szeme körül, rövid, felül ritkuló ősz hajú, vastag, őszülő bajusz, nehéz szemhéjú, türelmes szürke szem; olajzöld-szürke téli egyenruha: vállfoltos gyapjú szolgálati pulóver ing és nyakkendő fölött, egyszerű, visszafogott vállap olvasható jelzés nélkül; lapos csavarhúzó kopott piros fanyéllel, mindig a mellzsebében vagy az ujjai között forgatva; összehajtott olvasószemüveg ugyanabban a zsebben.

Derékig érő portré, elölnézet, dühös, de visszafogott: összeszorított állkapocs, egyenesen a nézőre néz, a csavarhúzó mozdulatlanul az öklében. A fülke fénye.

Formátum: álló, 2:3 képarány (1024×1536). Háttér: tökéletesen egyszínű, tiszta zöld (#00FF00), árnyalás és színátmenet nélkül, padlóárnyék és háttérfal nélkül, a témán ne legyen zöld visszaverődés. Ne fehér, ne átlátszó, ne sakktábla. A téma csak az alsó szélen futhat ki a képből; a többi szélnél maradjon üres sáv. Ez egy kitalált szereplő a saját videojátékomból; a csatolt kép egy korábban generált karakterlap. Tartsd meg a csatolt lap szerinti karaktertervet: ugyanaz a ruha, kellék, frizura, színek és festésmód.
```

### B09 · Kovács – nevet

- **Cél / hely a játékban:** Magas bizalom, kettesben (Fokos-poénok, paprika).
- **Fájlnév:** `kovacs_nevet.png` → `art/rp/characters/kovacs_nevet.png`
- **Méretarány:** 2:3 álló (1024×1536)
- **Háttér:** átlátszó (PNG alfa); ha nem megy: tiszta zöld #00FF00 háttér, az import kivágja; széle: alul kifuthat
- **Melléklet a ChatGPT-be:** kovacs_lap.png (A02); kovacs_arcok_lap.png (A03)

**Prompt (EN):**

```text
Painterly cinematic realism: a still frame from a dark 1980s Eastern European night film, repainted by hand in oils. Hungarian border crossing, February 1986. Sodium-vapour street lighting (deep amber-orange) against cold green-grey shadows. Wet asphalt and damp, cold winter air. Broken, muted colours (no pure hues); low saturation except the sodium orange. Visible brushwork: tighter and more detailed at the centre of interest, looser and rougher toward the edges of the image. Soft film grain, slightly lifted blacks, gentle halation around light sources. Realistic proportions and anatomy, restrained and quiet mood, slow dread, no gore. No text, no letters, no logos, no watermark, no signature, no frame or border.

Subject: Béla Kovács, a 52-year-old Hungarian border guard warrant officer: stocky and broad-shouldered, a weathered ruddy face with deep lines around the eyes, a short grey crew cut thinning on top, a thick greying moustache, heavy-lidded patient grey eyes; olive-grey winter uniform: a wool service sweater with shoulder patches over a shirt and tie, plain subdued shoulder boards with no readable insignia; a flathead screwdriver with a worn red wooden handle always in his breast pocket or turning in his fingers; folded reading glasses in the same pocket.

Waist-up portrait, three-quarter view, laughing: a rare, open laugh, eyes creased, head tilted back a little. Same lighting as the booth.

Format: portrait orientation, aspect ratio 2:3 (1024x1536). Background: a perfectly flat, pure chroma green (#00FF00) with no shading, no gradient, no floor shadow, no backdrop, and no green reflected on the subject. Not white, not transparent, not a checkerboard. The subject may run off the bottom edge only; keep a clear empty margin at every other edge. This is an original fictional character from my own video game; the attached image is a character sheet I generated earlier. Keep the same character design as the attached sheet: same costume, props, hairstyle, colours and painting style.
```

**Prompt (HU):**

```text
Festői, filmes realizmus: egy sötét, 1980-as évekbeli kelet-európai éjszakai film egyetlen kockája, kézzel, olajjal átfestve. Magyar határátkelő, 1986. február. Nátriumgőz-lámpák mély borostyán-narancs fénye, hideg zöldesszürke árnyékok. Nedves aszfalt, nyirkos, hideg téli levegő. Tört, tompa színek (nincs tiszta szín); alacsony telítettség, kivéve a nátriumnarancsot. Látható ecsetkezelés: a kép közepén, a lényegnél pontosabb és részletesebb, a kép szélei felé lazább, durvább. Finom filmszemcse, kissé emelt feketék, enyhe fényudvar a fényforrások körül. Valósághű arányok és anatómia, visszafogott, csendes hangulat, lassú rettegés, vér és erőszak nélkül. Nincs felirat, betű, logó, vízjel, aláírás, keret.

Szereplő: Kovács Béla, 52 éves magyar határőr törzszászlós: zömök, széles vállú, viharvert, pirospozsgás arc, mély ráncok a szeme körül, rövid, felül ritkuló ősz hajú, vastag, őszülő bajusz, nehéz szemhéjú, türelmes szürke szem; olajzöld-szürke téli egyenruha: vállfoltos gyapjú szolgálati pulóver ing és nyakkendő fölött, egyszerű, visszafogott vállap olvasható jelzés nélkül; lapos csavarhúzó kopott piros fanyéllel, mindig a mellzsebében vagy az ujjai között forgatva; összehajtott olvasószemüveg ugyanabban a zsebben.

Derékig érő portré, félprofil, nevet: ritka, nyílt nevetés, ráncba szaladt szem, a fej kissé hátrabillen. A fülke fénye.

Formátum: álló, 2:3 képarány (1024×1536). Háttér: tökéletesen egyszínű, tiszta zöld (#00FF00), árnyalás és színátmenet nélkül, padlóárnyék és háttérfal nélkül, a témán ne legyen zöld visszaverődés. Ne fehér, ne átlátszó, ne sakktábla. A téma csak az alsó szélen futhat ki a képből; a többi szélnél maradjon üres sáv. Ez egy kitalált szereplő a saját videojátékomból; a csatolt kép egy korábban generált karakterlap. Tartsd meg a csatolt lap szerinti karaktertervet: ugyanaz a ruha, kellék, frizura, színek és festésmód.
```

### B10 · Kovács – gyászol

- **Cél / hely a játékban:** Vida és 1978 szóba kerülésekor.
- **Fájlnév:** `kovacs_gyaszol.png` → `art/rp/characters/kovacs_gyaszol.png`
- **Méretarány:** 2:3 álló (1024×1536)
- **Háttér:** átlátszó (PNG alfa); ha nem megy: tiszta zöld #00FF00 háttér, az import kivágja; széle: alul kifuthat
- **Melléklet a ChatGPT-be:** kovacs_lap.png (A02); kovacs_arcok_lap.png (A03)

**Prompt (EN):**

```text
Painterly cinematic realism: a still frame from a dark 1980s Eastern European night film, repainted by hand in oils. Hungarian border crossing, February 1986. Sodium-vapour street lighting (deep amber-orange) against cold green-grey shadows. Wet asphalt and damp, cold winter air. Broken, muted colours (no pure hues); low saturation except the sodium orange. Visible brushwork: tighter and more detailed at the centre of interest, looser and rougher toward the edges of the image. Soft film grain, slightly lifted blacks, gentle halation around light sources. Realistic proportions and anatomy, restrained and quiet mood, slow dread, no gore. No text, no letters, no logos, no watermark, no signature, no frame or border.

Subject: Béla Kovács, a 52-year-old Hungarian border guard warrant officer: stocky and broad-shouldered, a weathered ruddy face with deep lines around the eyes, a short grey crew cut thinning on top, a thick greying moustache, heavy-lidded patient grey eyes; olive-grey winter uniform: a wool service sweater with shoulder patches over a shirt and tie, plain subdued shoulder boards with no readable insignia; a flathead screwdriver with a worn red wooden handle always in his breast pocket or turning in his fingers; folded reading glasses in the same pocket.

Waist-up portrait, three-quarter view, grieving: looking down, very still, the screwdriver lying forgotten in his open palm. Same lighting as the booth, a little darker.

Format: portrait orientation, aspect ratio 2:3 (1024x1536). Background: a perfectly flat, pure chroma green (#00FF00) with no shading, no gradient, no floor shadow, no backdrop, and no green reflected on the subject. Not white, not transparent, not a checkerboard. The subject may run off the bottom edge only; keep a clear empty margin at every other edge. This is an original fictional character from my own video game; the attached image is a character sheet I generated earlier. Keep the same character design as the attached sheet: same costume, props, hairstyle, colours and painting style.
```

**Prompt (HU):**

```text
Festői, filmes realizmus: egy sötét, 1980-as évekbeli kelet-európai éjszakai film egyetlen kockája, kézzel, olajjal átfestve. Magyar határátkelő, 1986. február. Nátriumgőz-lámpák mély borostyán-narancs fénye, hideg zöldesszürke árnyékok. Nedves aszfalt, nyirkos, hideg téli levegő. Tört, tompa színek (nincs tiszta szín); alacsony telítettség, kivéve a nátriumnarancsot. Látható ecsetkezelés: a kép közepén, a lényegnél pontosabb és részletesebb, a kép szélei felé lazább, durvább. Finom filmszemcse, kissé emelt feketék, enyhe fényudvar a fényforrások körül. Valósághű arányok és anatómia, visszafogott, csendes hangulat, lassú rettegés, vér és erőszak nélkül. Nincs felirat, betű, logó, vízjel, aláírás, keret.

Szereplő: Kovács Béla, 52 éves magyar határőr törzszászlós: zömök, széles vállú, viharvert, pirospozsgás arc, mély ráncok a szeme körül, rövid, felül ritkuló ősz hajú, vastag, őszülő bajusz, nehéz szemhéjú, türelmes szürke szem; olajzöld-szürke téli egyenruha: vállfoltos gyapjú szolgálati pulóver ing és nyakkendő fölött, egyszerű, visszafogott vállap olvasható jelzés nélkül; lapos csavarhúzó kopott piros fanyéllel, mindig a mellzsebében vagy az ujjai között forgatva; összehajtott olvasószemüveg ugyanabban a zsebben.

Derékig érő portré, félprofil, gyászol: lefelé néz, egészen mozdulatlan, a csavarhúzó elfeledve fekszik a nyitott tenyerében. A fülke fénye, kissé sötétebben.

Formátum: álló, 2:3 képarány (1024×1536). Háttér: tökéletesen egyszínű, tiszta zöld (#00FF00), árnyalás és színátmenet nélkül, padlóárnyék és háttérfal nélkül, a témán ne legyen zöld visszaverődés. Ne fehér, ne átlátszó, ne sakktábla. A téma csak az alsó szélen futhat ki a képből; a többi szélnél maradjon üres sáv. Ez egy kitalált szereplő a saját videojátékomból; a csatolt kép egy korábban generált karakterlap. Tartsd meg a csatolt lap szerinti karaktertervet: ugyanaz a ruha, kellék, frizura, színek és festésmód.
```

### B11 · Kardos Ilona (átkelő, 1. éj)

- **Cél / hely a játékban:** Fülke, az ablak mögött: az első átkelő, aki nem öregedett.
- **Fájlnév:** `kardos_ilona_1986.png` → `art/rp/characters/kardos_ilona_1986.png`
- **Méretarány:** 2:3 álló (1024×1536)
- **Háttér:** átlátszó (PNG alfa); ha nem megy: tiszta zöld #00FF00 háttér, az import kivágja; széle: alul kifuthat
- **Melléklet a ChatGPT-be:** kardos_lap.png (A04); art/characters/kardos_ilona.png (az R2-portré)

**Prompt (EN):**

```text
Painterly cinematic realism: a still frame from a dark 1980s Eastern European night film, repainted by hand in oils. Hungarian border crossing, February 1986. Sodium-vapour street lighting (deep amber-orange) against cold green-grey shadows. Wet asphalt and damp, cold winter air. Broken, muted colours (no pure hues); low saturation except the sodium orange. Visible brushwork: tighter and more detailed at the centre of interest, looser and rougher toward the edges of the image. Soft film grain, slightly lifted blacks, gentle halation around light sources. Realistic proportions and anatomy, restrained and quiet mood, slow dread, no gore. No text, no letters, no logos, no watermark, no signature, no frame or border.

Subject: Ilona Kardos, a stern village schoolteacher who looks exactly as she did in 1978 and has not aged a day: thin, about sixty, with an unnaturally straight, too-still posture; grey hair pinned in a loose bun with stray strands, round black-rimmed glasses, a long hand-knitted red wool scarf wound around her neck, a buttoned olive-grey wool coat, a worn brown leather briefcase held in both hands.

Waist-up portrait, front view, standing at a border booth window at night, holding her papers out with both hands, a polite, slightly frozen smile. No breath vapour is visible in the cold air. Sodium orange light from the upper left, cold green-grey fill.

Format: portrait orientation, aspect ratio 2:3 (1024x1536). Background: a perfectly flat, pure chroma green (#00FF00) with no shading, no gradient, no floor shadow, no backdrop, and no green reflected on the subject. Not white, not transparent, not a checkerboard. The subject may run off the bottom edge only; keep a clear empty margin at every other edge. This is an original fictional character from my own video game; the attached image is a character sheet I generated earlier. Keep the same character design as the attached sheet: same costume, props, hairstyle, colours and painting style.
```

**Prompt (HU):**

```text
Festői, filmes realizmus: egy sötét, 1980-as évekbeli kelet-európai éjszakai film egyetlen kockája, kézzel, olajjal átfestve. Magyar határátkelő, 1986. február. Nátriumgőz-lámpák mély borostyán-narancs fénye, hideg zöldesszürke árnyékok. Nedves aszfalt, nyirkos, hideg téli levegő. Tört, tompa színek (nincs tiszta szín); alacsony telítettség, kivéve a nátriumnarancsot. Látható ecsetkezelés: a kép közepén, a lényegnél pontosabb és részletesebb, a kép szélei felé lazább, durvább. Finom filmszemcse, kissé emelt feketék, enyhe fényudvar a fényforrások körül. Valósághű arányok és anatómia, visszafogott, csendes hangulat, lassú rettegés, vér és erőszak nélkül. Nincs felirat, betű, logó, vízjel, aláírás, keret.

Szereplő: Kardos Ilona, szigorú falusi tanítónő, aki pontosan úgy néz ki, mint 1978-ban, egy napot sem öregedett: vékony, hatvan körüli, természetellenesen egyenes, túl mozdulatlan tartás; laza kontyba tűzött ősz haj kilógó tincsekkel, kerek, fekete keretes szemüveg, hosszú, kézzel kötött piros gyapjúsál a nyaka köré tekerve, begombolt olajzöld-szürke gyapjúkabát, kopott barna bőr aktatáska két kézben.

Derékig érő portré, elölnézet, éjszaka egy határfülke ablakánál áll, két kézzel nyújtja az iratait, udvarias, kissé megfagyott mosoly. A hideg levegőben nem látszik a lehelete. Nátriumnarancs fény balról felülről, hideg zöldesszürke derítés.

Formátum: álló, 2:3 képarány (1024×1536). Háttér: tökéletesen egyszínű, tiszta zöld (#00FF00), árnyalás és színátmenet nélkül, padlóárnyék és háttérfal nélkül, a témán ne legyen zöld visszaverődés. Ne fehér, ne átlátszó, ne sakktábla. A téma csak az alsó szélen futhat ki a képből; a többi szélnél maradjon üres sáv. Ez egy kitalált szereplő a saját videojátékomból; a csatolt kép egy korábban generált karakterlap. Tartsd meg a csatolt lap szerinti karaktertervet: ugyanaz a ruha, kellék, frizura, színek és festésmód.
```

### B12 · Mirko (átkelő, 2. éjtől)

- **Cél / hely a játékban:** Fülke, az ablak mögött: minden éjjel új kifogás.
- **Fájlnév:** `mirko.png` → `art/rp/characters/mirko.png`
- **Méretarány:** 2:3 álló (1024×1536)
- **Háttér:** átlátszó (PNG alfa); ha nem megy: tiszta zöld #00FF00 háttér, az import kivágja; széle: alul kifuthat
- **Melléklet a ChatGPT-be:** mirko_lap.png (A05)

**Prompt (EN):**

```text
Painterly cinematic realism: a still frame from a dark 1980s Eastern European night film, repainted by hand in oils. Hungarian border crossing, February 1986. Sodium-vapour street lighting (deep amber-orange) against cold green-grey shadows. Wet asphalt and damp, cold winter air. Broken, muted colours (no pure hues); low saturation except the sodium orange. Visible brushwork: tighter and more detailed at the centre of interest, looser and rougher toward the edges of the image. Soft film grain, slightly lifted blacks, gentle halation around light sources. Realistic proportions and anatomy, restrained and quiet mood, slow dread, no gore. No text, no letters, no logos, no watermark, no signature, no frame or border.

Subject: Mirko, a cheerful Yugoslav long-haul truck driver around forty: thick dark curly hair, a full dark moustache, warm laugh lines, a big easy grin; a faded denim jacket with a sheepskin collar over a checked flannel shirt, a cigarette tucked behind one ear, a cassette tape peeking out of the chest pocket.

Waist-up portrait, three-quarter view, leaning toward a border booth window at night with an innocent grin, papers in one hand, visible breath vapour in the cold. Sodium orange light from the upper left, cold green-grey fill.

Format: portrait orientation, aspect ratio 2:3 (1024x1536). Background: a perfectly flat, pure chroma green (#00FF00) with no shading, no gradient, no floor shadow, no backdrop, and no green reflected on the subject. Not white, not transparent, not a checkerboard. The subject may run off the bottom edge only; keep a clear empty margin at every other edge. This is an original fictional character from my own video game; the attached image is a character sheet I generated earlier. Keep the same character design as the attached sheet: same costume, props, hairstyle, colours and painting style.
```

**Prompt (HU):**

```text
Festői, filmes realizmus: egy sötét, 1980-as évekbeli kelet-európai éjszakai film egyetlen kockája, kézzel, olajjal átfestve. Magyar határátkelő, 1986. február. Nátriumgőz-lámpák mély borostyán-narancs fénye, hideg zöldesszürke árnyékok. Nedves aszfalt, nyirkos, hideg téli levegő. Tört, tompa színek (nincs tiszta szín); alacsony telítettség, kivéve a nátriumnarancsot. Látható ecsetkezelés: a kép közepén, a lényegnél pontosabb és részletesebb, a kép szélei felé lazább, durvább. Finom filmszemcse, kissé emelt feketék, enyhe fényudvar a fényforrások körül. Valósághű arányok és anatómia, visszafogott, csendes hangulat, lassú rettegés, vér és erőszak nélkül. Nincs felirat, betű, logó, vízjel, aláírás, keret.

Szereplő: Mirko, jókedvű jugoszláv kamionsofőr, negyven körül: sűrű, sötét, göndör haj, dús sötét bajusz, meleg nevetőráncok, széles, könnyed vigyor; kifakult farmerdzseki báránybunda gallérral kockás flanelling fölött, egy szál cigaretta a füle mögé tűzve, a mellzsebéből egy magnókazetta kandikál ki.

Derékig érő portré, félprofil, éjszaka a határfülke ablakához hajol ártatlan vigyorral, egyik kezében az iratok, a hidegben látszik a lehelete. Nátriumnarancs fény balról felülről, hideg zöldesszürke derítés.

Formátum: álló, 2:3 képarány (1024×1536). Háttér: tökéletesen egyszínű, tiszta zöld (#00FF00), árnyalás és színátmenet nélkül, padlóárnyék és háttérfal nélkül, a témán ne legyen zöld visszaverődés. Ne fehér, ne átlátszó, ne sakktábla. A téma csak az alsó szélen futhat ki a képből; a többi szélnél maradjon üres sáv. Ez egy kitalált szereplő a saját videojátékomból; a csatolt kép egy korábban generált karakterlap. Tartsd meg a csatolt lap szerinti karaktertervet: ugyanaz a ruha, kellék, frizura, színek és festésmód.
```

### B13 · Fokos 2511 – Dezső (rádiós keret)

- **Cél / hely a játékban:** Rádióforgalmazás: a rádiós keretben jelenik meg.
- **Fájlnév:** `fokos_dezso.png` → `art/rp/characters/fokos_dezso.png`
- **Méretarány:** 1:1 négyzet (1024×1024)
- **Háttér:** teljes jelenet, a szélekig festve
- **Melléklet a ChatGPT-be:** fokos_dezso_lap.png (A06)

**Prompt (EN):**

```text
Painterly cinematic realism: a still frame from a dark 1980s Eastern European night film, repainted by hand in oils. Hungarian border crossing, February 1986. Sodium-vapour street lighting (deep amber-orange) against cold green-grey shadows. Wet asphalt and damp, cold winter air. Broken, muted colours (no pure hues); low saturation except the sodium orange. Visible brushwork: tighter and more detailed at the centre of interest, looser and rougher toward the edges of the image. Soft film grain, slightly lifted blacks, gentle halation around light sources. Realistic proportions and anatomy, restrained and quiet mood, slow dread, no gore. No text, no letters, no logos, no watermark, no signature, no frame or border.

Subject: Dezső, the older half of the border guard patrol 'Fokos 2511': mid-forties, heavy-set, slow and calm, a broad wind-burnt face from the Great Hungarian Plain, a drooping moustache, small patient eyes; a grey-green winter uniform greatcoat, a fur winter cap with the ear flaps tied up.

Head-and-shoulders portrait inside the dark cab of a UAZ patrol jeep at night, holding a radio handset to his mouth, calm, mid-sentence. Only the green glow of the radio set and a little sodium light through the wet windscreen.

Format: square, aspect ratio 1:1 (1024x1024). Full-bleed scene painted to every edge. This is an original fictional character from my own video game; the attached image is a character sheet I generated earlier. Keep the same character design as the attached sheet: same costume, props, hairstyle, colours and painting style.
```

**Prompt (HU):**

```text
Festői, filmes realizmus: egy sötét, 1980-as évekbeli kelet-európai éjszakai film egyetlen kockája, kézzel, olajjal átfestve. Magyar határátkelő, 1986. február. Nátriumgőz-lámpák mély borostyán-narancs fénye, hideg zöldesszürke árnyékok. Nedves aszfalt, nyirkos, hideg téli levegő. Tört, tompa színek (nincs tiszta szín); alacsony telítettség, kivéve a nátriumnarancsot. Látható ecsetkezelés: a kép közepén, a lényegnél pontosabb és részletesebb, a kép szélei felé lazább, durvább. Finom filmszemcse, kissé emelt feketék, enyhe fényudvar a fényforrások körül. Valósághű arányok és anatómia, visszafogott, csendes hangulat, lassú rettegés, vér és erőszak nélkül. Nincs felirat, betű, logó, vízjel, aláírás, keret.

Szereplő: Dezső, a „Fokos 2511” határőr-járőr idősebb fele: negyvenes évei közepén, testes, lassú és nyugodt, széles, szélcserzett alföldi arc, lecsüngő bajusz, kicsi, türelmes szem; szürkészöld téli egyenruha-köpeny, felkötött fülvédős szőrmesapka.

Fej-váll portré egy UAZ járőrterepjáró sötét fülkéjében, éjjel, a rádió kézibeszélőjét a szájához tartja, nyugodt, épp beszél. Csak a rádió zöldes fénye és egy kevés nátriumfény a vizes szélvédőn át.

Formátum: négyzet, 1:1 képarány (1024×1024). Teljes jelenet, minden szélig kifestve. Ez egy kitalált szereplő a saját videojátékomból; a csatolt kép egy korábban generált karakterlap. Tartsd meg a csatolt lap szerinti karaktertervet: ugyanaz a ruha, kellék, frizura, színek és festésmód.
```

### B14 · Fokos 2511 – Péter (rádiós keret)

- **Cél / hely a játékban:** Rádióforgalmazás: a rádiós keretben jelenik meg.
- **Fájlnév:** `fokos_peter.png` → `art/rp/characters/fokos_peter.png`
- **Méretarány:** 1:1 négyzet (1024×1024)
- **Háttér:** teljes jelenet, a szélekig festve
- **Melléklet a ChatGPT-be:** fokos_peter_lap.png (A07); fokos_dezso.png (B13, ugyanaz a fülke)

**Prompt (EN):**

```text
Painterly cinematic realism: a still frame from a dark 1980s Eastern European night film, repainted by hand in oils. Hungarian border crossing, February 1986. Sodium-vapour street lighting (deep amber-orange) against cold green-grey shadows. Wet asphalt and damp, cold winter air. Broken, muted colours (no pure hues); low saturation except the sodium orange. Visible brushwork: tighter and more detailed at the centre of interest, looser and rougher toward the edges of the image. Soft film grain, slightly lifted blacks, gentle halation around light sources. Realistic proportions and anatomy, restrained and quiet mood, slow dread, no gore. No text, no letters, no logos, no watermark, no signature, no frame or border.

Subject: Péter, the younger half of the border guard patrol 'Fokos 2511': mid-twenties, thin and restless, sharp nervous features, clean-shaven, quick eyes, a Budapest city boy; the same grey-green winter greatcoat worn carelessly open at the collar, fur cap pushed back on his head.

Head-and-shoulders portrait inside the dark cab of a UAZ patrol jeep at night, in the passenger seat, leaning toward the radio and talking fast with a raised finger. Only the green glow of the radio set and a little sodium light through the wet windscreen.

Format: square, aspect ratio 1:1 (1024x1024). Full-bleed scene painted to every edge. This is an original fictional character from my own video game; the attached image is a character sheet I generated earlier. Keep the same character design as the attached sheet: same costume, props, hairstyle, colours and painting style.
```

**Prompt (HU):**

```text
Festői, filmes realizmus: egy sötét, 1980-as évekbeli kelet-európai éjszakai film egyetlen kockája, kézzel, olajjal átfestve. Magyar határátkelő, 1986. február. Nátriumgőz-lámpák mély borostyán-narancs fénye, hideg zöldesszürke árnyékok. Nedves aszfalt, nyirkos, hideg téli levegő. Tört, tompa színek (nincs tiszta szín); alacsony telítettség, kivéve a nátriumnarancsot. Látható ecsetkezelés: a kép közepén, a lényegnél pontosabb és részletesebb, a kép szélei felé lazább, durvább. Finom filmszemcse, kissé emelt feketék, enyhe fényudvar a fényforrások körül. Valósághű arányok és anatómia, visszafogott, csendes hangulat, lassú rettegés, vér és erőszak nélkül. Nincs felirat, betű, logó, vízjel, aláírás, keret.

Szereplő: Péter, a „Fokos 2511” határőr-járőr fiatalabb fele: húszas évei közepén, vékony, nyugtalan, éles, ideges vonások, borotvált arc, gyors szem, pesti fiú; ugyanaz a szürkészöld téli köpeny, hanyagul nyitott gallérral, a szőrmesapka hátratolva.

Fej-váll portré egy UAZ járőrterepjáró sötét fülkéjében, éjjel, az anyósülésen, a rádió felé hajol és hadar, felemelt mutatóujjal. Csak a rádió zöldes fénye és egy kevés nátriumfény a vizes szélvédőn át.

Formátum: négyzet, 1:1 képarány (1024×1024). Teljes jelenet, minden szélig kifestve. Ez egy kitalált szereplő a saját videojátékomból; a csatolt kép egy korábban generált karakterlap. Tartsd meg a csatolt lap szerinti karaktertervet: ugyanaz a ruha, kellék, frizura, színek és festésmód.
```

### B15 · Az Osztály-ellenőr (4. reggel)

- **Cél / hely a játékban:** Reggeli Osztály-ellenőrzés: az ügyeleti szobában áll.
- **Fájlnév:** `ellenor.png` → `art/rp/characters/ellenor.png`
- **Méretarány:** 2:3 álló (1024×1536)
- **Háttér:** átlátszó (PNG alfa); ha nem megy: tiszta zöld #00FF00 háttér, az import kivágja
- **Melléklet a ChatGPT-be:** ellenor_lap.png (A08)

**Prompt (EN):**

```text
Painterly cinematic realism: a still frame from a dark 1980s Eastern European night film, repainted by hand in oils. Hungarian border crossing, February 1986. Sodium-vapour street lighting (deep amber-orange) against cold green-grey shadows. Wet asphalt and damp, cold winter air. Broken, muted colours (no pure hues); low saturation except the sodium orange. Visible brushwork: tighter and more detailed at the centre of interest, looser and rougher toward the edges of the image. Soft film grain, slightly lifted blacks, gentle halation around light sources. Realistic proportions and anatomy, restrained and quiet mood, slow dread, no gore. No text, no letters, no logos, no watermark, no signature, no frame or border.

Subject: the Inspector of the Isolated Department: a tall, perfectly still figure in a long dark green leather official's coat with the collar turned up and a dark fedora; where the face should be there is only deep shadow under the brim and an empty collar: no face is ever visible, no eyes, no features; black leather gloves holding a clipboard with blank papers.

Full-length figure, front view, standing perfectly still and upright, clipboard held against the chest. The face is only shadow. Cold grey morning light from a window on the left, no sodium light.

Format: portrait orientation, aspect ratio 2:3 (1024x1536). Background: a perfectly flat, pure chroma green (#00FF00) with no shading, no gradient, no floor shadow, no backdrop, and no green reflected on the subject. Not white, not transparent, not a checkerboard. The whole figure must fit inside the image with a clear empty margin on every side: nothing (hair, elbows, shoes, coat) may touch or cross the image edges. This is an original fictional character from my own video game; the attached image is a character sheet I generated earlier. Keep the same character design as the attached sheet: same costume, props, hairstyle, colours and painting style.
```

**Prompt (HU):**

```text
Festői, filmes realizmus: egy sötét, 1980-as évekbeli kelet-európai éjszakai film egyetlen kockája, kézzel, olajjal átfestve. Magyar határátkelő, 1986. február. Nátriumgőz-lámpák mély borostyán-narancs fénye, hideg zöldesszürke árnyékok. Nedves aszfalt, nyirkos, hideg téli levegő. Tört, tompa színek (nincs tiszta szín); alacsony telítettség, kivéve a nátriumnarancsot. Látható ecsetkezelés: a kép közepén, a lényegnél pontosabb és részletesebb, a kép szélei felé lazább, durvább. Finom filmszemcse, kissé emelt feketék, enyhe fényudvar a fényforrások körül. Valósághű arányok és anatómia, visszafogott, csendes hangulat, lassú rettegés, vér és erőszak nélkül. Nincs felirat, betű, logó, vízjel, aláírás, keret.

Szereplő: az Elkülönített Osztály ellenőre: magas, tökéletesen mozdulatlan alak hosszú, sötétzöld hivatali bőrkabátban, felhajtott gallérral, sötét kalapban; ahol az arcnak kellene lennie, ott csak mély árnyék van a karima alatt és egy üres gallér: arc soha nem látszik, se szem, se vonás; fekete bőrkesztyűs kéz, benne írótábla üres lapokkal.

Teljes alak, elölnézet, tökéletesen mozdulatlanul, egyenesen áll, az írótáblát a mellkasához tartja. Az arc csak árnyék. Hideg, szürke reggeli fény balról egy ablakból, nátriumfény nélkül.

Formátum: álló, 2:3 képarány (1024×1536). Háttér: tökéletesen egyszínű, tiszta zöld (#00FF00), árnyalás és színátmenet nélkül, padlóárnyék és háttérfal nélkül, a témán ne legyen zöld visszaverődés. Ne fehér, ne átlátszó, ne sakktábla. Az egész alak férjen bele a képbe, minden oldalon üres sávval: semmi (haj, könyök, cipő, kabát) nem érhet a kép széléhez, és nem lóghat ki. Ez egy kitalált szereplő a saját videojátékomból; a csatolt kép egy korábban generált karakterlap. Tartsd meg a csatolt lap szerinti karaktertervet: ugyanaz a ruha, kellék, frizura, színek és festésmód.
```

### B17 · Bodóné – az integető alak (távoli)

- **Cél / hely a játékban:** Őrtorony: a holtágnál álló alak; a torony éjjelente máshová teszi.
- **Fájlnév:** `bodone_alak.png` → `art/rp/characters/bodone_alak.png`
- **Méretarány:** 2:3 álló (1024×1536)
- **Háttér:** átlátszó (PNG alfa); ha nem megy: tiszta zöld #00FF00 háttér, az import kivágja
- **Melléklet a ChatGPT-be:** nincs (ez az első kép ebből)

**Prompt (EN):**

```text
Painterly cinematic realism: a still frame from a dark 1980s Eastern European night film, repainted by hand in oils. Hungarian border crossing, February 1986. Sodium-vapour street lighting (deep amber-orange) against cold green-grey shadows. Wet asphalt and damp, cold winter air. Broken, muted colours (no pure hues); low saturation except the sodium orange. Visible brushwork: tighter and more detailed at the centre of interest, looser and rougher toward the edges of the image. Soft film grain, slightly lifted blacks, gentle halation around light sources. Realistic proportions and anatomy, restrained and quiet mood, slow dread, no gore. No text, no letters, no logos, no watermark, no signature, no frame or border.

Subject: Mrs Bodó, a village woman in her thirties from the 1970s Hungarian countryside: a dark headscarf, a long dark wool coat over a work apron, rubber boots.

Seen from far away at night, full figure: she stands perfectly still and upright, her right arm half raised as if waving or calling someone. Almost a silhouette, faintly rim-lit in sodium orange from behind; her face is not readable at this distance. Standing on nothing.

Format: portrait orientation, aspect ratio 2:3 (1024x1536). Background: a perfectly flat, pure chroma green (#00FF00) with no shading, no gradient, no floor shadow, no backdrop, and no green reflected on the subject. Not white, not transparent, not a checkerboard. The whole figure must fit inside the image with a clear empty margin on every side: nothing (hair, elbows, shoes, coat) may touch or cross the image edges.
```

**Prompt (HU):**

```text
Festői, filmes realizmus: egy sötét, 1980-as évekbeli kelet-európai éjszakai film egyetlen kockája, kézzel, olajjal átfestve. Magyar határátkelő, 1986. február. Nátriumgőz-lámpák mély borostyán-narancs fénye, hideg zöldesszürke árnyékok. Nedves aszfalt, nyirkos, hideg téli levegő. Tört, tompa színek (nincs tiszta szín); alacsony telítettség, kivéve a nátriumnarancsot. Látható ecsetkezelés: a kép közepén, a lényegnél pontosabb és részletesebb, a kép szélei felé lazább, durvább. Finom filmszemcse, kissé emelt feketék, enyhe fényudvar a fényforrások körül. Valósághű arányok és anatómia, visszafogott, csendes hangulat, lassú rettegés, vér és erőszak nélkül. Nincs felirat, betű, logó, vízjel, aláírás, keret.

Szereplő: Bodóné, harmincas éveiben járó falusi asszony az 1970-es évek magyar vidékéről: sötét fejkendő, hosszú sötét gyapjúkabát munkaköpeny fölött, gumicsizma.

Messziről nézve éjjel, teljes alak: tökéletesen mozdulatlanul, egyenesen áll, jobb karját félig felemeli, mintha integetne vagy hívna valakit. Szinte sziluett, hátulról halvány nátriumnarancs peremfény; az arca ekkora távolságból nem olvasható. Nem áll semmin.

Formátum: álló, 2:3 képarány (1024×1536). Háttér: tökéletesen egyszínű, tiszta zöld (#00FF00), árnyalás és színátmenet nélkül, padlóárnyék és háttérfal nélkül, a témán ne legyen zöld visszaverődés. Ne fehér, ne átlátszó, ne sakktábla. Az egész alak férjen bele a képbe, minden oldalon üres sávval: semmi (haj, könyök, cipő, kabát) nem érhet a kép széléhez, és nem lóghat ki.
```

## C) Hátterek – parallax-rétegek, KÖD NÉLKÜL

Helyszínenként rétegek: L0 = távoli (kint), L1 = szoba, L2 = előtér. A Köd a rétegek közé kerül, shaderből (`shaders/rp_fog_card.gdshader`), ezért a képekre semmilyen köd nem kerülhet. A torony panorámája Köd-állapotonként (alap, tiszta, eszkalált) három panelből áll.

### C01 · Fülke – L0: kint (autópálya-átkelő)

- **Cél / hely a játékban:** A fülke ablakán át látszó külső tér; mögötte és előtte a Köd-rétegek.
- **Fájlnév:** `fulke_l0_kint.png` → `art/rp/env/fulke/fulke_l0_kint.png`
- **Méretarány:** 3:2 fekvő (1536×1024), a játék középről 16:9-re vágja
- **Háttér:** teljes jelenet, a szélekig festve
- **Melléklet a ChatGPT-be:** nincs (ez az első kép ebből)

**Prompt (EN):**

```text
Painterly cinematic realism: a still frame from a dark 1980s Eastern European night film, repainted by hand in oils. Hungarian border crossing, February 1986. Sodium-vapour street lighting (deep amber-orange) against cold green-grey shadows. Wet asphalt and damp, cold winter air. Broken, muted colours (no pure hues); low saturation except the sodium orange. Visible brushwork: tighter and more detailed at the centre of interest, looser and rougher toward the edges of the image. Soft film grain, slightly lifted blacks, gentle halation around light sources. Realistic proportions and anatomy, restrained and quiet mood, slow dread, no gore. No text, no letters, no logos, no watermark, no signature, no frame or border.

View from inside a border control booth through its large window (the window itself is not shown): the E5 motorway border crossing at Röszke at night, a wide concrete canopy with sodium lamps, wet asphalt with long orange reflections, a red-and-white barrier pole, a queue of TIR trucks and a Trabant waiting in the dark, lane markings, a dark flat horizon. No people in focus.

Format: landscape orientation, aspect ratio 3:2 (1536x1024). Full-bleed scene painted to every edge. Absolutely no fog, mist or haze in the image (the game adds its own fog in layers). No people unless described. Composition: the image will be cropped to 16:9 from the centre, so keep everything important out of the top and bottom 8%.
```

**Prompt (HU):**

```text
Festői, filmes realizmus: egy sötét, 1980-as évekbeli kelet-európai éjszakai film egyetlen kockája, kézzel, olajjal átfestve. Magyar határátkelő, 1986. február. Nátriumgőz-lámpák mély borostyán-narancs fénye, hideg zöldesszürke árnyékok. Nedves aszfalt, nyirkos, hideg téli levegő. Tört, tompa színek (nincs tiszta szín); alacsony telítettség, kivéve a nátriumnarancsot. Látható ecsetkezelés: a kép közepén, a lényegnél pontosabb és részletesebb, a kép szélei felé lazább, durvább. Finom filmszemcse, kissé emelt feketék, enyhe fényudvar a fényforrások körül. Valósághű arányok és anatómia, visszafogott, csendes hangulat, lassú rettegés, vér és erőszak nélkül. Nincs felirat, betű, logó, vízjel, aláírás, keret.

Kilátás egy határellenőrző fülke belsejéből, a nagy ablakán át (maga az ablak nem látszik): a röszkei E5-ös autópálya-határátkelő éjjel, széles beton előtető nátriumlámpákkal, vizes aszfalt hosszú narancs tükröződésekkel, piros-fehér sorompó, TIR-kamionok sora és egy Trabant várakozik a sötétben, sávjelölések, sötét, lapos horizont. Élesen látszó ember nincs.

Formátum: fekvő, 3:2 képarány (1536×1024). Teljes jelenet, minden szélig kifestve. A képen semmilyen köd, pára vagy homály ne legyen (a játék rétegekben maga adja a ködöt). Ember csak akkor, ha a leírás kéri. Kompozíció: a képet középről 16:9-re vágjuk, ezért a lényeg ne kerüljön a felső és alsó 8%-ba.
```

### C02 · Fülke – L1: belső (ablak kulcsolva)

- **Cél / hely a játékban:** A fülke belseje; az ablakon át az L0 és a Köd látszik.
- **Fájlnév:** `fulke_l1_belso.png` → `art/rp/env/fulke/fulke_l1_belso.png`
- **Méretarány:** 3:2 fekvő (1536×1024), a játék középről 16:9-re vágja
- **Háttér:** teljes jelenet, de az ablaküveg tiszta zöld #00FF00 (az import átlátszóvá teszi)
- **Melléklet a ChatGPT-be:** fulke_l0_kint.png (C01, a fény és a nézőpont miatt)

**Prompt (EN):**

```text
Painterly cinematic realism: a still frame from a dark 1980s Eastern European night film, repainted by hand in oils. Hungarian border crossing, February 1986. Sodium-vapour street lighting (deep amber-orange) against cold green-grey shadows. Wet asphalt and damp, cold winter air. Broken, muted colours (no pure hues); low saturation except the sodium orange. Visible brushwork: tighter and more detailed at the centre of interest, looser and rougher toward the edges of the image. Soft film grain, slightly lifted blacks, gentle halation around light sources. Realistic proportions and anatomy, restrained and quiet mood, slow dread, no gore. No text, no letters, no logos, no watermark, no signature, no frame or border.

First-person view from the officer's chair inside a small 1980s border control booth at night: one large window straight ahead in the middle of the wall, a sliding document hatch under it, walls with pinned circulars and a wall calendar (no readable text), a black bakelite telephone, a small electric heater, a metal filing tray. Lit by a single desk lamp and the orange spill from outside.

Format: landscape orientation, aspect ratio 3:2 (1536x1024). Fill every window-glass area with a perfectly flat, pure chroma green (#00FF00): no reflections, no raindrops, no frame shadow on it. Everything else is fully painted to the edges. Absolutely no fog, mist or haze in the image (the game adds its own fog in layers). No people unless described. Composition: the image will be cropped to 16:9 from the centre, so keep everything important out of the top and bottom 8%. Keep the same location, viewpoint, horizon, lighting and painting style as the attached image.
```

**Prompt (HU):**

```text
Festői, filmes realizmus: egy sötét, 1980-as évekbeli kelet-európai éjszakai film egyetlen kockája, kézzel, olajjal átfestve. Magyar határátkelő, 1986. február. Nátriumgőz-lámpák mély borostyán-narancs fénye, hideg zöldesszürke árnyékok. Nedves aszfalt, nyirkos, hideg téli levegő. Tört, tompa színek (nincs tiszta szín); alacsony telítettség, kivéve a nátriumnarancsot. Látható ecsetkezelés: a kép közepén, a lényegnél pontosabb és részletesebb, a kép szélei felé lazább, durvább. Finom filmszemcse, kissé emelt feketék, enyhe fényudvar a fényforrások körül. Valósághű arányok és anatómia, visszafogott, csendes hangulat, lassú rettegés, vér és erőszak nélkül. Nincs felirat, betű, logó, vízjel, aláírás, keret.

Első személyű nézet a tiszti székből egy kis, 1980-as évekbeli határellenőrző fülke belsejében, éjjel: egy nagy ablak szemben, a fal közepén, alatta tolóablakos iratnyílás, a falakon kitűzött körlevelek és falinaptár (olvasható szöveg nélkül), fekete bakelit telefon, kis elektromos hősugárzó, fém iratpolc. Egyetlen asztali lámpa és a kintről beömlő narancs fény világítja.

Formátum: fekvő, 3:2 képarány (1536×1024). Minden ablaküveg-felület legyen tökéletesen egyszínű, tiszta zöld (#00FF00): tükröződés, esőcsepp, keretárnyék nélkül. Minden más a szélekig ki van festve. A képen semmilyen köd, pára vagy homály ne legyen (a játék rétegekben maga adja a ködöt). Ember csak akkor, ha a leírás kéri. Kompozíció: a képet középről 16:9-re vágjuk, ezért a lényeg ne kerüljön a felső és alsó 8%-ba. Tartsd meg a csatolt kép helyszínét, nézőpontját, horizontját, fényeit és festésmódját.
```

### C03 · Fülke – L2: pult (előtér)

- **Cél / hely a játékban:** Az előtér: a pult széle, ide kerülnek az iratok és a kezek.
- **Fájlnév:** `fulke_l2_pult.png` → `art/rp/env/fulke/fulke_l2_pult.png`
- **Méretarány:** 3:2 fekvő (1536×1024), a játék középről 16:9-re vágja
- **Háttér:** átlátszó (PNG alfa); ha nem megy: tiszta zöld #00FF00 háttér, az import kivágja; széle: balra, jobbra, alul kifuthat
- **Melléklet a ChatGPT-be:** fulke_l1_belso.png (C02)

**Prompt (EN):**

```text
Painterly cinematic realism: a still frame from a dark 1980s Eastern European night film, repainted by hand in oils. Hungarian border crossing, February 1986. Sodium-vapour street lighting (deep amber-orange) against cold green-grey shadows. Wet asphalt and damp, cold winter air. Broken, muted colours (no pure hues); low saturation except the sodium orange. Visible brushwork: tighter and more detailed at the centre of interest, looser and rougher toward the edges of the image. Soft film grain, slightly lifted blacks, gentle halation around light sources. Realistic proportions and anatomy, restrained and quiet mood, slow dread, no gore. No text, no letters, no logos, no watermark, no signature, no frame or border.

Foreground element only: the front edge of a worn wooden document counter seen from the seated officer, running across the full width of the bottom third, with an ink pad, a wooden rubber stamp lying on its side, a pencil and a ceramic ashtray. Everything above the counter is empty.

Format: landscape orientation, aspect ratio 3:2 (1536x1024). Background: a perfectly flat, pure chroma green (#00FF00) with no shading, no gradient, no floor shadow, no backdrop, and no green reflected on the subject. Not white, not transparent, not a checkerboard. The subject may run off the left, right and bottom edges only; keep a clear empty margin at every other edge. Absolutely no fog, mist or haze in the image (the game adds its own fog in layers). No people unless described. Composition: the image will be cropped to 16:9 from the centre, so keep everything important out of the top and bottom 8%. Keep the same location, viewpoint, horizon, lighting and painting style as the attached image.
```

**Prompt (HU):**

```text
Festői, filmes realizmus: egy sötét, 1980-as évekbeli kelet-európai éjszakai film egyetlen kockája, kézzel, olajjal átfestve. Magyar határátkelő, 1986. február. Nátriumgőz-lámpák mély borostyán-narancs fénye, hideg zöldesszürke árnyékok. Nedves aszfalt, nyirkos, hideg téli levegő. Tört, tompa színek (nincs tiszta szín); alacsony telítettség, kivéve a nátriumnarancsot. Látható ecsetkezelés: a kép közepén, a lényegnél pontosabb és részletesebb, a kép szélei felé lazább, durvább. Finom filmszemcse, kissé emelt feketék, enyhe fényudvar a fényforrások körül. Valósághű arányok és anatómia, visszafogott, csendes hangulat, lassú rettegés, vér és erőszak nélkül. Nincs felirat, betű, logó, vízjel, aláírás, keret.

Csak előtér-elem: egy kopott fa iratpult első széle, az ülő tiszt szemszögéből, a kép alsó harmadában teljes szélességben, rajta bélyegzőpárna, egy oldalára fektetett fa bélyegző, ceruza és kerámia hamutál. A pult fölött minden üres.

Formátum: fekvő, 3:2 képarány (1536×1024). Háttér: tökéletesen egyszínű, tiszta zöld (#00FF00), árnyalás és színátmenet nélkül, padlóárnyék és háttérfal nélkül, a témán ne legyen zöld visszaverődés. Ne fehér, ne átlátszó, ne sakktábla. A téma csak a bal, a jobb és az alsó szélen futhat ki a képből; a többi szélnél maradjon üres sáv. A képen semmilyen köd, pára vagy homály ne legyen (a játék rétegekben maga adja a ködöt). Ember csak akkor, ha a leírás kéri. Kompozíció: a képet középről 16:9-re vágjuk, ezért a lényeg ne kerüljön a felső és alsó 8%-ba. Tartsd meg a csatolt kép helyszínét, nézőpontját, horizontját, fényeit és festésmódját.
```

### C04 · Ügyeleti szoba – L0: kint

- **Cél / hely a játékban:** Az ügyeleti szoba ablakán át: az udvar és a kerítés.
- **Fájlnév:** `ugyelet_l0_kint.png` → `art/rp/env/ugyelet/ugyelet_l0_kint.png`
- **Méretarány:** 3:2 fekvő (1536×1024), a játék középről 16:9-re vágja
- **Háttér:** teljes jelenet, a szélekig festve
- **Melléklet a ChatGPT-be:** nincs (ez az első kép ebből)

**Prompt (EN):**

```text
Painterly cinematic realism: a still frame from a dark 1980s Eastern European night film, repainted by hand in oils. Hungarian border crossing, February 1986. Sodium-vapour street lighting (deep amber-orange) against cold green-grey shadows. Wet asphalt and damp, cold winter air. Broken, muted colours (no pure hues); low saturation except the sodium orange. Visible brushwork: tighter and more detailed at the centre of interest, looser and rougher toward the edges of the image. Soft film grain, slightly lifted blacks, gentle halation around light sources. Realistic proportions and anatomy, restrained and quiet mood, slow dread, no gore. No text, no letters, no logos, no watermark, no signature, no frame or border.

View through a window at night onto the yard of a border guard station: a parked UAZ jeep and a Lada police car, a single sodium lamp on a concrete pole, a wire fence, puddles on cracked concrete, the motorway crossing glowing orange in the distance.

Format: landscape orientation, aspect ratio 3:2 (1536x1024). Full-bleed scene painted to every edge. Absolutely no fog, mist or haze in the image (the game adds its own fog in layers). No people unless described. Composition: the image will be cropped to 16:9 from the centre, so keep everything important out of the top and bottom 8%.
```

**Prompt (HU):**

```text
Festői, filmes realizmus: egy sötét, 1980-as évekbeli kelet-európai éjszakai film egyetlen kockája, kézzel, olajjal átfestve. Magyar határátkelő, 1986. február. Nátriumgőz-lámpák mély borostyán-narancs fénye, hideg zöldesszürke árnyékok. Nedves aszfalt, nyirkos, hideg téli levegő. Tört, tompa színek (nincs tiszta szín); alacsony telítettség, kivéve a nátriumnarancsot. Látható ecsetkezelés: a kép közepén, a lényegnél pontosabb és részletesebb, a kép szélei felé lazább, durvább. Finom filmszemcse, kissé emelt feketék, enyhe fényudvar a fényforrások körül. Valósághű arányok és anatómia, visszafogott, csendes hangulat, lassú rettegés, vér és erőszak nélkül. Nincs felirat, betű, logó, vízjel, aláírás, keret.

Kilátás éjjel egy ablakon át egy határőr-laktanya udvarára: parkoló UAZ terepjáró és egy Lada rendőrautó, egyetlen nátriumlámpa betonoszlopon, drótkerítés, tócsák repedezett betonon, a távolban narancsban izzik az autópálya-átkelő.

Formátum: fekvő, 3:2 képarány (1536×1024). Teljes jelenet, minden szélig kifestve. A képen semmilyen köd, pára vagy homály ne legyen (a játék rétegekben maga adja a ködöt). Ember csak akkor, ha a leírás kéri. Kompozíció: a képet középről 16:9-re vágjuk, ezért a lényeg ne kerüljön a felső és alsó 8%-ba.
```

### C05 · Ügyeleti szoba – L1: szoba (ablak kulcsolva)

- **Cél / hely a játékban:** Az ügyelet: telex balra, rádió jobbra, napló, jelentés.
- **Fájlnév:** `ugyelet_l1_szoba.png` → `art/rp/env/ugyelet/ugyelet_l1_szoba.png`
- **Méretarány:** 3:2 fekvő (1536×1024), a játék középről 16:9-re vágja
- **Háttér:** teljes jelenet, de az ablaküveg tiszta zöld #00FF00 (az import átlátszóvá teszi)
- **Melléklet a ChatGPT-be:** ugyelet_l0_kint.png (C04)

**Prompt (EN):**

```text
Painterly cinematic realism: a still frame from a dark 1980s Eastern European night film, repainted by hand in oils. Hungarian border crossing, February 1986. Sodium-vapour street lighting (deep amber-orange) against cold green-grey shadows. Wet asphalt and damp, cold winter air. Broken, muted colours (no pure hues); low saturation except the sodium orange. Visible brushwork: tighter and more detailed at the centre of interest, looser and rougher toward the edges of the image. Soft film grain, slightly lifted blacks, gentle halation around light sources. Realistic proportions and anatomy, restrained and quiet mood, slow dread, no gore. No text, no letters, no logos, no watermark, no signature, no frame or border.

Interior of a small 1980s border guard duty room at night, seen from behind the duty desk: a telex machine with paper tape on a stand to the left, a large military radio set with dials to the right, a wall map of sectors with pins, a window in the back wall with three potted pepper plants on the sill, a wall clock (no readable numbers), a coat rack with a greatcoat. Lit by a green-shaded desk lamp and a cold fluorescent tube.

Format: landscape orientation, aspect ratio 3:2 (1536x1024). Fill every window-glass area with a perfectly flat, pure chroma green (#00FF00): no reflections, no raindrops, no frame shadow on it. Everything else is fully painted to the edges. Absolutely no fog, mist or haze in the image (the game adds its own fog in layers). No people unless described. Composition: the image will be cropped to 16:9 from the centre, so keep everything important out of the top and bottom 8%. Keep the same location, viewpoint, horizon, lighting and painting style as the attached image.
```

**Prompt (HU):**

```text
Festői, filmes realizmus: egy sötét, 1980-as évekbeli kelet-európai éjszakai film egyetlen kockája, kézzel, olajjal átfestve. Magyar határátkelő, 1986. február. Nátriumgőz-lámpák mély borostyán-narancs fénye, hideg zöldesszürke árnyékok. Nedves aszfalt, nyirkos, hideg téli levegő. Tört, tompa színek (nincs tiszta szín); alacsony telítettség, kivéve a nátriumnarancsot. Látható ecsetkezelés: a kép közepén, a lényegnél pontosabb és részletesebb, a kép szélei felé lazább, durvább. Finom filmszemcse, kissé emelt feketék, enyhe fényudvar a fényforrások körül. Valósághű arányok és anatómia, visszafogott, csendes hangulat, lassú rettegés, vér és erőszak nélkül. Nincs felirat, betű, logó, vízjel, aláírás, keret.

Egy kis, 1980-as évekbeli határőr ügyeleti szoba belseje éjjel, az ügyeleti asztal mögül: balra állványon telexgép papírszalaggal, jobbra nagy katonai rádió tárcsákkal, a falon szektortérkép tűkkel, a hátsó falon ablak, a párkányon három cserép paprikapalánta, falióra (olvasható számok nélkül), fogas egy köpennyel. Zöld ernyős asztali lámpa és egy hideg neoncső világítja.

Formátum: fekvő, 3:2 képarány (1536×1024). Minden ablaküveg-felület legyen tökéletesen egyszínű, tiszta zöld (#00FF00): tükröződés, esőcsepp, keretárnyék nélkül. Minden más a szélekig ki van festve. A képen semmilyen köd, pára vagy homály ne legyen (a játék rétegekben maga adja a ködöt). Ember csak akkor, ha a leírás kéri. Kompozíció: a képet középről 16:9-re vágjuk, ezért a lényeg ne kerüljön a felső és alsó 8%-ba. Tartsd meg a csatolt kép helyszínét, nézőpontját, horizontját, fényeit és festésmódját.
```

### C06 · Ügyeleti szoba – L2: asztal (előtér)

- **Cél / hely a játékban:** Előtér: az ügyeleti asztal, ide kerül a jelentés-űrlap.
- **Fájlnév:** `ugyelet_l2_asztal.png` → `art/rp/env/ugyelet/ugyelet_l2_asztal.png`
- **Méretarány:** 3:2 fekvő (1536×1024), a játék középről 16:9-re vágja
- **Háttér:** átlátszó (PNG alfa); ha nem megy: tiszta zöld #00FF00 háttér, az import kivágja; széle: balra, jobbra, alul kifuthat
- **Melléklet a ChatGPT-be:** ugyelet_l1_szoba.png (C05)

**Prompt (EN):**

```text
Painterly cinematic realism: a still frame from a dark 1980s Eastern European night film, repainted by hand in oils. Hungarian border crossing, February 1986. Sodium-vapour street lighting (deep amber-orange) against cold green-grey shadows. Wet asphalt and damp, cold winter air. Broken, muted colours (no pure hues); low saturation except the sodium orange. Visible brushwork: tighter and more detailed at the centre of interest, looser and rougher toward the edges of the image. Soft film grain, slightly lifted blacks, gentle halation around light sources. Realistic proportions and anatomy, restrained and quiet mood, slow dread, no gore. No text, no letters, no logos, no watermark, no signature, no frame or border.

Foreground element only: the near edge of a worn duty desk across the full width of the bottom third, with an open logbook, a stack of blank forms, an enamel tea mug, a ballpoint pen and a heavy black desk telephone at the right. Everything above the desk is empty.

Format: landscape orientation, aspect ratio 3:2 (1536x1024). Background: a perfectly flat, pure chroma green (#00FF00) with no shading, no gradient, no floor shadow, no backdrop, and no green reflected on the subject. Not white, not transparent, not a checkerboard. The subject may run off the left, right and bottom edges only; keep a clear empty margin at every other edge. Absolutely no fog, mist or haze in the image (the game adds its own fog in layers). No people unless described. Composition: the image will be cropped to 16:9 from the centre, so keep everything important out of the top and bottom 8%. Keep the same location, viewpoint, horizon, lighting and painting style as the attached image.
```

**Prompt (HU):**

```text
Festői, filmes realizmus: egy sötét, 1980-as évekbeli kelet-európai éjszakai film egyetlen kockája, kézzel, olajjal átfestve. Magyar határátkelő, 1986. február. Nátriumgőz-lámpák mély borostyán-narancs fénye, hideg zöldesszürke árnyékok. Nedves aszfalt, nyirkos, hideg téli levegő. Tört, tompa színek (nincs tiszta szín); alacsony telítettség, kivéve a nátriumnarancsot. Látható ecsetkezelés: a kép közepén, a lényegnél pontosabb és részletesebb, a kép szélei felé lazább, durvább. Finom filmszemcse, kissé emelt feketék, enyhe fényudvar a fényforrások körül. Valósághű arányok és anatómia, visszafogott, csendes hangulat, lassú rettegés, vér és erőszak nélkül. Nincs felirat, betű, logó, vízjel, aláírás, keret.

Csak előtér-elem: egy kopott ügyeleti asztal közeli széle a kép alsó harmadában, teljes szélességben, rajta nyitott napló, üres űrlapok kötege, zománcos teásbögre, golyóstoll, jobbra nehéz fekete asztali telefon. Az asztal fölött minden üres.

Formátum: fekvő, 3:2 képarány (1536×1024). Háttér: tökéletesen egyszínű, tiszta zöld (#00FF00), árnyalás és színátmenet nélkül, padlóárnyék és háttérfal nélkül, a témán ne legyen zöld visszaverődés. Ne fehér, ne átlátszó, ne sakktábla. A téma csak a bal, a jobb és az alsó szélen futhat ki a képből; a többi szélnél maradjon üres sáv. A képen semmilyen köd, pára vagy homály ne legyen (a játék rétegekben maga adja a ködöt). Ember csak akkor, ha a leírás kéri. Kompozíció: a képet középről 16:9-re vágjuk, ezért a lényeg ne kerüljön a felső és alsó 8%-ba. Tartsd meg a csatolt kép helyszínét, nézőpontját, horizontját, fényeit és festésmódját.
```

### C07 · Fegyverszoba – L0: szoba (szekrény zárva)

- **Cél / hely a játékban:** Fegyverszoba alapállapot: zárt fegyverszekrény.
- **Fájlnév:** `fegyver_l0_szoba.png` → `art/rp/env/fegyver/fegyver_l0_szoba.png`
- **Méretarány:** 3:2 fekvő (1536×1024), a játék középről 16:9-re vágja
- **Háttér:** teljes jelenet, a szélekig festve
- **Melléklet a ChatGPT-be:** nincs (ez az első kép ebből)

**Prompt (EN):**

```text
Painterly cinematic realism: a still frame from a dark 1980s Eastern European night film, repainted by hand in oils. Hungarian border crossing, February 1986. Sodium-vapour street lighting (deep amber-orange) against cold green-grey shadows. Wet asphalt and damp, cold winter air. Broken, muted colours (no pure hues); low saturation except the sodium orange. Visible brushwork: tighter and more detailed at the centre of interest, looser and rougher toward the edges of the image. Soft film grain, slightly lifted blacks, gentle halation around light sources. Realistic proportions and anatomy, restrained and quiet mood, slow dread, no gore. No text, no letters, no logos, no watermark, no signature, no frame or border.

Interior of a small, windowless 1980s border guard armoury at night: a tall grey steel weapon cabinet with closed double doors and a padlock hasp against the back wall, a narrow wooden issue counter, a wall-mounted rifle rack (empty) behind wire mesh, a single caged ceiling lamp, painted concrete walls with damp stains. A small grey-and-white kitten sleeps on top of the cabinet.

Format: landscape orientation, aspect ratio 3:2 (1536x1024). Full-bleed scene painted to every edge. Absolutely no fog, mist or haze in the image (the game adds its own fog in layers). No people unless described. Composition: the image will be cropped to 16:9 from the centre, so keep everything important out of the top and bottom 8%.
```

**Prompt (HU):**

```text
Festői, filmes realizmus: egy sötét, 1980-as évekbeli kelet-európai éjszakai film egyetlen kockája, kézzel, olajjal átfestve. Magyar határátkelő, 1986. február. Nátriumgőz-lámpák mély borostyán-narancs fénye, hideg zöldesszürke árnyékok. Nedves aszfalt, nyirkos, hideg téli levegő. Tört, tompa színek (nincs tiszta szín); alacsony telítettség, kivéve a nátriumnarancsot. Látható ecsetkezelés: a kép közepén, a lényegnél pontosabb és részletesebb, a kép szélei felé lazább, durvább. Finom filmszemcse, kissé emelt feketék, enyhe fényudvar a fényforrások körül. Valósághű arányok és anatómia, visszafogott, csendes hangulat, lassú rettegés, vér és erőszak nélkül. Nincs felirat, betű, logó, vízjel, aláírás, keret.

Egy kis, ablaktalan, 1980-as évekbeli határőr fegyverszoba belseje éjjel: a hátsó falnál magas, szürke acél fegyverszekrény zárt kétszárnyú ajtóval és lakatpánttal, keskeny fa kiadópult, a falon dróthálós (üres) fegyverállvány, egyetlen rácsos mennyezeti lámpa, festett betonfal nyirkos foltokkal. A szekrény tetején egy kis szürke-fehér kiscica alszik.

Formátum: fekvő, 3:2 képarány (1536×1024). Teljes jelenet, minden szélig kifestve. A képen semmilyen köd, pára vagy homály ne legyen (a játék rétegekben maga adja a ködöt). Ember csak akkor, ha a leírás kéri. Kompozíció: a képet középről 16:9-re vágjuk, ezért a lényeg ne kerüljön a felső és alsó 8%-ba.
```

### C08 · Fegyverszoba – L0 változat: szekrény nyitva

- **Cél / hely a játékban:** Kiadáskor és visszavételkor a nyitott szekrény.
- **Fájlnév:** `fegyver_l0_szoba_nyitva.png` → `art/rp/env/fegyver/fegyver_l0_szoba_nyitva.png`
- **Méretarány:** 3:2 fekvő (1536×1024), a játék középről 16:9-re vágja
- **Háttér:** teljes jelenet, a szélekig festve
- **Melléklet a ChatGPT-be:** fegyver_l0_szoba.png (C07) – „szerkeszd ezt a képet”

**Prompt (EN):**

```text
Painterly cinematic realism: a still frame from a dark 1980s Eastern European night film, repainted by hand in oils. Hungarian border crossing, February 1986. Sodium-vapour street lighting (deep amber-orange) against cold green-grey shadows. Wet asphalt and damp, cold winter air. Broken, muted colours (no pure hues); low saturation except the sodium orange. Visible brushwork: tighter and more detailed at the centre of interest, looser and rougher toward the edges of the image. Soft film grain, slightly lifted blacks, gentle halation around light sources. Realistic proportions and anatomy, restrained and quiet mood, slow dread, no gore. No text, no letters, no logos, no watermark, no signature, no frame or border.

The exact same armoury image, unchanged in every detail, except that the steel cabinet's double doors now stand open: inside, a row of PA-63 pistols in numbered slots and two AMD-65 rifles upright, cardboard ammunition boxes on a shelf. The kitten still sleeps on top.

Format: landscape orientation, aspect ratio 3:2 (1536x1024). Full-bleed scene painted to every edge. Absolutely no fog, mist or haze in the image (the game adds its own fog in layers). No people unless described. Composition: the image will be cropped to 16:9 from the centre, so keep everything important out of the top and bottom 8%. Keep the same location, viewpoint, horizon, lighting and painting style as the attached image.
```

**Prompt (HU):**

```text
Festői, filmes realizmus: egy sötét, 1980-as évekbeli kelet-európai éjszakai film egyetlen kockája, kézzel, olajjal átfestve. Magyar határátkelő, 1986. február. Nátriumgőz-lámpák mély borostyán-narancs fénye, hideg zöldesszürke árnyékok. Nedves aszfalt, nyirkos, hideg téli levegő. Tört, tompa színek (nincs tiszta szín); alacsony telítettség, kivéve a nátriumnarancsot. Látható ecsetkezelés: a kép közepén, a lényegnél pontosabb és részletesebb, a kép szélei felé lazább, durvább. Finom filmszemcse, kissé emelt feketék, enyhe fényudvar a fényforrások körül. Valósághű arányok és anatómia, visszafogott, csendes hangulat, lassú rettegés, vér és erőszak nélkül. Nincs felirat, betű, logó, vízjel, aláírás, keret.

Pontosan ugyanaz a fegyverszoba-kép, minden részletében változatlanul, csak az acélszekrény kétszárnyú ajtaja most nyitva áll: bent egy sor PA-63 pisztoly számozott helyeken, két AMD-65 gépkarabély függőlegesen, a polcon kartondoboz lőszer. A kiscica továbbra is a tetején alszik.

Formátum: fekvő, 3:2 képarány (1536×1024). Teljes jelenet, minden szélig kifestve. A képen semmilyen köd, pára vagy homály ne legyen (a játék rétegekben maga adja a ködöt). Ember csak akkor, ha a leírás kéri. Kompozíció: a képet középről 16:9-re vágjuk, ezért a lényeg ne kerüljön a felső és alsó 8%-ba. Tartsd meg a csatolt kép helyszínét, nézőpontját, horizontját, fényeit és festésmódját.
```

### C09 · Fegyverszoba – L2: pult (előtér)

- **Cél / hely a játékban:** Előtér: a fegyverkönyv és a lőszertálca a kiadópulton.
- **Fájlnév:** `fegyver_l2_pult.png` → `art/rp/env/fegyver/fegyver_l2_pult.png`
- **Méretarány:** 3:2 fekvő (1536×1024), a játék középről 16:9-re vágja
- **Háttér:** átlátszó (PNG alfa); ha nem megy: tiszta zöld #00FF00 háttér, az import kivágja; széle: balra, jobbra, alul kifuthat
- **Melléklet a ChatGPT-be:** fegyver_l0_szoba.png (C07)

**Prompt (EN):**

```text
Painterly cinematic realism: a still frame from a dark 1980s Eastern European night film, repainted by hand in oils. Hungarian border crossing, February 1986. Sodium-vapour street lighting (deep amber-orange) against cold green-grey shadows. Wet asphalt and damp, cold winter air. Broken, muted colours (no pure hues); low saturation except the sodium orange. Visible brushwork: tighter and more detailed at the centre of interest, looser and rougher toward the edges of the image. Soft film grain, slightly lifted blacks, gentle halation around light sources. Realistic proportions and anatomy, restrained and quiet mood, slow dread, no gore. No text, no letters, no logos, no watermark, no signature, no frame or border.

Foreground element only: the near edge of a wooden issue counter across the full width of the bottom third, with an open, thick, cloth-bound weapons register, a small enamel tray with seven loose 9 mm cartridges, and an empty pistol magazine. Everything above the counter is empty.

Format: landscape orientation, aspect ratio 3:2 (1536x1024). Background: a perfectly flat, pure chroma green (#00FF00) with no shading, no gradient, no floor shadow, no backdrop, and no green reflected on the subject. Not white, not transparent, not a checkerboard. The subject may run off the left, right and bottom edges only; keep a clear empty margin at every other edge. Absolutely no fog, mist or haze in the image (the game adds its own fog in layers). No people unless described. Composition: the image will be cropped to 16:9 from the centre, so keep everything important out of the top and bottom 8%. Keep the same location, viewpoint, horizon, lighting and painting style as the attached image.
```

**Prompt (HU):**

```text
Festői, filmes realizmus: egy sötét, 1980-as évekbeli kelet-európai éjszakai film egyetlen kockája, kézzel, olajjal átfestve. Magyar határátkelő, 1986. február. Nátriumgőz-lámpák mély borostyán-narancs fénye, hideg zöldesszürke árnyékok. Nedves aszfalt, nyirkos, hideg téli levegő. Tört, tompa színek (nincs tiszta szín); alacsony telítettség, kivéve a nátriumnarancsot. Látható ecsetkezelés: a kép közepén, a lényegnél pontosabb és részletesebb, a kép szélei felé lazább, durvább. Finom filmszemcse, kissé emelt feketék, enyhe fényudvar a fényforrások körül. Valósághű arányok és anatómia, visszafogott, csendes hangulat, lassú rettegés, vér és erőszak nélkül. Nincs felirat, betű, logó, vízjel, aláírás, keret.

Csak előtér-elem: egy fa kiadópult közeli széle a kép alsó harmadában, teljes szélességben, rajta nyitott, vastag, vászonkötésű fegyverkönyv, kis zománctálca hét darab, szabadon fekvő 9 mm-es tölténnyel, és egy üres pisztolytár. A pult fölött minden üres.

Formátum: fekvő, 3:2 képarány (1536×1024). Háttér: tökéletesen egyszínű, tiszta zöld (#00FF00), árnyalás és színátmenet nélkül, padlóárnyék és háttérfal nélkül, a témán ne legyen zöld visszaverődés. Ne fehér, ne átlátszó, ne sakktábla. A téma csak a bal, a jobb és az alsó szélen futhat ki a képből; a többi szélnél maradjon üres sáv. A képen semmilyen köd, pára vagy homály ne legyen (a játék rétegekben maga adja a ködöt). Ember csak akkor, ha a leírás kéri. Kompozíció: a képet középről 16:9-re vágjuk, ezért a lényeg ne kerüljön a felső és alsó 8%-ba. Tartsd meg a csatolt kép helyszínét, nézőpontját, horizontját, fényeit és festésmódját.
```

### C10 · Torony – L2: ablakkeret (előtér, kulcsolva)

- **Cél / hely a játékban:** A torony belseje: ablakkeret és távcső; mögötte a panoráma és a Köd.
- **Fájlnév:** `torony_l2_keret.png` → `art/rp/env/torony/torony_l2_keret.png`
- **Méretarány:** 3:2 fekvő (1536×1024), a játék középről 16:9-re vágja
- **Háttér:** teljes jelenet, de az ablaküveg tiszta zöld #00FF00 (az import átlátszóvá teszi)
- **Melléklet a ChatGPT-be:** nincs (ez az első kép ebből)

**Prompt (EN):**

```text
Painterly cinematic realism: a still frame from a dark 1980s Eastern European night film, repainted by hand in oils. Hungarian border crossing, February 1986. Sodium-vapour street lighting (deep amber-orange) against cold green-grey shadows. Wet asphalt and damp, cold winter air. Broken, muted colours (no pure hues); low saturation except the sodium orange. Visible brushwork: tighter and more detailed at the centre of interest, looser and rougher toward the edges of the image. Soft film grain, slightly lifted blacks, gentle halation around light sources. Realistic proportions and anatomy, restrained and quiet mood, slow dread, no gore. No text, no letters, no logos, no watermark, no signature, no frame or border.

First-person view from inside a concrete border watchtower cabin at night: a wide window band with thin steel mullions across the middle of the image, a heavy pair of binoculars on a swivel mount on the sill, a field telephone, a switch for the sector floodlight. The view outside is not painted.

Format: landscape orientation, aspect ratio 3:2 (1536x1024). Fill every window-glass area with a perfectly flat, pure chroma green (#00FF00): no reflections, no raindrops, no frame shadow on it. Everything else is fully painted to the edges. Absolutely no fog, mist or haze in the image (the game adds its own fog in layers). No people unless described. Composition: the image will be cropped to 16:9 from the centre, so keep everything important out of the top and bottom 8%.
```

**Prompt (HU):**

```text
Festői, filmes realizmus: egy sötét, 1980-as évekbeli kelet-európai éjszakai film egyetlen kockája, kézzel, olajjal átfestve. Magyar határátkelő, 1986. február. Nátriumgőz-lámpák mély borostyán-narancs fénye, hideg zöldesszürke árnyékok. Nedves aszfalt, nyirkos, hideg téli levegő. Tört, tompa színek (nincs tiszta szín); alacsony telítettség, kivéve a nátriumnarancsot. Látható ecsetkezelés: a kép közepén, a lényegnél pontosabb és részletesebb, a kép szélei felé lazább, durvább. Finom filmszemcse, kissé emelt feketék, enyhe fényudvar a fényforrások körül. Valósághű arányok és anatómia, visszafogott, csendes hangulat, lassú rettegés, vér és erőszak nélkül. Nincs felirat, betű, logó, vízjel, aláírás, keret.

Első személyű nézet egy beton határőrtorony fülkéjéből éjjel: széles ablaksáv vékony acél osztóbordákkal a kép közepén, a párkányon forgatható tartón nehéz távcső, tábori telefon, a szektor-fényszóró kapcsolója. A kinti kilátás nincs megfestve.

Formátum: fekvő, 3:2 képarány (1536×1024). Minden ablaküveg-felület legyen tökéletesen egyszínű, tiszta zöld (#00FF00): tükröződés, esőcsepp, keretárnyék nélkül. Minden más a szélekig ki van festve. A képen semmilyen köd, pára vagy homály ne legyen (a játék rétegekben maga adja a ködöt). Ember csak akkor, ha a leírás kéri. Kompozíció: a képet középről 16:9-re vágjuk, ezért a lényeg ne kerüljön a felső és alsó 8%-ba.
```

### C11 · Torony panoráma – alap, középső panel

- **Cél / hely a játékban:** A torony panorámája (3. éj, a megnyitás); a Köd-szint választja ki az állapotot. A három panel egymás mellé kerül, kb. 15% átfedéssel.
- **Fájlnév:** `torony_alap_kozep.png` → `art/rp/env/torony/torony_alap_kozep.png`
- **Méretarány:** 3:2 fekvő (1536×1024)
- **Háttér:** teljes jelenet, a szélekig festve
- **Melléklet a ChatGPT-be:** nincs (ez az első kép ebből)

**Prompt (EN):**

```text
Painterly cinematic realism: a still frame from a dark 1980s Eastern European night film, repainted by hand in oils. Hungarian border crossing, February 1986. Sodium-vapour street lighting (deep amber-orange) against cold green-grey shadows. Wet asphalt and damp, cold winter air. Broken, muted colours (no pure hues); low saturation except the sodium orange. Visible brushwork: tighter and more detailed at the centre of interest, looser and rougher toward the edges of the image. Soft film grain, slightly lifted blacks, gentle halation around light sources. Realistic proportions and anatomy, restrained and quiet mood, slow dread, no gore. No text, no letters, no logos, no watermark, no signature, no frame or border.

Night view from a watchtower over the flat border landscape near Röszke, centre panel: flat winter fields, the rooftops and church spire of Röszke village. Scattered lit windows in the village. No people or figures anywhere in the image (the game places them separately). Same horizon height across all panels; leave about 15% overlap at the side edges for joining.

Format: landscape orientation, aspect ratio 3:2 (1536x1024). Full-bleed scene painted to every edge. Absolutely no fog, mist or haze in the image (the game adds its own fog in layers). No people unless described.
```

**Prompt (HU):**

```text
Festői, filmes realizmus: egy sötét, 1980-as évekbeli kelet-európai éjszakai film egyetlen kockája, kézzel, olajjal átfestve. Magyar határátkelő, 1986. február. Nátriumgőz-lámpák mély borostyán-narancs fénye, hideg zöldesszürke árnyékok. Nedves aszfalt, nyirkos, hideg téli levegő. Tört, tompa színek (nincs tiszta szín); alacsony telítettség, kivéve a nátriumnarancsot. Látható ecsetkezelés: a kép közepén, a lényegnél pontosabb és részletesebb, a kép szélei felé lazább, durvább. Finom filmszemcse, kissé emelt feketék, enyhe fényudvar a fényforrások körül. Valósághű arányok és anatómia, visszafogott, csendes hangulat, lassú rettegés, vér és erőszak nélkül. Nincs felirat, betű, logó, vízjel, aláírás, keret.

Éjszakai kilátás egy őrtoronyból a Röszke melletti sík határvidékre, középső panel: sík téli földek, Röszke falu háztetői és templomtornya. A faluban néhány ablak világít. Sehol nincs ember vagy alak a képen (azokat a játék külön teszi rá). A horizont minden panelen ugyanott van; az oldalsó szélekhez kb. 15% átfedést hagyj az illesztéshez.

Formátum: fekvő, 3:2 képarány (1536×1024). Teljes jelenet, minden szélig kifestve. A képen semmilyen köd, pára vagy homály ne legyen (a játék rétegekben maga adja a ködöt). Ember csak akkor, ha a leírás kéri.
```

### C12 · Torony panoráma – alap, bal panel

- **Cél / hely a játékban:** A torony panorámája (3. éj, a megnyitás); a Köd-szint választja ki az állapotot. A három panel egymás mellé kerül, kb. 15% átfedéssel.
- **Fájlnév:** `torony_alap_bal.png` → `art/rp/env/torony/torony_alap_bal.png`
- **Méretarány:** 3:2 fekvő (1536×1024)
- **Háttér:** teljes jelenet, a szélekig festve
- **Melléklet a ChatGPT-be:** torony_alap_kozep.png (C11; „folytasd balra”)

**Prompt (EN):**

```text
Painterly cinematic realism: a still frame from a dark 1980s Eastern European night film, repainted by hand in oils. Hungarian border crossing, February 1986. Sodium-vapour street lighting (deep amber-orange) against cold green-grey shadows. Wet asphalt and damp, cold winter air. Broken, muted colours (no pure hues); low saturation except the sodium orange. Visible brushwork: tighter and more detailed at the centre of interest, looser and rougher toward the edges of the image. Soft film grain, slightly lifted blacks, gentle halation around light sources. Realistic proportions and anatomy, restrained and quiet mood, slow dread, no gore. No text, no letters, no logos, no watermark, no signature, no frame or border.

Night view from a watchtower over the flat border landscape near Röszke, left panel: the E5 motorway and the border crossing canopy with its sodium lamps and a queue of trucks. Normal night traffic: a few trucks waiting, the canopy brightly lit. No people or figures anywhere in the image (the game places them separately). Same horizon height across all panels; leave about 15% overlap at the side edges for joining.

Format: landscape orientation, aspect ratio 3:2 (1536x1024). Full-bleed scene painted to every edge. Absolutely no fog, mist or haze in the image (the game adds its own fog in layers). No people unless described. Keep the same location, viewpoint, horizon, lighting and painting style as the attached image.
```

**Prompt (HU):**

```text
Festői, filmes realizmus: egy sötét, 1980-as évekbeli kelet-európai éjszakai film egyetlen kockája, kézzel, olajjal átfestve. Magyar határátkelő, 1986. február. Nátriumgőz-lámpák mély borostyán-narancs fénye, hideg zöldesszürke árnyékok. Nedves aszfalt, nyirkos, hideg téli levegő. Tört, tompa színek (nincs tiszta szín); alacsony telítettség, kivéve a nátriumnarancsot. Látható ecsetkezelés: a kép közepén, a lényegnél pontosabb és részletesebb, a kép szélei felé lazább, durvább. Finom filmszemcse, kissé emelt feketék, enyhe fényudvar a fényforrások körül. Valósághű arányok és anatómia, visszafogott, csendes hangulat, lassú rettegés, vér és erőszak nélkül. Nincs felirat, betű, logó, vízjel, aláírás, keret.

Éjszakai kilátás egy őrtoronyból a Röszke melletti sík határvidékre, bal panel: az E5-ös autópálya és az átkelő előtetője nátriumlámpákkal, kamionsorral. Szokásos éjszakai forgalom: néhány várakozó kamion, az előtető fényesen kivilágítva. Sehol nincs ember vagy alak a képen (azokat a játék külön teszi rá). A horizont minden panelen ugyanott van; az oldalsó szélekhez kb. 15% átfedést hagyj az illesztéshez.

Formátum: fekvő, 3:2 képarány (1536×1024). Teljes jelenet, minden szélig kifestve. A képen semmilyen köd, pára vagy homály ne legyen (a játék rétegekben maga adja a ködöt). Ember csak akkor, ha a leírás kéri. Tartsd meg a csatolt kép helyszínét, nézőpontját, horizontját, fényeit és festésmódját.
```

### C13 · Torony panoráma – alap, jobb panel

- **Cél / hely a játékban:** A torony panorámája (3. éj, a megnyitás); a Köd-szint választja ki az állapotot. A három panel egymás mellé kerül, kb. 15% átfedéssel.
- **Fájlnév:** `torony_alap_jobb.png` → `art/rp/env/torony/torony_alap_jobb.png`
- **Méretarány:** 3:2 fekvő (1536×1024)
- **Háttér:** teljes jelenet, a szélekig festve
- **Melléklet a ChatGPT-be:** torony_alap_kozep.png (C11; „folytasd jobbra”)

**Prompt (EN):**

```text
Painterly cinematic realism: a still frame from a dark 1980s Eastern European night film, repainted by hand in oils. Hungarian border crossing, February 1986. Sodium-vapour street lighting (deep amber-orange) against cold green-grey shadows. Wet asphalt and damp, cold winter air. Broken, muted colours (no pure hues); low saturation except the sodium orange. Visible brushwork: tighter and more detailed at the centre of interest, looser and rougher toward the edges of the image. Soft film grain, slightly lifted blacks, gentle halation around light sources. Realistic proportions and anatomy, restrained and quiet mood, slow dread, no gore. No text, no letters, no logos, no watermark, no signature, no frame or border.

Night view from a watchtower over the flat border landscape near Röszke, right panel: the dark Tisza oxbow with reeds and, beyond it, the ruin of the abandoned old border crossing No. 2 (a small booth and a broken barrier). The reeds still, the water black, the old booth dark. No people or figures anywhere in the image (the game places them separately). Same horizon height across all panels; leave about 15% overlap at the side edges for joining.

Format: landscape orientation, aspect ratio 3:2 (1536x1024). Full-bleed scene painted to every edge. Absolutely no fog, mist or haze in the image (the game adds its own fog in layers). No people unless described. Keep the same location, viewpoint, horizon, lighting and painting style as the attached image.
```

**Prompt (HU):**

```text
Festői, filmes realizmus: egy sötét, 1980-as évekbeli kelet-európai éjszakai film egyetlen kockája, kézzel, olajjal átfestve. Magyar határátkelő, 1986. február. Nátriumgőz-lámpák mély borostyán-narancs fénye, hideg zöldesszürke árnyékok. Nedves aszfalt, nyirkos, hideg téli levegő. Tört, tompa színek (nincs tiszta szín); alacsony telítettség, kivéve a nátriumnarancsot. Látható ecsetkezelés: a kép közepén, a lényegnél pontosabb és részletesebb, a kép szélei felé lazább, durvább. Finom filmszemcse, kissé emelt feketék, enyhe fényudvar a fényforrások körül. Valósághű arányok és anatómia, visszafogott, csendes hangulat, lassú rettegés, vér és erőszak nélkül. Nincs felirat, betű, logó, vízjel, aláírás, keret.

Éjszakai kilátás egy őrtoronyból a Röszke melletti sík határvidékre, jobb panel: a sötét tiszai holtág nádassal, mögötte az elhagyott régi 2-es átkelő romja (kis fülke és törött sorompó). A nádas mozdulatlan, a víz fekete, a régi fülke sötét. Sehol nincs ember vagy alak a képen (azokat a játék külön teszi rá). A horizont minden panelen ugyanott van; az oldalsó szélekhez kb. 15% átfedést hagyj az illesztéshez.

Formátum: fekvő, 3:2 képarány (1536×1024). Teljes jelenet, minden szélig kifestve. A képen semmilyen köd, pára vagy homály ne legyen (a játék rétegekben maga adja a ködöt). Ember csak akkor, ha a leírás kéri. Tartsd meg a csatolt kép helyszínét, nézőpontját, horizontját, fényeit és festésmódját.
```

### C14 · Torony panoráma – tiszta, középső panel

- **Cél / hely a játékban:** A torony panorámája (deszkaláció, jó döntések után); a Köd-szint választja ki az állapotot. A három panel egymás mellé kerül, kb. 15% átfedéssel.
- **Fájlnév:** `torony_tiszta_kozep.png` → `art/rp/env/torony/torony_tiszta_kozep.png`
- **Méretarány:** 3:2 fekvő (1536×1024)
- **Háttér:** teljes jelenet, a szélekig festve
- **Melléklet a ChatGPT-be:** torony_alap_kozep.png (ugyanaz a nézet; csak a leírt tartalom változik)

**Prompt (EN):**

```text
Painterly cinematic realism: a still frame from a dark 1980s Eastern European night film, repainted by hand in oils. Hungarian border crossing, February 1986. Sodium-vapour street lighting (deep amber-orange) against cold green-grey shadows. Wet asphalt and damp, cold winter air. Broken, muted colours (no pure hues); low saturation except the sodium orange. Visible brushwork: tighter and more detailed at the centre of interest, looser and rougher toward the edges of the image. Soft film grain, slightly lifted blacks, gentle halation around light sources. Realistic proportions and anatomy, restrained and quiet mood, slow dread, no gore. No text, no letters, no logos, no watermark, no signature, no frame or border.

Night view from a watchtower over the flat border landscape near Röszke, centre panel: flat winter fields, the rooftops and church spire of Röszke village. A clear, quiet night: the village dark and asleep, stars above the spire. No people or figures anywhere in the image (the game places them separately). Same horizon height across all panels; leave about 15% overlap at the side edges for joining.

Format: landscape orientation, aspect ratio 3:2 (1536x1024). Full-bleed scene painted to every edge. Absolutely no fog, mist or haze in the image (the game adds its own fog in layers). No people unless described. Keep the same location, viewpoint, horizon, lighting and painting style as the attached image.
```

**Prompt (HU):**

```text
Festői, filmes realizmus: egy sötét, 1980-as évekbeli kelet-európai éjszakai film egyetlen kockája, kézzel, olajjal átfestve. Magyar határátkelő, 1986. február. Nátriumgőz-lámpák mély borostyán-narancs fénye, hideg zöldesszürke árnyékok. Nedves aszfalt, nyirkos, hideg téli levegő. Tört, tompa színek (nincs tiszta szín); alacsony telítettség, kivéve a nátriumnarancsot. Látható ecsetkezelés: a kép közepén, a lényegnél pontosabb és részletesebb, a kép szélei felé lazább, durvább. Finom filmszemcse, kissé emelt feketék, enyhe fényudvar a fényforrások körül. Valósághű arányok és anatómia, visszafogott, csendes hangulat, lassú rettegés, vér és erőszak nélkül. Nincs felirat, betű, logó, vízjel, aláírás, keret.

Éjszakai kilátás egy őrtoronyból a Röszke melletti sík határvidékre, középső panel: sík téli földek, Röszke falu háztetői és templomtornya. Tiszta, csendes éjszaka: a falu sötét és alszik, csillagok a templomtorony fölött. Sehol nincs ember vagy alak a képen (azokat a játék külön teszi rá). A horizont minden panelen ugyanott van; az oldalsó szélekhez kb. 15% átfedést hagyj az illesztéshez.

Formátum: fekvő, 3:2 képarány (1536×1024). Teljes jelenet, minden szélig kifestve. A képen semmilyen köd, pára vagy homály ne legyen (a játék rétegekben maga adja a ködöt). Ember csak akkor, ha a leírás kéri. Tartsd meg a csatolt kép helyszínét, nézőpontját, horizontját, fényeit és festésmódját.
```

### C15 · Torony panoráma – tiszta, bal panel

- **Cél / hely a játékban:** A torony panorámája (deszkaláció, jó döntések után); a Köd-szint választja ki az állapotot. A három panel egymás mellé kerül, kb. 15% átfedéssel.
- **Fájlnév:** `torony_tiszta_bal.png` → `art/rp/env/torony/torony_tiszta_bal.png`
- **Méretarány:** 3:2 fekvő (1536×1024)
- **Háttér:** teljes jelenet, a szélekig festve
- **Melléklet a ChatGPT-be:** torony_alap_bal.png (ugyanaz a nézet; csak a leírt tartalom változik)

**Prompt (EN):**

```text
Painterly cinematic realism: a still frame from a dark 1980s Eastern European night film, repainted by hand in oils. Hungarian border crossing, February 1986. Sodium-vapour street lighting (deep amber-orange) against cold green-grey shadows. Wet asphalt and damp, cold winter air. Broken, muted colours (no pure hues); low saturation except the sodium orange. Visible brushwork: tighter and more detailed at the centre of interest, looser and rougher toward the edges of the image. Soft film grain, slightly lifted blacks, gentle halation around light sources. Realistic proportions and anatomy, restrained and quiet mood, slow dread, no gore. No text, no letters, no logos, no watermark, no signature, no frame or border.

Night view from a watchtower over the flat border landscape near Röszke, left panel: the E5 motorway and the border crossing canopy with its sodium lamps and a queue of trucks. A clear, quiet night: the motorway almost deserted, one lone truck. No people or figures anywhere in the image (the game places them separately). Same horizon height across all panels; leave about 15% overlap at the side edges for joining.

Format: landscape orientation, aspect ratio 3:2 (1536x1024). Full-bleed scene painted to every edge. Absolutely no fog, mist or haze in the image (the game adds its own fog in layers). No people unless described. Keep the same location, viewpoint, horizon, lighting and painting style as the attached image.
```

**Prompt (HU):**

```text
Festői, filmes realizmus: egy sötét, 1980-as évekbeli kelet-európai éjszakai film egyetlen kockája, kézzel, olajjal átfestve. Magyar határátkelő, 1986. február. Nátriumgőz-lámpák mély borostyán-narancs fénye, hideg zöldesszürke árnyékok. Nedves aszfalt, nyirkos, hideg téli levegő. Tört, tompa színek (nincs tiszta szín); alacsony telítettség, kivéve a nátriumnarancsot. Látható ecsetkezelés: a kép közepén, a lényegnél pontosabb és részletesebb, a kép szélei felé lazább, durvább. Finom filmszemcse, kissé emelt feketék, enyhe fényudvar a fényforrások körül. Valósághű arányok és anatómia, visszafogott, csendes hangulat, lassú rettegés, vér és erőszak nélkül. Nincs felirat, betű, logó, vízjel, aláírás, keret.

Éjszakai kilátás egy őrtoronyból a Röszke melletti sík határvidékre, bal panel: az E5-ös autópálya és az átkelő előtetője nátriumlámpákkal, kamionsorral. Tiszta, csendes éjszaka: az autópálya szinte néptelen, egyetlen kamion. Sehol nincs ember vagy alak a képen (azokat a játék külön teszi rá). A horizont minden panelen ugyanott van; az oldalsó szélekhez kb. 15% átfedést hagyj az illesztéshez.

Formátum: fekvő, 3:2 képarány (1536×1024). Teljes jelenet, minden szélig kifestve. A képen semmilyen köd, pára vagy homály ne legyen (a játék rétegekben maga adja a ködöt). Ember csak akkor, ha a leírás kéri. Tartsd meg a csatolt kép helyszínét, nézőpontját, horizontját, fényeit és festésmódját.
```

### C16 · Torony panoráma – tiszta, jobb panel

- **Cél / hely a játékban:** A torony panorámája (deszkaláció, jó döntések után); a Köd-szint választja ki az állapotot. A három panel egymás mellé kerül, kb. 15% átfedéssel.
- **Fájlnév:** `torony_tiszta_jobb.png` → `art/rp/env/torony/torony_tiszta_jobb.png`
- **Méretarány:** 3:2 fekvő (1536×1024)
- **Háttér:** teljes jelenet, a szélekig festve
- **Melléklet a ChatGPT-be:** torony_alap_jobb.png (ugyanaz a nézet; csak a leírt tartalom változik)

**Prompt (EN):**

```text
Painterly cinematic realism: a still frame from a dark 1980s Eastern European night film, repainted by hand in oils. Hungarian border crossing, February 1986. Sodium-vapour street lighting (deep amber-orange) against cold green-grey shadows. Wet asphalt and damp, cold winter air. Broken, muted colours (no pure hues); low saturation except the sodium orange. Visible brushwork: tighter and more detailed at the centre of interest, looser and rougher toward the edges of the image. Soft film grain, slightly lifted blacks, gentle halation around light sources. Realistic proportions and anatomy, restrained and quiet mood, slow dread, no gore. No text, no letters, no logos, no watermark, no signature, no frame or border.

Night view from a watchtower over the flat border landscape near Röszke, right panel: the dark Tisza oxbow with reeds and, beyond it, the ruin of the abandoned old border crossing No. 2 (a small booth and a broken barrier). A clear, quiet night: the oxbow empty and calm, starlight on the water. No people or figures anywhere in the image (the game places them separately). Same horizon height across all panels; leave about 15% overlap at the side edges for joining.

Format: landscape orientation, aspect ratio 3:2 (1536x1024). Full-bleed scene painted to every edge. Absolutely no fog, mist or haze in the image (the game adds its own fog in layers). No people unless described. Keep the same location, viewpoint, horizon, lighting and painting style as the attached image.
```

**Prompt (HU):**

```text
Festői, filmes realizmus: egy sötét, 1980-as évekbeli kelet-európai éjszakai film egyetlen kockája, kézzel, olajjal átfestve. Magyar határátkelő, 1986. február. Nátriumgőz-lámpák mély borostyán-narancs fénye, hideg zöldesszürke árnyékok. Nedves aszfalt, nyirkos, hideg téli levegő. Tört, tompa színek (nincs tiszta szín); alacsony telítettség, kivéve a nátriumnarancsot. Látható ecsetkezelés: a kép közepén, a lényegnél pontosabb és részletesebb, a kép szélei felé lazább, durvább. Finom filmszemcse, kissé emelt feketék, enyhe fényudvar a fényforrások körül. Valósághű arányok és anatómia, visszafogott, csendes hangulat, lassú rettegés, vér és erőszak nélkül. Nincs felirat, betű, logó, vízjel, aláírás, keret.

Éjszakai kilátás egy őrtoronyból a Röszke melletti sík határvidékre, jobb panel: a sötét tiszai holtág nádassal, mögötte az elhagyott régi 2-es átkelő romja (kis fülke és törött sorompó). Tiszta, csendes éjszaka: a holtág üres és nyugodt, csillagfény a vízen. Sehol nincs ember vagy alak a képen (azokat a játék külön teszi rá). A horizont minden panelen ugyanott van; az oldalsó szélekhez kb. 15% átfedést hagyj az illesztéshez.

Formátum: fekvő, 3:2 képarány (1536×1024). Teljes jelenet, minden szélig kifestve. A képen semmilyen köd, pára vagy homály ne legyen (a játék rétegekben maga adja a ködöt). Ember csak akkor, ha a leírás kéri. Tartsd meg a csatolt kép helyszínét, nézőpontját, horizontját, fényeit és festésmódját.
```

### C17 · Torony panoráma – eszkalált, középső panel

- **Cél / hely a játékban:** A torony panorámája (eszkaláció, magas Köd-szint); a Köd-szint választja ki az állapotot. A három panel egymás mellé kerül, kb. 15% átfedéssel.
- **Fájlnév:** `torony_eszkalalt_kozep.png` → `art/rp/env/torony/torony_eszkalalt_kozep.png`
- **Méretarány:** 3:2 fekvő (1536×1024)
- **Háttér:** teljes jelenet, a szélekig festve
- **Melléklet a ChatGPT-be:** torony_alap_kozep.png (ugyanaz a nézet; csak a leírt tartalom változik)

**Prompt (EN):**

```text
Painterly cinematic realism: a still frame from a dark 1980s Eastern European night film, repainted by hand in oils. Hungarian border crossing, February 1986. Sodium-vapour street lighting (deep amber-orange) against cold green-grey shadows. Wet asphalt and damp, cold winter air. Broken, muted colours (no pure hues); low saturation except the sodium orange. Visible brushwork: tighter and more detailed at the centre of interest, looser and rougher toward the edges of the image. Soft film grain, slightly lifted blacks, gentle halation around light sources. Realistic proportions and anatomy, restrained and quiet mood, slow dread, no gore. No text, no letters, no logos, no watermark, no signature, no frame or border.

Night view from a watchtower over the flat border landscape near Röszke, centre panel: flat winter fields, the rooftops and church spire of Röszke village. Every single window in the village is lit at once, in the middle of the night. No people or figures anywhere in the image (the game places them separately). Same horizon height across all panels; leave about 15% overlap at the side edges for joining.

Format: landscape orientation, aspect ratio 3:2 (1536x1024). Full-bleed scene painted to every edge. Absolutely no fog, mist or haze in the image (the game adds its own fog in layers). No people unless described. Keep the same location, viewpoint, horizon, lighting and painting style as the attached image.
```

**Prompt (HU):**

```text
Festői, filmes realizmus: egy sötét, 1980-as évekbeli kelet-európai éjszakai film egyetlen kockája, kézzel, olajjal átfestve. Magyar határátkelő, 1986. február. Nátriumgőz-lámpák mély borostyán-narancs fénye, hideg zöldesszürke árnyékok. Nedves aszfalt, nyirkos, hideg téli levegő. Tört, tompa színek (nincs tiszta szín); alacsony telítettség, kivéve a nátriumnarancsot. Látható ecsetkezelés: a kép közepén, a lényegnél pontosabb és részletesebb, a kép szélei felé lazább, durvább. Finom filmszemcse, kissé emelt feketék, enyhe fényudvar a fényforrások körül. Valósághű arányok és anatómia, visszafogott, csendes hangulat, lassú rettegés, vér és erőszak nélkül. Nincs felirat, betű, logó, vízjel, aláírás, keret.

Éjszakai kilátás egy őrtoronyból a Röszke melletti sík határvidékre, középső panel: sík téli földek, Röszke falu háztetői és templomtornya. A faluban az éjszaka közepén egyszerre ég minden egyes ablak. Sehol nincs ember vagy alak a képen (azokat a játék külön teszi rá). A horizont minden panelen ugyanott van; az oldalsó szélekhez kb. 15% átfedést hagyj az illesztéshez.

Formátum: fekvő, 3:2 képarány (1536×1024). Teljes jelenet, minden szélig kifestve. A képen semmilyen köd, pára vagy homály ne legyen (a játék rétegekben maga adja a ködöt). Ember csak akkor, ha a leírás kéri. Tartsd meg a csatolt kép helyszínét, nézőpontját, horizontját, fényeit és festésmódját.
```

### C18 · Torony panoráma – eszkalált, bal panel

- **Cél / hely a játékban:** A torony panorámája (eszkaláció, magas Köd-szint); a Köd-szint választja ki az állapotot. A három panel egymás mellé kerül, kb. 15% átfedéssel.
- **Fájlnév:** `torony_eszkalalt_bal.png` → `art/rp/env/torony/torony_eszkalalt_bal.png`
- **Méretarány:** 3:2 fekvő (1536×1024)
- **Háttér:** teljes jelenet, a szélekig festve
- **Melléklet a ChatGPT-be:** torony_alap_bal.png (ugyanaz a nézet; csak a leírt tartalom változik)

**Prompt (EN):**

```text
Painterly cinematic realism: a still frame from a dark 1980s Eastern European night film, repainted by hand in oils. Hungarian border crossing, February 1986. Sodium-vapour street lighting (deep amber-orange) against cold green-grey shadows. Wet asphalt and damp, cold winter air. Broken, muted colours (no pure hues); low saturation except the sodium orange. Visible brushwork: tighter and more detailed at the centre of interest, looser and rougher toward the edges of the image. Soft film grain, slightly lifted blacks, gentle halation around light sources. Realistic proportions and anatomy, restrained and quiet mood, slow dread, no gore. No text, no letters, no logos, no watermark, no signature, no frame or border.

Night view from a watchtower over the flat border landscape near Röszke, left panel: the E5 motorway and the border crossing canopy with its sodium lamps and a queue of trucks. A TIR truck stands on the hard shoulder with its lights on, its cab door open and no driver. No people or figures anywhere in the image (the game places them separately). Same horizon height across all panels; leave about 15% overlap at the side edges for joining.

Format: landscape orientation, aspect ratio 3:2 (1536x1024). Full-bleed scene painted to every edge. Absolutely no fog, mist or haze in the image (the game adds its own fog in layers). No people unless described. Keep the same location, viewpoint, horizon, lighting and painting style as the attached image.
```

**Prompt (HU):**

```text
Festői, filmes realizmus: egy sötét, 1980-as évekbeli kelet-európai éjszakai film egyetlen kockája, kézzel, olajjal átfestve. Magyar határátkelő, 1986. február. Nátriumgőz-lámpák mély borostyán-narancs fénye, hideg zöldesszürke árnyékok. Nedves aszfalt, nyirkos, hideg téli levegő. Tört, tompa színek (nincs tiszta szín); alacsony telítettség, kivéve a nátriumnarancsot. Látható ecsetkezelés: a kép közepén, a lényegnél pontosabb és részletesebb, a kép szélei felé lazább, durvább. Finom filmszemcse, kissé emelt feketék, enyhe fényudvar a fényforrások körül. Valósághű arányok és anatómia, visszafogott, csendes hangulat, lassú rettegés, vér és erőszak nélkül. Nincs felirat, betű, logó, vízjel, aláírás, keret.

Éjszakai kilátás egy őrtoronyból a Röszke melletti sík határvidékre, bal panel: az E5-ös autópálya és az átkelő előtetője nátriumlámpákkal, kamionsorral. Egy TIR-kamion áll a leállósávban égő lámpákkal, nyitott fülkeajtóval, sofőr nélkül. Sehol nincs ember vagy alak a képen (azokat a játék külön teszi rá). A horizont minden panelen ugyanott van; az oldalsó szélekhez kb. 15% átfedést hagyj az illesztéshez.

Formátum: fekvő, 3:2 képarány (1536×1024). Teljes jelenet, minden szélig kifestve. A képen semmilyen köd, pára vagy homály ne legyen (a játék rétegekben maga adja a ködöt). Ember csak akkor, ha a leírás kéri. Tartsd meg a csatolt kép helyszínét, nézőpontját, horizontját, fényeit és festésmódját.
```

### C19 · Torony panoráma – eszkalált, jobb panel

- **Cél / hely a játékban:** A torony panorámája (eszkaláció, magas Köd-szint); a Köd-szint választja ki az állapotot. A három panel egymás mellé kerül, kb. 15% átfedéssel.
- **Fájlnév:** `torony_eszkalalt_jobb.png` → `art/rp/env/torony/torony_eszkalalt_jobb.png`
- **Méretarány:** 3:2 fekvő (1536×1024)
- **Háttér:** teljes jelenet, a szélekig festve
- **Melléklet a ChatGPT-be:** torony_alap_jobb.png (ugyanaz a nézet; csak a leírt tartalom változik)

**Prompt (EN):**

```text
Painterly cinematic realism: a still frame from a dark 1980s Eastern European night film, repainted by hand in oils. Hungarian border crossing, February 1986. Sodium-vapour street lighting (deep amber-orange) against cold green-grey shadows. Wet asphalt and damp, cold winter air. Broken, muted colours (no pure hues); low saturation except the sodium orange. Visible brushwork: tighter and more detailed at the centre of interest, looser and rougher toward the edges of the image. Soft film grain, slightly lifted blacks, gentle halation around light sources. Realistic proportions and anatomy, restrained and quiet mood, slow dread, no gore. No text, no letters, no logos, no watermark, no signature, no frame or border.

Night view from a watchtower over the flat border landscape near Röszke, right panel: the dark Tisza oxbow with reeds and, beyond it, the ruin of the abandoned old border crossing No. 2 (a small booth and a broken barrier). A single light burns inside the abandoned old booth that should be dark. No people or figures anywhere in the image (the game places them separately). Same horizon height across all panels; leave about 15% overlap at the side edges for joining.

Format: landscape orientation, aspect ratio 3:2 (1536x1024). Full-bleed scene painted to every edge. Absolutely no fog, mist or haze in the image (the game adds its own fog in layers). No people unless described. Keep the same location, viewpoint, horizon, lighting and painting style as the attached image.
```

**Prompt (HU):**

```text
Festői, filmes realizmus: egy sötét, 1980-as évekbeli kelet-európai éjszakai film egyetlen kockája, kézzel, olajjal átfestve. Magyar határátkelő, 1986. február. Nátriumgőz-lámpák mély borostyán-narancs fénye, hideg zöldesszürke árnyékok. Nedves aszfalt, nyirkos, hideg téli levegő. Tört, tompa színek (nincs tiszta szín); alacsony telítettség, kivéve a nátriumnarancsot. Látható ecsetkezelés: a kép közepén, a lényegnél pontosabb és részletesebb, a kép szélei felé lazább, durvább. Finom filmszemcse, kissé emelt feketék, enyhe fényudvar a fényforrások körül. Valósághű arányok és anatómia, visszafogott, csendes hangulat, lassú rettegés, vér és erőszak nélkül. Nincs felirat, betű, logó, vízjel, aláírás, keret.

Éjszakai kilátás egy őrtoronyból a Röszke melletti sík határvidékre, jobb panel: a sötét tiszai holtág nádassal, mögötte az elhagyott régi 2-es átkelő romja (kis fülke és törött sorompó). Az elhagyott régi fülkében, ahol sötétnek kellene lennie, egyetlen lámpa ég. Sehol nincs ember vagy alak a képen (azokat a játék külön teszi rá). A horizont minden panelen ugyanott van; az oldalsó szélekhez kb. 15% átfedést hagyj az illesztéshez.

Formátum: fekvő, 3:2 képarány (1536×1024). Teljes jelenet, minden szélig kifestve. A képen semmilyen köd, pára vagy homály ne legyen (a játék rétegekben maga adja a ködöt). Ember csak akkor, ha a leírás kéri. Tartsd meg a csatolt kép helyszínét, nézőpontját, horizontját, fényeit és festésmódját.
```
