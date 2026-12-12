# Naghi Mamooli (نقی معمولی) — Game Idea & Design

## Pitch
A warm, funny 2D side-scrolling platformer in the spirit of classic Super Mario, set in a
green Mazandaran village at sunset. The hero **Naghi** — curly grey-black hair, thick
eyebrows, a big dark mustache, slim athletic build, red wrestling singlet with
"N.Mamooli" on the chest and black wrestling shoes — runs, jumps and stomps his way to Arastoo's camper bus
(the goal of every level since v0.1.3c; it was a blue pickup truck before).
The display name will change (owner picks a new one) and the look/catchphrases will move a little
further away from the TV series.

## Look (approved)
- Painted, semi-realistic stylized cartoon; warm sunset light; premium mobile look.
- NOT pixel art, NOT flat code-drawn shapes. All sprites are painted assets
  (generated with an image model from the owner's approved mockup + character reference,
  then cut out/trimmed/downscaled with Python/PIL).
- World: misty green hills, brick houses with rusty tin roofs, blue pickup, grassy dirt
  platforms, wooden crates, clay bricks, gold coins, glowing tea glass (استکان چای).

## Core loop (level 1, ~60–90 s)
- Run right, collect gold coins (76 in level 1), jump 5 pits (≈210–250 px; two have a floating platform).
- **Geese** patrol the ground: stomp from above to squash them (screen shake + bounce),
  touching them from the side costs a heart.
- **Sheep** stand on rock pillars: landing on a sheep's back is a super bounce to
  high coin lines ("گوسفند فنری").
- **Tea glass** power-up (چای قندپهلو): 8 s of golden glow, +30 % speed, +12 % jump,
  invincible — geese you touch get squashed.
- 3 hearts. Falling in a pit or a goose hit = −1 heart. Pit → respawn at last checkpoint.
- One checkpoint (signpost) mid-level.
- Goal: Arastoo's camper (levels 1–7; levels 8–10 end at other Iranian vehicles: Khavar, Scania, Peugeot Pars) → victory pose, confetti, result screen
  (coins x/total, time, 1–3 stars: finish / ≥75 % coins / no heart lost).

## Controls & feel
- Touch: ◀ ▶ bottom-left (slide between them), jump bottom-right, pause top-right.
  Keyboard for desktop testing: arrows/A-D, Space/W/Up, Esc/P.
- Variable jump height (release early = short hop), coyote time 0.1 s, jump buffer 0.13 s,
  separate rise/fall gravity, camera smoothing + look-ahead, 2-layer parallax.
- Juice: squash & stretch on jump/land, dust puffs while running, coin sparkle bursts,
  stomp shake, heart pop, toast messages, procedurally synthesized SFX + music loop.

## Tech
- Godot 4.3 (GDScript), GL Compatibility renderer, 1280×720 canvas_items/expand, landscape.
- Level is data-driven (tables at the top of `scripts/level.gd`).
- Offline, no ads, no internet permission (yet: see the release plan below). Package `ir.mamooli.naghi`,
  v0.8.0 (code 15). Adaptive launcher icon (transparent foreground + orange sunburst background, 432 px)
  and an orange boot splash since 74f9bb7.
- UI font: Vazirmatn (OFL) — Persian shaping/RTL via Godot's TextServerAdvanced.

## Audio (v0.1.1; the music was replaced in v0.1.3, see below; jump/coin SFX replaced in v0.3.0)
- (historical) Music was an ORIGINAL 38.4 s seamless 6/8 loop (dotted-quarter = 100 bpm, 32 bars) with a
  Mazandarani / northern-Iranian folk feel: bowed kamancheh-like lead (saw partials, delayed
  vibrato, slides), hammered santur-like arpeggios, dayereh/tombak-like dum/tak/jingle pattern.
  Dastgah Mahur on D with a middle section in Shur on D (mild koron Eb, -30 cents).
  It deliberately quotes no existing tune (not Mario, not the Paytakht theme, nothing else).
- SFX re-made so none resemble Mario's chiptune sounds: rubbery "boing" jump, santur
  double-strike coin (falling fifth), santur runs for power-up/checkpoint, kamancheh flourish victory.
- All produced by `tools/synth.py` (numpy + ffmpeg).

## Smoothness (v0.1.1)
- Physics interpolation on (60 ticks/s, jitter fix 0) so movement is smooth on 90/120 Hz phones;
  Camera2D follows on physics ticks; teleports call `reset_physics_interpolation()`.
- Geese: movement only in `_physics_process`; a per-frame procedural waddle (hop/sway/skew) is added
  to the 2 walk frames; overlap re-check only when the player is near.
- Coins: one loop animates only on-screen coins (was 76 always-running tweens).

## QA
- Headless smoke test + per-pit jump check + auto-play bot that finishes the level (~50–70 s game time) run in CI on every push.

## Level 2 "شالیزار" (rice paddies) — v0.1.1
- `scripts/level2.gd` extends `level.gd` and only swaps the data tables in `_setup()` plus its own
  `_build_coins()`; scene `scenes/level2.tscn`. New background `assets/bg/bg_far_paddy.jpg` (only new image).
- Design (classic platformer patterns, original content; aim = flow and "one more try", not difficulty):
  teach-then-test golden coin bricks (bump from below) and mud (slows Naghi to 55%) on safe ground first;
  coin trails that show the rhythm of rising platform steps; risk-reward coin arcs over all 5 pits;
  two hidden bonus blocks (faint shimmer hint, +5/+8 coins); a secret high "sky path" reached by the
  sheep bounce that skips the muddy ground route; crate "pipes" with geese between them; tea then a goose
  parade; brick pyramid; stair-step climb with a jump-off coin trail before the truck.
  Rule learned: never put bricks over a pit run-up (a head bump kills the jump) - keep >=150 px clear.
- New generic mechanics in `level.gd` (usable by any level): `COIN_BRICKS`, `SECRETS`, `MUD` tables.
- Progress: `Game.unlocked` saved in `user://progress.cfg`; victory screen shows "مرحلهٔ بعد" when a next
  level exists; main menu shows a "مرحلهٔ ۲" button once unlocked.

Status: level 2 complete, CI green (bot finishes both levels).

## Review fixes (v0.1.1)
- Best result per level (stars, best time, most coins) in `user://progress.cfg`; shown on the victory
  panel ("رکورد تازه!" when improved) and under the level buttons in the main menu.
- Naghi's real catchphrases (verified list only), as text toasts, no actor audio: «ایشه!» when hit,
  «مگه میشه؟ مگه داریم؟» when falling into a pit and as the game-over title, «فقط بذارین برم من!» retry
  button, «فدایی داری» at the checkpoint and as the 3-star victory title, «من نوکرتم» on tea and as the
  1–2-star victory title, «رو به رشدی؟» in the combo toast. On a 3-star win the crowd cheers
  «پلنگ مازندران، معمولیِ قهرمان!» as a toast (others say it about Naghi in the series, not his own line).
  The game keeps its current name (no rename).
- Stomp combo: geese stomped without touching the ground; the 2nd pays 2 bonus coins, the 3rd 3, ...
  with a «کمبو ×n» toast (bonus coins can push the count above the level total).
- Display name in one place: `application/config/name` (menu title via `Game.title()`; Android label
  falls back to it because `package/name` is empty). Version label reads `application/config/version`.
- Short haptics (`Game.buzz`) on stomp (40 ms) and hurt (120 ms); VIBRATE permission enabled.

## v0.1.2 — owner phone test: "music sounds bad, geese still laggy" + two external reviews
### Music (tools/synth.py, same original melody/mode: Mahur on D, Shur middle with koron Eb)
- Lead: harmonics 1–5 (rolloff 0.85) + warm sine body at the fundamental, 2-pole lowpass 1.8 kHz,
  lead volume 0.25; bow noise, santur hammer, tak and jingle low-passed (nothing harsh above ~8 kHz).
- Real bass: soft triangle-ish sine 49–73 Hz on each bar's chord root (root/fifth, walk on every 4th bar), vol 0.25.
- Schroeder reverb (4 damped combs + 2 allpass, ~15 % wet), computed on the loop tiled 3× so the tail is loop-correct.
- 76.8 s loop = two passes: A1 A2 B A3 | A1 (drop: lead+bass+soft dum) A2 **B2 (new Shur phrase)** A3 (build,
  pickup into the loop start). 6 rotating dayereh patterns + 4 different fill types every 4th bar, per-bar energy/master envelope.
