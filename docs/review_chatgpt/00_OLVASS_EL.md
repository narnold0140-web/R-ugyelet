# Rautópálya – a teljes játék tervezete felülvizsgálatra

**Kérés:** kérlek, nézd át **játéktervezői szemmel** a teljes játékot (14 éjszaka, 3 felvonás, 8 befejezés).
A kódot nem kell nézni. A válaszod formáját lásd a fájl végén.

## A csomag
| Fájl | Mi ez | Állapot |
|---|---|---|
| `00_OLVASS_EL.md` | ez: útmutató, szempontok, ellentmondások, kérdések | |
| `I_felvonas.md` | 1–4. éj, ahogy **most a játékban van** (az adatfájlokból generálva) | megépítve, játszható |
| `II_felvonas.md` | 5–9. éj, éjszakánkénti tervezet | tervezet, még nincs jóváhagyva |
| `III_felvonas.md` | 10–14. éj és a **befejezések** | tervezet, még nincs jóváhagyva |
| `TERV.md` | az eredeti tervdokumentum (lore, „Mi a Köd”, rendszerek) | háttér, hosszú |
| `naplo.txt`, `kepek/` | az I. felvonás gépi végigjátszása: lépésnapló és 16 képernyőkép | |
| `adat/` | az I. felvonás tartalmi adatai (JSON) | |

## A játék röviden
1986 február, Röszke, autópálya-határátkelő. Első személyű, történetvezérelt, lassú horror. A játékos Szabó Gergely
százados, éjszakai ügyeletes, aki 1978-ban aláírta egy eltűnt kolléga (Lukács) ügyének hamis lezárását. Esténként
Köd jön, és vele olyan emberek, akiket papíron „eltüntettek”, köztük hasonmások. Az átkelőknél: **beengedés,
visszairányítás, elkülönítés**. Mellette jelentések (lehet hazudni), fegyver-elszámolás, torony, nyomozás,
bizonyítékfal, szabotázs, és a 14. éjjel a végső jelentés. **Nincs időnyomás és nincs jumpscare.** iPhone-on és
weben fut, magyarul.

**Ami már megvan (I. felvonás):** átkelők és döntés, Szabó keze (pecsét az átkelési lapra), jelentés-űrlap,
fegyelmi skála, fegyverszoba, torony, reggeli szemle, helyiségek közti járás (mindig látható ajtók, Kovács
helyettesít), Szabó belső monológja, Kovács-párbeszédek hangulat szerinti portréval.

## Szempontok (ezekre figyelj különösen)
1. **Mechanikák és ritmus:** minden éjszakának legyen új és tartós oka; ne ismétlődjön; a helyiségek közti
   járásnak legyen értelme (ez ma a leggyengébb pont: a fülkén kívül kevés a dolgod).
2. **Történet és szálak:** ellentmondások, lezáratlan szálak, a befejezések elérhetősége és érthetősége.
3. **Nehézség és érthetőség:** tudja-e a játékos, mit csinál és miért; nem túl sok-e a szabály és az olvasnivaló.
4. **Mobil (iPhone) élmény:** érinthetőség, olvashatóság, rövid játékalkalmak (egy éjszaka most kb. 15–20 perc).
5. **Horror és hangulat:** működik-e a lassú, hivatali nyomasztás; hol törik meg.
6. **Döntések tétje és újrajátszhatóság:** érezni-e a döntések súlyát; megéri-e másodszor, más kánonnal végigjátszani.

## Ellentmondások a tervben (a tervezetek írói találták, összefésülve)
Ahol a tervezet javasolt megoldást, az a II/III. fájlban az adott éjszakánál olvasható.

**Nagy, a befejezéseket érintő:**
1. **Lukács sorsa nincs a 6 R2-kánonhoz rendelve,** és a két tervezet **eltérően** rendeli:
   II. felvonás: hasonmás = hajnal, kicserelt_falu; hamisan ÁTVÉVE = kod, uj_ellenor; önként ment = anya, visszateres.
   III. felvonás: hamisan ÁTVÉVE = uj_ellenor, kod; önként ment = visszateres; hasonmás = hajnal, kicserelt_falu, anya.
   Ráadásul az önként ment Lukács 6. éji beengedése a Köd szabályai szerint végleg kiszabadítaná (szétveri a
   „Lukács kiszabadítása” befejezést), és a 6. következtetés („november 16-án vették át”) ott nem igaz.
2. **Ferike (Tücsök) sorsa** sincs kánonhoz rendelve; ha az R2-ben visszaküldték, a 10. éjjel nem kelhetne át,
   és a titkos befejezés nem lenne elérhető mind a 6 kánonnal.
3. **Szabotázs:** éjjelente csak egy lehet, a Lukács-befejezés viszont fogda- vagy szektor-szabotázst kér, miközben
   az R2-akta kérelméhez a telexvonalat is el kell vágni.
