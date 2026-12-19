# Capsule Survivors

A 3D survivors-like roguelike made in Godot 4. You move around an arena, your character attacks automatically, enemies keep spawning, and you pick upgrades as you level up.

This is a learning project. The goal is to build a small game from start to finish and get better at programming along the way. It is not meant to be sold.

**Status:** Milestone 0 (setup). See [MILESTONES.md](MILESTONES.md) for the full plan and progress.

## Tech

- Godot 4 (standard build, not .NET)
- GDScript with static typing

## How to run

1. Install Godot 4 from https://godotengine.org/download
2. Clone this repo
3. Open Godot, click Import, and select the `project.godot` file
4. Press F5 to run

## Controls

These may change as the game is built.

- WASD: move
- Space: jump
- Attacking is automatic

## Planned features

- Player movement and a follow camera
- Enemies that spawn in waves and chase the player
- Auto-attack
- XP gems and a level-up screen with 3 random upgrades
- Upgrades stored as data, not hardcoded
- A timed run with a boss at the end

## Design decisions and tradeoffs

Each of these was a choice between real options. I wrote down what I gave up so I can check later whether it was worth it.

### Godot 4 instead of Unity or a code-only library

- **Why:** Godot is free, light, has good beginner docs, and its scene system makes small 3D projects easy to organize. No license or account to worry about.
- **Alternatives:** Unity (C#, bigger asset store, more survivors-like tutorials), or pygame-ce (plain Python, no engine).
- **What I gave up:** Unity has more tutorials for this exact genre. pygame-ce would have meant writing everything myself, which is better practice for plain Python. Godot's editor does a lot for me, so I'll learn less low-level game code.

### GDScript instead of C#

- **Why:** GDScript is what the Godot docs and tutorials use, so I spend less time on setup and more on the game. It is close to Python, so the syntax is easy to read.
- **Alternative:** C# in Godot, which is very close to Java.
- **What I gave up:** GDScript only works in Godot, so the syntax doesn't transfer to my coursework. The concepts do (classes, state, data structures, the game loop). I can try C# on a later project.

### Static typing on

- **Why:** Typed variables (`var speed: float = 5.0`) catch mistakes early and feel closer to Java habits.
- **What I gave up:** It's a bit more typing and some Godot examples online are untyped, so I have to adapt them.

### 3D instead of 2D

- **Why:** I'd enjoy it more, and finishing a project depends on staying motivated.
- **Alternative:** A 2D top-down version would be faster to build and has fewer ways to stall (no camera work, no 3D math, simpler assets).
- **What I gave up:** Speed and safety. 3D adds cameras, vector math, and asset pipelines, and a survivors-like needs lots of enemies on screen at once.
- **Safety net:** If the core loop isn't playable after about 4 weekends, I switch to 2D.

### Survivors-like genre, with a small scope

- **Why:** The core loop is simple to describe (move, auto-attack, collect XP, pick upgrades) and each piece is a clear task I can finish.
- **What I gave up:** The genre looks simple but depends on content and balance. I'm not trying to match Megabonk. One character, one arena, and a handful of upgrades is the target.

### Placeholder shapes before real art

- **Why:** If the game isn't fun with capsules, art won't fix it. Art is also the easiest place to lose weeks.
- **What I gave up:** The early builds will look rough. Free low-poly packs (Kenney, Quaternius) come last, in M6.

### Upgrades stored as data, not `if` chains

- **Why:** Defining each upgrade as a Resource or dictionary means adding a new one is a data change, not a code change. It also makes the level-up system easier to test.
- **Alternative:** Hardcode each upgrade in an `if` or `match` block. Faster for the first 3 upgrades.
- **What I gave up:** A bit more setup at the start. This is the part of the project I expect to teach me the most about structuring code.

### Milestones in order, with a time cap

- **Why:** Finishing a small playable game beats starting a big one. Each milestone ends with a commit and something I can run.
- **What I gave up:** Freedom to jump to the fun parts early. Courses come first, so this gets a few hours a week at most.

## Credits

Free low-poly assets will be listed here when they are added (planned: Kenney, Quaternius).

## License

Not decided yet.
