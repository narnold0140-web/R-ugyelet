# Terv: „Rautópálya” (az R2 folytatása)

Játékcím: **Rautópálya**. A projektmappa és a repó neve is `Rautopalya` (ékezet nélkül, a fájlrendszer miatt).

## Context
Az R2 („Hét éjszaka a 2-es átkelőn”, 1978, Röszke) egy Godot 4.4-es, egyetlen helyszínes, iratellenőrzős horror. A folytatás nagyobb léptékű: valódi lore, főszálak és mellékszálak, több helyszín, kidolgozott eljárásrend, kitölthető ügyeleti jelentés, lőfegyver és modern horror látványvilág (2.5D, erős post-FX). Godot 4.4-ben, az R2 kódjára építve készül. A munkát 1 fő ágens és 6 feladatágens végzi.

## Lore
- **Idő és hely:** 1986. február, 14 éjszaka. **Röszke falu**: az E5-ös út autópálya-határátkelője (innen a cím: *R*-autópálya). Az R2 2-es átkelője 8 évvel később lezárva, ködben áll a Tisza-holtág mellett. A falu és a holtág nem bejárható helyszín: a toronyból látszanak, és a reggeli lapokon, a telefonon és a rádión keresztül vannak jelen.
- **Az R2 után:** a röszkei „R2-akta” titkos. Lukács András sorsa a kánon-választástól függ (lásd „Intró”). A Köd 8 év alatt nem tűnt el. A forgalommal együtt nőtt: kamionok, tranzitutasok, vendégmunkások hozzák-viszik. A falu lakói közül többen az R2 karakterei, vagy azok hasonmásai. Az Ellenőr intézménye „Elkülönített Osztály” lett, saját telexvonallal.
- **A játékos:** Szabó Gergely százados, ügyeletes tiszt. 1978-ban fiatal tisztként **ő írta alá az R2-akta lezárását** („eljárás hiányában megszüntetve”). Most a saját hazugsága jön vissza. Az ő jelentéseiből állhat össze az ügy, vagy ezek a jelentések temethetik el újra.
  - **Miért pont ő, miért pont itt:** az Elkülönített Osztály név szerint kérte Röszkére. Ő nem tudja, miért. A végére kiderül: aki egyszer lezárta az aktát, attól azt várják, hogy újra lezárja.
  - **Család:** felesége, Szabó Gergelyné Erika, Szegeden él, a kisfiuk 6 éves. Ő a „telefon haza” hangja.
- **Visszatérő R2-szereplők:**
  - Lukács András: átkelő, határőr vagy hasonmás;
  - az Elkülönített Ellenőr, most az Osztály vezetője;
  - Dundi Dagi kölyke, aki hasonmást jelez (Dundi Dagi az R2 macskája);
  - falusiak: Kardos Ilona, Halász Mihály, a Nóvák ikrek és mások. Megöregedtek, vagy gyanúsan nem öregedtek.
- **Főcél:** túlélni 14 ügyeletet, eljárásszerűen dolgozni, és kideríteni, mi a Köd forrása. Végül dönteni: mit ír a végső jelentésbe, lezárást vagy feltárást?
- **A Köd forrása (a történet bibliája):** a határ maga. A Köd ott keletkezik, ahol embereket tudatosan hamisan átadnak, elkülönítenek, lezárnak. Minden ilyen „ÁTVÉVE” és hamisan lezárt akta táplálja, Szabó 1978-as aláírása is. Részletesen lásd „Mi a Köd”. Ezért nő a forgalommal, és ezért kell az Osztálynak egyre több átvétel. A végső jelentés így valódi tett: egy lezárás vagy egy feltárás táplálja vagy gyengíti a Ködöt.
- **Lukács igazsága:** a kánon-választástól függ. A játék elején választott R2-befejezés határozza meg, mi lett vele. Mind a 6 változatnak saját 6. éjszakás jelenete, bizonyíték-szövege és befejezés-változata van. Az `ending_sim` mind a 6 kánonnal lefut.
- **Főszálak:**
  1. *Az R2-akta.* Az akta borítója és a lezáró lap az R2 ügyelet páncélszekrényében van. A lényeg viszont hiányzik belőle, mert Lukács kivette és elrejtette. Ezek a darabok a 10 bizonyíték, és mindegyiket a „Fő küldetés” táblázatában leírt módon találod meg.
  2. *Az Osztály.* A zöld kabátos ellenőrök egyre több „ÁTVÉVE” bejegyzést kérnek. Ha megtagadod, fegyelmi jár. Ha teljesíted, a falu kiürül.
  3. *Lukács visszatér.* A 6. éjjel átkelőként jelenik meg, az iratai 1978-asok. Ember vagy hasonmás? A kánontól függ, és a döntésed (beengeded, visszaküldöd, elkülöníted) alakítja a befejezést.
- **Mellékszálak** (mindegyik 2–4 éjszakán át fut, és a reggeli lapokban vagy egy döntéssel zárul):
  - **Jugoszláv kamionsofőr (Mirko):**
    - Valódi csempész: farmer, kávé, nyugati kazetták. Semmi köze a Ködhöz. Ő az egyetlen „normális” bűnöző, emberi és vicces ellenpont.
    - Minden éjjel más rakományt hoz, a papírjai mindig rendben vannak. A trükkjei egyre ügyesebbek.
    - Zárás (12. éj): ha feltöröd a plombát és jelented, Mirkót letartóztatják; szabályos, de Kovács csalódott. Ha elengeded, Mirko búcsúzik, és Kovácsnak egy zacskó paprikamagot hagy.
  - **Csempész révész:** a Köd alatt járja át a holtágat. Kovács ismeri. Ha nem jelented fel, nyomot ad cserébe: megmondja, hol látta Lukácsot utoljára (a 3. bizonyítékhoz vezet).
  - **Dundi Dagi kölyke:** a fegyverszobában lakik. Ha eteted és figyeled, megtanulod, kire reagál. A hasonmás-jelzés így pontosabb lesz.
  - **Rádióamatőr (Szentes doktor fia, Szeged):** az R2 éjszakáinak hangjait veszi. A magnószalagjai az ügyeleti magnón lejátszhatók, de az Osztály hallgatja a vonalat.
  - **Szovjet tiszt (Volkov őrnagy) – a másik oldal Szabója:**
    - Élő ember. Átutazóban van egy olyan alakulattól, ami a nyilvántartásban nem létezik, mert felszámolták. Az iratai tökéletesek, csak a pecsét dátuma 1978. november 16.
    - A dátum a bűntudata: azon a napon ő is aláírt egy hamis lezárást a saját határán. Azóta minden iratát azzal a dátummal pecsételi, mert nem tud továbblépni.
    - 1978-ban egy szovjet határszakaszon ő zárt le egy hasonló ügyet. Az ő határán is van Köd.
    - Három találkozás alatt (6., 9., 12. éj) kiderül, hogy Lukács bizonyítékait keresi, hogy a saját Ködjét elzárhassa.
    - Ha megosztod vele a bizonyítékaidat, elmondja a kulcsot: „Nem a Ködöt kell elzárni, hanem az aktákat kinyitni.” Ő a saját határán ezt nem merte megtenni. Ez kell „A Köd elzárása” befejezéshez.
    - Ha visszaküldöd, a telex „diplomáciai incidens” miatt figyelmeztet, és az Osztály-figyelem nő.
    - Tükör: Szabó benne láthatja, mi lesz belőle, ha sosem néz szembe a saját aláírásával.
- **Helyszínek (2.5D képernyők):**
  - autópálya-átkelő fülkéje (iratpult: az R2 booth-ja, kamion- és autóforgalommal);
  - a régi 2-es átkelő romja (R2 helyszín, ködben);
  - ügyeleti szoba (telefon, telex, napló, jelentés);
  - fegyverszoba (kiadás és visszavétel);
  - figyelőtorony (távcső, szektorfények);
  - az R2 ügyelet (késői szakasz): a régi 2-es átkelő ügyeleti szobája, 1978 óta érintetlenül.
    - Tárgyai: Vida karcolása („NE NÉZZ A SZEMÉBE”), a bekapcsolt telex 1978-as parancsokkal, Lukács félbehagyott naplója, a nyitott párnázott ajtó.
    - **Itt van az eredeti R2-akta** borítója és Szabó 1978-as lezáró lapja. A tartalmát Lukács elrejtette (lásd „Fő küldetés”).
    - Az ellenőrzés elől ide rejthető a bizonyíték.
  - fogda (pince az átkelő alatt, késői szakasz):
    - Ide kerülnek az elkülönített átkelők. Az Osztály ÁTVÉVE-ként iktatja őket, és a következő ködös éjjel a Köd a nevükön szólítja őket a zárt cellából. Reggelre a cella üres.
    - A cellák üresek, a nyilvántartás szerint mind foglaltak.
    - A te döntéseid nevei is ott vannak a listán.
- **Befejezések:** 6 + 1 titkos + 1 kudarc-befejezés, a feltételeket lásd a „Befejezések – feltételek” részben.

## Intró és kánon-választás
- Az első képernyő egy írógép, 1978. november 17. Szabó Gergely hadnagy az R2-akta lezáró jelentését írja.
- A játékos tölti ki az űrlapot, ugyanazzal a legördülős rendszerrel, mint később a jelentéseket. Így az intró egyben tutorial is.
- A mezőkben választja ki, mi történt 1978-ban: Lukács sorsa, beengedett hasonmások, a falu állapota. Ez a **kánon-választás, a fikción belül**. Lehet véletlenszerűt is kérni („nem emlékszem pontosan”).
- Az utolsó mező előre ki van töltve: „eljárás hiányában megszüntetve”. Aláírás, pecsét.
- Vágás: 1986. február, éjszaka, autópálya, köd. Szabó százados megérkezik Röszkére.

## Döntések a fülkében (az R2 három döntése, az új szabályokkal)
| Döntés | Ha ember | Ha hasonmás |
|---|---|---|
| **Beengedés** | Hazatér, a Köd fogy | Valaki kicserélődik a faluban, a Köd nő |
| **Visszaküldés** | Bent ragad a Ködben, de nincs áldozat; később újranyitható | Rendben |
| **Elkülönítés** | A fogdába kerül, az Osztály ÁTVÉVE-ként iktatja. A Köd nő (az Osztály tudatosan hamisan zárja le), az Osztály-figyelem csökken | Csak az Osztály-figyelem csökken |

## Segítség és jegyzetek
- **Tippek csak a fikción belül:** Kovács megjegyzései, a szabálylap és Szabó jegyzetfüzete adják. Külön tippablak nincs.
- **Szabó jegyzetfüzete:**
  - Automatikusan, Szabó kézírásával rögzíti a fontos tényeket, nyomokat, neveket és nyitott kérdéseket.
  - 14 éjszakánál ez kell, hogy semmit ne kelljen fejben tartani.
  - A bizonyítékfal mellett a második nyomozóeszköz.
  - Felelős: 4. ágens (`notebook.gd`), a bejegyzéseket az 1. ágens írja.

## Átkelők és tempó
- Éjszakánként 4–6 átkelő, növekvő számban. Ez kevesebb, mint az R2 kvótája, mert sok más tennivaló is van.
- Összesen kb. 60–70 átkelés, kb. 45 egyedi szereplővel. A visszatérők (Mirko, Volkov, Halász, Tücsök, a Kórus) többször is jönnek.

## Teljesítmények (achievementek)
- Teljes lista, kb. 25 darab, az R2 `endings.json` mintájára `user://achievements.json`-ban. Néhány példa:
  - „Soha nem hazudtál”;
  - „Mind a 10 bizonyíték”;
  - „Visszaintegettél” (minden éjjel, amióta a torony nyitva van);
  - „Ne nézz a szemébe” (a 13. éjjel nem nyitod ki az ajtót);
  - „Gergő” (Kovács a keresztneveden szólít);
  - „Egy nyúl” (Fokost rossz szektorba küldöd);
  - „Kétezer fölött” (Tücsök a te éjszakádon számol tovább);
  - mind a 8 befejezés.
- Archívum menü: elért befejezések, megtalált bizonyítékok, felfedezett easter eggek.
- Felelős: 6. ágens (`achievements.gd`, `data/achievements.json`).

## Rendszer-gerinc (minden mechanika ide fut be)
**Egy éjszaka menete (core loop):**
1. **19:00 – Szolgálatátvétel:** telex, szabálylap, fegyverkiadás.
2. **Fülke:** átkelők az R2 rendszerével, közben események: riasztás, ami tornyot vagy Fokost von maga után; telefon; anomália.
3. **Nyomozás:** amikor Kovács átveszi a pultot, a játékos elmehet (R2 ügyelet, fogda, bizonyítékfal, szabotázs). Időnyomás nincs; az ár az, hogy távollétében Kovács nem látja a finom jeleket.
4. **05:00–06:00 – Lezárás:** jelentések, fegyver-visszavétel, aláírás.
5. **Reggel:** reggeli lapok vagy Osztály-ellenőrzés, a döntések következményei.

**Négy tartós mérő** (a `dread` mellett, ami rövid távú, éjszakán belüli):
| Mérő | Mit jelent | Mi növeli | Mi csökkenti | Hol látszik |
|---|---|---|---|---|
| **Köd-szint** | A határ „étvágya” | ÁTVÉVE-kérés teljesítése, lezáró/hamis jelentés, beengedett hasonmás | Feltáró igaz jelentés, kiszabadított ember, megtalált bizonyíték | A torony panorámája (eszkaláció/deszkaláció), a köd sűrűsége mindenhol |
| **Osztály-figyelem** | Mennyire gyanúsít az Osztály | Igaz anomália-jelentés, lebukott szabotázs, megtagadott átvétel | Teljesített átvétel, szabályos csend | Ellenőrzések gyakorisága, lehallgatott telefon |
| **Fegyelmi fokozat** | Szabó szolgálati helyzete | Szabályszegés, lebukott hazugság | Elévülés (2 hibátlan éj), önbevallás | Reggeli értékelés |
| **Kovács-bizalom** | Kovács hűsége | Igazmondás neki, közös cigi vagy tea, kiállás az emberekért | Hazugság neki | Megszólítás („Gergő”), fedezés, Vida lapjai |

