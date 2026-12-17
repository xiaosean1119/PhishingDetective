# Product Requirements Document

## Phishing Saga

| Field | Value |
|---|---|
| Status | Current implemented baseline |
| Product type | Educational desktop puzzle game |
| Engine | Godot 4.7.2 |
| Primary language | English in-game UI and case content |
| Current release scope | Nine self-contained email and SMS cases |

## 1. Product summary

Phishing Saga is a single-player match-three game that teaches players to inspect email and SMS messages for common phishing indicators. Players meet score and level objectives by matching symbols, reveal up to three clues, then classify the case as **PHISHING** or **LEGITIMATE**.

The puzzle supplies a light, repeatable activity around each case. The learning decision remains explicit: players must read evidence and submit a verdict to complete the case.

## 2. Problem and opportunity

People often encounter suspicious messages but may overlook lookalike domains, shortened links, urgency, payment requests, or requests for passwords and one-time codes. A short interactive case can give learners a low-risk way to notice those signals and practice a decision.

The game is not a real-time email filter and does not inspect a player's inbox, open links, or provide security guarantees.

## 3. Goals

- Help learners recognize common phishing signals in realistic but fictional email and SMS cases.
- Make the evidence for each verdict visible and explain the key signs after the answer.
- Keep the learning loop engaging with match-three play, objectives, cascades, and special tiles.
- Give players clear feedback about score, moves, clues, objective progress, and level completion.
- Run locally as a Godot desktop project without an account or network service.

## 4. Non-goals

- Scanning real email, SMS, attachments, or URLs.
- Opening or resolving links shown in case content.
- Multiplayer, online leaderboards, accounts, analytics, or cloud saves.
- Replacing security training, incident response, or professional advice.
- Mobile or console release in the current scope.

## 5. Users and context

### Primary users

- Students and beginner learners practicing basic message-safety habits.
- Teachers or project reviewers demonstrating phishing indicators with fictional cases.

### User needs

- Understand what to do without a long tutorial.
- See the current puzzle goal and clue progress at a glance.
- Understand why a message is suspicious or legitimate after answering.
- Replay cases and retain local completion progress.

## 6. Core user journey

1. Open the level map and select the first unlocked case.
2. Read the case briefing, including sender, subject, and message body.
3. Start the puzzle and swap adjacent tiles to make matches.
4. Earn score, complete the case-specific objective, and reveal clues.
5. Review the clues and enable the verdict once requirements are met.
6. Choose **PHISHING** or **LEGITIMATE**.
7. Read the correctness feedback and key signs; replay or continue to the next case.

## 7. Functional requirements

| ID | Requirement | Acceptance criteria |
|---|---|---|
| FR-01 | Case selection | The map shows all nine cases, lock state, target score, and saved star rating. The first case is unlocked at a fresh start; completing a case unlocks the next one. |
| FR-02 | Case briefing | A selected case shows its type, sender, subject, message, score target, and objective before play. |
| FR-03 | Match-three input | A player can swap horizontally or vertically adjacent playable tiles with clicks or a drag. Non-matching swaps are reverted and do not spend a move. |
| FR-04 | Match resolution | Matches of three or more clear, score, refill from above, and resolve resulting cascades. Blocked cells remain fixed. |
| FR-05 | Special tiles | Four-in-a-row matches create a row or column clear tile. Five-in-a-row matches create a Firewall tile. Swapping two special tiles activates a power combo. |
| FR-06 | Objectives | Each case has a score target and, where configured, a collect-tile or create-special objective. The verdict stays disabled until all requirements are complete. |
| FR-07 | Clues | Up to three case clues unlock as score reaches one-third, two-thirds, and the full score target. Discovered clues remain visible for the verdict. |
| FR-08 | Verdict and learning feedback | The player classifies the case. The game reports correctness and displays key signs. Correct verdicts award three stars; incorrect verdicts award one star, explain the intended answer, and still allow progression. |
| FR-09 | Progress persistence | Highest unlocked level, best stars per level, and audio preferences persist locally across launches. |
| FR-10 | Audio controls | The player can toggle background music and sound effects independently. |
| FR-11 | No-move recovery | If no valid moves remain, the playable tiles are shuffled and the player is informed. |

## 8. Content and learning requirements

- Each case must have a clear expected verdict and evidence that supports it.
- Case evidence should cover sender identity, link/domain, urgency, and requests for sensitive information where applicable.
- Legitimate examples must model safe behavior rather than relying only on a familiar-looking sender.
- All messages, organizations, phone numbers, and domains are fictional examples for the game. Use reserved `.example` domains so displayed training links cannot lead to real sites.
- Links are displayed as text only; the game must not navigate to them.
- Feedback should explain observable indicators and avoid implying that one signal alone proves a message is malicious.

## 9. Non-functional requirements

- The project opens in Godot 4.7.2 and uses the Godot 4 project format.
- Core play, case content, audio, and progress operate locally without a backend.
- The UI scales with the game viewport using Godot canvas-item stretch settings.
- Match and verdict controls remain understandable at the project's intended desktop window size.
- Exported binaries and generated Godot cache files are not required in the source repository.
- External assets must retain their source and license attribution in the repository.

## 10. Current level specification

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

## 11. Success measures and evaluation plan

No learner study or outcome data is currently claimed. A future evaluation should record, with informed consent and without collecting message or identity data:

- whether a first-time player can start a case and submit a verdict without assistance;
- completion and abandonment by case;
- verdict accuracy before and after reviewing the clues;
- whether players can explain the sender, link, urgency, and sensitive-data indicators;
- feedback on readability, difficulty, and time to complete.

## 12. Risks and mitigations

| Risk | Mitigation |
|---|---|
| Players focus on matching and ignore the learning task. | Gate the verdict on puzzle goals, show clues beside the board, and provide evidence-based post-answer feedback. |
| Players treat the game as a real detector. | State that cases are fictional and the game does not inspect real messages or validate links. |
| Difficulty obscures the lesson. | Keep score, moves, clues, and extra objectives visible; playtest each case and tune targets. |
| A displayed URL is opened accidentally. | Render URLs as inert text and do not attach navigation handlers. |

## 13. Release and acceptance checklist

- [ ] Import the project in Godot 4.7.2 and open `saga_game.tscn`.
- [ ] Play all nine cases and verify objectives, clue thresholds, and verdict gating.
- [ ] Verify row, column, Firewall, and special-to-special effects.
- [ ] Verify correct and incorrect verdict feedback and progression.
- [ ] Verify local save/load and independent audio toggles.
- [ ] Test intended desktop window sizes and review text legibility.
- [ ] Confirm each external asset's attribution and license is present.
- [ ] Run a first-time-player usability check with 3–5 people; note where they get stuck, whether they can explain a clue behind their verdict, and which levels feel too easy or difficult. Keep notes anonymous and do not collect real messages or credentials.
