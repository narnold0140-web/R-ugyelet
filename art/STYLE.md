# Stíluslap – „filmes, festett realizmus”

A Rautópálya minden képe úgy néz ki, mint **egy sötét, 1980-as évekbeli filmkocka, amelyet utólag olajjal átfestettek**.
Nem fotó, nem képregény, nem digitális koncept-art: festmény, amely egy filmkockára emlékszik.
Ez az R2 festett (gouache, tintakontúros) stílusának felnőttebb, realistább változata: a kontúr eltűnik,
a forma tónusból és fényből épül.

A közös prompt-alapot (lent, a jelölők között) a `tools/prompt_pack.py` innen olvassa ki, és minden
prompt elejére beilleszti. **Ha itt módosítasz, futtasd újra:** `python tools/prompt_pack.py`.

## 1. Alap-prompt (minden kép elejére kerül)

<!-- base:en -->
Painterly cinematic realism: a still frame from a dark 1980s Eastern European night film, repainted by hand in oils. Hungarian border crossing, February 1986. Sodium-vapour street lighting (deep amber-orange) against cold green-grey shadows. Wet asphalt and damp, cold winter air. Broken, muted colours (no pure hues); low saturation except the sodium orange. Visible brushwork: tighter and more detailed at the centre of interest, looser and rougher toward the edges of the image. Soft film grain, slightly lifted blacks, gentle halation around light sources. Realistic proportions and anatomy, restrained and quiet mood, slow dread, no gore. No text, no letters, no logos, no watermark, no signature, no frame or border.
<!-- /base:en -->

<!-- base:hu -->
Festői, filmes realizmus: egy sötét, 1980-as évekbeli kelet-európai éjszakai film egyetlen kockája, kézzel, olajjal átfestve. Magyar határátkelő, 1986. február. Nátriumgőz-lámpák mély borostyán-narancs fénye, hideg zöldesszürke árnyékok. Nedves aszfalt, nyirkos, hideg téli levegő. Tört, tompa színek (nincs tiszta szín); alacsony telítettség, kivéve a nátriumnarancsot. Látható ecsetkezelés: a kép közepén, a lényegnél pontosabb és részletesebb, a kép szélei felé lazább, durvább. Finom filmszemcse, kissé emelt feketék, enyhe fényudvar a fényforrások körül. Valósághű arányok és anatómia, visszafogott, csendes hangulat, lassú rettegés, vér és erőszak nélkül. Nincs felirat, betű, logó, vízjel, aláírás, keret.
<!-- /base:hu -->

## 2. Paletta

| Szerep | Szín | Hex | Megjegyzés |
|---|---|---|---|
| Nátrium (fő fény) | borostyán-narancs | `#D9822B` | az egyetlen telített szín; lámpák, fényfoltok |
| Nátrium a vizes aszfalton | tompa narancs | `#A8622A` | tükröződés, csíkokban |
| Hideg árnyék | zöldesszürke | `#3E4A44` | minden árnyék ebbe hajlik, soha nem fekete |
| Köd (a shader rajzolja!) | hideg zöldesszürke | `#76857D` | csak referencia: a képekbe NEM kerül köd |
| Egyenruha | olajzöld-szürke | `#5B6150` | határőr-egyenruha, téli |
| Papír | sárgult krém | `#D8D0B8` | iratok, napló, űrlap |
| Pecséttinta | hivatali lila | `#5C3A7A` | a lenyomatokat az `rp_ink` shader rajzolja |
| Izzós lámpa (belső) | meleg sárga | `#E8C27A` | asztali lámpa, kis felületen |
| Legmélyebb tónus | emelt fekete | `#141917` | a feketék sosem 0-k |

Az R2 hideg zöld-szürkéje marad; új a nátriumnarancs mint egyetlen meleg pólus.

## 3. Fény

- **Fő fény:** nátriumlámpa, magasan, oldalról vagy hátulról. Kemény, narancs, hosszú árnyékokkal.
- **Kitöltő fény:** nincs, vagy hideg, zöldes visszaverődés. Az árnyékos oldal sötét marad.
- **Belső terek:** egyetlen izzós asztali lámpa vagy neoncső (zöldes, villódzás nélkül a képen).
- **Szereplők:** ugyanazt a fényt kapják, mint a helyszín, ahol megjelennek: bal felső nátrium + hideg derítés.
  Átlátszó hátterű képnél is így, hogy a játékban ne hasson „ragasztottnak”.

## 4. Szabad / tilos

