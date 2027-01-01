# Capsule Survivors roadmap

Start with [current progress](PROGRESS.md). Use [design principles](DESIGN.md) to evaluate changes. [Milestones](MILESTONES.md) records the earlier game.

Each checkbox is a proposed playable change. Split large items into testable steps before starting. Open one PR per completed step. Record the PR beside the checkbox and distinguish tested work from merged work. Keep unfinished steps open.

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

## After M9 · In priority order

- [x] 01 Multiple weapons. Add a returning crescent blade alongside kunai in [#41](https://github.com/Lxamwastaken/CS/pull/41). Test one-target damage, return cleanup and readability before adding a third slot.
- [x] 02 Relic interactions. Prototype bounded movement and projectile resonances in [#42](https://github.com/Lxamwastaken/CS/pull/42). Keep repeated effects capped and measure crowd performance before adding more.
- [x] 03 Stolen powers. Equip the Tollman wave after an earned keeper defeat in [#43](https://github.com/Lxamwastaken/CS/pull/43). Make replacement explicit and bound the active cooldown.
- [x] 04 Multiple stages. Carry the build into Outer Gardens in [#44](https://github.com/Lxamwastaken/CS/pull/44), reset local encounters, and keep the next-region choice explicit.
- [x] 05 Boss mechanics. Add one readable pulse and repositioning window in [#45](https://github.com/Lxamwastaken/CS/pull/45). Compare grounded and moving responses before adding another pattern.
- [x] 06 Elite modifiers. Add the visible Volatile modifier and move-away counter in [#46](https://github.com/Lxamwastaken/CS/pull/46).
- [x] 07 Character selection. Add the Swift Vessel profile in [#47](https://github.com/Lxamwastaken/CS/pull/47): faster movement and jump, lower HP and damage.
- [x] 08 Permanent unlocks. Clear the frenzy to unlock Lookout. Test reload, old saves and unknown keys with `check_unlocks.gd`.
- [ ] 09 Visible progression. Three relics now reveal existing gear. Confirm warning visibility in rendered combat before checking off.
- [x] 10 Run statistics in [#50](https://github.com/Lxamwastaken/CS/pull/50). Show effective damage by source, cause of death, route, layout seed and relic discoveries.
- [ ] 11 Endless mode. Numbered rounds and voluntary retry passed accelerated checks. [#52](https://github.com/Lxamwastaken/CS/pull/52) bounds visitor tracking and checks exit to title in a fixture. Verify sustained live combat and rendered exit before closing.
- [ ] 12 Multiplayer. Revisit after single-player progression is stable. Prototype a two-player encounter before expanding scope.


## M11 — Swarm movement experiments

- [x] 01 Open Gardens. Add a flat 180 × 180 m comparison with local spawns, coffins and voluntary shrines. Run check_open_gardens.gd.
- [x] 02 Compare straight runs and four perimeter turns against Outer Gardens under controlled guard pursuit. See `tests/measure_perimeter.gd` and PROGRESS.md.
- [x] 03a Compare matched mixed groups with starter weapons and normal HP in `tests/measure_escapes.gd`. See PROGRESS.md for reduced-scene limits.
- [ ] 03b Verify the same escapes in the full game with live wave selection, real animation timings and progression before tuning swarm behaviour.
