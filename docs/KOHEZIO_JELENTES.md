# Kohézió-jelentés: szöveg, tények, döntési lánc

Készült: 2026-12-02. A vizsgálat két részből állt:
- **lore és tények**: `narrative:lore-builder`;
- **döntés → következmény lánc**: `game-design:verify-design`, mind a 30 szereplő × 3 döntés.

A legsúlyosabb tételeket a forrásban újra ellenőriztem. Az átfedő találatokat (postás-levél, Kórus-ágyak, plébános) összevontam.

**Típus:**
- **Sz:** csak szövegcsere;
- **F:** új feltétel vagy variáns az adatban;
- **K:** kódváltozás.

## Törés (a játékos észreveheti, hogy nem stimmel)

| # | Hely | Probléma | Javítás | Típus |
|---|---|---|---|---|
| T1 | `booth.gd` 964, `korus_reszben` | A Kórus részleges döntését (pl. 2 be, 1 vissza) semmi nem olvassa. Mindenhol a „mind elment” szöveg jön: „A gyerekágyak üresek.”, gyerekdal a gát felől, Jolán: „Visszaküldte őket…”. Közben két gyerek otthon van. | `{"flag":"korus_reszben"}` variáns a village, a töredék, a 6. levél és a Jolán-special szövegére | F |
| T2 | `game_state.gd` `returned_humans()` | A Kórus csoport (`human: true`) a tagok mellett „A Kórus”-ként is bekerül a {visszakuldottek} listába. Akkor is, ha csak a Hasonmás tagot küldted vissza. | hagyja ki a `twins`-es karaktereket | K |
| T3 | `nights.json` `endings.kicserelt_falu.pages[2]` | Anyád megterít és figyeli, ahogy eszel, akkor is, ha visszaküldted vagy elkülönítetted. Változat csak az `anya:let_in` + ember esetre van. | `anya: return/isolate` változat, üres konyhával | F |
| T4 | `game_state.gd` `morning_events()` | A reggeli oldal nem alkalmazza a falu-variánsokat. Juliska reggelén „két árnyék a konyhaablakban” jelenik meg, akkor is, ha Mihály a ködben van. Ember Vidánál ugyanígy a Hasonmás-szöveg jön. A `juliska.outcomes.let_in` is fixen két árnyékot ír. | a `morning_events` használja a variánsokat (a `village_report` logikája szerint); Juliska outcome semleges | K+Sz |
| T5 | `nights[5].letter.text`, Kálmán return | „Kálmán azt mondta, nem vetted át a levelemet.” Kálmánt a ködbe küldted, a falu szerint „senki nem tudja, hol van”. | „Kálmán nem jött vissza a fülkétől. Azóta senki nem hord postát.” | Sz |
| T6 | `endings.kicserelt_falu.variants[0].pages[3]` | Az **igazi** anya „fiam”-nak szólít, pedig a játék fő jele, hogy ő soha nem mondja ezt. | „…Andriskám?” | Sz |
| T7 | `characters.json` `halasz_mihaly.outcomes.let_in` | Juliska „hetvenkét éves”, de 1914-ben született, tehát 64 éves. | „hatvannégy éves” | Sz |
| T8 | `uj_kezbesito` irat, „Szolgálatban: 1978. 11. 13. óta” és „Tegnap óta.” | Bajzát a 6. éjszakán (nov. 15.) jön, és csak a nov. 14-i Kálmán-döntés után. | 1978. 11. 15. és „Ma reggel óta.” | Sz |
| T9 | `vida_naplo.json`, 1960. aug. 3. | Vida UV alatt vizsgál egy pecsétet, pedig az UV-lámpa csak 1969-ben érkezett. | a bejegyzés dátuma: 1970. aug. 3. | Sz |
| T10 | `nights.json` `scenes[1].name` | „Fehér Ádámné” Ádám feleségét jelentené. Az irat szerint az anyja: „Fehér Istvánné”. | „Fehér Istvánné” | Sz |
| T11 | `szabo_belane.greeting` | „…minden röszkei igazolványt én írtam alá.” Hét irat ügyintézője más: Kiss J., Horváth. Ő maga küldi a játékost az iratokhoz. | „…a legtöbb röszkei igazolványt…” | Sz |

## Zavaró (logikai rés, figyelmes játékosnak feltűnik)

