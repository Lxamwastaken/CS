# Development handoff

## Resume here

Play `m11/crescent-return-trial` above #84. Normal launches retain standard combat and pacing.

### Opt-in Crescent return

Play Sunfall with `godot -- --layout-seed=118 --crescent-return`. Equip the gold Crescent with E. After impact, strafe to pull the blade through a second foe. A successful outbound strike permits one different enemy on the visible return path to take one Crescent hit. Results credit Crescent Return separately. The flag is ignored with --vale-swarms. No return damage in Encore or Endless. The live recorder labels the trial.

Godot 4.8 headless runtime subset, 60 Hz. On #84 a temporary contact probe saw another foe within the 0.72 m blade radius on 3 of 75 returns. Reproduce the comparison with `godot --headless --fixed-fps 60 --script res://tests/measure_vale_opening.gd -- --layout-seed=118 --short --focus-crescent` and repeat with --crescent-return. In 90 seconds the trial added 20 return damage. Both reached level 8 with 90 HP, 5 hits, 40 gold and peak 44. In the temporary Crescent gate fixture below, the trial credited 436 return damage and ended at 30.00 s versus 30.58 s without it. Both died to contact. This is no evidence of improved survival.

check_crescent_return compares holding still with D across a line of guards. Test default, trial, and both flags together. A staged crossing added 8 damage to one other guard only in the trial. Lost locks and simulated round 11 added zero. An isolated no-contact scan of 500 distant guards took a median 95 microseconds over 120 calls with the distance filter. This excludes enemy simulation and rendering. Test whether a person can read and steer the return in crowds without losing track of dodges before considering wider use.

Passed the three return modes, Crescent, choices, accelerated Endless, Vale wave rules, two recorder runs and speed comparison (31 m/s cap). Windows preset PCK passed the trial crossing and reproduced the opening damage totals. Source import of the entire repository, native Windows export and rendered tests remain open.

### Crescent in motion

Godot 4.8 headless runtime subset at 60 Hz. check_crescent uses W/E on Vale and D past a pursuing guard on the flat map. At zero and five Swift Feet, the old last visible blade was 5.59 and 9.71 m from the player. The new gaps were 0.44 and 0.69 m. Strike offset fell from 1.42 and 1.38 m to 0.07 m each. Impact still occurred once on frame 21. Lost target, carry, reset, weapon choices, slide, momentum and speed comparison passed. Peak 31 m/s. Windows preset PCK passed Crescent and Sunfall with trial swarms. Inspect the return through a jump and a direction change in rendered crowds.

### Equal-budget gate probe

Temporary level 40 fixture based on check_live_frenzy's regular-jump Sunfall replay. Layout 118, RNG 42, both weapons active, Phantom Cloak I only, five Swift Feet and four Tough Skin. Kunai spent 10/6/10/4 on damage/speed/Sweep/reach, Crescent spent 24/6 on Edge/Tempo, mixed took half of each. Each used 30 offensive picks. All three died to contact. Only kunai reached the five boss picks and then died at 279 Frenzy spawns. Mixed and Crescent died before Frenzy at 18.23 and 30.58 seconds. Crescent focus credited 42 hits in 42 throws with 106 enemies left alive. This suggests limited crowd coverage. No Q, projectile relic synergy or organic progression tested. Keep swarm and Endless balance fixed. Compare actual pickup builds and judge visual readability before tuning.

### Relic choices

With Razor Feather II, Storm Pendant II already reaches four targets. Paid and free coffins skip Storm III in that case. Without the pair, Storm III remains useful. Preview and inventory now show effective pierce, lightning and landing radius. At exhaustion, keep the coffin closed. Check card readability with the paired relics at 720p and 1080p.

Godot 4.8 headless runtime subset. The expanded coffin price test reproduced a redundant offer, incorrect preview and a null draw with fewer than three candidates on #82. Passed after the fix along with relic builds, chest reveal, relics, weapon choices, keeper power, Vale waves and Endless. Windows preset PCK passed coffin prices, relic builds and Sunfall with --vale-swarms. Complete source import, native export and rendered play remain open.

### Route and build probes on #82

Temporary headless input probes on layout 118, seed 42, 60 Hz. Replacing W/D/S/A with W/S/W/S every 180 ticks in measure_vale_opening produced a contact death at 27.8 s in both modes, 13 hits and 12 peak. The trial starts at 30 s. The same first-slot policy chose Tough Skin, Long Arm twice and Magnet. The square survived 90 s. Test real turns and dodges before increasing pressure.

Gate fixture only. In check_live_frenzy's regular-jump Vale run, replace 0/5/10 of ten Sharper Hits picks with Moon Edge at level 40. Kunai focus cleared 300 with 19 HP after five boss picks. Mixed and Crescent focus died to contact before Frenzy at 35.77 and 40.90 s after gate setup. All kept ten Sweep, six Quick Strikes, four Long Arm and projectile relics. This favors kunai. Compare builds that also redirect speed picks to Moon Tempo and match neutral relics before tuning. No Q input or full-run progression measured.

### Local pressure

Use `godot --script res://tests/record_baseline.gd -- --layout-seed=118` and select Sunfall. Repeat with `--vale-swarms`. Compare ten-second BASELINE window rows across the first five minutes. Tap F9 only for a forced dodge. Window rows include the count alongside nearby enemies and how often they surrounded the player. Open and Outer Gardens retain twenty-second windows. Add `--observe` to the scripted opening replay below to use the same observer. Scripted replays never supply F9.

