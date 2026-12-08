# Naghi Mamooli (نقی معمولی) — Game Idea & Design

## Pitch
A warm, funny 2D side-scrolling platformer in the spirit of classic Super Mario, set in a
green Mazandaran village at sunset. The hero **Naghi** — curly grey-black hair, thick
eyebrows, a big dark mustache, slim athletic build, red wrestling singlet with
"N.Mamooli" on the chest and black wrestling shoes — runs, jumps and stomps his way to his
cousin's blue pickup truck.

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
- Goal: the blue pickup truck → victory pose, confetti, result screen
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
- Offline, no ads, no internet permission. Package `ir.mamooli.naghi`, v0.1.1 (code 2).
- UI font: Vazirmatn (OFL) — Persian shaping/RTL via Godot's TextServerAdvanced.

## Audio (v0.1.1)
- Music is an ORIGINAL 38.4 s seamless 6/8 loop (dotted-quarter = 100 bpm, 32 bars) with a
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
  «مگه داریم؟ مگه میشه؟» when falling into a pit and as the game-over title, «فقط بذارین برم من!» retry
  button, «فدایی داری» at the checkpoint and as the 3-star victory title, «من نوکرتم» on tea and as the
  1–2-star victory title, «رو به رشدی؟» in the combo toast. On a 3-star win the crowd cheers
  «پلنگ مازندران، معمولیِ قهرمان!» as a toast (others say it about Naghi in the series, not his own line).
  The game keeps its current name (no rename).
- Stomp combo: geese stomped without touching the ground; the 2nd pays 2 bonus coins, the 3rd 3, ...
  with a «کمبو ×n» toast (bonus coins can push the count above the level total).
- Display name in one place: `application/config/name` (menu title via `Game.title()`; Android label
  falls back to it because `package/name` is empty). Version label reads `application/config/version`.
- Short haptics (`Game.buzz`) on stomp (40 ms) and hurt (120 ms); VIBRATE permission enabled.

## Future ideas (not built yet)
- More levels: rice paddies, the bazaar, Tehran rooftops; boss = rival باجناق.
- Wrestling-move special (grab & throw a goose), collectible "junk treasures".
- Save progress, level select, settings (sound/music toggles), haptics.
