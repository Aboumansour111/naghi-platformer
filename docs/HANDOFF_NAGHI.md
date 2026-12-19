# HANDOFF — «معمولیِ دونده» (naghi-platformer)

> **⚠️ مهلت / DEADLINE:** بازی باید تا **شنبه ۵ دی ۱۴۰۵ (2026-12-26)** برای ارسال به **جشنوارهٔ بازی‌های ویدئویی ایران** آماده باشد. اولویت با کارهایی است که به این ارسال کمک می‌کنند (ساخت صیقل‌خورده و پایدار، تریلر و اسکرین‌شات، متن معرفی به سبک فروشگاه — پیش‌نویس در `docs/FESTIVAL_SUBMISSION.md`)، نه قابلیت‌های بعد از انتشار.
> **The game must be ready for submission to the Iran Video Game Festival by Saturday 5 Dey 1405 = 2026-12-26. Prioritise work that serves that submission (polished build, trailer/screenshots, store-style description — draft in `docs/FESTIVAL_SUBMISSION.md`) over post-launch features.**

## فارسی (خلاصه)

**مخزن:** `Aboumansour111/naghi-platformer` شاخهٔ `main` — موتور Godot 4.3 stable (GL Compatibility)، نسخهٔ برنامه 1.0.0 (versionCode 19).

**تست:** `godot --headless --path . -- --smoke` (کل تست) یا `--smoke --only=N` (N = شمارهٔ مرحله؛ 0 = حرکت‌ها، 98 = ترتیب/اقتصاد، 99 = فروشگاه و کمد لباس). CI در `.github/workflows/build.yml`: تست هدلس، اسکرین‌شات با xvfb (`--shots=`)، ساخت APK دیباگ و ریلیز (حدود ۴۰ دقیقه).

**قانون‌های ثابت:** به فیزیک، مقدارهای حرکت، دوربین، موسیقی، `CHASER_SLOWER=50` و جمله‌های «پلنگ مازندران» دست نزنید؛ ۵۱ مرحله و ۳ دنیای رایگان بمانند؛ بدون مجوز INTERNET، بدون gradle، بدون تغییر پکیج؛ نسخه فقط با دستور مالک (۱۹ دسامبر: 1.0.0 / 19)؛ پیام کامیت فارسی؛ تست و CI سبز (برای هر تغییر حداکثر ۲ بار تلاش برای رفع CI)؛ هرگز ادعای تست روی گوشی نکنید؛ رشد APK کمتر از ۲ مگابایت.

**کارهای امروز (۱۷ دسامبر ۲۰۲۶):**
1. کلاه‌ها از نو کشیده شدند: کلاه بافتنیِ گرد با لبهٔ کشباف بالای ابرو و منگوله؛ نقطهٔ سر برای هر ژست دوباره از روی تصویرها اندازه‌گیری شد، چرخش سر در ژست‌های خم‌شده؛ همهٔ کلاه‌ها (نمدی، کاسکت، عرقچین، کپ، حصیری، تاج، کلاه فضانوردی) با خط دور و سایه.
2. کاپشن برای مرحله‌های برفی/یخی (۱۵ و ۳۰) قبلاً انتخاب می‌شد ولی شبیه کت‌وشلوار بود؛ حالا کاپشن پفیِ زیپ‌دار (پیراهن و کراوات پوشیده، خط‌های لایی) است. تست: مرحلهٔ ۳۰ هم باید کاپشن بپوشد.
3. شب‌ها (مرحلهٔ ۶): رنگ مهتابی ~۳۵٪ روشن‌تر، حاشیهٔ تیرهٔ ملایم‌تر، نور نرم دور نقی، درخشش بیشتر سکه‌ها.
4. حس بازی: «+۱» طلایی و برق با گرفتن سکه، چشمک قرمز هنگام آسیب (گرد فرود، کش‌وفشار پرش و لرزش آسیب از قبل بودند).
5. گذار نرم (محو از سیاهی) برای رفتن به منو و مرحله‌ها.
6. راهنمای بار اول برای دکمه‌های راه رفتن و پریدن (یک بار).

