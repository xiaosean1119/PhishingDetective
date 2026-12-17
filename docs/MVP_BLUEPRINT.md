# Phishing Saga — MVP Blueprint

## Project summary

**Phishing Saga** is an offline, single-player educational match-three game built with Godot 4.7.2. Each puzzle is paired with a fictional email or SMS investigation. Players match symbols to reach a score target, complete an optional board objective, reveal message clues, then classify the case as phishing or legitimate.

The game teaches players to inspect evidence in a message. It is not a real-message scanner, a URL checker, or a phishing probability calculator. Training cases are fictional and displayed links are inert text using reserved `.example` domains.

| Field | MVP definition |
|---|---|
| Product | 2D educational match-three game |
| Engine | Godot 4.7.2 |
| Platform | Windows desktop source project and packaged build |
| Players | One player; beginner cybersecurity learners and student demonstrators |
| Session | One short case per level; nine levels in the current progression |
| Interface | English |
| Network | None required; all gameplay and saving are local |

## Learning objectives

1. Notice observable phishing signals in fictional email and SMS messages.
2. Use more than one clue when deciding whether a message is legitimate or phishing.
3. Explain a verdict by referring to the sender, link/domain, urgency, or request for sensitive information.
4. Practice the safe habit of verifying a message through a trusted channel instead of following a suspicious link.

## MVP boundaries

### Included

- Nine authored cases, mixing phishing and legitimate examples.
- A 7 × 7 match-three board with fixed-blocker layouts.
- Five normal tile kinds: MAIL, LOCK, LINK, SMS, and SAFE.
- Score targets, move limits, tile-collection and special-tile objectives.
- Three evidence clues per case, unlocked through score progress.
- Row-clear, column-clear, and Firewall special tiles, including special-to-special combos.
- A case map, case briefing, puzzle screen, verdict feedback, stars, progression, and local save.
- Independent music and sound-effect controls.
- Keyboard/mouse desktop interaction through the existing UI, including click and drag tile swaps.

### Excluded from this MVP

- UE5 implementation or 3D gameplay.
- A standalone quiz loop unrelated to the match-three board.
- A numeric phishing risk/probability score, machine learning, or generative AI.
- Adaptive question difficulty, ranks, achievements, leaderboards, accounts, cloud saves, telemetry, or online services.
- Opening, resolving, or scanning the URLs shown in cases.
- Mobile and console releases.

## Player journey

```mermaid
flowchart TD
    A[Open the case map] --> B[Choose any of the nine cases]
    B --> C[Read the fictional message briefing]
    C --> D[Swap adjacent tiles and complete board goals]
    D --> E[Earn score and reveal up to three clues]
    E --> F{Score and extra objective complete?}
    F -- No --> D
    F -- Yes --> G[Review the evidence]
    G --> H[Choose phishing or legitimate]
    H --> I[See answer, stars, and key signs]
    I --> J[Retry or continue to the next case]
```

## Functional requirements

| ID | Requirement | Acceptance criteria |
|---|---|---|
| MVP-01 | Case map | Show all nine cases, lock state, target score, and best stars. Start with Level 1 unlocked; completing a case unlocks the next one. |
| MVP-02 | Case briefing | Show message type, sender, subject, body, inert URL text, target score, move limit, and objective. |
| MVP-03 | Tile input | Swap orthogonally adjacent tiles by clicking or dragging. Invalid non-matching swaps revert and do not consume a move. |
| MVP-04 | Match resolution | Clear runs of three or more, award score, refill from above, and resolve cascades. Fixed blockers stay in place. |
| MVP-05 | Special tiles | Four-match creates a row/column clear; five-match creates a Firewall. Special-to-special swaps perform their documented combo effects. |
| MVP-06 | Board goals | Track score and any configured collection/special-tile objective. Keep verdict unavailable until all configured goals are met. |
| MVP-07 | Evidence | Reveal up to three case clues at one-third, two-thirds, and full score target. Keep discovered clues visible for the verdict. |
| MVP-08 | Verdict feedback | Accept PHISHING or LEGITIMATE, identify correctness, disclose the intended answer and key signs, and award stars. Correct answers earn three stars; incorrect answers earn one star and still allow progression. |
| MVP-09 | Progress | Unlock the next case after a submitted verdict and save the highest unlocked level and best stars locally. |
| MVP-10 | Audio | Let players toggle background music and sound effects independently and persist those preferences. |
| MVP-11 | No-move recovery | Shuffle playable tiles and tell the player when the board has no legal move. |

## Current level content and balance

Score targets increase by 1,000 points per level. The last level has 30 moves to support its higher target and two-special objective.

| Level | Case | Type | Target | Moves | Extra objective |
|---:|---|---|---:|---:|---|
| 1 | Fake Bank Alert | Email | 4,000 | 15 | Score only |
| 2 | Suspicious Parcel Text | SMS | 5,000 | 16 | Collect 8 SMS tiles |
| 3 | Company Bonus Notice | Email | 6,000 | 17 | Create 1 special tile |
| 4 | Fake System Administrator | Email | 7,000 | 18 | Collect 8 LOCK tiles |
| 5 | Campus Scholarship Notice | SMS | 8,000 | 19 | Collect 9 SAFE tiles |
| 6 | Fake Cloud File Share | Email | 9,000 | 20 | Create 1 special tile |
| 7 | Library Loan Reminder | Email | 10,000 | 21 | Collect 10 LINK tiles |
| 8 | Fake Campus Account Verification | SMS | 11,000 | 22 | Collect 10 MAIL tiles |
| 9 | Final Challenge: Fake Refund | Email | 12,000 | 30 | Create 2 special tiles |

