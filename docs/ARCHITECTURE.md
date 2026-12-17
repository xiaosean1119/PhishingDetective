# Technical Architecture

## Phishing Saga

## 1. System summary

Phishing Saga is a local Godot 4.7.2 application. The configured main scene is `saga_game.tscn`, a root `Control` node that runs `saga_game.gd`. That script owns the active game flow, board state, dynamically constructed UI, audio, and local persistence.

There is no server, account system, analytics service, or runtime network dependency.

## 2. Runtime context

```mermaid
flowchart LR
    Player[Player / mouse input] --> Game[Godot Control scene]
    Game --> Board[7x7 board state]
    Game --> CaseData[In-script level and case data]
    Game --> Assets[Local SVG, image, and audio assets]
    Game --> Save[Godot user://progress.cfg]
    Save --> Game
```

## 3. Startup and scene composition

1. Godot reads `project.godot` and loads the configured main scene by UID.
2. `saga_game.tscn` creates a single full-window `Control` and attaches `saga_game.gd`.
3. `_ready()` randomizes the game, loads local progress, constructs audio players and shared UI elements, then displays the level map.
4. Screens are built dynamically with Godot `Control` nodes; the scene file remains a small root scene.

The project uses canvas-item stretch with an expanding aspect mode. The renderer is configured for Windows Direct3D 12 in the project settings.

## 4. Main code responsibilities

| Path or component | Responsibility |
|---|---|
| `project.godot` | Project name, main scene, feature version, window stretch, renderer, and icon. |
| `saga_game.tscn` | Root `Control` scene attached to the active game script. |
| `saga_game.gd` | Active application controller: level/case data, map, case briefing, board generation, input, matching, special effects, scoring, clues, verdicts, animations, audio, and saves. |
| `assets/tiles/` | Five SVG match-tile symbols. |
| `assets/ui/` | Case, lock, trophy, star, and button graphics. |
| `assets/audio/` | Music and sound effects, plus music credit. |
| `docs/` | Product, design, architecture, implementation, and report documentation. |

The earlier prototype scenes (`main_menu`, `level_map`, `game`, and `cyber_campus`), their scripts, the quiz question bank, and assets used only by those prototypes have been removed. `saga_game.tscn` is the sole active game scene.

## 5. State and data model

### Static content

- `LEVELS`: nine case dictionaries with title, score target, moves, sender, subject, body, URL text, expected verdict, and three clue strings.
- `LEVEL_OBJECTIVES`: score-only, collect-kind, or create-special objective for each level.
- `LEVEL_LAYOUTS`: seven-by-seven string rows; `#` denotes a fixed blocked cell.
- `TILE_NAMES`, `TILE_TEXTURES`, and `TILE_CARD_COLORS`: the five tile kinds and their display resources.

Level and case content is currently authored as constants in `saga_game.gd`; it is not loaded from a remote service or editable content database.

### Mutable runtime state

- `board`: 7 × 7 integer grid. `BLOCKED_TILE` is `-2`; `EMPTY_TILE` is `-1`; playable tile kinds are non-negative indices into `TILE_NAMES`.
- `specials`: parallel grid for `SPECIAL_NONE`, row clear, column clear, and Firewall special types.
- Run state: current level, score, remaining moves, objective progress, discovered clue indices, selected tile, hints, and busy/animation state.
- Progress state: highest unlocked level, best star rating per level, music preference, and SFX preference.

## 6. Board-resolution pipeline

```mermaid
sequenceDiagram
    actor Player
    participant Input as _input / _try_swap
    participant Match as _find_matches
    participant Resolve as _resolve_matches
    participant UI as Board and HUD

    Player->>Input: Swap adjacent cells
    Input->>Match: Check resulting lines
    alt No match and no special effect
        Input->>UI: Revert swap, show hint, keep move
    else Valid move or special combo
        Input->>Resolve: Spend one move
        Resolve->>Resolve: Find/expand matches and specials
        Resolve->>UI: Animate clear, update score/objective/clues
        Resolve->>Resolve: Drop survivors and refill columns
        Resolve->>Match: Resolve cascade
        Resolve->>UI: Refresh case panel and verdict gate
    end
```

Implementation outline:

1. `_input()` resolves mouse clicks/drags to board cells.
2. `_try_swap()` swaps tile kind and special metadata together; invalid swaps are reverted without spending a move.
3. `_find_matches()` scans horizontal and vertical runs and returns unique matched cells.
4. `_find_special_candidate()` creates a line-clear tile for a four-match or a Firewall for a five-match.
5. `_expand_special_matches()` adds row/column or symbol-wide effects; consumed Firewall cells are tracked to avoid re-triggering their own color clear.
6. `_animate_match_clear()` performs the clear pulse, particles, and score callout.
7. `_resolve_matches()` updates score/objective/clues, clears cells, compacts each affected column segment around blockers, fills new tiles, animates falling, and recursively resolves cascades.
8. `_update_stats()` refreshes score, moves, objective text, progress bar, and verdict-button eligibility.

Special-to-special swaps are treated as valid actions. Pending combo state is consumed by the next resolution pass; line specials seed their corresponding clear effects, while Firewall effects use the color of the paired tile. Two Firewall tiles clear all playable cells.

## 7. UI architecture

- A shared shell owns the background, header, music/SFX buttons, and content screen container.
- `_show_map()`, `_show_case_brief()`, `_show_game()`, and `_show_verdict()` build the main screen states.
- Board cells are `Button` nodes in a `GridContainer`; each contains a texture and optional special marker.
- An overlay `Control` hosts particles, falling-tile ghosts, and floating score callouts so effects can animate independently of the grid layout.
- UI strings are written in English in the game script.

## 8. Audio architecture

- `AudioStreamPlayer` nodes handle background music and sound effects.
- Music and SFX preferences are independent and persisted in the local config file.
- Audio streams are loaded from `res://assets/audio/`; the background music loops where supported by its stream format.
- Audio is optional and can be disabled from the in-game header.

## 9. Persistence and privacy

- Progress is saved locally with Godot `ConfigFile` at `user://progress.cfg`.
- The file stores the highest unlocked level, best stars, music enabled, and SFX enabled. Saves from the temporary all-levels-open mode are migrated back to Level 1 once while retaining stars and audio preferences.
- The game does not upload saves, telemetry, case answers, or player identifiers.
- Example URLs are text labels only; the project does not request external pages.

## 10. Resource and build flow

- Project assets are referenced with `res://` paths and imported by the Godot editor.
- `.godot/` is generated editor/import cache and is excluded from version control.
- Exported desktop binaries and packs are excluded by `.gitignore`; builds should be distributed through a release artifact when needed.
- The repository includes source assets and licensing files so the project can be imported and exported locally.

## 11. Known constraints

- `saga_game.gd` is a large controller script. UI construction, content data, gameplay rules, and persistence currently share one file.
- Case and level data are hard-coded; changing content requires editing the script.
- There is no automated test suite, remote save, or localization layer.
- The special-combo path has passed Godot project startup and ordinary gameplay has been playtested, but every combo arrangement still needs dedicated in-game validation.
- Match generation and level balance should be playtested across all nine layouts and objectives.

## 12. Extension seams

Possible future refactors, not required for the current game:

1. Move case and objective dictionaries into validated JSON/Resource files.
2. Split board resolution, case progression, persistence, and UI building into separate controller/resources.
3. Add automated tests for match detection, special generation/effects, objective accounting, and save/load.
4. Add localization data while keeping the current English interface as the default.
