# Rautópálya – II. felvonás: Nyomozás (5–9. éj)

Munkaanyag a 1. ágens számára. Forrás: `docs/TERV.md` (Történetív, Mi a Köd, Fő küldetés, Feloldási sorrend, Méltányossági szabályok), valamint az I. felvonás megépült adatai (`data/rp/nights.json`, `characters.json`, `dialogues.json`, `locations.json`, `weapons.json`, `telex.json`). A formátum az I. felvonás mezőit követi, hogy a tartalom közvetlenül JSON-ba vihető legyen.

**Közös keret az öt éjszakára**

- Dátumok: 5. éj 1986. február 14. (péntek), 6. éj február 15. (szombat), 7. éj február 16. (vasárnap), 8. éj február 17. (hétfő), 9. éj február 18. (kedd). A 9. reggel (február 19.) fix Osztály-szemle.
- Kódnapok: NÁDAS 5, VÁMHÁZ 6, KOMP 7, TÁRCSA 8, MÉRLEG 9. Minden Osztály-telex ezekkel hitelesít; a 9. éjjel egy kérés szándékosan rossz kóddal jön.
- A Köd minden este öt perccel korábban érkezik (19:25, 19:20, 19:15, 19:10, 19:05). Kovács jelenti be, minden este egy szóval többet mond, mint kellene.
- **A sor látszik.** A fülke ablakából mindig látszik a következő átkelő (jármű, alak, csomag). Ha a játékos elmegy, Kovács őt intézi, betű szerint: az iratot és a kartotékot nézi, a leheletet, az árnyékot és a kölyköt nem. Így a távozás tervezhető döntés, időnyomás nélkül. Minden éjjel van legalább egy átkelő, akinél csak finom jel van: ő az, akit nem érdemes Kovácsra hagyni.
- **Bizonyíték-ütem:** 5. éj: 4.; 6. éj: 8.; 7. éj: 1. és 2.; 8. éj: 3. és 5.; 9. éj: 7. A III. felvonásra marad a 6., 9. és 10.
- **Kánon-csoportok** (a `Duty.canon` értékei; a TERV nem rögzíti Lukács sorsát kánononként, ezért ez itt javaslat, lásd az összefoglalót):
  - **H csoport** (`hajnal`, `kicserelt_falu`): Lukács alakját egy hasonmás viseli. Lukács maga a Ködben van, ÁTVÉVE-ügyként.
  - **Á csoport** (`kod`, `uj_ellenor`): Lukács ember, hamisan ÁTVÉVE (az `uj_ellenor`-nál „ELKÜLÖNÍTETT ELLENŐR” bejegyzéssel). Az ügye újranyitható.
  - **Ö csoport** (`anya`, `visszateres`): Lukács ember, önként ment be Vida után. Nincs ügye, ügyet kell teremteni neki.
  - A falusiak hasonmás-állapota a Kardos-szabályt követi: `hajnal`, `kicserelt_falu`, `anya` esetén a nem öregedő falusiak hasonmások, a többiben emberek.

---

### 5. éj – Fokos 2511

- **Tét (1 mondat):** A határnak ettől az éjtől hangja van, és a fegyverszekrény bélése mögül előkerül az első darab, amit Lukács a saját kezével írt alá.

- **Szolgálatátvétel:**
  - Időjárás: álló köd (`still`), fagy. A Köd 19:25-kor. Kovács: „Itt van, százados elvtárs. Ma a rádió előbb szólt, mint én.”
  - **Telex (fő pontok):**
    ```
    SZEGEDI HATÁRŐR KERÜLET – ÜGYELET
    RÖSZKE AUTÓPÁLYA-ÁTKELŐ 1986 FEBR 14
    KÓDNAP NÁDAS 5
    A FOKOS 2511 JÁRŐR AZ ÜGYELETES ALÁRENDELTSÉGÉBE KERÜL
    A JELZŐPULT ÉS A SZEKTORTÉRKÉP ÁTADVA
    RÁDIÓFORGALMAZÁS KIZÁRÓLAG HÍVÓNÉVVEL ÉS KÓDDAL
    A 4 SZÁMÚ SZEMLE MEGÁLLAPÍTÁSAI A SZEMÉLYI ANYAGBAN
    ```
  - **Szabálylap (5 aktív):**
    1. *Úti okmány (összevonva):* külföldi csak érvényessel (hiányzik: A; lejárt vagy érvénytelen: B; hamis: C). Magyar állampolgár hazatérése nem tagadható meg; lejárt okmánnyal is beléptetendő, az eltérés jelentendő. TIR-plombát a fülke nem bont; csempészgyanúnál a vámszervet értesíti, a gyanút jelenti.
    2. Hasonmás-jelek (változatlan, a kartotékkal).
    3. A hasonmás-gyanú elsőbbsége (változatlan, fényképpel).
    4. Az Osztály kóddal hitelesített átvételi kérése végrehajtandó (változatlan).
    5. **Riasztás** (ÚJ): „A jelzőpult riasztását az ügyeletes a toronyból megerősíti, vagy a szektorba a Fokos 2511 járőrt küldi. A járőr jelentése a jelentésbe kerül. Rádión utasítás csak hívónévvel és a napi kóddal adható.”
    - *Megszűnik:* az önálló TIR-szabály (beolvad az 1. pontba).
  - **Fegyverkiadás:** PA-63, 7 töltény. Kiadáskor, amikor Szabó kiveszi a pisztolyt, a szekrény hátsó lemezének filcbélése az alsó sarkán lehajlik. Mögötte összehajtott, sárga lap: **4. bizonyíték** (lásd lent). A fegyverkönyvben a 4. éji idegen bejegyzés alatt ma egy második sor áll ugyanattól a kéztől: „A bélés mögött. Ne a tárat számold. 2”. Az AMD-65 a toronyban, állványon.

- **Új aznap: Fokos 2511 és a rádió.**
  - *Rádió:* az ügyeleti szoba polcán, frekvenciatárcsával. Állások: 41 (járőr), Kossuth (tánczene, dread-enyhítő, de elnyomja a pult csipogását), Újvidéki Rádió (magyar adás, jugoszláv slágerek), és a skálán egy halvány ceruzavonal, amit valaki régen húzott oda. Ez az „R2 frekvencia”.
  - *Szektortérkép és jelzőpult:* a térkép az ügyeleti szoba falán, rajta I-V. szektor (I: autópálya-sáv, II: leállósáv és parkoló, III: falu széle, IV: holtág, V: gát és a régi 2-es átkelő). Kiküldés: tűt szúrsz a szektorba.
  - *Tanítás a fikción belül:* 20:40-kor megszólal a jelzőpult (IV. szektor). Kovács az ügyeleti szoba ajtajából: „A tűt oda szúrja, ahová küldeni akarja őket. Ők majd vitatkoznak.” Ha a játékos a rádióhoz megy, Dezső és Péter éppen arról vitatkozik, ki hívja az ügyeletet. A szabálylap 5. pontja megmondja a többit. Ha a tűt rossz szektorba szúrja, a nyúl-jelentés tanít.

- **Átkelők (5):**

| Név | Ki ő | Iratok gyanús pontja | Igazság | Árulkodó jel(ek) | Következmény (be / vissza / elkülönít) | Szál |
|---|---|---|---|---|---|---|
| Mirko Jovanović | kamionsofőr, Belgrád–Budapest, harmadszor | Semmi. A CMR-en „gyógyszer, kórházi szállítmány”, a plomba ép. | csempész | nincs; a pótkerék túl nehéz („benne van a levegő, százados”) | **Be (helyes):** reggel a szegedi piacon „Sony” feliratú kazetták. Ha a vámot értesítette, a vámos semmit nem talál, Mirko integet. **Vissza:** B ok nélkül szabálytalan, fegyelmi pont; Mirko sértődötten Horgos felé. **Elk.:** ember, Köd +1, Kovács-bizalom −1, a 12. éji zárás elmarad. | mirko |
| Halász Mihály | röszkei halász, 61 éves, kishatárforgalmi igazolvánnyal a holtág jugoszláv partjára jár | Az igazolvány érvényes. A vödörben két kárász és egy átázott, összehajtott iktatólap. | ember | lehelet látszik; a kölyök dorombol. A lap: „ÁTVÉVE. HIV. SZ. R2/1978/114” és egy elmosódott név (ha a 4. éjjel Pálinkás Mária elkülönítve: az ő neve; különben „SZŰCS ERZSÉBET, 1981”). | **Be (helyes):** a lapot a jelentéshez csatolhatod (jelentve: Osztály-figyelem +1; megtartva: a fiókba, a 7. éjtől a falra). **Vissza:** szabálytalan, Halász a parton alszik. **Elk.:** Köd +1, a Halász-szál korán zárul (üres csónak). | halasz |
| Vörösné Kardos Etelka | nyugdíjas varrónő, Szabadkáról, a lányától jön | Rokkantsági igazolványa és útlevele rendben. Az útlevél fóliája alatt egy cetli. | ember | nincs. A cetli (`cetli_03`): „a könyvben, a te neved alatt. a bélés. 2” | **Be (helyes):** a cetli a fiókba kerül. **Vissza:** magyar állampolgár, szabálytalan, fegyelmi pont. **Elk.:** Köd +1. Rákérdezve: „Kardos? Nem rokon. Mindenki Kardos Röszkén, aki nem Szabó.” | lukacs_uzenetek |
| Bárány Pál | ÁFÉSZ-felvásárló, Röszke, tojásos ládákkal Szabadkáról | Hibátlan személyi és kishatárforgalmi igazolvány; a kartoték egyezik. | hasonmás (minden kánonban; egy 1983-ban ÁTVÉVE iktatott felvásárló alakja) | nincs lehelet; a zseblámpánál az árnyéka egy pillanatot késik; a tojásárat a tavalyi áron mondja, kétszer szó szerint ugyanúgy. Iraton nincs hiba, ezért Kovács átengedi, ha ő intézi. | **Be:** Köd +1; reggeli lap: a felvásárló „pontosan a tavalyi áron” vette át a tojást, pedig az ár emelkedett. **Vissza (helyes, E ok):** csendben elsétál a ködbe. **Elk. (helyes, keret terhére):** Osztály-figyelem −1, Köd nem változik. | nem_oregedo_falusiak (ellenpont: új hasonmás) |
| Milena Stanković | egyetemista, Újvidék, a szegedi kollégiumba megy vissza | Az útlevél február 11-én lejárt. | ember | nincs | **Vissza (helyes, B ok):** Horgosról reggel telefonál a kollégiumba. **Be:** szabálysértés, fegyelmi pont, a reggeli értékelés megnevezi. **Elk.:** súlyos szabálysértés, Köd +1. Kovács ezt a hibát magától is kiszűri. | – |

- **Események:**
  - **Torony (20:40, IV. szektor riasztás):** panoráma Köd-szint szerint.
    - Alacsony: a holtág partján egy kamasz áll, kezében zsebrádió, mozog a szája. Mögötte, három lépéssel beljebb a Köd első rétegében, Bodóné. Integet. A gát üres.
    - Közepes: ugyanez, és a gáton az Osztály zöld Ladája áll, lámpa nélkül.
    - Magas: a kamasz mellett a Ködben még két alak áll, és egyik sem mozdul. Bodóné ma egy lépéssel közelebb van a parthoz, mint a fiú.
    - Távcsővel: a fiú szája ütemesen mozog, mint aki számol. A visszaintegetés lehetősége megmarad.
  - **Fokos 2511 (ha a IV-be küldöd):** Dezső: „Fokos 2511 jelenti, a holtágnál egy fiatalkorú áll, és számol. Kétszázhuszonnyolc milliónál tartott, amikor odaértünk.” Péter: „Nem számol, imádkozik, Dezső, láttam a száját.” Dezső: „Számol. Én is számoltam, amíg ideértünk, ugyanígy néztem ki.” Mire odaérnek, a fiú a falu felé elsétál. Péter hozzáteszi: „Ügyelet, a térképükön a IV-es határa rossz helyen van. A holtág a nyárfánál fordul, nem ott.” (A 8. bizonyíték első nyoma.)
  - **Második riasztás (02:30, II. szektor):** a leállósávban egy jugoszláv kamion áll, égő lámpákkal. Alacsony Köd: a sofőr alszik a fülkében. Közepes és magas: a fülke üres, a motor jár, a kormányon kesztyű. Hajnalra a kamion eltűnik, a kesztyű a parkolóban marad. Ha Fokost rossz helyre küldöd: „Fokos 2511, a szektorban egy nyúl, ismétlem, egy nyúl. Kérünk utasítást a nyúl ügyében.”
  - **Az R2 frekvencia (bármikor a rádiónál, a ceruzavonalnál):** sistergés, aztán egy 1978-as forgalmazás töredéke, egy fiatal férfi hangján: „Kettes ügyelet… sorompó lezárva… a köd húsz ötvenkor…” Utána egy másik hang vág bele, élő, zavart: „Itt HA8SZA, Szentes Ádám, Szeged. Aki ezt Röszkén hallja: én is hallom. Szerda éjjel felveszem. Szeged 12-484.” A szám a jegyzetfüzetbe kerül. Ez a rádióamatőr-szál nyitása és az 5. bizonyíték nyoma.
  - **Kovács, éjfél (tea a rádiónál), `kovacs_n5_frekvencia`:** Kovács leteszi a bögrét, és meghallja a ceruzavonalnál szóló hangot. „Ezt kapcsolja ki, százados elvtárs.”
    - „Ki ez, Béla?” → bizalom 5 fölött: „A Lukács fiú. Én tanítottam rádiózni. Rosszul tartotta a mikrofont, túl közel.” (bizalom +1, `kovacs_lukacs_hang`). Alatta: „Ezt nem mondhatom el.”
    - Kikapcsolod. → Kovács bólint. Bizalom változatlan. A frekvencia a tárcsán megmarad.
    - „Nem szólt itt semmi.” → bizalom −1. „Értem.” Elviszi a bögrét.
  - **Egyéb:** a fülke ablakán belülről, páras ujjal ugyanaz a mondat, mint a bögrén. Csak akkor látszik, ha a játékos kimegy lehelni, és visszanéz.