The nine cases currently include six phishing and three legitimate examples. Case data, objectives, and board layouts are authored locally in `saga_game.gd`. All displayed training domains use `.example`; links do not open a browser.

## Game rules

### Board and scoring

- The board is 7 × 7. Some levels contain fixed blocked cells.
- Players swap two orthogonally adjacent playable tiles.
- A valid swap must make a match or activate a special effect. Invalid swaps are reverted without spending a move.
- Three or more identical tiles in a straight horizontal or vertical run clear. Each cleared tile contributes 100 base points; cascade depth increases the score multiplier.
- Tiles above cleared spaces fall down and new tiles refill the board. Refills are resolved for further cascades.
- If the board has no legal moves, playable tiles are shuffled.

### Special tiles

| Action | Effect |
|---|---|
| Match 4 horizontally | Create a row-clear tile. |
| Match 4 vertically | Create a column-clear tile. |
| Match 5 in a row or column | Create a Firewall tile that clears every playable tile matching the paired normal tile's symbol. |
| Swap two line-clear tiles | Clear their row and column. |
| Swap Firewall with a line-clear tile | Clear the line tile's symbol and activate its line effect. |
| Swap two Firewall tiles | Clear all playable cells. |

Fixed blockers cannot be swapped or cleared. Special combo activations should be visibly signaled to the player.

### Clues, verdicts, and stars

- Clue one unlocks at one-third of the score target, clue two at two-thirds, and clue three at the full target.
- The verdict is enabled once the score target and any extra objective are complete; players may continue playing while moves remain.
- A correct verdict awards three stars. An incorrect verdict awards one star, shows the correct answer and explanation, and still unlocks the next case. The player can retry before continuing.
- The map retains the best star rating for each case.

## Content and safety rules

- Use fictional organizations, message content, phone numbers, and reserved `.example` domains.
- Do not include live shorteners, real organization domains, malicious links, or clickable URLs in training cases.
- Give each case an explicit ground-truth verdict and clues that are visible and support that verdict.
- Legitimate cases should demonstrate safe behavior, not rely only on a familiar sender name.
- Avoid teaching that a single signal proves a message is malicious. Feedback should point to observable evidence and recommend verification through a trusted channel.
- Never request or collect a player's real password, verification code, email, or message content.

## Godot implementation outline

- `project.godot` configures the Godot 4 project, renderer, viewport behavior, and main scene.
- `saga_game.tscn` is the active root scene; `saga_game.gd` currently coordinates screens, level data, board logic, UI, audio, and persistence.
- Level/case dictionaries, board layouts, and objectives are local constants in `saga_game.gd` for the current MVP.
- Tile icons, UI art, audio, and licensed art are stored under `assets/` and loaded with `res://` paths.
- Local progression and audio preferences are stored with Godot `ConfigFile` at `user://progress.cfg`.
- No backend, account service, analytics, or external runtime API is part of the MVP.

The current controller script is intentionally centralized for the existing scope. Splitting content, board resolution, persistence, and UI into separate scripts/resources is a future maintainability task, not a prerequisite for completing this MVP.

## Non-functional requirements

- Import and run in Godot 4.7.2 on the target Windows desktop.
- Core play, content, audio, and save/load work offline.
- The UI remains usable at the intended desktop window size and scales with the configured Godot viewport stretch mode.
- Text and objectives are readable; color is not the only way to convey tile types or game state.
- Source assets include their licenses and attribution. Generated Godot cache and exported binaries stay out of the source repository.

## MVP validation and release checklist

- [ ] Import the project in Godot 4.7.2 and launch `saga_game.tscn` and the configured main scene.
- [ ] Play all nine levels and check targets, move limits, objectives, clue thresholds, verdict gating, progression, and save/load.
- [ ] Check ordinary matches, cascades, row/column clears, Firewall effects, and each special-to-special combo.
- [ ] Submit both correct and incorrect verdicts; verify the answer explanation, 3-star/1-star outcome, retry, and next-level controls.
- [ ] Check that every training URL is inert and uses a reserved `.example` domain.
- [ ] Review text readability, mouse interaction, audio controls, and intended desktop window sizes.
- [ ] Conduct an informal first-time-player check with 3–5 players. Record anonymously where players get stuck, whether they can explain a clue supporting their verdict, and which levels feel too easy or difficult. This is usability feedback, not a formal learning-outcome study.
- [ ] Package a Windows desktop build and verify it on a suitable target PC before presentation or distribution.

## Success measures

The MVP is functionally complete when a player can select an unlocked case, finish its puzzle goals, inspect clues, submit a verdict, understand the feedback, and continue with progress saved locally. The usability check should additionally reveal whether first-time players understand the loop without coaching. No learning improvement or participant outcome is claimed until a suitable study is separately designed and approved.

## Related project documents

- [Product Requirements Document](PRD.md)
- [Game Design Document](GAME_DESIGN.md)
- [Technical Architecture](ARCHITECTURE.md)
- [Implementation and player documentation](PROJECT_DOCUMENTATION.md)
- [Report template](REPORT_TEMPLATE.md)
