# Mob Town

A menu-driven mafia RPG for Android and Windows. Rise from street thug to Don of a fictional New York-style city by running jobs, building a crew, buying rackets and beating rivals.

Made with [Godot 4.8](https://godotengine.org/) and GDScript. Offline, single player, no real-money purchases.

## Play it

Download the newest build from the [Releases page](https://github.com/TheBenPsych/Mob-Town/releases):

- **Windows:** `MobTown.exe`
- **Android:** `MobTown.apk`

Step-by-step install help is in [docs/SETUP_GUIDE.md](docs/SETUP_GUIDE.md).

## Project layout

| Folder | What's in it |
|---|---|
| `data/` | All game content and balance numbers (JSON) |
| `scenes/` | Godot scenes |
| `scripts/autoload/` | Always-loaded game systems: GameState, Economy, Timers, SaveSystem, RivalAI |
| `scripts/ui/` | Screens and the noir theme |
| `assets/` | Fonts (and later art and sound) |
| `tests/` | Automatic tests |
| `docs/` | Design document, progress log, setup guide |

## Run the tests

```
godot --headless --path . --script res://tests/run_tests.gd
```

GitHub runs the tests and builds both versions automatically on every push (see the **Actions** tab).

## Docs

- [Design](docs/DESIGN.md)
- [Progress](docs/PROGRESS.md)
- [Credits](CREDITS.md)
