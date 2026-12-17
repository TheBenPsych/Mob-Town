# Mob Town: Design Document

**Working title:** Mob Town. Other title ideas: *Made Men*, *Omertà City*, *Family Business*.

**Genre:** Menu-driven mafia RPG. Offline-first single player.
**Platforms:** Android (phone, portrait first) and Windows (centered, resizable window).
**Engine:** Godot 4.8 (latest stable as of December 2026), GDScript.

All names, people and places in this game are fictional. No names, art, text or code from any other game are used.

---

## 1. Vision

You rise from street thug to Don of a fictional New York-style city by running jobs, building a crew, buying rackets and beating rivals. Sessions are short check-ins: numbers go up, and there is always "one more job before bed."

What we keep from the classic mob RPGs of the late 2000s:

- List-based missions with a big **Do It** button.
- **"Excellente!"** (success) and **"Insuccesso"** (failure) result pop-ups.
- Crew size plus gear decides fights.
- A **Hit List** with bounties.

## 2. Core loop

Spend **Energy** on missions and **Stamina** on fights → earn **Cash**, **XP** and **loot** → buy **gear** and **rackets** → **level up** → unlock new **districts**. Meters refill on real-time timers, even while the game is closed.

## 3. Stats

| Stat | What it does |
|---|---|
| Cash | Money. Anything not in the Bank can be stolen when you lose a fight. |
| Energy | Spent on missions. |
| Stamina | Spent on fights, 1 per fight. |
| Health | Lost in fights. Under 25 Health you can't attack. |
| Attack / Defense | Skill stats. Count more than gear and scale with level. |
| Level / XP | XP to next level = `10 × level² + 40 × level`. |
| Favors | Earned currency (daily login, achievements, bosses). Spent on refills and perks. Never sold for real money. |

**Level-up:** you get 5 skill points. Each point buys +1 max Energy, +1 max Health (see note), +1 Attack or +1 Defense. +1 max Stamina costs 2 points. Level-up also refills Energy, Stamina and Health.

> Note: +1 max Health per point feels small next to 100 starting Health. Default for now: **1 point = +10 max Health**. Will be checked in Stage 8 balance.

### Starting numbers

| Stat | Start |
|---|---|
| Cash | $500 |
| Energy | 10 |
| Stamina | 5 |
| Health | 100 |
| Attack | 1 |
| Defense | 1 |
| Crew | 1 (just you) |

### Refill timers

| Meter | Levels 1-10 | Level 11+ |
|---|---|---|
| Energy | +1 every 3 min | +1 every 5 min |
| Stamina | +1 every 3 min | +1 every 5 min |
| Health | +5 every 3 min | +5 every 3 min |

Class bonuses change these (see Classes). Countdowns to the next +1 are shown in the status bar.

### XP table (first levels)

| Level | XP to next | Total XP to reach next |
|---|---|---|
| 1 | 50 | 50 |
| 2 | 120 | 170 |
| 3 | 210 | 380 |
| 4 | 320 | 700 |
| 5 | 450 | 1,150 |
| 6 | 600 | 1,750 |
| 7 | 770 | 2,520 |
| 8 | 960 | 3,480 |
| 9 | 1,170 | 4,650 |
| 10 | 1,400 | 6,050 |

**Target:** level 10 on day one.

> Balance note (to fix in Stage 8): reaching level 10 needs 4,650 XP. Docks missions give about 1.2 XP per Energy, and Energy refills about 480 per day, plus level-up refills. Day-one level 10 will need either more XP per Energy in early districts, bigger max Energy early, or a flatter curve. Stage 3 will add a balance simulator test to tune this.

## 4. Classes

Chosen at the start. Changing class costs **50 Favors**.

| Class | Bonus |
|---|---|
| Earner | +10% racket income |
| Enforcer | Health refills 50% faster, +5% fight damage |
| Fixer | Energy refills 25% faster |

## 5. Districts and missions

A **district** is one part of the city with 8-10 missions and a Boss at the end. Each mission card shows Energy cost, cash range, XP, required items, crew size and possible loot.

