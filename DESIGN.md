# Capsule Survivors design

**The player is a masked Thief racing through ancient gardens, choosing which treasures to pursue and which enemy powers to steal before the world overwhelms them.**

This is the direction for future work. [Progress](PROGRESS.md) describes what is playable today.

## Decisions that should matter

- **Where do I go?** From a ridge, let the player spot two worthwhile destinations. A fast shortcut should reward skill. A missed jump should offer a way back.
- **How do I fight?** Keep automatic kunai and add one readable returning crescent blade as a second weapon rhythm. Give positioning, jumping and sliding offensive uses. Try a stolen keeper ability as the first deliberate combat action.
- **What does this build do differently?** A landing shockwave should make height valuable. Piercing knives should reward lining enemies up. Let exceptional combinations become powerful while keeping other routes viable.
- **When do I leave?** Let the player weigh another detour against escalating danger. Make the cost of staying visible before they commit.

## Keep the game recognizable

Preserve the red scarf, masked silhouette, jade stonework, gold landmarks, dark coffin shapes and stylized low-poly enemies. Match new icons to the physical objects and enemy silhouettes. Use simple shapes that read at HUD size.

Keep the environment visible during coffin choices. Let players skip the reveal and resume immediately after choosing unless another pick is pending. Combat warnings must remain visible over loot effects and damage numbers.

## Guardrails for experiments

- Keep the flat run and the existing Outer Gardens experience available as comparisons. A stage transition must carry the build while resetting local encounters and making the new traversal challenge obvious. Put major rule changes behind a separate playable route until evaluated.
- Preserve Sweep +1 per pick, voluntary shrine activation, distinct jade and relic rewards, five boss picks and reliable retry.
- Permanent feats unlock optional play styles. Keep both original profiles available and preserve unknown save keys. Lookout trades throw frequency for reach.
- Reveal existing gear once on the first relic rank. Keep the head and throwing hand clear and avoid triggering equip animations during combat.
- Character profiles must change at least one movement and one combat tradeoff while preserving the same readable silhouette.
- Boss attacks must advertise a counter and leave a repositioning window. Never rely on invisible contact damage as the only boss test.
- Reward skillful movement without making speed upgrades mandatory. Timed bunny hops should preserve momentum and beat sprinting or repeated slide and dash use on a comparable route. Allow a buffered jump or a press within 65 ms of landing to earn momentum. Repeated airborne presses should lose the bonus. Directional wall jumps should carry speed along the wall and push outward. Allow one kick per flight, even at corners. Compare wall exits and combined chains against both baselines at equal upgrades. Apply a shared 31 m/s horizontal cap to slides, hops, wall jumps, dashes and Swift Feet stacking. Test slopes, camera control, Swift Feet and missed jumps together.
- Give threats a visible cue and a practical response. Show the current escalation and the next threat at the HUD edge, with enough room for shrine and coffin prompts. After a delayed gated boss, make overtime pressure rise in a capped ramp while keeping the gate route visible. Measure how long fights last across builds before raising HP. Avoid erasing the benefit of a good build through automatic scaling.
- Keep earned gold separate from XP. Show prices and what the player receives before commitment.
- Elite modifiers must be visible before they matter and have an obvious counter; a modifier cannot be just hidden HP.
- Relic interactions must be bounded and legible: movement combinations can widen a landing response, projectile combinations can add links, but repeated effects must have a hard budget and a measurable crowd-performance test.
- Prefer original mechanics and art rooted in the Thief and the keepers. A stolen power must be earned, visibly equipped, explicitly replaceable and cooldown-bound. Use Risk of Rain 2 and Megabonk as references for exploration, momentum and interacting builds.

## Run results

Count HP actually removed and credit the effect that landed the hit. Keep route history, time and damage across stage changes. Gold Crest seeds describe the layout only. Keep the lethal threat visible alongside the build.

## Review question

What decision does this change give the player, and how will a playtest reveal whether that decision was interesting? If the answer is unclear, narrow the experiment before adding content.


