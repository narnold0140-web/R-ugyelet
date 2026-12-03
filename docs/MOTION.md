# Mozgásnyelv – „papír és köd”

A Rautópálya mozgásszabványa. Minden animáció, átmenet és effekt ehhez igazodik; ami ebből kilóg, az hiba.
Kód: `scripts/rp/motion.gd` (autoload: `Motion`), shaderek: `shaders/rp_fog_card.gdshader`,
`shaders/rp_composite.gdshader`, `shaders/rp_ink.gdshader`. Teszt: `tests/rp_motion_test.tscn`.

## 1. Alapelvek

1. **Minden mozgás vagy a papírmunka fizikáját, vagy a Köd lassúságát követi.** Nincs általános UI-animáció:
   nincs felúszó, ugráló, rugózó, csillogó gomb, nincs „juice”. Ami mozog, annak súlya, anyaga és hangja van
   (a hangot a 6. ágens rendeli minden mozgáshoz).
2. **Három mozgásfajta, soha nem keverve:**

   | Fajta | Kik | Hogyan | Eszköz |
   |---|---|---|---|
   | **Gép** | írógép, telex, tárcsa, óra | léptet, valódi ütemben, köztes állapot nélkül | `MECH`, `telex_delays()`, `type_delays()`, `mech_steps()` |
   | **Ember** | szereplők, Szabó keze, papír a kézben | sodródik, alacsony, szabálytalan zajjal; kritikusan csillapítva ül be | `human_drift()`, `tremor_offset()`, `spring_step()` + `SPRING_PAPER`/`SPRING_HAND` |
   | **Köd** | ködrétegek, a rekedtek jelei | fiókszerűen csúszik, megáll, pihen | `drawer_schedule()`, `drawer_progress()`, `EASE_DRAWER`, `SPRING_FOG` |

   Egy tárgy egyszerre csak egyfajta mozgást kap. A telex nem „ease-el”, a Köd nem „léptet”, az ember nem lő túl.
3. **Nincs rugózó vagy visszapattanó ív.** Minden görbe monoton (y ∈ [0, 1]), minden rugó kritikusan
   csillapított. A teszt ezt ellenőrzi.
4. **Minden fontos tett után legalább 400 ms teljes mozdulatlanság** (`SETTLE`): pecsét, aláírás, döntés,
   lövés után semmi nem mozdul a képen (a háttér Köde sem indít új csúszást ilyenkor; a már futó befejeződik).
5. **Átmenet csak fizikai** (lapfordulás, ajtó) **vagy kemény vágás.** Nincs áttűnés (crossfade), nincs
   elsötétülés-kivilágosodás.
6. **Nincs jumpscare, nincs időnyomás.** Semmi nem siet, és semmire nem kell várni: minden átugorható (6. pont).

## 2. Állandók (`Motion.*`)

### Időtartamok

| Név | Érték | Mire |
|---|---|---|
| `SETTLE` | 0,40 s | kötelező mozdulatlanság fontos tett után |
| `AIM` | 0,675 s | a pecsét árnyékának közeledése; az ütés pontosan ekkor |
| `DROP` | 1/24 s | az ütés egyetlen filmkockás lökése (`DROP_PX` = 3 px) |
| `MECH` | 0,150 s | gépi lépés: telex 50 baud (7,5 bit/karakter) |
| `DRAWER` | 2,4 s | egy ködréteg egy csúszása; utána `DRAWER_REST_MIN`–`MAX` (4–9 s) pihenő |
| `PAPER_SLIDE` | 0,55 s | irat csúszása a pulton |
| `PAPER_DROP` | 0,32 s | reggeli lap esése, tompa koppanással ér véget |
| `PAGE_TURN` | 0,70 s | naplólap fordulása (éjszakaváltás) |
| `DOOR` | 0,85 s | ajtónyitás, a következő helyiség fénye beömlik |
| `BREATH_FADE` | 1,2 s | lehelet-pára a képernyő szélén helyszínváltáskor |
| `TYPE_CHAR` ± `TYPE_JITTER` | 75 ± 30 ms | írógép-leütés |
| `TYPE_SPACE` / `TYPE_CR` | 110 / 380 ms | szóköz / kocsi-vissza (+ `TYPE_CR_JUMP_PX` = 2 px ugrás) |
| `TELEX_CHAR` / `TELEX_LINE_FEED` | 150 / 300 ms | telex, jitter nélkül |
| `DOUBLE_ECHO` | 0,220 s | a hasonmás tükörképének késése |
| `SHOT_FLASH_FRAMES` / `SHOT_SILENCE` | 1 kocka / 3,0 s | lövés |