Godot 4.8 headless runtime subset at 60 Hz, layout 118, combat seed 42, 90 seconds, slot one, same WASD route as #81. Each mode returned nine windows of 100 samples. All window hits and arrivals matched PHASE and both runs retained the earlier totals. Standard → swarm peak 43 → 58, mean live enemies within 4.5 m 0.159 → 0.100, surrounded 0/900 each, hits 9 → 7, level 10 → 6, wall-frame p95 13.9 → 16.8 ms. check_baseline passed in both modes with a staged ring, open side, exclusions, F9 and window reset. No rendered or human observations. Compare more routes and actual picks before drawing conclusions about interception or changing spawn budgets.

### Sunfall pressure by phase

Godot 4.8 headless runtime subset. Run `godot --headless --fixed-fps 60 --script res://tests/measure_vale_opening.gd -- --layout-seed=118 --short` and repeat with `--vale-swarms`. Remove --short for five minutes. PHASE reports interval arrivals, mean and peak active population including spawning enemies, hits and frame p95 in microseconds. Level and gold are end values. OPEN end covers the entire run. Phase labels describe the intended schedule even when the burst guard limits spawns.

Same WASD square and slot-one policy, no Crescent. At 90 s standard → trial, arrivals 88 → 93, peak 43 → 58, hits 9 → 7, level 10 → 6, gold 50 → 25. Sequential wall-frame p95 15.5 → 22.2 ms in this pair, 13.9 → 16.5 before instrumentation. Timing varies. Both replays matched #80 gameplay totals. All 18 windows reconciled. check_vale_waves passed both modes.

Trial mean population rose from 30.29 in the first burst to 43.34 during recovery, then 53.60 to 56.63 in the second pair. Both recoveries added only five enemies. Do not infer relief or forced dodges from spawn rate. Check five minutes rendered with F9 and record actual builds before tuning. Keep the trial optional and Endless unchanged.

Separate flat-scene probe with automatic attacks disabled, both weapons equipped, four damage picks split 4/0, 2/2 and 0/4 between kunai and Crescent. Earthbreaker and Orbiting Blades each dealt 30, 20, 10. Rank-one Chain Reaction dealt 15, 10, 5. Razor Feather and Storm followed the same full and half kunai values respectively. Compare general relics against the Q rule separately from volley effects after the gate comparison.

### Tollman Wave

On #79 four Moon Edge picks brought Crescent to 28 with kunai at 10, yet Q still dealt 6. The same Q now deals 17. Removing Crescent restores 6. Bringing kunai to 30 gives 18 even with Crescent equipped. Use the highest equipped hit at cast time. The ratio, cooldown, radius, attack rates and spawn budgets stay fixed.

Godot 4.8 headless at 60 Hz on the runtime subset. check_keeper_power uses keyboard Q against a stationary enemy with both automatic attacks disabled. Cooldown rejection and damage credit passed. The Windows preset pack passed this check, weapon choices and Sunfall with --vale-swarms on seed 118. Source checks passed slide, momentum, speed comparison (31 m/s peak), Vale waves, visitor lifetime, relic builds and Crescent. Full checkout, native export and rendered play remain open.

Next compare matched builds through the gate. Measure landing, Chain Reaction and Orbiting Blades separately from kunai-triggered projectile effects before changing relic scaling. Record voluntary detours and forced dodges in both pacing modes.

### Independent weapon choices

After equipping Crescent, press 4 at level-up to spend the pick on Moon Edge (+5 damage) or Moon Tempo (10% shorter cooldown, floor 0.68 s). Offers alternate even when skipped, starting with Edge. At the floor only Edge appears in that slot. Mixing these into the three regular slots broke both scripted frenzy clears. A fourth option preserved all three rolls over 128 seeds and restored both 300-enemy clears with 20 and 19 HP.

Godot 4.8 headless runtime subset at 60 Hz. Run tests/measure_vale_opening.gd with -- --layout-seed=118 --short --standard and repeat replacing --standard with --focus-crescent. Same square route and 88 arrivals in 90 seconds. Slot one without pickup dealt 1980 kunai damage, took 9 hits and reached level 10. E then prioritizing slot four dealt 993 kunai and 970 Crescent damage, took 5 hits and reached level 8. One seed and different pick policies cannot establish balance. Compare mixed picks by hand before tuning. Packed runtime checks passed weapon choices, finish and Vale frenzy. Full source import, rendered checks and native export remain outstanding.

### Weapon direction from Liam

A starter should stay viable when focused. Acquire other weapons during a run and spend picks separately. Sharper Hits, Quick Strikes, Long Arm and Sweep affect kunai alone. Some relics still read kunai damage. Keep that coupling under review and avoid blanket nerfs.

On Sunfall the optional gold Crescent is nine metres downhill at (0, 17), before the first coffin. Approach and press E. Comparison maps keep their existing start. Godot 4.8 headless runtime subset, seed 118. check_crescent passed mapped W/E, passive proximity, three throws, carry and reset. Sunfall, stage transition, Endless and finish passed. Mixed-drop and gate fixtures explicitly equip both weapons. Earlier opening baselines used both weapons from spawn. Remeasure with the loadout recorded.

### Decision replay

Run `godot --script res://tests/record_baseline.gd -- --layout-seed=118`, choose Sunfall Vale and repeat with `--vale-swarms` appended. Tap F6 when committing to a detour, F7 after resuming from a pick that changed your plan, F9 when forced to dodge. Each pick logs automatically. Marker gaps include the opening and current tail in game time, and stay null until a marker exists. Compare marker rows with picks, position, gold and damage per source. A missing marker is not evidence of inactivity.

Godot 4.8 headless runtime subset, fixed 60 FPS. check_baseline passed both modes including pause, first markers and resets. Verified 14 JSON rows per mode. measure_vale_opening with --short, layout 118 and combat seed 42, same WASD square and first-slot policy. Standard → trial at 90 seconds, arrivals 88 → 96, peak 34 → 54, hits 5 → 4, level 8 → 7, gold 39 → 32. No detours or player intent measured. Exclude timings from concurrent runs. Keep the trial optional.

