# Game Design Document

## Phishing Saga

## 1. High concept

An educational match-three puzzle game in which each board is paired with a fictional email or SMS investigation. Players earn clues by meeting puzzle goals, then use those clues to make a phishing verdict.

**Tagline:** Match clues. Stop the threat.

## 2. Design pillars

1. **Learn from evidence.** The final answer should be based on visible message details, not luck or a hidden score.
2. **Keep the puzzle readable.** Score, moves, objective, and clue progress stay visible during play.
3. **Reward planning.** Special tiles, cascades, and objectives let players make meaningful board decisions.
4. **Keep the tone approachable.** Bright campus art and friendly feedback make cybersecurity practice inviting without making threats seem harmless.

## 3. Audience and platform

- **Audience:** Students and beginner cybersecurity learners.
- **Mode:** Single-player.
- **Platform:** Desktop through Godot 4.7.2; mouse click and drag are supported.
- **Session shape:** One short investigation per level; nine cases form the current progression path.
- **Interface language:** English.

## 4. Core loop

```mermaid
flowchart TD
    A[Choose an unlocked case] --> B[Read the message briefing]
    B --> C[Match symbols on the board]
    C --> D[Score and reveal clues]
    D --> E{Score and extra goal complete?}
    E -- No --> C
    E -- Yes --> F[Review the evidence]
    F --> G[Choose phishing or legitimate]
    G --> H[See feedback and key signs]
    H --> I[Replay or continue]
```

## 5. Board and tile rules

- The board is **7 × 7**. Level layouts can mark cells as fixed blockers.
- Players swap two orthogonally adjacent playable tiles by clicking two cells or dragging between them.
- A swap must make a match or activate a special-tile effect. Otherwise, the swap returns to its original state and costs no move.
- Three or more identical symbols in a row or column clear.
- Cleared tiles score points, empty spaces refill from above, and new matches resolve as cascades.
- A board with no legal moves is shuffled automatically.

### Tile vocabulary

| Tile | Theme | Level objective use |
|---|---|---|
| MAIL | Email/message evidence | Collect objective in Level 8 |
| LOCK | Account security | Collect objective in Level 4 |
| LINK | Web links and domains | Collect objective in Level 7 |
| SMS | Text messaging | Collect objective in Level 2 |
| SAFE | Safe behavior and protection | Collect objective in Level 5 |

## 6. Special tiles and combinations

| Creation or action | Effect |
|---|---|
| Match 4 horizontally | Creates a special tile that clears its row when activated. |
| Match 4 vertically | Creates a special tile that clears its column when activated. |
| Match 5 in a row or column | Creates a Firewall tile. Swapping it with a normal tile clears every playable tile of the other tile's symbol, plus the Firewall tile. |
| Swap two line-clear tiles | Activates both effects, clearing the associated row and column. |
| Swap a Firewall with a line-clear tile | Clears the line tile's symbol across the board and activates its row or column clear. |
| Swap two Firewall tiles | Clears all playable tiles. |

Special-tile combinations are presented with a `POWER COMBO!` callout and a stronger pulse. Blocked cells cannot be cleared or swapped.

## 7. Score, moves, and clue pacing

- Each cleared cell contributes **100 base points**; cascade depth multiplies the score for that resolution.
- A level has a fixed move allowance and a target score.
- Clues unlock at roughly one-third, two-thirds, and all of the score target. The HUD shows discovered clues and locked clue slots.
- Most levels also require a tile-collection or special-tile objective. The objective label includes a matching tile icon for collection tasks.
- The verdict button becomes available only when both the target score and any extra objective are complete.
- Players can keep making moves before submitting a verdict if moves remain.

## 8. Case resolution and progression

- Cases include a sender, subject, body, URL text, expected verdict, three clues, and an explanation of key signs.
- URLs are displayed as text and are not interactive.
- Correct classification awards three stars; incorrect classification awards one star and still permits progression. The result explains the intended answer and key signs, and the player can retry the case before continuing.
- The level map records the best star count and shows locked, unlocked, and completed cases. The first case is unlocked at a fresh start; submitting a verdict unlocks the next case.
- The highest unlocked level, best stars, and audio preferences are saved locally.

## 9. Current case sequence

| Level | Case | Message format | Score | Moves | Extra goal |
|---:|---|---|---:|---:|---|
| 1 | Fake Bank Alert | Email | 4,000 | 15 | Score only |
| 2 | Suspicious Parcel Text | SMS | 5,000 | 16 | Collect 8 SMS |
| 3 | Company Bonus Notice | Email | 6,000 | 17 | Create 1 special |
| 4 | Fake System Administrator | Email | 7,000 | 18 | Collect 8 LOCK |
| 5 | Campus Scholarship Notice | SMS | 8,000 | 19 | Collect 9 SAFE |
| 6 | Fake Cloud File Share | Email | 9,000 | 20 | Create 1 special |
| 7 | Library Loan Reminder | Email | 10,000 | 21 | Collect 10 LINK |
| 8 | Fake Campus Account Verification | SMS | 11,000 | 22 | Collect 10 MAIL |
| 9 | Final Challenge: Fake Refund | Email | 12,000 | 30 | Create 2 specials |

The boards use different fixed-blocker layouts, including split lanes, diamonds, crosses, and channels.

## 10. UX and presentation

- **Visual direction:** Bright cyber-campus environment; pink panels and buttons; pastel tile cards; icon-led board.
- **Brand mark:** A plum shield with three match gems and a teal magnifying glass; the shield/gem mark appears in the app icon and in-game header.
- **Hierarchy:** Case and level at the top; score and moves above the board; clue panel and verdict control alongside it.
- **Feedback:** Tile selection and move hints use borders and glow; matches use particles and score popups; cascades fall into cleared spaces; special tiles have distinctive markings.
- **Audio:** Optional looping background music with independent sound-effect toggle; match, swap, click, and completion sounds.
- **Onboarding:** The first case starts with a highlighted valid move and a short instruction.
- **Blocked state:** Fixed blockers are visually distinct and cannot receive input.

## 11. Case-writing guidelines

- Use fictional organizations, addresses, phone numbers, and reserved `.example` domains. Do not use active shorteners or real organization domains in displayed training links.
- Include enough context for both phishing and legitimate examples to be reasoned about.
- Prefer multiple corroborating clues; avoid teaching that unusual wording or a single domain feature is conclusive on its own.
- Keep clues short, observable, and tied to the message on screen.
- Do not make URLs clickable or encourage players to visit them.

## 12. Audio, assets, and attribution

- Music: “Cozy Puzzle In-Game 1” by MintoDog, CC0; attribution is recorded under `assets/audio/MUSIC_CREDITS.txt`.
- Maintain license/source notes for any additional third-party visual or audio assets.

## 13. Future design options (not implemented)

- Add a distinct area-clearing bomb for L/T matches.
- Add layered malware blockers that take more than one adjacent match to remove.
- Convert unused moves into a small end-of-level bonus, if scoring is rebalanced and playtested.
- Add score-based star thresholds while keeping the phishing verdict as the learning gate.

## 14. MVP playtest checklist

For a small first-time-player check, observe 3–5 players without coaching and record anonymously:

- Can they understand the board goal and start making valid matches?
- Can they see the case clues and explain one clue that supports their verdict?
- Which level first causes confusion, repeated failure, or a long pause?
- Do they understand that an incorrect verdict still allows progress but earns fewer stars?

Use the observations to tune score targets, move counts, and extra objectives. This is usability feedback, not a formal learning-outcome study.
