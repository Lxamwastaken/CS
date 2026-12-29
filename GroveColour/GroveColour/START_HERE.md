# Capsule Survivors · Grove Colour

## Check one scene first

1. Copy the whole **GroveColour** folder next to your existing project.godot. Keep the old art folder in place. Existing instances still reference their old files.
2. Open **res://GroveColour/Gallery.tscn** and press **F6**. Look for red shoulders on Enemy, yellow wings on Fast, orange shields on Tank and a purple core on Boss. The gallery has its own camera and lights.
3. Run **Maps/SunwellCourt_Preview.tscn** or **Maps/SpillwayGardens_Preview.tscn** with F6 to see a lit map. **PixelCheck.tscn** shows Sunwell at half viewport resolution.
4. Leave the working player and its animation setup alone. Characters/Vessel_Preview.tscn is used by the gallery and map previews only.

## Swap one enemy

Start in a duplicate of the regular enemy scene. Use **Instantiate Child Scene** to add **Visuals/Enemy.tscn** under the same parent as the existing visual. Match its transform and temporarily hide the old visual. Keep the gameplay root, collision and damage nodes. Verify spawning, damage flashes and death in a run before changing the others.

| Enemy | Scene to add under its gameplay node |
| --- | --- |
| Regular | Visuals/Enemy.tscn |
| Fast | Visuals/Fast.tscn |
| Tank | Visuals/Tank.tscn |
| Boss | Visuals/Boss.tscn |

The visual root contains **Model/AnimationPlayer** with Idle, Advance, Strike and Hit. Idle starts automatically. The gameplay controller still chooses the other clips. If it already references a child by name, preserve that name when swapping. For a standalone mesh and rig, open the matching scene in **Characters**.

## Place the stage

Use **Maps/SunwellCourt.tscn** or **Maps/SpillwayGardens.tscn** under the gameplay world at the arena origin. The playable floor sits at Y = 0. The clean stages use your existing lights and camera. Hide the old floor visual if it overlaps. Keep your working walls and collision. The separate _Collision scenes are optional examples. The _Preview scenes have extra lights, a camera and test actors.

## If you still see white

- If F6 shows colour but the editor appears white, compare the 3D viewport in shaded mode with its debug display off. Select the new scene in the GroveColour folder.
- If the gallery works but the gameplay scene is white, check the new MeshInstance3D for a Material Override or a Surface Material Override. Check whether hit flash logic leaves a white material assigned. Test in the duplicate before changing the original.
- If the gallery itself is white in F6, open Characters/Enemy.tscn and select Enemy_Rig/Skeleton3D/Enemy_Mesh. Inspect the first mesh surface material. Its Albedo texture should have a coloured 192 × 188 atlas. Capture the Inspector and the first error in Output if that texture is empty.

## What changed

The 25 scenery models and four enemies use their own embedded colour textures with nearest filtering. The palettes and surface grain are baked together. No GLBs, extracted PNGs, new scripts or project settings are required. The texture bake can change the grain on large surfaces. The maps reference other scenes within this folder, so keep its layout intact.

The package was checked in Godot 4.8 headless. Both stages, previews, collision examples, four enemy visuals, gallery and pixel check loaded in a separate project. All 16 enemy clips resolved to their skeletons. The colour reference was rendered in Blender using geometry and texture data read back from the scenes. Your project's lighting will affect the result.