| # | Hely | Probléma | Javítás | Típus |
|---|---|---|---|---|
| Z1 | `pinter_margit` | `same_as:vida_ferenc`, mégis fix a `breath: true`. Hasonmásként is lehel, ami ütközik a „A HASONMÁS NEM LÉLEGZIK” szabállyal. | `tells_if_human` / `tells_if_hasonmas` | F |
| Z2 | `vida_ferenc.outcomes.let_in`; `pinter_margit` 2. kérdés | „…a te kézírásoddal, amit nem te írtál” és „Az nem ő.” Ez ember Vidánál is megjelenik. | `hasonmas` feltétel | F |
| Z3 | Pintér-töredék és -falusorok | Vidát úgy említik, mintha ugyanazt a döntést kapta volna („Vida hangja felel rá”, „két lábnyompár”, „egyenruhás férfival szemben”). | `vida_ferenc` decision-feltétel | F |
| Z4 | `toth_jolan.outcomes.let_in` | „…a testvérei énekeltek neki”, akkor is, ha a Kórus nincs otthon. | a mondat kikerül (a 6. levél már jól kezeli) | Sz |
| Z5 | `korus_*` outcomes | „hamisan énekel, ahogy mindig” a Hasonmás tagra is, pedig az ő hangja „tiszta”. | Hasonmás-változat | F |
| Z6 | `lukacs_andras` 2. kérdés | „Ezen a szombaton már nem ő sütötte.” (nov. 11.) A cserét csak a 5. éjszaka döntése okozza. | „Ezen a szombaton is túl édes lett.” | Sz |
| Z7 | `juliska` 4. kérdés | „A plébános úr miséje után indultam…”, pedig a pap épp előtte jött át a túlpartról. | „A plébános úr épp most ment el mellettem a gáton.” | Sz |
| Z8 | `vak_gyuri` 2. kérdés | A lakodalom „odaát” van, a beengedett pár viszont Röszkén van, és a szöveg a menyasszony sorsát sem nézi. | „Röszkén”, és feltétel: `menyasszony:let_in` | Sz+F |
| Z9 | `village.korus.morning_return`, 6. levél | Az üres gyerekágyak száma fix („két”, illetve „három”), pedig a visszaküldött gyerekek száma változik. | számsemleges szöveg | Sz |
| Z10 | Hajnal befejezés (let_in oldalak) | Vida kétszer veszi fel a sapkát a párkányról. | let_in: „a fején a sapka” | Sz |
| Z11 | `village.feher_adam.let_in` | A falu még keresi a szökevényt, a rádió szerint már elfogták (`adam_caught`). | `flag` variáns | F |
| Z12 | `varga_palne.outcomes.return` | „utánament az urának a ködbe”, akkor is, ha Pált elkülönítetted. | `varga_pal:isolate` változat | F |
| Z13 | `village.kerekes_jani.let_in` | Katit a parton látják, akkor is, ha elkülönítetted vagy visszaküldted. | `menyasszony` variáns | F |
| Z14 | `village.novak_edit.return` | „két hangot hallottak a gát felől”, akkor is, ha Erzsi otthon van. | `novak_erzsi` variáns | F |
| Z15 | `endings.kod.pages[3]` | Ott „számol, harmonikázik” valaki, akkor is, ha Tücsököt és Gyurit beengedted. | töredékből vagy feltételből | F |
| Z16 | `village.lukacs_andras` | A sorok nem követik anyád sorsát: „két csésze” akkor is, ha anyád nincs otthon. | `anya` variáns | F |
| Z17 | `uj_kezbesito` | Ha ember (Kálmán elkülönítve), a szövegei akkor is kísértetiesek. | `hasonmas: false` variáns | F |
| Z18 | `nights[5].telex` | A körözési lista Ádámot és Vidát akkor is felsorolja, ha már lezárt ügyek. | döntésfüggő sorok | F |
| Z19 | `postas_kalman` let_in | A reggeli hír szerint „nem jött levél”, és rögtön utána levél jön anyádtól. | utalás az idegen kézírásra | Sz |
| Z20 | `docs/KARAKTEREK.md`, `docs/LORE.md` | Elavult: Kórus „ember”, ikrek „egy döntés”, Vida próbája; Vida eltűnése „múlt kedd” (az adatban nov. 3., péntek); András „három hete végzett” (az adatban okt. 1.); a kicserélt falunál ki nem lehel párát. | a dokumentumok igazítása az adathoz | Sz (doksi) |

## Apróság

