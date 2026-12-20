# I. felvonás (1–4. éj) – ahogy most a játékban van

Ez a rész a ténylegesen megépített tartalom, az adatfájlokból generálva (nights.json, characters.json, dialogues.json). A II. és a III. felvonás ugyanilyen szerkezetben tervezet.


### 1. éj

- **Nyitó gondolat:** Nyolc év. Ugyanaz a holtág, ugyanaz a köd. Csak az út lett szélesebb.
- **Feloldás:** fulke, jelentes, kovacs
- **Eszközök:** documents, questions, uv, breath, lamp
- **Szabályok:** Külföldi állampolgár csak érvényes úti okmánnyal léptethető be. Nincs úti okmánya: visszairányítás, A ok. Lejárt vagy érvénytelen: B ok. Hamis vagy hamisított: C ok. · Magyar állampolgár hazatérése nem tagadható meg. Ha az okmánya lejárt, beléptetendő, és az eltérést az ügyeleti jelentésben rögzíteni kell. · Hasonmás-jelek: nem látszik a lehelete (a hősugárzó égjen); villanyfénynél késik a tükörképe; UV alatt fut a pecsétje tintája (nedves iraton ez magától is megtörténhet). Egy jel önmagában nem bizonyít. Két jel együtt: hasonmás-gyanú. · A hasonmás-gyanú minden más szabályt megelőz: visszairányítás E okkal, vagy átadás az Elkülönített Osztálynak, ha a keret engedi (Elkülönítés: N). Kétes esetben a döntés okát a jelentésben meg kell adni.
- **Telex (kivonat):** SZEGEDI HATÁRŐR KERÜLET – ÜGYELET / RÖSZKE AUTÓPÁLYA-ÁTKELŐ 1986 FEBR 10 / SZABÓ GERGELY SZÁZADOS SZOLGÁLATBA LÉPÉSE TUDOMÁSUL VÉVE / KÓDNAP SOROMPÓ 1 / A SZABÁLYLAP A FÜLKÉBEN / A KÖD 19 ÓRA 40 PERCKOR ÉRKEZIK / AZ ÜGYELETI JELENTÉS A SZOLGÁLAT LEZÁRÁSA ELŐTT BEADANDÓ / JÓ SZOLGÁLATOT

| Átkelő | Ki ő | Ember? | Helyes döntés | Indoklás |
|---|---|---|---|---|
| Takács Gyula | MÁV-lakatos, Trabant 601 | ember | beengedés | Magyar állampolgár, érvényes útlevél, egyetlen hasonmás-jel sincs. |
| Dragoljub Petrovic | nyugdíjas mozdonyvezető, Zastava 101 | ember | visszairányítás | Külföldi állampolgár lejárt útlevéllel: visszairányítás, B ok. |
| Varga Imre | Hungarocamion-gépkocsivezető | hasonmás | visszairányítás, elkülönítés | Három hasonmás-jel (lehelet, tükörkép, UV): hasonmás-gyanú, ami a lejárt igazolványra vonatkozó szabályt is megelőzi. |
| Kardos Ilona | tanítónő, Röszke | kánonfüggő | a kánon-választás szerint | Az 1978-as befejezéstől függ, hogy ember vagy hasonmás. |