**Alaptétel:** a Köd-szint és az Osztály-figyelem ellentétesen mozog. Ami az Osztálynak jó (átvétel, lezárás), az a Ködöt táplálja. Ami a Ködöt gyengíti (feltárás), az az Osztály figyelmét hívja ki. Ez a játék központi feszültsége, és ez magyarázza a hazugság, az igazság és a szabotázs értelmét.

## Történetív – 14 éjszaka
**I. felvonás – Beilleszkedés (1–4. éj)**
- **1. éj:** az első szolgálat; csak fülke és jelentés. Kardos Ilona átkel, és nem öregedett. A tanulóéjszaka.
- **2. éj:** fegyverszoba, Kovács bemutatkozik, hidegen. Mellékesen megemlíti a régi 2-es ügyeletet. Mirko első fuvarja.
- **3. éj:** a torony megnyílik. A holtágnál először áll egy alak. Fényképező.
- **4. éj:** az első Osztály-ellenőrzés reggel. Az első „ÁTVÉVE”-kérés telexen. Fordulópont: teljesíted vagy nem?

**II. felvonás – Nyomozás (5–9. éj)**
- **5. éj:** Fokos 2511 és a rádió. Az „R2 frekvencia” először szól. Megjelenik a fegyverkönyv-anomália (4. bizonyíték nyoma).
- **6. éj:** Lukács megérkezik; a jelenet a kánontól függ. A szovjet tiszt első átkelése.
- **7. éj:** az R2 ügyelet megnyílik: Lukács naplójának utolsó oldala és az R2-akta (1–2. bizonyíték). A bizonyítékfal is ekkor nyílik.
- **8. éj:** telefon és magnó, Lukács hangja (5.). A révész nyoma a toronyhoz (3.). Ferike először jön a fülke ablakához.
- **9. éj:** a második ellenőrzés. A fogda megnyílik (7.). Az Osztály emeli az átvételi kvótát. Középpont: Szabó rájön, hogy a saját 1978-as aláírása is a Ködöt táplálja.

**III. felvonás – Lezárás vagy feltárás (10–14. éj)**
- **10. éj:** szabotázs lehetősége. Ferike átkel, 15 évesen, és mondja a számot. Szabó odaadhatja neki az ólomkatonát.
- **11. éj:** Postás Kálmán hozza Lukács anyjának levelét (10.). Magas bizalomnál Szabó bevallja Kovácsnak az 1978-as aláírást, és Kovács átadja Vida lapjait (9.).
- **12. éj:** a régi telex kiadja az 1978. november 16-i szalagot (6.). A Köd eléri az autópályát.
- **13. éj:** az utolsó ellenőrzés. Az Osztály felajánlja Szabónak a tagságot.
- **14. éj:** a végső jelentés (lezárás vagy feltárás), az esetleges újrafelvételi kérelmek és a szabotázs. A befejezés.

A Köd-térkép (8.) az 5. éjtől bármikor előkerülhet Fokos jelentéseiből.

## Mi a Köd – definíció (az írók és a kód közös szabálykönyve)
**Egy mondatban:** a Köd azoknak az embereknek a gyűjtőhelye, akiket papíron, tudatosan hamisan eltüntettek. Akiket „ÁTVÉVE”, „ELTŰNTNEK NYILVÁNÍTVA” vagy „LEZÁRVA” bejegyzéssel töröltek, nem haltak meg, csak se bent, se kint nincsenek. A Köd belőlük áll.

**Hogyan jelent meg (eredet): 1977. október 30., Tanya 112.**
- Röszke határában leégett a Tanya 112. Bodó András és a felesége eltűnt; a kisfiuk, Ferike („Tücsök”) túlélte.
- A tűzről nem lett rendes vizsgálat. A tanya a határsávban állt, és egy vizsgálat kérdéseket vetett volna fel a határőrség felé. Molnár őrnagy (az R2 szereplője) még aznap éjjel aláírta: „ELTŰNTNEK NYILVÁNÍTVA, az ügy lezárva”. Tudta, hogy nem igaz: senki nem kereste őket.
- Másnap este jött az első Köd a holtág felől. Benne volt Bodóné, aki a férjét kereste. Ferike ezerig számolt, ahogy az anyja kérte.
- Ez az első, **tudatosan hamis lezárás**. Előtte is zártak le ügyeket a határon, de nem így: ez volt az első, amelynél az aláíró tudta, hogy az emberek nincsenek se halva, se megtalálva, és mégis lezárta.
- A Bodó-ügy aktája az R2-akta legelső lapja (2. bizonyíték). Molnár aláírása Szabóé fölött áll: Szabó 1978-as lezárása már a második volt ugyanabban az aktában.

**Szabályok** (ezekhez minden szöveg és mechanika igazodik):
1. **Hol van:** csak határon, ott, ahol embereket nyilvántartásba vesznek, átadnak, kiléptetnek. Röszkén azért erős, mert itt évtizedek óta átjáró van, és sok ügyet zártak le.
2. **Mikor:** minden este megérkezik a holtág felől. Kovács jelenti be („Itt van, százados elvtárs.”). Hajnalban visszahúzódik.
3. **Mit csinál:** a benne rekedteket a fülkéhez tolja. Az igaziak vissza akarnak jönni, ezért az átkelők között vannak.
4. **A hasonmás:** egy másik rekedt ember, aki egy másik rekedt alakját viselve próbál kijutni. Részletesen lásd lent.
5. **Kicserélés:** egy embernek egy helye van. Ha a hasonmás valaki más alakjában bejut, az igazi a Ködben marad, mert a helyét elfoglalták. Ez a „kicserélt falu”.
6. **Mitől nő:** minden **tudatosan hamis** lezárástól, átvételtől és hamis jelentéstől. A szabályos, igaz ügyintézés nem táplálja; csak az, amikor valaki aláír valamit, amiről tudja, hogy nem igaz. Ez a Köd-szint.
7. **Mitől fogy:** minden újranyitott ügytől, igaz jelentéstől és visszaléptetett embertől.
8. **Hogyan kerülnek be az emberek – két út:**
   - **Elviszik:** akinek az ügyét hamisan lezárták, a következő ködös éjjel hallja, ahogy a holtág felől a nevén szólítják, és besétál. Ezért üresek a fogda zárt cellái.
   - **Utánamennek:** aki a szerettét keresi, önként megy be (Bodóné, Vida). Nekik nincs ügyük.
9. **Hogyan lehet küzdeni ellene:**
   - **Újranyitás:** akinek az ügyét hivatalosan, igazan újranyitották, azt a Köd nem tudja visszatartani (lásd „A Köd elzárása”).
   - **Igaz eltűnési bejelentés:** akinek nincs ügye, mert önként ment, annak ügyet lehet *teremteni*. Ha valaki, aki szereti és tudja az igazat, igaz eltűnési bejelentést tesz és aláírja, az ügy létrejön, és onnantól újranyitható.
     - Vidáért Kovács teheti meg, ha a bizalma magas, és a gyásza lezárult (Vida lapjai, Szabó vallomása után).
     - Bodónéért Ferike teheti meg, ha az R2-ben beengedték, vagy Szabó, ha meghallgatta Ferikét.
     - Ugyanaz az erő, ami elviszi őket (az aláírás), igazul hozza vissza őket.
   - **A név:** akit a holtág felől szólítanak, azt egy élő ember hangja visszatarthatja. Ha egy fogdában lévő átvettel azon az éjjelen beszélsz, és a valódi nevén szólítod (amit a bizonyítékokból tudsz), aznap nem sétál be. Ez nem időzített feladat: a fogdába bármikor lemehetsz, és ott maradhatsz, ameddig akarsz.
   - **Amit nem tud:** nem tud elvinni senkit, akinek igaz ügye van, és nem tud visszatartani senkit, akinek az ügyét igazan újranyitották.

**A hasonmás – mi ez, és mit akar:**
- **Mi:**
  - Egy ember, aki régóta a Ködben rekedt, és akinek az ügyét soha senki nem nyitja újra.
  - Az állott időben lassan elfelejti a saját nevét, aztán az arcát is.
  - Hogy kijusson, felveszi egy másik rekedt ember alakját, akit odabent megismert.
- **A célja: kijutni, bármi áron.** Nem gonosz és nem vadászik. Élni akar újra, és tudja, hogy a saját neve alatt soha nem engedik ki, mert már nem emlékszik rá.
- **Az árulkodó jelek ebből következnek** (az R2 jelei mind maradnak):
  - a Köd hidege benne marad: a lehelete nem látszik, és az UV alatt száraz;
  - az árnyéka nem illik az alakhoz, mert az alak nem az övé;
  - csak azt tudja a másikról, amit a Ködben látott és hallott tőle, ezért a részletekben téved (a dió száma, a szeme színe, egy becenév);
  - túl gondosan utánoz: a Kórus hasonmása tisztán énekel, mert a másikat tökéletesen akarja hozni. Az élő ember hamis.
- **Ha bejutott:**
  - Annak az életét éli, akinek az alakját viseli. Görcsösen ügyel, hogy ne bukjon le.
  - Az alak abban a pillanatban fagyott meg, amikor felvette, ezért nem öregszik. Ezért nem öregedtek Kardos Ilonáék 1978 óta.
  - Az ismétlődő mondatai („Ugye, hogy jó itthon, fiam?”) azok, amiket az igazitól hallott, és amikbe kapaszkodik.
- **A kár:** amíg a hasonmás az alakot viseli, az igazi a Ködben marad. A hasonmás ezt tudja, és a túlélést választja. Karakterenként más, hogyan viseli: van, akit gyötör, van, aki már nem érez semmit. A szövegekben ez az emberi oldaluk.
- **Miért szereti az Osztály:**
  - A hasonmás a legengedelmesebb állampolgár: hálás, csendes, soha nem kérdez, mert fél, hogy visszaküldik.
  - Az Osztálynak a „kicserélt falu” nem katasztrófa, hanem rend. Ez az Osztály valódi motivációja, és ez teszi a hazugságot és a szabotázst erkölcsi kérdéssé.
- **Az Ellenőr:**
  - A legrégebben rekedt ember. Annyira elfelejtette magát, hogy már nem egy ember alakját viseli, hanem egy hivatalét: az egyenruhát, a pecsétet, a szabályzatot.
  - Ezért beszél csak paragrafusokban, és ezért nem lehet a szemébe nézni: nincs mögötte arc, csak az, amit elfelejtett.
  - Több hasonmást akar, mert csak egy olyan határon érzi magát otthon, ahol mindenki olyan, mint ő.

**A Köd belülről:**
- Irattár, ahol áll az idő. A benne rekedtek nem öregszenek, és mindenre emlékeznek.
- Kifelé csak írással és vezetéken át érnek el:
  - ami róluk le van írva, az felbukkanhat átkelők papírjai között (cetlik);
  - a telefon- és telexvonalon beszélni tudnak.
- Ezért üzen Lukács cetlikkel, telefonon („Kettes”) és rádión.

**A rekedtek jelei (rádió és anomáliák) – csendes, nem ijesztő:**
- A rekedtek minden üzenethordozón át kinyúlhatnak: írás, vezeték, rádió. Ezért üzenhet Lukács rádión is.
- Amikor a Köd közel van, a rekedtek közelsége apró, inkább szomorú, mint ijesztő jelekben látszik:
  - egy fénykép hátterében halványan ott áll valaki, aki nem volt ott;
  - a rádióban egy pillanatra egy régi dal szól, amit valaki szeretett;
  - meleg tea áll a pulton, amit senki nem főzött;
  - a telefon egyszer kicsörög, és a vonalban csak csend és lélegzet van;
  - a hősugárzó magától kigyullad, mintha valaki fázna.
- Ezek nem támadások, hanem jelenlét: a rekedtek emlékeztetnek, hogy ott vannak. Minél magasabb a `dread`, annál gyakoribbak, de soha nem agresszívak.

**Miért ember mindig Kovács:**
- 14 év alatt egyetlen hamis papírt sem írt alá. Inkább azt mondja: „Ezt nem mondhatom el.”
- A Ködnek nincs rajta foga. Ő a játék erkölcsi mércéje.

**Szereplők 1978 és 1986 között:**
- **Szabó:** az aláírásért előléptették. 1979-ben soron kívül főhadnagy lett, 1983-ban százados, egy csendes nyugati határszakaszon. Tudja, hogy az előléptetés a hallgatás ára volt; ez a bűntudata. Az Osztály ezzel tartja kézben: „Mi tettük oda, ahol van.”
- **Erika:** nem tud az 1978-as aláírásról. A telefonbeszélgetésekben Szabó elmondhatja neki, de a lehallgatott vonalon az Osztály is hallja. Ez választás, következménnyel: nő az Osztály-figyelem, Erika viszont mellé áll.
- **Ferike (Tücsök):** ha az R2-ben beengedték, egy szegedi gyermekotthonban él, és lakatosnak tanul. Minden héten kijár a röszkei holtághoz. Most egy iskolai kiránduláson kel át Jugoszláviába. Ha az R2-ben visszaküldték, a Ködben rekedt; ilyenkor a fináléban az ő neve is a névsoron van.
- **Lukács Erzsébet:** él Szegeden, és várja a fiát. Minden évben ír a 2-es átkelőre; a leveleit „címzett ismeretlen” bélyegzővel küldik vissza. Postás Kálmán az 1978-as, soha kézbe nem adott elsőt hozza el. Telefonon fel lehet hívni. A befejezésekben ő is szerepel az epilógusban.

