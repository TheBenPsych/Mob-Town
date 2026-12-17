# Progress

## Stage 1: Setup (v0.1.0) - done 2026-12-17

- Godot 4.8 project with portrait phone layout (720x1280) and a resizable 450x800 window on Windows.
- Mob noir theme: charcoal, leather brown, gold, red, cream. Limelight (Art Deco) headings, Oswald body text.
- Main screen: status bar (Cash, Health, Level, Energy, Stamina, XP) and 10 big menu rows.
- Every tab opens a "coming in Stage N" screen with a Back button.
- Windows keys: 1-9 and 0/P switch tabs, Esc/Backspace goes Home, Enter = repeat last mission (stub until Stage 3).
- Android back button goes Home, then quits from Home.
- Autoloads in place: GameState (loads data/*.json and starting stats), Economy (XP curve, racket price, cash format), Timers, SaveSystem, RivalAI (placeholders).
- Content data: config, districts, Docks missions, gear, rackets, bosses.
- 18 automatic tests (XP curve, racket price, cash format, data files).
- GitHub Actions builds a Windows .exe and Android .apk on every push, and publishes a Release whenever the game version (config/version in project.godot) goes up.

### Decisions made

- Android builds for now are debug-signed by GitHub. A real release key comes in Stage 9.
- 0 = Godfather, P = Profile (only 9 number keys for 11 tabs).
- 1 skill point = +10 max Health (1 felt too small). Will be checked in Stage 8.

### Known issues / to do

- Day-one level 10 isn't reachable with the current numbers (see DESIGN.md, XP table). To fix with a balance simulator in Stage 3.

## Menu redesign (v0.1.1) - 2026-12-17

- New header with rank title ("Street Thug · Level 1").
- Status panel with meter bars for Health, Energy, Stamina and XP, plus Bank and Favors.
- Boss's Orders card on Home with a gold DO IT button.
- Menu rows grouped into The Streets / The Family / The City, with icon medallions, SOON tags and chevrons.
- Bottom navigation bar (Home, Missions, Fight, Mob, Profile).
- 12 original icons (assets/icons), slide-in screen transitions, press bounce on buttons, nicer toast pop-up.
- Rank titles added to data/config.json.

## Next: Stage 2 - Stats, timers, save/load
