# Milestones

Work top to bottom. Don't start a milestone until the one before it is committed and playable.

> [!WARNING]
> **Tripwire:** if M4 isn't playable after 4 weekends, switch to 2D.

**Time cap:** a few hours a week during the semester. Courses come first.

## Progress

| # | Milestone | Target | Status |
|---|---|---|---|
| [M0](#m0-setup) | Setup | 1 evening | Done |
| [M1](#m1-movement-and-camera) | Movement and camera | Weekend 1 | Done |
| [M2](#m2-enemies) | Enemies | Weekend 2 | Done |
| [M3](#m3-combat) | Combat | Weekend 3 | Done |
| [M4](#m4-xp-and-level-up) | XP and level-up | Weekend 4 | Done |
| [M5](#m5-make-it-a-game) | Make it a game | After tripwire | In progress |
| [M6](#m6-polish-optional) | Polish (optional) | Later | In progress |
| [M7](#m7-high-road) | High Road | Playtest | In progress |

---

## M0: Setup

*Target: 1 evening*

- [x] Install Godot 4 standard (not .NET)
- [x] Create a Git repo and add a Godot `.gitignore`
- [x] Turn on static typing warnings in project settings
- [x] Commit an empty project

## M1: Movement and camera

*Target: weekend 1*

- [x] Do "Your first 3D game" in the Godot docs, typed out (no copy-paste)
- [x] Capsule moves on a flat plane with WASD
- [x] Jump
- [x] Camera follows the player
- [x] Commit

## M2: Enemies

*Target: weekend 2*

- [x] Enemy scene with a simple mesh
- [x] Enemy chases the player (do this without the tutorial)
- [x] Spawner places enemies on a ring around the player
- [x] Spawn rate increases over time
- [x] Player has health and takes damage on contact
- [x] Death restarts the scene
- [x] Commit

## M3: Combat

*Target: weekend 3*

- [x] Enemies have health
- [x] Auto-attack on a timer hits the nearest enemy
- [x] Dead enemies are removed
- [x] Cap the enemy count and test with 100+ on screen
- [x] Fix any lag now, before adding more
- [x] Commit

## M4: XP and level-up

*Target: weekend 4*

- [x] Enemies drop XP gems
- [x] Gems get pulled toward the player when in range
- [x] XP bar and level counter (basic UI)
- [x] Level-up pauses the game and shows 3 random picks
- [x] Picks are defined as data (Resource)
- [x] First 5 picks: damage, attack speed, move speed, max HP, pickup range
- [x] Commit

> [!IMPORTANT]
> **Tripwire check:** is this playable and fun with capsules? If not after 4 weekends, switch to 2D.

## M5: Make it a game

- [x] Run timer and win condition (survive 10 minutes)
- [ ] Second weapon type
- [x] Enemy variety (fast, tanky)
- [x] One boss
- [x] Game over screen with restart
- [x] Rebalance
- [x] Commit

## M6: Polish (optional)

- [ ] Swap capsules for free low-poly assets (Kenney, Quaternius)
- [x] Hit sounds and damage numbers
- [x] Main menu
- [ ] Export a build
- [ ] Add screenshots to the README

## M7 High Road

- [x] M7.1 Build a raised route with a slide-jump, a recovery lane and interrupted outer laps.
- [x] M7.2 Speed up early picks, throwing and arrivals while keeping the original flat run available.
- [x] M7.3 Add two optional shrines with a keeper fight and a chest beyond a broken wall.
- [ ] Playtest the first five minutes. Record the first pick, when the build starts working and which detours feel worthwhile.

---

## Rules

- No art, menus, or saving until the core loop is fun with capsules.
- Don't touch M6 items early.
- Commit at the end of every milestone.
