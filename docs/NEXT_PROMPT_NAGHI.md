# NEXT PROMPT — «معمولیِ دونده» (naghi-platformer)

**HARD DEADLINE: the game must be ready for submission to the Iran Video Game Festival (جشنوارهٔ بازی‌های ویدئویی ایران) by Saturday 2026-12-26 (5 Dey 1405).** Prioritise a stable, polished build and the submission package over new features.

You are continuing the Godot 4.3-stable (GL Compatibility) Android platformer «معمولیِ دونده». Repo: GitHub `Aboumansour111/naghi-platformer`, branch `main`. Check the latest sha on main and its CI run first. Read `docs/HANDOFF_NAGHI.md` (Persian summary + English HANDOFF PROMPT with the code map, test commands and CI) before changing anything.

## Rules (do not break)
- Do not change base movement values (speed/jump/gravity), the camera, music files or how music plays (the owner keeps the single track), `CHASER_SLOWER=50`, or the «پلنگ مازندران» lines.
- No INTERNET permission, no gradle build, no version/versionCode/signing/package changes.
- Keep 51 levels, 12 worlds, 3 free worlds. Coins never buy outfits. Stars/economy unchanged. Azerbaijan world default outfit stays «everyday» (levels 16–18 set `ICE_COLD = false`).
- Owner approved (2026-12-18) additive, data-driven mechanics; keep every level completable (`--smoke --only=N` per touched level).
- Persian commit messages; tests + CI green; stop after 2 failed CI fixes for one change and report; never claim phone testing.
- Update `docs/HANDOFF_NAGHI.md` with what you change.

## Done on 2026-12-18
1. Phase B (see HANDOFF items 15–21 / English 6–12): world 1–2 ROLLERS (`scripts/roller.gd`), ice in all Azerbaijan levels, end-of-world climaxes, world-card «ویژه» line (`MECH_LINES` in `scripts/story.gd`), three goal chips, world 1 souvenir, offline Nowruz event. CI green on that work (run 50225001738).
2. Second mechanic for worlds 3–12 (owner said mechanics felt repetitive): `scripts/gadget.gd` (code-drawn, no new art) + `GADGETS = [[kind, x0, x1, p, q]]` in `scripts/level.gd` (FINAL coordinates after the remix stretch, not shifted, like `ROLLERS`; spawned in `_ready`, ticked in `_physics_process` next to the rollers). Placement per world (first listed level has an intro hint in `HINTS`):
   - World 3 Turkey `lantern` swinging lanterns: levels 11, 12, 30
   - World 4 Syria `pad` spring cushions: 13, 14, 32
   - World 5 Azerbaijan `icicle` falling icicles: 15, 16, 18
   - World 6 Khuzestan `belt` sugar-cane conveyor: 19, 20, 22
   - World 7 Hormozgan `crab` harbour crabs (side = heart, stomp = bounce): 23, 34
   - World 8 space `portal` pairs (x0 -> x1): 25, 26, 36
   - World 9 Kerman `devil` dust devils (throw Naghi up, no damage): 27, 28, 38 (kept away from pit edges and mirages; they broke smoke checks there)
   - World 10 Isfahan `boost` tiles (forward push): 40, 41, 42
   - World 11 Fars `spear` pop-up spear traps: 44, 45, 46
   - World 12 Golestan `bees` circling swarms: 48, 49
   `MECH_LINES` updated for every world. Smoke: gadget unit checks in `_v15_checks` (run with level 1), every gadget stretch passes `_roller_zone_checks` (portal: both mouths). `--smoke --only=N` passed locally for 1 and every touched level.

## Remaining (in order)
1. Verify CI green on the latest sha (see `docs/HANDOFF_NAGHI.md` for the workflow). If it is red, fix (max 2 attempts) or revert the offending GADGETS entry.
2. Look at the CI screenshots: `02c_world_card.png` (the longer «ویژه» line must not overflow), `05_victory.png`, `01n_nowruz_menu.png`, `02d_nowruz_level.png`. Optionally add a screenshot of one gadget level for the festival.
3. Owner playtest on a real phone of the new gadgets (difficulty: lantern period, spear rhythm, belt speed ±130–140 px/s, pad launch 1.4× jump). Tune only data in `scripts/levelN.gd` / constants in `scripts/gadget.gd`.
4. Festival submission package (`docs/FESTIVAL_SUBMISSION.md`): owner picks screenshots, records a 30–60 s trailer on a real phone, owner tests the APK on a phone.
5. Owner decisions: drop armeabi-v7a (~22 MB smaller APK)? Jacket for the whole Azerbaijan world? Nowruz عیدی amount?
6. Post-festival: real Adivery/Poolakey SDKs (needs App IDs + INTERNET/gradle approval), release keystore via GitHub Secrets, Cafe Bazaar upload.

## Exact files
`scripts/gadget.gd` (new mechanics), `scripts/level.gd` (GADGETS var, spawn, tick), `scripts/level{11,12,13,14,15,16,18,19,20,22,23,25,26,27,28,30,32,34,36,38,40,41,42,44,45,46,48,49}.gd` (GADGETS + hints), `scripts/story.gd` (`MECH_LINES`), `tests/smoke.gd` (`_v15_checks`, `_roller_zone_checks`), `docs/HANDOFF_NAGHI.md`.

## How to test
`godot --headless --path . --import` once; `godot --headless --path . -- --smoke --only=N` (level N checks + bot; 0 moves, 98 order, 99 shop); `--smoke --part=checks` (~15–25 min, everything but the bots). Level 1's bot run also runs `_v15_checks` (rollers + gadgets). CI `.github/workflows/build.yml` runs the full smoke, xvfb screenshots and the debug APK (~40–60 min).