**Akik visszatérnek:**
- Öregedetlenül jönnek vissza, mert bent állt az idő. Bodóné 1977-es arccal lép be, miközben a fia, Ferike már 15 éves.
- Ez kegyetlen, de a szabályból következik. Az epilógusok ezt nem kenik el.

**Az ÁTVÉVE-névsor:** kb. 40 név 1977 óta: az R2 átvettjei, falusiak, átutazók. A fináléban egyenként kezelhető, de súlyos szám.

**Más határok:** Köd más határokon is van. Volkov határán, és az Osztálynak is vannak más fiókjai. Ez csak utalás szintjén jelenik meg, a játék Röszkén marad.

**Újranyitás és hasonmás:**
- Egy embernek egy helye van. Ha az igazit hivatalosan visszaléptetik, a hasonmás reggelre elveszti a kölcsönvett alakot, és visszakerül a Ködbe, név nélkül.
- Ez a Köd elzárásának keserű része: a névtelenek odabent maradnak. Az ő ügyüket nem lehet újranyitni, és eltűnési bejelentést sem tehet értük senki, mert senki nem tudja, kik voltak.

**Az Osztály és az Ellenőr:**
- **Az Ellenőr eredete:** a Köd Röszkén 1977-ben kezdődött, de máshol régebben is volt, Volkov határán is. Az Ellenőr onnan jött: évtizedek óta rekedt ember, aki már egy hivatal alakját viseli. 1978-ban érkezett Röszkére, és vele együtt jött létre az Osztály röszkei kirendeltsége.
- Az Elkülönített Osztály 1978 után jött létre a Köd kezelésére. Úgy hiszik, ha etetik (átvételekkel), csendben marad. Valójában ettől nő.
- **Az Osztály soha nem viszi be senkit a Ködbe, és nem is nyúl hozzá.** Csak papírt ír alá: ÁTVÉVE-ként iktat, tudva, hogy hamis. A többit a Köd végzi, a következő ködös éjjel a nevén szólítja az embert.
- Az Osztály kocsijai éjjel a fogdához járnak. Nem embereket visznek, hanem iktatnak, és elviszik az átvettek iratait: személyit, fényképet, leveleket. Így nehezebb később bizonyítani, kik voltak. Ezért fontos a 7. bizonyíték (a priccs alá karcolt névsor).
- Az Osztály emberei ezzel nyugtatják magukat: „Mi csak aláírunk.” Ugyanazzal, amivel Szabó 1978-ban. Ez a játék vádja.
- Az Ellenőr a legrégebben rekedt ember, aki már egy hivatal alakját viseli (lásd fent).

**Érzékszervi leírás** (látvány és hang):
- A szaga iszap és nedves papír.
- A hangja halk zizegés, mintha lapoznának, és távoli telexkattogás.
- A színe hideg, zöldesszürke; a nátriumlámpa fényét elnyeli.
- Nem gomolyog, hanem rétegekben áll, mint az egymásra rakott iratok.

**Írási szabály:** a szereplők soha nem magyarázzák el a Ködöt. A játékos a szabályokat a jelekből, a bizonyítékokból és Volkov szavaiból rakja össze. Ez a szakasz csak a fejlesztőknek szól.

## A Köd elzárása – hogyan működik
**A szabály a világban:** akit a határ „ÁTVÉVE” bejegyzéssel lezárt ügyként kezel, az a Ködbe kerül. A Köd ezekből az emberekből áll. Kihozni csak úgy lehet, ahogy bekerültek: papíron. Az ügyüket hivatalosan újra kell nyitni.

**Miért Szabóval kezdődik:** az összes „ÁTVÉVE” ügy 1978 óta az R2-akta számán fut, és azt az aktát Szabó zárta le. Amíg az ő lezárása érvényes, a többi ügyet sem lehet újranyitni. Ezért az első lépés mindig Szabó saját aktája.

**Hogyan csinálod (a játék saját papírmunkájával, nem varázslattal):**
1. **Újrafelvételi kérelmek** (az ügyeleti szobában, a jelentés-űrlappal azonos legördülős rendszerrel):
   - Az első kérelem az R2-aktáé: „Az 1978. évi lezárás téves volt, a lezárást visszavonom.” Csatolni kell hozzá az R2-aktát (2. bizonyíték) és Lukács naplóját (1.).
   - Utána minden „ÁTVÉVE” névhez külön kérelem jár az ÁTVÉVE-névsorból (7.), a hozzá tartozó bizonyítékkal: fotó, szalag, telex, térkép, Vida lapjai.
   - Akihez nincs bizonyíték, annak a kérelme nem adható be.
2. **Iktatás:**
   - A Ködre nem az hat, hogy valaki Szegeden elolvassa a kérelmet. Az hat, hogy egy igaz, aláírt, bizonyítékkal alátámasztott újranyitás hivatalosan iktatva legyen, ahogy 1977-ben egy hamis lezárás indította el az egészet.
   - A kérelmeket az ügyeleti naplóba iktatod, és telexen elküldöd Szegedre.
   - Szeged tud a Ködről és hallgat, ezért ettől nem fog cselekedni. Az Osztály viszont a saját vonalán „ÉRVÉNYTELENÍTVE” választ küldene, és az megsemmisítené az iktatást. (Ez történeti szabály, nem időkorlát: a játékos annyi ideig tölti ki a kérelmeket, ameddig akarja.)
   - Ezért aznap éjjel el kell vágni az Osztály vonalát (szabotázs), hogy a kérelmek érvényben maradjanak.
3. **Visszaléptetés a 2-es átkelőn:**
   - Akinek a kérelme átment, az a régi 2-es átkelőn tér vissza, a Köd felől, átkelőként.
   - Szabó az R2 fülkéjében, az R2 rendszerével (iratok, lehelet, árnyék) ellenőrzi és lépteti be őket.
   - Ez az R2 fordítottja: akkor kiengedni nem volt szabad, most beengedni kell.
   - Hasonmás is jöhet a sorban, ezért itt is dönteni kell.

**Előfeltételek:**
- A 2-es átkelő fülkéje a 14. éjjel csak akkor nyílik meg, ha a Köd-szint alacsony.
- Volkov őrnagy kulcsa ez: „Nem a Ködöt kell elzárni, hanem az aktákat kinyitni.”

**Az ára:**
- **Szabó karrierje:** az első kérelem egyben beismerés, hogy 1978-ban hamis lezárást írt alá. Reggel fegyelmi és leszerelés jön.
- **Akit önként ment, csak akkor jön vissza, ha ügyet teremtettek neki.** Vida csak akkor, ha Kovács igaz eltűnési bejelentést tett érte (magas bizalom kell hozzá). Bodóné csak akkor, ha Ferike vagy Szabó megtette. Ha nem, ők bent maradnak. Ez nem önkényes, hanem a szabályból következik, és a játékos tettein múlik.
- A nem öregedő falusiak (1978-as hasonmások) elveszítik a kölcsönvett alakot, és név nélkül visszakerülnek a Ködbe. Helyettük az igaziak jönnek vissza a 2-es átkelőn, öregedetlenül.

**Ha nem sikerül teljesen:**
- Annyi ember jön vissza, ahány kérelem átment. Ha nem minden ember jön vissza, akkor is van befejezés, csak részleges: a Köd gyengül, de megmarad.
- Ha a Szabó-kérelem hiányzik, a többit nem lehet beadni, és a játék a többi befejezés egyikébe fordul.

Ezzel a Tücsök-féle „nincs híd” utalás és a híd-jelenet kikerül. A helyszín a 2-es átkelő, ami a sorozat szíve.

## Befejezések – feltételek
| Befejezés | Feltétel (fő) |
|---|---|
| Szabályos jelentés – áthelyezés, a Köd veled jön | Lezáró végső jelentés, kevés bizonyíték (kevesebb mint 4) |
| Az Osztály tagja leszel | Lezáró végső jelentés, magas átvétel-teljesítés, a 13. éjjel elfogadott tagság, vagy kinyitod a párnázott ajtót és az Ellenőr szemébe nézel |
| Röszke kicserélve | A Köd-szint eléri a maximumot (bármely úton) |
| Kiszivárogtatás – eltűnés | Legalább 7 bizonyíték, feltáró végső jelentés, és a másolata a rádióamatőrhöz kerül; magas Osztály-figyelem |
| Lukács kiszabadítása | Minden kánonban elérhető. Ha a kánon szerint ÁTVÉVE lett: az 5. és a 6. bizonyíték és a Lukács-kérelem. Ha önként ment: az anyja igaz eltűnési bejelentése (lásd „Lukács visszahozása”). Mindkét esetben szabotázs (fogda vagy szektor) a 14. éjjel |
| A Köd elzárása | Az R2-akta újrafelvételi kérelme beadva, legalább 1 további névhez kérelem, alacsony Köd-szint, telexvonal-szabotázs a 14. éjjel. Teljes változat: az ÁTVÉVE-névsor minden nevéhez kérelem (mind a 10 bizonyíték kell hozzá) |
| Titkos: „Tücsök abbahagyja” | A legteljesebb jó vég, rejtett feltétellel: minden toronyéjszakán visszaintegettél Bodónénak, ügyet teremtettél neki (Ferike vagy Szabó bejelentésével), és a Köd elzárása sikerült. Hajnalban Bodóné átlép a 2-es átkelőn, Ferike várja a sorompónál, és átadja neki az ólomkatonát (Szabó a 10. éjjel vagy a finálé után odaadta Ferikének). Ferike abbahagyja a számolást. |

- Minden befejezés mind a 6 kánonnal elérhető, Lukács kiszabadítása is. Az `ending_sim` a 6 kánon × 8 befejezés (6 + titkos + kudarc) mátrixot automatikusan ellenőrzi.
- Kudarc-befejezés: a fegyelmi skála végén „ÁTVÉVE”. Ez nem game over-képernyő, hanem saját befejezés: Szabó neve a fogda listáján.

## Lezárt szálak (a történet bibliája)
- **Vida Ferenc:** 1978. november 3-án önként ment át a Ködön, hogy megkeresse a forrását. A naplólapjai (9. bizonyíték) ezt írják le, és ezek adják az első bizonyítékot arra, hogy a forrás maga a határ. Kovács, amikor átadja őket, cinikusan megjegyzi: „Így számíthat a társára az ember. Ekkora felelőtlenséget, ráadásul egyedül.” Ez az ő gyászának zárása. Ha ezután a bizalma magas, Kovács a 13. éjjel igaz eltűnési bejelentést tesz Vidáért, így Vida a fináléban visszatérhet. Ez Kovács ívének csúcspontja: ő, aki soha nem írt alá hamisat, most egy igazat ír alá.
- **Az Elkülönített Ellenőr:**
  - Egyszer találkozol vele, a 13. éjjel. Ő ajánlja fel a tagságot.
  - Az arcát nem látod, csak a párnázott ajtón át hallod.
  - Az R2 „NE NÉZZ A SZEMÉBE” szabálya itt dől el: ha kinyitod az ajtót és ránézel, az az Osztály-tagság befejezéséhez vezet.
- **A nem öregedő falusiak:**
  - Kardos Ilona és a többiek az R2 éjszakáin beengedett hasonmások. A kánon-választás dönti el, kik.
  - Zárás: „A Köd elzárása” után elveszítik a kölcsönvett alakot, és az igaziak jönnek vissza helyettük, öregedetlenül. A „Röszke kicserélve” befejezésben ők maradnak.
- **Dundi Dagi kölyke:**
  - Kovács hozta. A 2-es átkelő romjainál találta, ahol Dundi Dagi 1978 után tovább élt. Ez Kovács kötése Vidához.
  - Zárás: Kovácsnál marad, minden befejezésben.
- **Molnár őrnagy:** az R2 szereplője, ő írta alá 1977-ben a Bodó-ügy hamis lezárását, ez volt az első Köd. 1979-ben nyugdíjba ment, 1984-ben meghalt. Az aláírása az R2-akta legelső lapján áll. Zárás: „A Köd elzárása” végén a Bodó-ügy is újranyílik. Az első név, aki visszatér a 2-es átkelőn, Bodó András felesége. Ha Tücsök beengedett ember, reggel ő várja a sorompónál.
- **Volkov őrnagy, Mirko, Lukács üzenetei:** lásd a mellékszálakat és a „Lukács üzenetei” részt.
- **Tücsök:** a 10. éjjel átkel, és mondja a számot. Zárás: a jó befejezésekben a reggeli lapon „abbahagyja a számolást, és int”. Ez az R2 mondata, és most Szabónak szól.
- **Lukács anyjának levele (10. bizonyíték):** Lukács Erzsébet 1978-ban ezt írta a fiának: „Ha egyszer valaki a te arcoddal jön haza, megkérdezem tőle, mit hoztál nekem a szegedi vásárból. Te tudod.” A levél egy kérdést ad a játékosnak, amivel a 6. éjjel vagy a fináléban eldöntheti, hogy az érkező Lukács-alak tényleg ő-e. Ez a kánon-változatok érzelmi zárása.
- **Rádióamatőr (Szentes doktor fia):** ő a kiszivárogtatás csatornája. Ha neki adod a jelentés másolatát, a „Kiszivárogtatás” befejezés nyílik meg. Ha nem, a 13. éjjel az Osztály lefoglalja a felszerelését, és a reggeli lap közli.
- **Csempész révész:** a 8. éjjel adja a nyomot. Zárás: a 11. éjjel utoljára evez át. Ha a Köd-szint magas, nem tér vissza, és csak a csónakja sodródik a holtágon (a toronyból látszik). Ha alacsony, Kovácsnak üzen, hogy átért.
- **Fokos 2511 (Dezső és Péter):** zárás a 14. éjjel. Utoljára jelentkeznek, és most először egyetértenek valamiben. Hogy miben, azt a befejezés dönti el.
- **Erika:** a „telefon haza” szál. A befejezésekben Erika reggeli telefonja zár: hazavár, nem veszi fel, vagy olyan hangon szól, ami már nem az övé (Röszke kicserélve).

