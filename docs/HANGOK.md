# Hangok – beszédlapok és párbeszédséma

A játékban nincs beszélt szöveg: írógépes feliratok, telex, rádió- és telefonfeliratok. A hang ezért a mondatokban van. Minden szereplő más ritmusban, más szókinccsel beszél; ha egy sort a név nélkül olvasol, tudnod kell, kié.

Lore: [`LORE.md`](LORE.md). Adat: `data/rp/dialogues.json`, `data/rp/characters.json`, `data/rp/telex.json`.

---

## Párbeszédséma (`data/rp/dialogues.json`)

```json
{
  "trees": {
    "<fa_id>": {
      "night": 2,
      "when": "shift_start | midnight | shift_close | morning_inspection",
      "place": "fegyverszoba | fulke | ugyeleti_szoba | torony",
      "start": "<csomópont_id>",
      "nodes": {
        "<csomópont_id>": {
          "lines": [{"who": "kovacs", "text": "…"}],
          "choices": [
            {"text": "…", "if": {}, "sets": "jelző", "meters": {"kovacs_trust": 1}, "note": "…", "next": "<id>"},
            {"text": "…", "end": true}
          ],
          "next": "<id>",
          "branches": [{"if": {}, "next": "<id>"}, {"next": "<id>"}],
          "end": true,
          "sets": "…", "meters": {}, "note": "…"
        }
      }
    }
  },
  "inspection": { "kinds": {}, "phantom_events": [], "quotes_1978": [] }
}
```

- Egy csomópont **egyféleképpen** megy tovább: `choices` (a játékos választ), `next` (feltétel nélkül), `branches` (az első teljesülő `if` viszi; az utolsó elem feltétel nélküli), vagy `"end": true`. Választás is lehet `"end": true`.
- **`who`**: `narr` (dőlt, leíró), `szabo`, `kovacs`, `ellenor`, `fokos_dezso`, `fokos_peter`, `radio`.
- **`if`**: az R2 `_cond_ok` nyelve – `{"char": id, "decision": "let_in"|[…]}`, `{"flag": név, "is": bool}`, `{"hasonmas": id, "is": bool}`, `{"all": [...]}` – két új formával: `{"meter": "kovacs_trust", "min": 5}` (Duty.meter) és `{"canon": ["kod", …]}` (Duty.canon).
- **`sets`**: jelzőnév vagy tömb (true-ra állítja a GameState.flags-ben).
- **`meters`**: `{mérő: delta}` → `Duty.add_meter`. Mérők: `kod`, `osztaly`, `fegyelmi`, `kovacs_trust`.
- **`note`**: Szabó jegyzetfüzete → `Duty.note`.
- Csomópont-szintű `sets`/`meters`/`note` a csomópontba lépéskor fut.
- **Nincs időkorlát** és nincs időzítő mező. A választás vár, ameddig a játékos akarja.
- `tools/validate_rp.py` ellenőrzi: minden `next` létezik, nincs zsákutca, nincs elérhetetlen csomópont, csak a betűkészlet jelei (nincs `§`, `×`; idegen ékezetek: ć → c, š → s stb.).

Az átkelők rövid visszakérdezése a `characters.json`-ban van (`asks_back`: `line`, `choices[{text, reply, sets?}]`, opcionális `if`).

---

## Beszédlapok

### Szabó Gergely százados (a játékos)
- Első személy. A választásai rövidek, hivatalosak; a jegyzetfüzete még rövidebb, kérdőjelekkel.
- Nem magyaráz. Ha zavarban van, a szabályzathoz menekül.
- Jegyzet-példa: „Kardos Ilona. A neve benne van az 1978-as aktában. Egy napot sem öregedett.”
- Kerüli: érzelmes monológ, „szívem szerint”, felkiáltójel.

### Kovács Béla törzszászlós
- **Rövid, száraz.** Két-három szavas mondatok, ritkán négy. Csak kettesben humoros.
- **Soha nem hazudik.** Ha valamit nem mondhat el: „Ezt nem mondhatom el, százados elvtárs.” – ebből tudod, hogy van mit.
- Megszólítás: „százados elvtárs”; nagy bizalomnál, kettesben: „Gergő”.
- Tárgyakon keresztül beszél: csavarhúzó, hősugárzó, paprika, bögre, rendszámfüzet.
- Mondások: „Az eljárás azért van, hogy éjjel is tudjuk, mit csinálunk.” / „Betű szerint.” / „Egyszer beérik.”
- Fokosnak: „Fokos, ha végeztetek a házassági tanácsadással, a II. szektor várja magukat.”
- Példa: „Hideg a keze, százados elvtárs. A hősugárzó a pult alatt van. Kétszer kell megrúgni, a bal oldalán.”
- Kerüli: magyarázat, kérdés-áradat, „tudja, maga”, bizalmaskodás.

### Fokos 2511 – Dezső és Péter
- **Dezső:** lassú, alföldi, mindenre van egy mondása. „A fa nincs ott. A határ ott van. A határ nem fa.”
- **Péter:** gyors, pesti, ideges, mindent jobban tud, félbehagyja a mondatot. „Nincs ott nyárfa, Dezső, kivágták nyolcvankettőben, ott voltam, amikor…”
- Egymás szavába vágnak; az ügyelet felé jelentéskor hirtelen fegyelmezettek, szabályos rádiónyelvvel („Fokos 2511 jelenti…”). A két változat eltérhet.
- Rossz szektorban: „Fokos 2511, a szektorban egy nyúl, ismétlem, egy nyúl. Kérünk utasítást a nyúl ügyében.”
- Az I. felvonásban csak előzetes (4. éj, `fokos_n4_elozetes`).

