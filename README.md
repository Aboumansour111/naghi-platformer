# معمولیِ دونده — Mamooli-ye Davandeh (Godot 4 platformer)

v0.11.0 (versionCode 18) — a painted-style 2D platformer for Android with **39 levels** in nine worlds (۳۹ مرحله در ۹ دنیا), each
unlocked by finishing the one before:
1. «روستا» green village — geese, sheep springs, tea power-up
2. «شالیزار» rice paddies — golden coin bricks, secret blocks, sticky mud
3. «بازار» covered bazaar — springy shop awnings, hand carts, a crumbling bridge
4. «جنگل هیرکانی» Hyrcanian forest — hooded crows (glide + telegraphed dive), crumbling planks
5. «ساحل خزر» Caspian shore — surf waves to jump, fishing boats over the sea
6. «جادهٔ چالوس، شب» Chalus road at night — rhythm rock falls, a timed lantern tunnel
7. «تهران» Tehran finale — every mechanic once, then the big goose boss (3 stomps)
8. «جادهٔ هراز» Haraz road — rhythmic mountain gusts, falling rocks, a warp pipe to a bonus cellar
9. «کویر» desert highway — oil slicks, traffic (dodge it or ride its roof)
10. «اتوبان» motorway works — construction lifts, wind + oil + traffic once each
11. «استانبول» Istanbul — seagulls (third enemy: flat strafe at head height), Bosphorus ferries, souvenir
12. «کاپادوکیا» Cappadocia — hot-air balloons that rise while you stand in them, souvenir
13. «حلب» Aleppo — the chase: clumsy henchmen run after you; rooftop guards fire slow corks
14. «تدمر» Palmyra — the cork blaster (fire button while armed), guards, an armed chase
15. «سبلان» Sabalan — slippery ice, the mountain ram (telegraphs, then charges), Kandovan + Lake Urmia backdrops, souvenir
16. «سرعین» Sarein — timed hot-spring geysers that launch you over rock walls, souvenir
17. «بازار تبریز» Tabriz bazaar — rolled-carpet ferries, swinging chandeliers, El-Goli backdrop, souvenir
18. «ارسباران» Arasbaran (Babak castle) — Zanjan plain (Soltaniyeh dome), a stone-stair climb, the old ram boss, souvenir
19. «اهواز» Ahvaz (world 6, Khuzestan; Naghi in a suit) — the short dash over wide river gaps, souvenir
20. «شوشتر و دزفول» Shushtar & Dezful — wall jumps up old brick chimneys, the water-mill cascade, souvenir
21. «مسجدسلیمان تا آبادان» — a donkey-ride auto-run chase: geese and rams behind, telegraphed gas flares, oil pipes
22. «اروند» Arvand finale — palm-trunk wall jumps, dash canals, a river boat, the water-buffalo boss, Khuzestan dates

Level design notes, sources and the bot measurements per level: `docs/LEVEL_DESIGN.md`.

- Engine: Godot 4.3 (GDScript), GL Compatibility, physics interpolation on (60 ticks).
- Package `ir.mamooli.naghi`, offline, no ads, only the VIBRATE permission.
- CI: `.github/workflows/build.yml` imports the project, runs a headless smoke test,
  renders screenshots under xvfb, and exports a signed **debug** APK (artifact
  `naghi-0.11.0-debug-apk`). With release secrets set it also exports a **release** APK
  (artifact `naghi-0.11.0-release-apk`), see below.
- Settings: music on/off and sound effects on/off (main menu and pause menu), saved in
  `user://progress.cfg` together with progress and best results.
- Debug: long-press the pause button (≥ 0.8 s) to toggle an FPS / frame-time overlay.
- Design: `docs/IDEA.md`. Hand-off prompt (Persian): `docs/CONTINUE_PROMPT_FA.md`.

Coin shop (v0.8, main menu «فروشگاه»): spends only the coins collected in the game (a level adds the coins
above its old record): extra heart, extra tea, blue singlet. No real money, no in-app purchase, no payment SDK.

Local run: open the folder in Godot 4.3 and press F5.
Smoke test: `godot --headless --path . -- --smoke` (all 28 levels, ~16 min on arm64);
one level's checks + bot only: `godot --headless --path . -- --smoke --only=6`.
Screenshots: `godot --path . -- --shots=/abs/dir`.
Audio: `python3 tools/synth.py` (numpy, scipy, ffmpeg) regenerates all sounds;
`python3 tools/synth.py music` only the music; `python3 tools/analyze_music.py assets/audio/music.ogg`
prints peak/clipping, spectral centroid, band shares and loop-seam energy.

Font: Vazirmatn by Saber Rastikerdar, SIL Open Font License (`assets/fonts/OFL.txt`).
All art was generated for this project; all audio is synthesized and original (`tools/synth.py`).

## Release signing (for Cafe Bazaar / Myket)
Create your own keystore once and keep it safe (losing it means you can never update the app):

    keytool -genkeypair -v -keystore naghi-release.keystore -alias naghi -keyalg RSA -keysize 2048 -validity 10000

Then in GitHub → Settings → Secrets and variables → Actions add:
`RELEASE_KEYSTORE_BASE64` (output of `base64 -w0 naghi-release.keystore`),
`RELEASE_KEYSTORE_USER` (`naghi`), `RELEASE_KEYSTORE_PASSWORD`.
The next push builds `naghi-0.11.0-release.apk` signed with it. Never commit the keystore.

## Local build (when GitHub Actions cannot run)
Since 2026-12-10 the Actions jobs fail before starting ("recent account payments have failed or your
spending limit needs to be increased"): the owner must fix GitHub billing (or make the repo public,
public repos get free minutes). Meanwhile the APK is exported in the sandbox: Godot 4.3 arm64 +
Temurin JDK 17 + build-tools 34 + the 4.3 Android templates, signed with a **persistent** local debug
keystore (`/workspace/work/abuild/build_apk.sh <project> <out.apk>`). Screenshots: Xvfb (patched to find
xkbcomp) + `--rendering-driver opengl3 -- --shots=<dir> [--only=N]`.