- **Szeged tud, és hallgat:**
  - A szegedi parancsnokság tud a Ködről és az Osztályról, és hallgat. Kényelmesebb így.
  - Egy feltáró jelentés Szegeden „ad acta” kerül, ha nincs más csatorna. Ezért kell a rádióamatőr a kiszivárogtatáshoz, és ezért hat a Ködre az iktatás maga, nem Szeged válasza.
  - A „Szabályos jelentés” befejezésben Szeged dicséretet küld. Ez a legkeserűbb mondat a játékban.
- **A végső jelentés:**
  - Mindig a szegedi parancsnokságnak szól, szabályos szolgálati úton.
  - A döntés a tartalom:
    - lezáró: „eljárás hiányában megszüntetve”, ahogy 1978-ban;
    - feltáró: a bizonyítékokkal.
  - A befejezéseket a tartalom és az aznap éjjeli tettek együtt döntik el: másolat a rádióamatőrnek, szabotázs, újrafelvételi kérelmek.
- **Szabó vallomása:**
  - A 11. éj körül, magas Kovács-bizalomnál, egy közös cigi közben Szabó bevallja Kovácsnak, hogy ő írta alá 1978-ban.
  - Kovács hosszú csend után ennyit mond: „Tudom, Gergő. Azt nem tudtam, hogy bánod.”
  - Ez nyitja meg Vida lapjait (9. bizonyíték). Ez Szabó érzelmi fordulópontja.
- **Halász Mihály:**
  - A toronyból éjjelente látod, ahogy a Ködben halászik a holtágon.
  - Három éjszakán át átkel, egyre kevesebb hallal, egyre több nedves irattal. Ezek a hálójába akadt ÁTVÉVE-papírok.
  - Zárás: a Köd-szinttől függően vagy elhagyja a holtágat („nincs itt már hal”), vagy egy éjjel a csónakja üresen jön vissza.
- **A Kórus (Tóth Ági, Bence, Csilla):**
  - Most kántorok a röszkei templomban, és együtt kelnek át egy szegedi fellépésre.
  - Az R2 énekpróbájának tükre: az egyik hamisan énekel (élő), az egyik tökéletesen (hasonmás, ha a kánon szerint az lett).
  - Zárás: a jó befejezésekben a reggeli lapon „mindhárom szólam hamis” – vagyis mind élnek. A rosszban „egy szólam hiányzik”, az R2 mondata.

**Szabály:** minden új szereplőnek, tárgynak és rejtélynek legyen zárása ebben a listában. Ha nincs, az 1. ágens nem írhatja bele a tartalomba. A 6. ágens validátora ellenőrzi: minden `thread_id`-hoz tartoznia kell egy `closure` bejegyzésnek.

## Bizonyítékfal – működés
- **Hol:** az ügyeleti szoba falán, parafatábla a 7. éjtől.
- **Mi kerül rá:** a 10 bizonyíték, a fotók, Lukács cetlijei, Fokos 2511 jelentései, Kovács rendszám-füzetének lapjai.
- **Összekötés (mobilon is kényelmes):**
  - Megérinted az egyik darabot, aztán a másikat, és piros fonal köti össze őket.
  - Közelíteni csippentéssel lehet.
  - Időnyomás nincs.
- **Helyes kapcsolat:**
  - A kapcsolatok előre definiáltak (`data/evidence_links.json`).
  - Egy helyes kapcsolatból **következtetés-kártya** lesz Szabó kézírásával, és bekerül a jegyzetfüzetbe is.
- **Mit ad egy következtetés:**
  - új kérdést a párbeszédekben (például Kovácsnak vagy Lukácsnak);
  - új, feltáró opciót a jelentés-űrlapon;
  - egy név újrafelvételi kérelmét a fináléhoz.
- **Hibás kapcsolat:** nincs büntetés, helyette humor.
  - Szabó megpróbál valami kapcsolatot kitalálni a két darab között. Egyre erőltetettebb, vicces gondolatmenet, ami a végén mindig összeomlik.
  - Példa (Mirko kávéja + Vida lapjai): „Vida szerette a kávét… Mirko kávét hoz… Vida Mirkónál van? Nem. Mirko 1978-ban tizenkilenc éves volt, és Belgrádban focizott.”
  - A fonal ilyenkor lelóg, és a margón ott marad egy áthúzott jegyzet.
  - A gyakori párosításoknak saját poénja van, a többi néhány általános sablonból áll össze (`data/evidence_jokes.json`).
  - A futó poénok (Fokos nyula, Kovács paprikája) itt is visszatérnek.
  - Bármikor újrapróbálható, időnyomás nincs.
- **Fő következtetések** (kb. 8, ezek vezetnek a fináléhoz):
  1. Bodó-ügy lapja (2.) és Tücsök vallomása → „1977-ben kezdődött, Molnár hamis lezárásával.”
  2. R2-akta (2.) és ÁTVÉVE-névsor (7.) → „Minden átvétel az R2-akta számán fut. Előbb a sajátomat kell újranyitni.”
  3. Fegyverkönyv-lap (4.) és egy cetli → „Lukács kézírása. A cetliket ő küldi.” Ettől kezdve Lukács üzenetei egyértelműen az övéi.
  4. Negatívok (3.) és a te fotóid → „Ezek az arcok 1978 óta nem változtak.” Megmutatja, kik a falu hasonmásai.
  5. Köd-térkép (8.) és Vida lapjai (9.) → „A Köd ott sűrűbb, ahol hamisan zártak le. A forrás a határ.”
  6. Telexszalag (6.) és magnószalag (5.) → „Lukácsot 1978. november 16-án vették át.” Ez a Lukács-kérelem alapja.
  7. Anyai levél (10.) és magnószalag (5.) → a vásári kérdés: ezzel tesztelheted a Lukács-alakot.
  8. Volkov szavai és a 2. következtetés → „Nem elzárni kell. Kinyitni.” A finálé kulcsa.
- **Elkobzás az ellenőrzésen:** az Osztály a falon lévő darabokat elviheti. A következtetések a jegyzetfüzetben megmaradnak, de az újrafelvételi kérelemhez az eredeti darab kell. Ezért éri meg a fontosakat az R2 ügyeletben tartani. Ez nem időnyomás, hanem döntés: mit hagysz a falon (ahol össze tudod kötni), és mit rejtesz el.
- **Felelős:** 4. ágens (`evidence_wall.gd`), 1. ágens (következtetés-szövegek), 6. ágens (validátor: minden finálé-kérelemhez vezessen elérhető kapcsolat).

## Lukács visszahozása
Lukács minden kánonban visszahozható, csak az út más:
- **Ha a kánon szerint ÁTVÉVE lett** (köztük az R2 „új ellenőr” befejezése is, ahol a neve mellé hamisan „ELKÜLÖNÍTETT ELLENŐR” került): az ügye újranyitható. Kell hozzá a telexszalag (6.) és a magnószalag (5.), vagyis az a 6. következtetés, hogy „Lukácsot 1978. november 16-án vették át”.
- **Ha a kánon szerint önként ment be** (Vida után): ügyet kell teremteni neki. Ezt az anyja, Lukács Erzsébet teheti meg igaz eltűnési bejelentéssel. Ehhez Szabónak fel kell hívnia, és el kell mondania neki az igazat, köztük azt, hogy 1978-ban ő zárta le a fia ügyét. Ez Szabó második vallomása, a legnehezebb beszélgetés a játékban.
- **Ha a kánon szerint egy hasonmás viseli az alakját:** az újranyitás vagy a bejelentés után a hasonmás elveszíti az alakot, és az igazi Lukács jön vissza a 2-es átkelőn. A vásári kérdés (az anyai levélből) a próba.
- **Mindegyik út feltétele:** a 14. éjjel szabotázs (fogda vagy szektor), hogy az Osztály ne avatkozzon be.
- **Lukács öregedetlenül jön vissza.** 23 éves, mint 1978-ban, miközben az anyja 8 évet öregedett.

## Lukács üzenetei
- Lukács a Köd túloldaláról próbál üzenni Szabónak. Ő maga nem tud átjönni, ezért másokon keresztül üzen.
- **Cetlik átutazóknál:** idegen átkelők irataiban, zsebében, kabátbélésében papírcetlik vannak. Ők nem tudják, honnan, és nem értik, mi áll rajtuk. A játékos érti: R2-es utalások (Vida karcolása, a dió, a 2-es átkelő), és nyomokat adnak a bizonyítékokhoz. Az R2 dokumentum-`note` mezőjére épül.
- **Telefon álnéven:** néha a telefonban egy „Kettes” néven jelentkező ember szól. Időnként Erika helyett veszi fel, vagy téves hívásnak adja ki magát. Rövid, töredezett mondatok, mindig egy nyommal.
- **A fegyverkönyv:** az idegen bejegyzés Lukács üzenete. A kézírás az övé, az 1978-as lapjairól felismerhető, ha összeveted (a 4. bizonyítékkal).
- **Rádió:** Fokos 2511 „szellem-jelentkezései”, amikor ők épp alszanak, szintén Lukács. Az ő hívónevükön, mert csak ezt hallja.
- Az üzenetek mindig az igazi Lukácstól jönnek, a Köd belsejéből. Ha a kánon szerint egy hasonmás viseli az alakját, ő érkezik a 6. éjjel. Lukács ilyenkor figyelmeztet: „Az nem én vagyok.” Ha nincs hasonmása, kér: „Nyisd ki az aktámat.”
- Felelős: 1. ágens (szövegek, kánon-változatok), 4. ágens (cetlik a dokumentumokban); `data/lukacs_messages.json`.

## Fő küldetés: Lukács bizonyítékai
Lukács András 1978-ban, eltűnése előtt bizonyítékokat gyűjtött és rejtett el a hasonmásokról, az Ellenőrről és a Ködről. Szabó lezárta az aktát, de a darabok megmaradtak. A 14 éjszaka gerince ezek felkutatása. Minden darab a bizonyítékfalra kerül. A végső jelentés feltáró változata és az újrafelvételi kérelmek a bizonyítékokból épülnek: amihez nincs bizonyíték, azt nem lehet beleírni.

| # | Bizonyíték | Hol van | Hogyan találod meg | Nyom (honnan tudod) |
|---|---|---|---|---|
| 1 | Lukács naplójának utolsó oldala | R2 ügyelet, asztal | Odamész (indító darab) | Kovács mesél a régi ügyeletről (2. éj) |
| 2 | Az eredeti R2-akta, Ferike ólomkatonájával | R2 ügyelet, páncélszekrény | Kód a napló utolsó oldaláról | 1. darab |
| 3 | Fotónegatívok a hasonmásokról | Őrtorony, tetőgerenda rése | Távcsővel a rés csillanása, aztán felmész | Napló: „ahonnan mindent látni” |
| 4 | 1978-as fegyverkönyv-lap Lukács aláírásával | Fegyverszoba, szekrény bélése | Kiadáskor kilazult bélés | Visszavételkor eggyel több töltény (anomália) |
| 5 | Magnószalag Lukács hangjával | Rádióamatőrtől vagy az ügyeleti magnó dobozának aljáról | Visszafelé lejátszva érthető | Az „R2 frekvencia” adása a rádión |
| 6 | Az 1978. nov. 16-i eredeti telexszalag | R2 ügyelet telexébe szorulva | A bekapcsolt telex egy éjjel kiadja | Az új telex hibás dátumot nyomtat |
| 7 | Az „ÁTVÉVE” névsor másolata | Fogda, egy priccs alá karcolva | Zseblámpával a cellában | Kovács rendszám-füzete: az Osztály kocsijai éjjel a fogdához járnak |
| 8 | Ceruzás térkép a Köd útjairól | Ügyeleti szektortérkép mögött | Fokos 2511 egy szektorban furcsát jelent, a térkép leválik | Fokos 2511 jelentései |
| 9 | Vida naplójának hiányzó lapjai | Kovácsnál | Magas `kovacs_trust` esetén | Kovács bizalma |
| 10 | Lukács anyjának levele | Postás Kálmán hozza | Kézbesítés (a 11. éj körül) | Telefon a postára |

- **Kockázat:** az Osztály-ellenőrzés lefoglalhatja a falon lévő darabokat. Az R2 ügyeletben rejtve biztonságban vannak.
- **Befejezések:** a darabok száma és fajtája dönti el, melyik befejezés nyílik meg. Mind a 10-zel érhető el a teljes igazság.
- **Felelős:** 1. ágens (szövegek, nyomok), 2. ágens (bizonyítékfal), 4. ágens (helyszíni elrejtések); `data/evidence.json`.

