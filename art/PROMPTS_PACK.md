# Promptcsomag – I. felvonás (1–4. éjszaka)

> Generálva: `python tools/prompt_pack.py` (ne szerkeszd kézzel; az adat a szkriptben, a stílusalap az `art/STYLE.md`-ben van).

**Menet:** blokkonként bemásolod a promptot (angol VAGY magyar, mindkettő teljes) a ChatGPT-be, csatolod a megadott referenciát, a képet **pontosan a megadott fájlnéven** az `art/inbox/` mappába mented, majd: `python tools/import_art.py`. Az import a helyére teszi, ellenőrzi (arány, levágott szél, sakktábla-hamis átlátszóság), és frissíti az `art/manifest.json`-t. Amíg egy kép hiányzik, a játék helyőrzőt mutat.

Összesen **61 kép**: A: 8, B: 18, C: 16, D: 17, E: 2.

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
| C04 | `ugyelet_l0_kint.png` | `art/rp/env/ugyelet/` | 3:2 | scene |
| C05 | `ugyelet_l1_szoba.png` | `art/rp/env/ugyelet/` | 3:2 | key |
| C07 | `fegyver_l0_szoba.png` | `art/rp/env/fegyver/` | 3:2 | scene |
| C08 | `fegyver_l0_szoba_nyitva.png` | `art/rp/env/fegyver/` | 3:2 | scene |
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
| D01 | `takacs_gyula.png` | `art/rp/characters/` | 2:3 | transparent |
| D02 | `petrovic_dragoljub.png` | `art/rp/characters/` | 2:3 | transparent |
| D03 | `varga_imre.png` | `art/rp/characters/` | 2:3 | transparent |
| D04 | `bognar_sandor.png` | `art/rp/characters/` | 2:3 | transparent |
| D05 | `bako_rozalia.png` | `art/rp/characters/` | 2:3 | transparent |
| D06 | `kowalski_zbigniew.png` | `art/rp/characters/` | 2:3 | transparent |
| D07 | `racz_ernone.png` | `art/rp/characters/` | 2:3 | transparent |
| D08 | `petrov_georgi.png` | `art/rp/characters/` | 2:3 | transparent |
| D09 | `hegedus_tamas.png` | `art/rp/characters/` | 2:3 | transparent |
| D10 | `csizmadia_lajos.png` | `art/rp/characters/` | 2:3 | transparent |
| D11 | `markovic_jelena.png` | `art/rp/characters/` | 2:3 | transparent |
| D12 | `kiss_laszlo.png` | `art/rp/characters/` | 2:3 | transparent |
| D13 | `palinkas_maria.png` | `art/rp/characters/` | 2:3 | transparent |
| D14 | `sipos_ferenc.png` | `art/rp/characters/` | 2:3 | transparent |
| D15 | `fazekas_zoltan.png` | `art/rp/characters/` | 2:3 | transparent |
| D16 | `halmos_bela.png` | `art/rp/characters/` | 2:3 | transparent |
| D17 | `bodnar_lajos.png` | `art/rp/characters/` | 2:3 | transparent |
| E01 | `app_icon.png` | `art/rp/ui/` | 1:1 | scene |
| E02 | `pult_kozeli.png` | `art/rp/env/fulke/` | 3:2 | scene |
| B04b | `kez_pecset_jobb.png` | `art/rp/hands/` | 3:2 | transparent |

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