**کارهای ۱۷ دسامبر (بخش دوم):**
7. لباس رنگ‌شده در همهٔ ژست‌ها یکدست است: شیدر به جای خط افقیِ «cut» فقط بیضیِ صورت و موی بالای آن را از رنگ‌آمیزی بیرون می‌گذارد (`head`/`head_r` در `scripts/outfits.gd`)، پس دستِ بالای سر در پرش، افتادن و پیروزی هم رنگ لباس می‌شود؛ مرز کت و شلوار برای پرش و افتادن جدا تنظیم شد (`LEGS`). صفحهٔ سوم گالری (`01i_hat_gallery_3.png`) لباس‌های رنگ‌شده را بزرگ‌تر در همین ژست‌ها نشان می‌دهد.
8. نشان جشن «رکورد تازه!» روی صفحهٔ پایان مرحله: ستارهٔ طلایی با پرتوهای آرام‌چرخان، روبان قرمز با فونت لاله‌زار، تپش ملایم و جرقه‌های طلایی (`_record_badge` در `scripts/hud.gd`؛ عکس `05b_victory_record.png`).
9. رابط یکدست: یک مقیاس قلم (`Game.FS`) برای HUD، پیروزی، فروشگاه، کمد لباس و چالش روزانه؛ شمارنده‌های سکه/ستاره/بلیت با آیکون (`Game.make_counter`، بلیت با `TicketIcon` کشیده می‌شود و فایل تازه‌ای ندارد)؛ جداکنندهٔ «|» (`Game.SEP`) به جای «·» که در فونت وزیرمتن عین صفر فارسی «۰» دیده می‌شد؛ تست جدید که روی این صفحه‌ها رقم لاتین نباشد. عکس‌های تازه: `01k_daily.png`. در اسکرین‌شات‌های CI دیده شد: دست بالا در پرش/افتادن/پیروزی حالا هم‌رنگ لباس است، جای کلاه‌ها در گالری‌ها درست است (تغییری لازم نبود)، نشان رکورد، سربرگ فروشگاه و کمد لباس، پنجرهٔ دنیای قفل، چالش روزانه و HUD.

**کارهای ۱۸ دسامبر ۲۰۲۶ (فاز A):**
10. کلاه‌های نقاشی‌شده: هفت کلاه (بافتنی، نمدی، کاسکت، عرقچین، کپ، حصیری، تاج) حالا تصویر PNG کوچک (`assets/sprites/hat_*.png`، حداکثر ۱۶۰ پیکسل) هم‌سبک نقی‌اند، نه شکل کدی؛ جای هر کلاه با `HatOverlay.PAINTED` (پهنا، لبهٔ پایین، جابه‌جایی افقی) و همان نقطه‌های سر/چرخش هر ژست. کلاه فضانوردی همان حباب شیشه‌ای کدی است. در گالری CI همهٔ ژست‌ها دیده شد.
11. کوچک‌کردن APK: ۵۴ پس‌زمینه از JPEG به WebP کیفیت ۸۵ (۱۴٫۴ → ۸٫۲ مگ، همان واردکنندهٔ Image)؛ ۱۶ بافت بزرگ WebP پرت‌دار ۰٫۹. موسیقی دست نخورد. بیشتر حجم APK (حدود ۴۶ از ۷۴٫۷ مگ) کتابخانه‌های موتور برای دو معماری armeabi-v7a و arm64 است؛ حذف armeabi-v7a حدود ۲۲ مگ کم می‌کند ولی گوشی‌های قدیمی ۳۲بیتی را کنار می‌گذارد — تصمیم با مالک.
12. از بازبینی بیرونی: نگهبان عقب‌کشیدن ساعت (`last_seen` در ذخیره؛ `Game.clock_back()`)، بازگرداندن خرید نسخهٔ کامل با `store.owned_skus()` هنگام شروع (`Game.restore_purchases()`)، توضیح project.godot (۵۱ مرحله در ۱۲ دنیا). نسخه/versionCode تغییر نکرد.
13. تنظیمات کنترل (دکمهٔ «تنظیمات» در منو و مکث): اندازهٔ دکمه‌ها ۳ پله، چیدمان چپ‌دست، لرزش، بلندی جدای موسیقی و صداها؛ ذخیره در `[settings]`.
14. داستان: کمیک آغازین ۴ صفحه (`assets/story/comic*.webp`، `scripts/story.gd`) یک بار پیش از اولین مرحله، قابل رد کردن و تکرار از «درباره»؛ کارت معرفی هر دنیا در اولین مرحله‌اش (یک بار برای هر دنیا). جمله‌های «پلنگ مازندران» دست نخورد.

