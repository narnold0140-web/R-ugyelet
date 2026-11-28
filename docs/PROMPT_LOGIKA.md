# Prompt: logikai bukfencek felderítése és javítása

Ezt a szöveget egy új munkamenetnek vagy alügynöknek kell odaadni. A repó gyökeréből fut.

Az R2 nevű játék szövegeiben és elágazásaiban keress logikai bukfenceket, és javítsd ki őket. Az R2 2D-s, döntésalapú horrorjáték. Helyszíne Röszke és a 2-es átkelő, 1978. november 10–16., hét éjszakán át.

**Mi számít bukfencnek.** Bukfenc az, amit egy figyelmes játékos egy végigjátszás alatt észrevenne, és emiatt nem hinné el a világot:
1. **Idő és dátum.** Az 1. éjszaka 1978. november 10., péntek, minden éjszaka egy nappal később jön. A reggeli oldalak a következő nap reggelén játszódnak. Hibás például:
   - „napok óta”, „esténként”, „vasárnap” egy olyan reggelen, ahol ez nem lehet igaz;
   - olyan életkor vagy évszám, amely ellentmond egy iratnak.
2. **Tények két helyen.** Ugyanaz a tény (név, rokonság, lakcím, dátum, foglalkozás, ki hol dolgozik, ki mikor halt meg) eltérően szerepel két szövegben. Ezeket kell összevetni:
   - iratmezők;
   - párbeszéd;
   - Vida naplója;
   - anyád levelei;
   - falusorok;
   - egyedi próbák;
   - a Lore.
3. **Döntéstől függő ellentmondás.** Egy szöveg olyan állapotot feltételez, amit egy másik döntés kizár. Például valaki integet, pedig visszaküldted; valaki hazamegy, pedig átadtad.
4. **Ki mit tudhat.** Egy szereplő olyasmit mond vagy tud, amit nem tudhat, vagy nem tud olyat, amit tudnia kellene.
5. **Fizikai és térbeli hiba.** Nincs híd, de valaki hídon jár. A karcolás az ablakkereten van, de a párbeszéd az asztalt említi. A tárgyak a fülkében vannak, de egy szöveg máshová teszi őket.
6. **Szabály és mechanika.** Az átirat vagy a szabályzat mást mond, mint amit a játék valójában ellenőriz. Ilyen lehet például:
   - az UV, a lehelet, a körözés és az okok (A–F) kezelése;
   - a keret;
   - a szabálysértés.
7. **Nyom, ami nem nyom.** Egy Hasonmás-jel embernél is egyértelműen kijön, vagy fordítva, ahol ezt nem szándékoltuk. A szándékos kétértelműség nem hiba: az UV elkenődése, Vida és Pintér Margit, a körülmények.
8. **Befejezés-összeférhetőség.** Egy töredék vagy záró bekezdés olyan befejezésbe kerül, ahol a főhős már nincs a faluban (Köd, új Ellenőr), vagy ellentmond az alapoldalaknak.

9. **Sorrend és előreszaladás.** Egy szöveg olyasmire utal, ami az adott éjszakán még nem történt meg, vagy olyan szereplőre, aki nem jött el (`requires`, `depends`). Ezeket kell figyelni:
   - Vida naplója egy oldallal korábban árul el valamit, mint ahogy a játék odaér (`night`, `flag`);
   - anyád levele olyan eseményt említ, ami a döntésektől függően meg sem történt;
   - egy rádió-forgalmazás olyan eszközt vagy szereplőt említ, ami még nincs a játékban. Az eszközök: UV és Dagi az 1. éjszakától, lehelet-próba a 2.-tól, zseblámpa a 3.-tól, tanácsi kartoték a 4.-től.
10. **Véletlen rétegek kontra megírt szöveg.** A sorsolt rétegek felülírhatják vagy kiolthatják a kézzel írt nyomokat:
    - a körülmények (`complications`, `visitor_view`);
    - az UV-eltérés (`uv_override`);
    - az irat-megjegyzés felülírása (`note_override`, a `hamis_engedely` megjegyzése);
    - a vízfolt (`stained`).

    Nézd meg, hol írnak felül egy szándékos nyomot, például egy irat `note`-ját. Ellenőrizd, hogy egy elveszett iratú szereplő párbeszéde nem hivatkozik-e az iratára, és hogy a köszönéshez fűzött mondat (`greeting` + körülmény) nyelvtanilag és tartalmilag illik-e minden szereplőhöz, aki megkaphatja. A `no_complication` listát is vesd össze ezzel.
