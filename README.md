# نقی معمولی — Naghi Mamooli (Godot 4 platformer)

Level-1 vertical slice of a painted-style 2D platformer for Android.

- Engine: Godot 4.3 (GDScript), GL Compatibility.
- CI: `.github/workflows/build.yml` imports the project, runs a headless smoke test,
  renders screenshots under xvfb, and exports a signed **debug** APK (artifact
  `naghi-0.1.0-debug-apk`).
- Design: `docs/IDEA.md`. Hand-off prompt (Persian): `docs/CONTINUE_PROMPT_FA.md`.

Local run: open the folder in Godot 4.3 and press F5.
Smoke test: `godot --headless --path . -- --smoke`.
Screenshots: `godot --path . -- --shots=/abs/dir`.

Font: Vazirmatn by Saber Rastikerdar, SIL Open Font License (`assets/fonts/OFL.txt`).
All art was generated for this project; all audio is synthesized (`tools/synth.py`).
