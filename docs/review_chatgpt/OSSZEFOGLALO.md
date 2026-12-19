# Rautópálya – áttekintő csomag játéktervezési felülvizsgálathoz

**Kérés a felülvizsgálónak:** ez egy fejlesztés alatt álló játék I. felvonása. Kérlek, **játéktervezői szemmel** nézd át:
mechanikák, ritmus, motiváció, közlekedés a helyiségek között, olvashatóság. A kódot nem kell átnézni.
A végén a „Kérdések” részre válaszolj, konkrét, megvalósítható javaslatokkal.

## A csomag tartalma
- `OSSZEFOGLALO.md` – ez a fájl: a játék röviden, a mechanikák állapota, az ismert gyengeségek.
- `TERV.md` – a teljes tervdokumentum (lore, 14 éjszaka, minden tervezett rendszer). Hosszú; háttérnek.
- `naplo.txt` – egy gépi végigjátszás lépésnaplója (az I. felvonás 4 éjszakája, 20 döntés).
- `kepek/` – képernyőképek ugyanebből a végigjátszásból (fülke, iratok, kérdések, fegyverszoba, torony,
  párbeszédek, lezárás, szemle). A fájlnév mondja meg, hányadik éjszaka és milyen pillanat.
- `adat/` – a játék tartalmi adatai (JSON): éjszakák, átkelők, párbeszédek, helyiségek, Szabó belső monológja.

## A játék egy bekezdésben
1986 február, Röszke, autópálya-határátkelő. Első személyű, történetvezérelt horror, egy korábbi játék
(„R2”, 1978) folytatása. A játékos Szabó Gergely százados, éjszakai ügyeletes. 1978-ban ő írta alá egy
eltüntetett kolléga (Lukács) ügyének hamis lezárását, és ez most visszajön. A határon esténként Köd jön, és vele
olyan emberek, akiket papíron „eltüntettek”; köztük hasonmások. Az átkelőknél dönteni kell: **beengedés,
visszairányítás, elkülönítés**. Nincs időnyomás, nincs jumpscare: lassú, hivatali, nyomasztó hangulat.
Telefonon (iPhone) és weben is fut, magyar nyelvű, ingyenes.

## Egy éjszaka menete (I. felvonás, 1–4. éj)
1. **Szolgálatátvétel:** telex (az éjszaka parancsai és szabályai), a 2. éjtől fegyverkiadás a fegyverszobában
   (a pisztolyt és 7 töltényt magadnak adod ki, kétszer írsz alá).
2. **Fülke:** 4–6 átkelő. Eszközök (a festett fülke tárgyai a gombok, a nevük csak rámutatáskor dereng):
   iratok, kérdések, lehelet az üvegen (a hasonmásnak nincs lehelete), lámpa, kartoték, átkelőnkénti különleges
   próba. Döntés a pecséttel: Szabó keze lepecsételi az átkelési lapot (rövid animáció), a lap a tálcára kerül.
3. **Közben:** a 3. éjtől riasztás a toronyból (panoráma, távcső, a holtágnál egy integető asszony); éjfélkor
   Kovács törzszászlós (a helyettes) teát hoz, beszélgetés választásokkal.
4. **Lezárás:** fegyver-visszavétel (töltényszámolás; néha eggyel több töltény van a tárban – anomália),
   jelentések kitöltése az ügyeleti szobában (legördülős űrlap; lehet hazudni is).
5. **Reggel:** a 4. reggel az Osztály ellenőre szemlét tart (kérdések a jelentéseidről).

## Mechanikák és állapotuk
| Rendszer | Állapot |
|---|---|
| Átkelők ellenőrzése, 3 döntés, okkódok, hasonmás-jelek | kész (20 festett átkelő) |
| Szabó keze: pecsételés az átkelési lapra, tálca | kész |
| Ügyeleti jelentés (legördülős, igaz/hiányos/hamis értékelés), fegyelmi skála | kész |
| Fegyverszoba: kiadás, visszavétel, többlettöltény-anomália | kész |
| Torony: panoráma a Köd-szint szerint, távcső, riasztás elbírálása, integetés | kész |
| Osztály-szemle (4. reggel) | kész |
| Helyiségek közti járás (fülke, ügyeleti szoba, fegyverszoba, torony) | kész, de lásd a gyengeségeket |
| Kovács helyettesít, ha elhagyod a fülkét (az átkelő vár), visszatéréskor röviden jelent | kész |
| Szabó belső monológja (dőlt felirat: belépéskor, csendben, a toronyban, fordulópontokon) | kész (140 sor) |
| Kovács-párbeszédek (8 fa, választásokkal, hangulat szerinti portréval) | kész, tesztelés alatt |
| Feszültség (nem mérő, csak hatások: csendes anomáliák, sötétedés) | adat kész, még nincs bekötve |
| Cigi (hamutartó, feszültség oldása), piros jegyzetfüzet | terv |
| II–III. felvonás (5–14. éj): bizonyítékfal, fogda, régi ügyelet, szabotázs, befejezések | terv |

## Megjelenítési döntések (szándékosak)
- Nincs gombsor: a festett tárgyak a gombok; feliratok keret nélkül, a kép alján (film).
- Az ajtók mindig látható szöveglinkek a kép szélén; a zárt ajtó halvány, kattintásra megmondja, miért zárt.
  Jelzőpötty, ha ott dolgod van. Belépéskor a helyiség neve egy pillanatra.
- Szabó gondolata dőlt, halvány, soha nem egyszerre a beszéddel; kattintásra eltűnik.
- Mozgásnyelv „papír és köd”: súlyos, lassú, rugózás nélkül; minden fontos tett után rövid csend.

## Ismert gyengeségek (amiről véleményt kérek)
1. **A járás üres.** Az I. felvonásban a fülke mellett csak az ügyeleti szoba és a fegyverszoba érhető el, és
   ezekben éjszaka közben szinte nincs mit csinálni. A torony csak riasztáskor nyílik. Kevés az ok felállni.
2. **A fülke elhagyásának nincs tétje.** Távollétedben az átkelő egyszerűen vár (időnyomás szándékosan nincs).
3. **Ritmus.** Egy éjszaka kb. 5 átkelő, mindegyik ugyanazzal a mintával (iratok → kérdés → próba → pecsét).
   Félő, hogy a 2–3. éjszakára ismétlődővé válik.
4. **Felfedezhetőség.** A tárgyak neve csak rámutatáskor látszik (telefonon az első éjjel egyszer felvillan).
5. **Szöveg mennyisége.** Sok a felirat (párbeszéd, narráció, gondolat, telex); lehet, hogy túl sok olvasnivaló.

## Kérdések
1. Hogyan lehetne minden helyiségbe érdemes bemenni anélkül, hogy kötelező körbejárás legyen belőle?
2. Hogyan legyen tétje a fülke elhagyásának időnyomás nélkül (a játék alapelve: nincs időkorlát)?
3. Mi az, ami a képek és a napló alapján a 2–4. éjszakára ellaposodik, és mivel törnéd meg?
4. A négy éjszakából melyik pillanat a leggyengébb, és melyik a legerősebb?
5. Mit hagynál el vagy vonnál össze, hogy kevesebb legyen az olvasnivaló, de ne vesszen el a hangulat?
6. Adj 5–8 konkrét, priorizált javaslatot (hatás / ráfordítás), ami az I. felvonás élményét a legjobban javítja.
