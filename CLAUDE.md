# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Role

You are a **senior Flutter full-stack developer** building a production-grade mobile game. Every decision must prioritise scalability, testability, and App Store compliance. Think in terms of clean separation of concerns, server-authoritative security, and zero-rebuild performance. Read the design documents in `game-design/` before implementing any feature — they are the source of truth.

## Commands

```bash
flutter pub get                        # Install dependencies
flutter analyze                        # Static analysis (flutter_lints rules)
flutter test                           # Run all tests
flutter test test/<file>_test.dart     # Run a single test file
flutter test --name "test name"        # Run a single test by name
flutter run                            # Run app (default device)
flutter run -d chrome                  # Run on web
flutter run -d macos                   # Run on macOS
flutter build apk --release            # Android release build
flutter build ios --release            # iOS release build
```

## Project Overview

Numbers Game is a Flutter mobile game where players solve number-based challenges on 3x3 grids under time pressure. Three game modes: **Classic** (endless, 3 hearts, progressive difficulty), **Blitz** (60-second sprint, no hearts, no per-grid timer), and **Daily** (10 curated challenges, same seed for all players, one attempt per day). Players earn bits (currency) from scores, collect consumable potions via drops, and compete on mode-specific leaderboards (best score per player). Targets iOS (App Store), Android (Play Store), macOS, Linux, Windows, and web.

**Current state:** Auth feature implemented (Apple + Google sign-in via Supabase, GoRouter with auth redirect guard, custom theme). Home screen is a placeholder.

## Architecture — Clean Architecture + Feature-First

Strictly follow the layer rules below. Every feature has three layers plus the game feature has an additional `engine/` layer. **Never skip layers or import upward.**

```
lib/
 ├── core/
 │   ├── constants/          # App-wide constants, enums
 │   ├── theme/              # Material 3 theming (muted blue-grey seed #7C8B9A)
 │   ├── utils/              # Pure utility functions
 │   └── services/           # Shared services (audio, haptics, storage)
 │
 ├── features/
 │   ├── auth/               # data / domain / presentation
 │   ├── game/               # data / domain / engine / presentation
 │   ├── leaderboard/        # data / domain / presentation
 │   ├── store/              # data / domain / presentation
 │   └── profile/            # data / domain / presentation
 │
 ├── shared/
 │   ├── widgets/            # Reusable UI components
 │   └── models/             # Cross-feature data models
 │
 └── main.dart               # App entry point, Riverpod ProviderScope
```

### Layer Rules

