# Ágens-eligazítás – Rautópálya, I. felvonás (1–4. éjszaka)

A teljes terv: `docs/TERV.md` (kötelező olvasmány, a lore-biblia is benne van).
Ez a fájl a közös szabályokat rögzíti; minden ágens ehhez tartja magát.

## Környezet
- Projekt: `C:\Users\nagya\Documents\Rautopalya` (Godot 4.4.1, GDScript, az R2 klónja, ág: `rautopalya/alap`).
- Godot: `C:\Users\nagya\AppData\Local\Programs\Godot441\Godot_v4.4.1-stable_win64_console.exe`
  - import: `& $G --headless --path . --import`
  - teszt: `& $G --headless --path . res://tests/<nev>.tscn`
- Python 3.13: `python tools/validate_data.py`
- Git: `C:\Users\nagya\AppData\Local\Programs\MinGit\cmd\git.exe` – **ne commitolj, ne válts ágat**; a fő ágens commitol.
- Shell: Windows PowerShell 5.1.

## Közös interfész (ne módosítsd, csak használd)
- `GameState` (R2 autoload): éjszaka, látogatók, döntések, `_cond_ok` feltétel-nyelv, mentés.
- `Duty` (`scripts/duty_state.gd`, autoload): mérők (`add_meter`, `meter`: kod, osztaly, fegyelmi, kovacs_trust), `dread`, `log_incident(type, data, reportable)`, `pending_reports()`, `can_close_shift()`, lőszer (`issue_weapon`, `ammo_accounted`), `evidence`, `deductions`, `note()`, `canon`.
  Ha új mező kell a Duty-ba, **ne írd bele**: a jelentésedben kérd, a fő ágens teszi bele.

## Fájl-tulajdon (csak a sajátodat írd)
| Ágens | Csak ezeket hozhatja létre / módosíthatja |
|---|---|
| 1 Lore | `data/rp/nights.json`, `data/rp/characters.json`, `data/rp/dialogues.json`, `data/rp/telex.json`, `docs/LORE.md`, `docs/HANGOK.md` |
| 2 Eljárás és jelentés | `scripts/rp/duty_room.gd`, `scripts/rp/report_form.gd`, `scripts/rp/procedures.gd`, `data/rp/procedures.json`, `data/rp/report_schema.json`, `tests/rp_report_test.*` |
| 3 Fegyver és ellenőrzés | `scripts/rp/armory.gd`, `scripts/rp/weapon.gd`, `scripts/rp/inspection.gd`, `data/rp/weapons.json`, `data/rp/inspections.json`, `tests/rp_armory_test.*` |
| 4 Helyszínek | `scripts/rp/location_router.gd`, `scripts/rp/scene2_5d.gd`, `scripts/rp/tower.gd`, `data/rp/locations.json`, `scenes/rp/*`, `tests/rp_router_test.*` |
| 5 Látvány és képek | `shaders/rp_*.gdshader`, `scripts/rp/motion.gd`, `art/STYLE.md`, `art/PROMPTS_PACK.md`, `tools/prompt_pack.py`, `tools/import_art.py`, `docs/MOTION.md` |
| 6 Hang és QA | `scripts/rp/dread.gd`, `data/rp/dread.json`, `tools/validate_rp.py`, `tests/rp_dread_test.*` |

Az R2 meglévő fájljait (`booth.gd`, `main.gd`, `game_state.gd`, `data/*.json`) **senki ne módosítsa**; ezek összekötése a fő ágensé.

## Szabályok
- Magyar szöveg, korhű 1986-os hivatali nyelv. Nincs időnyomás a játékoson, sehol (nincs visszaszámlálás, időzített döntés). Nincs jumpscare.
- Felbontás 1280×720 fekvő, érintés = kattintás. Kódban UI-pozíciók legyenek horgonyokhoz kötve, ne kemény pixelekre.
- Típusos GDScript, kis függvények. Új, nem triviális logikához legyen egy kis teszt (`tests/rp_*.gd` + `.tscn`, mint a `tests/duty_test.*`: `MINDEN RENDBEN` és `quit(0/1)`).
- A végén futtasd: import, a saját teszted, `tests/duty_test.tscn`, `tests/smoke_test.tscn` – maradjon minden zöld.
- A jelentésed: mit hoztál létre, milyen nyilvános függvényeket/jeleket ad a kódod, mit kérsz a fő ágenstől (például Duty-mezőt, bekötést), és mit nem csináltál meg.