## R2 easter eggek
- **Lehelet-mottó:** „Az ember lehelete látszik a hidegben.” Kovács bögréjén áll. Ha kimész lehelni, a fülke ablakára páras ujjal ugyanez van írva.
- **Nem integetsz vissza:** az őrtorony eszkalálódó alakja a holtágnál integet. Ha visszaintegetsz, a reggeli lapon az R2 visszatérés-befejezésének mondata jelenik meg. Így az easter egg és a torony-szál ugyanaz az alak.
- **Postás Kálmán levele:** egy 1978-as, felbontatlan levél Lukács Andrásnak az anyjától, a címzés: 2-es átkelő. Postás Kálmán 8 év késéssel kézbesíti.
- **Tücsök, 15 évesen** (1970. május 12-én született, 1986 februárjában 15):
  - Bodó Ferenc, az R2 1. éjszakájának számoló kisfia, most már iratokkal érkezik átkelőként.
  - Ha megkérdezed, hánynál tart, a pontos számot mondja: ahány másodperc 1978. november 10. óta eltelt. A számot a játék valós időből számolja.
  - Az R2 kimenetét tükrözi: ha beengedték, nyugodt; ha visszaküldték, kétszáz körül elakad.
  - **Mikor találkoznak:**
    - **5. éj:** Fokos 2511 jelenti, hogy egy kamasz áll a holtágnál, és számol. Szabó még nem tudja, ki az.
    - **8. éj – az első beszélgetés:** Ferike nem átkel, hanem a holtág felől odasétál a fülke ablakához, és megkérdezi, látott-e Szabó egy asszonyt a ködben. Mivel az R2-aktát Szabó a 7. éjjel megtalálhatta, itt már elérhető a „Tücsök” megszólítás.
    - **10. éj:** Ferike átkel az iskolai kirándulással. Itt dől el az ólomkatona sorsa.
  - **Párbeszéd-opció** (csak ha Szabó már olvasta az R2-aktát, ahol Lukács „Tücsök”-nek írja; különben Szabó nem ismerhetné a becenevet):
    - Szabó: „Ó… Tücsök, te vagy az?”
    - Ferike: „Rég nem hallottam ezt a nevet. Azóta bent mindenki Ferikének hív.”
    - Ez nyitja meg az ólomkatonáról szóló ágat, és Ferike bizalmát.
- **Az ólomkatona:** az R2-akta borítékjában van Ferike ólomkatonája, hivatalos bizonyítékként iktatva, Lukács 1978-as aláírásával.
  - **A játékos döntése:** amikor Ferike a 10. éjjel átkel, Szabó odaadhatja neki az ólomkatonát (ha addigra megtalálta az R2-aktát).
  - Ára: iktatott bizonyítékot ad ki, ami kis fegyelmi vétség; ha önbevallással jelenti, a súlya feleződik.
  - Haszna: Ferike megbízik Szabóban, és megteszi az igaz eltűnési bejelentést az anyjáért.
  - Ha a 10. éjjel nem adja oda, a finálé után, az újranyitott aktából még visszaadhatja.
  - A titkos befejezés kulcstárgya.

## Interaktív eszközök
Az R2 eszközei mind megmaradnak: iratok, UV-lámpa, lehelet, zseblámpa, kartoték és a karakterenkénti speciális eszköz. Újak:
- **Fülke – azonnali fényképező:** fotó az átkelőről. Reggelre a képen más látszik, mint amit láttál; a fotó bizonyítékká válik.
- **Ügyeleti szoba:**
  - tárcsázós telefon a telefonkönyvből (falu, Szeged, Osztály, posta); néha „Kettes” hív vissza, nem létező számról;
  - telex a parancsokhoz;
  - orsós magnó R2-es felvételekkel, visszafelé is lejátszható;
  - szektortérkép és jelzőpult: jelzőlámpák, és a járőr (Fokos 2511) kiküldése tűvel;
  - rádió frekvenciatárcsával: járőrök, jugoszláv adás és az „R2 frekvencia”.
- **Nyomozás:**
  - bizonyítékfal: aktalapok, fotók, naplódarabok és felvételek összekötése; ebből áll össze az R2-ügy és a befejezés;
  - távcső a toronyból: autópálya, falu, holtág; minden éjjel mást mutat (lásd Őrtorony).
- Felelősök (minden eszköz adatvezérelt, `data/tools.json`):
  - fényképező, bizonyítékfal, térkép és távcső: 4. ágens;
  - telefon, telex, magnó és rádió: 6. ágens (hang).

## Járőr: Fokos 2511
- **Egyetlen kiküldhető egység van:** Dezső és Péter. Hívónevük „Fokos 2511”.
- **Rádión:** állandóan marakodnak, egymás szavába vágnak, vitatkoznak az útvonalon és a cigin. Ez a rádióforgalmazás közben is hallatszik.
- **Jelentéskor:** az ügyelet felé fegyelmezetten, szabályosan jelentik, amit láttak. Előfordul, hogy a kettejük változata eltér egymástól.
- **Kiküldés:** a szektortérképen tűvel jelölöd ki a szektort. Odaérnek, jelentenek, és a jelentésük bekerül az `incident_log`-ba és a jelentésbe.
- **Rossz helyre küldés:** ha ott nincs semmi, szarkasztikusan jelzik vissza (például „Fokos 2511, a szektorban egy nyúl, ismétlem, egy nyúl. Kérünk utasítást a nyúl ügyében.”). Ennél több következménye nincs.
- **Nyomasztó elem:** néha Fokos 2511 jelentkezik, amikor épp a tranzit-zónában alszanak. Ez Lukács, aki az ő hívónevükön üzen (lásd „Lukács üzenetei”).
- **Felelős:** a 6. ágens a rádiót és a hangokat, az 1. ágens a szövegeket.

## Őrtorony
- **Mikor:** a jelzőpult riaszt egy szektorban, vagy a telex ellenőrzést rendel el (éjjelente 1–3 alkalom). A torony a fülkéből érhető el; amíg fent vagy, Kovács törzszászlós vezeti a pultot.
- **Nézet:** 2.5D panoráma, ujjal húzva forgatható: autópálya, Röszke falu, holtág, a régi 2-es átkelő romja. A távcső ráközelít; a ködréteg (`fog.gdshader`) eltakar, a zseblámpa ide nem ér el.
- **Feladatok:**
  - a riasztás megerősítése vagy téves riasztásnak minősítése; ez bekerül a jelentésbe;
  - a kamionsor összevetése a telex-listával;
  - fotó a fényképezővel, ami a bizonyítékfalra kerül;
  - az AMD-65 csak itt használható.
- **Az integető alak Bodóné.** Ferike anyja, aki 1977 óta a fiát keresi, és a Köd szélén áll. Éjről éjre közelebb jön, mert a fülke felől hallja a számolást. Ha minden toronyéjszakán visszaintegetsz, és a végén ügyet teremtettek neki (Ferike vagy Szabó bejelentésével), ő az első, aki a 2-es átkelőn visszatér.
- **Minden éjjel mást látsz:** a toronyból a 14 éjszaka alatt külön képsor rajzolódik ki. Minden éjszakának saját panorámaképe van, ami a történet állásához igazodik.
  - Eszkalációs példák: a holtágnál egy alak; másnap kettő; egy kamion áll a leállósávban, égő lámpákkal, sofőr nélkül; a faluban egyszerre kapcsol fel minden ablak; Fokos 2511 lámpája olyan helyen, ahová nem küldted őket.
  - Deszkalációs példák, ha jól döntöttél: tiszta éjszaka, köd nélkül; a falu sötét és csendes; a holtág üres.
- **Képek:** minden éjszakára saját illusztráció (AI-pipeline, 2.5D rétegek). Az eszkaláló vagy deszkaláló állapotot a **Köd-szint** választja ki, így a torony a játékos döntéseinek tükre, és két végigjátszás nem ugyanazt mutatja.
- **Felelős:** 4. ágens (`scripts/tower.gd`, `data/locations.json`).

## Fegyverszoba
- **Szolgálat elején – kiadás:**
  - A kulcs az ügyeletesnél van, vagyis nálad. Magadnak adsz ki fegyvert, ezért a fegyverkönyvet te írod alá kétszer: kiadóként és átvevőként.
  - Lépései: kinyitod a fegyverszekrényt, kiveszed a PA-63-at, összeveted a gyári számot a könyvvel, töltényenként megszámolod és tárba töltöd a lőszert (7 db), aláírsz.
  - Az AMD-65 a toronyba kerül, külön bejegyzéssel.
- **Szolgálat végén – visszavétel:**
  - Kiveszed a tárat, megszámolod a töltényeket, és összeveted a kiadással.
  - Minden hiányzó töltényhez lövésjelentés kell. Ha ilyen nincs, az fegyelmi vétség.
- **Nyomasztó elemek:**
  - a könyvben idegen bejegyzés áll, amit nem te írtál (Lukács üzenete, lásd „Lukács üzenetei”);
  - visszavételkor eggyel több töltény van a tárban;
  - a régi lapokon Lukács András 1978-as aláírása, egy nappal az eltűnése utánról.
- **Ellenőrzés:** lásd az „Osztály-ellenőrzés” részt.
- **Egyéb:** Dundi Dagi kölyke a fegyverszekrény tetején alszik. Ha egy hasonmás jár a szobában, nem jön le.
- **Felelős:** 3. ágens (`armory.gd`, `weapon.gd`, `weapons.json`).

## Osztály-ellenőrzés (reggel)
- **Mikor jön:**
  - Előre nem jelentett látogatás, a reggeli lapok helyett érkezik.
  - Esélyét a seed, a fegyelmi pontok és a feszültség (`dread`) határozza meg.
  - Fix ellenőrzés: a 4., 9. és 13. reggel, ezek a főszál fordulópontjai.
  - Előjelek: a telex aznap este „rendkívüli szemlét” említ, vagy Dundi Dagi kölyke reggel nincs a szekrényen.
- **Mit vet össze** (`GameState` az `incident_log` alapján):
  - a fegyverkönyvet a tárban maradt töltényekkel;
  - az ügyeleti naplót és a jelentéseket a valós eseményekkel;
  - Kovács törzszászlós fülkenaplóját az aláírásaiddal;
  - a bizonyítékfalat, ha az ügyeleti szobában van.
- **Hogyan zajlik:**
  - Párbeszédjelenet az R2 kérdés-rendszerével. A zöld kabátos ellenőr eltérésenként egy kérdést tesz fel.
  - Válaszlehetőségek: magyarázat (indokkód, mint az R2 visszaküldésénél), beismerés vagy tagadás.
  - A tagadást a rejtett „hamis” számláló jegyzi.
  - **A hazugságot elhiheti:** a hihetőség esélye a következőkön múlik:
    - összhang a korábbi jelentéseiddel;
    - a falon vagy a fiókban maradt ellentmondó bizonyíték;
    - a `dread` (ideges vagy-e);
    - a korábban lebukott hazugságok.
  - Ha elhiszi, nincs következmény, de a hazugság a történetben tovább él: később visszakérdezhet rá.
  - Ha lebukik, a súlya duplázódik.
- **Következmények:**
  - nincs eltérés;
  - fegyelmi pont;
  - bizonyíték lefoglalása: lapok tűnnek el a falról;
  - fegyverelvonás egy éjszakára;
  - „ÁTVÉVE” (game over) csak tartósan hamis, súlyos mintázat után jön, lásd „Fegyelmi skála”. Egy hibáért senkit nem tűznek ki zászlónak.
  - A bizonyíték az R2 ügyeletben elrejthető. Ott nem keresik, de ami ott van, az nincs a falon, és a fal összefüggései (a bizonyítékok közötti kapcsolatok) csak a falon látszanak.
- **Nyomasztó elemek:**
  - az ellenőr olyan eseményre is rákérdez, amit nem jelentettél, és ami meg sem történt;
  - 1978-as részleteket idéz Szabó lezáró jelentéséből, szó szerint.
- **Felelős:** 2. ágens (`inspection.gd`, `data/inspections.json`); a párbeszédet az 1. ágens írja.

## Ügyeleti jelentés – működés
- **Mikor kell:** az `incident_log` minden jelentésköteles eseménye a „jelentendő” tálcára kerül:
  - riasztás;
  - Fokos 2511 kiküldése;
  - lövés;
  - átkelő elkülönítése;
  - anomália, amit láttál;
  - Kovács döntései a távollétedben.
  A kisebb dolgokat (pecsét, sorhossz) a napló automatikusan rögzíti, ezekhez nem kell űrlap.
- **Kitöltés:**
  - Mezők: időpont, szektor, esemény, érintett, intézkedés, lőszer, megjegyzés. Mindegyik legördülő.
  - A választható opciók abból jönnek, amit valóban láttál vagy hallottál (Fokos jelentése, fotó, torony), plusz hihető alternatívák. Minden mezőben ott van a „nem észleltem” is.
  - Az aláírás véglegesít, az iktató pecsét lezárja.
- **Beadás:** a szolgálat végén, a lezárás fázisban. Kötelező: amíg minden jelentendő esemény nincs beadva, a szolgálat nem zárható le, és nem jön el a reggel. Időnyomás nincs.
- **Értékelés:** mezőnként, és mindig a játékos tudásához mérten.
  - Pontos: egyezik azzal, amit tudtál.
  - Hiányos: kihagytál valamit, amit tudtál. Ez enyhébb.
  - Hamis: mást írtál, mint amit tudtál.
  - Amit nem láthattál, azt nem kérik számon.
  - A saját hibád önbevallása csökkenti a súlyát (lásd „Fegyelmi skála”).
- **Narratív súly:** a jelentés a fő döntési eszköz.
  - Ha igazat írsz (például „nyomok a vízből”), az Osztály figyelme nő, de az R2-szál halad.
  - Ha elhallgatod, te biztonságban vagy, de a falu fizeti meg.
  - A reggeli parancsnoki értékelés idézi, amit írtál. Az Osztály-ellenőr ugyanebből dolgozik.
