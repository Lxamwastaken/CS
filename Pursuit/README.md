# Pursuit

Import the root `project.godot` in Godot 4.7 or later.

Press **F5** and select **Begin run** to face Slipjaw, Tollman and Pallbearer alongside regular enemies. **Try again** starts a new mixed run. The first special spawn is Slipjaw, followed by Tollman and Pallbearer as slots open.

To test a particular opening, open one of these scenes under `Pursuit/` and press **F6**.

- `MixedWaves.tscn` puts the three attackers among the regular enemies from the start.
- `Playtest.tscn` introduces each move separately before regular waves begin.

The normal run and both test scenes share the spawner in `scenes/main.tscn`. Only the practice scene enables **Solo Opening**.

After the three introductions, every fourth normal roll and every second tank roll can become a visitor. The spawner keeps the original enemy if two visitors are already alive or the minimum gap has not passed. Fast enemies keep their slots. The flat court and High Road keep the original boss and frenzy roster.

Outer Gardens reserves an existing wave slot for a long-range Slipjaw from 2:00, at most once every eight seconds or every two seconds during the boss and frenzy. It waits for an available visitor slot and no other Slipjaw. Its base HP is 80 before wave scaling. Only its first pounce reaches 12 m. The same 0.77 s warning, damage, jump clearance and cancellation on death apply.

To tune both maps, select **Spawner** in `scenes/main.tscn` and open **Mixed waves** in the Inspector. Lower either replacement interval for more visitors, or set it to zero to leave that enemy type alone. **Later Spacing** sets the minimum gap in seconds (1.5 by default).

| Enemy | Opening HP | Dodge | Damage |
| --- | ---: | --- | ---: |
| Slipjaw | 60 | Leave the locked landing circle before the paving breaks at 0.77 s. | 25 HP |
| Tollman | 120 | Jump the teal crest as it reaches your feet. It travels 12.7 m in 1.12 s. | 5 HP |
| Pallbearer | 80 | Move into the 1.46 m center gap or step outside both lanes before 0.94 s. | 25 HP |

Each enemy enters through a diamond in the paving. While the tiles are moving, the enemy occupies a spawn slot, cannot hurt the player and draws no kunai fire. Attack timings in the table start at the attack warning, after the entrance.

The three visitors use the higher of their opening HP and their normal scaled HP. On the flat court, in a one-on-one test against a stationary Thief with two Sharper Hits upgrades, each visitor still has 20 HP when its first attack connects. A player who keeps moving can still kill an enemy before it attacks.

High Road adds 10 HP to each opening minimum to account for the faster starting throws. The later health scaling and warning timings stay the same.

Only a damaging hit creates sparks on the Thief. The fragments have no hitboxes. Killing the attacker cancels an active strike. Only one special attack can wind up at a time.

The regression tests cover all seven entrances, combat, health scaling, frenzy, and both menu paths. After importing the game, run this command from the project root.

```sh
godot --headless --fixed-fps 60 --script res://Pursuit/tests/verify.gd
godot --headless --fixed-fps 60 --script res://tests/check_wave_mix.gd
```