### Interface and playtest handoff

#75 adds original Vale Cut pixel type, a shared theme, stepped reward tiles, square focus borders and a pixel aqueduct. Godot 4.8, production runtime subset, Windows Desktop PCK with external scripts, fixed 60 FPS, seed 118. Passed check_vale_ui, coffin_prices, shrines, boss_gate, difficulty, sunfall_vale, finish and chest_reveal. The layout test checks title, help, pause, retry focus and seven upgrade types in the results at 1920×1080. No rendered capture or Windows executable check. Inspect legibility while moving and the feel of the title and results. Compare an ordinary run on 118 with the swarm trial. Distinguish a boring stretch with nothing to pursue from one where enemies never threaten the route.

### Latest playtest

Liam cleared seed 118 in 7:15 at level 42 and found the run boring. Kunai accounted for 147,073 of 175,580 damage, Crescent 1,618 and Tollman Wave 16. One run cannot establish the cause. Test whether visible opportunities change routes and whether the player has a reason to use Q. Preserve earned power.

#74 adds a shared in-range action prompt for coffins, shops, keeper challenges, jade rewards and the south gate. E now claims a jade reward. XP stays automatic. Godot 4.8 headless on production runtime files, seed 42. Coffin prices, shrine choices, gate and Sunfall passed. Outer Gardens still fails the existing south-shrine hit assertion. Check action visibility while sprinting in a pack.

### Regression handoff

Across the stack 37 of 40 root tests/check_*.gd passed including targeted reruns. This is a production runtime subset, not a clean full-checkout pass at the tip. The recorder ran from source. Other checks ran against Windows Desktop packs with external scripts in Godot 4.8 headless at fixed 60 FPS and layout seed 42. Use fresh logs to catch errors even on exit 0.

#73 isolates the automatic Crescent in two focused fixtures. A 200 HP target previously had 182 HP after one 10 damage throw. The extra 8 came from Crescent. It also killed the attacker before ten contacts. Relics, recovery and repeated Crescent passed in source and PCK. Normal gameplay still has both weapons.

Godot 4.8 headless runtime subset, 60 Hz, layout 42, 550 s timeout. #67 and #75 produced identical check_live_frenzy output with seven failed assertions. Both also missed the expected one south-shrine hit and lost Tollman before impact at 20 damage. Instrumented rerun showed contact deaths on High Road (285 spawned), Outer (300) and Gold Crest (174 reactive, 276 regular jumps). Keep failures open. No balance changes.

Run `godot --headless --fixed-fps 60 --script res://tests/check_live_frenzy.gd -- --vale-only --layout-seed=118` for the primary map. The level 40 scripted build uses real inputs, six relic ranks and both weapons, with artificial setup at the gate. Both cleared 300 arrivals and all five picks, one win each. Reactive jumps finished in 19.35 s of frenzy with 20 HP and 88 peak enemies. Regular jumps finished in 18 s with 19 HP and 89 peak. This does not measure the human opening.

### Windows pack check

Two standalone preview scenes referenced missing Vessel_Rigged.glb paths. Godot 4.8 returned success even with loading errors. Keep both scenes in source and exclude them from Windows export. The Sunfall smoke test now waits for footstep playback to release after scene teardown.

Run `godot --headless --export-pack "Windows Desktop" /tmp/CS.pck` and inspect the log for errors. Run external checks with `godot --headless --fixed-fps 60 --main-pack /tmp/CS.pck --script "$PWD/tests/check_sunfall_vale.gd" -- --layout-seed=42 --vale-swarms`. Pack build, title startup, Sunfall, Vale waves, slide, speed comparison, momentum, finish, gold, Endless, jade and wave rules passed on the production runtime subset. The connector could not transport the 11 MB Vessel.glb. Source assets, nested art project and archives were omitted locally. No workflow exists on this branch. A complete checkout with Godot 4.8 and export templates still needs Windows validation.

### Ongoing shrine readability

With a live keeper hunt, the old prompt at y=127 intersected the threat row in both boss and frenzy on Gold Crest and Sunfall. Move the intact label below the power row at y=224 for these phases only. Godot 4.8 fixed 60 FPS, seed 42. Difficulty, shrines and Sunfall passed in the runtime project and rebuilt PCK. The difficulty check reads gate policy from the spawner and holds exact clock values. Confirm readability during a real warning and boss pulse. See the regression handoff above for remaining failures.

### Tollman Wave

The torus was turned upright and scaled to 16% of the hit radius. It also set global position before entering the tree. Use a top-level horizontal ring at the cast point, expanding to 4.5 m over the existing 0.28 s. No damage, radius or cooldown changes. Godot 4.8 headless Q test after enemy arrival checked damage, cooldown, cast position after movement, mesh size and cleanup in source and PCK. Visitor lifetime also passed with zero slots after 1,000 removals. Check it visually on a slope.

### Regression blockers

Godot 4.8, seed 42, fixed 60 FPS. Run check_boss_attack, check_elite_modifier, check_crest_layout and check_spillway externally against the project and pack. All four now pass both ways without logged errors. Boss used to check before the first process tick, Volatile read a freed component and two scene preloads compiled menus before StageCarry registration. Test only. Gold Crest covered 256 layouts and 27 sites. Spillway reported zero blocked views of 15,376. Keep checking logs as well as exit codes.

### Sunfall Vale swarm comparison

Run `godot --script res://tests/record_baseline.gd -- --layout-seed=42` from the project. Choose Sunfall Vale, tap F9 for each forced dodge and repeat with `--vale-swarms` appended. Compare the 10-second window rows for peak population, hits, build and wall frame p95 in microseconds. Pauses reset the frame clock. Check XP visibility and rapid throws. Alternate test order on the second pair.