- **Miért éri meg hazudni:** az igazság neked biztonságos, másoknak drága. A hazugság másokat véd, neked kockázat. Konkrétan:
  - *Embereket védesz:* ha jelented, hogy Kardos Ilonát a holtágnál láttad, az Osztály „átveszi”. Ha elhallgatod vagy átírod, megmarad.
  - *Bizonyítékot tartasz meg:* a jelentett fotót és szalagot hivatalos bizonyítékként lefoglalják. Ha nem jelented, a bizonyítékfaladon marad, és az R2-szál halad.
  - *Távol tartod az Osztályt:* minden igaz anomália-jelentés növeli a figyelmüket. Ez több ellenőrzést, lehallgatott telefont és szűkülő mozgásteret hoz.
  - *Befejezések:* a kiszivárogtatás és Lukács kiszabadítása csak úgy érhető el, ha bizonyos dolgokat nem jelentesz.
  - *Szabó tükre:* 1978-ban hazugsággal zárta le az aktát. A játék azt kérdezi: védelem-e a hazugság, vagy bűnrészesség? Az igazság útja is kerül valamibe: embereket.
- **Egyensúly:** mindkét út végigjátszható, és mindkettőnek van jó és rossz befejezése. Az `ending_sim` ezt ellenőrzi.
- **Felelős:** 2. ágens (`report_form.gd`, `report_schema.json`); a szövegeket az 1. ágens írja.

## Szabotázs (a játékos részéről)
- **Miért éri meg:** a hazugság a múltat takarja el, a szabotázs a jövőt változtatja meg. Amit egy jelentéssel nem lehet megakadályozni, azt így igen.
- **Lehetőségek** (éjjelente legfeljebb egy):
  - **Az Osztály telexvonalának elvágása:**
    - Előny: aznap éjjel nem jön „ÁTVÉVE”-kérés.
    - Ár: nincs parancs és nincs segítség sem; reggel „vonalhiba”-vizsgálat.
  - **Egy szektor jelzőjének kikapcsolása:**
    - Előny: a révész, egy menekülő vagy Lukács átjuthat.
    - Ár: a valódi Köd-eseményt sem jelzi.
  - **Fogdacella nyitva hagyása:**
    - Előny: egy átvett ember kiszabadul.
    - Ár: ha hasonmás volt, a faluban valaki kicserélődik.
  - **Az Osztály kocsijának megrongálása** (ezzel jönnek iktatni és elvinni az iratokat):
    - Előny: az átvett ember egy éjszakával tovább marad a fogdában, így még egyszer beszélhetsz vele, és ez új párbeszédágat vagy nyomot nyit. Ez lehetőség, nem határidő.
  - **Bejegyzés átírása a fegyverkönyvben vagy a naplóban:** eltünteti egy hiba nyomát.
- **Ára és kockázata:**
  - Minden szabotázs nyomot hagy (`incident_log`), és utána a jelentésben hazudni kell róla. A két rendszer így összekapcsolódik.
  - Lebukás esetén súlyos vétség, de nem azonnali game over, hanem a „Fegyelmi skála” szerint.
  - Kovács mindig észreveszi. Ember, és lojális. Ha elmondod neki az igazat, fedez, de hallgatással, nem hazugsággal: az ellenőrnek azt mondja, „Ezt nem mondhatom el.” Ez a hihetőséget növeli, a hamis számlálót nem. Ha hazudsz neki, legközelebb már nem fedez.
- **Befejezések:** a Köd elzárása és Lukács kiszabadítása szabotázs nélkül nem érhető el.
- **Felelős:** 2. ágens (`sabotage.gd`, `data/sabotage.json`); a szövegeket az 1. ágens írja.

## Méltányossági szabályok (az anomáliák nem büntetnek)
- Az anomália (eggyel több töltény, idegen bejegyzés a te kézírásoddal, nem létező hívás) soha nem okoz önmagában fegyelmit. Ha a jelentésben őszintén leírod, mindig „pontos”.
- Ha az ellenőr meg nem történt eseményre kérdez, a „nem történt meg” válasz mindig igaz, és mindig biztonságos.
- Szabály: a horror nyomaszt, de nem csal. Hibázni csak a játékos döntésén keresztül lehet.

## Éjszaka menete és fokozatos feloldás
- **Alapelv: a játékoson soha, sehol nincs időnyomás. Mindenre van idő.**
  - Nincs valós idejű óra, visszaszámlálás, időzített döntés vagy határidő a játékos cselekvésére.
  - Párbeszédben is lehet gondolkodni, a válaszok nem futnak ki.
  - Az éjszaka csak akkor ér véget, amikor a játékos maga zárja le („Szolgálat lezárása”), és előtte a játék jelzi, ha valami kimaradt (be nem adott jelentés, el nem számolt töltény).
  - A történet saját ütemezése (melyik éjjel mi történik) nem a játékosra rótt határidő. Ami egy éjjel elmarad, annak következménye lehet, de előre jelezve, és soha nem „lejárt idő” miatt.
- **Nincs időnyomás.** Az éjszaka nem valós időben telik, és a tevékenységeknek nincs időköltsége. A falióra csak hangulat és tájékozódás: eseményről eseményre ugrik (19:00 szolgálatátvétel, a Köd érkezése, riasztások, 05:00 lezárás). Az óra akkor lép tovább, amikor a játékos lezárt egy eseményt, vagy maga jelzi, hogy készen áll a következőre („Következő átkelő”).
- **A korlátok máshonnan jönnek, nem az időből:**
  - a távollét alatt a finom jeleket Kovács nem veszi észre;
  - a szabotázs éjjelente legfeljebb egy;
  - egyes helyek csak bizonyos eseményekhez kötve nyitottak (például a fogda, amíg nincs ott az Osztály kocsija).
- **Tempó:** egy éjszaka nagyjából 15–20 perc, de ezt a tartalom adagolása adja (4–6 átkelő, 1–3 esemény), nem óra.
- **Feloldási sorrend** (mint az R2 `has_tool` rendszere):
  - 1. éj: fülke és jelentés;
  - 2. éj: fegyverszoba, Kovács;
  - 3. éj: torony, fényképező;
  - 4. éj: első ellenőrzés;
  - 5. éj: Fokos 2511, rádió;
  - 6. éj: Lukács;
  - 7. éj: R2 ügyelet, bizonyítékfal;
  - 8. éj: telefon, magnó;
  - 9. éj: fogda;
  - 10. éj: szabotázs;
  - 11–14. éj: minden eszköz.
- **Kánon-választás:** az R2 mentését a folytatás technikailag nem tudja kiolvasni. Új játék indításakor ezért egy rövid kérdés dönti el, mi történt 1978-ban. A 6 R2-befejezés közül lehet választani, vagy véletlenszerűt kérni. Ez állítja be a falusiak állapotát és Lukács sorsát.

## Eljárás: pontosan elvégezhető, árnyalt következmények
- **Mindig van helyes út:** minden éjszaka szabályai ellentmondásmentesek, és minden helyzetre van szabályszerű megoldás. Ezt az 1. ágens tartalmán a 6. ágens automatikusan ellenőrzi. A `validate_data.py` minden esetre keres szabályszerű megoldást; ha valahol nincs, hibát jelez.
- **Kivétel:** ha a horror szándékosan ütközteti a szabályokat (például telex-parancs a szabálylap ellen), azt a játék jelzi. Az ilyen helyzetben a jelentésben megindokolt döntés nem hiba.
- **Fegyelmi skála:** nem bináris, súlyozott.
  - Fokozatok: szóbeli figyelmeztetés → írásbeli megrovás → fegyelmi eljárás → felfüggesztés → ÁTVÉVE.
  - Súly: kis hiba (rossz pecsét), közepes (el nem számolt töltény), súlyos (hamis jelentés). A hamis jelentés többet nyom, mint maga a hiba.
  - Önjelentés: ha a hibát a jelentésben magad rögzíted, a súlya feleződik vagy megszűnik.
  - Enyhítő körülmény: magas `dread`, ütköző parancs, a parancsnokság hibája. Az ellenőr ezeket figyelembe veszi.
  - Elévülés: 2 hibátlan éjszaka után egy fokozattal visszalépsz.
  - Hibák egyenként nem buktatnak el. Game over csak hamis jelentések ismétlődő mintázatára jön.
- **Visszajelzés:** a reggeli lapokon az ügyeleti értékelés megnevezi, mi volt szabálytalan és miért. A játékos tanul belőle, nem találgat.

## Helyettes: Kovács Béla törzszászlós
- **A szerep:** a fülke soha nem őrizetlen. Ha elmész (torony, R2 ügyelet, fogda, cigi, lehelet a hidegben), Kovács törzszászlós veszi át a pultot. Távozni ezért nem büntetés.
- **Hogyan dolgozik:**
  - Betű szerint követi a szabálylapot: a nyilvánvaló hibát kiszűri, a finom jeleket (lehelet, árnyék, Dundi Dagi kölyke) nem nézi.
  - A döntéseit a fülke naplójába írja; visszatérve látod, kit engedett át és miért.
  - Ha bizonytalan, rádión hív. Te döntesz távolról, vagy visszamész.
- **Karakter – Kovács Béla törzszászlós, 52 éves:**
  - **Háttér:**
    - Gyulán született, 1972 óta szolgál Röszkén. Özvegy, a lánya Szegeden ápolónő, vasárnaponként telefonál neki.
    - Vida Ferenccel 6 évig szolgált egy műszakban, mint a testvérek. Lukácsot ő tanította be 1978 őszén.
    - 1978 novemberében, az R2 éjszakáin szabadságon volt. Ezt máig nem bocsátja meg magának.
    - Tudja, hogy Szabó írta alá a lezárást. Ezért a bizalma alacsonyról indul. Szabónak ki kell érdemelnie.
  - **Személyiség:**
    - Kevés szavú, száraz humorú. Mindent megjavít: a zsebében mindig ott a csavarhúzó.
    - Nem hazudik. Ha valamit nem mondhat el, azt mondja: „Ezt nem mondhatom el, százados elvtárs.” Ebből tudod, hogy van mit.
    - Formálisan „százados elvtárs”-nak szólít, kettesben, ha már bízik benned, „Gergő”-nek.
    - Füzetben vezeti az összes rendszámot 1972 óta, ez később bizonyítékként is hasznos. Az ablakban paprikát nevel.
    - Fokos 2511 marakodására humorosan reagál a rádión („Fokos, ha végeztetek a házassági tanácsadással, a II. szektor várja magukat.”).
  - **Szokások és mondások:**
    - „Az eljárás azért van, hogy éjjel is tudjuk, mit csinálunk.”
    - Éjfélkor mindig teát főz, és egy bögrét szó nélkül elénk tesz.
  - **Bizalom-rendszer:**
    - Rejtett `kovacs_trust` érték. Nő, ha igazat mondasz neki, megosztod vele a cigid vagy a teát, és ha a jelentésben kiállsz az emberekért. Csökken, ha hazudsz neki.
    - Magas bizalomnál fedezi a szabotázsodat, elmondja az 1978-as emlékeit, és átadja Vida hiányzó naplólapjait (9. bizonyíték).
    - Alacsony bizalomnál szabályosan, de hidegen dolgozik, és nem mesél.
  - **Mindig ember.** Ő az egyetlen biztos pont. A jelenléte és a beszélgetés vele csökkenti a feszültséget.
- **Súly:** csak a távollét ideje alatti finom hasonmás-jelek maradhatnak észrevétlenek. A naplózás az ő dolga, neked csak alá kell írnod.

## Dread enyhítése (mindegyiknek ára van)
| Eszköz | Hatás | Ár |
|---|---|---|
| Cigi | közepes | véges doboz; a pultot közben Kovács viszi |
| Kossuth rádió / tánczene | közepes | elnyomja a halk hangokat és a jelzőpult csipogását |
| Telefon haza | erős | az Osztály lehallgatja; néha nem Erika veszi fel, hanem „Kettes” (Lukács) |
| Dundi Dagi kölyke | kicsi | ha nem jön oda, hasonmás van a közelben |
| Pontos eljárás | folyamatos | minden eltérés növeli a dreadet |
| Beszélgetés Kovács Bélával | közepes | csak ha éppen nem a pultnál van; a bizalomtól függ, mennyit mesél |
| Tea a hősugárzónál | kicsi | a fűtésnek égnie kell (a hősugárzó éjjelente kialszik, újra kell gyújtani) |
| Villanylámpa | közepes | az ablak tükröződik: te nem látsz ki, téged látnak |
| Lehelet a hidegben | közepes | az R2 mottója: kimész megnézni, hogy még ember vagy; a pultot közben Kovács viszi |

## Játékrendszerek
- **Eljárásrend:** minden éjjel szabálylap: jelszó, kódnap, okmánytípusok, fegyverhordási rend. A megsértés a „Fegyelmi skála” szerint számít (az R2 `rule_violation()` bővítése).
- **Ügyeleti jelentés:** lásd „Ügyeleti jelentés – működés”.
- **Lőfegyver:**
  - PA-63 pisztoly (7 lőszer) és AMD-65 gépkarabély (csak a toronyban).
  - Célpont: lövés csak akkor lehetséges, ha a helyzet azt jogszerűvé teszi (például fegyveres fenyegetés vagy határsértés). Hasonmásra leadott találatnál a test köddé foszlik, és nincs holttest a jelentéshez. Embernél holttest és vizsgálat következik. A kettőt előre nem lehet tudni, ezért ez az R2 döntésének legsúlyosabb formája.
  - Kiadás és visszavétel kerül a fegyverkönyvbe, minden töltényt el kell számolni.
  - A lövés célzott kattintás a 2.5D jeleneten. A Köd-lényekre csak bizonyos feltételekkel hat; embert lelőni súlyos következményekkel jár.
  - Minden lövés kötelező jelentést von maga után.
- **Feszültség:** egy új `dread` érték, ami csendes jeleket vált ki (lásd „A rekedtek jelei”). Az `environment.json` mintájára adatvezérelt. **Cigivel oldható:** az R2 „Cigi szünet” mintájára rágyújtás csökkenti a `dread`-et. A doboz száma véges (a fegyverkönyvhöz hasonlóan nyilvántartva), A cigizés alatt Kovács törzszászlós vezeti a pultot.

