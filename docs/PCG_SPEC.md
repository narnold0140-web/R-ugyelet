# PCG-specifikáció: az éjszakák sorsolt rétege

Az R2 nem pályát generál, hanem **egy kézzel írt történet fölé tesz egy vékony, seedelt bizonytalansági réteget**.

A kézzel írt rész fix: a szereplők, a szövegek, az éjszakák sorrendje és a befejezések.

A procedurális rész azt dönti el, hogy egy adott játékban:
- **ki a Hasonmás;**
- **kinek van körözése vagy irathibája;**
- **mely jelek hazudnak** (UV, pecsét, irat-megjegyzés);
- **mikor jön ellenőrzés;**
- **mit forgalmaz a rádió.**

A cél, hogy a második végigjátszásnál ne lehessen emlékezetből dönteni. Vizsgálni kelljen.

## Áttekintés
| | |
|---|---|
| **Tartalom** | Kilét (ember / Hasonmás), körülmények (körözés, iratgond), kétértelmű jelek, ellenőrzés időpontja, rádióforgalmazás, befejezés-töredékek |
| **Megközelítés** | Sablon + súlyozott sorsolás kézzel írt készletekből (`data/*.json`) |
| **Újragenerálás** | Teljes, a `roll(seed)` futásakor: új játék, betöltés |
| **Tartósság** | Csak a seed és az `rng.state` mentődik (`save()`); minden mást a seedből számolunk újra |

## Követelmények

### Változatosság
- **Kilét:**
  - Vida Ferenc (`human_seeded`): 2 állapot.
  - A Kórus (`human_seeded_group`): 3 állapot, pontosan egy tag Hasonmás.
  - Összesen 6 kombináció.
- **Körülmények:**
  - Az 1–6. éjszakán éjszakánként 0–2 utazó kap körülményt.
  - A jelöltkészlet éjszakánként: 3 / 2 / 1 / 2 / 3 / 0 utazó.
  - 6 típus van, 1–5 részlettel. A típusokat a `data/complications.json` írja le.
- **Kétértelmű jelek:** minden önálló látogatóra külön sorsolás.
  - Embernél 20% „fut” UV, 15% elkent, 20% gyanús megjegyzés.
  - Hasonmásnál 25% száraz UV, 20% elkent, 25% hiányzó megjegyzés.
- **Rádió:**
  - Rutinforgalmazás: 4 hívójel × 5 sablon × 30 üzenet.
  - 10 különleges forgalmazás, növekvő eséllyel: 0,30 + 0,08 × éjszaka.
- **Ismétlődés:**
  - Két egymás utáni játékban ugyanaz a teljes elrendezés gyakorlatilag nem fordul elő.
  - Egy-egy elem (pl. Vida kiléte) 50% eséllyel egyezhet. Ez szándékos.

### Minőség
- **Alsó határ:** minden sorsolt állapot megoldható.
  - Minden körülményhez tartozik egy szabályos döntés (`expected`) és egy szabályzat-pont.
  - Egy hazug jel mellett mindig marad legalább egy igaz jel: a kérdések, a kartoték és a tells.
- **Cél:** a játékos érezze, hogy *ő* hibázott, nem a kocka.
- **Hibakezelés:** nincs elvetés vagy javítás futás közben. Az érvényességet a konstrukció adja: a készletek csak megoldható elemeket tartalmaznak. Ezt a CI ellenőrzi (lásd a Validálást).

### Teljesítmény
- **Generálás:** egy szinkron `roll()` hívás, < 1 ms (33 szereplő, néhány tucat sorsolás).
- **Memória:** néhány kis Dictionary, elhanyagolható.
- **Mikor fut:** új játék indításakor, betöltéskor (`load_save`), és éjszakánként a `roll_inspection()`.

## Architektúra

```
seed ──► roll(seed)
          ├─ kilét (Vida: hash(seed+id); Kórus: seed+csoport.hash())
          ├─ körülmények (rng=seed; éjszakánként rendezett készletből)
          ├─ kétértelmű jelek (ugyanazon rng; rendezett id-sorrendben)
          └─ játék közbeni rng (seed*31+7, állapota mentődik)
seed + éjszaka*7919      ──► roll_inspection()     (ellenőrzés helye)
seed + id.hash()         ──► kartotek_cards()      (elírás a kartotékon)
seed + id.hash() + 77    ──► lamp_line_for()       (a lámpás sora)
seed + 4242              ──► _molnar_consequence() (lebukás)
seed*977 + befejezés.hash() ──► ending_fragments() (2 véletlen töredék)
```

