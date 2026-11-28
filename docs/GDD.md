# R2 – játéktervezési dokumentum

**Műfaj:** döntésalapú 2D horror · **Platform:** iOS (elsődleges), Android, web · **Motor:** Godot 4.4

- Világ, történet, befejezések: [LORE.md](LORE.md)
- Az összes karakter: [KARAKTEREK.md](KARAKTEREK.md)

## Alapciklus (egy éjszaka)
1. **Címkártya → reggeli hírek** (az előző éjszaka döntéseinek következményei) → **levél anyádtól** → **átirat** (új szabály / új eszköz).
2. **Utazók** (3–5 / éjszaka) érkeznek a ködből az ablakhoz.
3. **Vizsgálat:** iratok, 3 kérdés, és az éjszakánként nyíló eszközök.
4. **Döntés pecséttel:** BELÉPTETEM · VISSZAIRÁNYÍTOM · ELKÜLÖNÍTETT ELLENŐRZÉS (éjszakai kerettel).
5. **Hajnal** → mentés → következő éjszaka. A 7. éjszaka után befejezés.

## Ellenőrző eszközök
| Éjszaka | Eszköz | Hasonmás jele | Téves jel (példa) |
|---|---|---|---|
| 1 | Iratok | lejárt / furcsa irat | a tanítónő túl pontos |
| 1 | Kérdések | túl pontos vagy lehetetlen hibák | a fáradt ember is téved |
| 1 | UV-lámpa | a pecsét tintája fut | nedves irat (köd, Tisza) is futhat; jól sikerült másolat száraz; elkenődött = nem dönthető |
| 1 | Dagi (senki nem mondja el) | fúj és elbújik | a Kórusra is fúj |
| 2 | Lehelet | nincs pára az üvegen | Rozi néni alig lélegzik; ha a kályha kialszik, senkinél nincs |
| 3 | Zseblámpa (az Ügyelet később adja, mint az UV-t) | az árnyék késik | Vida |
| 4 | Tanácsi kartoték | egy mező apró eltérése; ELHUNYT / ELTŰNT bélyegző | a kartoték is téved (elírás); nem röszkeinek nincs lapja |

## Rejtett számlálók → befejezések
| Számláló | Növeli | Hatás a fülkében |
|---|---|---|
| `replaced` | beengedett Hasonmás | anyád fényképén elmosódnak az arcok |
| `guilt` | visszaküldött ember (Dagi simogatása tompítja) | repedés az üvegen, tenyérnyomok, hullámzó kép |
| `isolated` | átadás az Ellenőrnek | szélesebb fény az ajtó alatt, sötétebb fülke |
| `violations` | szabálysértés az Ügyelet szerint | figyelmeztető átiratok |

Befejezések: **Hajnal**, **A kicserélt falu**, **A Köd**, **Az új Ellenőr**, **Anya** (titkos).

## Környezet (éjszakánként változik)
Egyetlen festett belső tér (asztal, ajtó, ablak egy perspektívában). A középső ablaktábla csúszik: a látogató érkezésekor félrehúzódik, hogy tisztán látsszon. Éjszakánként változik: eső / hó / álló köd, egyre közelebbi túlparti fény, repedés és tenyérnyomok az üvegen (bűntudat), szélesedő fénycsík az Ellenőr ajtaja mentén (átadások), kialvó kályha, Dagi viselkedése, Vida levelének újabb lapja.

## Grafika
Minden kép ingyenes, helyben futó AI-val (SDXL-Turbo, CPU) készült, egységes stílus-előtaggal; a promptok és seedek: [`art/PROMPTS.md`](../art/PROMPTS.md). A mozgás kódból jön: légzés, ringás, remegés, rángás, csöpögés, késő árnyék, beúszás a ködből, Dagi hangulatai.