**کارهای ۱۸ دسامبر ۲۰۲۶ (فاز B — سازوکار دنیاها، با تأیید مالک):**
15. سازوکار تازهٔ «قِل‌خورها» (`scripts/roller.gd`، داده `ROLLERS` در `level.gd`، مختصات نهایی بعد از کشش remix): در دنیای ۱ هندوانه (مرحله‌های ۱، ۲، ۴، ۵، ۶؛ معرفی آرام در مرحلهٔ ۱ با راهنما) و در دنیای ۲ لاستیک کامیون (۸، ۹، ۱۰، ۲۹؛ راهنما در ۸) از راست به چپ روی زمینِ خالی قِل می‌خورند: پهلو = یک قلب، پریدن روی آن = جهش. بدون تصویر تازه (کدی).
16. دنیای برفی (آذربایجان): یخ لیز حالا در هر چهار مرحله (۱۶، ۱۷، ۱۸ اضافه شد). سرعت/پرش/جاذبه دست نخورد؛ فقط تکه‌های یخ با همان `ICE_GRIP`.
17. اوج پایان دنیا: مرحلهٔ ۳۱ (آخر ترکیه) گلهٔ غاز و مرحلهٔ ۳۳ (آخر سوریه) قوچ دیوانه، در دویدن آخر تا خط پایان دنبال نقی می‌کنند (همان `CHASERS` پارک‌شده مثل کامیون ۲۹؛ `CHASER_SLOWER` دست نخورد). بقیهٔ دنیاها از قبل غول یا تعقیب پایانی داشتند. جشن پایان دنیا: آخرین مرحلهٔ هر دنیا با پنج موج آتش‌بازی و پیام «دنیای … تمام شد!».
18. کارت معرفی دنیا یک خط طلایی «ویژه: …» دارد که سازوکار آن دنیا را می‌گوید (`MECH_LINES` در `scripts/story.gd`).
19. هدف‌های سه‌گانه: روی صفحهٔ پیروزی و در منوی مکث سه برچسب «همهٔ سکه‌ها / زیر زمان استاندارد / بی‌آسیب» (طلایی = همین بار، کم‌رنگ = قبلاً، خاکستری = هنوز)؛ از بیت‌های ذخیره‌شدهٔ رکورد (`bits`) خوانده می‌شود. حساب ستاره‌ها و اقتصاد عوض نشد (ستاره‌ها همان پایان/سکه/زمان‌اند؛ «بی‌آسیب» هدف جداست).
20. سوغاتی دنیای ۱: «بستهٔ چای شمال» بالای سکوی بلند جنگل (مرحلهٔ ۴)؛ حالا هر ۱۲ دنیا سوغاتی دارند (`SOUVENIR_TOTAL` = ۳۹).
21. رویداد نوروز (آفلاین، از تاریخ خود گوشی، ۲۰ مارس تا ۲ آوریل، با نگهبان عقب‌کشیدن ساعت): روبان سبز «نوروزتان پیروز!» در منو، شکوفه‌های صورتی در مرحله‌ها، و یک بار در هر سال «عیدی» ۲ بلیت (`NOWRUZ_EIDI`، قابل تغییر به نظر مالک).
گرد فرود، کش‌وفشار پرش و لرزش آسیب از قبل بودند؛ فقط لرزش کوچک شروع تعقیب و جشن پایان دنیا اضافه شد.

**کارهای مانده (به ترتیب):** آماده‌سازی ارسال جشنواره (`docs/FESTIVAL_SUBMISSION.md`: تریلر، اسکرین‌شات، متن)؛ تصمیم مالک دربارهٔ کاپشن در کل دنیای آذربایجان (برف می‌بارد ولی پیش‌فرضش «لباس روزمره» است — دست نخورده)؛ ادغام واقعی SDK ادیوری (نیاز به App ID، شناسهٔ جایگاه تبلیغ جایزه‌دار، و تأیید مالک برای مجوز INTERNET و gradle)؛ کلید امضای ریلیز از GitHub Secrets؛ بارگذاری در بازار؛ تست روی گوشی واقعی.