Format: portrait orientation, aspect ratio 2:3 (1024x1536). Background: a perfectly flat, pure chroma green (#00FF00) with no shading, no gradient, no floor shadow, no backdrop, and no green reflected on the subject. Not white, not transparent, not a checkerboard. The subject may run off the bottom edge only; keep a clear empty margin at every other edge. Both shoulders, both elbows and both hands must fit inside the image, with at least 60 pixels of pure green margin on the left and on the right. This is an original fictional character from my own video game; the attached image is a character sheet I generated earlier. Keep the same character design as the attached sheet: same costume, props, hairstyle, colours and painting style.
```

**Prompt (HU):**

```text
Festői, filmes realizmus: egy sötét, 1980-as évekbeli kelet-európai éjszakai film egyetlen kockája, kézzel, olajjal átfestve. Magyar határátkelő, 1986. február. Nátriumgőz-lámpák mély borostyán-narancs fénye, hideg zöldesszürke árnyékok. Nedves aszfalt, nyirkos, hideg téli levegő. Tört, tompa színek (nincs tiszta szín); alacsony telítettség, kivéve a nátriumnarancsot. Látható ecsetkezelés: a kép közepén, a lényegnél pontosabb és részletesebb, a kép szélei felé lazább, durvább. Finom filmszemcse, kissé emelt feketék, enyhe fényudvar a fényforrások körül. Valósághű arányok és anatómia, visszafogott, csendes hangulat, lassú rettegés, vér és erőszak nélkül. Nincs felirat, betű, logó, vízjel, aláírás, keret.

Szereplő: Kovács Béla, 52 éves magyar határőr törzszászlós: zömök, széles vállú, viharvert, pirospozsgás arc, mély ráncok a szeme körül, rövid, felül ritkuló ősz hajú, vastag, őszülő bajusz, nehéz szemhéjú, türelmes szürke szem; olajzöld-szürke téli egyenruha: vállfoltos gyapjú szolgálati pulóver ing és nyakkendő fölött, egyszerű, visszafogott vállap olvasható jelzés nélkül; lapos csavarhúzó kopott piros fanyéllel, mindig a mellzsebében vagy az ujjai között forgatva; összehajtott olvasószemüveg ugyanabban a zsebben.

Derékig érő portré, félprofil, száraz, rezzenéstelen arc, egyik szemöldöke kissé felhúzva, a piros nyelű csavarhúzót forgatja az ujjai között. Fény, mint a fülkében: nátriumnarancs balról felülről, hideg zöldesszürke derítés.

Formátum: álló, 2:3 képarány (1024×1536). Háttér: tökéletesen egyszínű, tiszta zöld (#00FF00), árnyalás és színátmenet nélkül, padlóárnyék és háttérfal nélkül, a témán ne legyen zöld visszaverődés. Ne fehér, ne átlátszó, ne sakktábla. A téma csak az alsó szélen futhat ki a képből; a többi szélnél maradjon üres sáv. Mindkét váll, mindkét könyök és mindkét kéz férjen bele a képbe, bal és jobb oldalon legalább 60 pixel tiszta zöld sávval. Ez egy kitalált szereplő a saját videojátékomból; a csatolt kép egy korábban generált karakterlap. Tartsd meg a csatolt lap szerinti karaktertervet: ugyanaz a ruha, kellék, frizura, színek és festésmód.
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

Format: portrait orientation, aspect ratio 2:3 (1024x1536). Background: a perfectly flat, pure chroma green (#00FF00) with no shading, no gradient, no floor shadow, no backdrop, and no green reflected on the subject. Not white, not transparent, not a checkerboard. The subject may run off the bottom edge only; keep a clear empty margin at every other edge. Both shoulders, both elbows and both hands must fit inside the image, with at least 60 pixels of pure green margin on the left and on the right. This is an original fictional character from my own video game; the attached image is a character sheet I generated earlier. Keep the same character design as the attached sheet: same costume, props, hairstyle, colours and painting style.
```

**Prompt (HU):**

```text
Festői, filmes realizmus: egy sötét, 1980-as évekbeli kelet-európai éjszakai film egyetlen kockája, kézzel, olajjal átfestve. Magyar határátkelő, 1986. február. Nátriumgőz-lámpák mély borostyán-narancs fénye, hideg zöldesszürke árnyékok. Nedves aszfalt, nyirkos, hideg téli levegő. Tört, tompa színek (nincs tiszta szín); alacsony telítettség, kivéve a nátriumnarancsot. Látható ecsetkezelés: a kép közepén, a lényegnél pontosabb és részletesebb, a kép szélei felé lazább, durvább. Finom filmszemcse, kissé emelt feketék, enyhe fényudvar a fényforrások körül. Valósághű arányok és anatómia, visszafogott, csendes hangulat, lassú rettegés, vér és erőszak nélkül. Nincs felirat, betű, logó, vízjel, aláírás, keret.

Szereplő: Kovács Béla, 52 éves magyar határőr törzszászlós: zömök, széles vállú, viharvert, pirospozsgás arc, mély ráncok a szeme körül, rövid, felül ritkuló ősz hajú, vastag, őszülő bajusz, nehéz szemhéjú, türelmes szürke szem; olajzöld-szürke téli egyenruha: vállfoltos gyapjú szolgálati pulóver ing és nyakkendő fölött, egyszerű, visszafogott vállap olvasható jelzés nélkül; lapos csavarhúzó kopott piros fanyéllel, mindig a mellzsebében vagy az ujjai között forgatva; összehajtott olvasószemüveg ugyanabban a zsebben.

Derékig érő portré, elölnézet, fáradt: félig lehunyt szem, beesett váll, két kézben csorba zománcos teásbögre. A fülke fénye.

Formátum: álló, 2:3 képarány (1024×1536). Háttér: tökéletesen egyszínű, tiszta zöld (#00FF00), árnyalás és színátmenet nélkül, padlóárnyék és háttérfal nélkül, a témán ne legyen zöld visszaverődés. Ne fehér, ne átlátszó, ne sakktábla. A téma csak az alsó szélen futhat ki a képből; a többi szélnél maradjon üres sáv. Mindkét váll, mindkét könyök és mindkét kéz férjen bele a képbe, bal és jobb oldalon legalább 60 pixel tiszta zöld sávval. Ez egy kitalált szereplő a saját videojátékomból; a csatolt kép egy korábban generált karakterlap. Tartsd meg a csatolt lap szerinti karaktertervet: ugyanaz a ruha, kellék, frizura, színek és festésmód.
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

Format: portrait orientation, aspect ratio 2:3 (1024x1536). Background: a perfectly flat, pure chroma green (#00FF00) with no shading, no gradient, no floor shadow, no backdrop, and no green reflected on the subject. Not white, not transparent, not a checkerboard. The subject may run off the bottom edge only; keep a clear empty margin at every other edge. Both shoulders, both elbows and both hands must fit inside the image, with at least 60 pixels of pure green margin on the left and on the right. This is an original fictional character from my own video game; the attached image is a character sheet I generated earlier. Keep the same character design as the attached sheet: same costume, props, hairstyle, colours and painting style.
```

**Prompt (HU):**

```text
Festői, filmes realizmus: egy sötét, 1980-as évekbeli kelet-európai éjszakai film egyetlen kockája, kézzel, olajjal átfestve. Magyar határátkelő, 1986. február. Nátriumgőz-lámpák mély borostyán-narancs fénye, hideg zöldesszürke árnyékok. Nedves aszfalt, nyirkos, hideg téli levegő. Tört, tompa színek (nincs tiszta szín); alacsony telítettség, kivéve a nátriumnarancsot. Látható ecsetkezelés: a kép közepén, a lényegnél pontosabb és részletesebb, a kép szélei felé lazább, durvább. Finom filmszemcse, kissé emelt feketék, enyhe fényudvar a fényforrások körül. Valósághű arányok és anatómia, visszafogott, csendes hangulat, lassú rettegés, vér és erőszak nélkül. Nincs felirat, betű, logó, vízjel, aláírás, keret.

Szereplő: Kovács Béla, 52 éves magyar határőr törzszászlós: zömök, széles vállú, viharvert, pirospozsgás arc, mély ráncok a szeme körül, rövid, felül ritkuló ősz hajú, vastag, őszülő bajusz, nehéz szemhéjú, türelmes szürke szem; olajzöld-szürke téli egyenruha: vállfoltos gyapjú szolgálati pulóver ing és nyakkendő fölött, egyszerű, visszafogott vállap olvasható jelzés nélkül; lapos csavarhúzó kopott piros fanyéllel, mindig a mellzsebében vagy az ujjai között forgatva; összehajtott olvasószemüveg ugyanabban a zsebben.

Derékig érő portré, elölnézet, dühös, de visszafogott: összeszorított állkapocs, egyenesen a nézőre néz, a csavarhúzó mozdulatlanul az öklében. A fülke fénye.

Formátum: álló, 2:3 képarány (1024×1536). Háttér: tökéletesen egyszínű, tiszta zöld (#00FF00), árnyalás és színátmenet nélkül, padlóárnyék és háttérfal nélkül, a témán ne legyen zöld visszaverődés. Ne fehér, ne átlátszó, ne sakktábla. A téma csak az alsó szélen futhat ki a képből; a többi szélnél maradjon üres sáv. Mindkét váll, mindkét könyök és mindkét kéz férjen bele a képbe, bal és jobb oldalon legalább 60 pixel tiszta zöld sávval. Ez egy kitalált szereplő a saját videojátékomból; a csatolt kép egy korábban generált karakterlap. Tartsd meg a csatolt lap szerinti karaktertervet: ugyanaz a ruha, kellék, frizura, színek és festésmód.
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

Format: portrait orientation, aspect ratio 2:3 (1024x1536). Background: a perfectly flat, pure chroma green (#00FF00) with no shading, no gradient, no floor shadow, no backdrop, and no green reflected on the subject. Not white, not transparent, not a checkerboard. The subject may run off the bottom edge only; keep a clear empty margin at every other edge. Both shoulders, both elbows and both hands must fit inside the image, with at least 60 pixels of pure green margin on the left and on the right. This is an original fictional character from my own video game; the attached image is a character sheet I generated earlier. Keep the same character design as the attached sheet: same costume, props, hairstyle, colours and painting style.
```

**Prompt (HU):**

```text
Festői, filmes realizmus: egy sötét, 1980-as évekbeli kelet-európai éjszakai film egyetlen kockája, kézzel, olajjal átfestve. Magyar határátkelő, 1986. február. Nátriumgőz-lámpák mély borostyán-narancs fénye, hideg zöldesszürke árnyékok. Nedves aszfalt, nyirkos, hideg téli levegő. Tört, tompa színek (nincs tiszta szín); alacsony telítettség, kivéve a nátriumnarancsot. Látható ecsetkezelés: a kép közepén, a lényegnél pontosabb és részletesebb, a kép szélei felé lazább, durvább. Finom filmszemcse, kissé emelt feketék, enyhe fényudvar a fényforrások körül. Valósághű arányok és anatómia, visszafogott, csendes hangulat, lassú rettegés, vér és erőszak nélkül. Nincs felirat, betű, logó, vízjel, aláírás, keret.

Szereplő: Kovács Béla, 52 éves magyar határőr törzszászlós: zömök, széles vállú, viharvert, pirospozsgás arc, mély ráncok a szeme körül, rövid, felül ritkuló ősz hajú, vastag, őszülő bajusz, nehéz szemhéjú, türelmes szürke szem; olajzöld-szürke téli egyenruha: vállfoltos gyapjú szolgálati pulóver ing és nyakkendő fölött, egyszerű, visszafogott vállap olvasható jelzés nélkül; lapos csavarhúzó kopott piros fanyéllel, mindig a mellzsebében vagy az ujjai között forgatva; összehajtott olvasószemüveg ugyanabban a zsebben.

Derékig érő portré, félprofil, nevet: ritka, nyílt nevetés, ráncba szaladt szem, a fej kissé hátrabillen. A fülke fénye.

Formátum: álló, 2:3 képarány (1024×1536). Háttér: tökéletesen egyszínű, tiszta zöld (#00FF00), árnyalás és színátmenet nélkül, padlóárnyék és háttérfal nélkül, a témán ne legyen zöld visszaverődés. Ne fehér, ne átlátszó, ne sakktábla. A téma csak az alsó szélen futhat ki a képből; a többi szélnél maradjon üres sáv. Mindkét váll, mindkét könyök és mindkét kéz férjen bele a képbe, bal és jobb oldalon legalább 60 pixel tiszta zöld sávval. Ez egy kitalált szereplő a saját videojátékomból; a csatolt kép egy korábban generált karakterlap. Tartsd meg a csatolt lap szerinti karaktertervet: ugyanaz a ruha, kellék, frizura, színek és festésmód.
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

Format: portrait orientation, aspect ratio 2:3 (1024x1536). Background: a perfectly flat, pure chroma green (#00FF00) with no shading, no gradient, no floor shadow, no backdrop, and no green reflected on the subject. Not white, not transparent, not a checkerboard. The subject may run off the bottom edge only; keep a clear empty margin at every other edge. Both shoulders, both elbows and both hands must fit inside the image, with at least 60 pixels of pure green margin on the left and on the right. This is an original fictional character from my own video game; the attached image is a character sheet I generated earlier. Keep the same character design as the attached sheet: same costume, props, hairstyle, colours and painting style.
```

**Prompt (HU):**

```text
Festői, filmes realizmus: egy sötét, 1980-as évekbeli kelet-európai éjszakai film egyetlen kockája, kézzel, olajjal átfestve. Magyar határátkelő, 1986. február. Nátriumgőz-lámpák mély borostyán-narancs fénye, hideg zöldesszürke árnyékok. Nedves aszfalt, nyirkos, hideg téli levegő. Tört, tompa színek (nincs tiszta szín); alacsony telítettség, kivéve a nátriumnarancsot. Látható ecsetkezelés: a kép közepén, a lényegnél pontosabb és részletesebb, a kép szélei felé lazább, durvább. Finom filmszemcse, kissé emelt feketék, enyhe fényudvar a fényforrások körül. Valósághű arányok és anatómia, visszafogott, csendes hangulat, lassú rettegés, vér és erőszak nélkül. Nincs felirat, betű, logó, vízjel, aláírás, keret.

Szereplő: Kovács Béla, 52 éves magyar határőr törzszászlós: zömök, széles vállú, viharvert, pirospozsgás arc, mély ráncok a szeme körül, rövid, felül ritkuló ősz hajú, vastag, őszülő bajusz, nehéz szemhéjú, türelmes szürke szem; olajzöld-szürke téli egyenruha: vállfoltos gyapjú szolgálati pulóver ing és nyakkendő fölött, egyszerű, visszafogott vállap olvasható jelzés nélkül; lapos csavarhúzó kopott piros fanyéllel, mindig a mellzsebében vagy az ujjai között forgatva; összehajtott olvasószemüveg ugyanabban a zsebben.

Derékig érő portré, félprofil, gyászol: lefelé néz, egészen mozdulatlan, a csavarhúzó elfeledve fekszik a nyitott tenyerében. A fülke fénye, kissé sötétebben.

Formátum: álló, 2:3 képarány (1024×1536). Háttér: tökéletesen egyszínű, tiszta zöld (#00FF00), árnyalás és színátmenet nélkül, padlóárnyék és háttérfal nélkül, a témán ne legyen zöld visszaverődés. Ne fehér, ne átlátszó, ne sakktábla. A téma csak az alsó szélen futhat ki a képből; a többi szélnél maradjon üres sáv. Mindkét váll, mindkét könyök és mindkét kéz férjen bele a képbe, bal és jobb oldalon legalább 60 pixel tiszta zöld sávval. Ez egy kitalált szereplő a saját videojátékomból; a csatolt kép egy korábban generált karakterlap. Tartsd meg a csatolt lap szerinti karaktertervet: ugyanaz a ruha, kellék, frizura, színek és festésmód.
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

Format: portrait orientation, aspect ratio 2:3 (1024x1536). Background: a perfectly flat, pure chroma green (#00FF00) with no shading, no gradient, no floor shadow, no backdrop, and no green reflected on the subject. Not white, not transparent, not a checkerboard. The subject may run off the bottom edge only; keep a clear empty margin at every other edge. Both shoulders, both elbows and both hands must fit inside the image, with at least 60 pixels of pure green margin on the left and on the right. This is an original fictional character from my own video game; the attached image is a character sheet I generated earlier. Keep the same character design as the attached sheet: same costume, props, hairstyle, colours and painting style.
```

**Prompt (HU):**

```text
Festői, filmes realizmus: egy sötét, 1980-as évekbeli kelet-európai éjszakai film egyetlen kockája, kézzel, olajjal átfestve. Magyar határátkelő, 1986. február. Nátriumgőz-lámpák mély borostyán-narancs fénye, hideg zöldesszürke árnyékok. Nedves aszfalt, nyirkos, hideg téli levegő. Tört, tompa színek (nincs tiszta szín); alacsony telítettség, kivéve a nátriumnarancsot. Látható ecsetkezelés: a kép közepén, a lényegnél pontosabb és részletesebb, a kép szélei felé lazább, durvább. Finom filmszemcse, kissé emelt feketék, enyhe fényudvar a fényforrások körül. Valósághű arányok és anatómia, visszafogott, csendes hangulat, lassú rettegés, vér és erőszak nélkül. Nincs felirat, betű, logó, vízjel, aláírás, keret.

Szereplő: Kardos Ilona, szigorú falusi tanítónő, aki pontosan úgy néz ki, mint 1978-ban, egy napot sem öregedett: vékony, hatvan körüli, természetellenesen egyenes, túl mozdulatlan tartás; laza kontyba tűzött ősz haj kilógó tincsekkel, kerek, fekete keretes szemüveg, hosszú, kézzel kötött piros gyapjúsál a nyaka köré tekerve, begombolt olajzöld-szürke gyapjúkabát, kopott barna bőr aktatáska két kézben.

Derékig érő portré, elölnézet, éjszaka egy határfülke ablakánál áll, két kézzel nyújtja az iratait, udvarias, kissé megfagyott mosoly. A hideg levegőben nem látszik a lehelete. Nátriumnarancs fény balról felülről, hideg zöldesszürke derítés.

Formátum: álló, 2:3 képarány (1024×1536). Háttér: tökéletesen egyszínű, tiszta zöld (#00FF00), árnyalás és színátmenet nélkül, padlóárnyék és háttérfal nélkül, a témán ne legyen zöld visszaverődés. Ne fehér, ne átlátszó, ne sakktábla. A téma csak az alsó szélen futhat ki a képből; a többi szélnél maradjon üres sáv. Mindkét váll, mindkét könyök és mindkét kéz férjen bele a képbe, bal és jobb oldalon legalább 60 pixel tiszta zöld sávval. Ez egy kitalált szereplő a saját videojátékomból; a csatolt kép egy korábban generált karakterlap. Tartsd meg a csatolt lap szerinti karaktertervet: ugyanaz a ruha, kellék, frizura, színek és festésmód.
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

Format: portrait orientation, aspect ratio 2:3 (1024x1536). Background: a perfectly flat, pure chroma green (#00FF00) with no shading, no gradient, no floor shadow, no backdrop, and no green reflected on the subject. Not white, not transparent, not a checkerboard. The subject may run off the bottom edge only; keep a clear empty margin at every other edge. Both shoulders, both elbows and both hands must fit inside the image, with at least 60 pixels of pure green margin on the left and on the right. This is an original fictional character from my own video game; the attached image is a character sheet I generated earlier. Keep the same character design as the attached sheet: same costume, props, hairstyle, colours and painting style.
```

**Prompt (HU):**

```text
Festői, filmes realizmus: egy sötét, 1980-as évekbeli kelet-európai éjszakai film egyetlen kockája, kézzel, olajjal átfestve. Magyar határátkelő, 1986. február. Nátriumgőz-lámpák mély borostyán-narancs fénye, hideg zöldesszürke árnyékok. Nedves aszfalt, nyirkos, hideg téli levegő. Tört, tompa színek (nincs tiszta szín); alacsony telítettség, kivéve a nátriumnarancsot. Látható ecsetkezelés: a kép közepén, a lényegnél pontosabb és részletesebb, a kép szélei felé lazább, durvább. Finom filmszemcse, kissé emelt feketék, enyhe fényudvar a fényforrások körül. Valósághű arányok és anatómia, visszafogott, csendes hangulat, lassú rettegés, vér és erőszak nélkül. Nincs felirat, betű, logó, vízjel, aláírás, keret.

Szereplő: Mirko, jókedvű jugoszláv kamionsofőr, negyven körül: sűrű, sötét, göndör haj, dús sötét bajusz, meleg nevetőráncok, széles, könnyed vigyor; kifakult farmerdzseki báránybunda gallérral kockás flanelling fölött, egy szál cigaretta a füle mögé tűzve, a mellzsebéből egy magnókazetta kandikál ki.

Derékig érő portré, félprofil, éjszaka a határfülke ablakához hajol ártatlan vigyorral, egyik kezében az iratok, a hidegben látszik a lehelete. Nátriumnarancs fény balról felülről, hideg zöldesszürke derítés.

Formátum: álló, 2:3 képarány (1024×1536). Háttér: tökéletesen egyszínű, tiszta zöld (#00FF00), árnyalás és színátmenet nélkül, padlóárnyék és háttérfal nélkül, a témán ne legyen zöld visszaverődés. Ne fehér, ne átlátszó, ne sakktábla. A téma csak az alsó szélen futhat ki a képből; a többi szélnél maradjon üres sáv. Mindkét váll, mindkét könyök és mindkét kéz férjen bele a képbe, bal és jobb oldalon legalább 60 pixel tiszta zöld sávval. Ez egy kitalált szereplő a saját videojátékomból; a csatolt kép egy korábban generált karakterlap. Tartsd meg a csatolt lap szerinti karaktertervet: ugyanaz a ruha, kellék, frizura, színek és festésmód.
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

### B04b · Szabó jobb keze – kerek pecsét

- **Cél / hely a játékban:** Pecsételés: a jobb kéz külön mozog (tintapárna → lap); a bal kéz a régi B04 képből marad. A kerek talp a kerek Röszke-lenyomathoz illik.
- **Fájlnév:** `kez_pecset_jobb.png` → `art/rp/hands/kez_pecset_jobb.png`
- **Méretarány:** 3:2 fekvő (1536×1024)
- **Háttér:** átlátszó (PNG alfa); ha nem megy: tiszta zöld #00FF00 háttér, az import kivágja
- **Melléklet a ChatGPT-be:** kez_pecset.png (B04)

**Prompt (EN):**

```text
Painterly cinematic realism: a still frame from a dark 1980s Eastern European night film, repainted by hand in oils. Hungarian border crossing, February 1986. Sodium-vapour street lighting (deep amber-orange) against cold green-grey shadows. Wet asphalt and damp, cold winter air. Broken, muted colours (no pure hues); low saturation except the sodium orange. Visible brushwork: tighter and more detailed at the centre of interest, looser and rougher toward the edges of the image. Soft film grain, slightly lifted blacks, gentle halation around light sources. Realistic proportions and anatomy, restrained and quiet mood, slow dread, no gore. No text, no letters, no logos, no watermark, no signature, no frame or border.

Subject: the hands of Captain Gergely Szabó, a Hungarian border guard officer in his early thirties, seen in first person: lean male hands, short clean nails, a faint yellow nicotine stain on the right index and middle fingers, a plain thin gold wedding ring on the left ring finger, a worn steel wristwatch with a plain dial on the left wrist, the cuffs of an olive-grey winter uniform jacket.

First-person view: ONLY the right hand, gripping the turned wooden knob handle of an office rubber stamp with a ROUND base (a flat round wooden disc with the round rubber face underneath, about one and a half times the width of the handle), held upright, the rubber face pointing down and not visible. The hand and stamp sit in the upper-left third of the frame; the forearm in an olive-green uniform sleeve runs diagonally down and leaves the frame through the bottom-right corner, so no edge of the arm is visible. No left hand, no watch, no paper, no desk. Warm desk-lamp light from the upper left; same skin, sleeve and brushwork as the attached reference. Solid pure green #00FF00 background.

Format: landscape orientation, aspect ratio 3:2 (1536x1024). Background: a perfectly flat, pure chroma green (#00FF00) with no shading, no gradient, no floor shadow, no backdrop, and no green reflected on the subject. Not white, not transparent, not a checkerboard. The whole figure must fit inside the image with a clear empty margin on every side: nothing (hair, elbows, shoes, coat) may touch or cross the image edges. This is an original fictional character from my own video game; the attached image is a character sheet I generated earlier. Keep the same character design as the attached sheet: same costume, props, hairstyle, colours and painting style.
```

**Prompt (HU):**

```text
Festői, filmes realizmus: egy sötét, 1980-as évekbeli kelet-európai éjszakai film egyetlen kockája, kézzel, olajjal átfestve. Magyar határátkelő, 1986. február. Nátriumgőz-lámpák mély borostyán-narancs fénye, hideg zöldesszürke árnyékok. Nedves aszfalt, nyirkos, hideg téli levegő. Tört, tompa színek (nincs tiszta szín); alacsony telítettség, kivéve a nátriumnarancsot. Látható ecsetkezelés: a kép közepén, a lényegnél pontosabb és részletesebb, a kép szélei felé lazább, durvább. Finom filmszemcse, kissé emelt feketék, enyhe fényudvar a fényforrások körül. Valósághű arányok és anatómia, visszafogott, csendes hangulat, lassú rettegés, vér és erőszak nélkül. Nincs felirat, betű, logó, vízjel, aláírás, keret.

Szereplő: Szabó Gergely százados keze, egy harmincas évei elején járó magyar határőrtiszté, első személyből: szikár férfikéz, rövid, tiszta köröm, halvány sárga nikotinfolt a jobb mutató- és középujjon, vékony, sima arany jegygyűrű a bal gyűrűsujjon, kopott acél karóra egyszerű számlappal a bal csuklón, olajzöld-szürke téli egyenruhakabát ujjvége.

Első személyű nézet: CSAK a jobb kéz, amely egy hivatali gumibélyegző esztergált fagombos nyelét markolja. A bélyegző talpa KEREK (lapos, kerek fakorong, alatta a kerek gumilap, kb. a nyél másfélszerese), függőlegesen tartva, a gumilap lefelé néz, nem látszik. A kéz és a bélyegző a kép bal felső harmadában; az alkar olívzöld egyenruha-ujjban átlósan lefelé fut, és a jobb alsó sarokban lép ki a képből, így a kar vége sehol nem látszik. Bal kéz, óra, papír, asztal nélkül. Meleg asztali lámpafény balról felülről; a bőr, az ujj és az ecsetkezelés olyan, mint a csatolt mintán. Egyszínű, tiszta zöld #00FF00 háttér.

Formátum: fekvő, 3:2 képarány (1536×1024). Háttér: tökéletesen egyszínű, tiszta zöld (#00FF00), árnyalás és színátmenet nélkül, padlóárnyék és háttérfal nélkül, a témán ne legyen zöld visszaverődés. Ne fehér, ne átlátszó, ne sakktábla. Az egész alak férjen bele a képbe, minden oldalon üres sávval: semmi (haj, könyök, cipő, kabát) nem érhet a kép széléhez, és nem lóghat ki. Ez egy kitalált szereplő a saját videojátékomból; a csatolt kép egy korábban generált karakterlap. Tartsd meg a csatolt lap szerinti karaktertervet: ugyanaz a ruha, kellék, frizura, színek és festésmód.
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

Interior of a small 1980s border guard duty room at night, seen from behind the duty desk: a telex machine with paper tape on a stand to the left, a large military radio set with dials to the right, a wall map of sectors with pins, a window in the back wall with three potted pepper plants on the sill, a wall clock (no readable numbers), a coat rack with a greatcoat. In the foreground the near edge of the worn duty desk with an open logbook, a stack of blank forms, an enamel tea mug and a heavy black telephone. Lit by a green-shaded desk lamp and a cold fluorescent tube.

Format: landscape orientation, aspect ratio 3:2 (1536x1024). Fill every window-glass area with a perfectly flat, pure chroma green (#00FF00): no reflections, no raindrops, no frame shadow on it. Everything else is fully painted to the edges. Absolutely no fog, mist or haze in the image (the game adds its own fog in layers). No people unless described. Composition: the image will be cropped to 16:9 from the centre, so keep everything important out of the top and bottom 8%. Keep the same location, viewpoint, horizon, lighting and painting style as the attached image.
```

**Prompt (HU):**

```text
Festői, filmes realizmus: egy sötét, 1980-as évekbeli kelet-európai éjszakai film egyetlen kockája, kézzel, olajjal átfestve. Magyar határátkelő, 1986. február. Nátriumgőz-lámpák mély borostyán-narancs fénye, hideg zöldesszürke árnyékok. Nedves aszfalt, nyirkos, hideg téli levegő. Tört, tompa színek (nincs tiszta szín); alacsony telítettség, kivéve a nátriumnarancsot. Látható ecsetkezelés: a kép közepén, a lényegnél pontosabb és részletesebb, a kép szélei felé lazább, durvább. Finom filmszemcse, kissé emelt feketék, enyhe fényudvar a fényforrások körül. Valósághű arányok és anatómia, visszafogott, csendes hangulat, lassú rettegés, vér és erőszak nélkül. Nincs felirat, betű, logó, vízjel, aláírás, keret.

Egy kis, 1980-as évekbeli határőr ügyeleti szoba belseje éjjel, az ügyeleti asztal mögül: balra állványon telexgép papírszalaggal, jobbra nagy katonai rádió tárcsákkal, a falon szektortérkép tűkkel, a hátsó falon ablak, a párkányon három cserép paprikapalánta, falióra (olvasható számok nélkül), fogas egy köpennyel. Zöld ernyős asztali lámpa és egy hideg neoncső világítja.

Formátum: fekvő, 3:2 képarány (1536×1024). Minden ablaküveg-felület legyen tökéletesen egyszínű, tiszta zöld (#00FF00): tükröződés, esőcsepp, keretárnyék nélkül. Minden más a szélekig ki van festve. A képen semmilyen köd, pára vagy homály ne legyen (a játék rétegekben maga adja a ködöt). Ember csak akkor, ha a leírás kéri. Kompozíció: a képet középről 16:9-re vágjuk, ezért a lényeg ne kerüljön a felső és alsó 8%-ba. Tartsd meg a csatolt kép helyszínét, nézőpontját, horizontját, fényeit és festésmódját.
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

Interior of a small, windowless 1980s border guard armoury at night: a tall grey steel weapon cabinet with closed double doors and a padlock hasp against the back wall, a wall-mounted rifle rack behind locked wire mesh holding a row of AMD-65 assault rifles standing upright with folded stocks, a single caged ceiling lamp, painted concrete walls with damp stains. A small grey-and-white kitten sleeps on top of the cabinet. In the foreground the near edge of a wooden issue counter with an open, thick, cloth-bound weapons register (blank pages) and a small enamel tray.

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

Night view from a 15-metre-high border watchtower, looking slightly down over the flat border landscape near Röszke; the horizon line sits exactly one third from the top of the image, centre panel: flat winter fields, the rooftops and church spire of Röszke village. Scattered lit windows in the village. No people or figures anywhere in the image (the game places them separately). Same horizon height across all panels; leave about 15% overlap at the side edges for joining.

Format: landscape orientation, aspect ratio 3:2 (1536x1024). Full-bleed scene painted to every edge. Absolutely no fog, mist or haze in the image (the game adds its own fog in layers). No people unless described.
```

**Prompt (HU):**

```text
Festői, filmes realizmus: egy sötét, 1980-as évekbeli kelet-európai éjszakai film egyetlen kockája, kézzel, olajjal átfestve. Magyar határátkelő, 1986. február. Nátriumgőz-lámpák mély borostyán-narancs fénye, hideg zöldesszürke árnyékok. Nedves aszfalt, nyirkos, hideg téli levegő. Tört, tompa színek (nincs tiszta szín); alacsony telítettség, kivéve a nátriumnarancsot. Látható ecsetkezelés: a kép közepén, a lényegnél pontosabb és részletesebb, a kép szélei felé lazább, durvább. Finom filmszemcse, kissé emelt feketék, enyhe fényudvar a fényforrások körül. Valósághű arányok és anatómia, visszafogott, csendes hangulat, lassú rettegés, vér és erőszak nélkül. Nincs felirat, betű, logó, vízjel, aláírás, keret.

Éjszakai kilátás egy 15 méter magas határőrtoronyból, enyhén lefelé nézve a Röszke melletti sík határvidékre; a horizont pontosan a kép felső harmadánál van, középső panel: sík téli földek, Röszke falu háztetői és templomtornya. A faluban néhány ablak világít. Sehol nincs ember vagy alak a képen (azokat a játék külön teszi rá). A horizont minden panelen ugyanott van; az oldalsó szélekhez kb. 15% átfedést hagyj az illesztéshez.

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

Night view from a 15-metre-high border watchtower, looking slightly down over the flat border landscape near Röszke; the horizon line sits exactly one third from the top of the image, left panel: the E5 motorway and the border crossing canopy with its sodium lamps and a queue of trucks. Normal night traffic: a few trucks waiting, the canopy brightly lit. No people or figures anywhere in the image (the game places them separately). Same horizon height across all panels; leave about 15% overlap at the side edges for joining.

Format: landscape orientation, aspect ratio 3:2 (1536x1024). Full-bleed scene painted to every edge. Absolutely no fog, mist or haze in the image (the game adds its own fog in layers). No people unless described. Keep the same location, viewpoint, horizon, lighting and painting style as the attached image.
```

**Prompt (HU):**

```text
Festői, filmes realizmus: egy sötét, 1980-as évekbeli kelet-európai éjszakai film egyetlen kockája, kézzel, olajjal átfestve. Magyar határátkelő, 1986. február. Nátriumgőz-lámpák mély borostyán-narancs fénye, hideg zöldesszürke árnyékok. Nedves aszfalt, nyirkos, hideg téli levegő. Tört, tompa színek (nincs tiszta szín); alacsony telítettség, kivéve a nátriumnarancsot. Látható ecsetkezelés: a kép közepén, a lényegnél pontosabb és részletesebb, a kép szélei felé lazább, durvább. Finom filmszemcse, kissé emelt feketék, enyhe fényudvar a fényforrások körül. Valósághű arányok és anatómia, visszafogott, csendes hangulat, lassú rettegés, vér és erőszak nélkül. Nincs felirat, betű, logó, vízjel, aláírás, keret.

Éjszakai kilátás egy 15 méter magas határőrtoronyból, enyhén lefelé nézve a Röszke melletti sík határvidékre; a horizont pontosan a kép felső harmadánál van, bal panel: az E5-ös autópálya és az átkelő előtetője nátriumlámpákkal, kamionsorral. Szokásos éjszakai forgalom: néhány várakozó kamion, az előtető fényesen kivilágítva. Sehol nincs ember vagy alak a képen (azokat a játék külön teszi rá). A horizont minden panelen ugyanott van; az oldalsó szélekhez kb. 15% átfedést hagyj az illesztéshez.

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

Night view from a 15-metre-high border watchtower, looking slightly down over the flat border landscape near Röszke; the horizon line sits exactly one third from the top of the image, right panel: the dark Tisza oxbow with reeds; on its near bank the ruin of the abandoned old border crossing No. 2 (a small booth and a broken barrier), and behind the barrier an old wooden bridge over the water whose middle span is missing, the two broken ends reaching toward each other over black water. The reeds still, the water black, the old booth dark. No people or figures anywhere in the image (the game places them separately). Same horizon height across all panels; leave about 15% overlap at the side edges for joining.

Format: landscape orientation, aspect ratio 3:2 (1536x1024). Full-bleed scene painted to every edge. Absolutely no fog, mist or haze in the image (the game adds its own fog in layers). No people unless described. Keep the same location, viewpoint, horizon, lighting and painting style as the attached image.
```

**Prompt (HU):**

```text
Festői, filmes realizmus: egy sötét, 1980-as évekbeli kelet-európai éjszakai film egyetlen kockája, kézzel, olajjal átfestve. Magyar határátkelő, 1986. február. Nátriumgőz-lámpák mély borostyán-narancs fénye, hideg zöldesszürke árnyékok. Nedves aszfalt, nyirkos, hideg téli levegő. Tört, tompa színek (nincs tiszta szín); alacsony telítettség, kivéve a nátriumnarancsot. Látható ecsetkezelés: a kép közepén, a lényegnél pontosabb és részletesebb, a kép szélei felé lazább, durvább. Finom filmszemcse, kissé emelt feketék, enyhe fényudvar a fényforrások körül. Valósághű arányok és anatómia, visszafogott, csendes hangulat, lassú rettegés, vér és erőszak nélkül. Nincs felirat, betű, logó, vízjel, aláírás, keret.

Éjszakai kilátás egy 15 méter magas határőrtoronyból, enyhén lefelé nézve a Röszke melletti sík határvidékre; a horizont pontosan a kép felső harmadánál van, jobb panel: a sötét tiszai holtág nádassal; az innenső parton az elhagyott régi 2-es átkelő romja (kis fülke és törött sorompó), a sorompó mögött régi fahíd a víz fölött, amelynek hiányzik a középső része, a két törött vége a fekete víz fölött nyúlik egymás felé. A nádas mozdulatlan, a víz fekete, a régi fülke sötét. Sehol nincs ember vagy alak a képen (azokat a játék külön teszi rá). A horizont minden panelen ugyanott van; az oldalsó szélekhez kb. 15% átfedést hagyj az illesztéshez.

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

Night view from a 15-metre-high border watchtower, looking slightly down over the flat border landscape near Röszke; the horizon line sits exactly one third from the top of the image, centre panel: flat winter fields, the rooftops and church spire of Röszke village. A clear, quiet night: the village dark and asleep, stars above the spire. No people or figures anywhere in the image (the game places them separately). Same horizon height across all panels; leave about 15% overlap at the side edges for joining.

Format: landscape orientation, aspect ratio 3:2 (1536x1024). Full-bleed scene painted to every edge. Absolutely no fog, mist or haze in the image (the game adds its own fog in layers). No people unless described. Keep the same location, viewpoint, horizon, lighting and painting style as the attached image.
```

**Prompt (HU):**

```text
Festői, filmes realizmus: egy sötét, 1980-as évekbeli kelet-európai éjszakai film egyetlen kockája, kézzel, olajjal átfestve. Magyar határátkelő, 1986. február. Nátriumgőz-lámpák mély borostyán-narancs fénye, hideg zöldesszürke árnyékok. Nedves aszfalt, nyirkos, hideg téli levegő. Tört, tompa színek (nincs tiszta szín); alacsony telítettség, kivéve a nátriumnarancsot. Látható ecsetkezelés: a kép közepén, a lényegnél pontosabb és részletesebb, a kép szélei felé lazább, durvább. Finom filmszemcse, kissé emelt feketék, enyhe fényudvar a fényforrások körül. Valósághű arányok és anatómia, visszafogott, csendes hangulat, lassú rettegés, vér és erőszak nélkül. Nincs felirat, betű, logó, vízjel, aláírás, keret.

Éjszakai kilátás egy 15 méter magas határőrtoronyból, enyhén lefelé nézve a Röszke melletti sík határvidékre; a horizont pontosan a kép felső harmadánál van, középső panel: sík téli földek, Röszke falu háztetői és templomtornya. Tiszta, csendes éjszaka: a falu sötét és alszik, csillagok a templomtorony fölött. Sehol nincs ember vagy alak a képen (azokat a játék külön teszi rá). A horizont minden panelen ugyanott van; az oldalsó szélekhez kb. 15% átfedést hagyj az illesztéshez.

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

Night view from a 15-metre-high border watchtower, looking slightly down over the flat border landscape near Röszke; the horizon line sits exactly one third from the top of the image, left panel: the E5 motorway and the border crossing canopy with its sodium lamps and a queue of trucks. A clear, quiet night: the motorway almost deserted, one lone truck. No people or figures anywhere in the image (the game places them separately). Same horizon height across all panels; leave about 15% overlap at the side edges for joining.

Format: landscape orientation, aspect ratio 3:2 (1536x1024). Full-bleed scene painted to every edge. Absolutely no fog, mist or haze in the image (the game adds its own fog in layers). No people unless described. Keep the same location, viewpoint, horizon, lighting and painting style as the attached image.
```

**Prompt (HU):**

```text
Festői, filmes realizmus: egy sötét, 1980-as évekbeli kelet-európai éjszakai film egyetlen kockája, kézzel, olajjal átfestve. Magyar határátkelő, 1986. február. Nátriumgőz-lámpák mély borostyán-narancs fénye, hideg zöldesszürke árnyékok. Nedves aszfalt, nyirkos, hideg téli levegő. Tört, tompa színek (nincs tiszta szín); alacsony telítettség, kivéve a nátriumnarancsot. Látható ecsetkezelés: a kép közepén, a lényegnél pontosabb és részletesebb, a kép szélei felé lazább, durvább. Finom filmszemcse, kissé emelt feketék, enyhe fényudvar a fényforrások körül. Valósághű arányok és anatómia, visszafogott, csendes hangulat, lassú rettegés, vér és erőszak nélkül. Nincs felirat, betű, logó, vízjel, aláírás, keret.

Éjszakai kilátás egy 15 méter magas határőrtoronyból, enyhén lefelé nézve a Röszke melletti sík határvidékre; a horizont pontosan a kép felső harmadánál van, bal panel: az E5-ös autópálya és az átkelő előtetője nátriumlámpákkal, kamionsorral. Tiszta, csendes éjszaka: az autópálya szinte néptelen, egyetlen kamion. Sehol nincs ember vagy alak a képen (azokat a játék külön teszi rá). A horizont minden panelen ugyanott van; az oldalsó szélekhez kb. 15% átfedést hagyj az illesztéshez.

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

Night view from a 15-metre-high border watchtower, looking slightly down over the flat border landscape near Röszke; the horizon line sits exactly one third from the top of the image, right panel: the dark Tisza oxbow with reeds; on its near bank the ruin of the abandoned old border crossing No. 2 (a small booth and a broken barrier), and behind the barrier an old wooden bridge over the water whose middle span is missing, the two broken ends reaching toward each other over black water. A clear, quiet night: the oxbow empty and calm, starlight on the water. No people or figures anywhere in the image (the game places them separately). Same horizon height across all panels; leave about 15% overlap at the side edges for joining.

Format: landscape orientation, aspect ratio 3:2 (1536x1024). Full-bleed scene painted to every edge. Absolutely no fog, mist or haze in the image (the game adds its own fog in layers). No people unless described. Keep the same location, viewpoint, horizon, lighting and painting style as the attached image.
```

**Prompt (HU):**

```text
Festői, filmes realizmus: egy sötét, 1980-as évekbeli kelet-európai éjszakai film egyetlen kockája, kézzel, olajjal átfestve. Magyar határátkelő, 1986. február. Nátriumgőz-lámpák mély borostyán-narancs fénye, hideg zöldesszürke árnyékok. Nedves aszfalt, nyirkos, hideg téli levegő. Tört, tompa színek (nincs tiszta szín); alacsony telítettség, kivéve a nátriumnarancsot. Látható ecsetkezelés: a kép közepén, a lényegnél pontosabb és részletesebb, a kép szélei felé lazább, durvább. Finom filmszemcse, kissé emelt feketék, enyhe fényudvar a fényforrások körül. Valósághű arányok és anatómia, visszafogott, csendes hangulat, lassú rettegés, vér és erőszak nélkül. Nincs felirat, betű, logó, vízjel, aláírás, keret.

Éjszakai kilátás egy 15 méter magas határőrtoronyból, enyhén lefelé nézve a Röszke melletti sík határvidékre; a horizont pontosan a kép felső harmadánál van, jobb panel: a sötét tiszai holtág nádassal; az innenső parton az elhagyott régi 2-es átkelő romja (kis fülke és törött sorompó), a sorompó mögött régi fahíd a víz fölött, amelynek hiányzik a középső része, a két törött vége a fekete víz fölött nyúlik egymás felé. Tiszta, csendes éjszaka: a holtág üres és nyugodt, csillagfény a vízen. Sehol nincs ember vagy alak a képen (azokat a játék külön teszi rá). A horizont minden panelen ugyanott van; az oldalsó szélekhez kb. 15% átfedést hagyj az illesztéshez.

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

Night view from a 15-metre-high border watchtower, looking slightly down over the flat border landscape near Röszke; the horizon line sits exactly one third from the top of the image, centre panel: flat winter fields, the rooftops and church spire of Röszke village. Every single window in the village is lit at once, in the middle of the night. No people or figures anywhere in the image (the game places them separately). Same horizon height across all panels; leave about 15% overlap at the side edges for joining.

Format: landscape orientation, aspect ratio 3:2 (1536x1024). Full-bleed scene painted to every edge. Absolutely no fog, mist or haze in the image (the game adds its own fog in layers). No people unless described. Keep the same location, viewpoint, horizon, lighting and painting style as the attached image.
```

**Prompt (HU):**

```text
Festői, filmes realizmus: egy sötét, 1980-as évekbeli kelet-európai éjszakai film egyetlen kockája, kézzel, olajjal átfestve. Magyar határátkelő, 1986. február. Nátriumgőz-lámpák mély borostyán-narancs fénye, hideg zöldesszürke árnyékok. Nedves aszfalt, nyirkos, hideg téli levegő. Tört, tompa színek (nincs tiszta szín); alacsony telítettség, kivéve a nátriumnarancsot. Látható ecsetkezelés: a kép közepén, a lényegnél pontosabb és részletesebb, a kép szélei felé lazább, durvább. Finom filmszemcse, kissé emelt feketék, enyhe fényudvar a fényforrások körül. Valósághű arányok és anatómia, visszafogott, csendes hangulat, lassú rettegés, vér és erőszak nélkül. Nincs felirat, betű, logó, vízjel, aláírás, keret.

Éjszakai kilátás egy 15 méter magas határőrtoronyból, enyhén lefelé nézve a Röszke melletti sík határvidékre; a horizont pontosan a kép felső harmadánál van, középső panel: sík téli földek, Röszke falu háztetői és templomtornya. A faluban az éjszaka közepén egyszerre ég minden egyes ablak. Sehol nincs ember vagy alak a képen (azokat a játék külön teszi rá). A horizont minden panelen ugyanott van; az oldalsó szélekhez kb. 15% átfedést hagyj az illesztéshez.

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

Night view from a 15-metre-high border watchtower, looking slightly down over the flat border landscape near Röszke; the horizon line sits exactly one third from the top of the image, left panel: the E5 motorway and the border crossing canopy with its sodium lamps and a queue of trucks. A TIR truck stands on the hard shoulder with its lights on, its cab door open and no driver. No people or figures anywhere in the image (the game places them separately). Same horizon height across all panels; leave about 15% overlap at the side edges for joining.

Format: landscape orientation, aspect ratio 3:2 (1536x1024). Full-bleed scene painted to every edge. Absolutely no fog, mist or haze in the image (the game adds its own fog in layers). No people unless described. Keep the same location, viewpoint, horizon, lighting and painting style as the attached image.
```

**Prompt (HU):**

```text
Festői, filmes realizmus: egy sötét, 1980-as évekbeli kelet-európai éjszakai film egyetlen kockája, kézzel, olajjal átfestve. Magyar határátkelő, 1986. február. Nátriumgőz-lámpák mély borostyán-narancs fénye, hideg zöldesszürke árnyékok. Nedves aszfalt, nyirkos, hideg téli levegő. Tört, tompa színek (nincs tiszta szín); alacsony telítettség, kivéve a nátriumnarancsot. Látható ecsetkezelés: a kép közepén, a lényegnél pontosabb és részletesebb, a kép szélei felé lazább, durvább. Finom filmszemcse, kissé emelt feketék, enyhe fényudvar a fényforrások körül. Valósághű arányok és anatómia, visszafogott, csendes hangulat, lassú rettegés, vér és erőszak nélkül. Nincs felirat, betű, logó, vízjel, aláírás, keret.

Éjszakai kilátás egy 15 méter magas határőrtoronyból, enyhén lefelé nézve a Röszke melletti sík határvidékre; a horizont pontosan a kép felső harmadánál van, bal panel: az E5-ös autópálya és az átkelő előtetője nátriumlámpákkal, kamionsorral. Egy TIR-kamion áll a leállósávban égő lámpákkal, nyitott fülkeajtóval, sofőr nélkül. Sehol nincs ember vagy alak a képen (azokat a játék külön teszi rá). A horizont minden panelen ugyanott van; az oldalsó szélekhez kb. 15% átfedést hagyj az illesztéshez.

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

Night view from a 15-metre-high border watchtower, looking slightly down over the flat border landscape near Röszke; the horizon line sits exactly one third from the top of the image, right panel: the dark Tisza oxbow with reeds; on its near bank the ruin of the abandoned old border crossing No. 2 (a small booth and a broken barrier), and behind the barrier an old wooden bridge over the water whose middle span is missing, the two broken ends reaching toward each other over black water. A single light burns inside the abandoned old booth that should be dark. No people or figures anywhere in the image (the game places them separately). Same horizon height across all panels; leave about 15% overlap at the side edges for joining.

Format: landscape orientation, aspect ratio 3:2 (1536x1024). Full-bleed scene painted to every edge. Absolutely no fog, mist or haze in the image (the game adds its own fog in layers). No people unless described. Keep the same location, viewpoint, horizon, lighting and painting style as the attached image.
```

**Prompt (HU):**

```text
Festői, filmes realizmus: egy sötét, 1980-as évekbeli kelet-európai éjszakai film egyetlen kockája, kézzel, olajjal átfestve. Magyar határátkelő, 1986. február. Nátriumgőz-lámpák mély borostyán-narancs fénye, hideg zöldesszürke árnyékok. Nedves aszfalt, nyirkos, hideg téli levegő. Tört, tompa színek (nincs tiszta szín); alacsony telítettség, kivéve a nátriumnarancsot. Látható ecsetkezelés: a kép közepén, a lényegnél pontosabb és részletesebb, a kép szélei felé lazább, durvább. Finom filmszemcse, kissé emelt feketék, enyhe fényudvar a fényforrások körül. Valósághű arányok és anatómia, visszafogott, csendes hangulat, lassú rettegés, vér és erőszak nélkül. Nincs felirat, betű, logó, vízjel, aláírás, keret.

Éjszakai kilátás egy 15 méter magas határőrtoronyból, enyhén lefelé nézve a Röszke melletti sík határvidékre; a horizont pontosan a kép felső harmadánál van, jobb panel: a sötét tiszai holtág nádassal; az innenső parton az elhagyott régi 2-es átkelő romja (kis fülke és törött sorompó), a sorompó mögött régi fahíd a víz fölött, amelynek hiányzik a középső része, a két törött vége a fekete víz fölött nyúlik egymás felé. Az elhagyott régi fülkében, ahol sötétnek kellene lennie, egyetlen lámpa ég. Sehol nincs ember vagy alak a képen (azokat a játék külön teszi rá). A horizont minden panelen ugyanott van; az oldalsó szélekhez kb. 15% átfedést hagyj az illesztéshez.

Formátum: fekvő, 3:2 képarány (1536×1024). Teljes jelenet, minden szélig kifestve. A képen semmilyen köd, pára vagy homály ne legyen (a játék rétegekben maga adja a ködöt). Ember csak akkor, ha a leírás kéri. Tartsd meg a csatolt kép helyszínét, nézőpontját, horizontját, fényeit és festésmódját.
```

## D) Átkelők portréi – I. felvonás

Egy kép szereplőnként, referencialap nélkül (egyszeri szereplők). Új beszélgetésben érdemes egy korábbi portrét (pl. `mirko.png`) csak stílusmintának csatolni.

### D01 · Takács Gyula, MÁV-lakatos

- **Cél / hely a játékban:** Fülke, az ablak mögött (1. éj).
- **Fájlnév:** `takacs_gyula.png` → `art/rp/characters/takacs_gyula.png`
- **Méretarány:** 2:3 álló (1024×1536)
- **Háttér:** átlátszó (PNG alfa); ha nem megy: tiszta zöld #00FF00 háttér, az import kivágja; széle: alul kifuthat
- **Melléklet a ChatGPT-be:** nincs (ez az első kép ebből)

**Prompt (EN):**

```text
Painterly cinematic realism: a still frame from a dark 1980s Eastern European night film, repainted by hand in oils. Hungarian border crossing, February 1986. Sodium-vapour street lighting (deep amber-orange) against cold green-grey shadows. Wet asphalt and damp, cold winter air. Broken, muted colours (no pure hues); low saturation except the sodium orange. Visible brushwork: tighter and more detailed at the centre of interest, looser and rougher toward the edges of the image. Soft film grain, slightly lifted blacks, gentle halation around light sources. Realistic proportions and anatomy, restrained and quiet mood, slow dread, no gore. No text, no letters, no logos, no watermark, no signature, no frame or border.

Subject: a 38-year-old Hungarian railway fitter, broad hands with black-rimmed nails, a short brown moustache, a quilted dark blue work anorak over a checked flannel shirt, a knitted grey cap, February 1986. Waist-up portrait, three-quarter view, standing at the booth window, passport in hand, a sheepish smile, a set of car keys on a Trabant key ring in his other hand. Sodium orange light from the upper left, cold green-grey fill. Do not paint any breath vapour (the game adds it).

Format: portrait orientation, aspect ratio 2:3 (1024x1536). Background: a perfectly flat, pure chroma green (#00FF00) with no shading, no gradient, no floor shadow, no backdrop, and no green reflected on the subject. Not white, not transparent, not a checkerboard. The subject may run off the bottom edge only; keep a clear empty margin at every other edge. Both shoulders, both elbows and both hands must fit inside the image, with at least 60 pixels of pure green margin on the left and on the right.
```

**Prompt (HU):**

```text
Festői, filmes realizmus: egy sötét, 1980-as évekbeli kelet-európai éjszakai film egyetlen kockája, kézzel, olajjal átfestve. Magyar határátkelő, 1986. február. Nátriumgőz-lámpák mély borostyán-narancs fénye, hideg zöldesszürke árnyékok. Nedves aszfalt, nyirkos, hideg téli levegő. Tört, tompa színek (nincs tiszta szín); alacsony telítettség, kivéve a nátriumnarancsot. Látható ecsetkezelés: a kép közepén, a lényegnél pontosabb és részletesebb, a kép szélei felé lazább, durvább. Finom filmszemcse, kissé emelt feketék, enyhe fényudvar a fényforrások körül. Valósághű arányok és anatómia, visszafogott, csendes hangulat, lassú rettegés, vér és erőszak nélkül. Nincs felirat, betű, logó, vízjel, aláírás, keret.

Szereplő: 38 éves magyar MÁV-lakatos, széles kéz, olajos szélű köröm, rövid barna bajusz, steppelt sötétkék munkásdzseki kockás flanelling fölött, kötött szürke sapka, 1986 február. Derékig érő portré, félprofil, a fülkeablaknál áll, kezében az útlevél, kissé zavart mosollyal, a másik kezében Trabant-kulcstartós slusszkulcs. Nátriumnarancs fény balról felülről, hideg zöldesszürke derítés. Leheletpárát ne fess (a játék adja hozzá).

Formátum: álló, 2:3 képarány (1024×1536). Háttér: tökéletesen egyszínű, tiszta zöld (#00FF00), árnyalás és színátmenet nélkül, padlóárnyék és háttérfal nélkül, a témán ne legyen zöld visszaverődés. Ne fehér, ne átlátszó, ne sakktábla. A téma csak az alsó szélen futhat ki a képből; a többi szélnél maradjon üres sáv. Mindkét váll, mindkét könyök és mindkét kéz férjen bele a képbe, bal és jobb oldalon legalább 60 pixel tiszta zöld sávval.
```

### D02 · Dragoljub Petrovic, nyugdíjas mozdonyvezető

- **Cél / hely a játékban:** Fülke, az ablak mögött (1. éj).
- **Fájlnév:** `petrovic_dragoljub.png` → `art/rp/characters/petrovic_dragoljub.png`
- **Méretarány:** 2:3 álló (1024×1536)
- **Háttér:** átlátszó (PNG alfa); ha nem megy: tiszta zöld #00FF00 háttér, az import kivágja; széle: alul kifuthat
- **Melléklet a ChatGPT-be:** nincs (ez az első kép ebből)

**Prompt (EN):**

```text
Painterly cinematic realism: a still frame from a dark 1980s Eastern European night film, repainted by hand in oils. Hungarian border crossing, February 1986. Sodium-vapour street lighting (deep amber-orange) against cold green-grey shadows. Wet asphalt and damp, cold winter air. Broken, muted colours (no pure hues); low saturation except the sodium orange. Visible brushwork: tighter and more detailed at the centre of interest, looser and rougher toward the edges of the image. Soft film grain, slightly lifted blacks, gentle halation around light sources. Realistic proportions and anatomy, restrained and quiet mood, slow dread, no gore. No text, no letters, no logos, no watermark, no signature, no frame or border.

Subject: a 64-year-old Yugoslav retired locomotive driver, upright and dignified, white hair combed back, a neat grey moustache, a brown wool overcoat over a suit and tie, a railwayman's pin on the lapel, February 1986. Waist-up portrait, three-quarter view, standing at the booth window, holding out two passports with formal courtesy. Sodium orange light from the upper left, cold green-grey fill. Do not paint any breath vapour (the game adds it).

Format: portrait orientation, aspect ratio 2:3 (1024x1536). Background: a perfectly flat, pure chroma green (#00FF00) with no shading, no gradient, no floor shadow, no backdrop, and no green reflected on the subject. Not white, not transparent, not a checkerboard. The subject may run off the bottom edge only; keep a clear empty margin at every other edge. Both shoulders, both elbows and both hands must fit inside the image, with at least 60 pixels of pure green margin on the left and on the right.
```

**Prompt (HU):**

```text
Festői, filmes realizmus: egy sötét, 1980-as évekbeli kelet-európai éjszakai film egyetlen kockája, kézzel, olajjal átfestve. Magyar határátkelő, 1986. február. Nátriumgőz-lámpák mély borostyán-narancs fénye, hideg zöldesszürke árnyékok. Nedves aszfalt, nyirkos, hideg téli levegő. Tört, tompa színek (nincs tiszta szín); alacsony telítettség, kivéve a nátriumnarancsot. Látható ecsetkezelés: a kép közepén, a lényegnél pontosabb és részletesebb, a kép szélei felé lazább, durvább. Finom filmszemcse, kissé emelt feketék, enyhe fényudvar a fényforrások körül. Valósághű arányok és anatómia, visszafogott, csendes hangulat, lassú rettegés, vér és erőszak nélkül. Nincs felirat, betű, logó, vízjel, aláírás, keret.

Szereplő: 64 éves jugoszláv nyugdíjas mozdonyvezető, egyenes tartás, hátrafésült ősz haj, ápolt szürke bajusz, barna gyapjúkabát öltöny és nyakkendő fölött, vasutasjelvény a hajtókán, 1986 február. Derékig érő portré, félprofil, a fülkeablaknál áll, két útlevelet nyújt át ünnepélyes udvariassággal. Nátriumnarancs fény balról felülről, hideg zöldesszürke derítés. Leheletpárát ne fess (a játék adja hozzá).

Formátum: álló, 2:3 képarány (1024×1536). Háttér: tökéletesen egyszínű, tiszta zöld (#00FF00), árnyalás és színátmenet nélkül, padlóárnyék és háttérfal nélkül, a témán ne legyen zöld visszaverődés. Ne fehér, ne átlátszó, ne sakktábla. A téma csak az alsó szélen futhat ki a képből; a többi szélnél maradjon üres sáv. Mindkét váll, mindkét könyök és mindkét kéz férjen bele a képbe, bal és jobb oldalon legalább 60 pixel tiszta zöld sávval.
```

### D03 · Varga Imre, Hungarocamion-sofőr

- **Cél / hely a játékban:** Fülke, az ablak mögött (1. éj).
- **Fájlnév:** `varga_imre.png` → `art/rp/characters/varga_imre.png`
- **Méretarány:** 2:3 álló (1024×1536)
- **Háttér:** átlátszó (PNG alfa); ha nem megy: tiszta zöld #00FF00 háttér, az import kivágja; széle: alul kifuthat
- **Melléklet a ChatGPT-be:** nincs (ez az első kép ebből)

**Prompt (EN):**

```text
Painterly cinematic realism: a still frame from a dark 1980s Eastern European night film, repainted by hand in oils. Hungarian border crossing, February 1986. Sodium-vapour street lighting (deep amber-orange) against cold green-grey shadows. Wet asphalt and damp, cold winter air. Broken, muted colours (no pure hues); low saturation except the sodium orange. Visible brushwork: tighter and more detailed at the centre of interest, looser and rougher toward the edges of the image. Soft film grain, slightly lifted blacks, gentle halation around light sources. Realistic proportions and anatomy, restrained and quiet mood, slow dread, no gore. No text, no letters, no logos, no watermark, no signature, no frame or border.

Subject: a 40-year-old Hungarian long-haul truck driver, a heavy face with stubble, short dark hair, a sheepskin-lined brown leather jacket of an early-1980s cut, a crumpled logbook under his arm, February 1986. Waist-up portrait, three-quarter view, standing at the booth window, friendly and talkative, one hand resting on the sill. Sodium orange light from the upper left, cold green-grey fill. Do not paint any breath vapour (the game adds it).

Format: portrait orientation, aspect ratio 2:3 (1024x1536). Background: a perfectly flat, pure chroma green (#00FF00) with no shading, no gradient, no floor shadow, no backdrop, and no green reflected on the subject. Not white, not transparent, not a checkerboard. The subject may run off the bottom edge only; keep a clear empty margin at every other edge. Both shoulders, both elbows and both hands must fit inside the image, with at least 60 pixels of pure green margin on the left and on the right.
```

**Prompt (HU):**

```text
Festői, filmes realizmus: egy sötét, 1980-as évekbeli kelet-európai éjszakai film egyetlen kockája, kézzel, olajjal átfestve. Magyar határátkelő, 1986. február. Nátriumgőz-lámpák mély borostyán-narancs fénye, hideg zöldesszürke árnyékok. Nedves aszfalt, nyirkos, hideg téli levegő. Tört, tompa színek (nincs tiszta szín); alacsony telítettség, kivéve a nátriumnarancsot. Látható ecsetkezelés: a kép közepén, a lényegnél pontosabb és részletesebb, a kép szélei felé lazább, durvább. Finom filmszemcse, kissé emelt feketék, enyhe fényudvar a fényforrások körül. Valósághű arányok és anatómia, visszafogott, csendes hangulat, lassú rettegés, vér és erőszak nélkül. Nincs felirat, betű, logó, vízjel, aláírás, keret.

Szereplő: 40 éves magyar kamionsofőr, nehéz arc borostával, rövid sötét haj, birkabundás bélésű barna bőrdzseki nyolcvanas évek eleji szabással, gyűrött menetlevél a hóna alatt, 1986 február. Derékig érő portré, félprofil, a fülkeablaknál áll, barátságos és beszédes, egyik keze a párkányon. Nátriumnarancs fény balról felülről, hideg zöldesszürke derítés. Leheletpárát ne fess (a játék adja hozzá).

Formátum: álló, 2:3 képarány (1024×1536). Háttér: tökéletesen egyszínű, tiszta zöld (#00FF00), árnyalás és színátmenet nélkül, padlóárnyék és háttérfal nélkül, a témán ne legyen zöld visszaverődés. Ne fehér, ne átlátszó, ne sakktábla. A téma csak az alsó szélen futhat ki a képből; a többi szélnél maradjon üres sáv. Mindkét váll, mindkét könyök és mindkét kéz férjen bele a képbe, bal és jobb oldalon legalább 60 pixel tiszta zöld sávval.
```

### D04 · Bognár Sándor, vendégmunkás

- **Cél / hely a játékban:** Fülke, az ablak mögött (2. éj).
- **Fájlnév:** `bognar_sandor.png` → `art/rp/characters/bognar_sandor.png`
- **Méretarány:** 2:3 álló (1024×1536)
- **Háttér:** átlátszó (PNG alfa); ha nem megy: tiszta zöld #00FF00 háttér, az import kivágja; széle: alul kifuthat
- **Melléklet a ChatGPT-be:** nincs (ez az első kép ebből)

**Prompt (EN):**

```text
Painterly cinematic realism: a still frame from a dark 1980s Eastern European night film, repainted by hand in oils. Hungarian border crossing, February 1986. Sodium-vapour street lighting (deep amber-orange) against cold green-grey shadows. Wet asphalt and damp, cold winter air. Broken, muted colours (no pure hues); low saturation except the sodium orange. Visible brushwork: tighter and more detailed at the centre of interest, looser and rougher toward the edges of the image. Soft film grain, slightly lifted blacks, gentle halation around light sources. Realistic proportions and anatomy, restrained and quiet mood, slow dread, no gore. No text, no letters, no logos, no watermark, no signature, no frame or border.

Subject: a 42-year-old Vojvodina Hungarian guest worker returning from Stuttgart, a round cheerful face, thinning hair, a new West German quilted jacket with a fur collar, a plastic shopping bag from a German store, February 1986. Waist-up portrait, three-quarter view, at the booth window, holding his passport proudly, a little homesick smile. Sodium orange light from the upper left, cold green-grey fill. Do not paint any breath vapour (the game adds it).

Format: portrait orientation, aspect ratio 2:3 (1024x1536). Background: a perfectly flat, pure chroma green (#00FF00) with no shading, no gradient, no floor shadow, no backdrop, and no green reflected on the subject. Not white, not transparent, not a checkerboard. The subject may run off the bottom edge only; keep a clear empty margin at every other edge. Both shoulders, both elbows and both hands must fit inside the image, with at least 60 pixels of pure green margin on the left and on the right.
```

**Prompt (HU):**

```text
Festői, filmes realizmus: egy sötét, 1980-as évekbeli kelet-európai éjszakai film egyetlen kockája, kézzel, olajjal átfestve. Magyar határátkelő, 1986. február. Nátriumgőz-lámpák mély borostyán-narancs fénye, hideg zöldesszürke árnyékok. Nedves aszfalt, nyirkos, hideg téli levegő. Tört, tompa színek (nincs tiszta szín); alacsony telítettség, kivéve a nátriumnarancsot. Látható ecsetkezelés: a kép közepén, a lényegnél pontosabb és részletesebb, a kép szélei felé lazább, durvább. Finom filmszemcse, kissé emelt feketék, enyhe fényudvar a fényforrások körül. Valósághű arányok és anatómia, visszafogott, csendes hangulat, lassú rettegés, vér és erőszak nélkül. Nincs felirat, betű, logó, vízjel, aláírás, keret.

Szereplő: 42 éves vajdasági magyar vendégmunkás Stuttgartból, kerek, vidám arc, ritkuló haj, új nyugatnémet steppelt dzseki szőrmegallérral, német áruházi műanyag szatyor, 1986 február. Derékig érő portré, félprofil, a fülkeablaknál, büszkén tartja az útlevelét, kis honvágyas mosollyal. Nátriumnarancs fény balról felülről, hideg zöldesszürke derítés. Leheletpárát ne fess (a játék adja hozzá).

Formátum: álló, 2:3 képarány (1024×1536). Háttér: tökéletesen egyszínű, tiszta zöld (#00FF00), árnyalás és színátmenet nélkül, padlóárnyék és háttérfal nélkül, a témán ne legyen zöld visszaverődés. Ne fehér, ne átlátszó, ne sakktábla. A téma csak az alsó szélen futhat ki a képből; a többi szélnél maradjon üres sáv. Mindkét váll, mindkét könyök és mindkét kéz férjen bele a képbe, bal és jobb oldalon legalább 60 pixel tiszta zöld sávval.
```

### D05 · Bakó Rozália, nádvágó asszony

- **Cél / hely a játékban:** Fülke, az ablak mögött (2. éj).
- **Fájlnév:** `bako_rozalia.png` → `art/rp/characters/bako_rozalia.png`
- **Méretarány:** 2:3 álló (1024×1536)
- **Háttér:** átlátszó (PNG alfa); ha nem megy: tiszta zöld #00FF00 háttér, az import kivágja; széle: alul kifuthat
- **Melléklet a ChatGPT-be:** nincs (ez az első kép ebből)

**Prompt (EN):**

```text
Painterly cinematic realism: a still frame from a dark 1980s Eastern European night film, repainted by hand in oils. Hungarian border crossing, February 1986. Sodium-vapour street lighting (deep amber-orange) against cold green-grey shadows. Wet asphalt and damp, cold winter air. Broken, muted colours (no pure hues); low saturation except the sodium orange. Visible brushwork: tighter and more detailed at the centre of interest, looser and rougher toward the edges of the image. Soft film grain, slightly lifted blacks, gentle halation around light sources. Realistic proportions and anatomy, restrained and quiet mood, slow dread, no gore. No text, no letters, no logos, no watermark, no signature, no frame or border.

Subject: a 46-year-old village woman who cuts reeds for the cooperative, a weathered face, a dark headscarf knotted under the chin, a padded work jacket, rubber boots, a reed-cutting sickle tied to her belt, February 1986. Waist-up portrait, three-quarter view, standing very still at the booth window, holding her border-zone card with both hands. Sodium orange light from the upper left, cold green-grey fill. Do not paint any breath vapour (the game adds it).

Format: portrait orientation, aspect ratio 2:3 (1024x1536). Background: a perfectly flat, pure chroma green (#00FF00) with no shading, no gradient, no floor shadow, no backdrop, and no green reflected on the subject. Not white, not transparent, not a checkerboard. The subject may run off the bottom edge only; keep a clear empty margin at every other edge. Both shoulders, both elbows and both hands must fit inside the image, with at least 60 pixels of pure green margin on the left and on the right.
```

**Prompt (HU):**

```text
Festői, filmes realizmus: egy sötét, 1980-as évekbeli kelet-európai éjszakai film egyetlen kockája, kézzel, olajjal átfestve. Magyar határátkelő, 1986. február. Nátriumgőz-lámpák mély borostyán-narancs fénye, hideg zöldesszürke árnyékok. Nedves aszfalt, nyirkos, hideg téli levegő. Tört, tompa színek (nincs tiszta szín); alacsony telítettség, kivéve a nátriumnarancsot. Látható ecsetkezelés: a kép közepén, a lényegnél pontosabb és részletesebb, a kép szélei felé lazább, durvább. Finom filmszemcse, kissé emelt feketék, enyhe fényudvar a fényforrások körül. Valósághű arányok és anatómia, visszafogott, csendes hangulat, lassú rettegés, vér és erőszak nélkül. Nincs felirat, betű, logó, vízjel, aláírás, keret.

Szereplő: 46 éves falusi asszony, a szövetkezetnek vágja a nádat, viharvert arc, áll alatt megkötött sötét fejkendő, vattakabát, gumicsizma, övére kötött nádvágó sarló, 1986 február. Derékig érő portré, félprofil, nagyon mozdulatlanul áll a fülkeablaknál, két kézzel tartja a határterületi igazolványát. Nátriumnarancs fény balról felülről, hideg zöldesszürke derítés. Leheletpárát ne fess (a játék adja hozzá).

Formátum: álló, 2:3 képarány (1024×1536). Háttér: tökéletesen egyszínű, tiszta zöld (#00FF00), árnyalás és színátmenet nélkül, padlóárnyék és háttérfal nélkül, a témán ne legyen zöld visszaverődés. Ne fehér, ne átlátszó, ne sakktábla. A téma csak az alsó szélen futhat ki a képből; a többi szélnél maradjon üres sáv. Mindkét váll, mindkét könyök és mindkét kéz férjen bele a képbe, bal és jobb oldalon legalább 60 pixel tiszta zöld sávval.
```

### D06 · Zbigniew Kowalski, lengyel utazó

- **Cél / hely a játékban:** Fülke, az ablak mögött (2. éj).
- **Fájlnév:** `kowalski_zbigniew.png` → `art/rp/characters/kowalski_zbigniew.png`
- **Méretarány:** 2:3 álló (1024×1536)
- **Háttér:** átlátszó (PNG alfa); ha nem megy: tiszta zöld #00FF00 háttér, az import kivágja; széle: alul kifuthat
- **Melléklet a ChatGPT-be:** nincs (ez az első kép ebből)

**Prompt (EN):**

```text
Painterly cinematic realism: a still frame from a dark 1980s Eastern European night film, repainted by hand in oils. Hungarian border crossing, February 1986. Sodium-vapour street lighting (deep amber-orange) against cold green-grey shadows. Wet asphalt and damp, cold winter air. Broken, muted colours (no pure hues); low saturation except the sodium orange. Visible brushwork: tighter and more detailed at the centre of interest, looser and rougher toward the edges of the image. Soft film grain, slightly lifted blacks, gentle halation around light sources. Realistic proportions and anatomy, restrained and quiet mood, slow dread, no gore. No text, no letters, no logos, no watermark, no signature, no frame or border.

Subject: a 54-year-old Polish traveller and small-time trader, a sly kind face, a grey flat cap, horn-rimmed glasses, a long beige raincoat over a thick sweater, an unlit cigarette between his fingers, February 1986. Waist-up portrait, three-quarter view, leaning toward the booth window, asking for a light with the cigarette raised. Sodium orange light from the upper left, cold green-grey fill. Do not paint any breath vapour (the game adds it).

Format: portrait orientation, aspect ratio 2:3 (1024x1536). Background: a perfectly flat, pure chroma green (#00FF00) with no shading, no gradient, no floor shadow, no backdrop, and no green reflected on the subject. Not white, not transparent, not a checkerboard. The subject may run off the bottom edge only; keep a clear empty margin at every other edge. Both shoulders, both elbows and both hands must fit inside the image, with at least 60 pixels of pure green margin on the left and on the right.
```

**Prompt (HU):**

```text
Festői, filmes realizmus: egy sötét, 1980-as évekbeli kelet-európai éjszakai film egyetlen kockája, kézzel, olajjal átfestve. Magyar határátkelő, 1986. február. Nátriumgőz-lámpák mély borostyán-narancs fénye, hideg zöldesszürke árnyékok. Nedves aszfalt, nyirkos, hideg téli levegő. Tört, tompa színek (nincs tiszta szín); alacsony telítettség, kivéve a nátriumnarancsot. Látható ecsetkezelés: a kép közepén, a lényegnél pontosabb és részletesebb, a kép szélei felé lazább, durvább. Finom filmszemcse, kissé emelt feketék, enyhe fényudvar a fényforrások körül. Valósághű arányok és anatómia, visszafogott, csendes hangulat, lassú rettegés, vér és erőszak nélkül. Nincs felirat, betű, logó, vízjel, aláírás, keret.

Szereplő: 54 éves lengyel utazó és kis kereskedő, ravasz, de kedves arc, szürke svájcisapka, szarukeretes szemüveg, hosszú drapp ballonkabát vastag pulóver fölött, meggyújtatlan cigaretta az ujjai között, 1986 február. Derékig érő portré, félprofil, a fülkeablakhoz hajol, felemelt cigarettával tüzet kér. Nátriumnarancs fény balról felülről, hideg zöldesszürke derítés. Leheletpárát ne fess (a játék adja hozzá).

Formátum: álló, 2:3 képarány (1024×1536). Háttér: tökéletesen egyszínű, tiszta zöld (#00FF00), árnyalás és színátmenet nélkül, padlóárnyék és háttérfal nélkül, a témán ne legyen zöld visszaverődés. Ne fehér, ne átlátszó, ne sakktábla. A téma csak az alsó szélen futhat ki a képből; a többi szélnél maradjon üres sáv. Mindkét váll, mindkét könyök és mindkét kéz férjen bele a képbe, bal és jobb oldalon legalább 60 pixel tiszta zöld sávval.
```

### D07 · Rácz Ernőné (Teca néni)

- **Cél / hely a játékban:** Fülke, az ablak mögött (2. éj).
- **Fájlnév:** `racz_ernone.png` → `art/rp/characters/racz_ernone.png`
- **Méretarány:** 2:3 álló (1024×1536)
- **Háttér:** átlátszó (PNG alfa); ha nem megy: tiszta zöld #00FF00 háttér, az import kivágja; széle: alul kifuthat
- **Melléklet a ChatGPT-be:** nincs (ez az első kép ebből)

**Prompt (EN):**

```text
Painterly cinematic realism: a still frame from a dark 1980s Eastern European night film, repainted by hand in oils. Hungarian border crossing, February 1986. Sodium-vapour street lighting (deep amber-orange) against cold green-grey shadows. Wet asphalt and damp, cold winter air. Broken, muted colours (no pure hues); low saturation except the sodium orange. Visible brushwork: tighter and more detailed at the centre of interest, looser and rougher toward the edges of the image. Soft film grain, slightly lifted blacks, gentle halation around light sources. Realistic proportions and anatomy, restrained and quiet mood, slow dread, no gore. No text, no letters, no logos, no watermark, no signature, no frame or border.

Subject: a 66-year-old village grandmother, small and round, a black headscarf, a dark wool coat, a wicker basket covered with a chequered kitchen towel on her arm, February 1986. Waist-up portrait, three-quarter view, at the booth window, warm and chatty, holding out her local border-traffic card. Sodium orange light from the upper left, cold green-grey fill. Do not paint any breath vapour (the game adds it).

Format: portrait orientation, aspect ratio 2:3 (1024x1536). Background: a perfectly flat, pure chroma green (#00FF00) with no shading, no gradient, no floor shadow, no backdrop, and no green reflected on the subject. Not white, not transparent, not a checkerboard. The subject may run off the bottom edge only; keep a clear empty margin at every other edge. Both shoulders, both elbows and both hands must fit inside the image, with at least 60 pixels of pure green margin on the left and on the right.
```

**Prompt (HU):**

```text
Festői, filmes realizmus: egy sötét, 1980-as évekbeli kelet-európai éjszakai film egyetlen kockája, kézzel, olajjal átfestve. Magyar határátkelő, 1986. február. Nátriumgőz-lámpák mély borostyán-narancs fénye, hideg zöldesszürke árnyékok. Nedves aszfalt, nyirkos, hideg téli levegő. Tört, tompa színek (nincs tiszta szín); alacsony telítettség, kivéve a nátriumnarancsot. Látható ecsetkezelés: a kép közepén, a lényegnél pontosabb és részletesebb, a kép szélei felé lazább, durvább. Finom filmszemcse, kissé emelt feketék, enyhe fényudvar a fényforrások körül. Valósághű arányok és anatómia, visszafogott, csendes hangulat, lassú rettegés, vér és erőszak nélkül. Nincs felirat, betű, logó, vízjel, aláírás, keret.

Szereplő: 66 éves falusi nagymama, kicsi és gömbölyű, fekete fejkendő, sötét gyapjúkabát, a karján kockás konyharuhával letakart vesszőkosár, 1986 február. Derékig érő portré, félprofil, a fülkeablaknál, kedves és beszédes, a kishatárforgalmi igazolványát nyújtja. Nátriumnarancs fény balról felülről, hideg zöldesszürke derítés. Leheletpárát ne fess (a játék adja hozzá).

Formátum: álló, 2:3 képarány (1024×1536). Háttér: tökéletesen egyszínű, tiszta zöld (#00FF00), árnyalás és színátmenet nélkül, padlóárnyék és háttérfal nélkül, a témán ne legyen zöld visszaverődés. Ne fehér, ne átlátszó, ne sakktábla. A téma csak az alsó szélen futhat ki a képből; a többi szélnél maradjon üres sáv. Mindkét váll, mindkét könyök és mindkét kéz férjen bele a képbe, bal és jobb oldalon legalább 60 pixel tiszta zöld sávval.
```

### D08 · Georgi Petrov, bolgár kamionsofőr

- **Cél / hely a játékban:** Fülke, az ablak mögött (3. éj).
- **Fájlnév:** `petrov_georgi.png` → `art/rp/characters/petrov_georgi.png`
- **Méretarány:** 2:3 álló (1024×1536)
- **Háttér:** átlátszó (PNG alfa); ha nem megy: tiszta zöld #00FF00 háttér, az import kivágja; széle: alul kifuthat
- **Melléklet a ChatGPT-be:** nincs (ez az első kép ebből)

**Prompt (EN):**

```text
Painterly cinematic realism: a still frame from a dark 1980s Eastern European night film, repainted by hand in oils. Hungarian border crossing, February 1986. Sodium-vapour street lighting (deep amber-orange) against cold green-grey shadows. Wet asphalt and damp, cold winter air. Broken, muted colours (no pure hues); low saturation except the sodium orange. Visible brushwork: tighter and more detailed at the centre of interest, looser and rougher toward the edges of the image. Soft film grain, slightly lifted blacks, gentle halation around light sources. Realistic proportions and anatomy, restrained and quiet mood, slow dread, no gore. No text, no letters, no logos, no watermark, no signature, no frame or border.

Subject: a 51-year-old Bulgarian international truck driver, a lean tired face, a grey stubble, a dark knitted watch cap, a navy quilted jacket with a SOMAT-style blank company patch, a thick bundle of CMR papers, February 1986. Waist-up portrait, three-quarter view, at the booth window, terse, handing over the bundle of papers. Sodium orange light from the upper left, cold green-grey fill. Do not paint any breath vapour (the game adds it).

Format: portrait orientation, aspect ratio 2:3 (1024x1536). Background: a perfectly flat, pure chroma green (#00FF00) with no shading, no gradient, no floor shadow, no backdrop, and no green reflected on the subject. Not white, not transparent, not a checkerboard. The subject may run off the bottom edge only; keep a clear empty margin at every other edge. Both shoulders, both elbows and both hands must fit inside the image, with at least 60 pixels of pure green margin on the left and on the right.
```

**Prompt (HU):**

```text
Festői, filmes realizmus: egy sötét, 1980-as évekbeli kelet-európai éjszakai film egyetlen kockája, kézzel, olajjal átfestve. Magyar határátkelő, 1986. február. Nátriumgőz-lámpák mély borostyán-narancs fénye, hideg zöldesszürke árnyékok. Nedves aszfalt, nyirkos, hideg téli levegő. Tört, tompa színek (nincs tiszta szín); alacsony telítettség, kivéve a nátriumnarancsot. Látható ecsetkezelés: a kép közepén, a lényegnél pontosabb és részletesebb, a kép szélei felé lazább, durvább. Finom filmszemcse, kissé emelt feketék, enyhe fényudvar a fényforrások körül. Valósághű arányok és anatómia, visszafogott, csendes hangulat, lassú rettegés, vér és erőszak nélkül. Nincs felirat, betű, logó, vízjel, aláírás, keret.

Szereplő: 51 éves bolgár nemzetközi kamionsofőr, szikár, fáradt arc, szürke borosta, sötét kötött sapka, sötétkék steppelt dzseki felirat nélküli vállalati folttal, vastag köteg fuvarlevél, 1986 február. Derékig érő portré, félprofil, a fülkeablaknál, szűkszavúan átadja a papírköteget. Nátriumnarancs fény balról felülről, hideg zöldesszürke derítés. Leheletpárát ne fess (a játék adja hozzá).

Formátum: álló, 2:3 képarány (1024×1536). Háttér: tökéletesen egyszínű, tiszta zöld (#00FF00), árnyalás és színátmenet nélkül, padlóárnyék és háttérfal nélkül, a témán ne legyen zöld visszaverődés. Ne fehér, ne átlátszó, ne sakktábla. A téma csak az alsó szélen futhat ki a képből; a többi szélnél maradjon üres sáv. Mindkét váll, mindkét könyök és mindkét kéz férjen bele a képbe, bal és jobb oldalon legalább 60 pixel tiszta zöld sávval.
```

### D09 · Hegedűs Tamás, gépészmérnök

- **Cél / hely a játékban:** Fülke, az ablak mögött (3. éj).
- **Fájlnév:** `hegedus_tamas.png` → `art/rp/characters/hegedus_tamas.png`
- **Méretarány:** 2:3 álló (1024×1536)
- **Háttér:** átlátszó (PNG alfa); ha nem megy: tiszta zöld #00FF00 háttér, az import kivágja; széle: alul kifuthat
- **Melléklet a ChatGPT-be:** nincs (ez az első kép ebből)

**Prompt (EN):**

```text
Painterly cinematic realism: a still frame from a dark 1980s Eastern European night film, repainted by hand in oils. Hungarian border crossing, February 1986. Sodium-vapour street lighting (deep amber-orange) against cold green-grey shadows. Wet asphalt and damp, cold winter air. Broken, muted colours (no pure hues); low saturation except the sodium orange. Visible brushwork: tighter and more detailed at the centre of interest, looser and rougher toward the edges of the image. Soft film grain, slightly lifted blacks, gentle halation around light sources. Realistic proportions and anatomy, restrained and quiet mood, slow dread, no gore. No text, no letters, no logos, no watermark, no signature, no frame or border.

Subject: a 45-year-old Budapest mechanical engineer on a work trip, neat side-parted hair, thin metal-rimmed glasses, a camel wool overcoat over a suit and tie, a leather briefcase, February 1986. Waist-up portrait, three-quarter view, at the booth window, very correct and composed, offering his service passport. Sodium orange light from the upper left, cold green-grey fill. Do not paint any breath vapour (the game adds it).

Format: portrait orientation, aspect ratio 2:3 (1024x1536). Background: a perfectly flat, pure chroma green (#00FF00) with no shading, no gradient, no floor shadow, no backdrop, and no green reflected on the subject. Not white, not transparent, not a checkerboard. The subject may run off the bottom edge only; keep a clear empty margin at every other edge. Both shoulders, both elbows and both hands must fit inside the image, with at least 60 pixels of pure green margin on the left and on the right.
```

**Prompt (HU):**

```text
Festői, filmes realizmus: egy sötét, 1980-as évekbeli kelet-európai éjszakai film egyetlen kockája, kézzel, olajjal átfestve. Magyar határátkelő, 1986. február. Nátriumgőz-lámpák mély borostyán-narancs fénye, hideg zöldesszürke árnyékok. Nedves aszfalt, nyirkos, hideg téli levegő. Tört, tompa színek (nincs tiszta szín); alacsony telítettség, kivéve a nátriumnarancsot. Látható ecsetkezelés: a kép közepén, a lényegnél pontosabb és részletesebb, a kép szélei felé lazább, durvább. Finom filmszemcse, kissé emelt feketék, enyhe fényudvar a fényforrások körül. Valósághű arányok és anatómia, visszafogott, csendes hangulat, lassú rettegés, vér és erőszak nélkül. Nincs felirat, betű, logó, vízjel, aláírás, keret.

Szereplő: 45 éves budapesti gépészmérnök kiküldetésen, gondosan oldalra fésült haj, vékony fémkeretes szemüveg, teveszőr gyapjúkabát öltöny és nyakkendő fölött, bőr aktatáska, 1986 február. Derékig érő portré, félprofil, a fülkeablaknál, nagyon korrekt és összeszedett, a szolgálati útlevelét nyújtja. Nátriumnarancs fény balról felülről, hideg zöldesszürke derítés. Leheletpárát ne fess (a játék adja hozzá).

Formátum: álló, 2:3 képarány (1024×1536). Háttér: tökéletesen egyszínű, tiszta zöld (#00FF00), árnyalás és színátmenet nélkül, padlóárnyék és háttérfal nélkül, a témán ne legyen zöld visszaverődés. Ne fehér, ne átlátszó, ne sakktábla. A téma csak az alsó szélen futhat ki a képből; a többi szélnél maradjon üres sáv. Mindkét váll, mindkét könyök és mindkét kéz férjen bele a képbe, bal és jobb oldalon legalább 60 pixel tiszta zöld sávval.
```

### D10 · Csizmadia Lajos, nyugdíjas gazda

- **Cél / hely a játékban:** Fülke, az ablak mögött (3. éj).
- **Fájlnév:** `csizmadia_lajos.png` → `art/rp/characters/csizmadia_lajos.png`
- **Méretarány:** 2:3 álló (1024×1536)
- **Háttér:** átlátszó (PNG alfa); ha nem megy: tiszta zöld #00FF00 háttér, az import kivágja; széle: alul kifuthat
- **Melléklet a ChatGPT-be:** nincs (ez az első kép ebből)

**Prompt (EN):**

```text
Painterly cinematic realism: a still frame from a dark 1980s Eastern European night film, repainted by hand in oils. Hungarian border crossing, February 1986. Sodium-vapour street lighting (deep amber-orange) against cold green-grey shadows. Wet asphalt and damp, cold winter air. Broken, muted colours (no pure hues); low saturation except the sodium orange. Visible brushwork: tighter and more detailed at the centre of interest, looser and rougher toward the edges of the image. Soft film grain, slightly lifted blacks, gentle halation around light sources. Realistic proportions and anatomy, restrained and quiet mood, slow dread, no gore. No text, no letters, no logos, no watermark, no signature, no frame or border.

Subject: an 80-year-old farmer, thin and stooped, a deeply lined face, a black felt hat, a heavy old sheepskin coat, a wooden walking stick, a black mourning ribbon on his lapel, February 1986. Waist-up portrait, three-quarter view, standing at the booth window, shivering slightly, leaning on his stick. Sodium orange light from the upper left, cold green-grey fill. Do not paint any breath vapour (the game adds it).

Format: portrait orientation, aspect ratio 2:3 (1024x1536). Background: a perfectly flat, pure chroma green (#00FF00) with no shading, no gradient, no floor shadow, no backdrop, and no green reflected on the subject. Not white, not transparent, not a checkerboard. The subject may run off the bottom edge only; keep a clear empty margin at every other edge. Both shoulders, both elbows and both hands must fit inside the image, with at least 60 pixels of pure green margin on the left and on the right.
```

**Prompt (HU):**

```text
Festői, filmes realizmus: egy sötét, 1980-as évekbeli kelet-európai éjszakai film egyetlen kockája, kézzel, olajjal átfestve. Magyar határátkelő, 1986. február. Nátriumgőz-lámpák mély borostyán-narancs fénye, hideg zöldesszürke árnyékok. Nedves aszfalt, nyirkos, hideg téli levegő. Tört, tompa színek (nincs tiszta szín); alacsony telítettség, kivéve a nátriumnarancsot. Látható ecsetkezelés: a kép közepén, a lényegnél pontosabb és részletesebb, a kép szélei felé lazább, durvább. Finom filmszemcse, kissé emelt feketék, enyhe fényudvar a fényforrások körül. Valósághű arányok és anatómia, visszafogott, csendes hangulat, lassú rettegés, vér és erőszak nélkül. Nincs felirat, betű, logó, vízjel, aláírás, keret.

Szereplő: 80 éves gazda, sovány és hajlott, mélyen barázdált arc, fekete kalap, nehéz, régi bekecs, fa sétabot, fekete gyászszalag a hajtókán, 1986 február. Derékig érő portré, félprofil, a fülkeablaknál áll, kissé didereg, a botjára támaszkodik. Nátriumnarancs fény balról felülről, hideg zöldesszürke derítés. Leheletpárát ne fess (a játék adja hozzá).

Formátum: álló, 2:3 képarány (1024×1536). Háttér: tökéletesen egyszínű, tiszta zöld (#00FF00), árnyalás és színátmenet nélkül, padlóárnyék és háttérfal nélkül, a témán ne legyen zöld visszaverődés. Ne fehér, ne átlátszó, ne sakktábla. A téma csak az alsó szélen futhat ki a képből; a többi szélnél maradjon üres sáv. Mindkét váll, mindkét könyök és mindkét kéz férjen bele a képbe, bal és jobb oldalon legalább 60 pixel tiszta zöld sávval.
```

### D11 · Jelena Markovic, ápolónő

- **Cél / hely a játékban:** Fülke, az ablak mögött (3. éj).
- **Fájlnév:** `markovic_jelena.png` → `art/rp/characters/markovic_jelena.png`
- **Méretarány:** 2:3 álló (1024×1536)
- **Háttér:** átlátszó (PNG alfa); ha nem megy: tiszta zöld #00FF00 háttér, az import kivágja; széle: alul kifuthat
- **Melléklet a ChatGPT-be:** nincs (ez az első kép ebből)

**Prompt (EN):**

```text
Painterly cinematic realism: a still frame from a dark 1980s Eastern European night film, repainted by hand in oils. Hungarian border crossing, February 1986. Sodium-vapour street lighting (deep amber-orange) against cold green-grey shadows. Wet asphalt and damp, cold winter air. Broken, muted colours (no pure hues); low saturation except the sodium orange. Visible brushwork: tighter and more detailed at the centre of interest, looser and rougher toward the edges of the image. Soft film grain, slightly lifted blacks, gentle halation around light sources. Realistic proportions and anatomy, restrained and quiet mood, slow dread, no gore. No text, no letters, no logos, no watermark, no signature, no frame or border.

Subject: a 26-year-old nurse from Horgos who works nights at the Szeged surgical clinic, dark hair in a bun, a practical navy coat with a white nurse's collar showing at the neck, a plain shoulder bag, February 1986. Waist-up portrait, three-quarter view, at the booth window, anxious and honest, holding her work ID card. Sodium orange light from the upper left, cold green-grey fill. Do not paint any breath vapour (the game adds it).

Format: portrait orientation, aspect ratio 2:3 (1024x1536). Background: a perfectly flat, pure chroma green (#00FF00) with no shading, no gradient, no floor shadow, no backdrop, and no green reflected on the subject. Not white, not transparent, not a checkerboard. The subject may run off the bottom edge only; keep a clear empty margin at every other edge. Both shoulders, both elbows and both hands must fit inside the image, with at least 60 pixels of pure green margin on the left and on the right.
```

**Prompt (HU):**

```text
Festői, filmes realizmus: egy sötét, 1980-as évekbeli kelet-európai éjszakai film egyetlen kockája, kézzel, olajjal átfestve. Magyar határátkelő, 1986. február. Nátriumgőz-lámpák mély borostyán-narancs fénye, hideg zöldesszürke árnyékok. Nedves aszfalt, nyirkos, hideg téli levegő. Tört, tompa színek (nincs tiszta szín); alacsony telítettség, kivéve a nátriumnarancsot. Látható ecsetkezelés: a kép közepén, a lényegnél pontosabb és részletesebb, a kép szélei felé lazább, durvább. Finom filmszemcse, kissé emelt feketék, enyhe fényudvar a fényforrások körül. Valósághű arányok és anatómia, visszafogott, csendes hangulat, lassú rettegés, vér és erőszak nélkül. Nincs felirat, betű, logó, vízjel, aláírás, keret.

Szereplő: 26 éves horgosi ápolónő, a szegedi sebészeten éjszakázik, kontyba fogott sötét haj, praktikus sötétkék kabát, a nyakánál kilátszik a fehér nővérgallér, egyszerű válltáska, 1986 február. Derékig érő portré, félprofil, a fülkeablaknál, idegesen és őszintén, a munkáltatói igazolványát tartja. Nátriumnarancs fény balról felülről, hideg zöldesszürke derítés. Leheletpárát ne fess (a játék adja hozzá).

Formátum: álló, 2:3 képarány (1024×1536). Háttér: tökéletesen egyszínű, tiszta zöld (#00FF00), árnyalás és színátmenet nélkül, padlóárnyék és háttérfal nélkül, a témán ne legyen zöld visszaverődés. Ne fehér, ne átlátszó, ne sakktábla. A téma csak az alsó szélen futhat ki a képből; a többi szélnél maradjon üres sáv. Mindkét váll, mindkét könyök és mindkét kéz férjen bele a képbe, bal és jobb oldalon legalább 60 pixel tiszta zöld sávval.
```

### D12 · Kiss László és családja

- **Cél / hely a játékban:** Fülke, az ablak mögött (3. éj).
- **Fájlnév:** `kiss_laszlo.png` → `art/rp/characters/kiss_laszlo.png`
- **Méretarány:** 2:3 álló (1024×1536)
- **Háttér:** átlátszó (PNG alfa); ha nem megy: tiszta zöld #00FF00 háttér, az import kivágja; széle: alul kifuthat
- **Melléklet a ChatGPT-be:** nincs (ez az első kép ebből)

**Prompt (EN):**

```text
Painterly cinematic realism: a still frame from a dark 1980s Eastern European night film, repainted by hand in oils. Hungarian border crossing, February 1986. Sodium-vapour street lighting (deep amber-orange) against cold green-grey shadows. Wet asphalt and damp, cold winter air. Broken, muted colours (no pure hues); low saturation except the sodium orange. Visible brushwork: tighter and more detailed at the centre of interest, looser and rougher toward the edges of the image. Soft film grain, slightly lifted blacks, gentle halation around light sources. Realistic proportions and anatomy, restrained and quiet mood, slow dread, no gore. No text, no letters, no logos, no watermark, no signature, no frame or border.

Subject: a 33-year-old Szeged father, a tired good-humoured face, a short beard, a brown corduroy jacket, a child's knitted mitten sticking out of his pocket, February 1986. Waist-up portrait, three-quarter view, standing at the booth window, holding out three passports fanned in one hand. Sodium orange light from the upper left, cold green-grey fill. Do not paint any breath vapour (the game adds it).

Format: portrait orientation, aspect ratio 2:3 (1024x1536). Background: a perfectly flat, pure chroma green (#00FF00) with no shading, no gradient, no floor shadow, no backdrop, and no green reflected on the subject. Not white, not transparent, not a checkerboard. The subject may run off the bottom edge only; keep a clear empty margin at every other edge. Both shoulders, both elbows and both hands must fit inside the image, with at least 60 pixels of pure green margin on the left and on the right.
```

**Prompt (HU):**

```text
Festői, filmes realizmus: egy sötét, 1980-as évekbeli kelet-európai éjszakai film egyetlen kockája, kézzel, olajjal átfestve. Magyar határátkelő, 1986. február. Nátriumgőz-lámpák mély borostyán-narancs fénye, hideg zöldesszürke árnyékok. Nedves aszfalt, nyirkos, hideg téli levegő. Tört, tompa színek (nincs tiszta szín); alacsony telítettség, kivéve a nátriumnarancsot. Látható ecsetkezelés: a kép közepén, a lényegnél pontosabb és részletesebb, a kép szélei felé lazább, durvább. Finom filmszemcse, kissé emelt feketék, enyhe fényudvar a fényforrások körül. Valósághű arányok és anatómia, visszafogott, csendes hangulat, lassú rettegés, vér és erőszak nélkül. Nincs felirat, betű, logó, vízjel, aláírás, keret.

Szereplő: 33 éves szegedi apa, fáradt, de jókedvű arc, rövid szakáll, barna kordbársony zakó, a zsebéből kilóg egy gyerek kötött kesztyűje, 1986 február. Derékig érő portré, félprofil, a fülkeablaknál áll, egyik kezében legyezőszerűen három útlevelet nyújt. Nátriumnarancs fény balról felülről, hideg zöldesszürke derítés. Leheletpárát ne fess (a játék adja hozzá).

Formátum: álló, 2:3 képarány (1024×1536). Háttér: tökéletesen egyszínű, tiszta zöld (#00FF00), árnyalás és színátmenet nélkül, padlóárnyék és háttérfal nélkül, a témán ne legyen zöld visszaverődés. Ne fehér, ne átlátszó, ne sakktábla. A téma csak az alsó szélen futhat ki a képből; a többi szélnél maradjon üres sáv. Mindkét váll, mindkét könyök és mindkét kéz férjen bele a képbe, bal és jobb oldalon legalább 60 pixel tiszta zöld sávval.
```

### D13 · Pálinkás Mária, postai hivatalvezető-helyettes

- **Cél / hely a játékban:** Fülke, az ablak mögött (4. éj).
- **Fájlnév:** `palinkas_maria.png` → `art/rp/characters/palinkas_maria.png`
- **Méretarány:** 2:3 álló (1024×1536)
- **Háttér:** átlátszó (PNG alfa); ha nem megy: tiszta zöld #00FF00 háttér, az import kivágja; széle: alul kifuthat
- **Melléklet a ChatGPT-be:** nincs (ez az első kép ebből)

**Prompt (EN):**

```text
Painterly cinematic realism: a still frame from a dark 1980s Eastern European night film, repainted by hand in oils. Hungarian border crossing, February 1986. Sodium-vapour street lighting (deep amber-orange) against cold green-grey shadows. Wet asphalt and damp, cold winter air. Broken, muted colours (no pure hues); low saturation except the sodium orange. Visible brushwork: tighter and more detailed at the centre of interest, looser and rougher toward the edges of the image. Soft film grain, slightly lifted blacks, gentle halation around light sources. Realistic proportions and anatomy, restrained and quiet mood, slow dread, no gore. No text, no letters, no logos, no watermark, no signature, no frame or border.

Subject: a 37-year-old village post-office deputy manager, a sensible short perm, a dark green wool coat, a string shopping bag with medicine boxes and a letter, February 1986. Waist-up portrait, three-quarter view, at the booth window, polite and a little worried, passport in hand. Sodium orange light from the upper left, cold green-grey fill. Do not paint any breath vapour (the game adds it).

Format: portrait orientation, aspect ratio 2:3 (1024x1536). Background: a perfectly flat, pure chroma green (#00FF00) with no shading, no gradient, no floor shadow, no backdrop, and no green reflected on the subject. Not white, not transparent, not a checkerboard. The subject may run off the bottom edge only; keep a clear empty margin at every other edge. Both shoulders, both elbows and both hands must fit inside the image, with at least 60 pixels of pure green margin on the left and on the right.
```

**Prompt (HU):**

```text
Festői, filmes realizmus: egy sötét, 1980-as évekbeli kelet-európai éjszakai film egyetlen kockája, kézzel, olajjal átfestve. Magyar határátkelő, 1986. február. Nátriumgőz-lámpák mély borostyán-narancs fénye, hideg zöldesszürke árnyékok. Nedves aszfalt, nyirkos, hideg téli levegő. Tört, tompa színek (nincs tiszta szín); alacsony telítettség, kivéve a nátriumnarancsot. Látható ecsetkezelés: a kép közepén, a lényegnél pontosabb és részletesebb, a kép szélei felé lazább, durvább. Finom filmszemcse, kissé emelt feketék, enyhe fényudvar a fényforrások körül. Valósághű arányok és anatómia, visszafogott, csendes hangulat, lassú rettegés, vér és erőszak nélkül. Nincs felirat, betű, logó, vízjel, aláírás, keret.

Szereplő: 37 éves falusi postai hivatalvezető-helyettes, praktikus rövid dauer, sötétzöld gyapjúkabát, gyógyszeresdobozokkal és egy levéllel teli hálós szatyor, 1986 február. Derékig érő portré, félprofil, a fülkeablaknál, udvariasan és kissé aggódva, kezében az útlevél. Nátriumnarancs fény balról felülről, hideg zöldesszürke derítés. Leheletpárát ne fess (a játék adja hozzá).

Formátum: álló, 2:3 képarány (1024×1536). Háttér: tökéletesen egyszínű, tiszta zöld (#00FF00), árnyalás és színátmenet nélkül, padlóárnyék és háttérfal nélkül, a témán ne legyen zöld visszaverődés. Ne fehér, ne átlátszó, ne sakktábla. A téma csak az alsó szélen futhat ki a képből; a többi szélnél maradjon üres sáv. Mindkét váll, mindkét könyök és mindkét kéz férjen bele a képbe, bal és jobb oldalon legalább 60 pixel tiszta zöld sávval.
```

### D14 · Sipos Ferenc, Hungarocamion-sofőr

- **Cél / hely a játékban:** Fülke, az ablak mögött (4. éj).
- **Fájlnév:** `sipos_ferenc.png` → `art/rp/characters/sipos_ferenc.png`
- **Méretarány:** 2:3 álló (1024×1536)
- **Háttér:** átlátszó (PNG alfa); ha nem megy: tiszta zöld #00FF00 háttér, az import kivágja; széle: alul kifuthat
- **Melléklet a ChatGPT-be:** nincs (ez az első kép ebből)

**Prompt (EN):**

```text
Painterly cinematic realism: a still frame from a dark 1980s Eastern European night film, repainted by hand in oils. Hungarian border crossing, February 1986. Sodium-vapour street lighting (deep amber-orange) against cold green-grey shadows. Wet asphalt and damp, cold winter air. Broken, muted colours (no pure hues); low saturation except the sodium orange. Visible brushwork: tighter and more detailed at the centre of interest, looser and rougher toward the edges of the image. Soft film grain, slightly lifted blacks, gentle halation around light sources. Realistic proportions and anatomy, restrained and quiet mood, slow dread, no gore. No text, no letters, no logos, no watermark, no signature, no frame or border.

Subject: a 47-year-old Hungarian long-haul truck driver, a big kind tired face, greying hair, a sheepskin-lined leather jacket, an orange crate label stuck to his sleeve, February 1986. Waist-up portrait, three-quarter view, at the booth window, weary but friendly, offering his logbook. Sodium orange light from the upper left, cold green-grey fill. Do not paint any breath vapour (the game adds it).

Format: portrait orientation, aspect ratio 2:3 (1024x1536). Background: a perfectly flat, pure chroma green (#00FF00) with no shading, no gradient, no floor shadow, no backdrop, and no green reflected on the subject. Not white, not transparent, not a checkerboard. The subject may run off the bottom edge only; keep a clear empty margin at every other edge. Both shoulders, both elbows and both hands must fit inside the image, with at least 60 pixels of pure green margin on the left and on the right.
```

**Prompt (HU):**

```text
Festői, filmes realizmus: egy sötét, 1980-as évekbeli kelet-európai éjszakai film egyetlen kockája, kézzel, olajjal átfestve. Magyar határátkelő, 1986. február. Nátriumgőz-lámpák mély borostyán-narancs fénye, hideg zöldesszürke árnyékok. Nedves aszfalt, nyirkos, hideg téli levegő. Tört, tompa színek (nincs tiszta szín); alacsony telítettség, kivéve a nátriumnarancsot. Látható ecsetkezelés: a kép közepén, a lényegnél pontosabb és részletesebb, a kép szélei felé lazább, durvább. Finom filmszemcse, kissé emelt feketék, enyhe fényudvar a fényforrások körül. Valósághű arányok és anatómia, visszafogott, csendes hangulat, lassú rettegés, vér és erőszak nélkül. Nincs felirat, betű, logó, vízjel, aláírás, keret.

Szereplő: 47 éves magyar kamionsofőr, nagy, kedves, fáradt arc, őszülő haj, birkabundás bélésű bőrdzseki, a kabátujjára ragadt narancsosláda-címke, 1986 február. Derékig érő portré, félprofil, a fülkeablaknál, fáradtan, de barátságosan nyújtja a menetlevelét. Nátriumnarancs fény balról felülről, hideg zöldesszürke derítés. Leheletpárát ne fess (a játék adja hozzá).

Formátum: álló, 2:3 képarány (1024×1536). Háttér: tökéletesen egyszínű, tiszta zöld (#00FF00), árnyalás és színátmenet nélkül, padlóárnyék és háttérfal nélkül, a témán ne legyen zöld visszaverődés. Ne fehér, ne átlátszó, ne sakktábla. A téma csak az alsó szélen futhat ki a képből; a többi szélnél maradjon üres sáv. Mindkét váll, mindkét könyök és mindkét kéz férjen bele a képbe, bal és jobb oldalon legalább 60 pixel tiszta zöld sávval.
```

### D15 · Fazekas Zoltán, egyetemi hallgató

- **Cél / hely a játékban:** Fülke, az ablak mögött (4. éj).
- **Fájlnév:** `fazekas_zoltan.png` → `art/rp/characters/fazekas_zoltan.png`
- **Méretarány:** 2:3 álló (1024×1536)
- **Háttér:** átlátszó (PNG alfa); ha nem megy: tiszta zöld #00FF00 háttér, az import kivágja; széle: alul kifuthat
- **Melléklet a ChatGPT-be:** nincs (ez az első kép ebből)

**Prompt (EN):**

```text
Painterly cinematic realism: a still frame from a dark 1980s Eastern European night film, repainted by hand in oils. Hungarian border crossing, February 1986. Sodium-vapour street lighting (deep amber-orange) against cold green-grey shadows. Wet asphalt and damp, cold winter air. Broken, muted colours (no pure hues); low saturation except the sodium orange. Visible brushwork: tighter and more detailed at the centre of interest, looser and rougher toward the edges of the image. Soft film grain, slightly lifted blacks, gentle halation around light sources. Realistic proportions and anatomy, restrained and quiet mood, slow dread, no gore. No text, no letters, no logos, no watermark, no signature, no frame or border.

Subject: a 23-year-old Szeged university student, longish messy hair, a denim jacket over a hooded sweatshirt, a long striped scarf, a cassette walkman with foam headphones around his neck, February 1986. Waist-up portrait, three-quarter view, at the booth window, apologetic and boyish, holding out his ID card. Sodium orange light from the upper left, cold green-grey fill. Do not paint any breath vapour (the game adds it).

Format: portrait orientation, aspect ratio 2:3 (1024x1536). Background: a perfectly flat, pure chroma green (#00FF00) with no shading, no gradient, no floor shadow, no backdrop, and no green reflected on the subject. Not white, not transparent, not a checkerboard. The subject may run off the bottom edge only; keep a clear empty margin at every other edge. Both shoulders, both elbows and both hands must fit inside the image, with at least 60 pixels of pure green margin on the left and on the right.
```

**Prompt (HU):**

```text
Festői, filmes realizmus: egy sötét, 1980-as évekbeli kelet-európai éjszakai film egyetlen kockája, kézzel, olajjal átfestve. Magyar határátkelő, 1986. február. Nátriumgőz-lámpák mély borostyán-narancs fénye, hideg zöldesszürke árnyékok. Nedves aszfalt, nyirkos, hideg téli levegő. Tört, tompa színek (nincs tiszta szín); alacsony telítettség, kivéve a nátriumnarancsot. Látható ecsetkezelés: a kép közepén, a lényegnél pontosabb és részletesebb, a kép szélei felé lazább, durvább. Finom filmszemcse, kissé emelt feketék, enyhe fényudvar a fényforrások körül. Valósághű arányok és anatómia, visszafogott, csendes hangulat, lassú rettegés, vér és erőszak nélkül. Nincs felirat, betű, logó, vízjel, aláírás, keret.

Szereplő: 23 éves szegedi egyetemista, hosszabb, kócos haj, farmerdzseki kapucnis pulóver fölött, hosszú csíkos sál, a nyakában szivacsos fejhallgatós kazettás walkman, 1986 február. Derékig érő portré, félprofil, a fülkeablaknál, bocsánatkérően és kamaszosan nyújtja a személyijét. Nátriumnarancs fény balról felülről, hideg zöldesszürke derítés. Leheletpárát ne fess (a játék adja hozzá).

Formátum: álló, 2:3 képarány (1024×1536). Háttér: tökéletesen egyszínű, tiszta zöld (#00FF00), árnyalás és színátmenet nélkül, padlóárnyék és háttérfal nélkül, a témán ne legyen zöld visszaverődés. Ne fehér, ne átlátszó, ne sakktábla. A téma csak az alsó szélen futhat ki a képből; a többi szélnél maradjon üres sáv. Mindkét váll, mindkét könyök és mindkét kéz férjen bele a képbe, bal és jobb oldalon legalább 60 pixel tiszta zöld sávval.
```

### D16 · Halmos Béla, nyugdíjas traktoros

- **Cél / hely a játékban:** Fülke, az ablak mögött (4. éj).
- **Fájlnév:** `halmos_bela.png` → `art/rp/characters/halmos_bela.png`
- **Méretarány:** 2:3 álló (1024×1536)
- **Háttér:** átlátszó (PNG alfa); ha nem megy: tiszta zöld #00FF00 háttér, az import kivágja; széle: alul kifuthat
- **Melléklet a ChatGPT-be:** nincs (ez az első kép ebből)

**Prompt (EN):**

```text
Painterly cinematic realism: a still frame from a dark 1980s Eastern European night film, repainted by hand in oils. Hungarian border crossing, February 1986. Sodium-vapour street lighting (deep amber-orange) against cold green-grey shadows. Wet asphalt and damp, cold winter air. Broken, muted colours (no pure hues); low saturation except the sodium orange. Visible brushwork: tighter and more detailed at the centre of interest, looser and rougher toward the edges of the image. Soft film grain, slightly lifted blacks, gentle halation around light sources. Realistic proportions and anatomy, restrained and quiet mood, slow dread, no gore. No text, no letters, no logos, no watermark, no signature, no frame or border.

Subject: a 72-year-old retired tractor driver, a red-cheeked mischievous face, a flat cap, a padded quilted jacket, a worn pack of Hungarian playing cards peeking from his breast pocket, February 1986. Waist-up portrait, three-quarter view, at the booth window, grinning conspiratorially. Sodium orange light from the upper left, cold green-grey fill. Do not paint any breath vapour (the game adds it).

Format: portrait orientation, aspect ratio 2:3 (1024x1536). Background: a perfectly flat, pure chroma green (#00FF00) with no shading, no gradient, no floor shadow, no backdrop, and no green reflected on the subject. Not white, not transparent, not a checkerboard. The subject may run off the bottom edge only; keep a clear empty margin at every other edge. Both shoulders, both elbows and both hands must fit inside the image, with at least 60 pixels of pure green margin on the left and on the right.
```

**Prompt (HU):**

```text
Festői, filmes realizmus: egy sötét, 1980-as évekbeli kelet-európai éjszakai film egyetlen kockája, kézzel, olajjal átfestve. Magyar határátkelő, 1986. február. Nátriumgőz-lámpák mély borostyán-narancs fénye, hideg zöldesszürke árnyékok. Nedves aszfalt, nyirkos, hideg téli levegő. Tört, tompa színek (nincs tiszta szín); alacsony telítettség, kivéve a nátriumnarancsot. Látható ecsetkezelés: a kép közepén, a lényegnél pontosabb és részletesebb, a kép szélei felé lazább, durvább. Finom filmszemcse, kissé emelt feketék, enyhe fényudvar a fényforrások körül. Valósághű arányok és anatómia, visszafogott, csendes hangulat, lassú rettegés, vér és erőszak nélkül. Nincs felirat, betű, logó, vízjel, aláírás, keret.

Szereplő: 72 éves nyugdíjas traktoros, piros arcú, huncut tekintetű, svájcisapka, vattakabát, a mellzsebéből kikandikál egy kopott magyar kártyapakli, 1986 február. Derékig érő portré, félprofil, a fülkeablaknál, cinkos vigyorral. Nátriumnarancs fény balról felülről, hideg zöldesszürke derítés. Leheletpárát ne fess (a játék adja hozzá).

Formátum: álló, 2:3 képarány (1024×1536). Háttér: tökéletesen egyszínű, tiszta zöld (#00FF00), árnyalás és színátmenet nélkül, padlóárnyék és háttérfal nélkül, a témán ne legyen zöld visszaverődés. Ne fehér, ne átlátszó, ne sakktábla. A téma csak az alsó szélen futhat ki a képből; a többi szélnél maradjon üres sáv. Mindkét váll, mindkét könyök és mindkét kéz férjen bele a képbe, bal és jobb oldalon legalább 60 pixel tiszta zöld sávval.
```

### D17 · Bodnár Lajos és Kati

- **Cél / hely a játékban:** Fülke, az ablak mögött (4. éj).
- **Fájlnév:** `bodnar_lajos.png` → `art/rp/characters/bodnar_lajos.png`
- **Méretarány:** 2:3 álló (1024×1536)
- **Háttér:** átlátszó (PNG alfa); ha nem megy: tiszta zöld #00FF00 háttér, az import kivágja; széle: alul kifuthat
- **Melléklet a ChatGPT-be:** nincs (ez az első kép ebből)

**Prompt (EN):**

```text
Painterly cinematic realism: a still frame from a dark 1980s Eastern European night film, repainted by hand in oils. Hungarian border crossing, February 1986. Sodium-vapour street lighting (deep amber-orange) against cold green-grey shadows. Wet asphalt and damp, cold winter air. Broken, muted colours (no pure hues); low saturation except the sodium orange. Visible brushwork: tighter and more detailed at the centre of interest, looser and rougher toward the edges of the image. Soft film grain, slightly lifted blacks, gentle halation around light sources. Realistic proportions and anatomy, restrained and quiet mood, slow dread, no gore. No text, no letters, no logos, no watermark, no signature, no frame or border.

Subject: a 42-year-old talkative father from Subotica, a moustache, a brown leather jacket; beside him his 10-year-old daughter Kati in a red knitted hat, holding a scarf against her swollen cheek, February 1986. Waist-up portrait, three-quarter view, both at the booth window, the father talking non-stop, the girl miserable. Sodium orange light from the upper left, cold green-grey fill. Do not paint any breath vapour (the game adds it).

Format: portrait orientation, aspect ratio 2:3 (1024x1536). Background: a perfectly flat, pure chroma green (#00FF00) with no shading, no gradient, no floor shadow, no backdrop, and no green reflected on the subject. Not white, not transparent, not a checkerboard. The subject may run off the bottom edge only; keep a clear empty margin at every other edge. Both shoulders, both elbows and both hands must fit inside the image, with at least 60 pixels of pure green margin on the left and on the right.
```

**Prompt (HU):**

```text
Festői, filmes realizmus: egy sötét, 1980-as évekbeli kelet-európai éjszakai film egyetlen kockája, kézzel, olajjal átfestve. Magyar határátkelő, 1986. február. Nátriumgőz-lámpák mély borostyán-narancs fénye, hideg zöldesszürke árnyékok. Nedves aszfalt, nyirkos, hideg téli levegő. Tört, tompa színek (nincs tiszta szín); alacsony telítettség, kivéve a nátriumnarancsot. Látható ecsetkezelés: a kép közepén, a lényegnél pontosabb és részletesebb, a kép szélei felé lazább, durvább. Finom filmszemcse, kissé emelt feketék, enyhe fényudvar a fényforrások körül. Valósághű arányok és anatómia, visszafogott, csendes hangulat, lassú rettegés, vér és erőszak nélkül. Nincs felirat, betű, logó, vízjel, aláírás, keret.

Szereplő: 42 éves beszédes szabadkai apa, bajusz, barna bőrdzseki; mellette 10 éves lánya, Kati piros kötött sapkában, a dagadt arcához sálat szorít, 1986 február. Derékig érő portré, félprofil, mindketten a fülkeablaknál, az apa megállás nélkül beszél, a kislány nyomorúságos. Nátriumnarancs fény balról felülről, hideg zöldesszürke derítés. Leheletpárát ne fess (a játék adja hozzá).

Formátum: álló, 2:3 képarány (1024×1536). Háttér: tökéletesen egyszínű, tiszta zöld (#00FF00), árnyalás és színátmenet nélkül, padlóárnyék és háttérfal nélkül, a témán ne legyen zöld visszaverődés. Ne fehér, ne átlátszó, ne sakktábla. A téma csak az alsó szélen futhat ki a képből; a többi szélnél maradjon üres sáv. Mindkét váll, mindkét könyök és mindkét kéz férjen bele a képbe, bal és jobb oldalon legalább 60 pixel tiszta zöld sávval.
```

## E) Alkalmazás

Az ikonból készül a főképernyő-ikon (iPhone: Megosztás → Főképernyőhöz adás) és a böngészőfül ikonja. Itt a köd a kép része (nem shader adja).

### E01 · Alkalmazásikon

- **Cél / hely a játékban:** Főképernyő-ikon (iPhone, Android) és böngészőfül; a betöltéskor is ez látszik.
- **Fájlnév:** `app_icon.png` → `art/rp/ui/app_icon.png`
- **Méretarány:** 1:1 négyzet (1024×1024)
- **Háttér:** teljes jelenet, a szélekig festve
- **Melléklet a ChatGPT-be:** nincs (ez az első kép ebből)

**Prompt (EN):**

```text
Painterly cinematic realism: a still frame from a dark 1980s Eastern European night film, repainted by hand in oils. Hungarian border crossing, February 1986. Sodium-vapour street lighting (deep amber-orange) against cold green-grey shadows. Wet asphalt and damp, cold winter air. Broken, muted colours (no pure hues); low saturation except the sodium orange. Visible brushwork: tighter and more detailed at the centre of interest, looser and rougher toward the edges of the image. Soft film grain, slightly lifted blacks, gentle halation around light sources. Realistic proportions and anatomy, restrained and quiet mood, slow dread, no gore. No text, no letters, no logos, no watermark, no signature, no frame or border.

App icon artwork, square, full-bleed, a single bold image that still reads at 60 pixels: at night, a red-and-white striped border barrier pole crosses the frame diagonally from lower left to upper right, lit from above by one sodium-vapour street lamp that glows deep amber in the upper right; behind and below it, flat horizontal bands of cold green-grey fog lie in layers, like stacked sheets of paper, swallowing the light. Deep green-black night sky. Keep everything important inside the central 80% (the phone rounds the corners). Simple, strong shapes and high contrast; no people, no vehicles, no buildings.

Format: square, aspect ratio 1:1 (1024x1024). Full-bleed scene painted to every edge.
```

**Prompt (HU):**

```text
Festői, filmes realizmus: egy sötét, 1980-as évekbeli kelet-európai éjszakai film egyetlen kockája, kézzel, olajjal átfestve. Magyar határátkelő, 1986. február. Nátriumgőz-lámpák mély borostyán-narancs fénye, hideg zöldesszürke árnyékok. Nedves aszfalt, nyirkos, hideg téli levegő. Tört, tompa színek (nincs tiszta szín); alacsony telítettség, kivéve a nátriumnarancsot. Látható ecsetkezelés: a kép közepén, a lényegnél pontosabb és részletesebb, a kép szélei felé lazább, durvább. Finom filmszemcse, kissé emelt feketék, enyhe fényudvar a fényforrások körül. Valósághű arányok és anatómia, visszafogott, csendes hangulat, lassú rettegés, vér és erőszak nélkül. Nincs felirat, betű, logó, vízjel, aláírás, keret.

Alkalmazásikon, négyzetes, a széléig kifestve, egyetlen erős kép, ami 60 pixelen is olvasható: éjszaka egy piros-fehér csíkos határsorompó rúdja átlósan keresztezi a képet balra lentről jobbra fel, felülről egyetlen nátriumgőz-lámpa világítja meg, ami jobbra fent mély borostyánszínben izzik; mögötte és alatta hideg zöldesszürke köd fekszik lapos, vízszintes rétegekben, mint egymásra rakott papírlapok, és elnyeli a fényt. Mély zöldesfekete éjszakai ég. Minden lényeges a kép középső 80%-án belül legyen (a telefon lekerekíti a sarkokat). Egyszerű, erős formák, nagy kontraszt; ember, jármű, épület nélkül.

Formátum: négyzet, 1:1 képarány (1024×1024). Teljes jelenet, minden szélig kifestve.
```

### E02 · A pult közelképe (Szabó kezének színpada)

- **Cél / hely a játékban:** Minden kézzel végzett cselekvés (pecsételés, aláírás, cigi, fegyver) ezen a közelképen játszódik.
- **Fájlnév:** `pult_kozeli.png` → `art/rp/env/fulke/pult_kozeli.png`
- **Méretarány:** 3:2 fekvő (1536×1024), a játék középről 16:9-re vágja
- **Háttér:** teljes jelenet, a szélekig festve
- **Melléklet a ChatGPT-be:** nincs (ez az első kép ebből)

**Prompt (EN):**

```text
Painterly cinematic realism: a still frame from a dark 1980s Eastern European night film, repainted by hand in oils. Hungarian border crossing, February 1986. Sodium-vapour street lighting (deep amber-orange) against cold green-grey shadows. Wet asphalt and damp, cold winter air. Broken, muted colours (no pure hues); low saturation except the sodium orange. Visible brushwork: tighter and more detailed at the centre of interest, looser and rougher toward the edges of the image. Soft film grain, slightly lifted blacks, gentle halation around light sources. Realistic proportions and anatomy, restrained and quiet mood, slow dread, no gore. No text, no letters, no logos, no watermark, no signature, no frame or border.

First-person view looking down at the top of a worn wooden counter in a border control booth at night, as if the viewer were seated at it with lowered eyes. A large faded green felt desk blotter fills the centre; the centre of the blotter is completely empty and clear (a sheet of paper will be placed there). Along the right edge an open tin box with a dark ink pad, and a shallow wooden paper tray; the lower right corner of the counter is bare wood. NO rubber stamp anywhere (Szabó's hand brings it in). Along the left edge a cheap ballpoint pen and a glass ashtray. One warm desk-lamp pool of light from the upper left, the rest falling off into darkness. No hands, no people, no papers, no text.

Format: landscape orientation, aspect ratio 3:2 (1536x1024). Full-bleed scene painted to every edge. Absolutely no fog, mist or haze in the image (the game adds its own fog in layers). No people unless described. Composition: the image will be cropped to 16:9 from the centre, so keep everything important out of the top and bottom 8%.
```

**Prompt (HU):**

```text
Festői, filmes realizmus: egy sötét, 1980-as évekbeli kelet-európai éjszakai film egyetlen kockája, kézzel, olajjal átfestve. Magyar határátkelő, 1986. február. Nátriumgőz-lámpák mély borostyán-narancs fénye, hideg zöldesszürke árnyékok. Nedves aszfalt, nyirkos, hideg téli levegő. Tört, tompa színek (nincs tiszta szín); alacsony telítettség, kivéve a nátriumnarancsot. Látható ecsetkezelés: a kép közepén, a lényegnél pontosabb és részletesebb, a kép szélei felé lazább, durvább. Finom filmszemcse, kissé emelt feketék, enyhe fényudvar a fényforrások körül. Valósághű arányok és anatómia, visszafogott, csendes hangulat, lassú rettegés, vér és erőszak nélkül. Nincs felirat, betű, logó, vízjel, aláírás, keret.

Első személyű nézet: lefelé nézünk egy határfülke kopott fapultjának tetejére éjszaka, mintha leszegett szemmel ülnénk előtte. Középen nagy, kifakult zöld filc íróalátét; az alátét közepe teljesen üres és szabad (oda kerül majd egy papírlap). A jobb szélen nyitott bádogdobozban sötét bélyegzőpárna és egy lapos fa papírtálca; a pult jobb alsó sarka csupasz fa. Bélyegző SEHOL (azt Szabó keze hozza). A bal szélen olcsó golyóstoll és üveg hamutartó. Egyetlen meleg asztali lámpafény-folt balról felülről, a többi sötétbe vész. Kéz, ember, papír, felirat nélkül. (Ha a meglévő képet szerkeszted: csak a fa bélyegzőt töröld, a helyén csupasz pultfa legyen, minden más maradjon változatlan.)

Formátum: fekvő, 3:2 képarány (1536×1024). Teljes jelenet, minden szélig kifestve. A képen semmilyen köd, pára vagy homály ne legyen (a játék rétegekben maga adja a ködöt). Ember csak akkor, ha a leírás kéri. Kompozíció: a képet középről 16:9-re vágjuk, ezért a lényeg ne kerüljön a felső és alsó 8%-ba.
```
