# Capsule Survivors

A single-player 3D survival roguelike built in Godot 4 with GDScript. Race through overgrown gardens as a masked Thief. Your kunai and returning crescent attack automatically. You decide whether to slip through a closing gap, detour for a coffin or wake a shrine keeper with a crowd already on your heels.

**In development · M11 — Difficulty, discovery and survival**

[Run the project](#run-the-project) · [Controls](#controls) · [Roadmap](ROADMAP.md) · [Design](DESIGN.md) · [Test results](PROGRESS.md) · [Earlier milestones](MILESTONES.md)

This is a solo learning project. This page describes the development branch with Sunfall Vale as the main run. The default branch and [Windows releases](https://github.com/Lxamwastaken/CS/releases) may trail it.

## Run the project

1. Check out the development branch you want to play. Use the latest compatible branch in [the handoff](PROGRESS.md).
2. Install the standard [Godot editor](https://godotengine.org/download/). Development checks use Godot 4.8. The project declares Godot 4.7 and Forward+.
3. Import [project.godot](project.godot), let the assets finish importing and press **F5**.
4. Pick **Vessel** for the baseline or **Swift Vessel** for faster movement and higher jumps at the cost of health and damage. Clearing the frenzy unlocks **Lookout**, which trades throw frequency for range.

## Begin run

Choose Begin run to enter Sunfall Vale. The first coffin is free. Timed coffins cost 40 gold. Find the gate beyond the southern crown and press E to summon the boss.

### Internal comparisons

Launch with `godot -- --comparison-routes` to expose the following routes for testing.

| Title menu | What to try |
|---|---|
| **Spillway Gardens** | The original flat 60 × 60 m arena. Learn the basic combat loop. |
| **High Road** | A raised causeway and a faster opening. Slide downhill and jump at the gold stripe. |
| **Outer Gardens** | A 96 × 96 m course with terraces, shortcuts and three optional keeper encounters. |
| **Gold Crest** | Choose a ridge shortcut or a walking route. Spend gold at timed coffins and decide when to summon the boss at the south gate. The layout seed covers sites only. |
| **Open Gardens** | A flat 180 × 180 m arena with three shrines. Start here to test crowd pressure, then compare the same movement on Outer Gardens. |
| **Sunfall Vale** | A rolling meadow with a curved shoreline. Slide north toward the sun ring for the first coffin. The twin spires mark the west, the bell marks the east and the crown marks the south. |

## How a run develops

Collect jade for XP and choose charms as you level. Sweep adds one target per pick. Coffins offer relics that can change how your weapons and movement work together. Defeat a Tollman to earn a shockwave you can trigger yourself.

In Sunfall Vale and Gold Crest you summon the boss yourself and overtime pressure rises if you wait. Defeating the boss grants five picks and starts a 300-enemy frenzy. Clear the remaining enemies to win.

From victory you can leave, play again or choose **Stay for more** for a 60-second encore. Clear that wave to opt into numbered Endless rounds, one at a time. Internal comparison routes retain the Outer Gardens transfer where available. Results track the route, damage sources, discovered relics and lethal hit.

## Controls

| Input | Action |
|---|---|
| WASD / mouse | Move relative to the camera / look around |
| Shift while moving | Slide. Contact still hurts. |
| Space | Tap for a short hop or hold for height. Jump during a slide to carry speed. |
| E | Open a marked coffin, challenge a keeper or use the south boss gate |
| Q | Release the equipped Tollman wave when ready |
| Click, 1–3 or arrows and Enter | Select an upgrade |
| Esc | Pause or resume |

## What we're testing

The goal is a difficult opening that rewards learning, a build that eventually tears through packs, and late threats that still make you look up and move. **When did you first feel powerful, and what still forced you to dodge afterward?**

Across five paired 20-second trials per map, the evasive route took fewer hits than ordinary running (6 vs 11 on Outer Gardens, 1 vs 6 on Open Gardens). Every trial survived. Live waves, real animation timings and full progression still need comparison. Predictive swarms and new shrine discovery experiments are planned. Multiplayer is deferred.

See the [playtest sheet and evidence](PROGRESS.md). After importing, run these focused checks from the project root.

```sh
godot --headless --fixed-fps 60 --script res://tests/check_sunfall_vale.gd
godot --headless --fixed-fps 60 --script res://tests/check_open_gardens.gd
godot --headless --fixed-fps 60 --script res://tests/measure_escapes.gd -- --pair=11
godot --headless --fixed-fps 60 --script res://tests/check_endless.gd
```

<details>
<summary>Movement routes, shrine spoilers and earlier combat checks</summary>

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

On these original routes, the gold beam marks a stationary Pallbearer coffin. Opening it pauses combat with the arena still in view. Press **Space** or click to skip the opening and see the same three choices. Press **1**, **2** or **3** or click a panel to equip one relic. Play resumes immediately unless you have level-up choices waiting. Jade shrine chests still grant a charm and Twin jade.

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

Run `godot --headless --fixed-fps 60 --script res://tests/check_live_frenzy.gd` to fight the boss and full frenzy on the original court, High Road and Outer Gardens. The test starts at level 40 with four Tough Skin upgrades, Razor Feather, Orbiting Blades, Storm Pendant II and Chain Reaction II. It uses movement and menu inputs while normal attacks, damage and recovery stay active. It checks the five boss picks and a single win. Use `tests/check_crowd.gd` separately to force the 250-enemy cap.

The same test repeats the Outer Gardens frenzy with 100 damage, seven Quick Strikes, 18 Sweep picks, Razor Feather and Storm Pendant. It compares standing still with jumping on the landing warning.

For a desktop check, look for cyan lightning above the gold piercing trails. Overlapping Chain Reaction hits share nearby ground rings. Check that you can still spot a pursuer’s warning under the sparks and follow the orbiting blades as you turn.

### Optional High Road shrine detours

Look for floating jade on the ridge past the jump and on the west bank. Pass by freely or press **E** near a shrine before the boss arrives. A Crowned Tollman will answer. Jump as its expanding wave reaches you. The wave speeds up from levels 5 to 20 and damage rises from 15 to 25.

Defeat it, then follow the distance and direction under the clock. The chest appears behind a broken wall. Run through the seal to gain one level while keeping your existing XP. **Twin jade** also lets you hit two extra enemies per throw for 18 seconds of play. Sweep stays permanent.

Each shrine works once per run. Finish the first detour before waking the second. A second chest extends the timer without stacking more targets. Both chests are optional. The boss and frenzy still decide the run.

Run `godot --headless --fixed-fps 60 --script res://tests/check_shrines.gd` to check the challenge, rewards, expiry and retry.

</details>

<details>
<summary>Early design decisions and historical performance notes</summary>

## Early design decisions

These notes capture the original learning goals and tradeoffs. The current development plan lives in [ROADMAP.md](ROADMAP.md).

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
- **What I gave up:** The first playable builds used simple shapes while I worked on combat.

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

## Historical performance notes

These earlier RTX 3060 measurements predate M11. Reprofile the current build before changing crowd limits.

Tested on an RTX 3060, with the enemy count printed every 0.8 s and FPS read from `Engine.get_frames_per_second()`. FPS is capped at 180 by my display, so "180" means "at least 180".

| | 180 FPS until | ~60 FPS at | Collapse (under 15 FPS) |
|---|---|---|---|
| Before fixes | ~270 enemies | ~300 | ~315 |
| After fixes | ~380 enemies | ~440 | ~465 |

Runs vary by about 30 enemies, so treat these as ranges, not exact numbers.

**What I found:** the Godot profiler showed that almost all the frame time was in the enemy script (`Enemy._physics_process`, about 19.5 ms of a 20.5 ms frame at 349 enemies, roughly 0.056 ms per enemy). The physics engine itself was only 1.2 ms. So the cost is in each enemy's own `move_and_slide()` call, not in the collision solver.

**What didn't help:** turning off shadows, putting enemies on their own collision layer, and disabling the hurtbox check all made no difference. Putting player collision back on also didn't change the numbers, so collision between the player and enemies is not the cost.

</details>

## Credits

Asset credits are incomplete.

## License

All rights reserved.