**Mastery** is a bar that fills each time you repeat a mission. Mastering every mission in a district gives a reward, 1 skill point, and opens Mastery tiers 2 and 3 (same missions, higher rewards, harder requirements).

| # | District | Unlock level | Boss |
|---|---|---|---|
| 1 | The Docks | 1 | "Fish-Eye" Moretti |
| 2 | Little Sicily | 8 | Sal, Don Carlo's nephew |
| 3 | The Bowery | 18 | The Russo Brothers |
| 4 | Garment District | 30 | Iron Lou Bianchi |
| 5 | Casino Row | 45 | The Croupier |
| 6 | Uptown | 60 | Councilman Greer |
| 7 | City Hall | 80 | The Commissioner |

### The Docks (level 1)

| Mission | Energy | Cash | XP | Crew | Needs | Flavor text |
|---|---|---|---|---|---|---|
| Shake down a fish vendor | 1 | $50-100 | 1 | 1 | - | "Nice fish. Shame if it started swimming again." |
| Pickpocket a tourist on the pier | 2 | $100-180 | 2 | 1 | - | "He wanted to see the real city. Now he has." |
| Steal crates off a truck | 3 | $200-350 | 3 | 2 | - | "Says 'fragile' on the side. So were the guards." |
| Lean on the bait shop owner | 4 | $350-550 | 4 | 2 | Brass Knuckles | "He'll pay. He's seen what happens to worms." |
| Rob a bookie | 5 | $600-900 | 6 | 2 | Getaway Sedan | "The odds were never in his favor." |
| Fix the dockworkers' card game | 6 | $800-1,200 | 7 | 3 | - | "Four aces. All of them yours." |
| Hijack a shipment of watches | 7 | $1,000-1,500 | 8 | 4 | Snub-nose .38 | "Now you've got all the time in the world." |
| Torch a rival's boat | 8 | $1,200-1,800 | 10 | 5 | Molotov Cocktail | "It was a lovely boat. Was." |
| **Boss: "Fish-Eye" Moretti** | Stamina | - | - | 5 | - | "He sees everything. Mostly in two directions." |

Loot: *Hijack a shipment of watches* has a 10% chance to drop the **Gaff Hook** (loot-only weapon).

### Later districts (mission list; full numbers in Stage 7)

Each district scales roughly: Energy cost ×1.6, cash ×3, XP ×1.8 compared to the one before it.