From 30 to 300 seconds the trial cycles 10 seconds of triple arrival rate while below 40 live enemies, 10 seconds at half rate, then 10 seconds at normal rate. At 40 the burst returns to normal arrivals. The ordinary population limit still applies.

Godot 4.8 headless, fixed 60 FPS, `tests/measure_vale_opening.gd`, layout and RNG seed 42. Real WASD events turn every three seconds. Select the first upgrade each time. The same inputs produce different builds. At 90 seconds, standard → trial arrivals 88 → 96, peak 34 → 54, hits 5 → 4, level 8 → 7. At 270 seconds arrivals 346 → 311, peak 127 → 177, hits 31 → 24, level 18 → 17. At five minutes arrivals 439 → 389, peak 182 → 241, hits 35 → 31, level 19 → 18, gold 169 → 143, remaining HP 26 → 21, longest hit-free stretch 33.77 → 41.97 s. First hit 5.02 s in both. Runs shared CPU time, so exclude frame timings. Recovery can lower total spawns once the burst threshold is reached. More live enemies did not reliably cause more hits. Keep the trial optional pending rendered play.

### Mixed combat and mass pickup

Godot 4.8 headless at fixed 60 FPS, Vale layout and RNG seed 42. Copy tests/measure_mixed_drops.gd to #66 for comparison. Round 11 state, production spawner with timer off, 100 or 250 simultaneous arrivals, 18 targets, 200 damage every 100 ms, 2,000 extra gems, 40 m magnet at tick 135 and inflated XP threshold to avoid menus. Over 210 frames, enemy contacts with those gems fell from 4,337 / 14,003 to zero. Kills (95 / 219), gold (2,093 / 2,214) and XP (2,132 / 2,324) matched. Median wall ms fell 18.7 → 17.3 and 48.1 → 35.6. P95 changed 81.0 → 85.6 and 112.9 → 81.3. Single paired stress run. Repeat on Windows before inferring frame budgets.

Liam wants substantially larger swarms, with dropped XP performance addressed first. Preserve the payoff of an exceptional late build.

### Ground jade

Godot 4.8, production Sunfall Vale scene, fixed 60 FPS headless, seed 42, spawner off. Run `tests/measure_jade.gd` on this branch and copy the same probe to #65 for comparison. Two runs per version, 90 samples after 20 warmup frames per count. Median wall ms per frame:

| Idle gems | #65 | Batched |
|---|---|---|
| 0 | 1.4 / 4.2 | 5.8 / 1.8 |
| 500 | 3.6 / 6.1 | 5.7 / 3.1 |
| 2,000 | 9.0 / 13.3 | 7.2 / 5.6 |
| 5,000 | 24.7 / 21.9 | 12.6 / 11.2 |

Small samples vary. At 5,000, p95 fell from 39.1 / 45.4 to 21.1 / 17.1 ms. Each gem still has a physics area. check_jade_batch, check_gold and check_finish passed, including five picks on Vale. Check rendered jade color, bobbing, motion during magnet pickup, and camera culling on terrain. Headless tests cannot establish GPU cost or visibility.

### Prior handoff



Stage transfer retained Sweep target gains but lost its displayed count. Godot 4.8 headless check_run_stats reproduced a missing ×3 before the fix and passed after, including retry. check_stage_transition passed after correcting its SceneTree lookup. check_endless passed 18 Sweep stacks across 100 accelerated rounds on both flat and Vale (append `-- --vale`). These are controlled transitions, not real-time endurance. Check rendered results with all upgrades.
 The repeating cooldown prevented a second automatic Crescent. With one-shot cooldown, `check_crescent.gd` on Vale passed three visible launch/return cycles and 24 credited damage on a stationary guard with kunai disabled. Verify readability with kunai active. Begin run enters Sunfall Vale. Use `-- --comparison-routes` for internal routes. The baseline recorder enables them automatically. Test the free opening, 40-gold shop, three optional shrines and E beyond the southern crown. Confirm five picks, frenzy, encore, Endless and retry in rendered play.

Godot 4.8 headless with production scenes, scripts, sounds and art loaded through the connector. Vale passed keyboard start, shop classification, terrain, downhill travel and gate input. Open Gardens, Gold Crest, baseline recorder, character selection and accelerated Endless checks passed. Some runs reported footstep playback resources on exit and Vessel fallback to the scene path. No export or GPU measurements.

Liam reported 40 minutes AFK in 57 minutes and no visible Crescent. Check repeat throws and upgrade counts before balancing. Special attacks felt easy. Test early encirclement and recovery first. Keep exceptional Endless builds viable. See the live guard measurements below.

The short controlled trials below suggest movement helps. Every trial survived, so they tell us little about the point where a player must react. Leave density and damage unchanged until full-game evidence identifies the problem. Keep human observations separate from headless measurements.

### Earlier Sunfall Vale environment experiment

