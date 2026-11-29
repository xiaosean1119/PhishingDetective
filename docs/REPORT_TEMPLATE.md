# Phishing Saga — Project Report

> Replace every item in square brackets with your own details. Follow your teacher's required format, word count, and citation style if they differ from this template. Do not claim a test result until you have performed and recorded that test.

## Cover page

- **Project title:** Phishing Saga: A Match-Three Game for Phishing Awareness
- **Student name / ID:** [Your name and ID]
- **Course / class:** [Course]
- **Teacher:** [Teacher]
- **Submission date:** [Date]

## Abstract

Phishing Saga is a 2D educational puzzle game developed with Godot. It combines match-three gameplay with email and SMS investigation cases. Players match symbols to score points and reveal clues about a message, then classify it as legitimate or phishing. The project aims to make basic phishing-awareness practice more interactive. This report describes the problem, objectives, design, implementation, evaluation, and possible future improvements.

## 1. Introduction

Phishing messages can imitate trusted organizations and use suspicious links, urgent language, or requests for sensitive information. Users need practice identifying these warning signs. This project explores a game-based way to review those signs through short, repeatable cases.

### Problem statement

[Describe the learning or awareness problem your project addresses and why it matters to your intended users.]

### Project objectives

1. Create a playable 2D match-three game in Godot.
2. Present email and SMS cases with clues about sender identity, links, urgency, and sensitive-data requests.
3. Give players clear feedback when they submit a verdict.
4. Save level progress and audio preferences locally.

### Scope

The current version contains nine cases, a match-three board, scoring, clues, level objectives, verdict feedback, stars, audio controls, and local progress saving. It is an educational prototype and does not connect to real email, SMS, or security services.

## 2. Requirements

### Functional requirements

- Display a map of cases and indicate unlocked progress.
- Show the message and learning objective before a level begins.
- Let players swap adjacent tiles and clear matches.
- Award points and reveal clues.
- Require the score target and applicable bonus objective before verdict submission.
- Provide legitimate/phishing answer choices and feedback.
- Unlock the next level after a submitted verdict.
- Save progress and audio preferences locally.

### Non-functional requirements

- Run as a 2D desktop game using Godot 4.
- Keep game text readable and controls understandable.
- Provide distinct tile colors and icons to support recognition.
- Include licenses/credits for third-party assets.

## 3. Design

### User flow

Case map → case briefing → match-three puzzle → clue review → verdict → result and next level.

### Gameplay design

The player matches MAIL, LOCK, LINK, SMS, and SAFE tiles. Each level has a score target and, except for the first level, an additional collection or special-tile objective. Three clues help the player evaluate the displayed email or SMS. A correct verdict earns three stars; an incorrect verdict earns one star and still unlocks progression. Training links use reserved `.example` domains and are shown as inert text.

### Interface and visual design

[Add screenshots of the case map, briefing screen, gameplay board, and verdict screen. Explain your color, icon, typography, and layout choices.]

## 4. Implementation

The project is implemented in GDScript with Godot scenes and reusable assets. The active scene is `saga_game.tscn`; the main game logic is in `saga_game.gd`. Level data and board layouts are stored in the game script. SVG files provide tile and interface icons. Audio assets are stored in `assets/audio/`.

Progress is saved with Godot's `ConfigFile` API to `user://progress.cfg`. The project does not require a network connection or user account.

## 5. Testing and evaluation

Fill this table only after performing the checks. Add your device, Godot version, and date.

| Test | Steps | Expected result | Actual result | Pass/fail |
|---|---|---|---|---|
| Launch | Start the project from Godot | Case map opens without errors | [Record] | [ ] |
| Valid match | Swap adjacent tiles to create a match | Tiles clear, points increase, and tiles fall | [Record] | [ ] |
| Invalid swap | Swap tiles that do not make a match | Board returns to its previous state | [Record] | [ ] |
| Clue progress | Make matches until a clue is revealed | A clue becomes readable | [Record] | [ ] |
| Extra objective | Complete a level's collect/special objective | Objective counter updates | [Record] | [ ] |
| Verdict gate | Reach score target but leave bonus objective incomplete | Verdict button stays disabled | [Record] | [ ] |
| Verdict feedback | Submit correct and incorrect answers | Correct gives 3 stars; incorrect gives 2 and unlocks next case | [Record] | [ ] |
| Save/load | Complete a level, close, and reopen the game | Unlocks and best stars remain saved | [Record] | [ ] |
| Audio controls | Toggle music and effects, then restart | Preferences are retained | [Record] | [ ] |

### User feedback

[Summarize feedback from classmates or other playtesters. Include the number of participants and how feedback was collected, if applicable.]

## 6. Discussion

### Achievements

[Explain which project objectives were achieved and give evidence from your testing.]

### Limitations

The current build uses a fixed set of nine cases and local-only progress. The educational content should be reviewed for accuracy, and gameplay balance should be checked with playtesting.

### Future improvements

Potential improvements include additional cases, a first-time tutorial, accessibility options, improved level balancing, and more user testing.

## 7. Conclusion

Phishing Saga combines a familiar match-three interaction with short cybersecurity cases. The project provides a prototype for practicing how to inspect message senders, links, urgency, and requests for sensitive information. The next step is to complete the test table, gather user feedback, and refine the game based on observed results.

## References and asset credits

- MintoDog, “Cozy Puzzle In-Game 1,” OpenGameArt, CC0. See `assets/audio/MUSIC_CREDITS.txt`.
- Kenney, Tiny Town asset pack, CC0. See `assets/kenney_tiny_city/License.txt`.
- [Add references for cybersecurity facts, any other external assets, and course materials. Use your teacher's required citation style.]

## Appendices

- [Screenshots]
- [Selected code excerpts or design diagrams]
- [Playtest questionnaire or feedback summary]