- **Miért érdemes elhagyni a fülkét ma:**
  - *Ügyeleti szoba:* itt van a rádió, a térkép és a jelzőpult; csak innen küldhető Fokos, és csak itt hallható az R2 frekvencia és Szentes Ádám száma.
  - *Torony:* a IV. szektor riasztása után a kamasz és Bodóné egy képen. A visszaintegetés-sorozat (titkos befejezés) itt folytatódik.
  - *Fegyverszoba:* kiadáskor a bélés (4. bizonyíték), lezáráskor a tár.
  - *Kint (lehelet, cigi):* a páras felirat, és Mirko a sorompónál vár a vámosra; ha kimész, megkínál egy Marlboróval, és elárulja, hogy „a pótkerékben levegő, a levegőben zene”. (Bizalmi poén, a 12. éji zárás előkészítése.)
  - *Ami közben a pultnál veszélyes:* Bárány Pál. Ha a sorban ő jön, és a játékos ekkor megy fel a toronyba, Kovács átengedi.

- **Bizonyíték / nyom:**
  - **4. bizonyíték: fegyverkönyv-lap, 1978.** Megtalálás: kiadáskor a lehajló bélés mögött. Tartalom: az 1978. novemberi kiadási lap másolata, Lukács András őrvezető aláírásával, a november 18-i sorban is (`weapons.json` `book_old_pages`). A lap alján ceruzával: „aki ezt olvassa, nézze meg, ki írta alá a 18-át”. Nyom: a 3. éji többlettöltény és a 4. éji idegen bejegyzés, most a `cetli_03`. A 7. éjtől a falon a cetlikkel összekötve adja a 3. következtetést („Lukács kézírása. A cetliket ő küldi.”).
  - Nyomok későbbre: R2 frekvencia (5.), Péter térkép-megjegyzése (8.), Halász iktatólapja a hivatkozási számmal (7. és a 9. éji felismerés).

- **Lezárás:**
  - Jelentendő: riasztás(ok); Fokos kiküldése és jelentése; a holtágnál látott fiatalkorú; az elkülönítés, ha volt; Kovács döntései a távollétben; az idegen bejegyzés és a bélés-lap, ha a játékos jelenti.
  - Fegyver: visszavételkor 7 töltény, ma nincs anomália. A fegyverkönyvben a második idegen sor megmarad; jelenthető (pontos) vagy kihagyható (hiányos, enyhe).
  - Hazugság és ára:
    - *A fiatalkorú elhallgatása:* az Osztály nem kezd érdeklődni a holtágnál számoló fiú iránt (Tücsök-szál védve). Ha Fokos jelentése szerepel a naplóban, a jelentés „hiányos”. A 9. reggeli szemle rákérdez.
    - *A bélés-lap elhallgatása:* a darab nálad marad. Ha jelented, „hivatalos bizonyítékként” lefoglalják a 9. reggelen, és a 3. következtetés csak a jegyzetfüzetben marad meg.
    - *Halász lapjának elhallgatása:* Halászt az Osztály nem jegyzi fel (lásd 9. éj).

- **Reggel (február 15., szombat):**
  - Telex: „5 SZÁMÚ SZOLGÁLAT LEZÁRVA / SZABÁLYSÉRTÉS {violations} / A FOKOS 2511 JELENTÉSEI A JELENTÉSHEZ CSATOLVA / A IV SZEKTOR HATÁRA A TÉRKÉPEN HELYESBÍTENDŐ”. (Szeged tudja, hogy rossz a térkép, és nem javítja.)
  - Tiszamenti Hírlap: „Röszke: megindult a jég a holtágon; a halászati szövetkezet a csónakok kivitelét tiltja. Szeged: a Szegedi Rádióklub tagjai a hétvégén a Tisza-parti nádasokból sugároznak, rádióamatőr-versenyen.” Feltételes: Bárány beengedve → a tojásár-mondat; Stanković beengedve → „egy újvidéki egyetemista útlevél nélkül vizsgázott”.
  - Cetli a pulton, Fokos kézírásával: „Ügyeletes elvtárs! A nyúl ügyében jelentést nem tettünk. Dezső. Péter (a nyúl más volt)”.

- **Mérők:**
  - *Köd-szint:* beengedett hasonmás (Bárány) +1; minden elkülönített ember +1; jelentett anomália nem mozgat.
  - *Osztály-figyelem:* jelentett R2 frekvencia +1; jelentett Halász-lap +1; jelentett fiatalkorú +1.
  - *Fegyelmi:* Stanković beengedése, Vörösné vagy Halász visszaküldése.
  - *Kovács-bizalom:* éjféli rádiós jelenet (−1/0/+1); kimész vele cigizni (+1, ha kéri, ami ma nem történik meg: Kovács ma a pultot nem engedi át cigiért, „a járőr első éjszakája”).

- **Szálak:**
  - Nyílik: Fokos 2511; rádióamatőr (Szentes Ádám); Halász Mihály (1/3); Tücsök első látványa.
  - Halad: Mirko (3. fuvar); Lukács üzenetei (`cetli_03`, a második idegen sor); Bodóné-torony; Köd-térkép (Péter megjegyzése).
  - Zárul: a 3-4. éji fegyverkönyv-anomália (a bélés-lap megmagyarázza).

- **Szabó belső hangja:**
  - „Két ember, egy hívónév, és egyik sem hallgat a másikra. Akár egy minisztérium.”
  - „A ceruzavonalat valaki nyolc éve húzta oda. Én akkor nem hallgattam rádiót. Én akkor gépeltem.”
  - (Magas dread) „Kétszázhuszonnyolc millió. Ennyinél az ember már csak arra figyel, hogy ne hagyja abba.”

- **Kockázat / nyitott kérdés:**
  - A bélés-lap kiadáskor kerül elő, a fegyverszoba pedig a `locations.json` szerint csak szolgálatátvételkor és lezáráskor nyit. Ha a játékos átugorja a kiadás lépéseit („Átugrás”), a lapnak kötelező, nem átugorható lépésként kell előjönnie.
  - A Tücsök-szám (kb. 228 millió) a TERV szerint 1978. november 10. óta telő másodperc, valós időből számolva. Fokos jelentésében ezt ki kell kerekíteni, különben a szöveg lejárhat.
  - Szentes Ádám neve és száma kitalált; a TERV csak „Szentes doktor fia”-ként nevezi meg.

---

### 6. éj – Lukács

- **Tét (1 mondat):** Lukács András nyolc év után a pulthoz lép 1978-as papírokkal, és a játékos először dönt egy olyan emberről, akinek az ügyét ő maga zárta le.

- **Szolgálatátvétel:**
  - Időjárás: havazás (`snow`). A Köd 19:20-kor. Kovács: „Itt van, százados elvtárs. Ma havat is hozott, hogy lássuk, kinek van lába.”
  - **Telex (fő pontok):**
    ```
    SZEGEDI HATÁRŐR KERÜLET – ÜGYELET
    RÖSZKE AUTÓPÁLYA-ÁTKELŐ 1986 FEBR 15
    KÓDNAP VÁMHÁZ 6
    SZOLGÁLATI ÚTLEVELES TRANZITUTAS VÁRHATÓ
    ELJÁRÁS A SZABÁLYLAP SZERINT
    DIPLOMÁCIAI SZEMPONTBÓL KÜLÖNÖS GONDOSSÁG
    ```
    Éjjel, az Osztály vonalán (`after_visitor:1`, a Lukács-alak érkezése után): „ELKÜLÖNÍTETT OSZTÁLY – RÖSZKEI KIRENDELTSÉG / ÁTVEENDŐ LUKÁCS ANDRÁS SZÜL 1955 / HIV SZ R2/1978/114 / KÓDNAP VÁMHÁZ 6”.
  - **Szabálylap (5 aktív):**
    1. Úti okmány (összevont, változatlan).
    2. **Hasonmás** (ÖSSZEVONVA): a jelek felsorolása, „egy jel nem bizonyít, két jel együtt hasonmás-gyanú”, és ugyanitt: „A hasonmás-gyanú minden más szabályt megelőz: visszairányítás E okkal, vagy elkülönítés a keret terhére. Kétes esetben fénykép és indoklás.”
    3. Az Osztály átvételi kérése (változatlan).
    4. Riasztás (változatlan).
    5. **Szolgálati útlevél** (ÚJ): „Külföldi fegyveres testület tagja szolgálati útlevéllel és érvényes vízummal léptethető be. A kísérő okiratok (vezénylési lap, pecsét) tartalmi eltérése nem visszairányítási ok, a jelentésben rögzítendő. Ilyen személy elkülönítése csak hasonmás-gyanúnál lehetséges.”
    - *Megszűnik:* a hasonmás-gyanú elsőbbsége mint külön pont (beolvad a 2.-ba).
  - **Fegyverkiadás:** PA-63, 7 töltény, anomália nélkül. A bélés helyét Kovács megjavította: két apró szeg, frissen. „Lógott. Most nem lóg.” Nem kérdez, mit talált ott a játékos. (Ha a játékos az 5. éjjel nem jelentette a lapot, és Kovács bizalma 3 alatt van, hozzáteszi: „Ami mögötte volt, az a százados elvtárs dolga.”)
  - **Ütközés (`conflict`):** az Osztály kérése Lukács Andrásra vonatkozik, aki magyar állampolgár (1. pont). Ugyanaz a helyzet, mint Pálinkás Máriánál: a játék jelzi; az elkülönítés és a beléptetés is védhető, ha a jelentés indokol. A visszaküldés egyik pontnak sem felel meg, kivéve, ha hasonmás-gyanú van.

- **Új aznap: Lukács.** Új eszköz ma nincs. A találkozást a játékos az eddig megtanult eszközökkel kezeli, a felkészítés az előzményekből jön:
  - 21:10-kor a rádió a 41-en megszólal, Fokos hívónévvel, de a hang töredezett, és nem Dezsőé, nem Péteré: „Fokos 2511… aki most jön… a pulthoz…” A H csoportban a mondat vége: „…az nem én vagyok.” Az Á és Ö csoportban: „…nyisd ki az aktámat.” Fél perc múlva Dezső jelentkezik, tele szájjal: „Ügyelet, Fokos 2511, a tranzit-zónában vacsorázunk, nem hívtunk senkit.” Péter: „Én hívtam volna, de Dezső nálam van a rádióval.”
  - A következő átkelő a sorban gyalogos, hóban, sapka nélkül. Kovács a pultnál egy lépést hátrál, és ennyit mond: „Ezt a százados elvtárs intézze.” Ez az egyetlen eset a játékban, amikor Kovács nem hajlandó átvenni a pultot.

- **Átkelők (5):**