- **domain/** — Pure Dart only. Models, entities, enums, repository interfaces (abstract classes). Zero dependencies on Flutter, Supabase, or any package.
- **data/** — Implements domain interfaces. Depends on domain. Contains all Supabase calls, JSON parsing, local storage. Never imported by presentation directly — always accessed through domain interfaces via Riverpod providers.
- **presentation/** — Flutter widgets + Riverpod providers/notifiers. Depends on domain. Never contains business logic.
- **engine/** (game feature only) — Pure Dart. No Flutter imports. Handles round lifecycle, challenge sequencing, timer decay, heart management, scoring, difficulty scaling, potion effects, event recording. This is the most critical layer — it must be 100% unit testable with no UI coupling.

### Import Discipline

- `presentation → domain` (YES)
- `data → domain` (YES)
- `presentation → data` (NO — use providers that expose domain interfaces)
- `domain → data` (NO)
- `engine → anything outside domain` (NO)
- `features/X → features/Y` (NO — communicate through `shared/` or `core/`)

## State Management — Riverpod

- Use `flutter_riverpod` with code generation (`riverpod_generator`) when available.
- Prefer `Notifier` / `AsyncNotifier` over legacy `StateNotifier`.
- Game timer must use `ValueNotifier` or `Ticker` to avoid widget rebuilds on every tick.
- Providers live in `presentation/` of their feature; shared providers in `core/services/`.

## Game Modes

| Mode | Hearts | Session | Timer | Potion Drops |
|---|---|---|---|---|
| Classic | 3 | Endless until death | Per-grid (6s→2s decay) | Yes |
| Blitz | None | 60-second global countdown | Global 60s only, no per-grid timer | No |
| Daily | 3 | 10 fixed challenges, same seed for all | Per-grid (6s→2s decay) | Yes |

## Game Engine Rules (Critical)

The game engine at `features/game/engine/game_engine.dart` is the heart of the app.

### Core State

```dart
GameState: hearts, challengeIndex, gridIndex (0-4), timeRemaining,
           globalTimeRemaining (Blitz only), currentChallenge, mode, score,
           bitsEarned, phase (playing/gameOver), potionEffects, events (List<GameEvent>)

GameEvent: type (correct/wrong/timeout/grid_skip), gridIndex, challengeIndex,
           timeRemaining, timestamp — recorded during play, sent to server at session end

ActivePotionEffects: secondChanceActive, fortuneTonicRoundsLeft, timerFrozen,
                     timerFreezeRemaining, reviveAvailable
```

### Gameplay Logic

| Event | Hearts | Grid | Score | Timer |
|---|---|---|---|---|
| Correct (Classic/Daily) | No change | Next grid | +100 + (timeRemaining * 10).round() | Reset to next grid's time |
| Correct (Blitz) | N/A | Next grid | +100 + (globalTimeRemaining * 10).round() | Global keeps counting down |
| Wrong answer | -1 (absorbed if Second Chance active) | Stay | No change | Keeps running |
| Timeout | -1 (Classic/Daily only) | Next grid | No change | Reset to next grid's time |
| Game over (0 hearts) | Check Revive potion first | — | Final | — |

### Timer: `max(6.0 - gridIndex * 1.0, 2.0)` seconds (Classic/Daily). Keeps running on wrong answer. Blitz uses global 60s only.

### App Lifecycle: Timer does NOT pause on app backgrounding. No save/restore on app kill. Prevents pause-abuse.

### Round = 1 Challenge (5 grids). Potion drops evaluated at round completion.

### Bits: `bitsEarned = (finalScore / 10).floor()`, credited at session end via RPC.

### Leaderboards: Best score per player per mode. Each player appears once.

### Difficulty Scaling (Classic): Challenges 1-5 Easy, 6-10 Easy+Medium, 11-15 Medium, 16-20 Medium+Hard, 21+ Hard. Number range and distractor closeness scale with tier.

## Challenge Types (6 Core)

| Type | Instruction | Difficulty |
|---|---|---|
| `highest` | Find the highest number | Easy |
| `lowest` | Find the lowest number | Easy |
| `closest` | Find the number closest to N | Medium |
| `odd_one_out` | Find the only odd/even number | Medium |
| `prime` | Find the prime number | Hard |
| `sum_to_n` | Find two numbers that sum to N | Hard (2 taps required) |

Grid: 3x3, 9 numbers, 1 correct + 8 plausible distractors (or 2 correct + 7 for sum_to_n). No duplicates. Daily mode uses seeded `Random` for deterministic grids.

Challenge JSON files: `assets/challenges/{easy,medium,hard}.json`. Each contains an array of `{id, instruction, type, difficulty, rules: {min_value, max_value, distractor_min_delta, distractor_max_delta, target_value, required_selections}}`. Same format as Supabase `challenges.config` JSONB — shared parser.

## Potion System

- **Pre-select up to 3 potions** via bottom sheet before starting a game. Tap mode → bottom sheet with inventory + 3 slots → confirm to start.
- **Auto-triggered (passive):** Second Chance (absorbs 1 wrong tap), Revive (resurrects with 1 heart on death).
- **Manual activation (active):** Time Freeze (pause 5s), 50/50 (remove 4 wrong), Grid Skip (auto-solve for full points), Scanner (highlight answer 3s, timer keeps running), Heart Refill (+1, max 4), Fortune Tonic (2x drops for 5 rounds).
- Only one manual potion active at a time. Cannot swap mid-game.
- **Drops:** 20% per completed round (40% with Fortune Tonic). Guaranteed at milestone rounds (5, 10, 15...). Rarity scales: Rounds 1-10 mostly Rare, 11-20 mostly Epic, 21+ significant Legendary. No drops in Blitz.

## Supabase Backend

### Tables: `profiles`, `scores`, `inventory`, `challenges`, `store_items`, `transactions`, `daily_challenges`

### Security — Server-Authoritative (Non-Negotiable)

- **RLS is mandatory on every table.** Never disable it.
- **Scores:** No direct client insert. `submit_game_score` RPC replays game events server-side to calculate score. Prevents fake scores.
- **Currency (bits):** Protected by RLS check constraint on `profiles`. Only mutated via RPC.
- **Inventory:** No direct client update. All mutations via RPC (`grant_potion_drop`, `consume_potion`, `purchase_item_with_bits`).
- **Purchases:** `purchase_item_with_bits` uses `SELECT ... FOR UPDATE` to prevent double-spend.
- **Transactions table:** Append-only audit log for all currency/inventory mutations.
- **Leaderboards:** `get_leaderboard` RPC returns best score per player using `DISTINCT ON`.
- **Account deletion:** `delete_own_account` RPC + Supabase Edge Function (required for Apple App Store compliance).
- `handle_new_user` trigger auto-creates `profiles` + `inventory` on signup.
- Daily mode: `submit_game_score` enforces one attempt per day.

### RPC Functions (7): `submit_game_score`, `purchase_item_with_bits`, `grant_potion_drop`, `consume_potion`, `get_leaderboard`, `handle_new_user` (trigger), `delete_own_account`

### Auth Flow

- Google OAuth + Apple Sign-In (Apple mandatory for iOS App Store).
- Silent re-login on app open. GoRouter auth guard.
- Country captured once from device locale (`Platform.localeName`).
- Account deletion available in Profile screen (Apple requirement).

## Offline Support

- Fixed challenges always available offline.
- AI challenges and daily mode require network.
- Scores and potion drops earned offline are queued locally and synced on reconnect via RPC.
- Store purchases require network.
- Conflict resolution: server state is authoritative. Client sends deltas, server applies.

## Routing — GoRouter

`/` (Splash) → `/auth` → `/home` → [potion selection bottom sheet] → `/game/:mode` → `/game-over` → `/leaderboard/:mode`
Also: `/profile` (includes settings + account deletion), `/store`. Auth redirect guard on all protected routes. Selected potions passed to game screen via `extra` route state.

## UI — Game Screen Layout

```
[ Hearts ] [ Timer Bar ] [ Score ]
     [ Instruction Text ]
       [ 3x3 Grid ]
 [ Potion ] [ Potion ] [ Potion ]
```

- Grid widget: stateless, receives numbers + callback, zero logic.
- Timer: `ValueNotifier` + `ValueListenableBuilder`, no `setState`.
- Haptics: Light (tap), Medium (correct), Heavy (wrong/timeout).
- Audio: Tick-tock (last 3s), success chime, error buzz, level complete jingle. Preloaded at game start.

## Performance Requirements

- No widget rebuilds during timer ticks.
- Preload all assets during splash screen.
- Clamp animation durations. No `setState` in game-critical loops.
- Audio player instances pre-warmed.

## Testing Strategy

- **Unit tests (mandatory, pure Dart):** Game engine, timer logic, grid generation, scoring (Classic + Blitz formulas), all 8 potions, drop logic, bits calculation, difficulty tiers, daily seed determinism, game event recording.
- **Widget tests:** Grid taps (including sum_to_n two-tap), timer expiry, hearts, potion tray, potion selection bottom sheet, navigation.
- **Integration tests:** Full game session, auth flow, offline→online sync, account deletion.

## Development Order

1. Game engine (pure Dart, fully unit tested)
2. Fixed challenge definitions (JSON for all 6 types)
3. Timer + hearts logic
4. Grid generation with distractor logic
5. Difficulty tier system
6. Flutter UI (game screen, grid widget, HUD)
7. Potion engine logic (all 8 potions, effects, drops)
8. Supabase auth (Google + Apple)
9. Score submission RPC + leaderboards (best per player)
10. Daily challenge mode (seed system)
11. Blitz mode (global 60s timer, no per-grid timer)
12. Store + bits economy
13. Offline queue + sync
14. Audio & haptics polish
15. Potion selection bottom sheet + tray UI
16. Account deletion (Apple requirement)

## Tech Stack

- Flutter (latest stable), Dart SDK ^3.10.8
- Material 3 with `ColorScheme.fromSeed(seedColor: Colors.indigo)`, light + dark via `ThemeMode.system`
- State: `flutter_riverpod`
- Routing: `go_router`
- Backend: `supabase_flutter`
- Auth: `sign_in_with_apple` (iOS), Google OAuth via Supabase
- Audio: `audioplayers`
- Local storage: `SharedPreferences`
- Linting: `flutter_lints` ^6.0.0

## Design Documents

Always consult these before implementing:

- `game-design/high-level-design.md` — Complete architecture, game rules, all 3 modes, scoring, 6 challenge types with JSON format, potion system, difficulty tiers, app lifecycle, offline support, error handling, account deletion
- `game-design/supabase-schema.md` — 7 tables, RLS policies, 7 RPC functions, security model summary

## Known Issues

- Supabase credentials are loaded from `.env` via `flutter_dotenv`. Copy `.env.example` to `.env` and fill in your values (see `lib/core/constants/supabase_config.dart`). The `.env` file is gitignored.
- Google OAuth requires deep link configuration (`io.supabase.numbersgame://login-callback/`)
- Google "G" logo on auth screen uses a text placeholder — replace with official SVG asset
