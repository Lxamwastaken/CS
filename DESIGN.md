# Capsule Survivors design

**The player is a masked Thief racing through ancient gardens, choosing which treasures to pursue and which enemy powers to steal before the world overwhelms them.**

This is the direction for future work. [Progress](PROGRESS.md) describes what is playable today.

## Decisions in motion

Use an explicit in-range E prompt for every optional world interaction. Name the action, show a price or explain the blocker. Keep routine XP and gold collection automatic. Running over a keeper's reward should never open a menu without consent.

Use the original Vale Cut pixel font, square focus edges, weathered reward tiles and block-printed landscape stamps for a handmade, gritty interface. Preserve clear silhouettes and immediate keyboard focus. Keep the original garden setting. A fast clear can still feel empty if the player never changes plans. Measure meaningful detours and build decisions alongside enemy counts. Record what the player chose separately from when they report a change of plan. A gap between markers alone cannot establish boredom.

## Earn the snowball

A new player should struggle to survive. A skilled player should recognize danger sooner, take bigger risks and build enough power to tear through a crowd. Exceptional Endless builds can earn sustained safety. Judge difficulty by the decisions a player makes under pressure.

| Part of the run | What the player should experience | What to watch |
|---|---|---|
| Opening | A vulnerable start with an early chance to change the run. | Did the player choose between safety and a reward before the first upgrade became routine? |
| Building momentum | A risky detour can bring the first big combination forward. | Which pick changed how they moved or what they could kill? |
| Snowball | Ordinary packs collapse quickly. The player can take risks that would have killed them earlier. | Can they actually feel and use the advantage they earned? |
| Boss and frenzy | Keep the damage payoff. Ask the player to read a cue, reposition and attack again. | Could they see a safe response through their own effects? |
| Encore and Endless | The player chooses how far to push a winning build. | What made them leave, or what finally caught them? |

### Three ways to improve at the game

- **Knowledge.** Give each unfamiliar object a consistent silhouette, sound or marking. Let a player suspect that a shrine is dangerous before they know exactly what it summons. A second encounter should reward what they learned. Never trigger a shrine by walking past it. Show irreversible costs and keep priced offers explicit.
- **Movement.** A runner holding one direction or repeating the same perimeter lap should eventually have to react. Leave a readable gap, a jumpable wave or a route around danger. Test the escape at base speed. Sliding still risks contact. Give the player breathing room after a successful dodge.
- **Strategy.** A detour should compete with a plausible safer route. Let the player leave a fight unstarted, postpone the boss where the gate allows it, or risk another round. Ask why they chose that option.

### What must survive a powerful build

Compare boss and frenzy outcomes on Sunfall Vale itself. Distinguish contact deaths from stalls by recording final HP, death cause, win count and remaining enemies. Preserve the comparison maps.

Keep ordinary enemies vulnerable to overwhelming damage. Use occasional threats with a clear warning and a counter that still matters when the pack dies quickly. First test the existing Volatile warning and boss pulse with a late build. If those fail, try one new pattern at a time. Avoid scaling health to cancel out the player's damage, unavoidable overlapping attacks and constant hazards that drown out the warning.

Judge recovery by the crowd that remains, room to move and player-reported dodges. Compare burst and recovery windows separately. Fewer arrivals can still leave a growing crowd.

Sample nearby live enemies up to ten times per game second within 4.5 metres, the reach of Tollman Wave. Exclude arrivals, dead enemies and queued removals. Count a sample as surrounded when no empty horizontal half-circle remains between their centres. Terrain, enemy size and incoming attacks can change the actual escape options. Keep F9 reports separate.

Endless rounds may become safely AFK after a build has earned overwhelming power. Treat that as a late-run reward while measuring swarm frame time before moving the same density into early stages.

Sunfall Vale is the single player-facing map. Keep comparison scenes accessible for tests. Ship the active character rig. Keep the two broken standalone Vessel previews out of the Windows pack until their source models exist. Prioritize pressure from surrounding crowds and recovery between swarms. Use `--vale-swarms` to compare bursts against ordinary launches. Count enemies and hits separately. Only a player can say which dodge felt necessary. Keep health, damage, special attacks and Endless balance fixed during pacing experiments.

Before the snowball, standing still indefinitely or circling without looking should eventually fail under sustained pressure. Short safe windows are a reward. If an attentive player cannot explain what hit them and name a move that would have worked, fix the cue or escape before increasing damage.

## Decisions that should matter

- **Where do I go?** From a ridge, let the player spot two worthwhile destinations. A fast shortcut should reward skill. A missed jump should offer a way back.
- **How do I fight?** Start Sunfall with the character's kunai profile. Let the player commit to the starter or find a second weapon and invest in it separately. Keep the three original charm rolls intact. A weapon card adds a choice while costing the same single pick. Name its target and retire cooldown improvements at the blade's return time. Entering a pickup radius is never consent. Keep the kunai and returning crescent readable as separate attack rhythms. After each return and cooldown the Crescent should acquire another live target automatically. Keep rapid kunai visible across overlapping volleys. Keep target lock tied to the original combat timer. A blade can finish its visual arc after damage, with impact sparks still marking the hit immediately. Give positioning, jumping and sliding offensive uses. Let the player choose when to release the stolen Tollman wave.
- **What does this build do differently?** A landing shockwave should make height valuable. Piercing knives should reward lining enemies up. Let exceptional combinations become powerful while keeping other routes viable.
- **When do I leave?** Let the player weigh another detour against escalating danger. Make the cost of staying visible before they commit.