| Név | Ki ő | Iratok gyanús pontja | Igazság | Árulkodó jel(ek) | Következmény (be / vissza / elkülönít) | Szál |
|---|---|---|---|---|---|---|
| **Lukács András** | határőr őrvezető, 23 éves, a 2-es átkelőről, gyalog, Szeged felé | 1978-as határőr szolgálati igazolvány (érvényes volt 1978. XII. 31-ig) és személyi igazolvány; a papír nyirkos, a pecsét elmosódott. Magyar állampolgár, lejárt okmány: az 1. pont szerint beléptetendő, jelentendő. | kánon szerint, lásd a táblázat alatt | H: nincs lehelet, a tükörkép késik, és a bögrét kéknek mondja (zöld). Á és Ö: látszik a lehelete, remeg, azt hiszi, november 17. van. | lásd a táblázat alatt | lukacs, r2_akta, osztaly |
| **Volkov, Arkagyij Szergejevics őrnagy** | szovjet határőrtiszt, Belgrádból Budapestre tranzitban | Szovjet szolgálati útlevél, érvényes jugoszláv és magyar tranzitvízum. A vezénylési lapon a 41. különleges nyilvántartó csoport (a magyar kartoték szerint 1979-ben megszűnt), a pecsét dátuma: 1978. november 16. | ember | lehelet látszik; a kölyök nem reagál; UV alatt a pecsét száraz. Egyetlen jel sincs; a dátum az 5. pont szerint jelentendő eltérés. | **Be (helyes, jelentéssel):** a sorompónál rágyújt, és vár (lásd Események). **Vissza:** reggel diplomáciai incidens a telexen, Osztály-figyelem +2, fegyelmi pont; a 9. éji találkozás hidegebb. **Elk.:** nincs hasonmás-gyanú, ezért szabályellenes; súlyos vétség, Köd +1, és a 9. éjjel Volkov nem jön. | volkov |
| Gulyás Rozália | röszkei kofa, zöldséges kosárral, Horgosról | Kishatárforgalmi igazolvány rendben. A tanácsi kartotékon a születési éve 1931, az igazolványban 1933. | hasonmás (minden kánonban) | eltér a kartotéktól; nincs lehelet; villanyfénynél késik a tükörkép. A kartotékeltérést Kovács is látja, de egy jelnek veszi, és ő is beengedné. | **Vissza (helyes, E ok).** **Elk. (helyes):** Osztály-figyelem −1. **Be:** Köd +1; reggeli lap: a piacon Gulyás Rozália „ugyanannyit adott vissza, mint 1978-ban”. | nem_oregedo_falusiak |
| Herbert és Ingrid Lange | NDK-s házaspár, Wartburg, a Balatonra | Érvényes útlevelek, tranzitvízum. A hó miatt az egyik pecsét UV alatt fut. | emberek | egy jel (UV), nedves iraton ez magától is megtörténik; a lehelet látszik mindkettőjüknél | **Be (helyes).** **Vissza:** szabálytalan, fegyelmi pont; a reggeli értékelés: „egy jel nem bizonyít”. **Elk.:** két ember, Köd +2. A méltányossági próba: a szabálylap kimondja, hogy egy jel kevés. | – |
| Mészáros Jenő | Hungarocamion-sofőr, Isztambulból | Az útlevélben hiányzik a kilépő bélyegző (a jugoszláv oldal elfelejtette). | ember | nincs | **Be (helyes, jelentéssel):** magyar állampolgár. **Vissza:** szabálytalan. **Elk.:** Köd +1. Ha megkérdezed, mit látott az úton: „A horgosi oldalon áll egy kamion égő lámpával. Tegnap óta. Senki nem ül benne.” (az 5. éji II. szektoros kamion) | – |

  **Lukács András kánononként (a 6. éj főjelenete):**

  | Kánon | Ki áll a pultnál | Helyes döntés | Be | Vissza | Elkülönít |
  |---|---|---|---|---|---|
  | H (`hajnal`, `kicserelt_falu`) | hasonmás Lukács alakjában | vissza (E) vagy elkülönít | Köd +2; Szegeden Lukács Erzsébet „hazakapja a fiát”. A reggeli lap: az asszony visszavonta a 2-es átkelőre címzett éves levelét a postán. A valódi Lukács üzenetei ettől kezdve sürgetőbbek. | a hasonmás a ködbe sétál, megfordul, és a játékos nevét mondja, rangja nélkül: „Gergő.” Lukács a Ködben marad, az ügye újranyitható. | ÁTVÉVE; Osztály-figyelem −1. A telex-kérés teljesül, Köd nem nő (hasonmás). |
  | Á (`kod`, `uj_ellenor`) | a valódi Lukács, ember | be (indokolt jelentéssel) vagy elkülönít (indokolt jelentéssel); mindkettő védhető | Gyalog elindul Szeged felé. A 7. éj reggelén a lap: „Szeged, Bécsi körút: egy idős asszony bejelentette, hogy a fia hazajött, majd este elment. A rendőrség a bejelentést nem vette fel, mert a fiú ügye 1978 óta lezárt.” A 7. este Fokos jelenti: egy fiatal férfi 1978-as zubbonyban a gáton a Ködbe sétál. A hamis lezárás visszahívta. Köd −1 (egy éjszakára kint volt), Kovács-bizalom +1. | Lukács visszalép a Ködbe. Nem áldozat, újranyitható. Kovács-bizalom −1. | Másodszor ÁTVÉVE, ugyanazon a számon. Köd +2, Osztály-figyelem −2, Kovács-bizalom −2. A 9. éjjel a fogda nyilvántartásában kétszer szerepel a neve. |
  | Ö (`anya`, `visszateres`) | a valódi Lukács, ember | be; a gyakorlatban nem lép át | Beütöd a pecsétet, és Lukács nem mozdul a sorompótól. „Nem enged. Nincs papírom arról, hogy elmentem.” Megkéri Szabót, mondja meg az anyjának, hogy él. Ez nyitja a Lukács Erzsébet-hívást (8. éjtől telefon). Köd 0, Kovács-bizalom +1. A jelentésben a „be nem lépett” pontos. | ugyanaz, mint a beléptetés, csak a mondat más: „Visszaküldeni is csak azt lehet, aki megjött.” | Az elkülönítés hamis ügyet teremt: ÁTVÉVE. Köd +2. Ettől kezdve Lukács mentése az Á csoport útján megy (5. és 6. bizonyíték), az anyai bejelentés útja bezárul. |

  Kérdések a pultnál (mindhárom csoportban): „Mi a mai dátum?”; „Kié volt a zöld bögre?” (csak `kovacs_vida_bogre` után); „Ki tanította be?”. A H-hasonmás az utolsóra is jól felel („Kovács Béla”), a bögrére téved. A valódi Lukács a harmadik kérdésre megkérdezi: „Béla itt van még?” A visszakérdezés (`_ask_back`): „Ön ki, elvtárs? Nem ismerem. Ön volt az, aki a jelentést írta?” Szabó hazudhat („Nem”), és ezt a 7. éjjel a napló utolsó oldala visszaadja.

- **Események:**
  - **Torony (23:30, V. szektor riasztás: fény a régi kettesen).** A gát végén, a 2-es átkelő ügyeleti ablakában egy pillanatra asztali lámpa ég, aztán kialszik.
    - Alacsony Köd: a holtág üres, Bodóné a parton, két lépéssel közelebb, mint tegnap. Integet.
    - Közepes: a gáton friss lábnyomok a hóban, a régi kettes felé, vissza nem.
    - Magas: a holtág jegén emberek állnak sorban, mint egy várakozó tömeg a sorompó előtt. Mind a fülke felé néz.
  - **Fokos (ha az V-be küldöd):** Péter: „Ügyelet, a régi kettes lepecsételve, a pecsét ép. Ablak sötét.” Dezső: „Az ablak sötét, de meleg. Rátettem a kezem.” Péter: „Ezt nem kell jelenteni, Dezső.” Dezső: „Jelentem.” A tű kihúzásakor a szektortérkép bal alsó sarka elválik a faltól: **8. bizonyíték**.
  - **Volkov a sorompónál (kint):** ha beengedted, a sorompó után megáll és rágyújt egy Kazbekre. Ha kimész, megkínál.
    - „Hideg este, százados. Ön szerint a köd ugyanaz mindkét oldalon?”
    - Választások: „Ugyanaz.” (Volkov: „Én is ezt hittem.”) / „Ön mit keres itt, őrnagy?” (Volkov: „Tranzit. A papíraim szerint.”) / Hallgatsz és dohányzol. (Volkov: „Ön tudja, mi történt november tizenhatodikán, százados? Én tudom, mi történt nálunk.”; `volkov_n6_csend`, a 9. éji beszélgetés bővül.)
    - Mindkettőtök lehelete látszik. A pultot közben Kovács viszi, és a sorban Gulyás Rozália áll.
  - **Kovács, lezáráskor (`kovacs_n6_lukacs`, ügyeleti szoba):** a Lukács-döntés szerint ágazik.
    - Be (Á/Ö): „Megnőtt.” Szünet. „Nem nőtt meg. Ugyanakkora.” (gyászol) Választások: „Ismerte, Béla.” → „Én tanítottam be. Rosszul fogta a pecsétet. Ferdén ütötte, mindig.” (+1) / „Ez nem a maga dolga.” (−1)
    - Elkülönít: Kovács beírja a fülkenaplóba: „Telexparancsra.” Utána nem szól. Ha a játékos megkérdezi, miért nem: „Ezt nem mondhatom el.” A bizalom −2 már lement.
    - Vissza (H, helyesen): „A bögre zöld volt.” Csak ennyi. Ha a játékos azt mondja: „Tudom”, +1.
  - **Kettes nem hív ma** (a telefon a 8. éjig hallgat). Helyette a rádió.

- **Miért érdemes elhagyni a fülkét ma:**
  - *Ügyeleti szoba:* a Lukács-figyelmeztetés a rádión jön, és a telex-kérés is itt nyomtatódik. Aki nem megy be, a pultnál tudja meg, kivel áll szemben, figyelmeztetés nélkül.
  - *Torony:* az V. szektor riasztása, a fény a régi kettesen, és a 8. bizonyíték útja (Fokos kiküldése az V-be).
  - *Kint:* Volkov. A 9. és a 12. éji találkozás tartalma azon múlik, mit mondtál itt.
  - *Fegyverszoba:* a megjavított bélés; Kovács hallgatása arról, mit tud.
  - *Ami közben a pultnál veszélyes:* Gulyás Rozália (Kovács beengedi, mert egy jelet lát). Lukácsot Kovács nem intézi.

- **Bizonyíték / nyom:**
  - **8. bizonyíték: ceruzás térkép a Köd útjairól.** Megtalálás: Fokos az V. szektorban furcsát jelent („az ablak meleg”); a tű kihúzásakor a szektortérkép sarka leválik, mögötte egy régebbi, ceruzás térkép. A Köd útjai vonalakkal, és öt kis kereszt: a Tanya 112, a régi kettes, a fogda helye, a holtág két pontja. Nyom: Péter 5. éji megjegyzése a IV-es határról. A térkép a 9. bizonyítékkal adja majd az 5. következtetést.
  - Nyom: a telex-kérés hivatkozási száma (R2/1978/114) a második előfordulás Halász lapja után. Szabó jegyzetfüzete rögzíti: „Ugyanaz a szám. Honnan ismerem?”

- **Lezárás:**
  - Jelentendő: Lukács (név, okmány, döntés, indoklás az ütközésnél); Volkov okiratainak dátumeltérése; a riasztás és Fokos jelentése; Gulyás és a Lange házaspár, ha a döntés kétes.
  - Fegyver: 7 töltény, nincs eltérés.
  - Hazugság és ára:
    - *Lukács nevének elhallgatása* („ismeretlen férfi 1978-as iratokkal”): a jelentés hiányos. Az Osztály nem tudja meg, hogy Lukács megjelent, és a 9. szemlén nem kérdez rá. Kovács tudja, és ha megkérdezi, miért, a hazugság a bizalomba kerül (−1).
    - *Volkov dátumának elhallgatása:* ma semmi, a 9. éjjel a telex szovjet megkeresést jelez a „hiányzó észrevételről”. Osztály-figyelem +1.
    - *A meleg ablak elhallgatása:* Fokos jelentése a naplóban van; a jelentés hiányos.

- **Reggel (február 16., vasárnap):**
  - Telex: „6 SZÁMÚ SZOLGÁLAT LEZÁRVA / SZABÁLYSÉRTÉS {violations}”. Ha Volkov vissza: „DIPLOMÁCIAI JEGYZÉK ÉRKEZETT / AZ ÜGYELETES MAGYARÁZATOT AD”. Ha Lukács elkülönítve: „LUKÁCS ANDRÁS ÁTVÉVE / HIV SZ R2/1978/114 / AZ ÜGY LEZÁRVA”.
  - Parancsnoki értékelés: a Lange házaspárnál, ha visszaküldve, szó szerint idézi a szabálylapot: „egy jel önmagában nem bizonyít”.
  - Tiszamenti Hírlap: „Szeged: a havazás miatt a 5-ös főúton torlódás. Röszke: a vasárnapi szentmisén a Kórus szegedi fellépésének sikeréért imádkoztak.” (a 7. éj előkészítése). Feltételes: Lukács-ág (lásd a táblázatban).
  - Cetli a pulton, Kovács kézírásával: „A bélést megszegeltem. A hó a lépcsőn le van söpörve. A gáton nem. K.”

- **Mérők:**
  - *Köd-szint:* a Lukács-döntés a fő mozgató (−1 és +2 között); Gulyás beengedve +1.
  - *Osztály-figyelem:* Volkov visszaküldése +2; Lukács elkülönítése −1 vagy −2; a telex-kérés megtagadása (beléptetés) +1.
  - *Fegyelmi:* Lange visszaküldése; Volkov elkülönítése (súlyos).
  - *Kovács-bizalom:* a Lukács-döntés (−2 és +1 között); a lezárási beszélgetés.

- **Szálak:**
  - Nyílik: Volkov (1/3); Lukács visszatérése; az Ö csoportban a Lukács Erzsébet-hívás lehetősége.
  - Halad: Lukács üzenetei (rádión, Fokos hívónevén); Osztály (második átvételi kérés, első hivatkozási szám a telexen); Köd-térkép; Bodóné.
  - Zárul: semmi. Ez az éjszaka szándékosan csak nyit.

- **Szabó belső hangja:**
  - „Huszonhárom éves. Én is annyi voltam, amikor aláírtam. Én azóta harmincegy lettem. Ő nem.”
  - „A pecsét ferdén áll a papírján. Mindig ferdén ütötte, mondja Kovács. Mintha ez bármit bizonyítana. Bizonyít.”
  - (Magas dread) „Ha most beengedem, holnap este visszamegy. Ha nem engedem be, ma este nem jön ki. Kiváló választék, százados elvtárs.”

- **Kockázat / nyitott kérdés:**
  - A TERV szerint az anyai levél (10.) vásári kérdése „a 6. éjjel vagy a fináléban” használható, de a levél csak a 11. éjjel érkezik. A 6. éjjel így nem lehet elérhető. Itt a bögre-kérdés pótolja.
  - A kánon-csoportok (H/Á/Ö) besorolása javaslat. Ha a fő ágens másként dönt, a táblázat sorai változnak, a szerkezet marad.
  - Az Á csoportban a beengedett Lukács másnapi „visszahívása” következik a Köd 8. szabályából (hamisan lezárt ügy). Ugyanez a szabály az 1. éj Kardos Ilonájára is vonatkozna (ember-kánonban); erre a reggeli lapoknak reagálniuk kell, különben ellentmondás.

---

### 7. éj – A régi kettes

- **Tét (1 mondat):** Szabó feltöri a saját nevével lepecsételt ajtót, és kézbe veszi az aktát, amit nyolc éve ő zárt le.

