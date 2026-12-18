extends RefCounted
## v0.15 story: the opening comic (4 painted panels, Persian captions, skippable; shown once before the
## first level, replayable from «درباره») and the world intro card at the start of each world's first
## level (world name + one funny line over a strip of the world's own background; once per world).
## Panels: assets/story/comic1..4.webp, imported as Image like the backgrounds (BgTex).

const BgTex = preload("res://scripts/bg_tex.gd")
const LALEZAR: FontFile = preload("res://assets/fonts/Lalezar-Regular.ttf")

const COMIC := [
	["res://assets/story/comic1.webp", "این نقی معمولی است؛ کشتی‌گیرِ یک روستای شمالی، با سبیلی که آوازه‌اش از خودش جلوتر رفته."],
	["res://assets/story/comic2.webp", "یک شب نقشهٔ سفر را پهن کرد: از شمال تا تهران، بعد کوه و کویر و دریا... و باز هم دورتر!"],
	["res://assets/story/comic3.webp", "ولی غازهای ده قسم خورده‌اند نگذارند کسی بی‌اجازه از روستا بیرون برود."],
	["res://assets/story/comic4.webp", "بندِ کفش‌ها سفت، فلاسکِ چای پر... نقی راه افتاد!"],
]

## one funny line per display world (same order as level_select.gd WORLDS)
const WORLD_LINES := [
	"چای دم است و غازها عصبانی؛ یعنی همه‌چیز عادی است!",
	"جاده باد دارد، سنگ دارد، کامیون دارد... فقط آرامش ندارد.",
	"مرغ‌های دریایی استانبول به ساندویچ نقی چشم دوخته‌اند!",
	"این‌جا حتی آدم‌بدها هم با چوب‌پنبه شلیک می‌کنند!",
	"یخ لیز است و قوچ کله‌شق؛ نقی از هر دو کله‌شق‌تر!",
	"گرما پنجاه درجه، نقی با کت‌وشلوار. سؤالی نیست؟",
	"دریا آبی، خاک رنگارنگ، آفتاب بی‌رحم!",
	"جاذبه کم است، ولی اشتهای نقی نه!",
	"داغ‌ترین جای زمین؛ نقی فلاسک چای را محکم گرفته!",
	"سی‌وسه پل دارد، ولی نقی از روی همه‌اش می‌پرد!",
	"تخت جمشید منتظر یک قهرمانِ سبیلو بود.",
	"آخر سفر نزدیک است؛ گل‌ها هم برای نقی دست می‌زنند!",
]
## v0.15: each world's signature mechanic, shown on the world card under the funny line
const MECH_LINES := [
	"ویژه: هندوانه‌های قِل‌خوران و تخته‌های پوسیده!",
	"ویژه: باد جاده و لاستیک‌های قِل‌خوران!",
	"ویژه: سوار بالن شو، از فانوس‌های تابان رد شو؛ آخرش غازها دنبالتن!",
	"ویژه: تفنگ چوب‌پنبه‌ای و تشک فنری؛ آخرش قوچ دیوانه!",
	"ویژه: یخ لیز است و قندیل‌ها می‌ریزند!",
	"ویژه: دکمهٔ دَش و نوار نقالهٔ نیشکر!",
	"ویژه: زیر آب نفس بگیر؛ خرچنگ‌های بندری!",
	"ویژه: جاذبهٔ کم، شهاب‌سنگ و دروازه‌های فضایی!",
	"ویژه: شن روان و گردبادهای کویر!",
	"ویژه: کبوترها، موتور و کاشی‌های تندرو!",
	"ویژه: ستون‌ها، تاب‌ها و تله‌های نیزه!",
	"ویژه: از طناب‌ها تاب بخور؛ مواظب زنبورها باش!",
]


static func worlds() -> Array:
	return preload("res://scripts/level_select.gd").WORLDS


## Display world index whose first level is this level id, or -1.
static func world_starting_at(id: int) -> int:
	var pos: int = Game.pos_of(id)
	var ws := worlds()
	for wi in ws.size():
		if int(ws[wi].from) == pos:
			return wi
	return -1


## The comic as a full-screen layer. on_done is called once, after the last panel or «رد کردن».
static func show_comic(tree: SceneTree, on_done := Callable()) -> CanvasLayer:
	Game.story_seen = true
	Game._save()
	var cl := ComicLayer.new()
	cl.name = "Comic"
	cl.layer = 95
	cl.process_mode = Node.PROCESS_MODE_ALWAYS
	cl.on_done = on_done
	tree.root.add_child(cl)
	return cl