11. **Kapcsolati háló.** Rajzold fel, ki kinek a rokona, szomszédja, munkatársa vagy szerelme (pl. Halász és Juliska, Tücsök és Bodó, Kerekes és Szűts Kati, Varga és Varga Pálné, Tóth Jolán és a Kórus, Vida és Pintér Margit, anyád és a posta). Minden szövegnek egyeznie kell ezzel. Ha valakinek a sorsa a másik szövegében szerepel, az ágaknak is egyezniük kell: ha visszaküldted, ne szerepeljen otthon.
12. **Nevek és nyelv.**
    - Ugyanaz a név mindenhol ugyanúgy szerepeljen, beleértve a beceneveket és a teljes neveket: Kati és Katalin, Erzsi és Erzsébet, Andriskám és András, Gyuri és Somogyi György. Anyád csak „Andriskám”-nak szólít; ez nyom, nem hiba.
    - Ragozás: a hívójelek tárgy- és részes esete (`radio.json → forms`), névelő (a/az), egyeztetés.
13. **Töredék ütközik töredékkel.** Egy befejezésben legfeljebb 4 töredék jelenik meg. Nézd meg, mondhat-e kettő ugyanarról a helyről vagy emberről mást, vagy ismételheti-e egymást, vagy az alapoldalt, vagy a falujelentést.
14. **Mentés és folytatás.** Betöltés után a játék az aktuális utazótól folytatódik. Egy szöveg se feltételezze, hogy a játékos az éjszaka eleji oldalakat épp most látta, vagy hogy egy utazót már kikérdezett.

15. **Szabályütközés.** Olyan szereplő vagy véletlen körülmény-kombináció, akire több szabály vonatkozik, és a rangsor szerint nincs vagy nem egyértelmű a szabályos döntés. Ide tartozik az is, ha egy szöveg (átirat, szabályzat, napló, Szentes doktor tanácsa) mást ír elő, mint az `expected_decision`. Minden körülmény-típust párosíts minden kézzel írt helyzettel (lejárt irat, nincs irat, körözés), és nézd meg, egyezik-e a rangsorral. Ha nem, a hibát a rangsorral együtt jelöld.
16. **Szabálysértés-arány.** A szabálysértés pontosan akkor keletkezik-e, amikor a döntési rangsor (`GameState.expected_decision`) szerint kell. Látja-e a játékos az átiratból, mi volt a hiba. Van-e olyan helyzet, ahol minden döntés szabálysértés, vagy egyik sem az.

**Nem bukfenc, ne javítsd:**
- a Hasonmások szándékos furcsasága. Ilyen Bárány Géza ismétlődő köszönése, Kerekes rossz éve vagy a postás „az anyák mindig ma írnak” mondata;
- az álomszerű, kétértelmű zárások, ha mindkét olvasat összefér a tényekkel.

Ha nem vagy biztos benne, szándékos-e a furcsaság, nézd meg, hogy az illető Hasonmás-e (`is_hasonmas`), és hogy a szöveg nyomként működik-e. Ha igen, hagyd.

**Források** (mindet olvasd el, mielőtt ítélsz):
- `data/characters.json`:
  - `greeting`, `greeting_hasonmas`, `questions` (és `if` ágai), `special` (`text`, `text_hasonmas`, `texts`);
  - `outcomes`, `documents.fields`/`note`, `repeat`, `requires`, `human: "depends:…"`, `twins`, `visit: false`.
- `data/nights.json`:
  - `telex`, `rules`, `thought`, `letter` (`if`, `text_if_replaced`);
  - `endings.*.pages`/`variants`/`echo`/`echo_in`;
  - `ending_fragments` (`if`, `endings`), `reviews`.
- `data/village.json`: `<döntés>` és `morning_<döntés>`, `complication`.
- `data/vida_naplo.json` (a `night`, `flag`), `data/intro.json`, `data/radio.json`, `data/complications.json`.
- `docs/LORE.md`, `docs/KARAKTEREK.md`.
- A kódban lévő narráció: `scripts/booth.gd` (`_say` hívások, `TWIN_VERB`, döntés-szövegek).
- Az összerakás logikája: `scripts/game_state.gd` (`morning_events`, `split_news`, `village_report`, `ending_pages`, `ending_fragments`, `echo_text`, `visitor_view`, `decide`, `compute_ending`).

**Módszer:**
1. **Tényleltár.** Készíts egy rövid táblát a kemény tényekről: szereplőnként név, születés, lakcím, foglalkozás, rokonság, halál vagy eltűnés dátuma, Hasonmás-e (feltételesen is). Ehhez jön a helyszínek és tárgyak listája, valamint az éjszakák dátuma és a hét napja. Minden tényhez írd oda, honnan vetted.
2. **Ágak felsorolása.** Szereplőnként és döntésenként (let_in, return, isolate) állítsd össze, mit lát a játékos:
   - a reggeli oldalt (`morning_events`);
   - a rádiót;
   - az átiratot;
   - a falusort;
   - az összes függő szöveget, vagyis a `requires`, a `depends`, a kérdések `if`-jei, a levelek, a töredékek és a változatok szövegét.

   Az ikreknél (`twins`) a két nővér döntésének mind a 9 párosítását nézd végig.