## Keep the game recognizable

Preserve the red scarf, masked silhouette, jade stonework, gold landmarks, dark coffin shapes and stylized low-poly enemies. Match new icons to the physical objects and enemy silhouettes. Use simple shapes that read at HUD size.

Keep the environment visible during coffin choices. Let players skip the reveal and resume immediately after choosing unless another pick is pending. Combat warnings must remain visible over loot effects and damage numbers.

## Guardrails for experiments

- Keep the flat run and the existing Outer Gardens experience available as comparisons. A stage transition must carry the build while resetting local encounters and making the new traversal challenge obvious. Put major rule changes behind a separate playable route until evaluated.
- The Crescent tracks its original target until the strike, then travels from that point to the moving player. If the target disappears, finish the arc at its last position without transferring the hit. Keep damage and cooldown timing independent of travel distance.
- In the separate Sunfall return trial, reward steering the visible blade through one other foe after a successful strike. Respect height, ignore spawning enemies and never hit the original target twice. Test separately from swarm pacing. Leave Encore and Endless unchanged.
- Measure individual kunai and contact effects with independent attacks disabled in isolated tests. Keep both weapons enabled for live pressure checks. Preserve Sweep +1 per pick, voluntary shrine activation, distinct jade and relic rewards, five boss picks and reliable retry.
- Permanent feats unlock optional play styles. Keep both original profiles available and preserve unknown save keys. Lookout trades throw frequency for reach.
- Reveal existing gear once on the first relic rank. Keep the head and throwing hand clear and avoid triggering equip animations during combat.
- Character profiles must change at least one movement and one combat tradeoff while preserving the same readable silhouette.
- Boss attacks must advertise a counter and leave a repositioning window. Never rely on invisible contact damage as the only boss test. Check pulse timing after the spawner processes a frame. Measure Volatile outside contact range so the blast is the only damage source.
- Reward skillful movement without making speed upgrades mandatory. Timed bunny hops should preserve momentum and beat sprinting or repeated slide and dash use on a comparable route. Allow a buffered jump or a press within 65 ms of landing to earn momentum. Repeated airborne presses should lose the bonus. Directional wall jumps should carry speed along the wall and push outward. Allow one kick per flight, even at corners. Compare wall exits and combined chains against both baselines at equal upgrades. Apply a shared 31 m/s horizontal cap to slides, hops, wall jumps, dashes and Swift Feet stacking. Test slopes, camera control, Swift Feet and missed jumps together.
- Give threats a visible cue and a practical response. Show the current escalation and the next threat at the HUD edge, with enough room for shrine and coffin prompts. During the boss and frenzy, keep an active keeper's instructions below both the threat and stolen power labels. After a delayed gated boss, make overtime pressure rise in a capped ramp while keeping the gate route visible. Measure how long fights last across builds before raising HP. Avoid erasing the benefit of a good build through automatic scaling.
- Make room for much larger swarms by profiling ground jade and active combat together. Reserve physics layer 4 for player pickup detection. Keep each drop visible and collectible at its original location with its own XP and gold. Preserve the boss drop's five picks.
- Keep earned gold separate from XP. Show prices and what the player receives before commitment.
- Elite modifiers must be visible before they matter and have an obvious counter; a modifier cannot be just hidden HP.
- Offer ranks that improve the current build. Use the combat calculations for combo previews and inventory descriptions. A four-target Storm Pendant has reached its cap even at rank II. Preserve the usual price and let players leave the shop for free.
- Relic interactions must be bounded and legible: movement combinations can widen a landing response, projectile combinations can add links, but repeated effects must have a hard budget and a measurable crowd-performance test.
- Prefer original mechanics and art rooted in the Thief and the keepers. Tollman Wave hits once at the cast position. At cast time take 60% of the highest equipped weapon damage, rounded up. Never sum weapons or count an unequipped Crescent. Its horizontal ring should finish at the hit radius even when the player moves away. A stolen power must be earned, visibly equipped, explicitly replaceable and cooldown-bound. Use Risk of Rain 2 and Megabonk as references for exploration, momentum and interacting builds.

## Run results

Count HP actually removed and credit the effect that landed the hit. Keep route history, time, damage and cumulative charm counts across stage changes. Transfer the existing stats once. Never reapply upgrades to rebuild the results screen. Gold Crest seeds describe the layout only. Keep the lethal threat visible alongside the build.

## Review question

What decision does this change give the player, and how will a playtest reveal whether that decision was interesting? If the answer is unclear, narrow the experiment before adding content.