## Kód-alap (R2 újrahasznosítás)
Új projektmappa az R2 klónjából, saját repóval.

- **Marad és bővül:**
  - `GameState`: a mentés, a `_cond_ok`, a `roll(seed)` és az endings logika marad. Bővül egy új `inventory`/`weapons`/`dread`/`incident_log` mezővel, `_migrate()` v3-mal.
  - JSON formátumok: `characters`, `nights`, `scenes`, `radio`.
  - Shaderek: `fog`, `postfx`, `visitor`.
  - Változatlanul marad: `overlay.gd`, `document_view.gd`, `Music`, `Sfx`, a CI, a `tools/validate_data.py`, a smoke test és az ending_sim.
- **Új scriptek** (a 70 KB-os `booth.gd` nem nő tovább):
  - `scripts/location_router.gd`: helyszínváltás, explicit fázis-enum;
  - `scripts/duty_room.gd`: telex, napló, `report_form.gd`;
  - `scripts/armory.gd` és `scripts/weapon.gd`: célzás, lövés, lőszer;
  - `scripts/dread.gd`: anomáliák;
  - `scripts/scene2_5d.gd`: parallax rétegek és zseblámpa-maszk.
  - A `booth.gd` csak egy kilépési pontot kap a routerhez.
- **Új adatfájlok:**
  - `data/procedures.json`
  - `data/report_schema.json`
  - `data/weapons.json`
  - `data/locations.json`
  - `data/dread.json`
  - `data/evidence.json`
  - `data/inspections.json`
  - `data/sabotage.json`
  - `data/tools.json`
  - egyelőre csak magyarul (az `en/` mappa később, külön lépésben); a `validate_data.py` bővül hozzájuk.
- **Hibák az R2-ből:** csak az érintett R2-hibákat javítjuk (`returned_humans()` ikrek/csoport, `roll()` rng-shadow), mert a folytatás ezekre épül.

## Látványvilág – modern horror, 2.5D
- **Képgenerálás: promptcsomag + ChatGPT (kézi), feltöltés ide.** Nincs API-kulcs és nincs automatikus generálás.
  - **Promptcsomag** (5. ágens készíti, `tools/prompt_pack.py` generálja az adatfájlokból):
    - `art/PROMPTS_PACK.md`: minden képhez egy blokk, sorszámmal. Benne:
      - a kép célja és helye a játékban;
      - kész, bemásolható prompt (a `art/STYLE.md` közös stílusalapjával);
      - melyik referenciaképet kell mellé feltölteni a ChatGPT-be;
      - a pontos fájlnév, amin menteni kell (például `kovacs_faradt.png`);
      - a méretarány és az elvárt háttér: átlátszó vagy teljes jelenet.
    - Felvonásonként külön csomag: előbb az I. felvonás képei, hogy ne kelljen egyszerre 150–200 képet legyártani.
  - **Sorrend:**
    1. Először a karakterlapok (elölnézet, félprofil, 3–5 arckifejezés) a fő szereplőkhöz: Kovács, Ferike, Lukács, Volkov, Mirko, Erika, Halász, a Kórus, Fokos 2511, az Osztály-ellenőr. Ezek lesznek a referenciák.
    2. A felhasználó jóváhagyja őket. Onnantól minden további prompt ezekre hivatkozik, így az arcok egységesek.
  - **Feltöltés és feldolgozás:**
    - A felhasználó a ChatGPT-ben generált képeket feltölti ide a beszélgetésbe, vagy bemásolja az `art/inbox/` mappába.
    - Az `tools/import_art.py` a fájlnév alapján a helyére teszi őket: kivágás (`cutout.py`, alfa-matting), méretezés, `art/manifest.json` frissítése.
    - Lefuttatja a QA-t, és jelzi, ha egy kép hiányzik vagy javítandó (rossz arány, levágott szél, nem illik a referenciához). Ilyenkor új, pontosított prompt készül hozzá.
    - Amíg egy kép nincs meg, a játék helyőrzőt mutat, így a fejlesztés nem áll meg.
  - **QA:** `check_edges.py` (kivágás-szélek) és a képernyőkép-teszt (karakterek láthatósága).
  - Felelős: 5. ágens.
- **Stílus: filmes, festett realizmus.** Olyan, mint egy sötét, 1980-as évekbeli filmkocka festményként:
  - éjszakai nátriumfény, nedves aszfalt, tört színek;
  - durvább ecsetkezelés a kép szélein.
  Ez az R2 festett stílusának feljavított változata. Egy közös stíluslap (`art/STYLE.md`, prompt-alapok és 3–4 referenciakép) rögzíti, hogy minden kép egységes legyen.
- **A Köd nem a képekbe kerül:** a hátterek köd nélkül készülnek, a Ködöt a shader rajzolja rájuk. Így reagálhat a Köd-szintre.
- 3–5 parallax réteg helyszínenként (a kivágás a meglévő `cutout.py`-jal, alfa-mattinggal).
- Post-FX shader: filmzaj, vignetta, kromatikus aberráció, enyhe mélységélesség-hamisítás.
- Fényhatások: dinamikus zseblámpa-maszk, nátriumlámpa-narancs és hideg zöld színvilág. Ködréteg a `fog.gdshader` kiterjesztésével.
- Hang: halk dróne, térbeli telefon- és rádióhangok.
- **Karakterek körvonala:** nem lehet látható kivágás, recés vagy fehér szél, levágott végtag vagy hajtincs.
  - A portrék eleve teljes alakkal, kerettel, a jelenet hátterével egyező fénnyel generálódnak.
  - Kivágásnál (`cutout.py`) alfa-matting kell, élsimítással és szélszín-korrekcióval (decontamination).
  - A `visitor.gdshader` egy vékony köd- vagy fényperemmel olvasztja a figurát a háttérbe.
  - QA-szkript (`tools/check_edges.py`): minden portré alfa-szélét ellenőrzi (halo, keményél, a kép szélébe érő levágás). A hibásat a CI elutasítja.
- **Karakterek elhelyezése – mindenhol jól láthatóak:**
  - Minden helyszín `locations.json` bejegyzése rögzített horgonypontokat ad a karaktereknek: pozíció, méretarány, rétegsorrend. A karakter mindig a parallax-réteg előtt áll, a köd mögött csak szándékosan, rövid időre.
  - Biztonsági zóna: arc és felsőtest nem kerülhet UI-panel (űrlap, rádió, telex), ablakkeret vagy képszél mögé. A különböző képarányokat (telefon, tablet, web) a router figyelembe veszi, és ehhez igazítja a horgonyt.
  - Egységes méretarány: ugyanaz a karakter minden helyszínen hihető, egymáshoz illő méretű.
  - Fényillesztés: a karakter a helyszín fényét kapja (nátriumlámpa, zseblámpa), hogy ne „ragasztottnak” hasson.
  - QA: az R2 `tests/screenshot.gd` bővül. Minden karakter × helyszín × 3 képarány kombinációhoz képernyőkép készül. Egy automata ellenőrzés figyeli, hogy a karakter látható része a biztonsági zónában van-e és nincs-e takarva. A hibás kombinációt a CI elutasítja.
- **Nincs jumpscare.** Nyomasztó, lassú rettegés: apró, visszatérő eltérések, csend, túl hosszú szünetek, ismerős arcok, amik nem öregedtek.
- Beállítások: villogás, filmzaj és rázkódás külön kapcsolhatóak (akadálymentesség).

## Ágens-szétosztás (1 fő + 6)
| Ágens | Feladat | Fő fájlok |
|---|---|---|
| **Fő (orchestrator)** | Projekt klónozása, router és fázis-enum, interfészek (GameState API) rögzítése, összefésülés, CI zöldre | `project.godot`, `location_router.gd`, `game_state.gd` |
| 1. Lore és narratíva | 14 éjszaka, karakterek, telexek, R2-akta lapok, befejezések (hu) | `data/*.json`, `docs/LORE.md` |
| 2. Eljárás és jelentés | Szabálylapok, jelentés-űrlap, eltérés-értékelés, fegyelmi skála, eseményvezérelt éjszaka-menet | `duty_room.gd`, `report_form.gd`, `night_clock.gd`, `procedures.json`, `report_schema.json` |
| 3. Fegyver, ellenőrzés, szabotázs | Fegyverszoba, fegyverkönyv, lövés, lőszer; Osztály-ellenőrzés; szabotázs; Kovács-bizalom | `armory.gd`, `weapon.gd`, `inspection.gd`, `sabotage.gd`, `weapons.json`, `inspections.json`, `sabotage.json` |
| 4. Helyszínek, 2.5D, nyomozás | Parallax jelenetek, torony, R2 ügyelet, fogda; fényképező, bizonyítékfal, térkép, távcső | `scene2_5d.gd`, `tower.gd`, `evidence_wall.gd`, `locations.json`, `evidence.json`, `tools.json` |
| 5. Látvány és post-FX | Shaderek, képgenerálási promptok, effekt-beállítások | `shaders/*`, `art/PROMPTS.md` |
| 6. Hang és QA | Dread-anomáliák hanggal, smoke test és ending_sim bővítése, validátor | `dread.gd`, `tests/*`, `tools/validate_data.py` |

A sorrend: először a fő ágens rögzíti az interfészeket, majd az 1–6. ágens párhuzamosan dolgozik, külön fájlokon.

## Minőségi mérce: jobb, mint az R2
Az R2 a minimum; minden területen túl kell lépni rajta. Konkrétan:
- az R2 `KOHEZIO_JELENTES.md` összes nyitott hibája itt meg sem jelenhet;
- nincs 70 KB-os monolit-script;
- explicit fázisgép;
- tipizált adatok;
- több helyszín, mélyebb döntési háló.
- **Tartalom:** minden karakter teljes `characters.json` bejegyzéssel készül. Ebben benne vannak a dokumentumok, a 3 kérdés feltételekkel, a tells, a 3 kimenet, egyedi szöveg és portré. Minden éjszaka telexet, szabályokat, levelet és reggeli lapokat kap. A KARAKTEREK.md és a LORE.md frissül.
- **Kohézió:** minden jelenet reagál a játékos döntéseire. Az R2 `KOHEZIO_JELENTES.md` mintájára készül egy kohéziós audit, nyitott tétel nélkül.
- **Nyelv:** először csak magyar, teljesen. Az angol fordítás később, külön lépésben készül. A kód úgy épül (`tr()` és `data_path()`), hogy a fordítás utólag csak adatfájl-munka legyen.
- **Tesztek:** CI zöld (validátor, smoke test, `ending_sim` minden befejezésre, web export).
- **Szöveg:** korhű 1986-os hivatali nyelv, az R2 hangvételében. Gépi, sablonos megfogalmazás nincs.

## Párbeszédek
- **Elágazó beszélgetések:**
  - Az R2 3 kötött kérdését felváltja egy elágazó párbeszédfa (`data/dialogues.json`). Válaszonként 2–4 opció, a beszélgetés több irányba mehet.
  - A válaszoknak következménye van: mérőket mozgatnak (Kovács-bizalom, Osztály-figyelem, Köd-szint), flaget állítanak, és új vagy elzárt ágakat nyitnak későbbi éjszakákra.
  - Az R2 `_cond_ok` feltétel-nyelve vezérli (`if` / `sets`), így minden ág tesztelhető.
  - A validátor ellenőrzi, hogy nincs-e zsákutca vagy elérhetetlen ág.
- **Beszélgetések a stábbal, nemcsak az átkelőkkel:**
  - **Kovács:**
    - éjjelente 1–2 beszélgetés (tea, cigi, szolgálatátvétel);
    - a téma épül: Vida, 1978, a lánya, a paprika, Szabó vallomása;
    - minden beszélgetés bizalmat mozgat.
  - **Fokos 2511:**
    - rádión vissza lehet szólni nekik: utasítás, ugratás, vagy igazságot tenni a vitájukban;
    - ha nekik adsz igazat, a következő jelentésük másképp hangzik.
  - **Telefon:**
    - Erika, Lukács Erzsébet, a szegedi parancsnokság ügyeletese, Postás Kálmán, és néha „Kettes”;
    - mindegyik saját beszélgetésfa, saját ívvel.
- **Karakteres hangok** (`docs/HANGOK.md`, minden szereplőnek beszédlap):
  - Kovács: rövid, száraz, csak kettesben humoros; soha nem hazudik, inkább hallgat.
  - Fokos 2511: Dezső lassú, alföldi, mindenre van egy mondása; Péter gyors, pesti, ideges, mindent tud jobban. Egymás szavába vágnak.
  - Mirko: törött magyar szerb szavakkal, mindig vidám, minden éjjel új kifogás.
  - Volkov: hibátlan, merev, tankönyvi magyar; soha nem mondja ki, mit akar.
  - Az Osztály-ellenőr: csak szabályzat-idézetekben és paragrafusokban beszél.
  - Erika: szeretetteljes, fáradt, gyakorlatias; a kisfiukról mesél.
  - „Kettes” (Lukács): töredezett, félbehagyott mondatok, mindig egy nyommal.
  - Tücsök: halk, számokba kapaszkodik.
  - Halász Mihály: a hal és a víz nyelvén beszél mindenről.