### Mirko Jovanović
- Törött magyar, harmadik személyben beszél magáról („Mirko mindig rendben”), szerb szavakkal: *kapetane*, *dobro veče*, *bez ljutnje*, *sledeći put*.
- Mindig vidám, minden éjjel új kifogás, a papírjai mindig hibátlanok.
- Logikája abszurd, de magabiztos: „Magyar ember szereti paprika, Mirko hozza paprika. Logikus, kapetane.”
- Kerüli: fenyegetés, sértődés. Ha visszaküldik: „Mirko visszajön. Mirko mindig visszajön.”

### Volkov őrnagy (6. éjtől)
- Hibátlan, merev, tankönyvi magyar; teljes mondatok, alárendelő szerkezetek, egyetlen tájszó nélkül.
- Soha nem mondja ki, mit akar. Kérdésre kérdéssel vagy általános igazsággal felel.
- Kulcsmondata (csak a bizalom után): „Nem a Ködöt kell elzárni, hanem az aktákat kinyitni.”

### Az Osztály ellenőrei
- Csak paragrafusokban és szabályzat-idézetekben: „Az Elkülönített Osztály ügyrendjének 4. paragrafusa alapján rendkívüli szemlét tartok.”
- Egy szó a legszívesebb válaszuk: „Rögzítve.”
- Szó szerint idézik Szabó 1978-as jelentését.
- Nem köszönnek, nem kérdeznek vissza érzelemre, nem fenyegetnek nyíltan. A fenyegetés a paragrafusban van: „az Osztály kérése nem kérés.”
- A betűkészletben nincs paragrafusjel: mindig kiírva, „paragrafus”.

### Az Ellenőr (13. éj)
- A párnázott ajtón át. Hivatal hangja, arc nélkül: személytelen szerkezetek, szenvedő mód, többes szám. Nincs „én”.

### Erika
- Szeretetteljes, fáradt, gyakorlatias. Levélben rövid bekezdések, a végén „Erika”, néha utóirat.
- Gyurikán keresztül mondja el, ami nyugtalanítja („Gyurika megkérdezte, mi az, hogy hasonmás.”).
- A félelmét tárgyilagos mondatba teszi: „Anyám szerint a posta. Szerintem is a posta.”

### „Kettes” (Lukács a Ködből)
- Töredezett, félbehagyott mondatok, kisbetűvel, pont helyett három ponttal; mindig egy nyommal.
- Aláírás: „2”. Példa: „…az asztalon maradt. az utolsó oldal. senki nem vitte el, mert senki nem ment be… a kettesen. 2”

### Tücsök (Bodó Ferenc, 15)
- Halk, számokba kapaszkodik. Pontos számot mond, ahol mások becsülnek. „Rég nem hallottam ezt a nevet.”

### Halász Mihály
- A hal és a víz nyelvén beszél mindenről: „nincs itt már hal”.

### Az I. felvonás átkelői
| Szereplő | Hang |
|---|---|
| Takács Gyula | szegedi munkásember, sógornős poénok, kicsit bűnös mosoly; mindent a sógornőre ken |
| Dragoljub Petrović | méltóságteljes jugoszláv nyugdíjas, lassú magyar, Vesnára hivatkozik |
| Varga Imre (hasonmás) | nyugodt, egyszerű mondatok; harmadik személyben idézi, amit „mindig mondott” |
| Kardos Ilona | tanítónői pontosság, számok, „jegyezze fel”; hasonmásként szóról szóra az 1978-as mondatait mondja, emberként zavart, a sálját keresi |
| Bognár Sándor | vajdasági magyar, német szavakkal (Firma, Feierabend, Polizei) és „brate”-val |
| Bakó Rozália (hasonmás) | udvarias, egyszerű; furcsa tagadások: „Ott nem hideg.” |
| Zbigniew Kowalski | ironikus lengyel, „pan kapitány”, rövid csattanók |
| Teca néni | pletykás falusi öregasszony, „kedveském”, kolbász és rokonság |
| Georgi Petrov | alig tud magyarul, német–orosz foszlányok, tőmondatok |
| Hegedűs Tamás (hasonmás) | gyári mérnök-zsargon, „Mindig ugyanaz”; rossz dátumban él |
| Csizmadia Lajos | 80 éves tanyasi, „Adjon Isten”, tanyaszámokban gondolkodik, babonás szokásrend („Nem szokás.”) |
| Jelena Marković | fáradt ápolónő, tárgyilagos, kollégákért aggódik |
| Kiss László | szegedi tanár, önironikus családapa |
| Pálinkás Mária | nyugodt, pontos, kimondja, amit gondol; hivatali nyelvet használ a hivatal ellen |
| Sipos Ferenc | kiégett kamionos, keserű humor, a váltótársán rágódik |
| Fazekas Zoltán (hasonmás) | 1981-es egyetemista szleng („Állati”), mindig cseng a füle |
| Halmos Béla | nagyhangú öreg traktoros, kártyás anekdoták |
| Bodnár Lajos és Kati | megállíthatatlanul fecsegő vajdasági apa; a lány egyszavas, kínos |

## Írási szabályok
- A szereplők nem magyarázzák a Ködöt. Jeleket látnak, és ezekről beszélnek a saját nyelvükön.
- Nincs ijesztgetés, nincs felkiáltó horror. A rettegés a túl hosszú szünetben, a túl pontos mondatban, a rossz dátumban van.
- Nincs sablonos megfogalmazás: nincs „furcsa érzés kerített hatalmába”, „a csend fülsiketítő”, „mintha az idő megállt volna”.
- Minden hasonmás embernek is hangzik. A különbség egy részlet, nem a hangnem.
- Humor van, de a szereplőtől jön (Mirko, Teca néni, Halmos, Kovács szárazsága), nem a narrátortól.