- Seam: notes placed with wrap=False; tails past the end are faded and crossfaded onto the start.
- 44.1 kHz stereo (santur right + 11 ms Haas, jingle left, lead 7 ms Haas), Vorbis q=4 (~1 MB).
- Analysis (`tools/analyze_music.py`, magnitude-spectrum metrics, 44.1 kHz):
  before: 38.4 s, peak 0.65, centroid 1963 Hz (review measured 2126), 1–2.6 kHz share 23.9 %, bass 20–120 Hz 7.3 %, seam RMS ratio 2.33;
  after: 76.8 s, peak 0.86, 0 clipped, centroid 1681 Hz, 1–2.6 kHz 10.3 %, bass 29.2 %, seam ratio 1.03.
- Game: music on/off + SFX on/off (main menu top-left and pause menu), saved in `user://progress.cfg [settings]`;
  menu music at −15 dB vs −9 dB in levels; music ducks ~4 dB under each SFX.
### Geese smoothness
- Goose hop/sway/squash and the honk squash are computed on physics ticks; the sprite now INHERITS physics
  interpolation (nothing fights it between ticks). No per-honk tween any more (timer-driven offset).
- Wake at 2000 px / sleep at 2300 px (hysteresis) instead of a hard 1500 px switch, so geese are walking before
  they scroll into view; `reset_physics_interpolation()` on wake.
- Coins: sorted by x once; the animation loop binary-searches the camera window instead of scanning all coins.
- Debug: long-press the pause button (≥ 0.8 s) toggles an FPS / frame-time overlay (hidden by default, remembered).
### Bugs
- Combo bonus coins are tracked separately (`bonus_coins`), shown as "+n جایزه" and on the victory screen;
  collected coins never exceed the total and the 75 % star threshold uses collected coins only.
- Catchphrase order everywhere: «مگه میشه؟ مگه داریم؟».
- Menu subtitle shows both levels once level 2 is unlocked. README updated (0.1.2, 2 levels, artifact name).
- Victory screen delay is a tween bound to the level node + `is_instance_valid(hud)` guard.
- Secret block: physics body is added with call_deferred (removed "flushing queries" errors).
- Smoke test covers settings save/restore, combo bonus not counted/not exceeding total, geese awake before on-screen,
  coin window, sound toggles present.

## v0.1.3 — owner phone test: "Naghi himself lags, geese jitter at pit edges, replace the music"
### Geese at pit edges (scripts/goose.gd, level.gd)
- Cause: the ledge RayCast flipped over several ticks at a pit edge, so the goose turned back and forth.
- Fix: the ray probes 46 px ahead of the feet (`RAY_AHEAD`) and is force-updated after each move; a turn
  nudges the body 4 px back; no new turn for 0.25 s; and a goose never turns twice within 1.05 s
  (`MIN_TURN_GAP`: in a narrow pen it stands still until it may turn).
- Every table goose gets patrol bounds (`patrol_min/max`): its ground segment minus 70 px, cut by the
  nearest crate stack/pillar (+45 px), so it turns before any pit edge or obstacle. `GEESE` entries may also
  be `[x, min_x, max_x]`. Geese spawned against a crate are moved inside their range.
- Wall turns only count for a wall the goose walks INTO (`get_wall_normal()`).
- Smoke test: an unbounded goose walked into a real pit edge turns exactly once and does not fall; every
  goose's turn log is checked after each bot run (max turns in any 1 s window = 1).
### Naghi smoothness (scripts/player.gd)
- Body moves only in `_physics_process` (physics interpolation on). Everything visual runs per render frame
  in `_process`: squash & stretch is an ease-out-back computed per frame (no idle-time tween on an
  interpolated node), idle breathing, and the run cycle. `visual` + `sprite` have interpolation OFF so they
  never fight the body's interpolation.
- Run cycle: frame index follows DISTANCE run (`RUN_STRIDE` 150 px per 4-frame cycle) + a soft procedural
  bob/lean/squash between the 3 painted frames.
- Camera: top-level Camera2D, Godot smoothing OFF, process IDLE, interpolation OFF; it follows the body's
  interpolated position (lerp of the last two physics positions by `Engine.get_physics_interpolation_fraction()`;
  4.3 has no 2D `get_global_transform_interpolated`) with frame-rate-independent exponential smoothing
  (`CAM_SMOOTH` 7, look-ahead +140/−60 eased) — exactly one follower. Teleports snap (`snap_camera()`).
- FPS / frame-time overlay: long-press pause (from 0.1.2).
### Music (tools/folk_music.py)
- New original melody in the idiom of old anonymous Mazandarani melodic types (Amiri/Katuli contour),
  Shur on D (koron E), 6/8 at 92 bpm, 48 bars = 62.6 s loop: intro | A laleva | A kamancheh | B both |
  C call-and-response | A tutti | outro.
- Real CC0 instrument samples (Freesound): ney/laleva (aliaref 580759), kamancheh (mrsjones 365184),
  frame drum dum/tak (cabled_mess 345636, HarpDave 518943, subax 548258); dotar = Karplus-Strong pluck.
  Sustained notes = period-aligned seamless loops re-pitched with glide + delayed vibrato. Credits:
  assets/audio/LICENSE-music.txt and the new «درباره» (About) panel in the main menu.
- Seamless: every note, drum and the reverb wrap circularly around the loop end. High-pass 95 Hz (no phone
  boom), low-pass 6 kHz, soft-clip, peak 0.84, 0 clipped, 44.1 kHz stereo, Vorbis q4 (~0.9 MB).
- `tools/synth.py` now builds SFX only (old synth music only with `old-music`).

### Level 3 «بازار» (scripts/level3.gd + scenes/level3.tscn, LEVEL_COUNT = 3)
- Covered bazaar of a northern town; one new painted image `assets/bg/bg_far_bazaar.jpg` (mirrored to tile
  seamlessly); hills layer hidden (MID_TINT alpha 0); crates read as goods.
- New mechanics (generic tables in level.gd): `AWNINGS [cx, top]` striped shop awnings = one-way spring
  platforms (`player.spring_bounce(1.28)`, ~425 px rise), and `CARTS [x_from, x_to, top, secs]` hand carts =
  one-way AnimatableBody2D platforms on a physics tween (carry the hero).
- Teach-then-test: awning 1 + cart 1 on safe ground (coin column / coin line), then awning 2 lifts to a 12-coin
  sky path over pit 2, carts roll over pits 1, 3, 5 as the safe slow way. Sheep stall, brick pyramid + tea,
  two secret blocks, goose parade, stair climb + jump-off trail before the truck. 17 geese, 100 coins,
  checkpoint 5850. Unlocks after level 2; menu builds level buttons + records in a loop.
- Smoke: awning spring height, cart moves and carries the hero, last-level victory has no Next button,
  level 2 victory unlocks 3, brick rule (no brick within 150 px of any pit run-up) for all levels, bot reaches
  the truck in level 3. Crow enemy not built (budget).

### v0.1.3b — third review: "camera too high, music too sad"
- Camera: ground was exactly on the bottom screen edge (centre clamped to y 240 by limit_top −120, only
  ~28 px of ground visible, pit depth invisible). Now centre y = min(400, feet + 40), zoom 0.9 (view 800 px
  tall), limits top 0 / bottom 820: ground at ~72% of the screen. Soil is drawn under each ground segment and
  a dark gradient inside each pit so the lower view never shows sky colour.
