# Sorompó – játéktervezési dokumentum

**Műfaj:** 3D souls-like akció-RPG, harmadik személyű kamera
**Platform:** iOS (elsődleges), Android, web, PC
**Motor:** Godot 4.4, Mobile renderer

---

## 1. Alaphelyzet

Te vagy az utolsó határőr egy olyan határon, amelyről már senki sem tudja, mit választ el mitől. Az országok rég megszűntek, a határ viszont megmaradt. Minden éjjel lezárod a sorompót, de reggelre a ködön túlról mindig átjön valami.

**A nagy kérdés:** mit őrzöl valójában, és kitől? A befejezések azon múlnak, hogy átengedsz-e bárkit.

### Hangulat
Köd, nádas, rozsdás sorompók, petróleumlámpa, pecsételő, ázott iratok. Időtlen, kelet-európai határvidék. Nem egy konkrét történelmi kor, hanem annak az emléke.

---

## 2. Fő ciklus

> Járőrözöl → harcolsz → iratokat szedsz → a sorompónál dönteni kell: elkobzod vagy átengeded → az őrbódéban pecsétekből erősödsz → a köd újratermel → tovább mész.

---

## 3. Pecsétrendszer (valuta és XP)

### Források
| Forrás | Mennyiség | Megjegyzés |
|---|---|---|
| Ködcsempész | ~45 | sok van belőlük |
| Batyus | ~160 | nagy, nehéz ellenfél |
| Volt bajtárs | sok + névvel ellátott irat | lore-darab |
| Elhagyott postazsák | változó | eldugott helyeken |
| Szolgálati napló | kevés | lore |
| **Igazoltatás – elkobzás** | +150 | a legnagyobb kísértés |
| **Igazoltatás – visszaküldés** | +30 | semleges |

### Igazoltatás
Nem támadó utazók érkeznek a sorompóhoz. Az irataik megnézése után három döntés lehetséges:

| Döntés | Jutalom | Következmény |
|---|---|---|
| **Elkobzás** | sok pecsét | az utazó ködlénnyé válik, és ellenfélként tér vissza |
| **Átengedés** | semmi | később segít: rövidítést nyit, árul valamit, vagy beszáll egy bossharcba |
| **Visszaküldés** | kevés | semleges; nem tudod meg, ki volt |

Rejtett számlálók: `mercy` (átengedések) és `confiscations` (elkobzások). Ezek döntik el a befejezést. A játék soha nem mondja meg, hogy jó vagy rossz döntést hoztál.

### Költés (az őrbódénál)
- **Rangfokozat** (szintlépés): ára `100 + (rang − 1) × 60`
  - **Kitartás**: +12 életerő
  - **Fegyelem**: +9 stamina
  - **Erő**: +10% sebzés
  - *Éberség* (később): szélesebb parry-ablak, kritikus találat
- **Felszerelés fejlesztése** (később)
- **Lámpaolaj-bővítés** (később): több gyógyító töltet

### Halál
- Minden nálad lévő pecsét egy **irattáskában** marad a halálod helyén.
- Ha visszaérsz és felveszed, mindet visszakapod. Ha útközben megint meghalsz, elvesznek.
- *Később:* amíg a táska kint van, egy ködcsempész vadászni kezd rá. Ha ő ér oda előbb, tőle kell visszaszerezned.

### Vörös pecsét (később)
Ritka, bossoktól és fontos elkobzásokból származik. Különleges képességekre költhető.

---

## 4. Harcrendszer

### Stamina
Minden cselekvés staminát fogyaszt. Ha elfogy, nem tudsz kitérni. Használat után 0,55 másodperc szünet, majd 38/s visszatöltődés.

| Mozdulat | Stamina | Időzítés | Sebzés | Tartás-sebzés |
|---|---|---|---|---|
| Könnyű ütés | 15 | találat 0,20 s, vége 0,48 s | 22 | 12 |
| Nehéz ütés | 30 | találat 0,52 s, vége 0,95 s | 48 | 40 |
| Gurulás | 20 | 0,55 s, i-frame 0,04–0,38 s | – | – |
| Futás | 14/s | gurulás-gomb nyomva tartása | – | – |
| Blokk *(később)* | ütésenként | | | |
| Parry *(később)* | kevés | szűk ablak | | |

- A könnyű ütés 3-as kombóvá láncolható. Az utolsó harmadban bármelyik mozdulatra át lehet váltani.
- **Input-buffer:** 0,25 s. A korán megnyomott gomb nem vész el.
- **Hátulról ütés:** dupla sebzés.
- **Célpont-rögzítés:** a kamera és a karakter a célpont felé fordul.
- **Lámpaolaj (gyógyítás):** 1,1 s animáció, +45 életerő, közben csak lassan mozoghatsz.