### Görbék (cubic-bezier, mint a CSS-ben; `Motion.bezier_ease(t, curve)`)

| Név | Pontok | Jelleg |
|---|---|---|
| `EASE_AIM` | (0.55, 0.00, 0.85, 0.35) | gyorsuló közeledés, a végén nincs fékezés (a súly leér) |
| `EASE_DROP` | lineáris | egy kocka, nincs mit simítani |
| `EASE_DRAWER` | (0.25, 0.05, 0.10, 1.00) | fiók: lendül, súrlódással megáll, nem pattan vissza |
| `EASE_PAPER` | (0.20, 0.00, 0.00, 1.00) | súrlódásos csúszás |
| `EASE_SETTLE` | (0, 0, 0, 1) | ráállás (a SETTLE alatt semmi nem mozog) |

Godot-ban: `tween.tween_method(func(t): node.position.x = lerpf(a, b, Motion.eased(t, Motion.EASE_DRAWER)), 0.0, 1.0, Motion.DRAWER)`.
A beépített `Tween.TRANS_BACK`, `TRANS_ELASTIC`, `TRANS_BOUNCE` **tilos**.

### Rugók (kritikusan csillapított, `omega` 1/s-ban; beülés 99%-ig ≈ 6,64 / omega)

| Név | omega | Beül | Mire |
|---|---|---|---|
| `SPRING_PAPER` | 14,0 | ~0,47 s | irat követi az ujjat, papír a pulton |
| `SPRING_HAND` | 7,0 | ~0,95 s | Szabó keze: lassan, a súlya szerint (cigi, toll, pecsét, fegyver) |
| `SPRING_FOG` | 1,6 | ~4,1 s | a Köd-szint változására a rétegek coverage-e |

`Motion.spring_step(x, v, target, omega, dt) -> Vector2(x, v)` zárt alakú megoldás: **képkocka-sebességtől
független** (30, 60 és 144 fps ugyanoda visz), és nyugalomból indítva soha nem lő túl. 2D-ben:
`spring_step_v2()`. Saját beülési időből: `omega_for_settle(sec)`.

## 3. Pillanatonkénti specifikáció

### Írógép (feliratok, űrlapok, intró)
- Betűnként, `Motion.type_delays(text, seed)` szerinti ütemben (determinisztikus: ugyanaz a szöveg ugyanúgy íródik).
- Minden betű 0–1 px függőleges elcsúszással és 0,85–1,0 festék-sűrűséggel jelenik meg (seedből; a
  betű nem úszik be, egyszerre ott van).
- Sor végén `TYPE_CR`, a kocsi-vissza hanggal, a következő sor `TYPE_CR_JUMP_PX`-szel lejjebb „ugrik be”.
- Érintés: a hátralévő szöveg azonnal kiíródik (átugrás), a hang elmarad.

### Pecsét (`Motion.stamp_state(t)`, `stamp_timeline()`)
| t | Mi látszik |
|---|---|
| 0 → 675 ms | **csak a pecsét árnyéka** a papíron (`rp_ink` `shadow_*`): nagy, elmosott → kisebb, élesebb (`EASE_AIM`). Maga a pecsét nem látszik. |
| 675 ms | **ütés**: hang, a tinta egyszerre megjelenik, a papír 1 kockára 3 px-t lejjebb ugrik (`DROP`), utána vissza. |
| + 400 ms | teljes mozdulatlanság (`SETTLE`); a bevitel csak utána szabad. |