- Music: the folk track (Shur, 92 bpm, long ney/kamancheh notes) read as sad. Replaced by the owner-supplied
  original sporty loop (144 bpm, D major, 4/4) from tools/music_src/, tamed by tools/tame_music.py (hi-hats
  −9 dB above 6.5 kHz: >8 kHz energy 42% → 9%; high-pass 75 Hz; circular filtering keeps the loop seamless).
  53.3 s (below the old 60 s target — owner's own track). Folk generator + CC0 samples kept in tools/.

### Daily challenge + streak (after v0.1.3b)
- Menu button «چالش روزانه» (top-left, pulses until today's is done) opens today's goal; one goal per calendar
  day, seeded by the date: a level among the unlocked ones and one of: ≥60/70/80% coins, finish under par
  (L1 2:00, L2 1:10, L3 1:50), or finish without losing a heart. Streak = days in a row with the goal met;
  survives until the end of the next day. Saved in progress.cfg [daily] last/streak. Victory panel shows the
  outcome. Smoke tests stability within a day, streak 1→2, no double count, reset after a missed day.

### v0.1.3c — owner feedback after playing 67b9ef2
- Goal vehicle: the truck became Arastoo's camper bus (from the series), assets/sprites/camper.png
  (generated, painted cartoon style, 405×210); menu shows it too.
- Naghi 15% bigger on screen: visual scale 0.8 → 0.92; hitbox kept r22/h118 (a bigger capsule made the
  level-1 bot fail at the crates before pit 3; a slightly smaller hitbox also feels forgiving).
- Anti-snag ("gets stuck on walls"): one collision box per crate stack / brick column (sprites unchanged) and
  player._unstick(): slide around ceiling corners, step up ledges ≤ 22 px, keep sliding down walls in the air.
- Risky section: crumbling plank bridge over a widened pit 4 in level 3 (CRUMBLES, shake 0.8 s → drop → back
  after 2.6 s); just keep running. Smoke checks hold/drop/return and a running crossing.
- Menu: title, tagline, pulsing big play button ("ادامه: مرحلهٔ n" when a new level is open), one row of
  level cards with 3 stars + best time each, locked cards grey; daily button top-left.
- Bot time cap raised to 240 s (the bot is clumsy at crate stacks right before pits; real-player pit jumps are
  checked separately).

## v0.2.0 — levels 4 to 7 built as one batch (design notes + sources: docs/LEVEL_DESIGN.md)
Each level = one new idea taught on safe ground, tested, twisted with an older idea, then a short
finale (Hayashida's kishōtenketsu structure); 95–99 coins, 2 secrets, 1 risky high route, 3–4 checkpoints.
- Level 4 «جنگل هیرکانی»: hooded crow (scripts/crow.gd: sine glide at y≈400, 0.55 s hover-and-puff
  telegraph, dive at where Naghi was, climb back; stomp from above knocks it out, counts in combos) +
  crumbling plank bridges; risky high plank route over pit 4.
- Level 5 «ساحل خزر»: PIT_WATER sea, WAVES (foam crest rolls right-to-left over wet sand; hurts only on
  the sand, jump it), BOATS (moving decks flush with the sand, bobbing hull, reach 20 px past the shore).
- Level 6 «جادهٔ چالوس، شب»: NIGHT tint, ROCKS on a rhythm (growing shadow 0.8 s → drop → rubble), TUNNELS
  (dark back wall, low solid ceiling, lamps), TIMED lantern run (16 s; failing costs no heart, instant
  restart at the mouth), river ferry under risky high planks.
- Level 7 «تهران»: every mechanic once (awnings, crows, rocks, scaffolding crumble bridge, cart, a 7 s
  underpass run), then the big goose (scripts/boss_goose.gd: 2.3x, walk / honk / charge / dizzy, 3 stomps,
  sulks off, the crate gate to the camper drops).
- Engine (level.gd): CROWS, CHECKPOINTS (respawn only moves forward), PIT_WATER, WAVES, BOATS, ROCKS,
  TUNNELS, TIMED, NIGHT, BOSS tables. Menu: level cards in a 4-per-row grid, Game.LEVEL_NAMES.
- Art: crow (3 frames) and 4 far backgrounds (2560×860, seamless) made with the image model on chroma green,
  keyed + despilled; no real actors, no text.
- Smoke: per-level direct tests of each new mechanic, every jumpable pit, bot to the camper for all 7
  levels (waits for boats/carts), BOT SUMMARY line, `--only=N` dev flag. CI smoke timeout 720 s.
- Bot (time / coins / falls): L4 42 s 59/99 2 · L5 96 s 64/95 8 · L6 59 s 49/96 3 · L7 46 s 47/95 0.
- Fixes found while testing: sheep bounces landed in pits (pillars moved), boat decks raised 44 px made
  players overshoot into the sea (now flush), crow stomp missed at fall speed (one-tick tolerance), crow
  was bigger than a goose (−25%), an empty saved best entry crashed the menu.
- CI can also export a release APK signed with the owner's keystore from GitHub Secrets (README).

## v0.3.0 — world 2 "the road" (levels 8–10), warp pipes, new SFX (owner request 2026-12-09)
Owner: "make several levels at once; the goal shouldn't always be the bus - sometimes a Peugeot Pars,
a Scania truck, a Khavar, Iranian cars; add new abilities so levels differ clearly; add Mario-like pipes
you go down into for coins and a reward."
- **Goal vehicles:** `GOAL_SPRITE` per level. 8 → blue Khavar (watermelons), 9 → red Scania with a painted
  trailer, 10 → white Peugeot Pars (`assets/sprites/goal_*.png`, generated, front faces left like the camper).
- **Warp pipes** (`PIPES = [[x, bonus_coins]]`): painted teal iron water main (not Mario green). Standing on it
  shows a ⬇ touch button (`hud.btn_down`, action `move_down`, keys S / Down); you slide into a hidden brick
  cellar built right of `LEVEL_END` (camera limits switch). Cellar: ~20 **bonus** coins (never part of the
  total / 75 % star) + a cinnamon tea = +1 heart (or +5 bonus if full). Exit pipe → back beside the entry.
- **Wind** (`WINDS = [[x0, x1, px_s, period, phase]]`): gusts for 55 % of each period, streaks + windsocks,
  warning 0.6 s early. `player.wind` shifts the target speed. Rule: never a pit inside a wind zone.
- **Oil slicks** (`OIL`): `player.grip` 0.12 on the ground → you slide.
- **Traffic** (`TRAFFIC = [[x_start, x_end, secs, sprite, delay]]`): a car drives right → left; side hurts,
  roof is a one-way ride. Hidden and not solid while waiting at its start (it once blocked a pit jump).
- **Lifts** (`LIFTS = [[x, low, high, secs]]`): yellow construction elevators to optional high coin routes.
- Level 8 «جادهٔ هراز» (wind: headwind teach → +geese/rock → tailwind under crows → long headwind + rocks).
  Level 9 «کویر» (oil teach → a Pars drives at you → oil + traffic → cellar). Level 10 «اتوبان» (lifts, then
  wind / traffic / oil once each). New far backgrounds `bg_far_haraz / desert / site.jpg`.
- SFX: coin = two-note bell "ting-ting" (A6 → C#7), jump = light airy upward hop; coins taken within 450 ms
  chime higher (+6 % per coin, max 6). Icon 192 got rounded squircle corners (some launchers show it unmasked).
- Menu: 10 levels = two rows of 5. Smoke: `_level8/9/10_checks` (headwind slows, pipe round trip, cellar coins
  are bonus, oil slide, car drives, lift carries) + pits + bot for every level.
- Lesson: a new level script must reset every table it doesn't use (`PILLARS` from level 1 leaked into 8 and 10
  and blocked two pit jumps).

## project.godot explained
`project.godot` is the engine configuration file Godot reads first (INI style, `config_version=5` = Godot 4).
- `[application]`: `config/name` is the ONLY place the display name lives (menu title via `Game.title()`,
  Android label because `package/name` in export_presets.cfg is empty). `config/version` feeds the menu's
  version label. `run/main_scene` = the main menu. `boot_splash/*` = the orange splash Godot shows while
  loading (`bg_color` orange, `image` assets/ui/splash.png, not full-size, filtered). `config/icon` = desktop/editor icon.
- `[autoload]`: `Game` (scripts/game.gd) is a global singleton: progress, levels, audio, UI helpers, test hooks.
- `[display]`: 1280×720 design size, `canvas_items` + `expand` stretch (wider phones see more, nothing is cut),
  `orientation=4` = sensor landscape, vsync on.
- `[gui]`: default font Vazirmatn Bold (Persian shaping); `[internationalization]` bundles the ICU data
  TextServerAdvanced needs for RTL/Persian on Android.
- `[input_devices]`: mouse clicks emulate touch so desktop testing works with the touch buttons.
- `[physics]`: 60 ticks/s, at most 4 catch-up steps per frame, jitter fix off and physics interpolation on
  (smooth motion on 90/120 Hz screens, see v0.1.1–0.1.3 notes).
- `[rendering]`: GL Compatibility renderer on desktop and mobile (widest Android support), ETC2/ASTC
  texture compression for Android, linear texture filter, sky-blue clear colour.

## Release plan (approved by the owner; content done, store steps not yet)
- First release: 22 levels in six worlds (North+Tehran, Road, Turkey, Syria, Azerbaijan since v0.6.0, Khuzestan since v0.7.0) — content is done; owner decides at release whether Syria ships in 1.0 or an update. Price/IAP decided last (owner, 2026-12-09).
  22 levels exist (v0.7.0): 1–7 north + Tehran, 8–10 the road, 11–12 Turkey, 13–14 Syria, 15–18 Azerbaijan, 19–22 Khuzestan. Still to do: name, IAP gate, store listing.
- Monetisation: levels 1–4 free; one in-app purchase (Cafe Bazaar / Myket) unlocks the whole game; an optional
  rewarded ad (Tapsell) for an extra heart. Never a forced ad.
- New name + a professional Persian wordmark logo for the menu and splash (name from the owner).
- Release APK needs the signing Secrets (RELEASE_KEYSTORE_BASE64/USER/PASSWORD), not set yet.

## Future ideas (not built yet)
- Real-phone feedback pass for levels 4–7 (crow dive fairness, level-5 boats/waves, 16 s tunnel, boss difficulty).
- Collectible "junk treasures" (گنج‌های خرت‌وپرت) for worlds 1–2 (Turkey has souvenirs), a wedding / rooftops level,
  a rival باجناق boss, a wrestling-move special (grab & throw a goose), more run frames for Naghi.
- Done since this list was first written: save progress, level select, sound/music toggles, haptics, crow enemy, boss, third enemy (gull), levels 8–12, souvenirs.


## v0.4.0 — world 3 "Turkey" (levels 11–12), seagulls, balloons, souvenirs (owner request 2026-12-09)
- Owner: «نقی ترکیه هم بره»، «مرحله اضافه کن با قابلیت‌های جدید»، «اعتیادآور باشه»؛ for phone testing all levels open (`Game.UNLOCK_ALL_FOR_TESTING = true`, menu only; **set false before store release**).
- Level 11 «استانبول»: SEAGULL (`scripts/gull.gd`, extends crow) = third enemy. Telegraph (squawk + puff 0.7 s) then a FLAT strafe at head height (600 px/s, 1100 px), climbs home; stompable. Ferries over the Bosphorus (PIT_WATER + BOATS). Goal: Iranian tour bus (`goal_tourbus.png`).
- Level 12 «کاپادوکیا»: HOT-AIR BALLOONS (`BALLOONS [x, top_low, top_high]`): stand in the basket -> burner on, rises 130 px/s; off -> sinks 60 px/s. They lead to optional high shelves (coins, tea, souvenir). Gusts + crows + gulls below. Goal: cream Paykan with a carpet on the roof.
- Collection hook: one hidden SOUVENIR per Turkey level (`SOUVENIR [x, y, sprite, name]`), saved forever in `progress.cfg [souvenirs]`; menu shows «سوغاتی: n از ۲»; a collected one stays visible but faded.
- Bug fixed (v0.3.1, 9469899): pressed into a crate/wall the anim flipped run/idle every tick (requested vx 0 <-> 46) = the visible "hop/lag" at obstacles. Anim, run cycle and run dust now use `get_real_velocity()`.
- Menu (at v0.4.0): the level cards sat in two rows of 6 in the main menu; hint text no longer says "Aristo's bus". Superseded: since v0.5.1 levels live on a separate painted level-select page per world (`scripts/level_select.gd`), and since v0.5.2 you swipe between the world pages (see v0.5.2).
- Not yet phone-tested: gull strafe fairness, balloon feel.


## v0.5.0 — world 4 "Syria" (levels 13–14): chase + cork blaster (owner request 2026-12-09)
- Owner: «یه فصل پایتخت تو سوریه بود... داعشی‌ها دنبالشن... برای فصل‌های پیشرفته‌تر سلاح و تیراندازی».
- Tone rule (store safety): cartoon henchmen in plain black, goofy faces; NO flags, symbols, writing or religious signs; no blood; knocked-out = dizzy stars. The blaster shoots CORKS.
- `scripts/goon.gd`: mode "chase" (wakes when you pass x_trigger, runs 320 px/s vs Naghi 390; stomp/shot = dizzy 3 s then up again; if you fall and respawn behind it, it is put 650 px behind you) and mode "shoot" (aims 0.6 s with a squash telegraph, fires a slow cork at hip height 330 px/s; stomp/shot = out for good).
- Blaster: `BLASTERS [x, y]` pickups (+12 corks); HUD fire button (also F / X / J) only while ammo > 0; a cork flies 900 px the way Naghi faces and knocks out henchmen, crows and gulls (not geese).
- Level 13 «حلب» (chase + guards, goal Peugeot Pars), Level 14 «تدمر» (blaster, guards, armed chase, goal blue Zamyad pickup).
- Not phone-tested: chase pressure, fire-button position (left of jump).

## v0.5.1 — owner phone feedback + review 8 (2026-12-09)
- Owner: run animation looked like legs barely move -> new 6-pose run cycle (hero_run1..6), frame follows distance (RUN_STRIDE 190).
- Owner: levels dumped in the middle of the menu -> separate painted level-select (`scripts/level_select.gd`): one page per world with its own backdrop, medallions on a dotted road (right-to-left), stars + best time, lock, pulsing next level, arrows + page dots. Main menu now has a «مراحل» button. Best times are visible again (review 8 item 1).
- Owner liked the shooting.

## v0.5.2 (versionCode 10) — run cycle, swipeable level select, cork pop (owner-approved plan, 2026-12-09)
- Run: 8 painted frames `hero_run1..8` (contact, down, passing, up, then the same four again), same N.Mamooli design.
  Generated from the existing hero sprites as references, green-keyed, sliced and normalised (170x200 canvas,
  head width ~38 px like the idle sprite, lowest foot pixel on row 199, torso centre x=88). `player.gd`: 8-frame
  anim, `frame = int(_run_phase * 8) % 8`, `RUN_STRIDE 172` (measured planted-foot travel ~22 px/frame x 8 x the
  0.92 sprite scale; the plan's 200-230 guess would make the feet slide), bob 2 px, two steps per cycle.
  Smoke: a flat run must show all 8 frames. Caveat: frames 5-8 repeat the 1-4 leg order (near/far leg are not
  shaded differently), so it reads as a 4-pose cycle played twice with small variations.
- Level select (`scripts/level_select.gd`): the big arrow buttons are gone. Swipe right-to-left (finger moves left) =
  next world, sliding in from the right (0.3 s cubic ease-out); left-to-right = previous; rubber band + snap back
  at the first/last world; the page follows the finger. A press becomes a swipe after 25 px of horizontal travel;
  from then on the medal under the finger does not open (`_dragging` flag checked in the pressed handler, buttons
  fire on release). Small round page dots (drawn circles with a thin anti-aliased rim) that jump to a world when tapped; a
  small semi-transparent pulsing chevron at the right edge (and a fainter one at the left) that also flips.
- Layout is computed from the viewport size: medals keep >= 40 px from the chevrons and the screen edges, labels
  (name, stars, best time) end >= 24 px above the dots, the banner never overlaps medals; level names shrink
  (28 -> 20 px) before neighbours would overlap. `layout_rects()` + smoke check every world at 1280x720,
  1560x720 (19.5:9), 1600x720 (20:9), 1280x960 (4:3). Label rects are the visible text ("ink") rects, not the
  padded Label line box. Smoke also injects mouse drags/taps: a drag across a medal must not open it, a tap must.
- Cork blaster: own sound `assets/audio/cork_pop.ogg` (`tools/synth.py cork`): ~120 ms, pitch-dropping click,
  resonant "thoop" (700 -> 260 Hz) and a little air hiss; original synthesis. Player shots play it at pitch 1.0,
  the guards' corks at 0.82 and quieter.
- Not phone-tested (تست گوشی نشده): swipe feel on a real touchscreen, chevron/dot tap size, run cycle at 60/120 Hz,
  cork pop on a phone speaker.



## v0.6.0 (versionCode 11) — world 5 "Azerbaijan" (levels 15–18), owner-approved 2026-12-09
- Infra: new enemy MOUNTAIN RAM (`scripts/ram.gd`): trots its patch; when Naghi is in front of it on the same
  level it telegraphs 0.8 s (head down, hoof scrape, breath puff, tremble, low thud) then charges at 560 px/s
  along the ground to the end of its patch, then rests 0.9 s. Never leaves its patch (never falls in a pit);
  stomp = dizzy stars and it trots off; the cork blaster also knocks it out. Boss `scripts/boss_ram.gd`
  (old ram of Babak castle: 0.9 s scrape telegraph, charge, dazed after hitting the courtyard wall, 3 stomps).
- New level.gd tables: ICE (grip 0.14), GEYSERS (0.9 s steam warning, 1.1 s column, launch −1700 ≈ 570 px,
  never hurts), CHANDELIERS (pendulum, crown = one-way platform), CARPETS (rolled carpet ferry, in the "carts"
  group so the bot rides it), RAMS, STONE_WALLS (one collision box per wall/step/rampart), CRATE_TEX,
  GROUND_TINT, SNOW, CAM_TOP/SKY_TOP (camera may climb above y = 0), BOSS_SCRIPT, BOSS_GATE_TEX.
  `Game.SOUVENIR_TOTAL` replaces the hard-coded "of 2".
- Art (image model on chroma green, keyed + sliced in Python, same painted style): ram walk/charge/dizzy
  (painted facing right), carpet roll, chandelier, geyser vent, ice block, stone block, four souvenirs, four
  far backgrounds (sabalan / sarein / tabriz / babak, 860 px tall, wrap seam cross-faded).
- Level 15 «سبلان»: ice (teach on safe flat ground, then under a ram, then right after a pit landing), the
  first ram alone on a snowfield under a "jump over it" coin arc, snow cap (`SNOW`), ice-block stacks
  (`CRATE_TEX`), souvenir Sabalan honey, goal Paykan. Backdrops: Sabalan with its crater lake + Kandovan cliff
  houses, cross-fading (new `FAR_BG2 = [x, path]`, 1400 px of camera travel) into Lake Urmia's salt-white shore
  (turquoise/pink water, flamingos, causeway bridge). Ice grip tuned 0.22 -> 0.14 (stop distance 104 -> 166 px;
  snow 20 px). Bot: 76 s, 42/85 coins, 4 falls.
- Owner rule for world 5: every level shows recognizable local sights (cartoon, no writing/flags/religious buildings).
- Level 16 «سرعین»: hot-spring geysers - teach on flat ground with a coin column, then a 4-block stone wall
  (384 px, higher than a jump) passable only on its geyser (wait for the steam), a geyser to a high shelf + a
  second wall, two out-of-step geysers to the hidden ledge with the Sarein towel. 3 rams, a crow; goal Khavar.
  Backdrop: Sarein's terraced hot-spring pools with steam, Sabalan behind. Smoke: steam >= 0.8 s before the
  eruption (0.92), launch 552 px without damage, wall crossed by holding right (1.4 s). Bot 53 s, 46/86, 1 fall.
  Lesson: end-of-level decor bricks must end before GOAL_X - 300 (the victory test places Naghi there).
- Level 17 «بازار تبریز»: rolled-carpet ferries (CARPETS, cart-like, teach on safe ground then two 450 px gaps)
  and swinging chandeliers (CHANDELIERS: teach over safe ground, high coin routes over pits, two up to the tea
  shelf, one to the hidden Tabriz qurabiya/chocolate). One ram in the carpet aisle; goal tour bus. Backdrop:
  El-Goli pavilion in its pool, cross-fading (FAR_BG2 at x 3600) into the bazaar's brick vaults/timches.
  Smoke: carpet moved 106 px in 0.9 s carrying Naghi, chandelier swing range 267 px with Naghi staying on its
  crown. Bot 37 s, 34/75, 0 falls (75 coins = the allowed minimum).
- Level 18 «قلعه بابک»: vertical climb - an 8-step stone staircase (STONE_WALLS, 96 px steps) to the rampart at
  y = -168, camera limit_top -700 (SKY_TOP fills above the far image), a ram on the rampart (`[x, min, max, y]`),
  two one-way ledges to the hidden Zanjan keepsake (a closed decorative knife in a glass display box - keepsake
  only, never usable). Then the courtyard boss «قوچ پیر قلعه» (boss_ram.gd): 0.9 s scrape, charge, dazed at the
  wall, 3 stomps -> the stone gate drops -> Arastoo's camper. Backdrop: Babak castle on its Arasbaran ridge.
  Smoke: solid rampart, camera above y 0, rampart ram, souvenir, boss telegraph + charge, 3 stomps (the test
  retries drops up to 8x because the boss charges fast; 4 needed), gate opens. Bot 77 s, 37/78, 2 falls.
- Level 15 look fix (from CI screenshots): the green summer village mid layer is hidden in the snow (MID_TINT
  alpha 0) and a new FAR_Y (default -140) is 0 for Sabalan so the summit crater lake stays in frame.
- Level select: world 5 «آذربایجان» (15-18, Sabalan backdrop) is the 5th swipe page. Smoke: safe-margin layout
  green for all 5 worlds at 16:9 / 19.5:9 / 20:9 / 4:3, chevrons reach the last world (no next chevron there),
  the last page dot jumps to world 5; new shots 01d_level_select_last_world and 51a_level16_eruption.
- Level 18 Zanjan touch (owner request): the first half crosses the Zanjan plain - backdrop `bg_far_zanjan.jpg`
  with the Soltaniyeh dome (cartoon turquoise dome + plain towers, no inscriptions/symbols), an old arched stone
  bridge (Mir Bahaeddin feel) and bazaar domes; Babak castle cross-fades in at x 6800 (FAR_BG2). FAR_Y 0 keeps
  the dome top in frame; the climb's sky fill now starts at FAR_Y.
- Release 0.6.0 / versionCode 11: project.godot, export_presets.cfg, CI artifact names, README (18 levels, 5 worlds).
  UNLOCK_ALL_FOR_TESTING still true (on purpose); no IAP. Not phone-tested: ice feel, ram charge fairness,
  geyser timing, chandelier jumps, ram boss difficulty, climb camera.

## v0.6.1 polish pass (graphics only, no gameplay change; owner-approved 2026-12-10)
- (a) Soft contact shadows (CI green, see commit): Effects.make_shadow() soft ellipse; Naghi's shadow is top_level and sits on the first solid floor under him (ray down on layer 1, shrinks/fades up to 420 px), goose/ram/goon carry one at the feet. Naghi and those enemies now draw at z_index 2 so the shadow shows over the ice/oil/mud (z 2, added earlier) and stone-wall (z 1) overlays. Next: (b) hide the green village mid layer.
- (b) The ghosted green Mazandaran village mid layer (bg_mid) is hidden (MID_TINT alpha 0) in levels 9, 12, 13, 14, 16, 18 (10, 11, 15, 17 already had it hidden). Next: (c) vignette.
- (c) Gentle vignette: level.gd _add_vignette() - CanvasLayer 5 (under the HUD) with a radial GradientTexture2D, clear in the middle, warm dark 30 % at the corners, mouse_filter IGNORE. Next: (d) level 18 climb sky.
- (d) Level 18 climb sky: level.gd _add_climb_sky() replaces the flat SKY_TOP fill above the far image (any level with CAM_TOP < 0) with a 3-stop evening gradient (deep blue on top -> soft lilac -> warm near the image top, which stays SKY_TOP-based so the seam is soft) and ~1 puffy cartoon cloud per 420 px (soft ellipses, seeded, slow sine drift). Next: (e) frame the level 18 boss screenshot.
- (e) Test only: tests/smoke.gd places Naghi 320 px from the ram boss (on the side toward the arena middle, invulnerable) and waits 3 frames before 60_level18_boss, so both are in frame. Next: (f) livelier geyser column.
- (f) Livelier geyser column (visual only; geyser_state, launch and timings unchanged): a brighter wobbling white core inside the 5 glows, every glow sways/breathes, the column shoots up in 0.22 s (scale y) when an eruption starts, plus a droplet spray off the top and a splash ring at the vent (CPUParticles2D 'Spray'/'Splash', emitting only while erupting). Next: release commit 0.6.1 / versionCode 12.
- Owner text change (separate commit): level 18's shown name «قلعه بابک» -> «ارسباران» (Game.LEVEL_NAMES[18], START_TOAST; the boss is still «قوچ پیر قلعه», the backdrop is still Babak castle) and world 5's shown title «آذربایجان» -> «آذربایجان ایران» (level_select WORLDS). Ids, saves, scene/script names and gameplay unchanged. The level-select banner title now shrinks its font (42 -> min 30) if it would not fit; smoke layout check asserts the title width fits the banner at 16:9 / 19.5:9 / 20:9 / 4:3 (widest title still 186 px narrower than its banner). Next: release commit 0.6.1 / versionCode 12.
- Release 0.6.1 / versionCode 12: project.godot, export_presets.cfg, CI artifact names (`naghi-0.6.1-debug-apk`), README.
  Graphics polish + the owner's text change only; no gameplay change. UNLOCK_ALL_FOR_TESTING still true; no IAP.
  Not phone-tested (headless smoke + CI software-GL screenshots only).

## Next: World 6 «خوزستان» (levels 19–22) — location chosen by the owner 2026-12-10, BUILT in v0.7.0
- Plains of Khuzestan, a different city per level (cartoon, no writing/flags/religious buildings or signs):
  Ahvaz (Karun river and its bridges), Shushtar (historic water mills and falls), Dezful (the old bridge),
  Masjed Soleyman (the first oil wells, gas flares), Abadan refinery, Khorramshahr / Arvand river palm groves.
  Four levels, so pick/merge e.g. 19 Ahvaz-Karun bridges, 20 Shushtar mills + Dezful bridge, 21 Masjed Soleyman
  oil fields/flares -> Abadan refinery, 22 Arvand palm groves (Khorramshahr) as the finale.
- New moves: WALL JUMP and a SHORT DASH (taught on safe ground first, like every mechanic).
- One DONKEY-RIDE chase level in the middle of the world (Naghi rides a donkey, auto-run chase).
- Then a coin shop (in-game coins only, never real money) as a separate release.
- Rules still in force: no brick above a pit run-up (>= 150 px), end decoration bricks before GOAL_X - 300,
  sheep column >= 700 px before a pit; each change its own commit; docs updated every commit.
- Owner addition (separate commit, landed right AFTER the 0.6.1 release commit because it arrived once that was already pushed): mid-game popups (hud.show_toast: «ایشه!», boss lines, souvenir/level toasts) use Lalezar (SIL OFL 1.1, cartoon Persian display font with full Arabic-script shaping; assets/fonts/Lalezar-Regular.ttf + OFL-Lalezar.txt), size 50 shrinking to >= 30 to fit, thicker outline (14) + soft drop shadow (3, 5), a pop-in (scale 0.45 -> 1 with overshoot + a small tilt that settles). The toast box now keeps a 6 % side safe margin. The game has no reduce-motion setting yet (if one is added, skip the pop/tilt there). Smoke (level 18 checks): the four longest lines fit the 1126 px box at 1280x720 and the box stays on screen. Next: release 0.6.2 / versionCode 13.
- Release 0.6.2 / versionCode 13: project.godot, export_presets.cfg, CI artifact names (naghi-0.6.2-debug-apk), README. = 0.6.1 + the Lalezar popup font. No gameplay change; UNLOCK_ALL_FOR_TESTING still true; no IAP; not phone-tested. Next: World 6 Khuzestan (section above), released as 0.7.0 / versionCode 14.

## v0.7 world 6 «خوزستان» — in progress
- Map proposed to the owner 2026-12-10 (waiting for approval before any level is built): 19 «اهواز» (Karun +
  bridges, teach the DASH), 20 «شوشتر و دزفول» (water mills/falls, teach the WALL JUMP, Dezful old bridge in the
  second half), 21 «مسجدسلیمان تا آبادان» (DONKEY-RIDE chase, auto-run, gas-flare hazard, oil-pipe platforms,
  refinery towers), 22 «اروند» (finale: palm trunks wall jumps + dash over irrigation canals, boss «گاومیش اروند»).
  Souvenirs proposed: Ahvaz falafel, palm-leaf basket, Khuzestan dates. Goals: Paykan, Khavar, Scania, camper.
- Infra commit (moves): `player.gd` DASH (action `dash`: Shift/K/C + a new HUD DashButton above jump, only in
  levels with `DASH = true`): 1000 px/s for 0.18 s (~180-200 px), gravity paused, the way Naghi faces or the held
  direction; any time on the ground, once per airtime (refilled by landing or touching a wall), 0.3 s cooldown,
  stops at a wall, jump out of a ground dash keeps 1.15x run speed; fading orange after-images, low "jump" sfx.
  WALL JUMP (levels with `WALL_JUMP = true`): in the air, `test_move` 3 px each side finds a wall (`wall_dir`);
  pressing into it caps the fall at 170 px/s (slide); jump = kick (±440, -1080) away + 0.16 s input lock.
  Both default OFF in `level.gd`, so levels 1-18 are unchanged. Smoke `_moves_checks` (also `--only=0`): no dash
  button / moves on level 1 by default; ground dash dx 203 / dy 0; one air dash per airtime, landing refills;
  wall detected, slide 170, wall jump rise 184 px and 92 px away; a ground jump is not a wall jump. Shots
  70_moves_dash, 71_moves_wall_jump. CI green (run 48425795438). Owner approved the map (2026-12-10).
- Owner request (separate commit): in world 6 only, Naghi wears a dark charcoal-navy suit, white shirt, yellow tie
  and black dress shoes. 13 frames `hero_suit_<idle|run1..8|jump|fall|hurt|victory>.png` repainted with the image
  model from the singlet frames (same poses), green-keyed and fitted to each original's bbox height/centre on the
  170x200 canvas (feet on row 199). `level.HERO_SKIN` ("" default, "suit" for levels 19-22) -> `player.skin_prefix()`.
  Run-cycle quirks untouched (same RUN_STRIDE 172). Smoke: level 1 keeps the singlet; all 13 suit frames are 170x200.
  Then matched to the owner's reference photo (separate commit): shirt recoloured light blue, jacket darker
  black-navy (pixel masks below the head; no repaint). Level 19 «اهواز» DONE: Karun bg (bg_far_ahvaz.jpg), suit, DASH on; dash teach line, 400 px river gaps
  that need jump + dash (smoke proves a plain jump falls short), boat ferry, gulls, falafel souvenir, Paykan.
  New generic HINTS [[x, text]] one-time popups. Bot dashes over wide no-boat gaps. Level 20 «شوشتر و دزفول» DONE: Shushtar falls bg, WALL_JUMP + DASH; new HANG_WALLS (masonry you walk
  under) + STONE_WALLS make wall-jump chimneys with a safe floor (CHIMNEYS data for bot/smoke); smoke proves
  plain jumps can't leave the chimney and wall jumps can; ram, crows, Dezful bridge dash gaps, basket souvenir,
  Khavar. Level 21 «مسجدسلیمان تا آبادان» DONE: oil-country bg, donkey ride (player.set_mount / AUTO_RUN: always
  runs right, sits on donkey, jump + dash only), CHASERS (2 geese + ram at 340 px/s, reset behind on respawn),
  FLARES [[x, period, phase]] (0.8 s sparks warning, 0.9 s short flame that hurts below GY-210, so a jump
  clears it), oil-pipe platforms, 3 dash gaps, no souvenir, Scania. Level 22 «اروند» DONE (world 6 finale): palm groves bg, WALL_TEX palm_trunk.png for trunk chimneys, dash
  canals, Arvand river boat, dates souvenir on the tall trunk, boss «گاومیش اروند» = boss_ram.gd with
  skin "buffalo" (BOSS_SKIN), palm-trunk gate, camper goal (goal_camper.png). World-6 page «خوزستان» in level select (smoke: last page reaches LEVEL_COUNT, no gaps).
  RELEASE 0.7.0 / versionCode 14. Next: the in-game coin shop (in-game coins only, never real money).

- v0.7.1: level 21 donkey ride fixed after the owner's test (legs were straight, donkey legs frozen): seated ride pose (hero_ride / hero_suit_ride, bent knee over the donkey's flank) + 4-frame gallop (donkey_run1..4) driven by distance, gallop bob shared by rider and donkey.
- v0.7.1: camera climbs on levels with high ledges (auto CAM_TOP = highest standable top − 460 when a top is above y 250; cam_lead 150 there so ground jumps keep the camera still). Owner saw Naghi leave the screen on top of the level-20/22 walls.
- v0.7.1 level 21 chasers, spelled out: they run at CHASER_SPEED = 390 − CHASER_SLOWER (50) = 340 px/s. A catch = −1 heart (+1.6 s invulnerable) and that chaser drops back CHASER_GAP = 520 px; never more than 720 px behind. Owner asked: keep 340 or soften to 320 (CHASER_SLOWER 70)?
- v0.7.1 docs cleanup: project description (22 levels, 6 worlds), bot table 15-22 in LEVEL_DESIGN.md, README full-smoke time (~12-13 min on arm64).
- v0.7.1 CI: smoke timeout 1200 -> 1800 s (22 levels were close to the limit).
- v0.7.1 level 5: boats 3/4 slower (2.8 s, 2.4 s); local bot falls 5 -> 3 (level 11: 1). Docking 70-80 px up the sand or slowing boat 1 made the bot worse here.
- v0.7.1: the sky above the backdrop on auto-CAM_TOP levels takes the image's own top colour + a 140 px fade band (no hard seam).

## v0.8 coin shop (in-game coins only, never real money)
- Wallet (Game.wallet) gains only coins above a level's old coin record; old saves start with the sum of their records. Shop screen from the main menu (scripts/shop.gd). Items in Game.SHOP_ITEMS, one commit each. Smoke `_shop_checks` (also `--only=99`).
- Shop item: extra heart (60 coins, consumable): used up automatically at the next level start, 4 hearts that level.
- Shop item: extra tea (40 coins, consumable): the next level starts with the tea power-up (8 s).
- Shop item: blue singlet outfit (150 coins): 14 recoloured frames hero_blue_*, chest lettering removed; worn via Game.outfit unless the level sets HERO_SKIN. Suit-for-all-levels waits for the owner's approval.
- RELEASE 0.8.0 / versionCode 15: project.godot, export_presets.cfg, CI artifact names (naghi-0.8.0-*), README. Full local smoke 22/22 OK (2026-12-10). Docs note: commits 4f7976e..b2be831 had overwritten IDEA.md and CONTINUE_PROMPT_FA.md with a single note; both restored from 7e37d7f plus every note since. Always APPEND to these files.

## v0.9.0 (versionCode 16, 2026-12-10): world 7 «هرمزگان» (sea) and world 8 «فضا» (moon, Mars)
Owner (2026-12-10): worlds must get more attractive and DIFFERENT, with different gameplay: tour every
province and region of Iran, then planets (solar system and beyond), under the sea and more. Each world
must bring a challenge that plays differently, not just new scenery.
- Engine: SEA (swimming: jump tap = stroke, slow sinking, leap out at the surface; air bar 10 s,
  air bubbles, jellyfish, urchins, currents; sea gaps have a sand bed at SEA_BED 1180, rock walls,
  an underwater painting behind the water, camera follows down). Space: GRAVITY_MUL (moon 0.4, Mars 0.6;
  jump height x1.45, much longer float), METEORS (red ring warning 1.1 s, then strike), ALIENS
  (hopping blobs, stomp), HELMET, GROUND_TEX / SOIL_COLOR per level.
- 23 «هرمز»: rainbow hills, lagoon teaches swimming, sea 2 with jellies/urchins, souvenir red soil, lenj goal.
- 24 «مرجان‌های کیش»: one long dive, rock roofs (air only from bubbles), helping and back currents,
  coral knolls, souvenir pearl.
- 25 «ماه»: low gravity craters 420-450 px, meteors, aliens, souvenir moon rock.
- 26 «مریخ»: gravity 0.6, red dust storms (wind zones, no crater inside a storm), meteors, aliens,
  mesa climb, souvenir Mars rock.
- Not tested on a phone. CI blocked by GitHub billing; APK built locally (see README).

### Roadmap: next worlds, each with its OWN mechanic (idea stage, owner picks the order)
- Kerman / Lut desert: quicksand (sink unless you keep hopping), sand-storm fog (short sight),
  kaluts as platforms, a qanat underground level (dark, lamp radius).
- Isfahan: swaying "shaking minaret" towers (platforms that sway), Zayandeh-rud bridges with timed water
  gates, pigeon towers (pigeons lift you a short way).
- Fars / Shiraz: a glide move (hold jump with a cloth), Persepolis-style ruins with rolling column
  drums (cartoon, no inscriptions or symbols).
- Gilan / Masuleh: the roofs are the streets (vertical town), rain makes roofs slippery.
- Sistan & Baluchestan: the 120-day wind (constant push), Chabahar mangroves, mud volcanoes (bouncy mud).
- Kurdistan / Kermanshah: Bisotun cliff climbing (ropes/ladders), Hawraman stepped village.
- Khorasan: saffron-field chase, turquoise mine cart ride (Neyshabur), Tous gardens.
- Space more: Saturn (rings = moving platforms), asteroids (jump between rocks), Jupiter storm.
- Sea more: Persian Gulf at night (bioluminescent dark water, light radius), a pearl-diver race.

## v0.10.0 (versionCode 17, 2026-12-11): world 9 «کرمان»
- Engine: QUICKSAND (slow + sinking; swallowed after 1.5 s without a jump = one heart; the sprite sinks),
  FOG (a sight circle: sand storm colour or black for the dark qanat; fades in/out over 300 px),
  ALIEN_TEX / ALIEN_HOP / ALIEN_STOMP (scorpions: walk, sting even from above - jump over, never on).
- 27 «کویر لوت»: quicksand teach, scorpions, kaluts, a sand storm (head wind + sight circle) with
  quicksand and a scorpion in it, pistachio souvenir. Sand ground (ground_sand.png).
- 28 «ماهان و قنات»: Shazdeh-style garden with water channels, a long dark qanat (tunnel + black sight
  circle, scorpions, water gaps), kolompeh souvenir, garden fountains (geysers) to a high coin path.

## v0.11 notes (2026-12-11)
- Play order is now a list (`Game.PLAY_ORDER`, display position -> level id); new levels take ids 29+ and slot into their world. Saves store the set of open ids (old numeric saves migrate with nothing lost).
- Level 29 "Manjil" (road world, 4th): stoplight crossings (green / amber / red cross traffic), footbridges over the short greens, Manjil wind, a runaway truck chase; souvenir Rudbar olives; background: Manjil wind farm and the Sefidrud dam.
- Owner: all levels ~30% longer; bonus rooms keep one concept but their entrance fits the world (well, cave, qanat, hatch, tent) instead of always a pipe; new worlds may bring rides (plane, motorbike, camel) and new enemies (desert bandits).

## v0.11: level 33 «نواعیر حماه» (Syria, 4th) — 2026-12-11
- Engine: WHEELS water wheels (Hama norias): buckets orbit clockwise and stay level (one-way floors); ride
  up the left side, over the top, step off on the far bank before the bucket dips back into the river
  (a dunk = a fall). A wheel on the bank (ground under it) is the safe teacher; a tall one lifts you to a ledge.
- Engine: PIPE_STYLE "well" — the secret-room entrance as a stone cistern well with a windlass (same rooms).
- Level: bank wheel teach, two river wheels, an island double wheel under cork fire, a cracked aqueduct
  bridge (earthquake), the tall wheel to the aqueduct souvenir (Damascus booza ice cream), a ring-of-coins
  wheel, henchmen chase to the camper. 16 800 px, 96 coins, two secrets + the cistern.

## v0.11: level 34 «جزر و مد قشم» (Hormozgan, 3rd) — 2026-12-11
- Engine: TIDES — the sea surface of a bay rises and falls: high water (30% of the period), ebb (15%),
  low water (35%; its last 2 s = "turning": the surface line flashes white and foam sprays), flood (20%).
  SANDBARS are solid sand banks: dry paths at low water, under water at high water (swim, air bar).
  FLOATS are log rafts riding the surface (resting on their bar at low water); the flood lifts a raft,
  and a swimmer near the surface, up to high ledges. A wet bay wall shows the high-water weed line,
  barnacles and a red-white tide pole when the tide is out. Currents now only push a swimmer.
- Engine: PIPE_STYLE "lenj" — the secret-room entrance as the stern of a beached wooden lenj with a deck
  hatch (the room is its hold).
- Level: harmless tidal lagoon (bars or swim; a raft up to a coin ledge), a bay under a long rock arch
  (run it at low water; at high water it floods to the roof, one air bubble), a jelly bay (jellies in the
  channels, urchins on the bars, a surface back-current) with a raft to a dry high road of ledges, the lenj
  hold, a short bay where the flood lifts a raft to the souvenir (a jar of mahyaveh), camper bus.
  16 800 px, 94 coins, two secrets + the lenj hold. Background: Qeshm Valley of Stars rocks, tidal flats,
  Hara mangroves and lenj boats.

## Future worlds requested by the owner (2026-12-11) — not built yet
- «گلستان» (Golestan forest): Naghi swings Tarzan-style on vines / ropes between the trees while escaping
  from enemies (a chase). New mechanic: ROPE SWING — grab a rope, pendulum, release with your momentum
  (teach it first over safe ground, then over gaps, then during the chase).
- «خراسان شمالی» (North Khorasan): still to be designed; ideas: Bojnurd and Ashkhaneh landscapes
  (mountain meadows, a hill-town).
- Both join the new-worlds list after the remaining levels of priority 1, the 30% lengthening and release
  0.11.0; the owner sees a short map first.

## v0.11: level 35 «غار زیر آب» (Hormozgan, 4th) — 2026-12-11
- Engine: AIR_POCKETS = [[x0, x1, roof_y, line_y]] — trapped air under a dome of a flooded cave roof
  (HANG_WALLS). While the sea outside stands above line_y, a swimmer in the pocket floats at its own
  water line (swim_surface = line_y) with his head in the air, and his air refills 8x faster than it
  drains (POCKET_REFILL). When the tide drops under line_y the whole cave is open air. Pale air tint,
  a rippling inner water line and drops from the dome show it.
- Engine: FOG_GLOW — coins and jellyfish inside a FOG zone glow through the dark (a glow layer over the
  fog; a taken coin's glow goes out). GLOW_FISH = [[x, y], ...] — a little glowing guide fish waiting at
  the next waypoint ahead of Naghi (here: at each air pocket of the dark cave).
- Level: teaching cave without tide (a pocket right inside the mouth), a tidal cave with two pockets
  (or run the dry sand at low water), a dark cave (sight 460 px) with glowing coins and jellies, the guide
  fish and a -100 px/s current under the roof, a tidal finale cave with one big pocket holding the souvenir
  (a rainbow Hormuz sea shell), the lenj hold, camper bus. 16 800 px, 95 coins, two secrets + lenj hold.
  No stretch under a roof is longer than 7 s of swimming between breaths (longest 2.35 s; smoke-tested
  by the numbers and by swimming it). Background: Hormuz rainbow cliffs with a sea-cave mouth.

## v0.11: level 36 «کمربند سیارک‌ها» (space, 3rd) — 2026-12-11
- Engine: ASTEROIDS = [[cx, cy, r, pull_r]] — round rocks floating over the void (solid circles; stand on
  the top). A rock's pull draws a falling Naghi (feet above its centre, not rising) toward its top, with no
  air drag while it pulls, so near misses are caught; the rock he last stood on never pulls him back, so
  a jump always leaves. (A pull field, not full walk-around radial gravity.) A dotted circle shows its reach.
- Engine: PIPE_STYLE "hatch" — the secret-room entrance as a half-buried old space capsule (cargo bay).
- Level (gravity 0.4): one big rock in a short void, a chain of three, small high-low rocks with meteors
  at the landings, rocks stepping up to the souvenir (an iron meteorite), the capsule hatch, camper.
  Rock to rock = one plain full jump (~590 px centre to centre). Background: the asteroid belt under Jupiter.

## v0.11: level 37 «ایستگاه فضایی» (space, 4th) — 2026-12-11
- Engine: ANTIGRAV = [[x0, x1, top(, period, on_s, phase)]] — anti-gravity beams from an emitter pad:
  inside, Naghi floats up to `top` and hovers; he walks and can jump from the hover; leaving the beam he
  drops. A timed beam is on for on_s (its last 0.8 s flicker), then off (dim pad, lifts nothing).
- Level (gravity 0.5): a beam on safe ground up to a coin ledge, steady beams carrying you over voids,
  two timed beams with an island between (go when one has just come on), a long beam with the souvenir
  (astronaut ice cream) one jump above the hover, the capsule hatch, camper. Background: orbit over the
  Earth with the space station. The space world now has four levels (25, 26, 36, 37).

## v0.11: levels 38 «سراب» and 39 «گرمای ظهر و آب» (Kerman, 3rd and 4th) — 2026-12-11
- Engine: MIRAGES = [[cx, top]] — false ledges with no body at all. From afar a pale floating ledge with
  wavy lines of hot air over it (the tell); within 320 px of Naghi it wavers and melts away.
- Engine: THIRST — a water bar (like the breath bar, 20 s): drains in the sun, 5x slower under SHADES
  (reed awnings), not in secret rooms; CANTEENS fill it at once (back after 12 s), SPRINGS refill it
  while you stand in them; empty = one heart, then half a bar.
- Engine: PIPE_STYLE "qanat" — the secret-room entrance as a qanat shaft mouth on its spoil mound with a
  tripod windlass; the room is the qanat gallery.
- Level 38 (Bam citadel backdrop): mirage beside a real ledge, mirages over pits and quicksand, a stair
  where real and false steps mix, a climb to the souvenir (Pateh cloth) past decoys. 95 coins.
- Level 39 (Meymand cliff village at noon): spring, canteen and first shade; canteens a hop off the path;
  a long dry stretch where the canteen is on a ledge and scorpions sit in the shade; souvenir (ghavoot).
  99 coins. The plain ground path always reaches water in time (smoke-tested by the numbers).
- Every world now has at least four levels (39 levels in 9 worlds).

## v0.11: the lengthening round finished — levels 1 and 13 to 28 (2026-12-11)
- Every old level is now about 30% longer (15 000–18 500 px). The new stretch sits inside the level
  (before the finale or the boss) and reuses that world's own idea, so teach and finale stay as they were.
- Checkpoints every 2 500–3 500 px; coins still 75–100; best times are kept (DAILY_PAR raised instead).
- No green pipes left: the secret room's entrance matches its world (village/road/Turkey/Syria/
  Azerbaijan/Khuzestan = a stone well, Hormozgan = a beached lenj, space = a half-buried capsule hatch,
  Kerman = a qanat shaft mouth). Levels 18, 20–28 got a secret room for the first time.
- Level 1 now has its own script (scripts/level1.gd, a copy of the old level.gd defaults) and its two
  secret blocks.

## v0.12 (in progress, 12 Dec 2026) — world 10 «اصفهان» (owner-approved)
- Theme: the Zayandeh-rud and its arched brick bridges (Si-o-se-pol / Khaju style, cartoon, no domes
  or minarets), plane trees, pigeon towers, the copper bazaar. World idea: the river rises and falls.
- Level 40 «سی‌وسه‌پل»: the tide engine as a river (dry sandy bed at low water, full river at high
  water) and a long brick bridge deck over the bed: run under the arches at low water, or at high water
  swim (air at the gallery gaps) and leap out onto the deck top. Souvenir: Isfahan gaz.
- Level 41 «موتور کنار زاینده‌رود» (owner's request): Naghi rides an old red motorbike the whole level:
  right = throttle, no input = it rolls on, left/down = brake; wooden ramps launch a fast bike high
  and far over river gaps and a crate stack. Souvenir: pulaki.
- Still to build: level 42 (pigeon towers + copper bazaar, one new mechanic) and level 43 (the world
  boss with a boss_ram.gd skin, its own image and short cartoon lines, three stomps, the gate drops).
- Level 42 «کبوترخانه‌ها» (built): PIGEON_FLOCKS - a flock hovering out over a gap is a one-way perch;
  land on it and it flies Naghi to the far bank or up to a ledge, flaps 1.2 s, scatters, gathers again
  after 2.4 s. Souvenir: engraved copper plate.
- Level 43 «بازار مسگرها» (built, world boss): the grumpy giant copper pot (boss_ram.gd skin "pot"),
  three stomps and the gate drops; two flock crossings before it. Souvenir: minakari vase.
- World 10 Isfahan is complete (levels 40-43). Next: world 11 Fars (44-47).
- World 11 Fars (levels 44-47, built): 44 «ستون‌های تخت جمشید» COLUMNS - a cracked column topples into a
  bridge as Naghi nears (souvenir khatam box); 45 the motorbike on the Marvdasht road with toppling
  columns (orange-blossom water); 46 «تاب‌های باغ ارم» SWINGS - a big garden swing over a wide gap, ride it
  from bank to bank (Shirazi faloodeh); 47 boss: the grumpy old sandstone lion (skin "lion"), a swing
  and a column before it (gabbeh rug). Next: world 12 from level 48.

- (۲۰۲۶-۱۲-۱۲) گلستان: ۴۸ جنگل با طناب و ۴۹ قایق در خلیج گرگان ساخته شد. ایده‌های بعدی: ۵۰ تعقیب در جنگل روی طناب‌ها، ۵۱ غول (شاید گراز یا خرس جنگل)، بعدها پرش از طناب روی قایق در حال حرکت.

- (۲۰۲۶-۱۲-۱۲) دنیای گلستان کامل شد: ۵۰ فرار از گراز روی طناب‌ها، ۵۱ غول گراز بزرگ. ایدهٔ بعدی: پرش از طناب روی قایق در حال حرکت، طناب‌های بلند و کوتاه با تاب متفاوت.