- **Visszakérdeznek Szabótól:** az R2 `_ask_back` bővítése. Az átkelők 1978-ról, az aktáról, a családjáról kérdeznek. Szabó nekik is hazudhat, és ezt később visszakapja.
- **Futó poénok:** Mirko kifogásai, Fokos „nyula”, Kovács paprikája, a hősugárzó, ami mindig kialszik. Ezek a nyomasztás közti levegővételek, és a zárásokban visszatérnek.
- **Korhű nyelv és utalások (1986):** „elvtárs”, Trabant-várólista, Szabad Európa Rádió (tilos), kávé a jugoszláv piacról, „maszek”, Kossuth rádió. Hiteles, de nem nosztalgikus.
- **Felelős:** 1. ágens (szövegek, `HANGOK.md`), 2. ágens (párbeszédfa-motor, `dialogue.gd`); a validátor a 6. ágensé.

## Animációk – saját mozgásnyelv: „papír és köd”
**Alapelv:** minden mozgás vagy a papírmunka fizikáját, vagy a Köd lassúságát követi. Nincs általános UI-animáció: nincs felúszó, ugráló, rugózó, csillogó gomb. Ami mozog, annak súlya, anyaga és hangja van.

**Papír (a hivatal kézzelfoghatósága):**
- **Írógép:** a feliratok és űrlapok betűnként jelennek meg. A sorok kissé elcsúsznak, a betűk festéke egyenetlen, a sor végén kocsi-vissza hang és apró ugrás. (Az R2 írógépes felirataira épül.)
- **Pecsét:** súlyos lenyomás. Rövid megállás, a tinta szétterül, a pecsét pár fokkal ferdén marad. Minden pecsét kicsit más.
- **Iratok:** súrlódással csúsznak a pulton, a széleik enyhén hullámosak. Ajtónyitáskor a huzattól megemelkednek.
- **Telex:** a papírszalag szaggatottan, kattogva tolódik ki. A betűk sorról sorra jelennek meg.
- **Bizonyítékfal:** a piros fonal valódi feszességgel lóg. Helyes kapcsolatnál megfeszül, hibásnál ellazul és lecsúszik.
- **Éjszakaváltás:** nincs elsötétülés. Az ügyeleti napló lapja fordul, és rákerül az új dátum pecsétje.
- **Reggeli lapok:** egyenként, tompa koppanással esnek a pultra, enyhén szétcsúszva.

**Köd (a természetellenes lassúság):**
- **Rétegekben mozog, mint egymásra rakott iratok:** vízszintes sávok csúsznak el egymáson, különböző sebességgel. Nem gomolyog, mint a szokásos köd. Ez a játék vizuális aláírása.
- **Elnyeli a fényt:** ahol a Köd sűrűbb, a nátriumlámpa fénye nem halványul, hanem eltűnik, mint egy kivágott folt.
- **A rekedtek jelei:** csak akkor mozdul valami, ha éppen nem oda nézel (a látómező szélén). Lassú, csendes, soha nem hirtelen.

**Szereplők:**
- Az R2 kód-vezérelt légzése és ringása marad. A hideg miatt mindenki leheletfelhője látszik.
- **Hasonmás:** nincs leheletfelhő, a tükörképe egy pillanatot késik, és túl egyenletesen mozog (túl gondos utánzás).
- **Kovács:** apró, emberi mozdulatok: csavarhúzót forgat, teát kavar, a bögrét szó nélkül odatolja.

**Szabó (első személy):**
- A keze lassan, a súlyuk szerint mozog: cigi, toll, pecsét, fegyver.
- Magas `dread` mellett a kéz enyhén remeg, az aláírás kissé csúnyább lesz. Ez csak hangulat, a játékmenetet nem nehezíti.

**Átmenetek:**
- **Helyszínváltás:** ajtónyitás, hideg levegő (lehelet-pára a képernyő szélén), a következő helyiség fénye beömlik. Nincs áttűnés.
- **Lövés:** egy villanás és vágás, utána csend és a szállingózó füst.

**Technika és szabályok:**
- Godot Tween és AnimationPlayer, a Köd-rétegek és a pára shaderrel. A meglévő `fog.gdshader` és `postfx` bővül.
- Minden animáció megszakítható, és egy érintéssel átugorható. Időnyomás nincs, de a várakozás sem kötelező.
- „Csökkentett mozgás” kapcsoló: a Köd-rétegek lassabbak, nincs remegés, a pecsét azonnal megjelenik.
- Felelős: 5. ágens (látvány és animáció), 6. ágens (hangok, minden mozgáshoz saját hang).
- **Mozgásnyelv-specifikáció (az animáció-specialista ágens anyaga, `docs/MOTION.md`-be kerül):**
  - **Három mozgásfajta, soha nem keverve:**
    - gépek léptetnek (írógép, telex, tárcsa) valódi ütemben;
    - emberek sodródnak, alacsony, szabálytalan zajjal;
    - a Köd fiókszerűen csúszik, megáll és pihen.
  - Nincs rugózó vagy visszapattanó ív. Minden fontos tett után legalább 400 ms teljes mozdulatlanság jön. Átmenet csak fizikai (lapfordulás, ajtó) vagy kemény vágás.
  - **A Köd elnyeli a fényt:** a lámpák, a nedves aszfalt tükröződése és végül az asztali fény sorban eltűnik. Valódi mélységben álló rétegek, fiókszerű be-csúszás. A hang is tompul: mélyáteresztő szűrő a környezeti hangon.
  - **Pecsét:** csak az árnyéka látszik, ahogy közeledik és élesedik. Ütés 675 ms-nál, 1 képkockás lökés, minden lenyomat más (szög, nyomás, száraz foltok). A következmény később és csendben jön.
  - **Telex:** valódi 50 baud, karakterenként 150 ms, léptetve.
  - **Szabó kezének remegése:** valódi élettani frekvencia (8,7 és 10,3 Hz). Csak látvány, az érintési pontok nem mozdulnak.
  - **Hasonmás:** nincs lehelet, tökéletes szinuszos ringás, a tükörkép 220 ms-ot késik.
  - **Lövés:** 1 villanó képkocka, kemény vágás, 3 mp csend.
  - **Godot:**
    - Compatibility renderer;
    - negyed felbontású Köd-sűrűség viewport, félfelbontású fényréteg, egy kompozit shader (ACES tónus, emelt feketék, 24 fps-es szemcse);
    - a Köd-rétegek festett lapok `Parallax2D`-ben, folyástérképpel;
    - a pecsét adatként tárolva (helyzet, szög, nyomás, seed), így menthető és determinisztikus;
    - a cérna Verlet-kötél;
    - egy `Motion` autoload a „csökkentett mozgás” és az átugrás kezelésére.
  - A böngészős minta (raymarch) csak látványreferencia, a játékba a kártyás megoldás kerül.
- **Referencia:** az animáció-specialista ágens mozgásnyelv-leírása és élő mintája. Ha az nem győz meg, a jóváhagyás után első lépésként egy Figma-fájl készül a Köd-shaderhez, második véleményként. Ehhez a felhasználó külön engedélye kell, mert a Figma-fiókjában hoz létre fájlt.

## Navigáció, befejezések megjelenítése, tesztelés
- **Navigáció:**
  - Minden helyszínen látható ajtók és lépcsők, érintésre, a fikción belül.
  - Nincs időköltség és nincs térkép-menü.
  - A `location_router.gd` kezeli.
- **UI-irány:** a jóváhagyott ügyeleti jelentés-mockup:
  - nátriumnarancs és ködzöld;
  - írógépes űrlap, telex balra, rádió jobbra;
  - hivatali keskeny grotesk betű.
  Ez a mérce minden képernyőhöz (5. ágens).
- **Befejezések:** R2-stílusú illusztrált lapok, utána epilógus minden fontos szereplőről (Kovács, Fokos 2511, Tücsök, Erika, Volkov, Mirko, Halász, a Kórus, Dundi Dagi kölyke) a döntések alapján.
- **Tesztelés:**
  - Minden felvonás után (1–4., 5–9., 10–14. éjszaka) web buildet kap a felhasználó kipróbálásra.
  - A visszajelzés alapján javítunk, mielőtt a következő felvonás elindul. Az automatikus tesztek ettől függetlenül folyamatosan futnak.

## Megjelenítési döntések
- **Szabó:** első személyű. Csak a keze látszik (űrlap, cigi, fegyver). Az arca csak az ablak tükröződésében tűnik fel, ha felkapcsolod a villanyt. Ez horroreszköz is: a tükörkép néha késik.
- **Erőszak:** visszafogott. A lövés egy hang és egy villanás, utána vágás. A következmény a jelentésben és a reggeli lapon látszik, vér közelről nincs.
- **Stáb-képek:**
  - Kovácsnak 4–5 arckifejezés: száraz, fáradt, dühös, nevet, gyászol. A bizalom és a történet szerint vált.
  - Fokos 2511: két portré rádiós keretben.
  - Az átkelők egy képet kapnak, mint az R2-ben.
- **Reggeli lapok:** papírkupac, mint az R2-ben:
  - telex-megjegyzés;
  - parancsnoki értékelés;
  - cikk egy kitalált megyei lapból (*Tiszamenti Hírlap*);
  - levél vagy cetli.
  A döntések következményei itt látszanak.

## További döntések
Ahol nem volt preferenciád, ott a meglévő rendszerekhez illőt választottam:
- **Új hasonmás-jelek (1986):** az R2-esek maradnak (lehelet, árnyék, UV, macska), és jön két új, a meglévő eszközökre építve:
  - **a fotó reggel mutatja:** az azonnali fényképező képe csak reggelre hívódik elő teljesen, és a hasonmásnál elmosódott. Dönteni előtte kell, a bizonyosság utána jön;
  - **a tükörkép késik:** villanyfénynél az ablak tükröződésében a hasonmás egy pillanattal később mozdul.
- **Kovács sorsa:** biztos pont. Mindig ember, és mindig marad. A következmény csak a bizalma és a hangulata.
- **Erika és a kisfiuk:** fenyegetés csak az Osztály lehallgatása. Erika csak a „Röszke kicserélve” befejezésben szól más hangon.
- **Hangnem:** reményteli vég lehetséges, de drágán. „A Köd elzárása” valódi remény, de mindig van ára: Szabó karrierje, és valaki, akit nem tudott megmenteni.

## Projekt helye és indulás
- **Helyben:** `C:\Users\nagya\Documents\Rautopalya`. A munkamenet jóváhagyás után ide költözik.
- **Kiindulás:** az R2 nyilvános repójának klónja (`git clone https://github.com/narnold0140-web/R2`), új git-történettel.
- **GitHub:** új repó `narnold0140-web/Rautopalya` néven, saját GitHub Pages címmel. A `gh` nincs telepítve: a repót a felhasználó hozza létre, vagy jóváhagyásával telepítjük a `gh`-t. Push csak a felhasználó jóváhagyásával.
- A CI (`build.yml`) az új repón ugyanúgy fut.

## Keretek
- **Hang:** nincs beszélt szöveg, mint az R2-ben. Írógépes feliratok, hangeffektek, rádiózaj.
- **Szabálylap:** épülő. Éjjelente 1–2 új szabály, egyszerre legfeljebb 5 aktív. Mobilon is átlátható.
- Platform, mint az R2-nél: iOS, Android és Web; érintéses vezérlés, 1280×720 fekvő; magyar (angol később).
- Képek: promptcsomag, a felhasználó a ChatGPT-ben generál és ide tölti fel, referenciaképekkel, filmes festett realizmus, közös stíluslappal (lásd „Látványvilág”).
- **Kiadás:** ingyenes, mint az R2: GitHub Pages web build, nem kereskedelmi. Ha később fizetős lenne, a Suno-zenéket fizetős csomaggal újra kell generálni.
- **Zene:** Suno, mint az R2-nél (a nem kereskedelmi kiadás miatt rendben van).
- **Nehézség:** egy, kiegyensúlyozott, mint az R2-nél.
- **Mentés:**
  - az R2 rendszere: automentés minden reggel és 3 slot;
  - mellé „éjszaka újrakezdése” opció, hogy egy rossz éjszaka ne törje meg a 14-et;
  - mentési verzió: v3, `_migrate()`-tel.
- **Akadálymentesség:**
  - az effekt-kapcsolókon felül minden hangjel vizuálisan is megjelenik feliratként (rádió, telefon, suttogás, léptek, jelzőpult);
  - időnyomás eleve nincs a játékban.

## Szállítás: 14 éjszaka egyben
Egy kiadás lesz, de felvonásonként épül. Minden felvonás végén a felhasználó játszható web buildet kap:
1. **Alap:** interfészek, router, mentés v3, intró és kánon-választás (fő ágens).
2. **I. felvonás (1–4. éj):** fülke, jelentés, fegyverszoba, Kovács, torony, első ellenőrzés; ehhez a tartalom, képek, hang. → felhasználói teszt.
3. **II. felvonás (5–9. éj):** Fokos, rádió, telefon, magnó, R2 ügyelet, bizonyítékfal, fogda, Lukács üzenetei; tartalom. → felhasználói teszt.
4. **III. felvonás (10–14. éj):** szabotázs, végső jelentés, minden befejezés és epilógus, achievementek. → felhasználói teszt.
5. **Felülvizsgálat:** minden ágens átnézi a többiek munkáját is, hogy minden gördülékenyen menjen. Szempontok: a rendszerek együtt működnek, a 14 éjszaka végigjátszható, nincs elakadás vagy kódhiba. A hibákat a fő ágens összesíti és javíttatja.

## Verifikáció
- `tools/validate_data.py` zöld, beleértve a szál-zárás (`thread_id` → `closure`) ellenőrzést.
- Headless smoke test: a jelentés-eltérés számítása, a lőszer-elszámolás, a mentés v2→v3 migráció és a helyszínváltás.
- `ending_sim`: a 6 kánon × 8 befejezés mátrix minden érvényes cellája elérhető.
- Web export futtatása a Browser pane-ben; az 1. éjszaka végigjátszása, képernyőképek a 2.5D post-FX-ről.
