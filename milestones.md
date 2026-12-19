# Milestones

Work top to bottom. Don't start a milestone until the one before it is committed and playable.

> [!WARNING]
> **Tripwire:** if M4 isn't playable after 4 weekends, switch to 2D.

**Time cap:** a few hours a week during the semester. Courses come first.

## Progress

| # | Milestone | Target | Status |
|---|---|---|---|
| [M0](#m0-setup) | Setup | 1 evening | Not started |
| [M1](#m1-movement-and-camera) | Movement and camera | Weekend 1 | Not started |
| [M2](#m2-enemies) | Enemies | Weekend 2 | Not started |
| [M3](#m3-combat) | Combat | Weekend 3 | Not started |
| [M4](#m4-xp-and-level-up) | XP and level-up | Weekend 4 | Not started |
| [M5](#m5-make-it-a-game) | Make it a game | After tripwire | Not started |
| [M6](#m6-polish-optional) | Polish (optional) | Later | Not started |

---

## M0: Setup

*Target: 1 evening*

- [ ] Install Godot 4 standard (not .NET)
- [ ] Create a Git repo and add a Godot `.gitignore`
- [ ] Turn on static typing warnings in project settings
- [ ] Commit an empty project

## M1: Movement and camera

*Target: weekend 1*

- [ ] Do "Your first 3D game" in the Godot docs, typed out (no copy-paste)
- [ ] Capsule moves on a flat plane with WASD
- [ ] Jump
- [ ] Camera follows the player
- [ ] Commit

## M2: Enemies

*Target: weekend 2*

- [ ] Enemy scene with a simple mesh
- [ ] Enemy chases the player (do this without the tutorial)
- [ ] Spawner places enemies on a ring around the player
- [ ] Spawn rate increases over time
- [ ] Player has health and takes damage on contact
- [ ] Death restarts the scene
- [ ] Commit

## M3: Combat

*Target: weekend 3*

- [ ] Enemies have health
- [ ] Auto-attack on a timer hits the nearest enemy
- [ ] Dead enemies are removed
- [ ] Cap the enemy count and test with 100+ on screen
- [ ] Fix any lag now, before adding more
- [ ] Commit

## M4: XP and level-up

*Target: weekend 4*

- [ ] Enemies drop XP gems
- [ ] Gems get pulled toward the player when in range
- [ ] XP bar and level counter (basic UI)
- [ ] Level-up pauses the game and shows 3 random picks
- [ ] Picks are defined as data (Resource or dictionary), not `if` chains
- [ ] First 5 picks: damage, attack speed, move speed, max HP, pickup range
- [ ] Commit

> [!IMPORTANT]
> **Tripwire check:** is this playable and fun with capsules? If not after 4 weekends, switch to 2D.

## M5: Make it a game

- [ ] Run timer and win condition (survive 10 minutes)
- [ ] Second weapon type
- [ ] Enemy variety (fast, tanky)
- [ ] One boss
- [ ] Game over screen with restart
- [ ] Commit

## M6: Polish (optional)

- [ ] Swap capsules for free low-poly assets (Kenney, Quaternius)
- [ ] Hit sounds and damage numbers
- [ ] Main menu
- [ ] Export a build
- [ ] Add screenshots to the README

---

## Rules

- No art, menus, or saving until the core loop is fun with capsules.
- Don't touch M6 items early.
- Commit at the end of every milestone.
