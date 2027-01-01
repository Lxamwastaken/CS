<div align="center">

# Capsule Survivors

**A 3D survivors-like roguelike built in Godot 4.**
Move, auto-attack, collect XP, pick upgrades, survive.

![Godot 4](https://img.shields.io/badge/Godot-4.x-478CBF?logo=godotengine&logoColor=white)
![GDScript](https://img.shields.io/badge/language-GDScript-355570)
![Status](https://img.shields.io/badge/status-milestone%206-green)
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
| M6 | Polish and real art | In progress |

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
4. Press **F5** and select **Begin run**. Use the mouse or the arrow keys and Enter.

Press **Esc** to pause or resume. Leaving a run from the pause menu asks for confirmation. To test the arena directly, open `scenes/main.tscn` and press **F6**.

### High Road movement playtest

Choose **High Road** on the title screen to try the raised causeway and faster opening. **Begin run** keeps the flat court. **Try again** keeps your choice.

1. Face straight ahead. Hold **W + Shift** down the arrows, then press and hold **Space** on the gold stripe. Aim for the turquoise edge across the gap.
2. Release Space in flight and press it again just before landing to carry your speed into the next jump.
3. If you fall short, jump up the broken face or turn out to either shoulder and run up the slope. The outer walls can also be jumped or skirted.

![High Road routes and level 1 jump paths measured in Godot](tests/High-Road.png)

Try both routes with a pack on your heels before level 20. If repeating the same lap still feels safest every time, the layout needs another pass.

After importing the project, run `godot --headless --fixed-fps 60 --script res://tests/check_high_road.gd` from the project root to check traversal, pursuit, pickups and retry.

The movement regressions measure timed hops, slide-jump bank speed, Swift Feet stacking, the 31 m/s horizontal cap and directional wall jumps. Run `godot --headless --fixed-fps 60 --script res://tests/check_momentum.gd` and `godot --headless --fixed-fps 60 --script res://tests/check_speed_compare.gd`.

### Outer Gardens playtest

Choose **Outer Gardens** to try a 96 × 96 m course around the High Road jump. **Begin run** and **High Road** still use the 60 × 60 m court.

1. Take the jump or go around it. Find the coffin under the gold beam on the north terrace and press **E**. Each run picks one of three spots in each of six regions. The north coffin uses the first slot early. The next timed coffin arrives at 2:30.
2. Follow the **jade fangs** west for the Crowned Slipjaw or the **gold bell** east for the Crowned Tollman. Match the paving to the arch across the water. Press **E** at the small shrine on the terrace to start the fight. If both pursuer slots are full, clear one first.
3. Keep moving while the waves continue. Beat the keeper and follow the jade chest cue south for a charm and 18 seconds of Twin jade. You can pass either shrine without starting a fight.
4. For a relic, look for the **three-point crown** above the sealed coffin on the south terrace, just east of the middle. Press **E** to challenge the Crowned Pallbearer. It starts at 320 HP and gives about 0.70 seconds of warning before each strike. Step between the two lanes, move off the marked circle, then jump as the wave reaches you. The sequence repeats while other enemies keep coming.

Keeper strength locks in when you press **E**. Health uses whichever is higher, the timer or your level. At level 20 the Tollman and Slipjaw have 1,620 HP each and the Pallbearer has 1,760 HP. Each hit costs 25 HP. Watch the keeper’s health and dodge cue below the clock.

After the Pallbearer falls, return to the gold beam at its shrine and press **E** to pick one of three relics. This extra coffin can be earned once per run and leaves timed coffins and visitor drops intact. Only one shrine fight can be active at a time. Start it before the eight-minute boss arrives.

From **2:00** in Outer Gardens, some Slipjaws can open with a 12 m pounce. They can leap from beyond your starting knife range. Step out of the orange circle or jump as it closes. These attacks become more frequent during the boss and frenzy.

Compare a lap around the terraces with a shortcut through the centre. Check whether the shrines are easy to spot in a crowd and whether the corners make it too easy to outrun enemies.

On all three maps, the gold beam marks a stationary Pallbearer coffin. Opening it pauses combat with the arena still in view. Press **Space** or click to skip the opening and see the same three choices. Press **1**, **2** or **3** or click a panel to equip one relic. Play resumes immediately unless you have level-up choices waiting. Jade shrine chests still grant a charm and Twin jade.

Run `godot --headless --fixed-fps 60 --script res://tests/check_outer_gardens.gd` to exercise the jump, chest, all three encounters and retry. Use `res://tests/check_chest_reveal.gd` for the layout and opening sequence.

### High Road pacing

| Starting values | Begin run | High Road |
|---|---:|---:|
| Seconds between throws | 0.48 | 0.40 |
| Opening spawn interval after the first arrival | 1.30 s | 1.05 s |
| First three XP costs | 5, 11, 14 | 3, 4, 5 |
| Total XP to reach level 20 | 662 | 273 |

On High Road, levels 2–4 always offer Sharper Hits or Sweep alongside the other choices. Each Sweep adds one target. The XP cost rises more steeply after levels 10 and 20 to leave room for combat in the late waves.

The eight-minute boss has 4,200 HP on High Road and Outer Gardens. **Begin run** keeps the original 600 HP. Track its health under the clock. Defeating it still grants five picks and starts the 300-enemy frenzy.

Run `godot --headless --fixed-fps 60 --script res://tests/check_pace.gd` to check both modes, the opening attacks and the boss reward.

### Live frenzy check

Run `godot --headless --fixed-fps 60 --script res://tests/check_live_frenzy.gd` to fight the boss and full frenzy on all three maps. The test starts at level 40 with four Tough Skin upgrades, Razor Feather, Orbiting Blades, Storm Pendant II and Chain Reaction II. It uses movement and menu inputs while normal attacks, damage and recovery stay active. It checks the five boss picks and a single win. Use `tests/check_crowd.gd` separately to force the 250-enemy cap.

The same test repeats the Outer Gardens frenzy with 100 damage, seven Quick Strikes, 18 Sweep picks, Razor Feather and Storm Pendant. It compares standing still with jumping on the landing warning.

For a desktop check, look for cyan lightning above the gold piercing trails. Overlapping Chain Reaction hits share nearby ground rings. Check that you can still spot a pursuer’s warning under the sparks and follow the orbiting blades as you turn.

### Optional High Road shrine detours

Look for floating jade on the ridge past the jump and on the west bank. Pass by freely or press **E** near a shrine before the boss arrives. A Crowned Tollman will answer. Jump as its expanding wave reaches you. The wave speeds up from levels 5 to 20 and damage rises from 15 to 25.

Defeat it, then follow the distance and direction under the clock. The chest appears behind a broken wall. Run through the seal to gain one level while keeping your existing XP. **Twin jade** also lets you hit two extra enemies per throw for 18 seconds of play. Sweep stays permanent.

Each shrine works once per run. Finish the first detour before waking the second. A second chest extends the timer without stacking more targets. Both chests are optional. The boss and frenzy still decide the run.

Run `godot --headless --fixed-fps 60 --script res://tests/check_shrines.gd` to check the challenge, rewards, expiry and retry.

### Controls

| Key | Action |
|---|---|
| WASD | Move relative to the camera |
| Mouse | Look around |
| E | Open a marked coffin or challenge a shrine keeper |
| Shift while moving | Slide. You can still take contact damage. |
| Space | Tap for a short hop or hold for a higher jump |
| Shift, then Space | Jump out of a slide and carry the speed |
| Click, 1–3, or arrows and Enter | Choose a charm |
| Esc | Pause or resume |
| Automatic | Throw kunai at the nearest enemies |

To keep moving through a crowd, jump early in the slide and steer in the air. Press Space just before landing to carry speed into the next jump.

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

all rights reserved

