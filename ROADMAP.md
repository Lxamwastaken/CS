# Capsule Survivors roadmap

Start with [current progress](PROGRESS.md). Use [design principles](DESIGN.md) to evaluate changes. [Milestones](MILESTONES.md) records the earlier game.

Each checkbox is a proposed playable change. Split large items into testable steps before starting. Open one PR per completed step. Record the PR beside the checkbox and distinguish tested work from merged work. Keep unfinished steps open.

## M11 · Difficulty, discovery and survival

- [x] [In-range action prompts](https://github.com/Lxamwastaken/CS/pull/74). Require E to claim jade caches as well as coffins.
- [x] [Vale Cut interface](https://github.com/Lxamwastaken/CS/pull/75). Replace ornate menu typography, focus ribbons, reward paper and results illustration.
- [ ] Check text at 720p and 1080p, button focus, choice descriptions and the E prompt against dense crowds on a rendered build.
- [x] [Optional Crescent pickup](https://github.com/Lxamwastaken/CS/pull/78). Start with kunai and collect the second weapon on Sunfall.
- [x] [Independent Crescent choices](https://github.com/Lxamwastaken/CS/pull/79). Preserve player upgrades and three regular draws.
- [x] [Tollman Wave weapon scaling](https://github.com/Lxamwastaken/CS/pull/80). Let a focused Crescent power Q and preserve the stronger kunai when it leads.
- [x] [Useful relic offers](https://github.com/Lxamwastaken/CS/pull/83). Skip capped lightning ranks, preview combo effects and handle short or exhausted hands.
- [ ] Compare focused kunai, focused Crescent and mixed picks through the gate on seed 118. Check fourth-card readability and whether relic and Q scaling still over-reward kunai.
- [x] [Decision markers](https://github.com/Lxamwastaken/CS/pull/76). Log voluntary detours and build-changing picks alongside player-reported dodges and actual rewards.
- [ ] Replay seed 118. Record first voluntary detour, first build-changing choice and longest stretch without a decision. Compare with the existing swarm experiment before changing combat balance.

**Sunfall Vale is the primary run.** Keep alternate landscapes for internal comparisons.
- [x] [Unify the Vale run](https://github.com/Lxamwastaken/CS/pull/62). Start, gold, timed shops, seeded shrine sites and a voluntary south gate.
- [x] [Repeat Crescent attacks](https://github.com/Lxamwastaken/CS/pull/63). Verify three automatic throws and exact damage credit on Vale.
- [x] [Crescent moving return](https://github.com/Lxamwastaken/CS/pull/84). Check the blade against a moving enemy and player, including stacked Swift Feet and a lost target.
- [x] [Opt-in return hit](https://github.com/Lxamwastaken/CS/pull/85). Let movement line up one additional enemy on the way back in a separate Sunfall trial.
- [ ] Compare --crescent-return with normal Sunfall. Can players deliberately line up a second hit while dodging? Check damage credit, clutter and frame cost before enabling it by default.
- [x] [Carry charm counts](https://github.com/Lxamwastaken/CS/pull/65) through internal stage changes and check Sweep in accelerated Endless.
- [ ] Verify Crescent readability, rapid kunai in live crowds and rendered upgrade accounting. Play through the gate, five picks, frenzy and Endless on Vale.
- [x] [Opt-in Vale swarm comparison](https://github.com/Lxamwastaken/CS/pull/68). Add repeatable input playback and record peak enemies and frame time per window.
- [x] [Measure separate ten-second phases](https://github.com/Lxamwastaken/CS/pull/81). Compare arrivals with actual crowd size, hits, progression and wall-frame p95.
- [x] [Measure nearby threats and F9 dodge reports](https://github.com/Lxamwastaken/CS/pull/82) in matching live and scripted Sunfall windows.
- [ ] Compare five minutes with and without `--vale-swarms` in rendered play. Record forced dodges, build, progression and frame times before enabling changes by default or tuning interception and special attacks. Preserve Endless.

**Active work starts here.** Follow the first open M11 step. M9 and M10 below retain outstanding playtests. Keep routine cleanup in separate PRs so it cannot change the comparison. The aim is a hard opening, an earned snowball and late threats that still demand attention.

- [x] 01 [Open Gardens](https://github.com/Lxamwastaken/CS/pull/53). Add a flat 180 × 180 m comparison route.
- [x] 02 [Perimeter baseline](https://github.com/Lxamwastaken/CS/pull/54). Measure straight running and four turns under guard pursuit. [Wave refactor](https://github.com/Lxamwastaken/CS/pull/55) preserved the sampled spawn records.
- [x] 03a [Controlled mixed waves](https://github.com/Lxamwastaken/CS/pull/56). Compare starter weapons and normal HP with matched groups. All 20 short trials survived. See [test limitations](PROGRESS.md).
- [x] 03b preparation. Add the opt-in 20-second playtest recorder and keyboard check. See `tests/record_baseline.gd`.
- [x] 03c Swarm-load probe. Add `measure_swarm_load.gd` for 100, 250 and 500 live enemies without changing spawn budgets.
- [ ] 03d [Rapid kunai](https://github.com/Lxamwastaken/CS/pull/64). Verify rendered overlap, target readability and frame times in moving mixed Endless crowds, including lethal hits. See `tests/check_kunai_visual_continuity.gd` for controlled guard measurements.
- [ ] 03b **Full-game baseline.** Use the paired runs in [the handoff](PROGRESS.md) with live spawns, real animations, XP and weapons. Include a late build. Identify the first forced dodge and longest safe stretch before changing timing or density.
- [ ] 04 **Interception.** On Sunfall Vale, redirect a few existing arrivals ahead of sustained travel. Telegraph the approach and leave a gap. Compare holding course, turning and jumping at equal spawn counts. Reject immediate contact spawns and trapped corners.
- [ ] 05 **Directional swarms.** Try one clearly signalled flank followed by a lull. Compare it with steady pressure at the same total count. Retain it only if players change their route and can explain why.
- [ ] 06 **Escape routes.** Test edges, all four corners and overlapping keeper attacks at starter speed. Verify a visible exit without a rare upgrade. Check that an experienced player can exploit momentum to take a faster line.
- [x] [Batch dropped jade visuals](https://github.com/Lxamwastaken/CS/pull/66). Measure 0–5,000 idle drops and verify individual collection, gold and boss rewards.
- [x] [Isolate XP pickups from enemies](https://github.com/Lxamwastaken/CS/pull/67) and profile mixed kills and pickup bursts.
- [ ] Check rendered jade, player movement, sustained frame time and memory during real Endless rounds.
- [ ] 07 **Crowd cost.** Measure frame times, memory and active enemy counts during the same route, frenzy and repeated Endless rounds. Profile before raising the cap. Recheck controls and warnings under load.
- [ ] 08 **Discovery.** Prototype one optional shrine with a consistent danger cue and a safe landmark for comparison. Ask a new player what they expect before activation and what they recognize next time. Keep the consequence discoverable and any permanent cost explicit.
- [ ] 09 **Opening and snowball.** Compare cautious and risky routes. Record the first meaningful upgrade, first pack cleared effortlessly and time spent waiting for power. Improve early choices if the opening feels slow. Preserve exceptional combinations.
- [ ] 10 **Late attention check.** Replay a strong build stationary, on a fixed lap and with active dodges. Start with Volatile and the boss pulse. If passive play still clears sustained pressure, test one additional warning with a movement counter. Verify that active play can escape and still melt ordinary packs.
- [x] [Windows pack smoke test](https://github.com/Lxamwastaken/CS/pull/69). Exclude unresolved Vessel previews and verify packed Sunfall startup and traversal on the runtime subset.
- [x] [Repair four headless checks](https://github.com/Lxamwastaken/CS/pull/70). Exercise timed boss attacks, Volatile, Gold Crest layout and Spillway sightlines without startup errors.
- [x] [Keep ongoing shrine instructions readable](https://github.com/Lxamwastaken/CS/pull/71) alongside boss and frenzy HUD rows.
- [x] [Match Tollman Wave to its damage radius](https://github.com/Lxamwastaken/CS/pull/72) with a stationary horizontal ring and mapped Q check.
- [x] [Isolate Crescent in focused checks](https://github.com/Lxamwastaken/CS/pull/73) for kunai relic interactions and consecutive contacts.
- [x] [Reproduce comparison failures and add the Sunfall gate pair](https://github.com/Lxamwastaken/CS/pull/77). Keep full weapon behavior.
- [ ] Diagnose contact losses, south-shrine hit count and Tollman focused fire without changing enemy stats or relaxing the checks.
- [ ] 11 **Validation.** Repeat with new and experienced players. Review deaths, HUD clarity, retries and voluntary exits. Close the M9/M10 checks below, run full regression and verify export before calling the milestone complete.

### Environment experiment alongside M11

- [x] Add Sunfall Vale on `m11/sunfall-vale`. Use deliberate continuous slopes, a rounded shoreline, a clear fighting floor and distinct landmarks. Keep Open Gardens as the flat comparison.
- [ ] Compare a chase across the low meadow with a descent from a shrine. Check orientation without the hint, attack warnings on slopes, perimeter camera clearance and frame times. Avoid adding chokepoints until players identify a specific routing problem.

### After single-player validation

- [ ] Multiplayer remains deferred. Start with a two-player encounter once single-player progression, performance and readability hold up.

## M9 · Exploration and player freedom

Movement rule: timed bunny hops and directional wall jumps should beat sprinting and repeated dash or slide use on comparable routes. Cap resultant horizontal traversal velocity at 31 m/s, including Swift Feet. Keep natural jump height and gravity.

Keep the existing Outer Gardens route available for comparison. Build the experiment in small increments.

- [x] 9.01 Preserve downhill slide momentum into a jump and cap horizontal velocity at 31 m/s in #30. See 9.02 for the corrected slide comparison.
- [x] 9.02 Improve jump buffering, landing timing and air control in [#31](https://github.com/Lxamwastaken/CS/pull/31). Verify missed-ledge recovery and the ridge shortcut.
  - [x] Reward timed bunny hops over repeated slides and sprinting. Compare late jumps, early buffers and button spam.
  - [x] Reward directional wall exits and combined chains over both baselines. Require landing before another kick, including at corners. Test with zero and five Swift Feet stacks.
- [ ] 9.02 playtest. Confirm timing, camera comfort and usable wall exits in Outer Gardens alongside the measured route tests.
- [x] 9.03 Gold Crest ([#32](https://github.com/Lxamwastaken/CS/pull/32)) adds one ridge with a visible coffin, a slide-jump shortcut and a two-way walking route. Expand further only if players use it.
- [x] 9.04 Vary Gold Crest coffins and shrines in [#33](https://github.com/Lxamwastaken/CS/pull/33). Reproduce 256 layouts by seed and verify a walking circuit through all 27 possible sites.
- [x] 9.05 Gold Crest ([#34](https://github.com/Lxamwastaken/CS/pull/34)) grants one gold per collected enemy drop. Show gold separately from XP and reset on retry.
- [x] 9.06 Show timed coffin prices and relic options before purchase in [#35](https://github.com/Lxamwastaken/CS/pull/35). Test leaving, insufficient funds, one charge per selection and free earned rewards.
- [x] 9.07 Place the south boss gate in [#36](https://github.com/Lxamwastaken/CS/pull/36). Verify access from spawn, the low court and opening coffin, plus a return marker after discovery.
- [x] 9.08 Summon one boss at the Gold Crest gate on `m9/summon-boss`. Verify early and delayed activation, overlapping rewards and five boss picks.
- [x] 9.09 Show rising world difficulty and the next threat in [#38](https://github.com/Lxamwastaken/CS/pull/38). Mirror Fast, Tank, boss, gate and frenzy states without covering shrine cues.
- [x] 9.10 Test escalating overtime for players who delay the boss in [#39](https://github.com/Lxamwastaken/CS/pull/39). Cap the pressure ramp and keep the south-gate route open.
- [x] 9.11 Offer a choice to leave after victory or stay for extra pressure and rewards in [#40](https://github.com/Lxamwastaken/CS/pull/40). Test both exits and retry.

**Playtest before expanding.** Compare two runs with different routes. Record the first detour, first purchase, when the player felt ready for the boss and why they stayed or left. Try one minute without enemies to judge traversal alone.

## M10 · Builds, progression and replay

- [x] 01 Multiple weapons. Add a returning crescent blade alongside kunai in [#41](https://github.com/Lxamwastaken/CS/pull/41). Test one-target damage, return cleanup and readability before adding a third slot.
- [x] 02 Relic interactions. Prototype bounded movement and projectile resonances in [#42](https://github.com/Lxamwastaken/CS/pull/42). Keep repeated effects capped and measure crowd performance before adding more.
- [x] 03 Stolen powers. Equip the Tollman wave after an earned keeper defeat in [#43](https://github.com/Lxamwastaken/CS/pull/43). Make replacement explicit and bound the active cooldown.
- [x] 04 Multiple stages. Carry the build into Outer Gardens in [#44](https://github.com/Lxamwastaken/CS/pull/44), reset local encounters, and keep the next-region choice explicit.
- [x] 05 Boss mechanics. Add one readable pulse and repositioning window in [#45](https://github.com/Lxamwastaken/CS/pull/45). Compare grounded and moving responses before adding another pattern.
- [x] 06 Elite modifiers. Add the visible Volatile modifier and move-away counter in [#46](https://github.com/Lxamwastaken/CS/pull/46).
- [x] 07 Character selection. Add the Swift Vessel profile in [#47](https://github.com/Lxamwastaken/CS/pull/47): faster movement and jump, lower HP and damage.
- [x] 08 Permanent unlocks. Clear the frenzy to unlock Lookout. Test reload, old saves and unknown keys with `check_unlocks.gd`.
- [ ] 09 Visible progression ([#49](https://github.com/Lxamwastaken/CS/pull/49)). Three relics now reveal existing gear. Confirm warning visibility in rendered combat before checking off.
- [x] 10 Run statistics in [#50](https://github.com/Lxamwastaken/CS/pull/50). Show effective damage by source, cause of death, route, layout seed and relic discoveries.
- [ ] 11 Endless mode ([#51](https://github.com/Lxamwastaken/CS/pull/51)). Numbered rounds and voluntary retry passed accelerated checks. [#52](https://github.com/Lxamwastaken/CS/pull/52) bounds visitor tracking and checks exit to title in a fixture. Verify sustained live combat and rendered exit before closing.