| Fázis | Bemenet | Kimenet | Idő |
|---|---|---|---|
| Kilét | seed, `characters.json` | `seeded_hasonmas` | < 0,1 ms |
| Körülmények | seed, `complications.json` | `complications` | < 0,1 ms |
| Jelek | seed, kilét, `ambiguous_notes` | `uv_override`, `stained`, `note_override` | < 0,2 ms |
| Ellenőrzés | seed, éjszaka, `violation_tier()` | `inspection_at` | < 0,1 ms |
| Rádió | `rng` (mentett állapot) | forgalmazás-sorok | futás közben |
| Töredékek | seed, befejezés, döntések | 2 fix + 2 sorsolt töredék | a végén |

## Tartalommodell

| Elem | Változatok | Módszer |
|---|---|---|
| Kilét | 2 (Vida) × 3 (Kórus) | hash / csoport-rng, pontosan egy Hasonmás |
| Körülmény | 6 típus, 1–5 részlet | éjszakánként 1 (+35% eséllyel még 1); egyetlen jelöltnél 50% |
| UV-jel | runs / dry / smear / nincs | a kilét szerint súlyozva |
| Vízfolt | igen / nem | 50% a „runs” mellé |
| Irat-megjegyzés | készletből / törölve | a kilét szerint |
| Ellenőrzés | nincs / 1 látogató előtt | 2–6. éj, 35% (szabálysértésnél 100%), rádiócsendben 0 |
| Kartoték-elírás | 3 fajta | Hasonmásnál 70%, embernél 15% |
| Rádió | rutin + különleges | a mentett `rng`-ből |
| Befejezés-töredék | 39 töredék | feltételek szerint szűrve, top 2 + 2 seedelt |

**Kapcsolatok:**
- A jelek a kilétre épülnek: előbb a kilét, utána a jel.
- A körülmény felülírja a szabályos döntést (`expected`), ezt a `true_reasons()` és a `rule_violation()` olvassa.
- A szabálysértés emeli az ellenőrzés esélyét, az ellenőrzés pedig a következményeket.

**Hierarchia:** játék (seed) → éjszaka → látogató → irat/jel. A csoportok (Kórus, Novák ikrek) tagjai külön látogatónak számítanak.

## Kényszerek

### Kemény (kötelező)
| Kényszer | Ellenőrzés | Javítás |
|---|---|---|
| A Kórusban pontosan egy Hasonmás van | a `roll()` szerkezete | – |
| A „depends:”/„same_as:” karakter nem kap kilét-sorsolást és jel-sorsolást | `human is String` → kihagyva | – |
| Körülmény csak irattal rendelkező, látogatható, nem `no_complication` utazóra kerülhet | készletszűrés a `roll()`-ban | – |
| Minden körülménynek van `expected` döntése és szabályzat-pontja | `validate_data.py` | adathiba → piros CI |
| Mind az 5 befejezés elérhető | `ending_sim` (8 stratégia × 60 seed) | piros CI |
| Ugyanaz a seed ugyanazt adja | a füstteszt és az `ending_sim` determinisztikus futása | – |
| A szövegekben csak a betűkészlet jelei szerepelnek | `validate_data.py` | adathiba |

### Puha (ajánlott)
| Cél | Súly | Mérés |
|---|---|---|
| Egy éjszakán legfeljebb 2 körülmény | 8 | konstrukció |
| Egy látogatón legfeljebb egy hazug jel legyen domináns | 7 | ma nem mérjük (lásd a nyitott pontokat) |
| A „tökéletes” stratégia mindig Hajnal vagy Anya befejezést kap | 9 | `ending_sim` kimenet |
| Az ellenőrzés ne az első látogatónál jöjjön minden éjjel | 4 | egyenletes `randi_range` |

## Seed-rendszer
- **Formátum:** egész szám. Új játékban `randi()` (32 bit).
- **Tárolás:** a mentésben `seed` + `rng_state` (`SAVE_VERSION` 2).
- **Megjelenítés:** a Cigi szünet menüjében „Szolgálati szám: N”.
- **Megosztás:** ma csak leolvasni lehet, megadni nem (lásd a javaslatokat).
- **Részseedek:** a seedből additív eltolással készülnek, rendszerenként külön, ahogy a fenti ábra mutatja. Így egy rendszer sorsolásainak száma nem tolja el a többit.

