# HANDOFF — «معمولیِ دونده» (naghi-platformer)

## فارسی (خلاصه)

**مخزن:** `Aboumansour111/naghi-platformer` شاخهٔ `main` — موتور Godot 4.3 stable (GL Compatibility)، نسخهٔ برنامه 0.11.0.

**تست:** `godot --headless --path . -- --smoke` (کل تست) یا `--smoke --only=N` (N = شمارهٔ مرحله؛ 0 = حرکت‌ها، 98 = ترتیب/اقتصاد، 99 = فروشگاه و کمد لباس). CI در `.github/workflows/build.yml`: تست هدلس، اسکرین‌شات با xvfb (`--shots=`)، ساخت APK دیباگ و ریلیز (حدود ۴۰ دقیقه).

**قانون‌های ثابت:** به فیزیک، مقدارهای حرکت، دوربین، موسیقی، `CHASER_SLOWER=50` و جمله‌های «پلنگ مازندران» دست نزنید؛ ۵۱ مرحله و ۳ دنیای رایگان بمانند؛ بدون مجوز INTERNET، بدون gradle، بدون تغییر نسخه/امضا/پکیج؛ پیام کامیت فارسی؛ تست و CI سبز (برای هر تغییر حداکثر ۲ بار تلاش برای رفع CI)؛ هرگز ادعای تست روی گوشی نکنید؛ رشد APK کمتر از ۲ مگابایت.

**کارهای امروز (۱۷ دسامبر ۲۰۲۶):**
1. کلاه‌ها از نو کشیده شدند: کلاه بافتنیِ گرد با لبهٔ کشباف بالای ابرو و منگوله؛ نقطهٔ سر برای هر ژست دوباره از روی تصویرها اندازه‌گیری شد، چرخش سر در ژست‌های خم‌شده؛ همهٔ کلاه‌ها (نمدی، کاسکت، عرقچین، کپ، حصیری، تاج، کلاه فضانوردی) با خط دور و سایه.
2. کاپشن برای مرحله‌های برفی/یخی (۱۵ و ۳۰) قبلاً انتخاب می‌شد ولی شبیه کت‌وشلوار بود؛ حالا کاپشن پفیِ زیپ‌دار (پیراهن و کراوات پوشیده، خط‌های لایی) است. تست: مرحلهٔ ۳۰ هم باید کاپشن بپوشد.
3. شب‌ها (مرحلهٔ ۶): رنگ مهتابی ~۳۵٪ روشن‌تر، حاشیهٔ تیرهٔ ملایم‌تر، نور نرم دور نقی، درخشش بیشتر سکه‌ها.
4. حس بازی: «+۱» طلایی و برق با گرفتن سکه، چشمک قرمز هنگام آسیب (گرد فرود، کش‌وفشار پرش و لرزش آسیب از قبل بودند).
5. گذار نرم (محو از سیاهی) برای رفتن به منو و مرحله‌ها.
6. راهنمای بار اول برای دکمه‌های راه رفتن و پریدن (یک بار).

**کارهای مانده (به ترتیب):** نگاه به گالری کلاه‌ها در اسکرین‌شات CI (`01i_hat_gallery_1/2.png`) و ریزه‌کاری؛ صفحهٔ پایان مرحله (ستاره‌های متحرک و رکورد از قبل هست؛ نشان رکورد می‌تواند جلوه‌دارتر شود)؛ یکدست کردن HUD (فونت‌ها، شمارندهٔ ستاره/بلیت)؛ تصمیم مالک دربارهٔ کاپشن در کل دنیای آذربایجان (برف می‌بارد ولی پیش‌فرضش «لباس روزمره» است)؛ ادغام واقعی SDK ادیوری (نیاز به App ID، شناسهٔ جایگاه تبلیغ جایزه‌دار، و تأیید مالک برای مجوز INTERNET و gradle)؛ کلید امضای ریلیز از GitHub Secrets؛ بارگذاری در بازار؛ تست روی گوشی واقعی.

## English

See the HANDOFF PROMPT below — it is self-contained.

### HANDOFF PROMPT

You are continuing development of the Android platformer «معمولیِ دونده» (Naghi runner), a Godot 4.3-stable game (GL Compatibility renderer), app version 0.11.0.

- Repo: GitHub `Aboumansour111/naghi-platformer`, branch `main`. Check the latest commit sha on main before starting.
- Build/test: Godot 4.3 stable. Import once with `godot --headless --path . --import`. Smoke test: `godot --headless --path . -- --smoke` (full; long) or `godot --headless --path . -- --smoke --only=N` (N = level id 1..51; 0 = movement checks; 98 = order/economy checks; 99 = shop + wardrobe checks). Prints `SMOKE OK` / `SMOKE ONLY … OK` or `FAIL: …`. Screenshots need a real renderer: `xvfb-run -a godot --path . --rendering-driver opengl3 --resolution 1280x720 -- --shots=$PWD/shots`.
- CI: `.github/workflows/build.yml` (headless smoke test, xvfb screenshots uploaded as artifact `screenshots`, debug + release APK artifacts). A run takes ~40 minutes.
- Code map: `scripts/level.gd` (base level, effects, coins, night tint `NIGHT_TINT`), `scripts/levelN.gd` (51 levels), `scripts/player.gd`, `scripts/hud.gd` (HUD, victory screen, first-play tutorial), `scripts/game.gd` (autoload: save, economy, scene changes + `fade_in()`), `scripts/outfits.gd` (wardrobe: outfits = recolour shader over 3 sprite sets, hats drawn by `HatOverlay` with per-pose head anchors `HEAD` and tilts `TILT`), `scripts/world_look.gd` (per-world grade, particles, vignette, coin halos, night lights), `scripts/store/fake_ads.gd` (fake ad/store drivers), `tests/smoke.gd`.

STANDING RULES (do not break):
- No changes to physics, movement values, camera, music, `CHASER_SLOWER=50`, or the «پلنگ مازندران» lines.
- Keep 51 levels and 3 free worlds.
- No INTERNET permission, no gradle build, no version/signing/package changes without the owner's explicit approval.
- Commit messages in Persian. Tests + CI must be green; stop after 2 failed CI fix attempts per change and report.
- Keep APK growth under 2 MB. Never claim the game was tested on a phone.

DONE on 2026-12-17: hats redrawn (proper knit beanie with ribbed cuff above the eyes and pompom; all hats re-anchored per pose/facing with outline + shading; hat gallery screenshots `01i_hat_gallery_1/2` in CI); snow/ice levels (15, 30) wear a real puffer jacket (zipped over shirt/tie, quilted) — previously the recoloured suit read as a suit; night levels ~35% brighter with softer vignette, a soft light around the player and stronger coin halos; coin "+۱" popup + sparkle; red hit flash; fade-in on every menu/level change; first-play controls hint (shown once).

REMAINING, in priority order:
1. Review CI screenshots `01i_hat_gallery_1.png` / `_2.png` and `20_level6_start.png`; fine-tune hat sizes/anchors and night brightness if needed.
2. Level-complete screen: star reveal/time/coins/record already exist — make the record badge more festive.
3. HUD polish: consistent fonts, star/ticket counters, Persian digits everywhere (`Game.fa`).
4. Owner decision: should the whole Azerbaijan world (falling snow, default «لباس روزمره») default to the jacket too?
5. Real Adivery SDK integration — pending the owner's App ID, rewarded placement ID, and approval for INTERNET permission + gradle build.
6. Release keystore via GitHub Secrets (no signing changes without approval).
7. Cafe Bazaar upload.
8. Real phone testing by the owner.