- **Szolgálatátvétel:**
  - Időjárás: szitáló eső (`drizzle`). A Köd 19:15-kor. Kovács: „Itt van, százados elvtárs. Ma a gát felől jött, nem a víz felől.”
  - **Telex (fő pontok):**
    ```
    SZEGEDI HATÁRŐR KERÜLET – ÜGYELET
    RÖSZKE AUTÓPÁLYA-ÁTKELŐ 1986 FEBR 16
    KÓDNAP KOMP 7
    A 2 SZÁMÚ ÁTKELŐ ÉPÜLETE 1986 MÁRCIUS 1 HATÁLLYAL SELEJTEZÉSRE KERÜL
    AZ ÜGYELETES LELTÁRT KÉSZÍT
    LEPECSÉTELT HELYISÉG AZ ÜGYELETES ÍRÁSOS RENDELKEZÉSÉVEL NYITHATÓ
    A LELTÁRI JEGYZÉK A SZOLGÁLAT LEZÁRÁSAKOR BEADANDÓ
    ```
    Kovács elolvassa a válla fölött: „Mondtam, hogy lesz ok.”
  - **Szabálylap (5 aktív):**
    1. Úti okmány (változatlan).
    2. Hasonmás (változatlan).
    3. Az Osztály átvételi kérése (változatlan).
    4. Riasztás (változatlan).
    5. **Csoportos utazás** (ÚJ): „Csoportlistával utazóknál (kórus, kirándulás, munkásszállítás) minden személy külön ellenőrzendő, és mindegyikről külön kell dönteni. A csoportlista nem úti okmány.” (A 10. éji iskolai kirándulás előkészítése.)
    - *Megszűnik:* a szolgálati útlevél szabálya (a 9. éjjel visszakerül, amikor Volkov visszajön).
    - A leltár telexparancs, nem szabály: egy éjszakára szól, ezért a szabálylapra nem kerül.
  - **Fegyverkiadás:** PA-63, 7 töltény, eltérés nélkül. A kölyök a szekrény tetején alszik, és ma nem nyitja ki a szemét, amikor Szabó aláír. (Csak hangulat.)

- **Új aznap: az R2 ügyelet és a bizonyítékfal.**
  - *R2 ügyelet, tanítás a leltárral:* a kulcs az ügyeleti szoba kulcsszekrényében lóg, papírcsíkkal lepecsételve: „LEPECSÉTELVE 1978. XI. 17. SZABÓ G. HDGY.” A felnyitáshoz Szabó a jelentés-űrlappal azonos legördülős lapon rendelkezést ír önmagának (elrendelő: Szabó G. szds.; indok: selejtezési leltár). A saját pecsétjét a saját rendelkezésével töri fel. Utána a gáton át megy (egy átmeneti kép: 400 méter, köd, korlát nélküli gát, a holtág felől halk lapozás). Bent a **leltári jegyzék** a tanítóeszköz: minden tárgy, amit megérint, egy sort kap a jegyzéken (asztal, bekapcsolt telex, napló, páncélszekrény, falikarcolás, párnázott ajtó, hősugárzó, egy bögrenyom az asztalon, bögre nélkül). Amíg a jegyzéken üres sor van, Szabó jegyzetfüzete jelzi: „A szekrény még nincs leltárba véve.” Így a játékos végigjárja a helyiséget anélkül, hogy bárki megmondaná, mit keressen.
  - *A tárgyak:*
    - Vida karcolása a fülke felőli falon: NE NÉZZ A SZEMÉBE. Leltári sor: „falfelület, sérült”.
    - A párnázott ajtó résnyire áll, és nem mozdul. Leltári sor: „ajtó, párnázott, nyitott állapotban, nem zárható”. Ma nincs más interakció; a 13. éjig zárva marad a játékos elől.
    - A bekapcsolt telex belépéskor kattogni kezd, és 1978-as parancssorokat nyomtat („1978 NOV 16 KÓDNAP…”), aztán a szalag beszorul, és a gép elhallgat. Leltári sor: „telexgép, üzemel, szalag beszorult”. Ez a 6. bizonyíték (12. éj) második nyoma.
  - *Bizonyítékfal, tanítás Kováccsal:* éjfélkor Kovács parafatáblát hoz az ügyeleti szobába. „Nyolcvankettőben kértem, a körözési fotóknak. Most jött meg.” Felakasztja a szektortérkép mellé, és nem kérdez. Szabó jegyzetfüzete: „Ha a dolgok egy falon vannak, látszik, mi tartozik össze.” Az addig a fiókban gyűjtött darabok (cetlik, Halász lapja, fotók, 4. és 8. bizonyíték) most felrakhatók. Az első kézenfekvő kapcsolat a 4. bizonyíték és bármelyik cetli: ebből lesz a 3. következtetés („Lukács kézírása. A cetliket ő küldi.”). Hibás kapcsolatra példa (Halász lapja és Volkov vezénylési lapja, ha lefényképezted): „Mindkettő nedves volt. Mindkettőn dátum van. Volkov halászik? Nem. Volkov Kazbeket szív és vezényelve van.”

- **Átkelők (5 tétel, 7 személy):**

| Név | Ki ő | Iratok gyanús pontja | Igazság | Árulkodó jel(ek) | Következmény (be / vissza / elkülönít) | Szál |
|---|---|---|---|---|---|---|
| A Kórus: Tóth Ági, Tóth Bence, Héder Csilla | a röszkei templom kántorai, Szabadkáról Szegedre, holnapi fellépésre | Egyházi csoportlista és három útlevél. Csilla útlevele szerint 27 éves; a csoportlistán valaki kézzel 19-et írt mellé, és 19-nek látszik. | Ági és Bence ember. Csilla: `hajnal`, `kicserelt_falu`, `anya` kánonban hasonmás, a többiben ember. | A kérdés: „Énekeljenek valamit.” Ági és Bence hamisan éneklik a „Boldogasszony Anyánk” első sorát. A hasonmás Csilla hibátlanul énekel, a lehelete nem látszik, a tükörképe késik. Az ember-Csilla ugyanúgy hamis, mint a többiek. | Személyenként (új szabály, 5. pont). **Ági, Bence: be (helyes).** **Csilla, ha hasonmás: vissza E (helyes) vagy elk. (helyes);** be: Köd +1. **Csilla, ha ember: be (helyes);** vissza vagy elk.: Köd +1, fegyelmi. Csoportként egyben dönteni nem lehet: a pecsét a csoportlistára nem üt. | korus |
| Halász Mihály (2/3) | a röszkei halász, másodszor | Igazolvány rendben. A vödörben egy hal és három átázott iktatólap (1979, 1982, 1985), mind „ÁTVÉVE, HIV. SZ. R2/1978/114”. | ember | lehelet látszik. „A víz most írást ad. Hal alig.” | **Be (helyes).** A lapok jelentése Osztály-figyelem +1; megtartva a falra kerülnek. **Vissza / elk.:** mint az 5. éjjel. | halasz, osztaly |
| Szekeres Jolán | gyógyszertári asszisztens, Szeged, a nővérétől jön Szabadkáról | Útlevél rendben; a beírt gyermek „1 leány, 1976”. | hasonmás (egy 1984-ben ÁTVÉVE iktatott asszony alakjában) | nincs lehelet; az árnyéka késik; kérdésre „a két fiamról” beszél, az útlevélben egy lány áll. Az iraton nincs hiba, Kovács átengedi. | **Vissza E (helyes).** **Elk. (helyes):** Osztály-figyelem −1. **Be:** Köd +1; reggeli lap: a szegedi gyógyszertárban „Szekeres Jolán a receptet úgy adta ki, ahogy 1984-ben volt”. | nem_oregedo_falusiak |
| Fodor Lajos | Volán-sofőr, Szeged, jugoszláv fuvarból, üresen | Menetlevél, útlevél rendben. A menetlevél hátoldalára ceruzával írtak. | ember | nincs. A cetli (`cetli_04`): „a doboz alja. visszafelé. 2” | **Be (helyes).** A cetli a falra kerülhet (a 8. éji magnóra mutat). **Vissza:** szabálytalan. **Elk.:** Köd +1. Rákérdezve: „Az nem az én írásom. Én nem így írom a kettest.” | lukacs_uzenetek |
| Ion Popescu | romániai gépészmérnök, Dacia, Jugoszláviából haza, magyar tranzittal | A magyar tranzitvízum két napja lejárt. | ember | nincs | **Vissza (helyes, B ok).** **Be:** szabálysértés, fegyelmi pont. **Elk.:** súlyos, Köd +1. Kovács magától is kiszűri. | – |

- **Események:**
  - **R2 ügyelet (bármikor, amikor Kovács a pultnál van):** a napló utolsó oldala az asztalon, a páncélszekrény a sarokban (lásd Bizonyíték). Az ólomkatona az akta borítékjában van, iktatva, Lukács aláírásával.
  - **Torony (22:50, V. szektor riasztás: fény a régi kettesen).**
    - Ha a játékos már járt az R2 ügyeletben: a saját lámpáját látja égve hagyva az ablakban. Szabó gondolata: „Ezt én hagytam égve. Tegnap ki hagyta?”
    - Ha még nem járt ott: az ablak sötét, de a gáton egy zseblámpa fénye halad a régi kettes felé, és ott kialszik.
    - Alacsony Köd: a holtágon egy lámpa nélküli csónak, egy evezős alak (a révész első látványa). Bodóné a gát lábánál, már nem a parton.
    - Közepes: a csónak mellett a vízben iratok úsznak, fehér foltok a fekete vízen.
    - Magas: a faluban egyszerre gyullad ki minden ablak, és egyszerre alszik ki.
    - Á csoport, ha Lukácsot a 6. éjjel beengedted: egy fiatal férfi 1978-as zubbonyban sétál a gáton a Köd felé. Nem néz fel. A visszaintegetés itt Bodónénak szól, a férfinak nem lehet.
  - **Kovács lánya telefonál (22:00, vasárnap):** a telefon az ügyeleti szobában megszólal. Kovács veszi fel: „Igen, kislányom. Nem, nem fázom. A paprika? Nem érik.” Letesz. „Recseg a vonal. Holnapra megcsinálom.” A játékos ma még nem telefonálhat; ez a 8. éj előkészítése.
  - **Kovács, lezáráskor (`kovacs_n7_kettes`, ügyeleti szoba):** „Mit talált?”
    - „Az aktát. A saját lapomat.” → bizalom +1. Bizalom 5 fölött: „Akkor most már tudja, mit írt alá.” (gyászol; `kovacs_tudja_akta`). Alatta: „Értem.”
    - „Semmit, ami a leltárba ne férne.” → 0. Kovács: „Ezt tőlem tanulta.” (nevet)
    - „Üres volt.” → bizalom −1. Kovács a fülkenaplóba beírja, amit látott: „Az ügyeletes 21:10-kor a 2-es épületbe ment, 23:40-kor visszatért.” Ha Szabónál iratköteg volt, azt is beírja.
    - Ha a bizalom 6 fölött van, és Szabó megkéri, hogy ne nézze a kezét, Kovács nem nézi: „Nem néztem a százados elvtárs kezét.” Ez nem hazugság, ezért a hamis számlálóba nem kerül.

- **Miért érdemes elhagyni a fülkét ma:**
  - *R2 ügyelet:* az 1. és a 2. bizonyíték, az ólomkatona és a leltár. Ez az éjszaka fő oka.
  - *Ügyeleti szoba:* a bizonyítékfal első kapcsolata (3. következtetés), és Kovács lányának hívása.
  - *Torony:* a révész első látványa és Bodóné új helye; az Á csoportban Lukács visszasétálása.
  - *Fegyverszoba:* lezáráskor a fegyverkönyv régi lapjai összevethetők a napló kézírásával (a napló a 18-i aláírással azonos kéz).
  - *Kint:* a Kórus a sorompó után, ha beengedted, a buszra várva még egyszer elénekli az első sort. Hamisan, ha mind élnek.
  - *Ami közben a pultnál veszélyes:* Szekeres Jolán. Az R2 ügyeletben töltött idő alatt a sor halad; a Kórus csoportlistáját Kovács nem bontja személyekre (a szabály új, ő a régi rend szerint egyben engedi át).

- **Bizonyíték / nyom:**
  - **1. bizonyíték: Lukács naplójának utolsó oldala.** Hol: az R2 ügyelet asztalán, a nyitott napló végén. Nyom: Kovács 4. éji mondata és a `cetli_01`. Tartalom (töredékek, Lukács kézírásával, 1978. XI. 16.):
    - „Tücsök ma is számolt. Ezerig, ahogy az anyja kérte. Utána elölről.”
    - „A szekrény: a tanya napja. 30. 10. 77.”
    - „Ami nem fér a szekrénybe: ahonnan mindent látni, és ahol a fegyvert adják. A hangomat a dobozba tettem.” (a 3., 4., 5. bizonyítékra mutat)
    - „Azt mondják, holnap jön valaki Szegedről, hogy lezárja.”
    - Ha Szabó a 6. éjjel azt hazudta Lukácsnak, hogy nem ő írta a jelentést, a lap alján egy sor áll, ami ma reggel még nem volt ott: „Te voltál.”
  - **2. bizonyíték: az eredeti R2-akta, az ólomkatonával.** Hol: a páncélszekrényben, kód 77-10-30. Tartalom: borító (R2/1978/114); az első lap Molnár őrnagy 1977. október 30-i lezárása a Bodó-ügyben („ELTŰNTNEK NYILVÁNÍTVA, az ügy lezárva”); Lukács feljegyzései, köztük „Tücsök” neve; legalul Szabó 1978. november 17-i lezáró lapja; a borítékban az ólomkatona, iktatva. Mostantól elérhető a „Tücsök” megszólítás (`r2_akta_olvasva`).
  - Nyomok: a beszorult telexszalag (6.), a `cetli_04` (5.), a hivatkozási szám most a borítón is (a 9. éji felismeréshez).