4. **Az R2-akta kérelme önbeismerés,** ami fegyelmit hoz, és formálisan a Kudarc-befejezés felé tolja a játékost.
5. **Befejezés-lyukak:** lezáró jelentés legalább 4 bizonyítékkal, tagság nélkül; feltáró jelentés kérelem, másolat
   és szabotázs nélkül; kiszivárogtatás alacsony Osztály-figyelemmel. Ezekre nincs befejezés.
   „A Köd elzárása” feltételei között nincs ott a feltáró jelentés.
6. **A rádióamatőr** felszerelését a 13. éjjel lefoglalják, ha nem kapott másolatot, a végső jelentés viszont csak a
   14. éjjel készül.

**Közepes:**
7. **A vásári kérdés:** a 6. éjjel használható volna, de az anyai levél, amelyből jön, csak a 11. éjjel érkezik.
8. **Torony:** a TERV szerint csak riasztáskor nyit, a titkos befejezés és egy teljesítmény viszont „minden
   toronyéjszakán” visszaintegetést kér. A II. felvonás tervezete ezért minden éjre riasztást tesz.
9. **Fogda:**
   - egy helyen bármikor elérhető, máshol csak eseményhez kötve;
   - nincs tisztázva, létezett-e 1978-ban (a 7. bizonyíték Lukács 1978-as karcolata);
   - a karcolat nem vihető el, így az „eredeti darab kell” szabály rá csak fényképpel teljesülhet.
10. **Az 5. bizonyítéknak két forrása van** (a rádióamatőrtől vagy a magnódobozból). Nincs eldöntve, melyik az eredeti.
11. **A révész:** ha a 8. éjjel szabályosan elfogják, a 11. éji zárása csak akkor marad meg, ha szabadul.
12. **Mirko 12. éji zárása** a plombafeltörést „szabályosnak” mondja, a szabálylap szerint viszont TIR-plombát a
    fülke nem bont.
13. **Kardos Ilona**, ha a kánonban ember: a Köd szabálya szerint a következő ködös éjjel vissza kellene hívni.
14. **Az „Ellenőr”** a TERV szerint egyszer, a 13. éjjel jelenik meg, a 4. reggeli szemlén mégis ő a beszélő.

**Kicsi, adat- vagy szövegszintű:**
15. **A fegyverkönyv anomáliáinak időzítése** eltér a TERV-től.
16. **Lukács aláírásának dátuma:** a TERV szerint az eltűnése utáni napon, az adatban két nappal utána.
17. **Az AMD-65 kiadása** a 3. vagy az 5. éjtől.
18. **A hasonmás UV alatt:** a TERV szerint száraz, a szabálylap szerint fut a tintája.
19. **A cetli_02** már a 3. éjjel a 8. éji bizonyítékra mutat.
20. **A kvóta-séma** csak plafont tud, elvárást nem.
21. **Tücsök számolásának kezdete:** 1977 vagy 1978.
22. **A Kórus** „szegedi fellépésre kel át”, pedig Röszke és Szeged között nincs határ.
23. **Halász** három átkelésének éjszakái nincsenek megadva.
24. **Volkov kulcsmondata** („Nem a Ködöt kell elzárni, hanem az aktákat kinyitni.”) ütközik egy írási szabállyal.
    Kánon, maradhat, de csak egyszer hangozzon el.

## Kérdések
**Az egészről**
1. Melyik 3 dolog vinné a legtöbbet előre az egész játékon? (hatás / ráfordítás szerint)
2. A három felvonás ívében hol ül le a feszültség, és mivel emelnéd?
3. A 14 éjszaka sok-e egy mobiljátékhoz? Ha rövidítenél, mit vonnál össze?

**I. felvonás (megépítve)**
4. A képek és a napló alapján mi lapos, mi működik? Mi tenné érdemessé a fülke elhagyását időnyomás nélkül?

**II. felvonás (tervezet)**
5. Jó-e az új mechanikák bevezetési sorrendje (rádió, Lukács, R2 ügyelet és bizonyítékfal, telefon és magnó,
   fogda)? Nem túl sűrű-e?
6. A „mindig látszik a következő átkelő, Kovács csak betű szerint dolgozik” megoldás elég tétet ad-e a távozásnak?

**III. felvonás és befejezések (tervezet)**
7. Érthető-e a játékosnak, mi kell az egyes befejezésekhez, anélkül, hogy kimondanánk?
8. Melyik befejezés gyenge vagy elérhetetlen a gyakorlatban?

**Ellentmondások**
9. Az 1–6. pontra (Lukács és Ferike kánonja, szabotázs, önbeismerés, befejezés-lyukak, rádióamatőr) adj egy-egy
   konkrét döntési javaslatot. Lukácsnál: melyik kánon-leképezést választanád (a II. vagy a III. felvonásét), és miért?

## A válasz formája
1. Rövid összkép (5–8 mondat).
2. A 6 szempont szerint, szempontonként legfeljebb 5 pont, mindegyiknél: probléma → javaslat → hatás/ráfordítás.
3. Válasz a kérdésekre, számozva.
4. A végén priorizált lista: 10 legfontosabb változtatás.
