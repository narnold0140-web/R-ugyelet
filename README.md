# R2 – Hét éjszaka a 2-es átkelőn

Döntésalapú 2D horror. Te vagy az új határrendész egy átkelőn, ahová minden este megérkezik a Köd, és vele azok, akik hazajönnének. Egy részük ember. A többi Hasonmás.

**Három döntés:** beléptetem · visszairányítom · átadom az Elkülönített Ellenőrzésnek.

▶ **Játszd böngészőből (telefonon is):** https://narnold0140-web.github.io/R2/

Godot 4.4 · iOS / Android / web

- Világ és történet: [docs/LORE.md](docs/LORE.md)
- Karakterek: [docs/KARAKTEREK.md](docs/KARAKTEREK.md)
- Játéktervezés: [docs/GDD.md](docs/GDD.md)
- Képgenerálás (ingyenes, helyben futó AI): [art/PROMPTS.md](art/PROMPTS.md)

## Futtatás
1. Töltsd le a [Godot 4.4-et](https://godotengine.org/download).
2. Import → ez a mappa (`project.godot`) → F5.

## Irányítás
Minden koppintással megy (egérrel is):
- **Iratok / Lehelet / Lámpa:** az ellenőrző eszközök. A lámpánál húzd az ujjad az ablakon, és figyeld az árnyékot.
- **Kérdezés:** 3 kérdés minden utazónak.
- **A fülke tárgyai is érinthetők:** ajtó, rádió, kályha, Dagi; a telex (és a szabályzat) a Telex gombról.

## Teszt
```bash
godot --headless --path . res://tests/smoke_test.tscn
```
Végigjátssza a 7 éjszakát, és ellenőrzi az adatokat, a képeket, az eszközöket, a következményeket és a befejezéseket.

## Fejlesztés
- Tartalom: `data/characters.json`, `data/nights.json`. Új karakter vagy éjszaka kód nélkül hozzáadható.
- Képek: `tools/sd_gen.py` (SDXL-Turbo, CPU), `tools/make_interior.py` (az ablak kivágása).
- A korábbi 3D souls-like prototípus az `archiv/souls-like-3d` ágon van.

## Ők is kérdeznek / Fordított éjszaka
- **Ők is kérdeznek:** néhány utazó a második kérdésed után visszakérdez valamit rólad. Ezek az emlékek a `data/memories.json`-ban vannak: a pogácsa, a heg, a kalács, az anyajegy és a név.
  - Ha elmondod, és az utazó Hasonmás, megtanulja. A hamis anya és a hasonmásod ezt már tudni fogja.
  - Ha ember, hálás érte.
- **Fordított éjszaka:** ha a 6. éjjel beengeded a saját hasonmásodat, a 7. éjjel te állsz a ködben, és ő kérdez téged. Kérdez minden emlékről, egy döntésedről, és Dagi is számít.
  - A kiszivárgott emlékeket ő mondja el, ezek nem bizonyítanak.
  - 4 bizonyíték kell. Ha megvan, a vége „Visszatérés”, ha nincs, a Köd.

## Nyelvek
Magyar és angol. Első induláskor nyelvválasztó jelenik meg, később a főmenü „Nyelv / Language” gombjával lehet váltani. A választás a `user://settings.json` fájlba mentődik.
- **Adatok:** `data/*.json` (magyar) és `data/en/*.json` (angol), azonos szerkezettel. Csak a szövegek térnek el.
- **Felületi szövegek:** a kódban `tr("…")` veszi körül őket, a kulcs a magyar szöveg. Az angol pár a `data/en/ui.json`-ban van.
- **Szójegyzék és fordítási szabályok:** `docs/GLOSSARY_EN.md`.
- **Ellenőrzés:** a `python3 tools/check_translation.py` nézi a szerkezetet, az azonosítókat, a helyőrzőket és a felületi kulcsokat. A CI-ben fut, és ugyanott fut az angol befejezés-szimuláció is.

## Zene
- `audio/music/` mind a 15 szám (menü, `night_1`–`night_7`, `letter`, `diary` – Vida naplója, az öt `end_*`): Suno (ingyenes csomag), a felhasználó generálta a megadott promptokkal; 150 mp-re vágva, -18 LUFS-re normalizálva, ki-/beúsztatva.
- A korábbi MusicGen-változatok a git-előzményben vannak (`tools/music_gen.py`).
- A Suno ingyenes csomagja csak nem kereskedelmi felhasználásra szól: fizetős kiadás előtt a zenéket cserélni kell.