22. سازوکار دوم برای دنیاهای ۳ تا ۱۲ (۲۰۲۶-۱۲-۱۸، به درخواست مالک چون بازی تکراری حس می‌شد): `scripts/gadget.gd` (کدی، بدون تصویر تازه) با دادهٔ `GADGETS = [[نوع، x0، x1، p، q]]` در `level.gd` (مختصات نهایی بعد از کشش remix، مثل `ROLLERS`). ترکیه: فانوس‌های تابان (۱۱، ۱۲، ۳۰)؛ سوریه: تشک فنری (۱۳، ۱۴، ۳۲)؛ آذربایجان: قندیل‌های ریزان (۱۵، ۱۶، ۱۸)؛ خوزستان: نوار نقالهٔ نیشکر (۱۹، ۲۰، ۲۲)؛ هرمزگان: خرچنگ‌های بندری (۲۳، ۳۴)؛ فضا: دروازه‌های فضایی (۲۵، ۲۶، ۳۶)؛ کرمان: گردباد کویر (۲۷، ۲۸، ۳۸)؛ اصفهان: کاشی‌های تندرو (۴۰، ۴۱، ۴۲)؛ فارس: تلهٔ نیزه (۴۴، ۴۵، ۴۶)؛ گلستان: زنبورها (۴۸، ۴۹). اولین مرحلهٔ هر دنیا راهنما دارد و خط «ویژه» کارت دنیا به‌روز شد. آسیب‌ها فقط یک قلب؛ سرعت/پرش/جاذبه دست نخورد.

**کارهای ۱۹ دسامبر ۲۰۲۶ (دور ۱.۰ — بخش اول):**
23. انصاف سازوکارها (شبیه‌سازی عددی با سرعت دویدن ۳۹۰ و پرش ۱۱۵۰-): شعاع زنبور `BEE_R` از ۹۵ به ۸۵ (فازهایی که پرش امن دارند: ۳۱۰ از ۳۶۰ ← ۳۶۰ از ۳۶۰؛ کمترین پنجرهٔ پرش ۵ ← ۱۵ پیکسل)؛ لرزش قندیل `ICE_SHAKE` از ۰٫۳۵ به ۰٫۵ ثانیه (با ۰٫۳۵ دویدن با سرعت کامل ضربه می‌خورد، با ۰٫۵ نه؛ راهنمای «وقتی لرزید، تند رد شو» درست است).
24. باز شدن ترتیبی دنیاها: `Game.prev_world_done(wi)` (آخرین مرحلهٔ دنیای قبلی رکورد دارد)؛ `unlock_world` پاسخ تازهٔ «prev» دارد و صفحهٔ قفل «اول دنیای قبلی را تمام کن» می‌گوید. دنیاهای خریده‌شده و نسخهٔ کامل مثل قبل باز می‌مانند.
25. چالش روزانه یک بلیت (`DAILY_CHALLENGE_TICKETS = 1`، یک بار در روز، با نگهبان ساعت)؛ سقف‌های تبلیغ (۲ و ۸) دست نخورد.
26. پک ۴۰ بلیتی و SKU آن حذف شد (فقط ۵ و ۱۵ و نسخهٔ کامل). هشدار برای مالک: دو پک ۱۵تایی (۳۰ بلیت، ۳۸٬۰۰۰ تومان) هنوز هر ۹ دنیای پولی را ارزان‌تر از نسخهٔ کامل (۴۹٬۰۰۰) باز می‌کند؛ قیمت‌ها بدون تصمیم مالک عوض نشد.
27. سلامت ذخیره: بخش `[integrity] sum` (SHA-256 با نمک) در `progress.cfg` و پشتیبان `progress.bak.cfg`؛ فایل دست‌کاری‌شده یا خراب رد می‌شود و پشتیبان برمی‌گردد (`Game.load_save`)؛ ذخیرهٔ قدیمی بدون پشتیبان یک بار پذیرفته و مهر می‌شود. تست دست‌کاری در smoke.
28. نسخه 1.0.0 / versionCode 19؛ نام آرتیفکت‌ها `naghi-1.0.0-*`. پرامپت‌های قدیمی (`NEXT_SESSION_PROMPT_FA`، `NEXT_PROMPT_NAGHI`، `CONTINUE_PROMPT_FA`) حذف شدند؛ این فایل تنها منبع است.

