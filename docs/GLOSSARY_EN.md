# R2 – angol szójegyzék és fordítási szabályok (EN)

A cél egy teljesen angolosított, irodalmi minőségű fordítás. A nevek maradnak, minden fogalom angol megfelelőt kap. A hangnem csendes, hideg, 1978-as kelet-európai határvidék. Rövid mondatok, kevés jelző. Nincs modern szleng, nincs amerikanizmus („okay”, „guys”). A kort brit-semleges angollal adjuk vissza.

## Ne fordítsd (pontosan ugyanaz maradjon)
- **JSON-kulcsok:** minden kulcs.
- **Azonosító-értékek:** `id`, `char`, `decision`, `flag`, `stat`, `complication`, `hasonmas`, `requires`, `twins`, `photo_of`, `portrait`, `anim`, `effect`, `human` (pl. `depends:halasz_mihaly`), `genuine`, `endings`, `by_hasonmas`. Ugyanígy a `tells` értékei: `dry`, `runs`, `smear`, `purr`, `hiss`, `ignore`, `late`.
- **Számok és logikai értékek.**
- **A `prompt` mezők** (képgenerálási leírás, a játékban nem látszik).
- **Az iratok dátumai** (`born`, `issued`, `valid`, és dátum-értékek a `fields`-ben): `1911. 03. 02.` formában maradnak. A kód számként olvassa őket.
- **Helyőrzők:** `{name}`, `{NAME}`, `{DETAIL}`, `{detail}`, `{visszakuldottek}`, `{hívó}`, `{hívott}`, `{hívottat}`, `{hívottnak}`, `{üzenet}` és minden `{…}`.
- **Személynevek, magyar ékezetekkel:** Halász Mihály, Vida Ferenc, Juliska, Dagi, Tücsök → „Cricket” (ez becenév, ezért fordítjuk!), Rozi néni → „Aunt Rozi”, Bakó Imre, Lukács András (a játékos), Lukács Erzsébet.
  - A magyar névsorrend (vezetéknév elöl) marad: „Halász Mihály”.
  - „Andriskám” → „Andris, dear” vagy „my Andris” (anya megszólítása). Az igazi anya SOHA nem mondja, hogy „son”; a Hasonmás anya mondja: „my son”.
  - „fiam” (idegenek szájából) → „son”.
- **Helynevek:** Röszke, Szeged, Tisza (a folyó: „the Tisza”), utcanevek („Révész utca 3.” → „3 Révész Street”), „Petőfi telep” → „Petőfi Estate”.

## Jelölők (a kód keresi őket – pontosan így)
- `RÁDIÓ:` → `RADIO:`
- `ÁTIRAT:` → `TRANSCRIPT:`
- `ÁTIRAT: ÁTVÉVE` → `TRANSCRIPT: RECEIVED`

## Fogalmak
| magyar | angol |
|---|---|
| Hasonmás / Hasonmások | the Double / the Doubles |
| a Köd | the Fog |
| az Ügyelet | the Duty Office |
| Elkülönített Ellenőrzés | Separate Inspection |
| az Ellenőr / Elkülönített Ellenőr | the Inspector / the Separate Inspector |
| 2-es átkelő | Crossing No. 2 |
| fülke | booth |
| sorompó | barrier |
| hátsó ajtó / hátsó szoba | back door / back room |
| beléptet / beengedni | let through / let in |
| visszairányít | turn back |
| átad / elkülönít | hand over / separate |
| BELÉPTETVE / VISSZAIRÁNYÍTVA / ELKÜLÖNÍTVE | ADMITTED / TURNED BACK / SEPARATED |
| szabálysértés | violation |
| körözés / elfogatóparancs / kitiltás | wanted notice / arrest warrant / banishment order |
| átirat (telex) | transcript |
| szolgálati napló | duty log |
| Vida naplója | Vida's Diary |
| Levél anyádtól | Letter from Mother |
| Tsz. (termelőszövetkezet) | the collective farm |
| tanács / községi tanács | council / village council |
| GYES | maternity leave |
| határőr / határrendész | border guard |
| őrmester / őrnagy | sergeant / major |
| sorkatona | conscript |
| pálinka | brandy |
| kocsma | the tavern |
| ladik | skiff |
| varsa | fish trap |
| gát | the dyke |
| lehelet / pára | breath / mist (on the glass) |
| Dagi (a macska) | Dagi |
| Cigi szünet | Smoke Break |
| IKTATVA | FILED |

