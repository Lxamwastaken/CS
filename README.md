<div align="center">

# Capsule Survivors

**A 3D survivors-like roguelike built in Godot 4.**
Move, auto-attack, collect XP, pick upgrades, survive.

![Godot 4](https://img.shields.io/badge/Godot-4.x-478CBF?logo=godotengine&logoColor=white)
![GDScript](https://img.shields.io/badge/language-GDScript-355570)
![Status](https://img.shields.io/badge/status-milestone%205-lightgrey)
![Type](https://img.shields.io/badge/type-learning%20project-blue)

[Roadmap](#roadmap) · [Design decisions](#design-decisions-and-tradeoffs) · [Run it](#run-it) · [Milestones](MILESTONES.md)

</div>

<p align="center">
<img width="1145" height="634" alt="Completetion" src="https://github.com/user-attachments/assets/506ce3d9-fdfe-48cc-8c99-839c0f4ced1f" />
</p>
[Download for Windows](https://github.com/Lxamwastaken/CS/releases) 


## About

You move around an arena, your character attacks on its own, and enemies keep spawning. Killing them drops XP. Each level-up pauses the game and offers three random upgrades.

This is a learning project, not a product. The goal is to build a small game from start to finish and get better at programming along the way. It is not meant to be sold.


## Roadmap

| Milestone | Goal | Status |
|---|---|---|
| M0 | Setup: Godot, repo, typing on | Done |
| M1 | Movement and camera | Done |
| M2 | Enemies and spawner | Done |
| M3 | Auto-attack and combat | Done |
| M4 | XP gems and level-up picks | Done |
| M5 | Win condition, boss, game over | Done |
| M6 | Polish and real art | Not started |

Full task lists are in [MILESTONES.md](MILESTONES.md).

## Planned features

- Player movement and a follow camera
- Enemies that spawn in waves and chase the player
- Auto-attack
- XP gems and a level-up screen with 3 random upgrades
- Upgrades stored as data, not hardcoded
- A timed run with a boss at the end

## Tech

| | |
|---|---|
| Engine | Godot 4 (standard build, not .NET) |
| Language | GDScript with static typing |
| Art | Placeholder shapes first, free low-poly packs later |

## Run it

1. Install Godot 4 from [godotengine.org](https://godotengine.org/download)
2. Clone this repo
3. Open Godot, click **Import**, and select `project.godot`
4. Press **F5**

**Controls** (may change as the game is built)

| Key | Action |
|---|---|
| WASD | Move |
| Space | Jump |
| (automatic) | Attack |

---

## Design decisions and tradeoffs

Each of these was a choice between real options. I wrote down what I gave up so I can check later whether it was worth it.

| Decision | Chose | Over | Main thing given up |
|---|---|---|---|
| Engine | Godot 4 | Unity, pygame-ce | Fewer tutorials for this genre, less low-level code |
| Language | GDScript | C# | Syntax that transfers to coursework |
| Typing | Static typing on | Untyped | A bit more typing, adapting untyped examples |
| Dimension | 3D | 2D | Speed and safety |
| Scope | Small survivors-like | Bigger game | Content and variety |
| Art | Placeholder shapes first | Real art early | Early builds look rough |
| Upgrades | Data-driven | `if` chains | Extra setup at the start |
| Pace | Milestones in order, time cap | Jumping to fun parts | Freedom and speed |

> [!TIP]
> Open any decision below for the full reasoning.

<details>
<summary><b>Godot 4 instead of Unity or a code-only library</b></summary>

- **Why:** Godot is free, light, has good beginner docs, and its scene system makes small 3D projects easy to organize. No license or account to worry about.
- **Alternatives:** Unity (C#, bigger asset store, more survivors-like tutorials), or pygame-ce (plain Python, no engine).
- **What I gave up:** Unity has more tutorials for this exact genre. pygame-ce would have meant writing everything myself, which is better practice for plain Python. Godot's editor does a lot for me, so I'll learn less low-level game code.

</details>

<details>
<summary><b>GDScript instead of C#</b></summary>

- **Why:** GDScript is what the Godot docs and tutorials use, so I spend less time on setup and more on the game. It is close to Python, so the syntax is easy to read.
- **Alternative:** C# in Godot, which is very close to Java.
- **What I gave up:** GDScript only works in Godot, so the syntax doesn't transfer to my coursework. The concepts do (classes, state, data structures, the game loop). I can try C# on a later project.

</details>

<details>
<summary><b>Static typing on</b></summary>

- **Why:** Typed variables (`var speed: float = 5.0`) catch mistakes early and feel closer to Java habits.
- **What I gave up:** It's a bit more typing, and some Godot examples online are untyped, so I have to adapt them.

</details>

<details>
<summary><b>3D instead of 2D</b></summary>

- **Why:** I'd enjoy it more, and finishing a project depends on staying motivated.
- **Alternative:** A 2D top-down version would be faster to build and has fewer ways to stall (no camera work, no 3D math, simpler assets).
- **What I gave up:** Speed and safety. 3D adds cameras, vector math, and asset pipelines, and a survivors-like needs lots of enemies on screen at once.
- **Safety net:** If the core loop isn't playable after about 4 weekends, I switch to 2D.

</details>

<details>
<summary><b>Survivors-like genre, with a small scope</b></summary>

- **Why:** The core loop is simple to describe (move, auto-attack, collect XP, pick upgrades) and each piece is a clear task I can finish.
- **What I gave up:** The genre looks simple but depends on content and balance. I'm not trying to match Megabonk. One character, one arena, and a handful of upgrades is the target.

</details>

<details>
<summary><b>Placeholder shapes before real art</b></summary>

- **Why:** If the game isn't fun with capsules, art won't fix it. Art is also the easiest place to lose weeks.
- **What I gave up:** The early builds will look rough. Free low-poly packs (Kenney, Quaternius) come last, in M6.

</details>

<details>
<summary><b>Upgrades stored as data, not <code>if</code> chains</b></summary>

- **Why:** Defining each upgrade as a Resource or dictionary means adding a new one is a data change, not a code change. It also makes the level-up system easier to test.
- **Alternative:** Hardcode each upgrade in an `if` or `match` block. Faster for the first 3 upgrades.
- **What I gave up:** A bit more setup at the start. This is the part of the project I expect to teach me the most about structuring code.

</details>

<details>
<summary><b>Milestones in order, with a time cap</b></summary>

- **Why:** Finishing a small playable game beats starting a big one. Each milestone ends with a commit and something I can run.
- **What I gave up:** Freedom to jump to the fun parts early. Courses come first, so this gets a few hours a week at most.

</details>

<details>
<summary><b>Player walks through enemies, with a stop distance</b></summary>

- **Why:** When the player collided with enemies, a crowd could trap me, and that feels unfair in a game about surviving crowds. Enemies now stop in a ring around me instead of overlapping my body.
- **What I gave up:** Enemies can't block me or be used as walls. I also had to keep the stop distance small enough that the hurtbox still touches them.

</details>

## Performance notes

Tested on an RTX 3060, with the enemy count printed every 0.8 s and FPS read from `Engine.get_frames_per_second()`. FPS is capped at 180 by my display, so "180" means "at least 180".

| | 180 FPS until | ~60 FPS at | Collapse (under 15 FPS) |
|---|---|---|---|
| Before fixes | ~270 enemies | ~300 | ~315 |
| After fixes | ~380 enemies | ~440 | ~465 |

Runs vary by about 30 enemies, so treat these as ranges, not exact numbers.

**What I found:** the Godot profiler showed that almost all the frame time was in the enemy script (`Enemy._physics_process`, about 19.5 ms of a 20.5 ms frame at 349 enemies, roughly 0.056 ms per enemy). The physics engine itself was only 1.2 ms. So the cost is in each enemy's own `move_and_slide()` call, not in the collision solver.

**What didn't help:** turning off shadows, putting enemies on their own collision layer, and disabling the hurtbox check all made no difference. Putting player collision back on also didn't change the numbers, so collision between the player and enemies is not the cost.

**What I changed:** I made three changes at once (one `move_and_slide()` call per frame, enemies on their own

---

## Credits

Free low-poly assets will be listed here when they are added (planned: Kenney, Quaternius).

## License

MIT License

Copyright (c) 2026 Lxamwastaken

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