3. **Kereszt-ellenőrzés.** Minden ágat vess össze a tényleltárral, és a többi szereplő ugyanabban az ágban látható szövegeivel. Külön menj végig a 16 hibatípuson.
   - A kombinációk nagy része a teljes keresztszorzat nélkül is átnézhető. Elég azokat a döntéspárokat végignézni, ahol egy szöveg egy másik szereplő döntésére utal (a `requires`, `depends`, `if`, `variants` és `endings`-szűrő hivatkozásai).
   - A véletlen rétegeket legalább 20 seeddel futtasd le (`GameState.roll(seed)`), és nézd meg, melyik szereplő milyen körülményt kaphat.
4. **Befejezések.** Mind az öt befejezésnél (`hajnal`, `kicserelt_falu`, `kod`, `uj_ellenor`, `anya`) nézd meg:
   - az alapoldalakat és a változatokat;
   - az összes töredéket, amely bekerülhet (`endings`-szűrő);
   - minden lehetséges záró bekezdést (`echo_in`).

   Kérdés: összefér-e minden mondat a főhős helyével és a döntésekkel.
5. **Gépi segítség.** Ahol lehet, futtass egy rövid Python-szkriptet a JSON-okon, amely kilistázza az ágakat. Mintának lásd a `tests/screenshot.gd` „mornings” módját. Szemmel is olvasd el őket, de ne találgass.

**Kimenet.** Először csak egy táblázatot adj, javítás nélkül. Oszlopai:

| # | Típus (1–16) | Hol (fájl, mező, ág) | Az ellentmondás egy mondatban, mindkét forrás idézetével | Súly (biztos / valószínű / ízlés) | Javasolt javítás |

Utána csak a „biztos” és a „valószínű” sorokat javítsd, ezekkel a szabályokkal:
- **A legkisebb módosítás nyer.** Előbb a szöveget javítsd. Ha egy szöveg két ágban nem lehet igaz egyszerre, válassz ezek közül:
  - semleges megfogalmazás;
  - reggeli változat (`morning_<döntés>`);
  - befejezés-változat (`variants`);
  - töredékszűrő (`endings`, `echo_in`).

  Új mechanikát ne vezess be.
- **Nyomot ne rombolj.** A javított szöveg ugyanazt a játékmenet-információt hordozza: dátum, kézírás, „Andriskám”, lehelet, árnyék, UV. A `tests/smoke_test.gd`-ben ellenőrzött szövegrészletek maradjanak meg, vagy frissítsd velük együtt a tesztet.
- **A tükrök is változzanak.** Ha egy szöveg a `docs/KARAKTEREK.md`-ben vagy a `docs/LORE.md`-ben is szerepel, ott is javítsd.
- **Stílus:** a humanizer szabályai szerint. Ne legyen nem-X-hanem-Y kontraszt, egysoros csattanó, kötelező hármas, és a narrációban ne álljon gondolatjel. A párbeszéd-gondolatjel és az átirat formátuma marad.
- **Új tény csak akkor kerülhet be**, ha egy meglévő ellentmondást old fel, és nem ütközik a tényleltárral.
- **Ha a bukfencet kód okozza**, ott javítsd, ahol a szövegek összeállnak (`game_state.gd`), egyszer, a közös helyen. Ilyen eset, ha egy véletlen réteg felülír egy nyomot, vagy egy szűrő hiányzik. Ne szövegenként foltozd.
- **Visszaesés ellen:** minden „biztos” javításhoz, ami gépileg ellenőrizhető, kerüljön egy egysoros ellenőrzés a `tests/smoke_test.gd`-be. Ilyen például, hogy egy szöveg ne jelenjen meg egy adott ágban, vagy hogy egy mezőt ne írjon felül a sorsolás.
- **Nem javítható ellentmondás:** ha ehhez a történetet kellene megváltoztatni, ne javítsd. Tedd a nyitott listára, két lehetséges megoldással, és a döntést hagyd a szerzőre.

**Előzetes gyanú** (ellenőrizd elsőként; ezeket a prompt írója a kódban látta):
- A `visitor_view` a `hamis_engedely` körülménynél felülírja a `documents[0].note`-ot, a `note_override` pedig az utolsó irat megjegyzését. Ha az adott iraton szándékos nyom volt, az elveszhet. A körülmény sorsolható pl. Halász Mihályra is, akinek az irata nyomot hordoz.
- A `lejart` körülmény az irat évét 1977-re írja, de a szövegek (kérdések, próbák) ugyanarra az iratra hivatkozhatnak más dátummal.
- Az `iratok_elvesztek` körülmény után a karakter egyedi próbája vagy kérdése az iratára hivatkozhat (pl. Halász iratszárítása).
- A rádió különleges forgalmazásai (`specials`) éjszakától függetlenül hivatkoznak szereplőkre, például Dagira vagy a túlparti fényre.

**Ellenőrzés:**
- `godot --headless --path . res://tests/smoke_test.tscn` → „MINDEN RENDBEN”.
- A reggelek és a befejezések újrarenderelése: `tests/screenshot.gd` (`mornings`, `ending`), és a képek átnézése.
- A végén egy rövid lista arról, mi maradt nyitva, és miért.