| # | Hely | Probléma | Javítás |
|---|---|---|---|
| A1 | `rozi_neni.outcomes.let_in` | „jövő karácsonykor nyolcvan”, a születési dátum szerint 79 | „idén karácsonykor lesz hetvenkilenc” |
| A2 | `bodo_andras.kartotek` | Az anyja neve ugyanaz, mint Halászé (Fehér Rozália) | más név |
| A3 | `postas_kalman.kartotek.name` | „Postás Kálmán” ↔ irat: „Kovács Kálmán” | „Kovács Kálmán” |
| A4 | `halasz_mihaly.outcomes.let_in` | Szombat reggel múlt időben: „szombaton rétest sütött” | „ma hajnalban…” |
| A5 | `toth_jolan` irat | „háztartásbeli (GYES)”, de 7 éves a legkisebb gyereke | „háztartásbeli” |
| A6 | Kórus-töredék | „A plébános nem szól rájuk”, akkor is, ha a pap nincs a faluban | „Senki nem szól rájuk.” |
| A7 | `village.bodo_andras.let_in` | „a gyermekotthon kerítésénél”, akkor is, ha Tücsök nincs ott | `tucsok` variáns |
| A8 | `village.korus.morning_*`, tagok `behind_door` | Holt szöveg: a csoportnak nincs reggeli híre; „három hangon” egyetlen elkülönített gyereknél is | csoport-hír, vagy tagonkénti sorok |
| A9 | `novak_edit_jelenet` | A „sorompó” ágon Edit a ködbe megy, a nyilvántartás mégis `let_in` | jelző és töredék |
| A10 | Village `complication` sor | „rendőrség kérdezősködött”, a lejárt iratnál is | csak `elfogato`/`eltunt` esetén |
| A11 | Holt alapszövegek | `varga_palne.special.text`, `feher_anya.by.lines[""]`, Szabóné 3. és Pintér 2. kérdés alapválasza | törlés |
| A12 | `lamp_traded` | Bakó return/isolate esetén a lámpacserének nincs nyoma | egy töredék |
| A13 | Molnár ↔ Ádám | „két járőrtársa nem jött vissza” ↔ „hárman jöttünk vissza” | szándékos hazugság? Ha nem, igazítani kell |

## Csendes döntések (nincs későbbi nyomuk, csak a saját falusoruk)
- `bodo_andras` és `uj_kezbesito` mindhárom döntése;
- `barany_geza`, `kerekes_jani`, `doktor_szentes`, `vak_gyuri`: return/isolate;
- `menyasszony`: let_in/return;
- `varga_pal`, `szabo_belane`: let_in;
- `varga_palne`: return;
- `novak_edit` és `novak_erzsi`: isolate;
- `anya`: return/isolate (csak a pontozásban számít).

Nem mind hiba: egy mellékszereplőnek elég egy falusor. A T3 és a Z15 viszont épp ebből a hiányból fakad.

## Javasolt sorrend
1. **Szövegcserék** (T5–T11, Z4, Z6, Z7, Z9, Z10, Z19, A1–A6): gyors, kockázat nélküli.
2. **Kód:** T2, T4 (`returned_humans`, `morning_events` + variánsok).
3. **Új feltételek** (T1, T3, Z1–Z3, Z5, Z8, Z11–Z18): a `validate_data.py` ellenőrzi őket. Utána kötelező a füstteszt és az `ending_sim`.
4. **Dokumentáció** (Z20).

## Állapot (javítás után)
Mind javítva, két kivétellel:
- **A11:** a holt alapszövegek maradnak. Tartalék szövegek: ha egy feltétel valaha nem teljesül, ezek jelennek meg, ezért nem töröltem őket.
- **A13:** a Molnár ↔ Ádám ellentmondás marad. Ez szándékos hivatalos hazugság: Molnár a jelentés nyelvén beszél, Ádám a valóságot mondja.

Új adatmezők:
- `outcome_variants` és `outcomes_if_hasonmas` / `outcomes_if_human`: a reggeli hír igazodik a többi döntéshez és a kiléthez.
- `{"all": [...]}` feltétel (kérdés-válaszoknál is).
- `{"flag": …, "is": false}`.
- `morning_text` a falu-variánsokban.
- `telex_drop_if`: a lezárt körözések lekerülnek a listáról.
- `special.texts.reszben`: ha a csoport csak részben ment haza.
- `choice.decision` a jelenetekben.

Kódváltozások:
- a reggeli oldal a falu-variánsokat használja (`village_line`);
- a `returned_humans` kihagyja a csoportot;
- a rendőrségi falusor csak körözésnél és eltűnésnél jelenik meg.

A `docs/KARAKTEREK.md` mostantól generált fájl: `python3 tools/gen_karakterek.py`.

Mindhárom ellenőrzés zöld: `validate_data.py`, a füstteszt (benne 12 új kohézió-ellenőrzés) és az `ending_sim` (mind az 5 befejezés elérhető).