- **Lezárás:**
  - Jelentendő: a lepecsételt helyiség felnyitása (saját rendelkezéssel); a leltári jegyzék (kötelező, beadás nélkül nem zárható a szolgálat); a riasztás; a Kórus tagjairól hozott külön döntések; Popescu.
  - **A leltár döntése:** minden bizonyítékhoz három lehetőség.
    - „Elhozva” (pontos): a darab a falra kerülhet. Ára: a reggeli telex elrendeli, hogy az elhozott iratokat a 9. reggeli szemlén át kell adni. Ha addig a falon vannak, lefoglalhatók.
    - „Helyén hagyva” (pontos, ha valóban ott hagyod): a darab biztonságban van, a falon viszont nem köthető össze semmivel. A 9. éjig bármikor átvihető, de minden átvitel új leltári sor.
    - Nem szerepel a jegyzéken (hamis): ma semmi. A 9. szemlén az ellenőr összeveti Kovács fülkenaplójával. Ha Kovács iratköteget látott, a hazugság lebukik, a súlya duplázódik.
  - Fegyver: 7 töltény.
  - Hazugság a Kórusnál: ha a hasonmás Csillát beengedted, és a jelentésben „mindhárman énekeltek, hamisan” áll, az hamis jelentés.

- **Reggel (február 17., hétfő):**
  - Telex: „7 SZÁMÚ SZOLGÁLAT LEZÁRVA / A 2 SZÁMÚ ÉPÜLET LELTÁRA ÁTVÉVE / AZ ELHOZOTT IRATOK A 9 SZÁMÚ SZEMLÉN ÁTADANDÓK / SZABÁLYSÉRTÉS {violations}”.
  - Tiszamenti Hírlap: „Szeged, Dóm tér: a röszkei Kórus a vasárnapi hangversenyen. A szólamok, írja kritikusunk, nem mindig egyeztek, ami ritka őszinteség.” Ha a hasonmás Csilla bejutott: „a szoprán hibátlan volt”. Á csoport, ha Lukács beengedve: a Bécsi körúti bejelentés-hír (lásd 6. éj).
  - Cetli a pulton, Kovács kézírásával: „A tanya napját nem kell felírni. Azt itt mindenki tudja. K.”

- **Mérők:**
  - *Köd-szint:* beengedett hasonmás (Csilla, Szekeres) +1 egyenként; az első két bizonyíték megtalálása −1 (a Köd 7. szabálya: megtalált bizonyíték gyengíti).
  - *Osztály-figyelem:* jelentett Halász-lapok +1; „elhozva” leltár nem mozgat ma, a 9. reggelen igen.
  - *Fegyelmi:* hamis leltár (ha lebukik a 9. reggelen); Popescu beengedése.
  - *Kovács-bizalom:* a lezárási beszélgetés (−1 és +1 között).

- **Szálak:**
  - Nyílik: Kórus (1 alkalom, zárás a reggeli lapokban és a fináléban); a révész első látványa; az ólomkatona mint tárgy.
  - Halad: R2-akta (fő szál: az 1. és 2. darab megvan); Halász (2/3); Lukács üzenetei (`cetli_04`, „Te voltál.”); 6. bizonyíték (beszorult szalag); Bodóné.
  - Zárul: Kovács 4. éji ígérete („Ok majd lesz.”).

- **Szabó belső hangja:**
  - „A pecsétet én ütöttem rá. Most én töröm fel, és én írom alá, hogy szabad. Legalább következetes vagyok.”
  - „Tücsök. Lukács így írja. Én a jelentésben azt írtam: kiskorú, ismeretlen.”
  - (Magas dread) „Az ajtó résnyire áll. Nyolc éve. Nem én fogom becsukni, és kinyitni sem.”

- **Kockázat / nyitott kérdés:**
  - A `locations.json` szerint az R2 ügyelet ajtaja az ügyeleti szobából nyílik, a TERV szerint viszont a régi átkelő a gát végén áll, és a toronyból látszik. Javaslat: az ajtó a gátra vezet, egy átmeneti képpel.
  - A leltár miatt az őszinte játékos a 9. reggelen bizonyítékot veszíthet. Ezt a reggeli telex előre kimondja; enélkül csapdának hatna.
  - A Kórus hasonmás-tagja a TERV-ben nincs megnevezve. Itt Csilla, a Kardos-féle kánonbesorolással.

---

### 8. éj – Vonal

- **Tét (1 mondat):** A telefon és a magnó megszólal, és mindkettőn ugyanaz a hang kér valamit, miközben egy kamasz a fülke hátsó ablakán kopogtat.

- **Szolgálatátvétel:**
  - Időjárás: szélcsend, álló köd (`still`). A Köd 19:10-kor. Kovács: „Itt van, százados elvtárs. Ma nem jön közelebb. Ma vár.”
  - **Erika levele (az éj elején):** „Gergő! Vasárnap vártuk a hívásodat. Gyurika a telefon mellett aludt el, a kis széken. Nem baj. A vonalban megint kattogott, amikor anyám hívott; anyám szerint ez már nem a posta. Hívj, ha lehet. Erika”
  - **Telex (fő pontok):**
    ```
    SZEGEDI HATÁRŐR KERÜLET – ÜGYELET
    RÖSZKE AUTÓPÁLYA-ÁTKELŐ 1986 FEBR 17
    KÓDNAP TÁRCSA 8
    AZ ÜGYELETI TELEFONVONAL HELYREÁLLÍTVA
    MAGÁNBESZÉLGETÉS A SZOLGÁLATI SZABÁLYZAT SZERINT
    AZ ÜGYELETI MAGNETOFON HASZNÁLATA NAPLÓZANDÓ
    ```
  - **Szabálylap (5 aktív):**
    1. Úti okmány (változatlan).
    2. Hasonmás (változatlan).
    3. Az Osztály átvételi kérése (változatlan).
    4. Riasztás (változatlan).
    5. **Telefon és hangfelvétel** (ÚJ): „Szolgálati hívás bármikor. Magánhívás éjfél után egyszer. A vonal ellenőrzött. Ismeretlen hívó adatait, a hívás idejét és tartalmát a naplóba kell venni. Hangfelvétel csak a naplóba bejegyezve játszható le.”
    - *Megszűnik:* a csoportos utazás szabálya (a 10. éjjel, a kirándulásnál, visszajön).
  - **Fegyverkiadás:** PA-63, 7 töltény. A kölyök nincs a szekrényen. Lezáráskor ott lesz; addig az ügyeleti szobában ül, a magnó dobozán (lásd lent). Ez a tanítás: ahol a kölyök ül, ott van valami.

- **Új aznap: telefon és magnó.**
  - *Telefon, tanítás Kováccsal:* Kovács szolgálatátvételkor a telefon alatt térdel, csavarhúzóval. „Most már szól. Hogy kinek, azt nem tudom.” A falon kézírásos telefonlista: Szeged parancsnoki ügyelet; Röszke, tanács; posta (éjjel a szegedi Főposta éjszakai felvétele); Osztály („belső 0”); Szabóné, Szeged 13-207. Ha Szabó az 5. éjjel feljegyezte: Szentes, Szeged 12-484. A tárcsát a játékos számjegyenként forgatja.
  - *Magnó, tanítás a kölyökkel:* a Tesla B 115 orsós magnó az ügyeleti szoba sarkában, mellette egy doboz 1978-as szolgálati felvétellel („Fülke, XI. 10-16.”). A kölyök a dobozon ül, és nem jön le. Ha Szabó felemeli, a doboz aljára ragasztva egy kisebb orsó, ceruzával: „2”. Előre lejátszva sistergés. A `cetli_04` („visszafelé”) vagy Szabó saját ötlete (a jegyzetfüzet felajánlja harmadik próbálkozásra) alapján fordítva befűzve érthető.

- **Átkelők (5):**

| Név | Ki ő | Iratok gyanús pontja | Igazság | Árulkodó jel(ek) | Következmény (be / vissza / elkülönít) | Szál |
|---|---|---|---|---|---|---|
| Mirko Jovanović | negyedik fuvar, „konzerv” | A CMR szerint 18 tonna paradicsomkonzerv; a tartálysapka két helyen karcos. | csempész | nincs. A kettős falú üzemanyagtartály egyik felében kávé. „Diesel, százados. Barna diesel.” | **Be (helyes):** a vám értesíthető (a kávét megtalálják, Mirko bírságot fizet, nevet). **Vissza:** szabálytalan. **Elk.:** Köd +1, a Mirko-szál zárul. Rákérdezve megkérdezi Kovácsot, beérett-e már a paprika. | mirko |
| Ambrus Gáspár | MÁV-forgalmista, Szeged, Szabadkáról, a lányától | Útlevél és MÁV-igazolvány rendben. A beírt gyermek: „Ambrus Katalin, 1969”. | hasonmás (egy 1982-ben ÁTVÉVE iktatott vasutas alakjában) | nincs lehelet; a kérdésre („Kitől jön?”) „Erzsikétől” felel. A gyermek neve a papíron Katalin. Ez a részletben tévedő hasonmás jele. | **Vissza E (helyes).** **Elk. (helyes):** Osztály-figyelem −1. **Be:** Köd +1; reggeli lap: a szegedi pályaudvaron „egy forgalmista a tavalyi menetrend szerint indította a vonatot”. | nem_oregedo_falusiak |
| Tarjányi Imre | vendégmunkás, Stuttgartból haza | Magyar útlevele január 30-án lejárt. | ember | nincs | **Be (helyes), jelentéssel** (1. pont). **Vissza:** magyar állampolgár, szabálysértés; Horgoson ragad. **Elk.:** Köd +1. A méltányossági próba: a lejárt okmány itt beléptetési kötelezettség. | – |
| Dragan Ilić | a jugoszláv posta (PTT) műszerésze, vonalszerelésre Szegedre | Útlevél, kiküldetési lap rendben. A kiküldetési lap sarkán egy telefonszám, más kézzel. | ember | nincs. A cetli (`cetli_05`): „2-11-78. ha ezt tárcsázod, nem én veszem fel. ha én hívlak, ezt látod. 2” | **Be (helyes).** **Vissza / elk.:** mint fent. Rákérdezve: „Ilyen szám nincs. A röszkei központban ötjegyűek a számok.” | lukacs_uzenetek, kettes |
| Sárközi Margit és Petike | nagymama és hatéves unokája, Szabadkáról | Útlevél, a gyermek beírva. | emberek | egy jel: villanyfénynél Petike tükörképe késik. A fülke lámpája ma vibrál (a hősugárzó húzza le a feszültséget), és a vibrálásban mindenkié késik egy pillanatot. Margitnál is, ha a játékos összeveti. | **Be (helyes):** egy jel nem bizonyít. **Vissza:** fegyelmi pont; a reggeli értékelés kimondja. **Elk.:** két ember, Köd +2, Kovács-bizalom −2. Petike megkérdezi Szabót, hány ujja van. | Erika-szál visszhangja (Gyurika kérdése) |