- **Párbeszédek:** kovacs_n1_bemutatkozas (szolgálat eleje, fulke)
- **Reggel:** {"telex": "SZEGEDI HATÁRŐR KERÜLET – ÜGYELET\nRÖSZKE AUTÓPÁLYA-ÁTKELŐ ELSŐ SZOLGÁLAT LEZÁRVA\nA JELENTÉS ÁTVÉVE\nSZABÁLYSÉRTÉS {violations}\nA 2 SZÁMÚ SZOLGÁLATRA A FEGYVERSZOBA ÁTADÁSRA KERÜL", "paper": {"masthead": "TISZAMENTI HÍRLAP – 1986. február 11., kedd", "text": "Röszke: tavaly több mint né

### 2. éj

- **Nyitó gondolat:** Kovács Béla. A neve ott volt az 1978. novemberi beosztásban, egy rovatban: szabadságon.
- **Feloldás:** fegyverszoba, kovacs
- **Eszközök:** documents, questions, uv, breath, lamp, flashlight, cat
- **Szabályok:** Hasonmás-jelek: nem látszik a lehelete (a hősugárzó égjen); villanyfénynél késik a tükörképe; zseblámpa fényében késik az árnyéka; a szolgálati macska fúj rá; UV alatt fut a pecsétje tintája (nedves iraton magától is futhat). Egy jel önmagában nem bizonyít. Két jel együtt: hasonmás-gyanú. · TIR-plombás raktér a határforgalmi ellenőrzés során nem bontható. Csempészgyanú esetén a vámszervet kell értesíteni, és a gyanút a jelentésben rögzíteni. A beléptetésről az úti okmány dönt.
- **Telex (kivonat):** SZEGEDI HATÁRŐR KERÜLET – ÜGYELET / RÖSZKE AUTÓPÁLYA-ÁTKELŐ 1986 FEBR 11 / KÓDNAP GÁT 2 / FEGYVERSZOBA ÁTADVA / A PA-63 KIADÁSA ÉS VISSZAVÉTELE A FEGYVERKÖNYVBEN RÖGZÍTENDŐ / HELYETTES KOVÁCS BÉLA TÖRZSZÁSZLÓS / ÚJ ELJÁRÁS ZSEBLÁMPA / A HASONMÁS ÁRNYÉKA KÉSIK / TIR-PLOMBÁT A FÜLKE NEM BONT

| Átkelő | Ki ő | Ember? | Helyes döntés | Indoklás |
|---|---|---|---|---|
| Mirko Jovanovic | kamionsofőr, Belgrád – Budapest | ember | beengedés | Érvényes útlevél, ép vámzár. A csempészgyanú a vámszerv dolga: értesíteni és jelenteni lehet, a beléptetésről az úti okmány dönt. |
| Bognár Sándor | vendégmunkás, Stuttgart | ember | beengedés | Érvényes útlevél, egyetlen hasonmás-jel sincs. |
| Bakó Rozália | nádvágó asszony, Röszke | hasonmás | visszairányítás, elkülönítés | Öt hasonmás-jel. A hasonmás-gyanú megelőzi a lejárt határterületi igazolványra vonatkozó szabályt. |
| Zbigniew Kowalski | lengyel utazó, Polski Fiat 126p | ember | beengedés | Érvényes útlevél, egyetlen jel (lehelet), ami magában nem bizonyít. |
| Rácz Ernőné (Teca néni) | röszkei asszony, kishatárforgalom | ember | beengedés | Magyar állampolgár, érvényes kishatárforgalmi igazolvány, egyetlen jel sincs. |

- **Párbeszédek:** kovacs_n2_fegyver (szolgálat eleje, fegyverszoba); kovacs_n2_tea (éjfél, fulke)
- **Reggel:** {"telex": "SZEGEDI HATÁRŐR KERÜLET – ÜGYELET\nRÖSZKE AUTÓPÁLYA-ÁTKELŐ 2 SZÁMÚ SZOLGÁLAT LEZÁRVA\nSZABÁLYSÉRTÉS {violations}\nA FIGYELŐTORONY A 3 SZÁMÚ SZOLGÁLATTÓL AZ ÜGYELETES HATÁSKÖRÉBE KERÜL", "paper": {"masthead": "TISZAMENTI HÍRLAP – 1986. február 12., szerda", "text": "Szeged: a Szalámigyár j

### 3. éj

- **Nyitó gondolat:** A toronyból az egész határ látszik. A régi kettes is.
- **Feloldás:** torony, fenykepezo
- **Eszközök:** documents, questions, uv, breath, lamp, flashlight, cat, camera
- **Szabályok:** Úti okmány: külföldi állampolgár csak érvényessel léptethető be (hiányzik: A ok; lejárt vagy érvénytelen: B ok; hamis: C ok). Magyar állampolgár hazatérése nem tagadható meg: lejárt okmánnyal is beléptetendő, az eltérést jelenteni kell. · Fényképezőgép: kétes esetben és minden hasonmás-gyanúnál fénykép készítendő, és a jelentéshez csatolandó. A fénykép reggel hívódik elő; a döntés nem várja meg.
- **Telex (kivonat):** SZEGEDI HATÁRŐR KERÜLET – ÜGYELET / RÖSZKE AUTÓPÁLYA-ÁTKELŐ 1978 NOV 16 / KÓDNAP LADIK 3 / A FIGYELŐTORONY ÁTADVA / AZ AMD-65 KIZÁRÓLAG A TORONYBAN / ÚJ ELJÁRÁS FÉNYKÉPEZŐGÉP / A FÉNYKÉP REGGEL HÍVÓDIK ELŐ

| Átkelő | Ki ő | Ember? | Helyes döntés | Indoklás |
|---|---|---|---|---|
| Georgi Petrov | kamionsofőr, SOMAT, Szófia | ember | beengedés | Érvényes útlevél, ép vámzár, egyetlen jel sincs. |
| Hegedűs Tamás | gépészmérnök, Ganz-MÁVAG | hasonmás | visszairányítás, elkülönítés | Öt hasonmás-jel. A hasonmás-gyanú megelőzi az érvényes útlevelet. |
| Csizmadia Lajos | nyugdíjas gazda, Röszke | ember | beengedés | Magyar állampolgár, érvényes igazolvány, egyetlen jel sincs. |
| Jelena Markovic | ápolónő, szegedi klinika | ember | visszairányítás | Külföldi állampolgár úti okmány nélkül: visszairányítás, A ok. |
| Kiss László és családja | Trabant 601 kombi, Szeged | ember | beengedés | Magyar állampolgárok, érvényes útlevél, egyetlen jel sincs. |

- **Párbeszédek:** kovacs_n3_tea (éjfél, fulke)
- **Reggel:** {"telex": "SZEGEDI HATÁRŐR KERÜLET – ÜGYELET\nRÖSZKE AUTÓPÁLYA-ÁTKELŐ 3 SZÁMÚ SZOLGÁLAT LEZÁRVA\nSZABÁLYSÉRTÉS {violations}\nAZ ESTI TÁVIRAT DÁTUMHIBÁJA A KÉSZÜLÉK HIBÁJA\nRENDKÍVÜLI SZEMLE VÁRHATÓ", "paper": {"masthead": "TISZAMENTI HÍRLAP – 1986. február 13., csütörtök", "text": "Szeged: a JATE kó

### 4. éj

- **Nyitó gondolat:** Ma reggel jönnek. Az ember ilyenkor visszaolvassa, amit aláírt.
- **Eszközök:** documents, questions, uv, breath, lamp, flashlight, cat, camera, kartotek
- **Szabályok:** Hasonmás-jelek: nem látszik a lehelete (a hősugárzó égjen); villanyfénynél késik a tükörképe; zseblámpa fényében késik az árnyéka; a szolgálati macska fúj rá; UV alatt fut a pecsétje tintája (nedves iraton magától is futhat); röszkei lakosnál eltér a tanácsi kartotéktól. Egy jel önmagában nem bizonyít. Két jel együtt: hasonmás-gyanú. · Az Elkülönített Osztály telexen érkező átvételi kérése, ha a napi kóddal hitelesített, végrehajtandó: a megnevezett személy elkülönítendő, a keret terhére.
- **Telex (kivonat):** SZEGEDI HATÁRŐR KERÜLET – ÜGYELET / RÖSZKE AUTÓPÁLYA-ÁTKELŐ 1986 FEBR 13 / KÓDNAP SZEGFŰ 4 / ÚJ ELJÁRÁS TANÁCSI KARTOTÉK / RÖSZKEI LAKOS IRATÁT A NYILVÁNTARTÁSSAL KELL ÖSSZEVETNI / RENDKÍVÜLI SZEMLE REGGEL

| Átkelő | Ki ő | Ember? | Helyes döntés | Indoklás |
|---|---|---|---|---|
| Pálinkás Mária | postai hivatalvezető-helyettes, Röszke | ember | elkülönítés, beengedés | Ütköző szabályok: a hitelesített telexkérés szerint elkülönítendő; a szabálylap 1. pontja szerint magyar állampolgár hazatérése nem tagadhat |
| Mirko Jovanovic | kamionsofőr, Belgrád – Budapest | ember | beengedés | Érvényes útlevél, ép vámzár. A csempészgyanú a vámszerv dolga: értesíteni és jelenteni lehet, bontani nem. |
| Sipos Ferenc | Hungarocamion-gépkocsivezető | ember | beengedés | Magyar állampolgár, érvényes igazolvány, egyetlen jel sincs. |
| Fazekas Zoltán | egyetemi hallgató, JATE | hasonmás | visszairányítás, elkülönítés | Öt hasonmás-jel. A hasonmás-gyanú megelőzi az érvényes személyit. |
| Halmos Béla | nyugdíjas traktoros, Röszke | ember | beengedés | Magyar állampolgár, érvényes igazolvány. Egyetlen jel (kartotékeltérés), amit maga megmagyaráz; egy jel nem bizonyít. |
| Bodnár Lajos és Kati | apa és lánya, Szabadka | ember | beengedés | Érvényes útlevél, a gyermek beírva, egyetlen jel sincs. |

- **Párbeszédek:** kovacs_n4_kettes (lezárás, ugyeleti_szoba); fokos_n4_elozetes (lezárás, ugyeleti_szoba); ellenor_n4_nyitas (reggeli szemle, ugyeleti_szoba); ellenor_n4_zaras (reggeli szemle, ugyeleti_szoba)
- **Reggel:** {"inspection": "ellenorzes_1", "inspection_dialogue": "ellenor_n4_nyitas", "inspection_closing": "ellenor_n4_zaras", "telex": "SZEGEDI HATÁRŐR KERÜLET – ÜGYELET\nRÖSZKE AUTÓPÁLYA-ÁTKELŐ 4 SZÁMÚ SZOLGÁLAT LEZÁRVA\nSZABÁLYSÉRTÉS {violations}\nAZ ELKÜLÖNÍTETT OSZTÁLY SZEMLÉJE AZ ÜGYELETI SZOBÁBAN\nA SZ