**کارهای ۱۹ دسامبر ۲۰۲۶ (دور ۱.۰ — بخش دوم، وضعیت نهایی):**
29. قیمت از فروشگاه: `fake_store.price_of(sku)` متن قیمت را می‌دهد («۴۹٬۰۰۰ تومان»، «۹٬۰۰۰ تومان»، «۱۹٬۰۰۰ تومان»؛ از همان ثابت‌های `Game`، قیمت‌ها عوض نشد). `shop.gd` (`FullButton` و `Pack_*`) قیمت را فقط از `Game.store.price_of` می‌خواند (`price_text`) و اگر فروشگاه نباشد، `price_of` نداشته باشد یا رشتهٔ خالی بدهد «—» نشان می‌دهد. درایور جعلی در بیلد ریلیز رشتهٔ خالی می‌دهد (چون نمی‌فروشد)، پس APK ریلیزِ فعلی «—» نشان می‌دهد تا درایور واقعی پولکی بیاید. ردیف‌های فروشگاه حالا پیش از `queue_free` از ردیف برداشته می‌شوند تا نام دکمه‌ها در دو `refresh` پشت‌سرهم ثابت بماند. تست `--only=99`: «PRICE CHECKS OK» (قیمت درست با درایور جعلی، «—» با درایور بی‌`price_of`، با `price_of` خالی و بدون فروشگاه).
30. مصرف پک‌ها: `fake_store` فهرست `unconsumed` و `owned` دارد؛ خرید دوبارهٔ پک مصرف‌نشده «owned» می‌گیرد؛ `consume(sku, done)`. `Game.buy_tickets` بعد از خرید موفق: بلیت اضافه، `_save()`، سپس `consume`. `restore_purchases` فقط `FULL_SKU` را برمی‌گرداند. تست `_consume_checks`: «CONSUME CHECKS OK» (خرید tickets_5، مصرف، خرید دوباره = ۱۰ بلیت؛ رد خرید دوبارهٔ پک مصرف‌نشده؛ بازیابی نسخهٔ کامل بدون بلیت اضافه).
31. کی‌استور ریلیز: PKCS12، RSA 2048، اعتبار ۲۵ سال (تا 2051-12-19)، alias `naghi`؛ در GitHub Secrets (`RELEASE_KEYSTORE_BASE64`، `RELEASE_KEYSTORE_USER`، `RELEASE_KEYSTORE_PASSWORD`)، هرگز در مخزن. SHA-256 گواهی: `aa8e38d33ccd4f06cdc98867a3739523887de14a8d43018c2a21f18f8e03b10f` (apksigner در CI ران ۱۶۲). APK ریلیز ران ۱۶۲: ۶۴٬۸۴۵٬۶۴۷ بایت، نسخه 1.0.0، versionCode 19، بدون مجوز INTERNET (فقط VIBRATE). فایل کی‌استور و رمز جدا از مخزن به مالک تحویل شد؛ تا تأیید پشتیبان‌گیری مالک، انتشار نهایی نشود.
32. اسکرین‌شات‌های جشنواره: در حالت `--shots` پیش از اجرای طولانی گرفته می‌شوند (CI ۴۲۰ ثانیه وقت دارد و قبلاً پیش از مرحلهٔ ۵۱ و نوروز قطع می‌شد): `festival_1_menu`، `festival_2_boss51`، `festival_3_bees` (یدک: `festival_3b_icicles`)، `festival_4_nowruz` (با `daily_date_override` = 2027-03-21)، `festival_5_balloon`، `festival_6_swim`، `festival_7_meteor` در آرتیفکت `screenshots`.
نکته: خطای «economy: daily gift not given» فقط در اجرای اسکرین‌شات (ساعت واقعی) از پیش از این دور هست (ران ۱۶۰ هم داشت)؛ تست هدلس CI سبز است.

**بعد از جشنواره:** پولکی برای خرید (با همان `purchase`/`consume`/`owned_skus`/`price_of`) و ادیوری فقط تبلیغ جایزه‌ای؛ نیاز به مجوز INTERNET، بیلد گریدل و خروجی AAB؛ کلیدها از Secrets؛ راهنما `docs/PAYMENT_ACTIVATION_FA.md`. یادداشت برای مالک: دو پک ۱۵تایی (۳۰ بلیت، ۳۸٬۰۰۰ تومان) هنوز ارزان‌تر از نسخهٔ کامل (۴۹٬۰۰۰) همهٔ دنیاها را باز می‌کند.

## English

See the HANDOFF PROMPT below — it is self-contained.

### HANDOFF PROMPT

**DEADLINE — the game must be ready for submission to the Iran Video Game Festival (جشنوارهٔ بازی‌های ویدئویی ایران) by Saturday 5 Dey 1405 = 2026-12-26. Prioritise work that serves that submission (polished, stable build; trailer/screenshots; store-style description — draft in `docs/FESTIVAL_SUBMISSION.md`) over post-launch features.**