## Hangolható paraméterek
| Paraméter | Alap | Tartomány | Hatás |
|---|---|---|---|
| 2. körülmény esélye | 0,35 | 0–1 | nehézség, telexzaj |
| Egyetlen jelölt esélye | 0,5 | 0–1 | pl. Pap Lőrinc ne mindig kapjon |
| Ember: hamis UV (runs / smear) | 0,20 / 0,15 | 0–0,5 | gyanús ember (fals pozitív) |
| Hasonmás: tiszta UV (dry / smear) | 0,25 / 0,20 | 0–0,5 | rejtőzködő Hasonmás |
| Gyanús / törölt megjegyzés | 0,20 / 0,25 | 0–0,5 | az irat megbízhatósága |
| Ellenőrzés esélye | 0,35 (1,0 szabálysértésnél) | 0–1 | nyomás |
| Különleges forgalmazás | 0,30 + 0,08 × éj | 0–1 | a rádió sűrűsége |
| Kartoték-elírás (Hasonmás / ember) | 0,70 / 0,15 | 0–1 | a kartoték mint bizonyíték |

Ma ezek a számok kódban vannak (`game_state.gd`, `roll()`). Ha többször hangoljuk őket, érdemes kivinni egy `data/tuning.json`-ba.

## Validálás

### Kritikus (CI-ben)
- [x] `validate_data.py`: hivatkozások, kötelező mezők, betűkészlet.
- [x] Füstteszt: fix seedekkel a sorsolt állapotok és a szabályellenőrzés.
- [x] `ending_sim`: mind az 5 befejezés elérhető 60 seedből.

### Minőségpontszám (javasolt)
`roll_quality = 1 − (hazug_jelek_egy_látogatón > 1 ? 0,5 : 0) − (éjszaka körülmény nélkül és jelölt van ? 0,1 : 0)`

Küszöb: 0,5. Ezt csak mérni javaslom (`ending_sim` + napló), elvetésre nem: a seed-reprodukálhatóság fontosabb.

## Hibakeresés
- **Megjelenítés:**
  - `tests/screenshot.gd`: `mornings`, `alldocs`, `night2` mód.
  - A füstteszt kiírja a sorsolt állapotot.
- **Felülbírálás:** a `GameState.roll(n)` bármely seeddel hívható tesztből. A `complications`, `uv_override` és `seeded_hasonmas` kézzel is beállítható.
- **Napló:** az `ending_sim` stratégiánként kiírja a befejezés-eloszlást és az átlagos számlálókat.

## Megvalósítási megjegyzések és kockázatok
1. **Adatfrissítés és régi mentés.**
   - A körülmény- és a jel-sorsolás ugyanazt az `rng`-t fogyasztja, rendezett id-sorrendben.
   - Ha egy új szereplő kerül az adatokba, a régi seedből betöltött mentésben a sorsolás eltolódik: egy félkész játékban megváltozhat valakinek a körülménye.
   - Javaslat: szereplőnként külön részseed (`seed + id.hash()`, ahogy a kartotéknál már működik), vagy a sorsolt állapot mentése a `SAVE_VERSION` 3-ban.
2. **Feltételes fogyasztás.** A `stained` sorsolás csak a „runs” ágon fogyaszt egy számot. Determinisztikus, de a későbbi elemek a kilét-sorsolástól függően eltolódnak. Ugyanaz a javítás oldja meg, mint az 1. pontot.
3. **A 7. éjszaka nem kap körülményt** (`range(1, nights.size())`). Ez szándékos: a 7. éj kézzel írt csúcspont. Kommentben érdemes rögzíteni.
4. **Seed megadása.** Az „Új szolgálat” alatt lehetne egy „Szolgálati szám megadása” mező. Ezzel két játékos ugyanazt az éjszakát játszhatja, és összevetheti a döntéseit. Kis munka, mert a `roll(n)` már készen van.
5. **`hash()` stabilitása.** A Godot `String.hash()` platformfüggetlen, de motorverziók között nem garantált. Motorfrissítés után a seedek mást adhatnak, ezt a kiadási jegyzetbe kell írni.