## Iratok (pontosan ezeket használd: a kód név szerint olvassa)
| magyar mezőnév | angol |
|---|---|
| Anyja neve | Mother's name |
| Lakóhely | Address |
| Lakcím | Address |
| Foglalkozás | Occupation |
| Születési hely | Place of birth |
| Különös ismertetőjel | Distinguishing marks |
| Magasság | Height |
| Irat száma | Document no. |
| Családi állapot | Marital status |
| Szemszín | Eye colour |
| Ügyintéző | Clerk |
| Megjegyzés | Remarks |
| Beosztás | Post |
| Rendfokozat | Rank |
| Szolgálatban | On duty since |
| Aláírás | Signature |
| Tanuló 1 / 2 / 3 | Pupil 1 / 2 / 3 |
| Anyjuk | Their mother |
| Osztályfőnök | Form teacher |
| Igazgató | Headmaster |
| Kiküldő | Dispatched by |
| Utazás célja | Purpose of travel |
| Visszaérkezés | Return |
| Fegyver | Weapon |
| Körzet | District |
| Úti cél | Destination |
| Szállítás | Cargo |
| Rendszám | Registration |
| Kísérő | Escort |
| Vőlegény / Menyasszony | Groom / Bride |
| Esküvő napja | Wedding date |
| Helyszín | Venue |
| Tanúk | Witnesses |
| Anyakönyvvezető | Registrar |
| Alakulat | Unit |
| Bevonult | Enlisted |
| Leszerel | Discharge |
| Vércsoport | Blood group |
| Parancsnok | Commanding officer |
| Végzettség | Qualification |
| Diploma kelte | Diploma dated |
| Szakvizsga | Specialist exam |
| Működési hely | Practice |
| Pecsétszám | Seal no. |
| Szolgálati hely | Duty station |
| Kiállító | Issued by |
| Megbízott | Appointee |
| Hatáskör | Authority |
| Ellenőrzött egység | Inspected unit |
| Ellenőrzött személy | Inspected person |
| Érvényes | Valid until |
| Nyilvántartás | Registry |

**Irattípusok:**
- Személyi igazolvány → Identity Card
- Szolgálati igazolvány → Service Card
- Iskolai igazolvány → School Pass
- Menetlevél → Travel Order
- Házassági kihirdetés → Marriage Banns
- Katonakönyv → Military Record Book
- Orvosi igazolvány → Medical Licence
- Katonai igazolvány → Military ID
- Ügyeleti megbízólevél → Duty Office Commission
- Tanácsi kartoték → Council Register Card

**Kiállító szervek:**
- „Röszke Községi Tanács” → „Röszke Village Council”
- „Szeged Városi Tanács” → „Szeged City Council”

## Dátumok a folyó szövegben
- „1978. november 10.” → „10 November 1978”.
- A napló bejegyzéseinek dátuma is így: „3 November 1978”.
- A hét napjai angolul.

## Stílus
- **Telex / átirat:** CSUPA NAGYBETŰ, távirati stílus, névelők nélkül: „CROSSING NO. 2 – SEPARATE INSPECTION QUOTA 1 PERSON”.
- **Rádió:** rövid, hivatalos hírstílus: „RADIO: In Röszke, at dawn, …”.
- **Kézírásos levelek** (anya, Vida): meleg vagy fáradt, egyszerű szavak.
- **Párbeszéd:** idézőjelként a magyar „…” helyett “…” használandó. Belső idézet: ‘…’. A »…« marad.
- **Gondolatjel:** –. Nem —, és nem szóköz nélküli kötőjel.
- **Csak a betűkészlet jelei:** latin betűk, számok, `.,;:!?'"()-–…“”‘’«»·•/+%*=<>#&_`. NE használj →, ✓, emoji, — (em dash) jelet.