You are continuing development of the Android platformer «معمولیِ دونده» (Naghi runner), a Godot 4.3-stable game (GL Compatibility renderer). Config version 1.0.0 / versionCode 19 (set by the owner on 2026-12-19; change it only when the owner asks).

- Repo: GitHub `Aboumansour111/naghi-platformer`, branch `main`. Last handed-off commit: f79f76f982c0ecdbe872067bb1399fa5116074d2. Check the latest sha on main before starting.
- Build/test: Godot 4.3 stable. Import once with `godot --headless --path . --import`. Smoke test: `godot --headless --path . -- --smoke` (full; long) or `--smoke --only=N` (N = level id 1..51; 0 = movement checks; 98 = order/economy checks; 99 = shop + wardrobe + clock guard + restore checks) or `--smoke --part=checks` (everything but the bot playthroughs, ~15 min). Prints `SMOKE OK` / `SMOKE ONLY … OK` or a failure. Screenshots need a real renderer: `xvfb-run -a godot --path . --rendering-driver opengl3 --resolution 1280x720 -- --shots=$PWD/shots`.
- CI: `.github/workflows/build.yml` (headless smoke, xvfb screenshots uploaded as artifact `screenshots`, debug APK artifact `naghi-1.0.0-debug-apk`; release APK only with secrets). A run takes ~40–60 minutes.
- Code map: `scripts/level.gd` (base level; world intro card call at level start), `scripts/levelN.gd` (51 levels), `scripts/player.gd`, `scripts/hud.gd` (HUD; touch buttons placed by `BTN_BASE` / `btn_centre()` / `_place_btn()` from the size + left-handed settings; pause menu; victory + record badge; first-play tutorial), `scripts/game.gd` (autoload: save, economy, settings incl. `btn_size`, `left_handed`, `vibrate_on`, `music_vol`, `sfx_vol`, `open_settings()`; clock guard `last_seen`/`clock_back()`/`note_today()`; `restore_purchases()`; `story_seen`, `intro_seen`), `scripts/story.gd` (opening comic `COMIC`, world lines `WORLD_LINES`, `show_comic()`, `world_card()`), `scripts/outfits.gd` (wardrobe; recolour shader; `HatOverlay` draws painted hat PNGs `assets/sprites/hat_<id>.png` using `PAINTED` [width, bottom y, x offset] with per-pose anchors `HEAD`/`TILT`; the space helmet stays code-drawn glass), `scripts/bg_tex.gd` (backgrounds and comic panels are `.webp` imported as Image and turned into textures), `scripts/world_look.gd`, `scripts/store/fake_store.gd` + `fake_ads.gd` (fake drivers; a real driver must implement `purchase(sku, done)`, `consume(sku, done)`, `owned_skus()` and `price_of(sku)`), `tests/smoke.gd`.

STANDING RULES (do not break):
- No changes to physics, movement values, camera, music (asset or how it plays; the volume slider at 1.0 = unchanged), `CHASER_SLOWER=50`, or the «پلنگ مازندران» lines.
- Keep 51 levels and 3 free worlds; coins never buy outfits; Azerbaijan world default outfit unchanged until the owner decides.
- No INTERNET permission, no gradle build, no version/signing/package changes without the owner's explicit approval.
- Commit messages in Persian, one feature per commit. Tests + CI green; stop after 2 failed CI fix attempts per change and report.
- APK growth only from new art, offset by size savings. Never claim the game was tested on a phone.