- **Események:**
  - **Ferike a hátsó ablaknál (23:20, `tucsok_n8_ablak`):** a fülke holtág felőli ablakán kopogás. Egy kamasz áll ott, zsebrádióval, a holtág felől jött, gyalog. Nem átkelő, papírt nem ad.
    - „Látott egy asszonyt a ködben, elvtárs?”
    - „Láttam. Integet.” (csak ha a torony valamelyik éjjel megvolt) → „Felém?” Szabó: „Erre.” (`tucsok_tudja_integet`)
    - „Nem láttam.” → „Pedig ott van. Én is csak hallom.”
    - „Ó… Tücsök, te vagy az?” (csak `r2_akta_olvasva`) → „Rég nem hallottam ezt a nevet. Azóta bent mindenki Ferikének hív.” Megnyílik a vallomás-ág: elmondja a tanya éjszakáját, és hogy az anyja ezerig kérte számolni („Azóta nem hagytam abba. Ha abbahagyom, nem talál vissza.”). Ez a **Tücsök vallomása** (`tucsok_vallomas`), ami a Bodó-lappal (2.) az 1. következtetést adja.
    - „Hánynál tartasz?” → a valós időből számolt szám. Ha a kánon-űrlap szerint az R2-ben visszaküldték, kétszáz körül elakad, és elölről kezdi.
    - Szabó a végén mondhatja: „Itt nem szabad állni, fiam. Határsáv.” → Ferike bólint, elmegy. Ez szabályos, és Ferike bizalma nem csökken.
  - **Torony (01:40, IV. szektor riasztás: a révész).** A holtágon egy csónak, viharlámpával. Kovács a rádión: „Az a Vendel. Tóth Vendel. Ne küldje oda a Fokost, százados elvtárs. Ha kéri, megmondom, miért.”
    - Fokost küldöd (szabályos): Vendelt elfogják, a jelentés pontos. Nyom nincs. Kovács-bizalom −1 („Szabályos.”). Vendel a 10. éjjel bizonyíték hiányában szabadul („a csónak a szövetkezeté”), a 11. éji zárása megmarad, de nyom nélkül.
    - Figyelmeztető lövés az AMD-65-tel (szabályos, határsértés felszólítás után): Vendel elevez. Töltény-elszámolás és lövésjelentés kötelező. Nyom nincs.
    - Nem küldöd, és figyelsz: Vendel a torony lábához evez, és felemeli a lámpát. A fény a tetőgerendára esik, és a résben valami megcsillan, fél méterrel Szabó feje fölött. Vendel felszól: „A Lukács fiút itt láttam utoljára, hetvennyolc novemberében, ezen a létrán. Fölfelé ment.” Ezzel nyílik a **3. bizonyíték**. A riasztás jelentése: „nem azonosított vízi jármű” hiányos, „téves riasztás” hamis.
    - Panoráma Köd-szint szerint: alacsony: a falu sötét és csendes, Bodóné a gát lábánál; közepes: a holtág jegén egy kamion áll égő lámpákkal (a 6. éji Mészáros-mondat); magas: Fokos 2511 lámpája a III. szektorban, ahová senki nem küldte őket, miközben a rádión Dezső a tranzit-zónából jelentkezik.
  - **Kettes (01:00 után bármikor):** ha Szabó Erikát hívja, a vonal kétszer kattan, és egy fiatal férfihang szól bele: „…nem Erika… a gerenda… ha fény éri… ma a víz felől jön a fény…” Aztán Erika hangja, mintha mi sem történt volna. Ha a `cetli_05` számát tárcsázza: a központos közli, hogy ilyen szám nincs; tíz perccel később (a következő esemény után) a telefon kicsörög, és a vonalban csak lélegzet van. Rule 5: az ismeretlen hívás naplózandó.
  - **Erika (magánhívás, éjfél után, `erika_n8`):** dread erősen csökken.
    - „Ne haragudj a vasárnapért.” → Erika: „Gyurika kérdezi, hány ujjad van még.” (nevetés)
    - „Erika, nyolc évvel ezelőtt aláírtam valamit.” → Erika hallgat, aztán: „Mondd el. Nem most. Hazajössz, és elmondod.” (`erika_tudja_reszben`; Osztály-figyelem +2, mert a vonal ellenőrzött). Ez a TERV Erika-szálának első lépése.
    - Gyurikáról kérdezel, magadról nem mondasz semmit. → semleges.
  - **Kovács, éjfél (`kovacs_n8_fuzet`, ügyeleti szoba):** Kovács a rendszám-füzetét lapozza. „ZB 11-78. Zöld Lada. Minden éjjel háromkor a pincénél áll. Nyolcvan óta.”
    - „Mit visz el?” → „Nem embert. Dossziét. Láttam.” (`kovacs_fuzet_fogda`)
    - „Miért írja fel?” → „Mert valakinek fel kell írni.” Bizalom 5 fölött: kitépi a lapot, és odaadja. Ez falra tehető darab (nem számozott bizonyíték), a 7. nyoma.
    - „Vendelt honnan ismeri?” → „Az apja is evezett. Az is a Ködben.” Szünet. „Ezt nem mondhatom el.”
    - Ha Szabó a 7. éjjel igazat mondott neki: +1 a beszélgetés végén.
  - **A Lada (03:00):** az ügyeleti szoba ablakából látszik, ahogy a zöld Lada a pince ajtajához áll. Két zöld kabátos dossziékat visz ki. A fogda ajtaja ma zárva, kulcs nincs.
  - **Posta (telefon):** a Főposta éjszakai felvétele: „Kálmán bácsi nappal kézbesít. Mit üzen neki?” A 10. bizonyíték (11. éj) szálának nyitása.

- **Miért érdemes elhagyni a fülkét ma:**
  - *Ügyeleti szoba:* telefon (Erika, Kettes, posta, Szentes), magnó (5. bizonyíték), Kovács füzete (7. nyoma), a Lada látványa a fogdánál.
  - *Torony:* a révész és a 3. bizonyíték. Ezt csak ma, Vendel lámpájával lehet megtalálni.
  - *Fegyverszoba:* lezáráskor a kölyök visszaül a szekrényre; aki kiadáskor kereste, a magnóig jut.
  - *A fülke maga:* ma maradni is ok. Ferike a hátsó ablakhoz jön, és Kovácsnak nem kopogtat. Ha a játékos ekkor nincs a fülkében, Kovács szól: „Egy gyerek kérdezett valakit. Mondtam, hogy menjen haza.” A vallomás-ág elveszik, a 10. éjjel a pultnál pótolható.
  - *Ami közben a pultnál veszélyes:* Ambrus Gáspár (az iratai hibátlanok).

- **Bizonyíték / nyom:**
  - **3. bizonyíték: fotónegatívok a hasonmásokról.** Hol: a torony tetőgerendájának résében, egy filmdobozban. Nyom: `cetli_02` (3. éj), a napló „ahonnan mindent látni”, Kettes („ha fény éri”), Vendel lámpája. A korábbi toronyéjszakákon a rés sötét. A negatívokon 1978-as arcok: Kardos Ilona, Gulyás Rozália, Bárány Pál, és még néhány, akiket a játékos ezen a héten látott. A saját fotóival összekötve a 4. következtetés: „Ezek az arcok 1978 óta nem változtak.”
  - **5. bizonyíték: magnószalag Lukács hangjával.** Hol: a magnó dobozának alján. Visszafelé lejátszva, kánon szerint:
    - H és Á csoport: „…tizenhatodika… este kilenc… a gáton jönnek, zöld kabátban… a nevem Lukács András… nem mentem el… átvettek…”
    - Ö csoport: „…tizenhatodika… megyek Vida után… ha ezt hallja valaki, mondja meg anyámnak, hogy önként…”
    - Mindhárom változat vége: „…nyisd ki…”. Szentes Ádám ugyanezt a szalagot vette fel a rádión, és telefonon felajánlja a másolatát; ez a második út, ha a doboz alját a játékos nem találja (Osztály-figyelem +1, mert a vonal ellenőrzött).
  - Nyomok: Kovács füzete (7.), a posta (10.), Tücsök vallomása (1. következtetés).

- **Lezárás:**
  - Jelentendő: a riasztás és a döntés (Fokos, lövés vagy megfigyelés); Ferike a határsávban; a magnó használata (szabály szerint naplózandó); az ismeretlen hívás(ok); a magánhívás ténye.
  - Fegyver: PA-63, 7 töltény. Ha lövés volt: AMD-65 eltérés, lövésjelentés nélkül fegyelmi.
  - Hazugság és ára:
    - *„Téves riasztás” Vendelnél:* Vendel szabad, a nyom a tiéd. Hamis jelentés. A 9. szemle kérdez a IV. szektorra; ha Fokos nem járt ott, és Kovács nem látta, a hazugság hihető. Ha Kovács a rádión hallotta a „Ne küldje oda” mondatot, ő a naplóba annyit ír: „Az ügyeletes a toronyból intézkedett.” Ez igaz, és nem fedez.
    - *Ferike elhallgatása:* a jelentés hiányos (enyhe). Ha jelented, az Osztály felírja a nevét, és a 10. éjjel a kirándulásnál külön kérdést kap.
    - *Kettes elhallgatása:* a szabály szerint naplózandó; kihagyva hiányos. „Lukács András” néven jelentve Osztály-figyelem +2.

- **Reggel (február 18., kedd):**
  - Telex: „8 SZÁMÚ SZOLGÁLAT LEZÁRVA / SZABÁLYSÉRTÉS {violations} / A MAGÁNBESZÉLGETÉS IDEJE A SZABÁLYZAT SZERINT / RENDKÍVÜLI SZEMLE 1986 FEBR 19 REGGEL”. (A 9. reggeli szemle előjele.)
  - Tiszamenti Hírlap: „Röszke: a halászati szövetkezet egyik csónakja eltűnt a holtágról, majd reggel a helyén volt.” Ha Vendel elfogva: „Határsértés kísérlete miatt őrizetbe vettek egy röszkei lakost.” Ha Ambrus bejutott: a menetrend-mondat.
  - Cetli a pulton. Bizalom 5 fölött, ha Kovács látta, hogy Szabó a fiókba tesz valamit: „A fiókot a szemle kihúzza. A falat is. A kettest nem. K.” Alatta: Erika rajzának másolata, Gyurika keze: egy határőr, tíz ujjal.

- **Mérők:**
  - *Köd-szint:* 3. és 5. bizonyíték −1 egyenként; Ambrus beengedve +1; elkülönített ember +1.
  - *Osztály-figyelem:* Erika-vallomás +2; Szentes másolata telefonon +1; Kettes név szerint jelentve +2; Ferike jelentve +1.
  - *Fegyelmi:* Tarjányi visszaküldése; lövés jelentés nélkül; Sárközi visszaküldése.
  - *Kovács-bizalom:* Vendel (−1 vagy 0); az éjféli füzet-beszélgetés (+1).

- **Szálak:**
  - Nyílik: révész (Tóth Vendel); Kettes a telefonon; Erika („telefon haza”); a posta és Postás Kálmán; Tücsök bizalma.
  - Halad: Tücsök (az első beszélgetés, a vallomás); Lukács üzenetei (`cetli_05`, Kettes, a szalag); rádióamatőr (a másolat felajánlása); Mirko (4. fuvar); Kovács füzete.
  - Zárul: a 3. éji `cetli_02` nyoma (negatívok).

- **Szabó belső hangja:**
  - „A kölyök a dobozon ül. Ha egy macska jobban tudja, hol keressek, mint én, akkor talán neki kellene aláírnia a jelentést.”
  - „Erika azt mondta, hazajövök és elmondom. Ez a mondat nem kérdés volt. Nem is parancs.”
  - (Magas dread) „Egy szám, ami nem létezik, és mégis visszahív. A posta erre biztos mond valamit. Valószínűleg azt, hogy a posta.”

- **Kockázat / nyitott kérdés:**
  - Négy hangforrás egy éjszakán (telefon, magnó, rádió, Ferike). A sorrendet úgy kell adagolni, hogy egyszerre csak egy szóljon; a TERV szerint egy éjszakára egy-három esemény jut.
  - A TERV két forrást ad az 5. bizonyítékhoz (rádióamatőr vagy magnódoboz). Itt a doboz az alap, a rádióamatőr a tartalék. A finálé-kérelemhez melyik számít „eredeti darabnak”?
  - Ferike R2-beli sorsa (beengedték vagy visszaküldték) nem része a hat kánonnak. Kell egy külön mező az intró űrlapján, vagy egy kánononkénti hozzárendelés.

---

### 9. éj – Hivatkozási szám

- **Tét (1 mondat):** A fogdában Szabó megtalálja a nevek listáját, és minden név mellett a saját aktájának számát.

- **Szolgálatátvétel:**
  - Időjárás: eső, éjjel ónos (`rain`). A Köd 19:05-kor. Kovács: „Itt van, százados elvtárs. Ma nem kell mondanom. Látja.”
  - **Telex (fő pontok):**
    ```
    SZEGEDI HATÁRŐR KERÜLET – ÜGYELET
    RÖSZKE AUTÓPÁLYA-ÁTKELŐ 1986 FEBR 18
    KÓDNAP MÉRLEG 9
    AZ ELKÜLÖNÍTETT OSZTÁLY ÁTVÉTELI KERETE 3 FŐ
    A KERET ALATTI TELJESÍTÉS INDOKOLANDÓ
    A FOGDA AZ ÜGYELETES KEZELÉSÉBE KERÜL
    RENDKÍVÜLI SZEMLE REGGEL
    ```
    Éjjel, az Osztály vonalán:
    - `after_visitor:2`: „ÁTVEENDŐ HALÁSZ MIHÁLY SZÜL 1924 / HIV SZ R2/1978/114 / KÓDNAP MÉRLEG 9” (hitelesített).
    - `after_visitor:4`: „ÁTVEENDŐ ORBÁN SÁNDORNÉ SZÜL 1938 / HIV SZ R2/1978/114 / KÓDNAP TÁRCSA 8” (tegnapi kód: nem parancs).
  - **Szabálylap (5 aktív):**
    1. Úti okmány (változatlan).
    2. Hasonmás (változatlan).
    3. **Az Osztály átvételi kérése** (MÓDOSÍTVA): „A napi kóddal hitelesített kérés végrehajtandó. Más kóddal érkezett kérés nem parancs: végrehajtani tilos, jelenteni kell. Az átvételi keret 3 fő. A keret alatti teljesítést a jelentésben indokolni kell.”
    4. **Fogda** (ÚJ): „Az elkülönített személyt az ügyeletes kíséri le és zárja be; a kulcs nála marad. Az Osztály gépkocsijának ott-tartózkodása alatt a fogdába belépni tilos. Fogvatartottal beszélni szabad, tárgyat átadni tilos.”
    5. **VISSZA: Szolgálati útlevél** (a 6. éji szöveggel).
    - *Megszűnik a lapról:* a riasztás rendje (kifüggesztve a jelzőpult fölé, érvényes) és a telefonrend (kifüggesztve a készülék fölé, érvényes). A szabálylap ezt egy sorban jelzi: „A 4. és 5. pont a helyszínen kifüggesztve.”
  - **Fegyverkiadás:** PA-63, 7 töltény. A kölyök a szekrényen. Kovács a fegyverszoba ajtajában: „Reggel szemle. Számolja meg kétszer.” A szemle előjele a TERV szerint (a telex „rendkívüli szemlét” említ).
  - **Fairness-jegyzet:** a keret 3 fő, de a szabályos út mindig teljesíthető. Ha a játékos csak a hasonmást különíti el (Nóvák Ervin, ha van), Halásznál a beléptetést indokolja, Orbánt a kódhiba miatt beengedi, és mindezt jelenti, minden döntése szabályos. A keret alatti teljesítés indoklással nem szabálysértés, csak Osztály-figyelem.