Choose **Sunfall Vale** from `m11/sunfall-vale` on [#57](https://github.com/Lxamwastaken/CS/pull/57). Slide downhill toward the sun ring. Compare the low meadow and the four slopes. Can you find the same shrine after a chase without looking at a prompt? Keep the Open and Outer pair below separate from this playtest. No wave tuning.

Godot 4.8 headless `tests/check_sunfall_vale.gd` passed keyboard entry, 96 rim rays, 96 floor samples, 960 spawn samples, site bounds and a 33.5 m downhill run over 150 ticks. Peak sampled grade was 0.547. A separate probe checked 96 Slipjaw deployments and predicted landings toward the edge. Open Gardens and wave rules passed. Reduced project with production terrain, garden assets, movement and base spawner, simplified menu art, actors, weapons and encounter nodes. Check rendered combat, title layout, memory, frame time and export in the full game.

### M11.03c swarm-load probe

Human playtest reported that Endless wave 11 at level 100 remained AFK-capable while the dense swarms were especially fun. This is evidence for preserving late-run power fantasy. It does not justify early density or a nerf.

Added `tests/measure_swarm_load.gd` to sample 100, 250 and 500 live enemies for 60 physics frames with attacks and spawning paused. It logs wall time and average frame time without changing normal wave budgets. Full project execution remains pending because this workspace lacks the complete runtime assets.

### M11.03d kunai visual continuity

#61 counted isolated nodes. In production the strike cancelled their flight, and the longer preview changed target lock timing. Restore #60 AutoAttack and allow the mesh to finish a 100 ms arc while sparks and damage stay immediate.

Godot 4.8 headless at fixed 60 FPS, seed 42, production Sunfall scene in round 11 with spawner disabled, Crescent active and 18 targets. Controlled durable slow guards (100/250/500), 30 warmup and 90 sampled frames per interval. At 250/100/92/50/20/10 ms, frames with visible meshes in the 0.9–4.7 m lane rose from 30/45/49/30/0/0 to 30/75/81/90/90/90 at every count. Volleys stayed 6/15/16/30/75/90 with 180 damage each. The 10 ms setting is frame limited. At 10 ms median wall ms per frame changed from 36.9/44.1/79.1 to 33.3/43.8/78.2. Single samples, no GPU or export. Profile moving mixed enemies and lethal hits before raising budgets. Check sparks preceding the blade visually.

### M11.03b playtest sheet

On `m11/baseline-recorder` above #58, run `godot --script res://tests/record_baseline.gd` from the project root. Keep the terminal open. Choose Open or Outer Gardens and tap F9 when you first feel forced to dodge. Repeat to mark later threats. Record the cue and reason separately. No marker is recorded as -1. Launch normally to play without recording.

Console lines beginning with BASELINE contain JSON. Compare window rows at 20-second intervals of game time. Marker and result rows include the partial window since the last boundary. Spawns count wave arrivals only, excluding bosses and shrine encounters. Picks are per scene. Longest hit-free time includes the opening and quiet periods and cannot establish whether the player felt safe. Use fresh starts for each strategy.

Godot 4.8 reduced-scene check_baseline.gd passed Enter, F9, recovery, window counts, exit, reset and death. Separate simulated reward signals recorded Swift Feet and Razor Feather. Full-game capture still pending. check_speed_compare.gd reproduced the M9 times below. A 100-tick downhill probe on Sunfall measured horizontal travel peaks of 20.25, 31.00 and 31.00 m/s at base, five and fourteen Swift Feet equivalents. No tuning changes.

1. Start with Vessel and normal health. On Open Gardens, run the perimeter using ordinary turns. Repeat while actively dodging, sliding and jumping. Repeat the pair on Outer Gardens. Keep live spawns, XP, automatic attacks and animations enabled. Use similar picks where possible and note differences. Alternate which strategy goes first.
2. Compare the first 20 seconds with the controlled trials, then continue into progression. Record hits and arrivals over equal time windows. A player who dies early has a shorter exposure. Report time to death separately. Note any corner with no visible exit.
3. Once the build clears ordinary packs effortlessly, record the level, weapons and relics. In comparable encounters try standing still, repeating a lap and reacting to warnings. Record the longest safe interval, the first forced move and whether the cue was visible. Continue through the boss and frenzy where possible. Check whether staying after victory is an interesting risk.
4. Before explaining a shrine to a new player, ask what they think it does and whether they would approach. After the encounter ask what they would do differently. Keep those answers separate from balance data.

| Route and strategy | Window / arrivals | Hits / survival | First forced move and cue | First power spike | Death or exit reason |
|---|---|---|---|---|---|
| Open, fixed lap | | | | | |
| Open, active | | | | | |
| Outer, fixed lap | | | | | |
| Outer, active | | | | | |

**Decision after testing.** If a fixed lap stays safe, try M11.04 at unchanged counts. If active players have no readable escape, fix that overlap before adding pressure. If both strategies work only because a strong build deletes ordinary mobs, first check the existing late threats. Document the build and observations before deciding. No target win rate has been established.

### Maintenance alongside playtests

Keep gameplay changes out of cleanup PRs. Start with the empty timer script and hidden player visuals. Preserve the working timer, collision shapes, Thief rig and VesselAttack relay. Check inherited scenes and dynamic references before deleting assets. Split later player, weapon and relic refactors by responsibility and compare behaviour before and after. Avoid broad file moves during live comparisons.

### M11.03a matched mixed groups

Run `godot --headless --fixed-fps 60 --script res://tests/measure_escapes.gd -- --pair=11` separately for seeds 11, 22, 33, 44 and 55. Each 20 s trial starts 20 m before the first turn with 100 HP and level-one kunai and crescent. Stop the wave timer, spawn 30 guards and 10 rotating Slipjaw/Tollman/Pallbearer visitors with the real placement function, disable XP rewards. Both paths turn at the perimeter. The evasive path presses slide every 90 ticks and jump 14 ticks later.

| Map | Run hits by seed | Evasive hits by seed | Damage dealt, run / evasive |
|---|---|---|---|
| Outer | 2, 2, 1, 3, 3 | 1, 1, 1, 2, 1 | 1632 / 1462 |
| Open | 1, 1, 0, 3, 1 | 0, 0, 0, 1, 0 | 1392 / 1282 |

Godot 4.8 at 60 Hz. All 20 trials survived all 40 arrivals. Each evasive trial logged 14 jumps and slides and one additional turn. Seed 11 reproduced on repeat. Reduced project used production movement, attack logic, enemy AI, collision geometry and spawn positioning. Simplified presentation, 1.5 s placeholder visitor animations, inert drops and no live spawn selection. Extra distance changes encounters. This measures a route strategy, not the isolated effect of jump timing. Full project, export and human trials remain open.

### Earlier playtest notes

- Play `m11/open-gardens` on #52 via Open Gardens on the title screen. Compare the flat 180 m square with Outer Gardens. Check whether the opening coffin is visible, whether the three shrines are easy to find, and how long a player can safely run straight or circle the perimeter. Keep spawn timing unchanged until measured.
- Godot 4.8 check_open_gardens.gd passed Enter, four wall rays, corner floors, 400 spawn samples and site data in a reduced fixture using the menu script, course, production collision shapes and base spawner. Stand-ins for art, player and encounter nodes. Verify 1080p menu fit, terrain visuals, live encounters and export in the full project.

- Play `m10/endless-visitor-lifetime` on #51. Godot 4.8 reduced fixture with production KeeperPower, run and results scripts, placeholder actors and title. check_visitor_lifetime.gd measured 1,000 retained array slots before and zero after 1,000 visitor removals, with the final Tollman power awarded. check_endless.gd passed 100 accelerated rounds, retry and Enter to title. Still need sustained live combat, frame/memory measurements, rendered title and export. Keep M10.11 open.

- Play `m10/endless-rounds` stacked on #50. Check the result screen with six relics and all damage sources, especially the last button at 1080p. Compare flat, Gold Crest seed 42 and transfer to Outer Gardens.
- Slide north and hold jump at the gold band. The jade path on the right works both ways without jumping. After a miss turn right from the low court. Check whether players can spot the coffin and find the return under pressure. Keep this one ridge until players use it.
- M9.02 controller feel is still open. M10.09 needs a rendered visibility check. Before multiplayer, play a full encore and repeated Endless rounds. Check frame time, memory, HUD readability and exit to title with a late build.
- Earlier stack runs from #7 through #27 in numerical order. See [README](README.md) for controls and playtest routes.

## Evidence and open questions

### M11.02 perimeter baseline

Run `godot --headless --fixed-fps 60 --script tests/measure_perimeter.gd`. Start at the midpoint of the south edge, turn four metres inside each wall, and return to the start using movement actions only. Spawn two ordinary guards per second using the production spawn position function. Disable attacks and give the runner 10,000 HP to finish even after potentially lethal contact. Count HP decreases after the normal invulnerability window. A corner hit is within 12 m of both walls.

| Map | First turn | Lap | Hits per seed (11, 22, 33, 44, 55) | Corner hits | Hits/min |
| --- | ---: | ---: | --- | ---: | ---: |
| Outer Gardens | 4.93 s | 39.62 s | 7, 8, 6, 9, 11 | 12 of 41 | 12.4 |
| Open Gardens | 9.60 s | 76.88 s | 18, 21, 10, 15, 12 | 9 of 76 | 11.9 |

Median first contact was 4.25 s on both maps. Two Outer runs reached the first turn untouched. No Open run did. Longer laps accumulated more guards (154 vs 80). Five paired seeds cannot establish a balance difference or safe kiting. Test whether a deliberate escape beats holding direction before increasing pressure.

Godot 4.8 reduced fixture used the player, enemy, arrival, course and base spawner scripts with production collision shapes and input actions. Art, weapons and encounter dependencies were simplified. These are contact measurements, not normal survival times. Full game and export still need verification.

- M10.11 makes the existing repeatable encore explicit. After the first encore, choose numbered 60-second rounds or leave at results. Existing spawn limits and elapsed HP growth remain. Godot 4.8 check_endless.gd passed 100 accelerated loops with Enter, a final enemy gate and retry in a reduced scene using the real run manager and results script, placeholder player and no art or live spawner. Full combat and export pending.

- #27 passed 14 headless suites against an exported Windows Desktop PCK in Godot 4.8. This did not include a physical controller or a Windows desktop playthrough.
- At level 20 the mixed build cleared isolated keepers in 10–12 seconds with timed jumps and died standing still. Check whether the faster Tollman wave reads through a crowd.
- With 100 damage, 0.20 s throws, 18 Sweep picks, Razor Feather I and Storm Pendant I, the garden boss took 8 seconds from first direct hit. Check whether low-damage builds drag.
- Starting the south shrine just before 8:00 produced one win and two combat deaths across three scripted routes. Watch for overlapping cues and blocked exits.
- The five-minute human route comparison from [M7](MILESTONES.md) remains open. Record first pick, when the build comes together and worthwhile detours.

## M9.01 evidence

- Godot 4.8 at fixed 60 Hz. Flat launch speeds measured 14.4 m/s with the base route and 26.4 m/s after five Swift Feet upgrades. Downhill launches preserved 20.25 m/s and 30.98 m/s respectively. Nine additional Swift Feet upgrades capped the launch at 31 m/s.
## M9.02 evidence

- The old 44 m comparison held Shift for a single slide. On #30, 120 m took 606 ticks with repeated presses versus 731 for hops. Jump spam could relaunch in midair.
- At 60 Hz on the extended flat test lane, sprint / repeated slides / timed hops / wall exits / combined chain took 802 / 606 / 504 / 528 / 472 ticks. Peaks were 9 / 14.4 / 15.75 / 19.17 / 19.17 m/s. With Swift Feet ×5, times were 441 / 332 / 278 / 294 / 261 ticks and peaks were 16.5 / 26.4 / 28.88 / 31 / 31 m/s.
- Buffered hops took 507 and 286 ticks. Late jumps matched sprint. The 65 ms landing window rewards the first four physics ticks. Keep the 31 m/s limit just above the ×5 downhill launch.
- Human check needed on keyboard and controller. Can you consistently time the hop, exit a garden wall and recover from a missed ridge without fighting the camera?

## M9.03 evidence

- Godot 4.8 at 60 Hz, project and Windows Desktop PCK. The camera frustum and collision ray cleared the opening coffin. With waves disabled, keyboard routes including stop/turn waits took 320 ticks via the jump, 628 walking, 647 recovering after a miss and 178 jumping with Swift Feet ×5. The walk back reached spawn. These are scripted checks, not live combat times.
- Slide, High Road and Outer Gardens passed from source. Visual readability, live pressure and native Windows play still need a person.

## M9.04 evidence

- Pause Gold Crest to read the seed. Launch `godot -- --layout-seed=42` and choose Gold Crest to repeat a layout (0–255). It fixes reward sites and keeper approaches. Player proximity still affects timed coffin order. Combat and relic hands stay independent.
- All 256 arrangements reproduced. A keyboard lap passed within 1 m of all 27 possible altar and reward sites on foot and returned to spawn. Check whether the terrace landmarks still guide players to shifted shrines during combat.

## M9.05 evidence

- Gold Crest only. Each enemy jade carries one gold regardless of XP. The counter sits above HP and resets on retry. Check whether players notice when they earn gold in crowds.
- Godot 4.8 fixed 60 Hz. All 18 headless suites passed against the Windows Desktop PCK. The gold test walked into pickup range and retried with Enter. Finish checked five boss choices on all four routes. An additional scripted Gold Crest boss-to-frenzy run finished with 299 collected gold and 31 minimum HP.
- Three live-wave shortcut trials on layout 42 reached the opening coffin at 5.23 s with zero gold. Keep that opening free so a clean jump still pays off.

## M9.06 evidence

- Gold Crest timed coffins cost 40 gold per relic. The first appears at 2:30. Press E to view three options, then choose one to pay or press Esc to leave. Reopening preserves the offer while ranks are unchanged. The starting coffin, keeper rewards and elite drops stay free.
- Two scripted runs on layout 42 used live waves, no relics, jumps every 46 ticks and square routes turning every 85 or 170 ticks. At 90 s they held 85 and 43 gold. At 150 s they held 150 and 86. The initial price fits the lower 90 s income. Check whether later gold piles up and whether players take detours for these choices.
- The price test covers a one-gold shortfall, exact payment, duplicate input with surplus gold, cancellation, a queued charm and the Pallbearer reward.

## M9.07 evidence

- The south medallion beneath the gold arch reveals a return bearing within 6 m. Discovery is passive. On #36 the timed boss still arrives at 8:00.
- Godot 4.8 keyboard checks reached it on foot from spawn, the north coffin and the low court. All 256 seed layouts keep reward sites at least 9 m away. Frustum, terrain sightline and camera fade checks passed. Check if you notice the gate without a marker during a live run.

## M9.08 evidence

- Press E within 3 m of the south medallion to summon the boss. Gold Crest now gives a search hint at 8:00 if the gate remains undiscovered. Other routes keep their timers. Active shrines must be resolved first and nearby coffins take priority.
- Godot 4.8 tests summoned before one second using a repositioned player and after 8:30 using a clock jump. Repeated E produced one boss. The finish test kept five boss picks, victory and retry on all four routes.
- Layout 42 with a scripted level 40 build at 8:00. Leaving north and jumping only for pounces ended in defeat after all 300 arrivals. Adding a jump every 46 ticks cleared with 5 HP. The east route also finished with 5 HP after the original 60-second test stopped too early. Test the gate under pressure before adjusting difficulty.

## M9.09 evidence

- The HUD mirrors actual escalation thresholds. Fast enemies unlock at 0:45, Tanks at 1:30, the boss warning starts 30 seconds before the run boss time, Gold Crest switches to south-gate guidance after 8:00, and frenzy shows remaining arrivals.
- Added a Godot 4.8 state-check script covering Begin run, Gold Crest, escalation thresholds, frenzy counts, and shrine-prompt separation. The full headless/export run is pending because this workspace does not contain the complete remote project tree; native Windows and human readability remain open.


## M9.10 evidence

- Delayed Gold Crest summons now enter a capped overtime ramp after the boss deadline. Arrival cadence, enemy speed and a portion of enemy health rise together, reaching 1.75x speed pressure after 90 seconds. Normal flat, High Road and non-gated runs keep their existing timing.
- The HUD changes to OVERTIME / SOUTH GATE / +Xs so the player sees both the cost of waiting and the route that remains available. Full Godot execution and human pressure tuning remain open in this pruned workspace.

## Low-overhead workflow

1. Read this file and the active M11 step in ROADMAP.md. Check the latest relevant GitHub head, new PRs and feedback. Inspect older history only for conflicts or dependencies.
2. Branch from the newest compatible tested work, including these guides. Use the GitHub connector for remote changes and the complete remote tree as the base. Preserve others’ edits. Leave main untouched. No force-pushes, merges, releases, purchases or usage changes.
3. Reproduce the baseline, implement one playable step and test its affected systems. For movement, start with these commands from the imported project root.

```sh
godot --headless --fixed-fps 60 --script res://tests/check_live_frenzy.gd -- --layout-seed=42
godot --headless --fixed-fps 60 --script res://tests/check_boss_gate.gd
godot --headless --fixed-fps 60 --script res://tests/check_coffin_prices.gd
godot --headless --fixed-fps 60 --script res://tests/check_gold.gd
godot --headless --fixed-fps 60 --script res://tests/check_finish.gd
godot --headless --fixed-fps 60 --script res://tests/check_crest_layout.gd -- --layout-seed=42
godot --headless --fixed-fps 60 --script res://tests/check_gold_crest.gd
godot --headless --fixed-fps 60 --script res://tests/check_speed_compare.gd
godot --headless --fixed-fps 60 --script res://tests/check_momentum.gd
godot --headless --fixed-fps 60 --script res://tests/check_slide.gd
godot --headless --fixed-fps 60 --script res://tests/check_high_road.gd
godot --headless --fixed-fps 60 --script res://tests/check_outer_gardens.gd
```

4. Run broader regression and export checks at milestones or for changes spanning systems. Keep test failures visible. Describe missing hardware or blocked checks accurately.
5. Include the checklist and handoff update in the feature PR. Verify the remote base, head and file list. Record the verified link here or in the next handoff. Keep this file short by replacing stale status.
6. Report the PR, branch to play, tests and one human playtest question. If blocked, preserve the next step and explain the blocker. Skip empty PRs.


## M9.11 evidence

- Victory now offers the existing leave/retry path plus Stay for more. Staying resumes a 60-second encore wave with two-enemy batches, bounded pressure up to 1.5x, and the same run-local rewards. The next clean victory returns to the result screen.
- The focused finish check covers both victory buttons, the stay transition, and retry. Full Godot/export execution remains pending in this pruned workspace; human tuning must confirm the encore feels optional rather than mandatory.

## M10.01 evidence

- Added a returning crescent weapon beside kunai. It independently acquires the nearest enemy, travels out and back, deals one hit, and clears its visual before the next cooldown. The weapon starts at 8 damage, 10 m range and 1.15 s cooldown so it adds a distinct second rhythm without replacing the kunai build.
- Added `check_crescent.gd` for presence, bounded values, exact-one-hit behavior and return cleanup. Full Godot/export execution remains pending until the complete remote tree is available; human playtest must judge target readability and whether the second weapon adds decisions instead of noise.

## M10.02 evidence

- Added two explicit build resonances without changing rank-one behavior: Earthbreaker + Phantom Cloak adds 1 m to landing shockwaves; Razor Feather + Storm Pendant at rank II+ adds one projectile link, capped at four pierces/arcs.
- Added `check_relic_builds.gd` for resonance activation and cap behavior. Full Godot/export execution remains pending until the complete remote tree is available; human playtest must compare movement and projectile builds against single-relic builds under dense waves.

## M10.03 evidence

- Added the first stolen power, Tollman Wave. A defeated Tollman unlocks it, Q activates one bounded radial wave, and R is reserved for explicit replacement when a later keeper power is offered. The wave deals 60% of current kunai damage in a 4.5 m radius with an 8 s cooldown.
- Added `check_keeper_power.gd` for locked state, explicit equip, one activation, nearby damage and cooldown spam rejection. Full Godot/export execution remains pending until the complete remote tree is available; human playtest must judge telegraph readability and whether the power competes fairly with automatic weapons.

## M10.04 evidence

- Victory now offers Enter Outer Gardens. StageCarry transfers core weapon stats, movement, health, level progress, relic ranks and the equipped keeper power into Outer Gardens; the new RunManager starts at zero and encounters reset.
- Added `check_stage_transition.gd` for damage, movement, relic, keeper-power and clock reset coverage. Full Godot/export execution remains pending until the complete remote tree is available; human playtest must confirm the carried build feels earned and the second region feels meaningfully different.

## M10.05 evidence

- Added a final-boss radial pulse with a 0.9 s expanding warning, 5 m radius, 30 damage and grounded-only resolution. Jumping or moving outside the ring is the intended counter; the pulse has a 4.5 s cooldown and short recovery.
- Added `check_boss_attack.gd` for telegraph bounds, activation, one grounded hit and recovery state. Full Godot/export execution remains pending until the complete remote tree is available; human playtest must compare standing, sprinting and jump responses against the same boss.

## M10.06 evidence

- Added Volatile elites after 2:00 on every eighth arrival. An orange ring and `VOLATILE` marker identify them; killing one detonates for 20 damage within 3.5 m. Moving away is the explicit counter, and ordinary enemies keep their existing stats.
- Added `check_elite_modifier.gd` for marker visibility, safe-distance avoidance and one nearby detonation. Full Godot/export execution remains pending until the complete remote tree is available; human playtest must judge whether the marker reads in dense waves and whether the blast creates movement decisions.

## M10.07 evidence

- Added two selectable profiles using the same Thief silhouette: Vessel keeps the baseline; Swift Vessel moves at 11.5, jumps at 17.4, has 85 HP and 8 damage. The tradeoff is explicit in the title menu and persists through retry and stage transitions.
- Godot 4.8 passed Enter selection, pause menu initialization, stage carry and retry in a fixture using the menu and StageCarry scripts with stand-in player and scenes. Check the full project, title layout and matched boss fights before balance signoff.

## M10.08 evidence

Godot 4.8 headless passed check_unlocks.gd and check_character_select.gd in a reduced project with the actual run manager, end screen, carry and menu scripts, simplified scenes and a stand-in player. Forced the frenzy completion condition, checked the notice, reloaded a temporary save with unrelated data, repeated the award and selected Lookout using Enter. Full game, export, controller and visual balance checks remain open.

## M10.09 visible relics

Razor Feather reveals DivineFeather on the back, Storm Pendant reveals GodsEye on the chest, and Chain Reaction reveals both TempleChains. Orbiting Blades already has world visuals. No new effects or rank multipliers.

Godot 4.8 headless passed check_equipment.gd, check_character_select.gd and check_unlocks.gd in a reduced fixture using the Thief skeleton and gear methods, the relevant equip logic and stage carry. Verified stacking, unchanged animation overlay and node count, transfer and retry. Stand-in scenes and player, no rendered meshes. Full project, export and warning visibility remain unverified.

## M10.10 run statistics

- Effective damage excludes arrival protection, repeated kills and overkill. The report shows equipped relic discoveries, route history, Gold Crest layout seed, elapsed time and lethal source. Continue to Outer Gardens to accumulate totals. Retry clears them.
- Godot 4.8 headless passed check_run_stats.gd, check_character_select.gd, check_equipment.gd and check_unlocks.gd in a reduced project. Production results and run scripts used simplified scenes, extracted damage methods, a stand-in player and a seeded fixture. Enter triggered the stage change. Verify actual combat attribution, full layout, controller and export in the complete game.
