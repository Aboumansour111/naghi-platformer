# نقی معمولی — Naghi Mamooli (Godot 4 platformer)

v0.1.3 (versionCode 4) — a painted-style 2D platformer for Android with **3 levels**:
1. «روستای سرسبز» (green village)
2. «شالیزار» (rice paddies), unlocked by finishing level 1.
3. «بازار» (covered bazaar: springy shop awnings, moving hand carts), unlocked by finishing level 2.

- Engine: Godot 4.3 (GDScript), GL Compatibility, physics interpolation on (60 ticks).
- Package `ir.mamooli.naghi`, offline, no ads, only the VIBRATE permission.
- CI: `.github/workflows/build.yml` imports the project, runs a headless smoke test,
  renders screenshots under xvfb, and exports a signed **debug** APK (artifact
  `naghi-0.1.3-debug-apk`, file `naghi-0.1.3-debug.apk`).
- Settings: music on/off and sound effects on/off (main menu and pause menu), saved in
  `user://progress.cfg` together with progress and best results.
- Debug: long-press the pause button (≥ 0.8 s) to toggle an FPS / frame-time overlay.
- Design: `docs/IDEA.md`. Hand-off prompt (Persian): `docs/CONTINUE_PROMPT_FA.md`.

Local run: open the folder in Godot 4.3 and press F5.
Smoke test: `godot --headless --path . -- --smoke`.
Screenshots: `godot --path . -- --shots=/abs/dir`.
Audio: `python3 tools/synth.py` (numpy, scipy, ffmpeg) regenerates all sounds;
`python3 tools/synth.py music` only the music; `python3 tools/analyze_music.py assets/audio/music.ogg`
prints peak/clipping, spectral centroid, band shares and loop-seam energy.

Font: Vazirmatn by Saber Rastikerdar, SIL Open Font License (`assets/fonts/OFL.txt`).
All art was generated for this project; all audio is synthesized and original (`tools/synth.py`).
