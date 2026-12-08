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
- Offline, no ads, no internet permission. Package `ir.mamooli.naghi`, v0.1.0 (code 1).
- UI font: Vazirmatn (OFL) — Persian shaping/RTL via Godot's TextServerAdvanced.

## QA
- Headless smoke test + per-pit jump check + auto-play bot that finishes the level (~50–70 s game time) run in CI on every push.

## Future ideas (not built yet)
- More levels: rice paddies, the bazaar, Tehran rooftops; boss = rival باجناق.
- Wrestling-move special (grab & throw a goose), collectible "junk treasures".
- Save progress, level select, settings (sound/music toggles), haptics.
