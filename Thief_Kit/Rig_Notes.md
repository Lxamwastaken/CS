# The Thief • Rig notes

The base mesh uses 5,192 triangles, 38 joints and a 192 × 192 embedded palette atlas. The rig includes six scarf joints. One unit equals one metre. The neutral character is about 1.8 m tall. All motion is in place. The CharacterBody3D controls translation, vertical travel and collision. Pivot controls the facing direction. The scarf is keyframed.

## Godot clips

| Name | Duration in seconds | Playback |
| --- | --- | --- |
| Idle | 2.400 | Loop |
| Walk | 1.000 | Loop, authored around 1.28 m/s |
| Run | 0.600 | Loop, authored around 4.8 m/s |
| RunBack | 0.667 | Loop with Use Strafes |
| Strafe_L, Strafe_R | 0.667 each | Loop with Use Strafes |
| Jump | 0.400 | Launch |
| Fall | 0.800 | Loop while descending |
| Land | 0.300 | Shortened on a moving landing |
| Dash | 0.367 | Full body |
| Cast | 0.400 | Empty hand, release at 0.133 s |
| Slash | 0.467 | Dagger or hook, release at 0.189 s |
| Heavy | 0.633 | Titan’s Grip, release at 0.348 s |
| Equip | 0.700 | Item pickup flourish |
| Awaken | 1.400 | Full body power-up |
| Hit | 0.300 | Flinch |
| Death | 1.330 | Collapse, final pose held |

At runtime the movement player advances before the upper-body layer. The controller reads velocity and floor contact from the nearest CharacterBody3D. A rising InvulnTimer triggers the hit reaction if present. Dash, awakening and death are available to connect to the matching game events. The model has to remain in the scene long enough for a death animation to be visible.

## Visual hooks

Call these on the Thief instance. The studio demonstrates real-time equipment switching. No save data, game stats or enemy state are stored here.

| Method | Effect |
| --- | --- |
| equip("AncientDagger") | Switch to the dagger and play an equip gesture |
| equip("AncientDagger", false) | Remove the dagger if held |
| equip("Sunstone", true, false) | Add an item without a gesture |
| hit() | Play a flinch if your game has no InvulnTimer |
| dash() | Play the dodge motion once |
| awaken() | Play the power-up |
| die() | Hold the collapse until reset |
| reset_visual() | Return to locomotion with the current equipment |
| fire(victims, count) | Receive the visual attack event from the supplied relay |
| apply_gear() | Refresh visibility after directly setting exported gear fields |

## Relic keys and mounts

| Key | BoneAttachment3D under Skeleton3D | Behaviour |
| --- | --- | --- |
| AncientDagger | Grip_R | Reverse grip, replaces other right-hand items |
| TempleHook | Grip_R | Fixed hook and chain, replaces other right-hand items |
| TitansGrip | Hand_R | Stone fist, replaces other right-hand items |
| Sunstone | Grip_L | Floats beside the left palm |
| TempleChains | Forearm_R, Forearm_L | Mirrored wraps, uses TempleChain.glb twice |
| DivineFeather | Back | Single stone wing |
| GodsEye | Chest | Hovering eye above the shoulder |
| BrokenCrown | Head | Replaces the halo |
| FracturedHalo | Halo | Replaces the crown |

Use **Skeleton3D/Grip_R** or **Skeleton3D/Grip_L** for new items. Place a held item's pivot inside the grip and start with identity transform. SocketMask and Belt are spare mounts. A shard mesh starts hidden and supplies the visual effect. Extra items are rigid attachments to the existing skeleton.

## Source files

- **Sources/Thief.blend** opens in Blender 4.3 with the rig selected. The texture atlases are packed. Choose an action in Dope Sheet → Action Editor and set the frame range to its duration at 30 fps. The initial timeline covers Idle. Turn on overlays to see bones. The prop meshes are hidden by default. Enable the eye and render icons in the Outliner for the desired props. The Godot driver adds bobbing and hand poses at runtime.
- **Sources/Thief.glb** contains the skinned body and all 17 animation clips. Loop names include a -loop suffix in glTF. The supplied Godot scene uses the shorter names above.
- **Sources/Items** contains the nine equipment models and DivineShard. All GLBs include their textures. The Godot scene is a packed snapshot. Changes to a source GLB do not automatically update it.
- **ThiefStudio** is a separate test project. Only the two scenes inside its Thief directory are needed in CS. Both contain readable embedded GDScript.

## Verification scope

The player and AutoAttack harness passed 94 checks in Godot 4.8 headless. The studio passed another 55 checks. The checks included animation lists, materials, attachment transforms, locomotion, upper-body casting, target deletion on a lethal hit and returning to movement. The Blender file reopened with 17 actions and 11 packed atlases. The gameplay project on your machine and Godot 4.7.2 have not been tested. Check foot height, camera angle, lighting, facing and any project-specific node paths in a copy of the player scene.
