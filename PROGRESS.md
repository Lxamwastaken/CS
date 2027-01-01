# Development handoff

## Resume here

- Latest tested gameplay is [PR #27](https://github.com/Lxamwastaken/CS/pull/27) on `m8/garden-boss-balance`, commit `30275aa`. Choose **Outer Gardens**. Use **Begin run** for the flat comparison.
- The first branch carrying these guides is `m9/development-guides`. It inherits #27 unchanged. Check GitHub for newer work before branching.
- Next step is [9.01 in the roadmap](ROADMAP.md). Measure speed before takeoff and after landing on the same route before changing movement. Slide-jumping already exists.
- Earlier stack runs from #7 through #27 in numerical order. See [README](README.md) for controls and playtest routes.

## Evidence and open questions

- #27 passed 14 headless suites against an exported Windows Desktop PCK in Godot 4.8. This did not include a physical controller or a Windows desktop playthrough.
- At level 20 the mixed build cleared isolated keepers in 10–12 seconds with timed jumps and died standing still. Check whether the faster Tollman wave reads through a crowd.
- With 100 damage, 0.20 s throws, 18 Sweep picks, Razor Feather I and Storm Pendant I, the garden boss took 8 seconds from first direct hit. Check whether low-damage builds drag.
- Starting the south shrine just before 8:00 produced one win and two combat deaths across three scripted routes. Watch for overlapping cues and blocked exits.
- The five-minute human route comparison from [M7](MILESTONES.md) remains open. Record first pick, when the build comes together and worthwhile detours.

## Low-overhead workflow

1. Read this file and the next unchecked step. Check the latest relevant GitHub head, new PRs and feedback. Inspect older history only for conflicts or dependencies.
2. Branch from the newest compatible tested work, including these guides. Use the GitHub connector for remote changes and the complete remote tree as the base. Preserve others’ edits. Leave main untouched. No force-pushes, merges, releases, purchases or usage changes.
3. Reproduce the baseline, implement one playable step and test its affected systems. For movement, start with these commands from the imported project root.

```sh
godot --headless --fixed-fps 60 --script res://tests/check_slide.gd
godot --headless --fixed-fps 60 --script res://tests/check_high_road.gd
godot --headless --fixed-fps 60 --script res://tests/check_outer_gardens.gd
```

4. Run broader regression and export checks at milestones or for changes spanning systems. Keep test failures visible. Describe missing hardware or blocked checks accurately.
5. Include the checklist and handoff update in the feature PR. Verify the remote base, head and file list. Record the verified link here or in the next handoff. Keep this file short by replacing stale status.
6. Report the PR, branch to play, tests and one human playtest question. If blocked, preserve the next step and explain the blocker. Skip empty PRs.
