# Sorompó

**Határőr souls-like.** Te vagy az utolsó határőr egy olyan határon, amelyről már senki sem tudja, mit választ el mitől.

Godot 4.4 · Mobile renderer · iOS / Android / web / PC

A teljes terv: [docs/GDD.md](docs/GDD.md)

## Futtatás

1. Töltsd le a [Godot 4.4-et](https://godotengine.org/download).
2. Import → válaszd ki ezt a mappát (`project.godot`).
3. F5.

## Irányítás

| | Billentyűzet / egér | Kontroller | Érintés |
|---|---|---|---|
| Mozgás | WASD | bal kar | bal oldali joystick |
| Kamera | egér (kattintás után) / IJKL | jobb kar | jobb oldal húzása |
| Könnyű ütés | bal klikk / U | R1 | ÜTÉS koppintás |
| Nehéz ütés | jobb klikk / O | R2 | ÜTÉS nyomva tartás |
| Gurulás / futás | Space (koppint / tart) | B / ○ | GURUL |
| Lámpaolaj (gyógyítás) | R | X / □ | OLAJ |
| Interakció | E | Y / △ | E |
| Célpont-rögzítés | Q / Tab / középső klikk | R3 | CÉL |
| Érintéses gombok asztali gépen | F1 | | |

## Teszt

```bash
godot --headless --path . res://tests/smoke_test.tscn
```

Végigpróbálja a gurulást, az ütéseket, a halált és az irattáskát, az igazoltatást, a pihenést és szintlépést, valamint az érintéses gombokat.

## Webes build telefonon

Minden push után a GitHub Actions lefuttatja a tesztet, és webes buildet készít. Ha a repóban be van kapcsolva a GitHub Pages (**Settings → Pages → Source: GitHub Actions**), a játék böngészőből elérhető, iPhone-on is.

## iOS

Az iOS-buildhez Mac és Xcode kell, valamint Apple Developer fiók. A Godot-ban: **Project → Export → iOS**, majd az Xcode-projektből telepíthető a telefonra. Automatikus TestFlight-feltöltés a 6. ütemtervi lépésben jön.
