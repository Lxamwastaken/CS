# Thief damage feedback · Godot 4

## Install in the existing project

1. Extract the single **ThiefDamage** folder next to **project.godot**. After import, the FileSystem dock should show `res://ThiefDamage/DamageFeedback.tscn`. Preserve the capitalization and avoid a second nested folder.
2. Open `res://ui/hud.tscn` and select the **CanvasLayer** root. Click **Instantiate Child Scene** (chain icon) and select **DamageFeedback.tscn** once. It belongs beside **HealthBar** and **XpBar**. The eye icon starts off because the red tint is normally hidden.
3. Save and press **F5**. Keep the existing health display and signal connection in `hud.gd`. No script edits, extra signal connections, autoloads or changes to the Thief scene are needed.

**Try it first** · Let one enemy touch you and move away. The red fill and number should update immediately, leaving a pale strip where the lost HP was. Listen for one padded knock and look for a short shoulder dip. Check a blocked contact, Tough Skin, death and restart. The HUD should still work if you turn the sound down. Test again while moving and throwing a knife.

## What the scene does

- Reads the current HP from the first node in the **player** group. It watches `health_changed(current, maximum)`. A heal or repeated value stays quiet. It never applies damage or changes invulnerability.
- A 0.14 s upper-body pose runs on the Thief skeleton after the existing animation. It uses the spine, chest, neck, right clavicle and first scarf link. The camera, root, feet and collision shapes stay untouched.
- The Thief kit watches InvulnTimer to trigger a separate Hit animation. While the modifier is installed the add-on temporarily clears only that visual reference. It restores the reference when removed. The gameplay timer keeps running. If you added your own separate hit animation, use just one.
- A red tint fades from the edges over 0.15 s. The centre stays clear. A separate strip sits over the empty part of HealthBar, holds for 0.07 s, then drains by 0.35 s. HUD effects finish even if the end screen pauses play. A paused character can stop before the flinch finishes.
- The 0.20 s mono WAV is a generated leather impact, trimmed and faded for this project. It plays on the Master bus. The package includes it.

## Tuning

Select **DamageFeedback** in `hud.tscn` and make changes in the Inspector before running again.

| Setting | Default | Use |
| --- | --- | --- |
| Edge Strength | 0.34 | Try 0.18 for a softer edge or 0 to disable it. |
| Flinch Strength | 1.00 | Try 0.7 for a smaller dip. At 0 the add-on leaves the original animation alone. |
| Show Lost HP | On | Turns the pale damage strip on or off. |
| Sound Enabled | On | Mutes only the player hurt cue when disabled. |
| Sound Db | -4 | Reduce if the hurt cue overpowers the other sounds. |
| Bar Path | ../HealthBar | Reassign to your red ProgressBar if you renamed it. |

If you see only the HUD effects, check that the Thief is under the player and has Spine, Chest and Scarf1 bones. If the bar does not change at all, check the original HUD connection first. The bar must already display real HP.

The add-on preserves your current bar layout. For the extra margin from the screenshot review, open HealthBar.tscn and move the root 10 px right and 15 px up once. Keep its size and bottom-left anchor. If needed, select HealthText and try 21 under Theme Overrides → Font Sizes → Font Size.

**Remove** · Delete the DamageFeedback instance from the HUD, save, then remove the ThiefDamage folder. There are no persistent changes to the player, the bar or the movement scripts.

Checked in Godot 4.8 headless with the supplied Thief, the scarf health bar and a small test player using the public signal signature. Review the final effect in your local build.
