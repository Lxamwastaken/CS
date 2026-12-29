# Capsule Survivors • The Thief

Start empty-handed. The limestone mask, red scarf and two wrapped hands belong to the character. Everything else can change with the build.

## Try it before changing your game

1. Extract the ZIP. In Godot Project Manager, import **ThiefStudio/project.godot** as a separate project and press **F5**.
2. Click **Run + attack** at the lower left. The Thief will run and flick a shard. Select **Ancient Dagger** for a slash or **Titan’s Grip** for a heavy punch. Select the same relic again to remove it.
3. Drag on the character to orbit. Scroll to zoom. Use Space to pause. Try the turntable and inspect the rear view.
4. The 17 other buttons audition individual clips. One-shots repeat for review. Use **Run + attack** to see the layered gameplay motion and automatic hand choices.

The viewer uses a practice target and a neutral pedestal. The Sunwell Court pictures are Blender renders made with the earlier map. The map is separate.

## Add the character to CS

1. Save a copy of your player scene for testing. Copy **only the ThiefStudio/Thief folder** into the game’s FileSystem. It contains the character and a small attack relay. Leave the studio project and source files outside your game.
2. In the test scene, select **Player → Pivot** and choose **Instantiate Child Scene**. Select **Thief.tscn**. Keep the node name **Thief**. Remove the old visual instance from the test scene. Keep the existing player body, Pivot, collision, camera, movement, hurtbox, timers and attack script.
3. The soles are at local Y = 0. Line them up with the bottom of your collision capsule. If the pivot is at the centre of a 2 m capsule, try local Y = −1. If it is at the floor, use 0. Forward is local −Z. If necessary, rotate just the visual 180 degrees around Y.
4. Under **Player → AutoAttack**, replace the old VesselAttack child with **Thief/VesselAttack.tscn**. Keep its name **VesselAttack**. The relay points to **../../Pivot/Thief**. Adjust its Visual Path only if your hierarchy differs.
5. Open your AutoAttack script. If the following line already appears between calculating hit_count and the damage loop, leave it in place. If it is absent, insert it once, at the same indentation as the loop.

    ```gdscript
    $VesselAttack.call("fire", in_range, hit_count)
    ```

6. Run your player test. Check idle, run, jumping, landing, a lethal hit and attacking while running. Turn on **Use Strafes** only if the character keeps facing an aim direction while moving sideways. Adjust **Run Speed** to match the game’s usual metres per second.

The relay keeps the previous call name so an already connected attack script can stay as it is. It snapshots target positions before the damage loop. The fast shard is visual feedback. AutoAttack still owns targets, hit timing, damage and sound. Keep the existing damage call exactly once. Up to four targets get shards per attack. The relay checks whether an enemy is in range once during wind-up. On a last-second dodge out of range the hand can finish its gesture without a shard. Turn off Anticipation on the relay to skip this prediction.

## Equipment

Set the character’s **Relics** properties in the Inspector before pressing Play. For changes during a run, use the visual methods in **Rig_Notes.md** when your inventory awards or removes an item. These visuals do not grant stats, roll loot or add attacks. The dagger and hook still use the existing attack range. The hook has a short fixed chain.

The right hand accepts one item. The head accepts one item. The other choices stack. Titan’s Grip hides the chain on that wrist so it clears the gauntlet. The left chain stays visible.

For the first playtest, try the unarmed cast, then add the dagger, then the wing. Check the silhouette from behind at your real render resolution before adding more relics.

## Quick fixes

- **Only Idle plays** — Test under the moving CharacterBody3D with Follow Body enabled. The standalone character scene defaults to Idle. Use the studio to audition clips.
- **No attack** — Check relay name, Visual Path and that the call is before damage. An idle attack timer or zero targets produces no shard. The previous Vessel relay was made for different bones.
- **No colours** — Open the supplied Thief scene. The palette, skin, meshes and clips are embedded in it. Check for inherited material overrides and make sure your game has lighting.
- **Game has hardcoded references to the old rig** — Update those references in the test scene before replacing the live player. The new visual has an AnimationPlayer and a built-in controller. It does not expose the previous AnimationTree.
- **Playing the GLB by itself** — The GLB is the rigged art source. The Godot scene adds the controller, relics and attack effect.