class ComicLayer extends CanvasLayer:
	var on_done := Callable()
	var page := -1
	var img: TextureRect
	var cap: Label
	var dots: Array = []
	var _done := false

	func _ready() -> void:
		var root := Control.new()
		root.name = "Root"
		add_child(root)
		Game.full(root)
		var bg := ColorRect.new()
		bg.color = Color(0.06, 0.04, 0.02)
		root.add_child(bg)
		Game.full(bg)
		img = TextureRect.new()
		img.name = "Panel"
		img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		img.mouse_filter = Control.MOUSE_FILTER_IGNORE
		root.add_child(img)
		Game.full(img)
		var rib := ColorRect.new()   # caption ribbon
		rib.color = Color(0.1, 0.05, 0.0, 0.72)
		rib.mouse_filter = Control.MOUSE_FILTER_IGNORE
		root.add_child(rib)
		Game.place(rib, [0, 1, 1, 1], [0, -150, 0, 0])
		cap = Game.make_label("", Game.FS.big, Color(1, 0.96, 0.85), 8)
		cap.name = "Caption"
		cap.add_theme_font_override("font", LALEZAR)
		cap.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		cap.mouse_filter = Control.MOUSE_FILTER_IGNORE
		root.add_child(cap)
		Game.place(cap, [0.06, 1, 0.94, 1], [0, -146, 0, -30])
		var dot_row := HBoxContainer.new()
		dot_row.alignment = BoxContainer.ALIGNMENT_CENTER
		dot_row.add_theme_constant_override("separation", 12)
		dot_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		root.add_child(dot_row)
		Game.place(dot_row, [0, 1, 1, 1], [0, -28, 0, -10])
		for i in COMIC.size():
			var d := ColorRect.new()
			d.custom_minimum_size = Vector2(14, 14)
			d.mouse_filter = Control.MOUSE_FILTER_IGNORE
			dot_row.add_child(d)
			dots.append(d)
		var tap := Button.new()   # the whole screen: next panel
		tap.name = "NextTap"
		tap.flat = true
		tap.focus_mode = Control.FOCUS_NONE
		tap.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
		tap.add_theme_stylebox_override("hover", StyleBoxEmpty.new())
		tap.add_theme_stylebox_override("pressed", StyleBoxEmpty.new())
		root.add_child(tap)
		Game.full(tap)
		tap.pressed.connect(next)
		var skip := Game.make_button("رد کردن", Vector2(200, 64))
		skip.name = "SkipButton"
		root.add_child(skip)
		Game.place(skip, [1, 0, 1, 0], [-220, 18, -20, 82])
		skip.pressed.connect(finish)
		next()

	func next() -> void:
		if _done:
			return
		page += 1
		if page >= COMIC.size():
			finish()
			return
		img.texture = BgTex.load_tex(COMIC[page][0])
		cap.text = COMIC[page][1]
		for i in dots.size():
			(dots[i] as ColorRect).color = Color(1, 0.8, 0.3) if i == page else Color(1, 1, 1, 0.35)
		img.modulate.a = 0.0
		img.pivot_offset = img.size / 2.0
		img.scale = Vector2(1.06, 1.06)
		var tw := img.create_tween().set_parallel()
		tw.tween_property(img, "modulate:a", 1.0, 0.4)
		tw.tween_property(img, "scale", Vector2.ONE, 5.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		cap.modulate.a = 0.0
		cap.create_tween().tween_property(cap, "modulate:a", 1.0, 0.5).set_delay(0.2)

	func finish() -> void:
		if _done:
			return
		_done = true
		queue_free()
		if on_done.is_valid():
			on_done.call()


## The world intro card over the HUD: a strip of the world's background, its name in Lalezar and the
## funny line. It ignores touches (the level is already playable) and fades out after ~3.5 s.
static func world_card(parent: Control, wi: int) -> Control:
	var w: Dictionary = worlds()[wi]
	var card := Control.new()
	card.name = "WorldCard"
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(card)
	Game.place(card, [0.5, 0, 0.5, 0], [-400, 86, 400, 436])
	var frame := Panel.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.1, 0.05, 0.0, 0.85)
	sb.border_color = Color(1, 0.8, 0.35)
	sb.set_border_width_all(5)
	sb.set_corner_radius_all(22)
	sb.shadow_color = Color(0, 0, 0, 0.4)
	sb.shadow_size = 12
	frame.add_theme_stylebox_override("panel", sb)
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(frame)
	Game.full(frame)
	var art := TextureRect.new()
	art.name = "Art"
	art.texture = BgTex.load_tex(str(w.bg))
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	art.clip_contents = true
	card.add_child(art)
	Game.place(art, [0, 0, 1, 0], [10, 10, -10, 150])
	var shade := ColorRect.new()   # darkens the lower half of the strip under the name
	shade.color = Color(0.1, 0.05, 0.0, 0.35)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(shade)
	Game.place(shade, [0, 0, 1, 0], [10, 90, -10, 150])
	var small := Game.make_label("دنیای %s" % Game.fa(wi + 1), Game.FS.small, Color(1, 0.92, 0.7), 6)
	card.add_child(small)
	Game.place(small, [0, 0, 1, 0], [0, 16, 0, 48])
	var title := Game.make_label(str(w.name), 64, Color(1, 0.86, 0.35), 14)
	title.name = "WorldName"
	title.add_theme_font_override("font", LALEZAR)
	card.add_child(title)
	Game.place(title, [0, 0, 1, 0], [0, 58, 0, 150])
	var line := Game.make_label(WORLD_LINES[wi] if wi < WORLD_LINES.size() else "", Game.FS.body, Color(1, 0.97, 0.88), 7)
	line.name = "WorldLine"
	line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	card.add_child(line)
	Game.place(line, [0, 0, 1, 0], [24, 156, -24, 286])
	var mech := Game.make_label(MECH_LINES[wi] if wi < MECH_LINES.size() else "", Game.FS.body, Color(1, 0.82, 0.3), 7)
	mech.name = "WorldMech"
	mech.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	card.add_child(mech)
	Game.place(mech, [0, 0, 1, 1], [24, 290, -24, -10])
	card.modulate.a = 0.0
	card.pivot_offset = Vector2(400, 175)
	card.scale = Vector2(0.85, 0.85)
	var tw := card.create_tween()
	tw.set_parallel()
	tw.tween_property(card, "modulate:a", 1.0, 0.35)
	tw.tween_property(card, "scale", Vector2.ONE, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.chain().tween_interval(3.2)
	tw.chain().tween_property(card, "modulate:a", 0.0, 0.6)
	tw.chain().tween_callback(card.queue_free)
	return card