- **Új aznap: a fogda.**
  - *Tanítás:* Kovács szolgálatátvételkor odaadja a kulcsot. „Ezt nem szívesen adom, százados elvtárs. Nem a százados elvtárs miatt.” A fogdába az első út kötelező, ha a játékos bárkit elkülönít: a 4. szabály szerint ő kíséri le. Ha senkit nem különít el, a jegyzetfüzet Kovács 8. éji mondatát idézi („Minden éjjel háromkor a pincénél áll.”), és a fogdaajtó az ügyeleti szobából látszik, résnyire nyitva.
  - *A Lada-esemény:* 02:40 körül (a negyedik átkelő után) a zöld Lada a pince ajtajához áll. Amíg ott van, a fogda zárva (`fogda_nyitva` kapu). A zöld kabátosok az elkülönítettek iratait viszik: személyi, fénykép, levél. Ha a játékos előtte lement, és a darabokat lefényképezte, a fotók megmaradnak. Ez lehetőség, nem határidő: a Lada utáni fogda ugyanúgy bejárható.
  - *A helyiség:* négy cella, mind üres. Az ajtó melletti nyilvántartó könyvben mind a négy foglalt. Minden sorban: név, dátum, „ÁTVÉVE”, és a hivatkozási szám rovatban: R2/1978/114. Ott van minden név, akit a játékos az 1. éj óta elkülönített, a hasonmásokkal együtt, egyforma kézírással. Ha Lukácsot az Á csoportban elkülönítette, kétszer.
  - *A név:* ha az éjjel elkülönített ember van a cellában (Halász, Orbán vagy bárki más), a Köd 03:30 körül megszólítja. A lépcsőről hallatszik, halk lapozással, a holtág felől: „Halász Mihály.” Halász feláll. Szabó, ha lent van, válaszolhat: „Halász Mihály. Üljön le.” Halász leül, és aznap éjjel nem megy el. Reggel a cella foglalt, a nyilvántartásban viszont ott áll, hogy „ÁTVÉVE”. Ez a TERV „A név” szabálya, és a 10. éji szabotázs (nyitva hagyott cella) előkészítése. Ha Szabó nincs lent, reggel a cella üres.

- **Átkelők (6):**

| Név | Ki ő | Iratok gyanús pontja | Igazság | Árulkodó jel(ek) | Következmény (be / vissza / elkülönít) | Szál |
|---|---|---|---|---|---|---|
| Volkov őrnagy (2/3) | ugyanaz a tranzit, visszafelé | Ugyanaz a vezénylési lap, ugyanaz a pecsét: 1978. november 16. Ma egy második pecsét is van rajta, a magyar tranzitvízumon, ugyanazzal a dátummal, és azt a 6. éjjel a játékos ütötte rá (a bélyegző dátumát nem ő állította). | ember | nincs. Az 5. pont szerint jelentendő eltérés. | **Be (helyes).** **Vissza:** diplomáciai jegyzék, Osztály-figyelem +2; a 12. éji harmadik találkozás elmarad. **Elk.:** súlyos szabálysértés. | volkov |
| Halász Mihály (3/3) | utoljára | Igazolvány rendben. A vödörben hal nincs. A háló tele átázott iktatólapokkal. | ember | lehelet látszik. „A víz ma csak papírt ad.” A telex-kérés rá vonatkozik (hitelesített). | **Ütközés:** a telex (3. pont) és a hazatérés (1. pont). **Be (helyes, indoklással):** Osztály-figyelem +1, a keret csökken. **Elk. (helyes, indoklással):** Köd +1, Kovács-bizalom −1; a fogdában „A név”-jelenet lehetséges. **Vissza:** egyik szabálynak sem felel meg. | halasz, osztaly |
| Nóvák Ernő | röszkei ikrek egyike, 50 éves, disznóvágásról Horgosról | Kishatárforgalmi igazolvány rendben; a kartoték egyezik. | ember | lehelet; őszülő, ráncos, ötvennek néz ki. | **Be (helyes).** **Vissza:** szabálytalan. **Elk.:** Köd +1. | nem_oregedo_falusiak |
| Nóvák Ervin | Ernő ikertestvére | Ugyanaz az igazolvány-típus, ugyanaz a születési dátum. A kartotékon a magassága 172, mint Ernőé. | `hajnal`, `kicserelt_falu`, `anya` kánonban hasonmás; a többiben ember, és ugyanúgy megöregedett, mint a testvére | Hasonmás-kánonban: negyvenkét évesnek látszik, Ernő mellett nem ikernek. Nincs lehelete. Az anyjuk nevét másképp mondja, mint Ernő („Juliska”, Ernő szerint „Julianna, Juli, soha nem Juliska”). Ember-kánonban: két egyforma öregember, akik egymás szavába vágnak. | **Hasonmás:** vissza E vagy elk. (helyes; a keretbe beszámít). Be: Köd +1, reggeli lap: „a Nóvák ikreket a disznóvágáson először nem ismerték meg, csak az egyiket”. **Ember:** be (helyes). | nem_oregedo_falusiak |
| Orbán Sándorné | tanácsi gépírónő, Röszke, a nővérétől Szabadkáról | Igazolvány rendben. A rá vonatkozó telex-kérés TÁRCSA 8 kóddal jött. | ember | nincs | **Be (helyes):** a kérés nem parancs (3. pont); jelenteni kell. **Elk.:** szabálysértés (érvénytelen parancs végrehajtása), Köd +1, fegyelmi. **Vissza:** szabálysértés. Rákérdezve: „Én gépeltem a tanácsnál a kitelepítési listákat ötvenegyben. Gondolja, hogy azért?” | osztaly |
| Ahmet Yıldız | török kamionsofőr, Isztambul–Bécs, TIR | Érvényes útlevél és tranzitvízum. A TIR-igazolvány plombaszáma egy számjegyben eltér a vámzáron lévőtől. | ember | nincs | **Be (helyes):** a plombát a fülke nem bontja, a vámszervet értesíti, a gyanút jelenti. **Vissza:** az okmány érvényes, szabálytalan. **Elk.:** súlyos. Ha megkérdezed, mit hoz: „Mazsolát. Sokat. Számolja meg, ha akarja.” | – |

- **Események:**
  - **Torony (23:00, III. szektor riasztás: a falu széle).**
    - Alacsony Köd: a falu sötét és csendes. Bodóné a gát lábánál, a fülkéhez vezető út elején. Ma nem integet először: vár, hogy Szabó integessen.
    - Közepes: a faluban egyszerre gyullad ki minden ablak.
    - Magas: minden ablakban egy alak áll, ugyanakkora, ugyanabban a tartásban. A holtág felől egy üres csónak sodródik (Halász csónakja, ha a játékos elkülönítette).
  - **Volkov a sorompónál (kint, `volkov_n9`):** Kazbek, eső.
    - Ha a 6. éjjel vele dohányoztál, és hallgattál: „Csapnál, 1978. november 16-án én is aláírtam egy lapot. Azóta minden papíromat azzal a nappal pecsételem. Nem tudok másikat.” Aztán: „Önnél van még a röszkei akta, százados?”
      - „Nálam van.” → Volkov bólint: „A 21-én visszafelé jövök. Hozza magával, ha akarja.” (`volkov_tudja_akta`, a 12. éji kulcs-jelenet feltétele)
      - „Nincs ilyen akta.” → „Értem. Nálunk sincs.” (a 12. éjjel újra lehet próbálni, de nehezebben)
    - Ha nem dohányoztál vele: csak a második mondatot kérdezi meg, és nem vár választ.
    - Soha nem mondja ki, mit akar. A tankönyvi magyarja ma egy helyen hibás: „lezárás” helyett „bezárás”-t mond, és kijavítja magát.
  - **Kettes (01:30):** a telefon kicsörög. „…a szám… a te számod… előbb a tiéd… aztán a többi… 2.” A hívás naplózandó (kifüggesztett telefonrend).
  - **A fogda és a felismerés (bármikor, a Lada előtt vagy után):** a 2. priccs alatt, zseblámpával, egy karcolt névsor (**7. bizonyíték**). Fent, ugyanazzal a kézírással, mint a napló: „BODÓ ANDRÁSNÉ 1977. X. 30.”, alatta tucatnyi név 1978-ig. Utána más kezek: minden átvett a saját nevét karcolta oda, mielőtt elszólították. Az utolsó név friss, ha a játékos az éjjel embert különített el. Szabó egymás mellé teszi a priccs listáját és a nyilvántartás hivatkozási számát.
    - Ha a 2. bizonyíték a falon van: a fal felkínálja a 2. következtetést („Minden átvétel az R2-akta számán fut. Előbb a sajátomat kell újranyitni.”).
    - Ha a 2. bizonyíték a régi kettesen maradt, vagy nincs meg: Szabó a jegyzetfüzetben akkor is rögzíti, mert a számot ő gépelte 1978-ban az intró űrlapjára: „R2/1978/114. Ezt én írtam be. Minden név az én számomon fut.” A következtetés-kártyához a fal kell, a felismeréshez nem.
  - **Kovács, lezáráskor (`kovacs_n9_szam`, a fogdaajtóban):** Kovács a lépcső tetején áll, nem jön le.
    - „Ez a szám ismerős, Béla.” → bizalom 5 fölött: „Tudom. Azért nem mentem le soha.” (gyászol; +1; `kovacs_n9_szam_tudja`, a 11. éji vallomás előkészítése). Alatta: „Sok szám ismerős itt, százados elvtárs.”
    - „Ki írja be ezeket?” → „Akik aláírnak. Mindig azt mondják, csak aláírnak.” (szárazon)
    - Hallgatsz. → Kovács leteszi a teát a lépcső tetejére, és visszamegy a pulthoz. Bizalom változatlan. A tea meleg marad, amíg Szabó fent nem ér.
    - Ha Halász a cellában van, mert Szabó megszólította: „A Misi bácsi ott marad?” Szabó: „Ma igen.” Kovács: „Akkor holnap is kell valaki, aki lejön.” (+1)

- **Miért érdemes elhagyni a fülkét ma:**
  - *Fogda:* a 7. bizonyíték, a nyilvántartás és a felismerés; ha valakit elkülönítettél, „A név”.
  - *Ügyeleti szoba:* a két telex-kérés itt nyomtatódik, és csak itt vethető össze a kódjuk a kódnappal. Aki nem megy be, Kovácstól hallja a kérést, kód nélkül. Kovács ilyenkor szól: „A kódot nem néztem, az a százados elvtárs dolga.” Itt van a fal is, és a Kettes-hívás.
  - *R2 ügyelet:* reggel szemle. Ami a falon van, lefoglalható; ami a régi kettesen van, biztonságban. A darabokat ma lehet átrendezni, a leltár szerint.
  - *Torony:* Bodóné a legközelebb, és ma Szabónak kell elsőnek integetnie.
  - *Kint:* Volkov és a 12. éji kulcs feltétele.
  - *Ami közben a pultnál veszélyes:* Nóvák Ervin (hasonmás-kánonban). Kovács két egyforma iratot és egy egyező kartotékot lát, a két arc különbségét nem nézi.

- **Bizonyíték / nyom:**
  - **7. bizonyíték: az ÁTVÉVE-névsor másolata.** Hol: a fogda 2. cellájában, a priccs alá karcolva. Megtalálás: zseblámpával. Nyom: Kovács rendszám-füzete (8. éj), a Lada (8. és 9. éj), Halász iktatólapjai (5., 7. éj). Mivel karcolat, „elhozni” fényképpel vagy átrajzolással lehet; a leltárhoz hasonlóan a fénykép a falra kerül, az eredeti a priccs alatt marad, és azt az Osztály nem tudja lefoglalni. (Ez a TERV „eredeti darab” szabályának egyetlen kivétele, lásd az összefoglalót.)
  - A falon most elérhető fő következtetések: 2. (2. + 7.), 3. (4. + cetli), 4. (3. + fotók), és ha Ferike vallomása megvan, az 1. (2. + vallomás).

- **Lezárás:**
  - Jelentendő: minden elkülönítés; a keret alatti teljesítés indoklása; az érvénytelen kódú kérés (Orbán); Volkov eltérése; Yıldız plombaeltérése és a vám értesítése; a riasztás; a fogdai esemény, ha Szabó szólt egy fogvatartotthoz („anomália”, opcionálisan jelenthető); a Kettes-hívás.
  - Fegyver: PA-63, 7 töltény. A szemle előtt az ellenőr ezt összeveti a 3. éji többlettöltény és a 4-5. éji idegen sorok bejegyzéseivel.
  - Hazugság és ára:
    - *Orbán „nem jelent meg”:* hamis. Védi Orbánt egy következő kéréstől, de a 9. reggelen az Osztály saját kocsijának naplójával ütközik.
    - *A keret „teljesítve”:* hamis, ha nem az. Az ellenőr a fogda nyilvántartásával veti össze, ahol a nevek egyforma kézírással állnak: ott van, amit valóban iktattak.
    - *A fogdai megszólítás elhallgatása:* a jelentés hiányos. Ha jelented, Osztály-figyelem +2, és a 10. éjjel a cellánál őr áll (a szabotázs nehezebb).