- A lenyomat **adat**: `Motion.make_stamp(pos_uv, seed, cell)` → `{pos, angle, pressure, tilt, size, seed, cell}`;
  menthető (JSON), determinisztikus. A szög ±6°, a nyomás 0,55–1,0, a billenés iránya véletlen: minden lenyomat más.
- Kirajzolás: `Motion.apply_stamps(material, stamps)` – az `rp_ink.gdshader` legfeljebb 4 lenyomatot visz
  (a legutóbbi 4-et); ha egy lapra több kell, a régebbieket a lap textúrájába kell sütni.
- **A következmény később és csendben jön** (reggeli lap, telex), soha nem a pecsét pillanatában.

### Iratok a pulton
- Az ujjat `SPRING_PAPER` rugóval követik (nem tapadnak rá), elengedve `EASE_PAPER`-rel `PAPER_SLIDE` alatt
  súrlódással megállnak. Elforgatás: legfeljebb ±2°, a csúszás irányából.
- A lapszél hullámossága shaderből (statikus), nem animált.
- Ajtónyitáskor (huzat): a pulton fekvő lapok sarka 0,3 s alatt 2–4 px-t emelkedik, `SPRING_PAPER`-rel ül vissza.

### Reggeli lapok
- Egyenként esnek a pultra: `PAPER_DROP`, a végén tompa koppanás (hang), a lap ±3°-kal, 4–12 px-nyi
  elcsúszással fekszik (seedből). Két lap között 0,25 s. Nincs pattanás.

### Telex
- Valódi 50 baud: karakterenként pontosan `MECH` = 150 ms, sorváltás 300 ms (`telex_delays()`).
- A papírszalag a karakterrel együtt, lépésben tolódik ki (szaggatottan, kattogva), nem folyamatosan.
- Átugrás: a teljes üzenet egyszerre kiíródik, a szalag a végpozícióba ugrik.

### Éjszakaváltás
- Nincs elsötétülés. Az ügyeleti napló lapja fordul (`PAGE_TURN`, `EASE_PAPER`), és rákerül az új dátum
  pecsétje a teljes pecsét-sorozattal (árnyék → ütés → `SETTLE`).

### Bizonyítékfal (4. ágens)
- A piros fonal Verlet-kötél (8–12 szem, 3 kényszer-iteráció/kocka, gravitáció). Helyes kapcsolatnál a
  pihenőhossz 0,6 s alatt a feszes hosszra rövidül; hibásnál a végpont elenged, a fonal lecsúszik és ellazul.

### A Köd
- **Rétegekben mozog, mint egymásra rakott iratok:** vízszintes sávok (`rp_fog_card`) csúsznak el egymáson,
  különböző sebességgel. Nem gomolyog. Ez a játék vizuális aláírása.
- Minden réteg saját menetrendet kap: `drawer_schedule(seed, n)` → csúszás (`DRAWER`, `EASE_DRAWER`) és
  pihenő (4–9 s) váltakozik; a `slide` uniformot a script állítja `drawer_progress()` szerint, rétegenként
  más irányba és mértékben (0,05–0,25 lapszélesség csúszásonként). A belső kúszás (`flow_speed`) lassú, folyamatos.
- **Mélység:** 3–5 réteg helyszínenként, `Parallax2D`-ben (a távoliak lassabbak, kisebbek, halványabbak).
  A rétegek a festett lapok közé kerülnek (L0 kint → Köd → L1 szoba → belső Köd → L2 előtér).
- **A Köd-szint a coverage-et hajtja** (`SPRING_FOG` rugón át, így a változás lomha):

  | Köd-szint (0–10) | Távoli rétegek | Közép (aszfalt) | Belső (szobában) |
  |---|---|---|---|
  | 0–2 | 0,2–0,4 | 0 | 0 |
  | 3–5 | 0,6–0,8 | 0,3–0,5 | 0 |
  | 6–8 | 0,9–1,0 | 0,6–0,8 | 0–0,3 |
  | 9–10 | 1,0 | 1,0 | 0,5–0,8 |

