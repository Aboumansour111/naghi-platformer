# NEXT PROMPT — «معمولیِ دونده» (naghi-platformer)

**HARD DEADLINE: the game must be ready for submission to the Iran Video Game Festival (جشنوارهٔ بازی‌های ویدئویی ایران) by Saturday 2026-12-26 (5 Dey 1405).** Prioritise a stable, polished build and the submission package over new features.

You are continuing the Godot 4.3-stable (GL Compatibility) Android platformer «معمولیِ دونده». Repo: GitHub `Aboumansour111/naghi-platformer`, branch `main`. Check the latest sha on main first. Read `docs/HANDOFF_NAGHI.md` (Persian summary + English HANDOFF PROMPT with the code map, test commands and CI) before changing anything.

## Rules (do not break)
- Do not change base movement values (speed/jump/gravity), the camera, music files or how music plays, `CHASER_SLOWER=50`, or the «پلنگ مازندران» lines.
- No INTERNET permission, no gradle build, no version/versionCode/signing/package changes.
- Keep 51 levels, 12 worlds, 3 free worlds. Coins never buy outfits. Azerbaijan world default outfit stays «everyday» (levels 16–18 set `ICE_COLD = false` so their new ice does not switch to the jacket).
- Owner approved (2026-12-18) additive physics/mechanics changes (new data-driven mechanics), juice, climaxes, 3-goal objectives, souvenirs and a Nowruz event.
- Persian commit messages; tests + CI green; stop after 2 failed CI fixes for one change and report; APK growth only from new art offset by savings; never claim phone testing.
- Update `docs/HANDOFF_NAGHI.md` with what you change.

## Done on 2026-12-18 (phase B)
1. New mechanic ROLLERS: `scripts/roller.gd` + `ROLLERS` in `scripts/level.gd` (FINAL coordinates after the remix stretch; not shifted by `_apply_ext`). World 1 watermelons (levels 1, 2, 4, 5, 6; intro hint in level 1), world 2 lorry tyres (8, 9, 10, 29; hint in 8). Side = 1 heart, landing on it = bounce. Smoke `_roller_zone_checks` keeps every stretch on one ground segment with no solids.
2. Snow world: ICE patches in all Azerbaijan levels (15 had them; 16, 17, 18 added).
3. End-of-world climax: level 31 goose stampede, level 33 ram chase (parked CHASERS before the goal); every other world already ended with a boss/chase. `_world_end_party()` fireworks + toast on each world's last level (smoke checks only last levels throw it).
4. World intro card shows the world's mechanic (`MECH_LINES` in `scripts/story.gd`).
5. Three goal chips (all coins / under par / no hit) on the victory screen and pause menu (`hud.objectives_row`), from saved record bits. Star maths/economy unchanged.
6. World 1 souvenir «بستهٔ چای شمال» in level 4 (`assets/sprites/souvenir_tea.png`); `SOUVENIR_TOTAL` = 39; every world has one.
7. Nowruz event (device date 20 Mar–2 Apr, clock-rollback guard): menu ribbon `NowruzRibbon`, petals in levels, once-per-year «عیدی» `NOWRUZ_EIDI` = 2 tickets (`Game.nowruz_active()`, `Game.claim_nowruz_eidi()`, save key `economy/nowruz_year`). Screenshot test `01n_nowruz_menu`, `02d_nowruz_level`.

## Remaining (in order)
1. Verify CI green on the latest sha and look at the CI screenshots (`05_victory.png` goal chips, `02c_world_card.png` mechanic line, `01n_nowruz_menu.png`, `02d_nowruz_level.png`). Fix layout if the victory panel or pause panel overflows.
2. Optional, if time allows: give worlds 3–12 one more fresh mechanic each (they already have signatures: balloons, cork blasters, dash, underwater, low gravity, quicksand, pigeons/bike, columns/swings, ropes). Keep it data-driven and re-run `--smoke --only=N` for each touched level.
3. Festival submission package (`docs/FESTIVAL_SUBMISSION.md`): owner picks screenshots, records a 30–60 s trailer on a real phone, owner tests the APK on a phone.
4. Owner decisions: drop armeabi-v7a (~22 MB smaller APK)? Jacket for the whole Azerbaijan world? Nowruz عیدی amount?
5. Post-festival: real Adivery/Poolakey SDKs (needs App IDs + INTERNET/gradle approval), release keystore via GitHub Secrets, Cafe Bazaar upload.

## How to test
`godot --headless --path . --import` once; `godot --headless --path . -- --smoke --only=N` (level N checks + bot; 0 moves, 98 order, 99 shop); `--smoke --part=checks` (~15–25 min, everything but the bots). Level 1's bot run also runs the v0.15 checks (`_v15_checks`). CI `.github/workflows/build.yml` runs the full smoke, xvfb screenshots and the debug APK (~40–60 min).
