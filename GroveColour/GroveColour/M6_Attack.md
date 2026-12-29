# Capsule Survivors · M6 attack feel test

**Decision to make** — Can the player tell who fired and who got hit while dodging through a crowd?

Watch Stone_Shard_Study.mp4 at normal speed first. This is a staged animation study. It uses the same temporary stone sound, illustrative 12 damage, target flash and hit times for each pair of attacks.

| Start | Variation | What to watch |
| --- | --- | --- |
| 0.0 s | A · Direct hit | The target flashes and the number appears. |
| 2.4 s | B · Impact and recoil | A short burst, stone chips and a flinch make the hit visible. |
| 4.8 s | C · Stone shard | The Vessel snaps its floating arm forward. A turquoise streak connects it to the target. |
| 7.2 s | C · Quarter speed | Inspect the arm, contact and recovery. |

## Test B first

Keep the same AutoAttack target selection, damage, cadence and range. On the damage tick, let the enemy's upper body flinch, throw a few chips and play the existing hit sound once. Keep movement and collisions unchanged. Make the burst brief enough to see the next enemy attack. Reserve the Vessel's Hit reaction for incoming damage.

## Try C if the attacker is still hard to read

Use **Effects/StoneShard.tscn** as a visual prop. The tip points along local −Z. It has no movement, hit detection or damage. The clip demonstrates the motion and timing. The new arm motion and effects have not been connected to the game.

| Relative to damage | Visual timing in the study |
| --- | --- |
| −150 to −50 ms | Draw the floating arm back if a valid target is already available. |
| −50 to 0 ms | Snap the arm forward. The shard streak reaches the target at contact. |
| 0 ms | Apply the existing hit. Align sound, number, flash and impact at that instant. |
| +100 ms | The connecting trail has cleared. |
| +240 to +340 ms | The arm settles and the last chips disappear. |

If targeting happens only on the attack tick, skip anticipation and show a full streak that frame. Never hold damage for the visual. Avoid a windup without a target. Keep the player's running and jumping animation active. Use one arm motion per volley. With Sweep, emphasize the main target and keep secondary impacts small.

## Pick a winner in play

Compare B and C against one enemy, then in a level 20–30 crowd with Quick Strikes and Sweep. Try with sound muted once. Can a second player point to the target without relying on a damage number? Can they still spot an incoming fast enemy? Check that the same enemies lose the same HP at the same times.

Keep C if the connection is easier to read at full speed and the final wave stays legible. Otherwise keep B. A colliding projectile would introduce travel time, misses and a balance change. Treat that as a separate weapon decision.