- **A Köd elnyeli a fényt:** ahol a takarás eléri a küszöböt (`swallow_at`), a fény nem halványul, hanem
  kivágott foltként eltűnik (`rp_composite`). A sorrend a Köd-szint emelkedésével: **a lámpák → a nedves
  aszfalt tükröződése → végül az asztali fény.** Ezt a rétegek `covers` beállítása adja (2. slot csak a
  belső rétegekben). A hang is tompul: a környezeti hang mélyáteresztő szűrőt kap (6. ágens).
- **A rekedtek jelei:** csak a látómező szélén mozdul valami, és csak akkor, ha a játékos épp nem oda néz
  (az utolsó érintés a képernyő másik felén volt, legalább 3 s-a). Lassú (≥ 4 s), csendes, soha nem hirtelen.

### Szereplők
- Az R2 kód-vezérelt légzése és ringása marad; ringás: `human_drift(t, seed)` (nem periodikus).
- A hideg miatt mindenki leheletfelhője látszik, a légzés ütemében (kb. 0,2 Hz).
- **Hasonmás:** nincs leheletfelhő; a ringása tökéletes szinusz (`double_sway(t)`, 0,25 Hz) – túl gondos
  utánzás; a tükörképe `DOUBLE_ECHO` = 220 ms-ot késik (gyűrűpufferből).
- **Kovács:** apró, emberi mozdulatok szünetekkel: csavarhúzót forgat (4–7 s-onként egy fél fordulat),
  teát kavar, a bögrét szó nélkül odatolja (`SPRING_PAPER`). Nincs ismétlődő ciklus: a szünetek seedből.

### Szabó (első személy)
- A keze lassan, a súlya szerint mozog (`SPRING_HAND`): cigi, toll, pecsét, fegyver.
- **Remegés:** `tremor_offset(t, dread01)` – valódi élettani frekvenciák (8,7 és 10,3 Hz), lassú
  amplitúdó-ingadozással, legfeljebb `TREMOR_MAX_PX` = 1,6 px teljes dread mellett. **Csak a rajzolt kéz
  mozdul; az érintési pontok, gombok, gyűjtőterületek soha.** Az aláírás vonala ugyanígy kissé csúnyább
  lesz (a rajzolt vonal pontjai kapják az eltolást, a beviteli logika nem).

### Átmenetek
- **Helyszínváltás:** ajtónyitás (`DOOR`), hideg levegő (lehelet-pára a képernyő szélén, `BREATH_FADE`), a
  következő helyiség fénye beömlik (a fényréteg 0 → 1, az ajtórés alakjában). Nincs áttűnés.
- **Lövés:** `SHOT_FLASH_FRAMES` = 1 villanó kocka (`rp_composite.flash` = 1 egy kockára), kemény vágás, utána
  `SHOT_SILENCE` = 3 s csend (a hangot is elvágjuk), és a szállingózó füst. Vér közelről nincs.

## 4. Csökkentett mozgás (`Motion.reduced`)

Kapcsoló a beállításokban; a `reduced_changed` jelzésre minden futó rendszer átáll.

| Mi | Normál | Csökkentett |
|---|---|---|
| Köd-rétegek | `DRAWER` | lassabbak (`fog_speed_scale()` = 0,35; a menetrend is nyúlik), de nem állnak meg |
| Szabó kezének remegése | dread szerint | nincs (`tremor_offset` = 0) |
| Pecsét | árnyék → ütés 675 ms-nál | **azonnal megjelenik**, csak a `SETTLE` marad |
| Papír lökése, írógép-ugrás | 3 / 2 px | nincs |
| Írógép, telex | ütemben | ütemben (ez információ, nem díszítés), de átugorható |

Külön kapcsolók (akadálymentesség): **villogás** (ha ki, a lövés `flash`-e 0, csak a vágás marad),
**filmzaj** (`rp_composite.grain_amount` = 0), **rázkódás** (nincs DROP-lökés, nincs remegés).

## 5. Átugrás (`Motion.skip_requested`, `request_skip()`, `bind_skip(tween)`)

- Minden animáció megszakítható, és **egy érintéssel átugorható**. Az átugrás nem szakít félbe: a
  **végállapotba** ugrik (`tween.custom_step(1e6)`), és minden mellékhatás (hang kivételével) megtörténik.