### Tartás (poise)
Az ellenfeleknek rejtett tartás-mércéjük van. Ha eltörik, 1,4 másodpercre megtántorodnak. *Később:* ilyenkor „Igazoltatás” kivégzés hajtható végre (nagy sebzés + bónusz pecsét).

### Fegyverek
| Fegyver | Stílus | Különlegesség | Állapot |
|---|---|---|---|
| **Sorompórúd** | lassú, nagy hatótáv | rúdugrás | ✅ alap |
| Szurony | gyors szúrás | hátulról kritikus | tervezett |
| Bélyegző | buzogány | 3 jelölés = extra sebzés | tervezett |
| Láncos zár | ostor | lehúzza az ellenfelet | tervezett |

### Képességek (Szolgálati hűség mérce, később)
- **„Megállj!”**: kiáltás, megdermeszti a közeli ellenfeleket
- **Lámpafény**: a ködlények sebezhetővé válnak tőle
- **Sorompó lezárása**: ideiglenes fal

### A köd (később)
- Ködben lassabban töltődik a stamina.
- A lámpa eloszlatja a ködöt, de akkor egykezes fegyvert kell használnod: **láss, vagy üss erősebben**.

---

## 5. Ellenfelek

| Ellenfél | Mit tanít | Állapot |
|---|---|---|
| **Ködcsempész** | alap ütés és kitérés; 0,65 s jól látható felhúzás | ✅ |
| **Batyus** | tartástörés nehéz ütéssel; 1,0 s felhúzás | ✅ |
| **Szökevény** | gyors; az elkobzott utazóból lesz | ✅ |
| Volt bajtárs | tükörharc, parry | tervezett |
| Ködkutya | falka, csak lámpafénynél sebezhető | tervezett |

**Ellenfél-állapotgép:** tétlen → üldözés → felhúzás (felizzik) → csapás → kifújás → … Ha 26 méternél messzebb kerül az otthonától, visszamegy és visszagyógyul.

### Bossok – a régi parancsnokok
- **A Vámos**: bélyegzővel támad, a lepecsételt talaj sebez, az aréna szűkül.
- **A Kapitány**: összenőtt az őrtornyával. Az első fázisban onnan lő, a másodikban a torony „feláll”.

Akiket átengedtél, beszállhatnak segíteni.

---

## 6. Első pálya: „A 7-es átkelő”

```
z=+40  Őrbódé (checkpoint, kezdés)
z=+22  SOROMPÓ + kerítés  ← utazó az igazoltatáshoz (a túloldalon)
z=+6   Vámház (bejárható), teherautó
z=-8…-30  csempészek, ládák fedezéknek
x=+16…+31  nádas,  x=+30…+43  folyó
x<-14  erdő
z=-40  Batyus
z=-50  A Vámos kapuja (a következő verzióban nyílik)
```

---

## 7. Mobil

### Érintéses irányítás
- **Bal oldal:** lebegő joystick, ott jelenik meg, ahol hozzáérsz
- **ÜTÉS:** koppintás = könnyű, nyomva tartás (0,32 s) = nehéz
- **GURUL:** koppintás = gurulás, nyomva tartás = futás
- **OLAJ:** gyógyítás · **E:** interakció (csak ha van mivel) · **CÉL:** célpont-rögzítés
- **Jobb oldali szabad terület:** húzással kamera
- Biztonsági margó a notch / Dynamic Island miatt
- Rezgés találatkor
- Kontroller (PS/Xbox) támogatva

### Teljesítménykeretek
- Cél: 60 FPS iPhone 12-n és újabbon, 30 FPS iPhone XR/11-en
- ≤ 300–500 ezer háromszög egy képen, 3 LOD-szint
- ASTC textúrák, 1–2K
- Beégetett statikus fények; valós idejű csak a lámpák
- Köd: mélység- és magasságköd, nem térfogati
- Növényzet: MultiMesh
- Minőségi fokozatok automatikus felismeréssel *(később)*

---

## 8. Ütemterv

1. ✅ **Prototípus:** mozgás, harc, stamina, gurulás, checkpoint, irattáska, igazoltatás, szintlépés, érintéses irányítás, füstteszt
2. Parry, blokk, tartástörés-kivégzés, célpont-jelölő
3. A Vámos boss
4. Karaktermodellek és animációk (Mixamo / saját), hangok
5. Mentés/betöltés, menü, beállítások (érzékenység, gombelrendezés)
6. iOS-build és TestFlight
7. Második terület: a folyópart és a Kapitány