- **Little Sicily (8):** Collect from the bakery, Water down the wine shipment, Rig the bocce tournament, Run numbers out of the barbershop, Intimidate a rival capo, Steal the parish bingo money (return half, you're not a monster), Bribe the beat cop, Hit Don Carlo's warehouse. Boss: **Sal, Don Carlo's nephew**.
- **The Bowery (18):** Run a crooked dice game, Shake down a flophouse, Fence stolen furs, Break a union strike, Rob an armored car, Burn down a rival speakeasy, Smuggle crates through the subway, Spring a crew member from lockup. Boss: **The Russo Brothers** (two health bars).
- **Garment District (30):** Skim the textile payroll, Counterfeit designer labels, Hijack a fabric truck, Muscle a sweatshop owner, Launder money through a tailor, Kidnap a fashion critic's poodle, Take over the Teamsters local, Torch a competitor's showroom. Boss: **Iron Lou Bianchi**.
- **Casino Row (45):** Card-count at the high-roller table, Rig the roulette wheel, Rob the cashier's cage, Blackmail a pit boss, Run a loan-shark booth, Fix a prize fight, Hijack the casino's armored car, Buy out a lounge singer's contract. Boss: **The Croupier**.
- **Uptown (60):** Crash a charity gala, Rob a penthouse safe, Bribe a judge, Steal a museum painting, Run a stock swindle, Blackmail a socialite, Smuggle cash in a limousine, Buy a newspaper's silence. Boss: **Councilman Greer**.
- **City Hall (80):** Rig the mayoral primary, Bribe the zoning board, Wiretap the DA, Steal the city budget ledger, Take over the police union, Swap the evidence locker, Blackmail the governor's aide, Seize the city's keys. Boss: **The Commissioner**.

### Flavor text rule

Every mission gets a short, funny mob line (one sentence, under 80 characters) shown on the card and on the result pop-up.

## 6. Bosses

Bosses have a portrait, a big health bar, and take multiple hits. Each hit costs 1 Stamina. They drop rare loot and sometimes offer to join your Mob as a **lieutenant** (a crew member with a bonus).

| Boss | District | Health | Rare drop | Lieutenant bonus |
|---|---|---|---|---|
| "Fish-Eye" Moretti | The Docks | 300 | Gaff Hook | +5% Docks mission cash |
| Sal, Don Carlo's nephew | Little Sicily | 1,200 | Silver Stiletto | +1 Attack per 10 crew |
| The Russo Brothers | The Bowery | 2 × 2,000 | Twin Sawed-offs | +5% fight cash |
| Iron Lou Bianchi | Garment District | 8,000 | Iron Fist Vest | +5% Defense |
| The Croupier | Casino Row | 15,000 | Loaded Dice (+Favors) | +5% racket income |
| Councilman Greer | Uptown | 30,000 | Armored Town Car | -10% Hospital cost |
| The Commissioner | City Hall | 60,000 | Golden Badge | +10% all income |

## 7. Mob (your crew)

- You can bring at most **5 × your level** crew members into any fight.
- Each fighting member uses 1 weapon, 1 armor and 1 vehicle from your Stockpile, best first.
- Recruit by **crew code** (a short code a friend shares, online stage), **cash hire** (price rises with each hire), or **boss rewards**.
- Cash hire price: `$1,000 × 1.15^(hires so far)`.

## 8. Gear (Stockpile)

Attack / Defense, price, upkeep per hour (an hourly cost while owned), unlock level.

### Weapons

| Item | Att/Def | Price | Upkeep/hr | Level |
|---|---|---|---|---|
| Brass Knuckles | 1/0 | $150 | $0 | 1 |
| Molotov Cocktail | 4/0 | $600 | $0 | 1 |
| Snub-nose .38 | 3/1 | $1,200 | $10 | 1 |
| Pump Shotgun | 5/2 | $6,000 | $40 | 8 |
| Tommy Gun | 8/2 | $25,000 | $100 | 15 |
| Gaff Hook (loot only) | 2/1 | - | $0 | - |
| Silver Stiletto (loot only) | 6/3 | - | $0 | - |

### Armor

| Item | Att/Def | Price | Upkeep/hr | Level |
|---|---|---|---|---|
| Leather Jacket | 0/2 | $400 | $0 | 1 |
| Wool Overcoat | 0/4 | $3,000 | $15 | 6 |
| Steel-plate Vest | 1/7 | $20,000 | $80 | 18 |

### Vehicles

| Item | Att/Def | Price | Upkeep/hr | Level |
|---|---|---|---|---|
| Delivery Bicycle | 0/1 | $300 | $0 | 1 |
| Getaway Sedan | 2/3 | $5,000 | $40 | 1 |
| Armored Truck | 3/8 | $60,000 | $250 | 25 |

## 9. Rackets

A **racket** is a business you own that pays hourly income. Price rises 10% for each one of that racket you already own. The game warns you when total upkeep is higher than total income.

| Racket | Price | Income/hr | Unlock level |
|---|---|---|---|
| Newsstand | $2,000 | $50 | 1 |
| Shoeshine Stand | $6,000 | $140 | 3 |
| Pawn Shop | $15,000 | $300 | 5 |
| Numbers Parlor | $40,000 | $750 | 10 |
| Speakeasy | $90,000 | $1,500 | 15 |
| Nightclub | $300,000 | $4,500 | 25 |
| Trucking Company | $750,000 | $10,000 | 35 |
| Casino | $2,000,000 | $25,000 | 45 |

## 10. Fights

- Rivals are AI mobsters near your level.
- **Win chance** = attack / (attack + defense), clamped to 10%-90%.
- **Effective attack** = Attack skill × (1 + level / 10) + gear Attack of fighting crew + crew × 2.
- **Effective defense** = Defense skill × (1 + level / 10) + gear Defense of fighting crew + crew × 2.
- Winner takes XP and 10% of the loser's unbanked cash.
- Result card, plus a **Rivals** list (people who attacked you) with a **Revenge** button.
- **Hit List:** pay a bounty on a rival; whoever beats them claims it.
- Death isn't permanent: at 0 Health you wake up in the **Hospital**.

## 11. Places

- **Bank:** 10% fee on each deposit. Banked cash can't be stolen.
- **Hospital:** heal for cash. Cost scales with level.
- **Godfather:** shop that sells refills and perks for Favors.

## 12. Meta systems

- Achievements, daily login streak, 3 daily jobs, profile stats.
- News feed, e.g. *"Vinnie attacked you and stole $4,200. Revenge?"*
- Offline: AI rival mobsters attack you while you're away. Meters refill while closed (saved timestamps).

## 13. Controls

- **Phone:** tap the big menu rows. Back button returns to Home.
- **Windows:** mouse, plus keyboard shortcuts:
  - **1-9** switch tabs: 1 Home, 2 Missions, 3 Fight, 4 Hit List, 5 Mob, 6 Stockpile, 7 Rackets, 8 Bank, 9 Hospital.
  - **0** Godfather, **P** Profile (default picks for the two tabs past 9).
  - **Enter** repeats the last mission.
  - **Esc / Backspace** goes back to Home.
- Repeat-last-mission and "spend all Energy" buttons on the Missions screen.

## 14. Look and feel

- Header: MOB TOWN wordmark between gold lines, with your rank and level under it.
- Status panel: big gold Cash, Bank and Favors on the right, then meter bars for Health (red), Energy (gold), Stamina (steel blue) and XP, each with value and refill countdown.
- Home screen: a **Boss's Orders** card (suggested next mission with a gold DO IT button), then big tappable menu rows grouped under Art Deco dividers:
  - **The Streets:** Missions, Fight, Hit List
  - **The Family:** Mob, Stockpile, Rackets
  - **The City:** Bank, Hospital, Godfather, Profile
- Each row: round gold medallion icon, title, one-line description, a SOON tag until its stage ships, keyboard hint (Windows only), chevron.
- Bottom navigation bar: Home, Missions, Fight, Mob, Profile. The current tab glows gold.
- Screens slide in from the right; buttons squish slightly when pressed.
- Ranks by level: Street Thug (1), Associate (5), Soldier (10), Capo (20), Underboss (40), Consigliere (60), Don (80).
- Mob noir theme:

| Use | Color |
|---|---|
| Background (charcoal) | `#1C1A18` |
| Panels (leather brown) | `#4A3020` |
| Accent (gold) | `#C9A227` |
| Danger (red) | `#B3261E` |
| Text (cream) | `#F2E6C9` |

- Headings in an Art Deco font (Limelight), body in Oswald. Both free (SIL Open Font License), credited in CREDITS.md.
- Cards for missions, items and rackets. Animations, sound and screen shake come in Stage 8.

## 15. Tech

- Godot 4.8, GDScript. All content and balance in `data/*.json`.
- Local JSON save in `user://` with a version number.
- Autoloads (scripts that are always loaded): `GameState`, `Economy`, `Timers`, `SaveSystem`, `RivalAI`.
- Tests for fight math, income and offline catch-up (`tests/`).
- Each stage ends with a GitHub release with an Android APK and a Windows .exe.
- Backend (Nakama or Supabase) is only proposed at the online stage.
- No real-money purchases.

## 16. Roadmap

1. Setup: Godot, repo, themed menu running on Windows and phone.
2. Stats, timers, save/load.
3. Missions, rewards, level-ups.
4. Gear shop, rackets, Bank.
5. Mob, fights, AI rivals, Hospital.
6. Hit List, bosses, mastery, Godfather.
7. Full content, achievements, daily jobs, news feed.
8. Polish, tutorial, balance.
9. Signed release builds.
10. Online (optional).