- Aki animációt indít, hívja: `Motion.bind_skip(tween)`. A jelenet a saját érintéskezelőjében hív
  `Motion.request_skip()`-et, ha épp fut megkötött animáció.
- A `SETTLE` nem ugorható át rövidebbre, mint egy kocka: a bevitel a SETTLE végén szabadul fel; átugrással
  a SETTLE azonnal véget ér.
- Időnyomás nincs, de várakozás sem kötelező: egyetlen animáció sem blokkolja a játékot átugorhatatlanul.

## 6. Godot-megvalósítás

- **Renderer:** a projekt `mobile`, a web-export `gl_compatibility`; mindhárom shader mindkettőn fordul
  (ellenőrizve: Godot 4.4.1). Csak `canvas_item` shaderek, nincs 3D.
- **Kép-felépítés (helyszínenként):**
  1. `SubViewport` „Scene” (teljes felbontás): a festett lapok (`Parallax2D`, L0–L2), a szereplők, a kezek. Köd nincs.
  2. `SubViewport` „FogDensity” (**negyed felbontás**, `transparent_bg = true`): ugyanazok a `Parallax2D`
     rétegek, de csak a ködkártyák (`rp_fog_card`, `mode = 1`) és a szoba-lapok takarói (`mode = 2`, a lap
     textúrájával). **Hátulról előre** kell rajzolni; a `covers` monoton: egy kártya minden mögötte lévő
     fényslotot takar (távoli kártya `(1,0,0)`, a szoba előtti `(1,1,0)`, a belső `(1,1,1)`).
  3. `SubViewport` „Light” (**fél felbontás**): a fények szürke maszkjai csatornánként (R = lámpák,
     G = aszfalt-tükröződés, B = asztali lámpa). A festett lapokon a lámpák fénye nincs beleégetve.
  4. Egy teljes képernyős `ColorRect` `rp_composite`-tal: `scene_tex`, `fog_tex`, `light_tex` a három
     viewport textúrája. Ez az egyetlen post-FX lépés (ACES, emelt feketék, 24 fps-es szemcse, enyhe
     vignetta). **Kromatikus aberráció nincs.**
  - Egyszerű helyszínen (pl. menü) a kártyák `mode = 0`-ban közvetlenül a jelenetbe is rajzolhatók, kompozit nélkül.
- **Ködkártya textúra:** festett lap, R = sűrűség, G = erózió-maszk (a sáv belseje felé nő), ismételhető
  vízszintesen; folyástérkép RG (0,5 = nyugalom). A `slide`-ot a script hajtja, nem a `TIME`.
- **Pecsét:** az atlasz 2×2 cella, R csatorna = a pecsét rajzolata. A lenyomat adata a mentésbe kerül.
- **Motion autoload:** `Motion="*res://scripts/rp/motion.gd"` a `project.godot`-ban (a fő ágens köti be).
  Szándékosan nincs `class_name` (ütközne). Statikus segédek preload-dal is elérhetők:
  `const M := preload("res://scripts/rp/motion.gd")`.
- **Képkocka-függetlenség:** minden folyamatos mozgás `delta`-val számol (`spring_step`), minden ütemezett
  mozgás abszolút időből (`stamp_state(t)`, `drawer_progress(t)`, `mech_steps(t)`), így lassú gépen sem csúszik szét.
- **Determinizmus:** írógép-ütem, lenyomat, Köd-menetrend seedből; ugyanaz a mentés ugyanúgy néz ki.

## 7. Ellenőrzőlista új animációhoz

- [ ] Melyik fajta (gép / ember / Köd)? Csak annak az eszközeit használja.
- [ ] Nincs túllövés, nincs visszapattanás, nincs áttűnés.
- [ ] Fontos tett után `SETTLE`.
- [ ] `Motion.bind_skip()` – átugorható, a végállapotba ugrik.
- [ ] Csökkentett mozgásnál mit csinál? (4. pont)
- [ ] Van hozzá hang (6. ágens)?
- [ ] Az érintési pontok nem mozognak a remegéssel.
