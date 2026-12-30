# Pursuit

Use your existing CS project settings. If a fresh checkout is missing the root `project.godot`, you can recover its last tracked copy locally by running the following from the repository root. Skip this step if you already have a project file.

```sh
git restore --source=be07cb3a --worktree -- project.godot
```

Press **F5** and select **Begin run** to face Slipjaw, Tollman and Pallbearer alongside regular enemies. **Try again** starts a new mixed run. The first special spawn is Slipjaw, followed by Tollman and Pallbearer as slots open.

To test a particular opening, open one of these scenes under `Pursuit/` and press **F6**.

- `MixedWaves.tscn` puts the three attackers among the regular enemies from the start.
- `Playtest.tscn` introduces each move separately before regular waves begin.

The normal run and both test scenes share the spawner in `scenes/main.tscn`. Only the practice scene enables **Solo Opening**.

| Enemy | Dodge | Damage |
| --- | --- | ---: |
| Slipjaw | Leave the locked landing circle before the paving breaks at 0.77 s. | 25 HP |
| Tollman | Jump the teal crest as it reaches your feet. It travels 12.7 m in 1.12 s. | 5 HP |
| Pallbearer | Move into the 1.46 m center gap or step outside both lanes before 0.94 s. | 25 HP |

Only a damaging hit creates sparks on the Thief. The fragments have no hitboxes. Killing the attacker cancels an active strike. Only one special attack can wind up at a time.

To check the menu and restart paths, combat mechanics and effect geometry, run the following from the project root after importing the game.

```sh
godot --headless --fixed-fps 60 --script res://Pursuit/tests/verify.gd
```
