# Project Documentation — Phishing Saga

## 1. Project overview

Phishing Saga is a 2D match-three puzzle game with a cybersecurity learning theme. Each level presents an email or SMS case. The player clears matching tiles to earn points and reveal clues, then classifies the message as legitimate or phishing.

## 2. Learning goals

The game encourages players to:

- inspect sender addresses and domains;
- notice urgency, threats, payment requests, and requests for passwords or verification codes;
- check whether a link matches the organization it claims to represent;
- make a reasoned phishing or legitimate decision using the revealed evidence.

## 3. Game flow

1. The level map displays available cases and star ratings.
2. The player opens a case briefing and reads the message.
3. The player swaps adjacent tiles to make matches of three or more.
4. Matches award points, trigger falling tiles, and reveal up to three clues.
5. The player completes the score target and any extra level objective.
6. The player reviews the evidence and submits a verdict.
7. The game shows feedback and unlocks the next case. A correct answer earns three stars; an incorrect answer earns two stars and still allows progression.

## 4. Rules and objectives

The board uses five tile types: MAIL, LOCK, LINK, SMS, and SAFE. A match of three clears tiles. A four-match creates a row- or column-clear tile; a five-match creates a Firewall tile that clears every playable tile of the paired symbol when swapped. Swapping two special tiles activates a power combo. Cleared spaces refill by falling tiles; resulting matches can create cascades.

Every level has a score target. Most levels also have a second objective:

| Level | Case | Score target | Moves | Extra objective |
|---:|---|---:|---:|---|
| 1 | Fake Bank Alert | 4,000 | 15 | Score target only |
| 2 | Suspicious Parcel Text | 5,000 | 16 | Collect 8 SMS tiles |
| 3 | Company Bonus Notice | 6,000 | 17 | Create 1 special tile |
| 4 | Fake System Administrator | 7,000 | 18 | Collect 8 LOCK tiles |
| 5 | Campus Scholarship Notice | 8,000 | 19 | Collect 9 SAFE tiles |
| 6 | Fake Cloud File Share | 9,000 | 20 | Create 1 special tile |
| 7 | Library Loan Reminder | 10,000 | 21 | Collect 10 LINK tiles |
| 8 | Fake Campus Account Verification | 11,000 | 22 | Collect 10 MAIL tiles |
| 9 | Final Challenge: Fake Refund | 12,000 | 30 | Create 2 special tiles |

The verdict button remains disabled until the score target and extra objective are complete.

## 5. Controls

- **Mouse click:** click one tile, then an adjacent tile to swap them.
- **Mouse drag:** drag a tile toward an adjacent tile to swap them.
- **Case buttons:** select a case, start it, and choose a verdict.
- **Audio controls:** toggle background music and sound effects.

## 6. Main components

| File or folder | Responsibility |
|---|---|
| `project.godot` | Godot project settings and startup scene |
| `saga_game.tscn` | Root scene for the active game |
| `saga_game.gd` | Level data, board generation, matching, falling, scoring, clues, verdicts, interface, audio, and saving |
| `assets/tiles/` | SVG artwork for the five match symbols |
| `assets/ui/` | Interface icons and button artwork |
| `assets/audio/` | Music and sound effects |
| `assets/kenney_tiny_city/` | Kenney environment art and included license |

## 7. Progress and settings storage

The game uses Godot's `ConfigFile` API to store progress locally at `user://progress.cfg`. Saved data includes the highest unlocked level, best star rating per level, and music and sound-effect preferences. The save file is created on the player's device; it is not included in the project repository.

## 8. Installation and launch

1. Install Godot Engine 4.7 or a compatible later Godot 4 release.
2. Open Godot Project Manager and import the folder containing `project.godot`.
3. Press **F5** to launch the configured project, or select `saga_game.tscn` and press **F6** to run that scene directly.

## 9. Assets and attribution

- Music: “Cozy Puzzle In-Game 1” by MintoDog, CC0, used without modification. Full source is in `assets/audio/MUSIC_CREDITS.txt`.
- Kenney Tiny Town assets: CC0; the supplied license is `assets/kenney_tiny_city/License.txt`.
- Record the creator, source, and license of any additional external assets before final submission or redistribution.

## 10. Known limitations and future work

- The case content and level objectives are currently defined in the game script rather than an editable content database.
- The game currently saves progress locally on one device; it does not synchronize across devices.
- Before release, test every level for solvability, objective balance, window sizes, audio behavior, and save/load behavior on the target computer.
- Future improvements could include more cases, a tutorial, accessibility options, and structured playtesting with feedback collection.
