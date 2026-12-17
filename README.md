# Phishing Saga

Phishing Saga is a 2D educational match-three game about recognizing phishing messages. Players match symbols to earn points and uncover clues, then decide whether each case is legitimate or phishing.

## Features

- Nine email and SMS investigation cases
- Match-three gameplay with special tiles and cascading falls
- Score targets and additional objectives that vary by level
- Three clues per case, followed by a phishing verdict
- Sequential level unlocks, star ratings, and locally saved progress
- Optional background music and sound effects

## Run the project

1. Install **Godot Engine 4.7** or a compatible later 4.x version.
2. Clone or download this repository.
3. In Godot Project Manager, choose **Import**, select this folder's `project.godot`, and open it.
4. Press **F6** to run the active `saga_game.tscn` scene, or press **F5** to run the project.

## Controls

- Select two adjacent tiles by clicking them, or drag from one tile to an adjacent tile.
- Match three or more identical symbols to score and reveal case clues.
- Complete the score target and the level's extra objective to enable the verdict.
- Use the case evidence to choose **LEGITIMATE** or **PHISHING**.

## Project files

- `saga_game.tscn` — active game scene
- `saga_game.gd` — game flow, levels, board logic, interface, audio, and progress saving
- `assets/tiles/` — five match symbols
- `assets/ui/` — case, lock, trophy, star, and button graphics
- `assets/ui/phishing_saga_logo.svg` — full vector wordmark for the game page or promotional material
- `icon.svg` — app icon with the shield, match gems, and magnifying glass mark
- `assets/audio/` — music and sound effects; see `MUSIC_CREDITS.txt` for music attribution
- `docs/PROJECT_DOCUMENTATION.md` — technical and user documentation
- `docs/PRD.md` — product goals, requirements, acceptance criteria, and evaluation plan
- `docs/MVP_BLUEPRINT.md` — complete MVP scope, current gameplay rules, requirements, and validation checklist
- `docs/GAME_DESIGN.md` — game loop, rules, specials, case progression, and UX direction
- `docs/ARCHITECTURE.md` — runtime structure, board pipeline, state, audio, and persistence
- `docs/REPORT_TEMPLATE.md` — editable report draft and evaluation checklist

Player progress and audio preferences are saved locally by Godot under `user://progress.cfg`.

## Credits and licenses

- Background music “Cozy Puzzle In-Game 1” by MintoDog, CC0. See `assets/audio/MUSIC_CREDITS.txt`.
- Before submitting or redistributing, add attribution or license details for any other art or audio assets whose source is external.

## Build

Use **Project > Export** in Godot to create a desktop build. Keep exported binaries out of the source repository; attach a build to a GitHub Release if your teacher needs to download and play it.