| Szabad | Tilos |
|---|---|
| olajfestmény-textúra, ecsetnyom | fotórealizmus, 3D-render, „AI-fényes” bőr |
| tört, piszkos színek | neon, telített kék vagy lila, HDR |
| nedvesség, pára, lehelet | **köd a képen** (a Ködöt a shader rajzolja, mert reagál a Köd-szintre) |
| 1986-os tárgyak: Trabant, Lada, IFA, Ikarus, TIR-kamion, bakelittelefon, telex, írógép | modern autó, LED, műanyag, mobiltelefon |
| visszafogott arcjáték, fáradtság | vigyorgó, pózoló, „heroikus” beállítás |
| kopott, rendezetlen hivatal | olvasható feliratok, plakátszöveg, logók, jelvény-szöveg |
| egyenruha jelzésszerűen (vállap, gallér) | olvasható rendfokozat-szöveg, kitalált címerek |
| csend, üresség, várakozás | jumpscare, torzított arc, vér, horror-klisé |

## 5. Egységesség – referencialapok

1. **Először a karakterlapok** készülnek (`art/PROMPTS_PACK.md`, „A” rész): elölnézet, félprofil és 3–5 arckifejezés.
   Ezek a **referenciák**. A felhasználó jóváhagyja őket, és onnantól minden további kép, amelyen a szereplő
   szerepel, a lapját kapja mellékletként a ChatGPT-ben.
2. **Egy beszélgetés = egy szereplő.** A ChatGPT-ben szereplőnként külön beszélgetés legyen; az első üzenet a
   karakterlap, utána jöhetnek az arckifejezések és a jelenetek. Így a modell végig ugyanazt az arcot látja.
3. **Ruha és kellék rögzített:** a lapon látható ruha, frizura, kellék (Kovács csavarhúzója, Kardos Ilona piros
   sála és kerek szemüvege) minden képen ugyanaz. Ha egy kép eltér, az import QA-ja nem ismeri fel, ezért a
   jóváhagyásnál kell kiszűrni: új prompt a hibás részletre.
4. **R2-folytonosság:** az R2-ből visszatérő szereplőknél az R2-portré is melléklet (`art/characters/*.png`).
   Ők *nem öregedtek* 1978 óta: ugyanaz az arc, csak a festésmód új.
5. **Helyszín-referencia:** minden helyszín hátsó rétege (L0) a saját helyszíne többi rétegének referenciája.
   A torony panorámáinál az „alap” állapot képe minden más állapot referenciája: ugyanaz a nézet, csak a
   tartalom változik (alakok, ablakok, kamion).
6. **Méretarányok:** a ChatGPT három méretet ad: 2:3 álló (1024×1536), 3:2 fekvő (1536×1024), 1:1 (1024×1024).
   A játék 16:9-es; a 3:2-es hátterekből középen vágunk 16:9-et, ezért a lényeg **ne kerüljön a felső és alsó
   8%-ba**. Ezt a promptok külön kérik.
7. **Hátterek típusa:**
   - *teljes jelenet:* a kép a szélekig ki van festve;
   - *átlátszó:* átlátszó hátterű PNG (szereplők, kezek, előtér-tárgyak). Ha a ChatGPT nem ad valódi
     átlátszóságot (sakktábla-mintát fest), kérj **egyszínű, tiszta zöld (#00FF00) hátteret**: az import
     kivágja;
   - *kulcsolt:* jelenet, amelynek ablaküvege egyszínű zöld (#00FF00): mögé kerül a kinti réteg és a Köd.
8. **Szél:** szereplőnél semmi nem érhet a kép széléhez (haj, könyök, cipő), kivéve, ahol a csomag kifejezetten
   megengedi (Szabó kezei alul). Az import ezt ellenőrzi („levágott szél”).

## 6. Referenciaképek (3–4 db)

A stílus rögzítéséhez ezek a képek szolgálnak (a jóváhagyás után kerülnek ide):

| # | Kép | Mit rögzít |
|---|---|---|
| R1 | `art/rp/ref/kovacs_lap.png` | arc, egyenruha, fény a szereplőkön |
| R2 | `art/rp/env/fulke/fulke_l0_kint.png` | nátriumfény, nedves aszfalt, éjszakai paletta |
| R3 | `art/rp/env/ugyelet/ugyelet_l1_szoba.png` | belső tér, papír, izzófény |
| R4 | `art/rp/env/torony/torony_alap_kozep.png` | tájkép, mélység köd nélkül |

Amíg ezek nincsenek meg, az R2 képei (`art/env/interior.png`, `art/characters/kardos_ilona.png`) adják a
hangulati irányt, de a festésmód új: kontúr nélküli, tónusos olaj.

## 7. Munkafolyamat röviden

1. `art/PROMPTS_PACK.md`: a blokk promptját bemásolod a ChatGPT-be, csatolod a megadott referenciát.
2. A kész képet **pontosan a megadott fájlnéven** mented az `art/inbox/` mappába (vagy feltöltöd ide).
3. `python tools/import_art.py` – a helyére teszi, kivágja, ellenőrzi, frissíti az `art/manifest.json`-t, és
   kiírja, mi hiányzik vagy javítandó.