DONE on 2026-12-18 (phase A):
1. Painted hats: 7 hand-painted PNG hats (beanie, namad, kasket, araghchin, cap, straw, crown; ≤160 px, ~170 KB total) replace the code-drawn ones; same per-pose anchors/tilt/facing flip. Checked in CI hat galleries `01i_hat_gallery_1/2/3.png` and `01h_wardrobe_orange_beanie.png`.
2. APK size: 54 backgrounds JPEG→WebP q85 (14.4 → 8.2 MB), 16 large textures lossy WebP 0.9 (~2 MB less). Before: 74.7 MB debug APK. After: 66.9 MB debug APK artifact (67,433,770 bytes APK; CI run 50191256085 green). About 46 MB of the APK is the engine's native libraries for two ABIs (armeabi-v7a + arm64-v8a); dropping armeabi-v7a in `export_presets.cfg` would save ~22 MB but excludes old 32-bit phones — owner decision, not done. Music untouched.
3. External review: clock-rollback guard (no daily gift, streak day or ad-cap reset while the date is earlier than the latest seen), restore purchases on start (full version only), project.godot description fixed (51 levels in 12 worlds).
4. Control settings window («تنظیمات», main menu top-left + pause menu): button size small/normal/large, left-handed layout, vibration, separate music and SFX volume; saved in `user://progress.cfg` [settings]. Screenshots `01l_settings.png`, `02b_controls_left_big.png`.
5. Story: 4-panel painted opening comic with Persian captions (skippable, shown once before the first level, replay via «درباره» → «داستان نقی»; existing players who already saw the tutorial skip it) and a world intro card at each world's first level, once per world (name, funny line, strip of the world's own background). Art 330 KB. Screenshots `01m_comic_1.png`, `01m_comic_3.png`, `02c_world_card.png`.

DONE on 2026-12-18 (phase B, owner-approved additive mechanics):
6. New mechanic ROLLERS (`scripts/roller.gd`; `level.gd` `ROLLERS = [[x0, x1, period, "melon"|"tire", phase]]` in FINAL coordinates, i.e. after the remix stretch, not shifted): world 1 rolling watermelons (levels 1, 2, 4, 5, 6; gentle intro + hint in level 1), world 2 rolling lorry tyres (8, 9, 10, 29; hint in 8). Side = one heart, landing on top = bounce. Code-drawn, no new art. Smoke test checks every stretch is on one ground segment with no crate/pillar/pipe/wall.
7. Snow world: ICE patches now in all four Azerbaijan levels (16, 17, 18 added). Base movement values untouched.
8. End-of-world climax: level 31 (last of Turkey) goose stampede and level 33 (last of Syria) mad ram chase on the run-in to the goal (parked CHASERS like the level 29 truck). All other worlds already end with a boss or chase. Every world's last level ends with a fireworks party + toast (`_world_end_party`).
9. World card shows the world's mechanic (`MECH_LINES` in `scripts/story.gd`).
10. Goals: victory screen + pause menu show three chips (all coins / under par / no hit) from the saved record bits (`hud.objectives_row`). Star maths and economy unchanged.
11. World 1 souvenir «بستهٔ چای شمال» (level 4, `assets/sprites/souvenir_tea.png`, 14 KB); all 12 worlds now have one; `SOUVENIR_TOTAL` 39.
12. Nowruz event (offline, device date 20 Mar–2 Apr, clock-rollback guard): menu ribbon, petals in levels, a once-per-year «عیدی» of `NOWRUZ_EIDI` = 2 tickets (owner may change).

13. Second mechanic for worlds 3-12 (2026-12-18, owner said the mechanics felt repetitive): `scripts/gadget.gd` (code-drawn) + `GADGETS = [[kind, x0, x1, p, q]]` in `level.gd`, FINAL coordinates like `ROLLERS`. Turkey `lantern` swinging lanterns (11, 12, 30); Syria `pad` spring cushions (13, 14, 32); Azerbaijan `icicle` falling icicles (15, 16, 18); Khuzestan `belt` sugar-cane conveyor (19, 20, 22); Hormozgan `crab` (23, 34); space `portal` pairs (25, 26, 36); Kerman `devil` dust devils (27, 28, 38); Isfahan `boost` tiles (40, 41, 42); Fars `spear` traps (44, 45, 46); Golestan `bees` (48, 49). Hint in the first level that uses each; `MECH_LINES` updated. Smoke: unit checks in `_v15_checks`, every stretch passes `_roller_zone_checks` (portal: both mouths).

REMAINING, in priority order:
1. Festival submission (by 2026-12-26): owner reviews `docs/FESTIVAL_SUBMISSION.md`, picks screenshots, records a 30–60 s trailer on a real phone, owner tests the build on a phone.
2. Owner decision: drop armeabi-v7a to cut ~22 MB?
3. Owner decision: should the whole Azerbaijan world default to the jacket?
4. Real Adivery / Poolakey integration — needs App IDs and approval for INTERNET + gradle.
5. Release keystore: DONE 2026-12-19 (GitHub Secrets; cert SHA-256 aa8e38d3…b10f; owner holds the backup). Cafe Bazaar upload only after the owner confirms the keystore backup.