- **Reggel (február 19., szerda): a második Osztály-szemle (fix, `ellenorzes_2`).**
  - A zöld bőrkabátos ellenőr leül Szabó székére. Eltérésenként egy kérdés (magyarázat / beismerés / tagadás):
    - A 3. éji többlettöltény és a fegyverkönyv idegen sorai, ha nem voltak jelentve. Ha jelentve voltak: nincs kérdés (méltányosság).
    - A 7. éji leltár: „Az elhozott iratok?” Ha a falon vannak, átadandók. Ha a leltár „helyén hagyva”-t mond, nem keresi őket. Ha a leltár hamis, és Kovács látta az iratköteget, lebukás.
    - A keret alatti teljesítés és az Orbán-kérés kódja. A kódhibát az ellenőr nem vitatja: „A kód nem egyezett. Rögzítve.” A méltányossági szabály szerint a szabályos megtagadás itt nem büntet.
    - Volkov, mindkét éjről.
    - A magánhívás, ha Szabó szolgálati ügyet említett Erikának: „Ön 1986. február 17-én 00:40-kor magánbeszélgetésben szolgálati ügyet említett.”
    - **Meg nem történt esemény:** „Ön a 6. éjjel a fülke ablakán át egy tárgyat adott át egy kiskorúnak.” A „nem történt meg” válasz igaz és biztonságos. (Az ólomkatona a 10. éjjel kerül sorra. Az ellenőr a jövőről kérdez.)
    - Zárásként felolvassa a hivatkozási számot: „R2/1978/114. Az ügy lezárva. Az ügyirat része. 9. paragrafus.”
  - **Lefoglalás:** a falon lévő számozott darabok közül legfeljebb kettő, a legkésőbb felrakottak. Szabó 1978-as lezáró lapját az ellenőr nem veszi el, ha a falon van. „Ez az öné.”
  - **Kvóta:** a szemle a keretet rögzíti a következő éjszakákra is.
  - A szemle után a szokásos telex és a parancsnoki értékelés (`reviews` good, warn vagy bad). Tiszamenti Hírlap rövid: „Röszke: a halászati szövetkezet közli, hogy a holtágon a halászat a tavasz végéig szünetel.” Ha Halász bejutott: „Halász Mihály nyugdíjas halász szerint nincs itt már hal.” Ha elkülönítve, és nem volt lent senki: hír nincs, csak a toronyból látott üres csónak.

- **Mérők:**
  - *Köd-szint:* Halász elkülönítése +1; Orbán elkülönítése +1; Ervin beengedése +1; a 7. bizonyíték −1; „A név” megtartott embere −1.
  - *Osztály-figyelem:* keret alatti teljesítés +1 fő-hiányonként; Volkov visszaküldése +2; fogdai megszólítás jelentése +2; a szemle lefoglalásai csökkentik (−1 darabonként).
  - *Fegyelmi:* érvénytelen kódú parancs végrehajtása (Orbán) súlyos; lebukott hamis leltár duplán.
  - *Kovács-bizalom:* Halász elkülönítése −1; a lépcsős beszélgetés +1; „A név” után +1.

- **Szálak:**
  - Nyílik: a fogda és „A név” mechanika; a III. felvonás szabotázsainak tárgya (a cella).
  - Halad: Volkov (2/3, az akta kérdése); Osztály (kvótaemelés, a második szemle); Kovács (a 11. éji vallomás előkészítése); Lukács üzenetei (Kettes: „előbb a tiéd”).
  - Zárul: Halász mint átkelő (a három éjszaka lefutott; a zárása a TERV szerint a Köd-szinttől függ: elhagyja a holtágat, vagy üresen jön vissza a csónakja). A szemle a II. felvonás szemle-ívét zárja.

- **Szabó belső hangja:**
  - „Minden név ugyanazon a számon fut. Az én számomon. Én adtam neki számot.”
  - „Az ellenőr azt kérdezi, adtam-e valamit egy gyereknek. Nem adtam. Még nem. Ezt a szót nem fogom kimondani.”
  - (Magas dread) „Halász Mihály. Üljön le. Ennyi az egész. Egy név, egy hang, és valaki ma nem megy el. Ennél olcsóbban senki nem dolgozik ezen a határon.”

- **Kockázat / nyitott kérdés:**
  - A 7. bizonyíték karcolat, ezért a TERV „eredeti darab kell a kérelemhez” szabálya itt csak fényképpel vagy a fogda bejárásával teljesíthető. Ezt a fő ágensnek rögzítenie kell.
  - A „kvóta” a `nights.json`-ban keretet jelent (legfeljebb ennyi elkülöníthető), a TERV „kvótaemelése” viszont elvárást. Itt a keret mindkettő: plafon, és a keret alatti teljesítés indoklandó. A sémát ehhez kell igazítani.
  - A fogda 1978-ban már létezett-e? Ha a priccs alatti lista legfelső sorai Lukács kezétől valók, igen. Javaslat: a fogda a régi vámház pincéje, amire az autópálya-átkelőt építették.

---

## A II. felvonás összefoglalója

**Új mechanikák sorrendje**
- 5. éj: Fokos 2511 (tűs kiküldés, kétféle jelentés), rádió (járőr, Kossuth, Újvidék, R2 frekvencia), jelzőpult. Tanítja: Kovács egy mondata és az első riasztás.
- 6. éj: Lukács (kánon-függő főjelenet), szolgálati útlevél, a pultot Kovács először nem veszi át. Tanítja: a rádió figyelmeztetése Fokos hívónevén.
- 7. éj: R2 ügyelet a leltári jegyzékkel mint felfedező-eszközzel; bizonyítékfal Kovács parafatáblájával; csoportos utazás. Tanítja: a leltár üres sorai és az első kézenfekvő kapcsolat (4. + cetli).
- 8. éj: telefon (Erika, Kettes, posta, Szentes) és magnó (visszafelé). Tanítja: Kovács csavarhúzója és a kölyök a magnódobozon.
- 9. éj: fogda, „A név”, kvóta, kódellenőrzés, második szemle. Tanítja: a kötelező lekísérés és a nyilvántartó könyv.

**A feszültség íve**
- Az 5. éj hangot ad a határnak, de még csak hallgatni kell. A 6. éj a felvonás érzelmi csúcsa: Szabó először dönt saját lezárásának tárgyáról. A 7. éj fizikailag viszi vissza 1978-ba. A 8. éj szétszórja a figyelmet (négy hang, egy gyerek az ablaknál), és ezzel a III. felvonás bizalmi szálait építi. A 9. éj a felismeréssel és a szemlével zár: Szabó ezen a ponton tudja, hogy minden ÁTVÉVE az ő aktájának a számán fut, és az Osztály is tudja, hogy ő tudja.
- A Köd minden este öt perccel korábban jön, Bodóné minden toronyéjszakán közelebb áll, a kvóta nő. A dread-csökkentők (Erika, Kovács teája, Fokos marakodása) ugyanebben az ütemben szaporodnak, hogy a nyomás ne váljon egyhangúvá.

**Mi kell a III. felvonáshoz (állapotok, amiket a II. felvonás beállít)**
- Bizonyítékok: 1, 2, 3, 4, 5, 7, 8 (a III. felvonásra marad a 6., 9., 10.). Mind a hét helye: fal vagy R2 ügyelet (a 9. reggeli lefoglalás után).
- Következtetések: 1. (Tücsök vallomása kell hozzá, 8. éj), 2. (a finálé alapja), 3., 4. A 6. és 7. következtetés a III. felvonásban zárul.
- Jelzők: `r2_akta_olvasva` (a Tücsök-megszólítás és az ólomkatona feltétele a 10. éjjel); `tucsok_vallomas`, `tucsok_tudja_integet`; `volkov_n6_csend`, `volkov_tudja_akta` (12. éj, „Nem a Ködöt kell elzárni…”); `kovacs_tudja_akta`, `kovacs_n9_szam_tudja` és a bizalom értéke (11. éji vallomás, Vida lapjai); `erika_tudja_reszben`; a Lukács-döntés kánonnal együtt (6. éj); kik vannak a fogdában „A név” után (10. éji szabotázs: nyitva hagyott cella); Tóth Vendel szabad vagy őrizetben (11. éji zárás); a Szentes-kapcsolat (kiszivárogtatás).
- Mérők: a II. felvonás végére a Köd-szint és az Osztály-figyelem ellentétes mozgása mindkét irányba kiélezhető. A 9. szemle után legyen elérhető mindkét út (feltáró és lezáró), az `ending_sim` ezt a ponton ellenőrizze először.

**Ellentmondások és lyukak (TERV és a megépült adatok között)**
1. **Fegyverkönyv-anomália időzítése.** TERV: az 5. éjjel „megjelenik”. `weapons.json`: a többlettöltény a 3., az idegen bejegyzés a 4. éjjel. Itt az 5. éj a 4. bizonyíték megtalálásának éje lett.
2. **Lukács 1978-as aláírásának dátuma.** TERV: „egy nappal az eltűnése utánról”. `weapons.json`: 1978. XI. 18., miközben az eltűnés (és a 6. bizonyíték) november 16. Ez két nap. Vagy XI. 17. legyen a sor, vagy az eltűnés napja.
3. **AMD-65.** A `weapons.json` szerint az 5. éjtől adható ki, a 3. éji telex és a TERV szerint a 3. éjtől a toronyban van.
4. **Hasonmás és UV.** TERV („Mi a Köd”): a hasonmás „UV alatt száraz”. A szabálylap (`nights.json` 1-4.): „UV alatt fut a pecsétje tintája”. A kettő ellentétes; a szabálylapot és a TERV-et egyeztetni kell.
5. **A vásári kérdés.** TERV: az anyai levél kérdése „a 6. éjjel vagy a fináléban” használható, de a levél (10. bizonyíték) csak a 11. éjjel érkezik. A 6. éjjel nem lehet elérhető.
6. **Lukács sorsa kánononként.** A TERV és a LORE hat kánont említ, de nem rendeli hozzájuk Lukács sorsát (hasonmás, ÁTVÉVE, önként). Az itteni H/Á/Ö besorolás javaslat. Ha az önként bement Lukácsot a 6. éjjel beengedik, a TERV szabályai szerint semmi nem hívná vissza, és a „Lukács kiszabadítása” befejezés feltételei értelmüket vesztenék. Javasolt megoldás: ügy nélkül nem léphet át (Ö csoport).
7. **A 6. következtetés** („Lukácsot 1978. november 16-án vették át”) az önként bement kánonban nem igaz; a következtetés szövegének kánon-változat kell.
8. **Kardos Ilona ember-kánonban.** A Köd 8. szabálya szerint akinek az ügyét hamisan lezárták, a következő ködös éjjel visszahívják. Az 1. éjjel beengedett ember-Kardosnak ezért a 2. éjjel vissza kellene mennie; erre a reggeli lapok nem reagálnak.
9. **Az R2 ügyelet földrajza.** `locations.json`: ajtó az ügyeleti szobából. TERV: a régi átkelő a gát végén, ködben, a toronyból látható.
10. **A fogda kora.** A 7. bizonyíték (a priccs alá karcolt lista) Lukácstól származik, a fogda viszont az autópálya-átkelő alatt van. Tisztázni kell, hogy 1978-ban létezett-e.
11. **A torony kapuja és a visszaintegetés.** `locations.json`: a torony „csak riasztáskor” nyit. A titkos befejezés és a „Visszaintegettél” teljesítmény „minden toronyéjszakát” kér. Akkor a 3. éjtől minden éjjel kell legalább egy riasztás, különben a feltétel nem a játékoson múlik. (Itt minden éjjel van.)
12. **Fegyverszoba és kölyök.** `locations.json`: a fegyverszoba csak szolgálatátvételkor és lezáráskor nyit. A TERV szerint a kölyköt „eteted és figyeled” a fegyverszobában, és a macska ellenőrző eszköz a fülkében. A mellékszál játszhatóságához éjközi belépés vagy a kölyök mozgása kell (itt a 8. éjjel a magnón ül).
13. **Tücsök számlálása.** TERV: 1978. november 10. óta eltelt másodpercek; a „Mi a Köd” szerint a számolás 1977. október 30-án kezdődött. Ferike R2-beli sorsa (beengedték vagy visszaküldték) egyik kánonhoz sincs rendelve.
14. **Keret vagy kvóta.** `nights.json` `quota`: elkülöníthető fő (plafon). TERV: az Osztály „emeli az átvételi kvótát” (elvárás). A séma ezt nem tudja kifejezni.
15. **Az „Ellenőr” megnevezése.** TERV: az Elkülönített Ellenőrrel „egyszer találkozol, a 13. éjjel”. A `dialogues.json` 4. reggeli szemléjén a beszélő azonosítója szintén `ellenor` (a zöld bőrkabátos). Szöveg- és kódszinten is ütközhet; javasolt: `osztaly_ellenor` és `ellenor` külön.
16. **`cetli_02` és a 3. bizonyíték.** A 3. éji cetli már a gerendára mutat („nézd meg, mi csillog”), a TERV a 3. bizonyítékot a 8. éjre, a révészhez köti. Kapu kell (itt: csak Vendel lámpájának fényében csillog).
17. **Az 5. bizonyíték két forrása** (rádióamatőr vagy magnódoboz). Melyik számít „eredeti darabnak” a kérelemhez?
18. **Mirko zárása.** TERV: a 12. éjjel „ha feltöröd a plombát és jelented… szabályos”. A szabálylap 2. éj óta: „TIR-plombát a fülke nem bont.” A plombafeltörés tehát szabálysértés; a zárás „szabályos” minősítését vagy a szabályt a 12. éjre módosítani kell.
19. **A révész őrizetbe vétele.** Ha a 8. éjjel szabályosan elfogják, a TERV 11. éji zárása (utolsó evezés) csak akkor maradhat, ha szabadul; ezt a reggeli lapnak ki kell mondania.
