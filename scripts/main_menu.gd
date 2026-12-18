extends Control
## Main menu: painted village backdrop, hero, Persian title and a play button.

const BgTex = preload("res://scripts/bg_tex.gd")
const Story = preload("res://scripts/story.gd")

var _hero: TextureRect
var _truck: TextureRect
var _play_btn: Control
var _t := 0.0
var _title: Control
var _shadow: TextureRect


func _ready() -> void:
	Game.full(self)
	var far := TextureRect.new()
	far.texture = BgTex.load_tex("res://assets/bg/bg_far.webp")
	far.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	far.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	Game.full(far)
	add_child(far)

	var mid := TextureRect.new()
	mid.texture = load("res://assets/bg/bg_mid.png")
	mid.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	mid.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	Game.place(mid, [0, 0.42, 1, 0.92])
	add_child(mid)

	var ground := TextureRect.new()
	ground.texture = load("res://assets/sprites/ground.png")
	ground.stretch_mode = TextureRect.STRETCH_TILE
	ground.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	Game.place(ground, [0, 1, 1, 1], [0, -150, 0, 0])
	add_child(ground)

	var truck := TextureRect.new()
	truck.texture = load("res://assets/sprites/camper.png")
	truck.name = "Truck"
	add_child(truck)
	_truck = truck

	# v0.11 menu polish: soft shadow under the hero's feet
	_shadow = _make_shadow()
	add_child(_shadow)

	_hero = TextureRect.new()
	_hero.texture = load("res://assets/sprites/hero_victory.png")
	_hero.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_hero.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT
	_hero.size = Vector2(255, 300)
	_hero.pivot_offset = Vector2(127, 300)
	add_child(_hero)

	# v0.1.3c menu: title, big play button, then one row of level cards with their stars
	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 10)
	Game.place(box, [0.33 if Game.LEVEL_COUNT > 8 else 0.38, 0.0, 1.0, 0.88], [0, 10, -20, 0])
	add_child(box)

	var title := Game.make_label(Game.title(), 88 if Game.LEVEL_COUNT > 4 else 104, Color(1.0, 0.86, 0.35), 18)
	title.name = "Title"
	title.pivot_offset = Vector2(300, 60)
	title.add_theme_constant_override("outline_size", 22)
	title.add_theme_constant_override("shadow_offset_y", 7)
	title.add_theme_constant_override("shadow_offset_x", 3)
	title.add_theme_color_override("font_shadow_color", Color(0.15, 0.06, 0.0, 0.55))
	box.add_child(title)
	_title = title
	var sub := Game.make_label("پلنگ مازندران راهی سفر شده!", 34, Color(1, 0.98, 0.9), 10)
	sub.name = "Subtitle"
	box.add_child(sub)
	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(0, 8)
	box.add_child(spacer)
	var cont := Game.continue_id()
	var play := Game.make_button("بزن بریم!" if cont == 1 else "ادامه: مرحلهٔ %s" % Game.fa(Game.pos_of(cont)), Vector2(420, 104) if Game.LEVEL_COUNT > 4 else Vector2(400, 110))
	play.name = "PlayButton"
	play.texture_normal = load("res://assets/ui/button_play.png")   # v0.11: warm orange = the main action
	(play.get_child(0) as Label).add_theme_color_override("font_color", Color.WHITE)
	(play.get_child(0) as Label).add_theme_color_override("font_outline_color", Color(0.42, 0.14, 0.02))
	play.pressed.connect(func():
		if not Game.story_seen and not Game.screenshot_mode:   # v0.15: the opening comic, once
			Story.show_comic(get_tree(), func(): Game.play_or_gate(cont))
		else:
			Game.play_or_gate(cont))
	box.add_child(play)
	_play_btn = play
	var spacer2 := Control.new()
	spacer2.custom_minimum_size = Vector2(0, 6)
	box.add_child(spacer2)

	# v0.5.1: levels live on their own painted world pages (scripts/level_select.gd)
	var levels := Game.make_button("مراحل", Vector2(280, 74))
	levels.name = "LevelsButton"
	levels.pressed.connect(open_level_select)
	box.add_child(levels)

	var hint := Game.make_label("سکه جمع کن، روی غازها بپر، چای بخور و به ماشین آخر مرحله برس!" + (Game.SEP + "سوغاتی: %s از %s" % [Game.fa(Game.souvenirs.size()), Game.fa(Game.SOUVENIR_TOTAL)] if Game.unlocked >= 11 or Game.UNLOCK_ALL_FOR_TESTING else ""), Game.FS.small, Color(1, 1, 1, 0.95), 7)
	var ribbon := ColorRect.new()   # v0.11: dark ribbon so the hint reads on any ground
	ribbon.name = "HintRibbon"
	ribbon.color = Color(0.1, 0.05, 0.0, 0.42)
	ribbon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	Game.place(ribbon, [0, 1, 1, 1], [0, -64, 0, -10])
	add_child(ribbon)
	Game.place(hint, [0, 1, 1, 1], [0, -60, 0, -14])
	add_child(hint)

	var ver := Game.make_label("نسخهٔ " + Game.fa(str(ProjectSettings.get_setting("application/config/version", ""))), 18, Color(1, 1, 1, 0.8), 4)
	ver.position = Vector2(16, 10)
	add_child(ver)

	var snd := Game.make_sound_toggles(Vector2(190, 60))
	snd.name = "SoundToggles"
	Game.place(snd, [0, 0, 0, 0], [16, 40, 410, 100])  # top-left, under the version (clear of the title)
	add_child(snd)

	var about := Game.make_button("درباره", Vector2(210, 60))
	about.name = "AboutButton"
	Game.place(about, [1, 0, 1, 0], [-226, 40, -16, 100])
	about.pressed.connect(_show_about)
	add_child(about)

	var shop := Game.make_button("فروشگاه", Vector2(210, 60))   # v0.8: in-game coins only
	shop.name = "ShopButton"
	Game.place(shop, [1, 0, 1, 0], [-226, 110, -16, 170])
	shop.pressed.connect(open_shop)
	add_child(shop)

	var settings := Game.make_button("تنظیمات", Vector2(230, 60))   # v0.15 controls + volumes
	settings.name = "SettingsButton"
	Game.place(settings, [0, 0, 0, 0], [16, 180, 246, 240])   # top-left, under the daily button
	settings.pressed.connect(func():
		if get_tree().root.find_child("Settings", false, false) == null:
			Game.open_settings())
	add_child(settings)

	var streak := Game.current_streak()
	var dtext := "چالش روزانه" + (Game.SEP + "%s روز" % Game.fa(streak) if streak > 0 else "")
	var daily := Game.make_button(dtext, Vector2(394, 60))
	daily.name = "DailyButton"
	Game.place(daily, [0, 0, 0, 0], [16, 110, 410, 170])  # top-left, under the sound toggles (clear of title + hero)
	daily.pressed.connect(_show_daily)
	add_child(daily)
	if not Game.daily_done_today():
		var tw := daily.create_tween().set_loops()
		daily.pivot_offset = Vector2(197, 30)
		tw.tween_property(daily, "scale", Vector2(1.05, 1.05), 0.6).set_trans(Tween.TRANS_SINE)
		tw.tween_property(daily, "scale", Vector2.ONE, 0.6).set_trans(Tween.TRANS_SINE)

	if Game.nowruz_active():   # v0.15 Nowruz event: a ribbon (and the year's عیدی, once)
		var eidi := Game.claim_nowruz_eidi()
		var rib := PanelContainer.new()
		rib.name = "NowruzRibbon"
		var rsb := StyleBoxFlat.new()
		rsb.bg_color = Color(0.12, 0.45, 0.2, 0.92)
		rsb.border_color = Color(1, 0.84, 0.35)
		rsb.set_border_width_all(4)
		rsb.set_corner_radius_all(18)
		rsb.content_margin_left = 22
		rsb.content_margin_right = 22
		rib.add_theme_stylebox_override("panel", rsb)
		rib.add_child(Game.make_label("نوروزتان پیروز! سبزه، سمنو و نقی!" + (Game.SEP + "عیدی: %s بلیت" % Game.fa(Game.NOWRUZ_EIDI) if eidi else ""), Game.FS.small, Color(1, 0.97, 0.85), 7))
		add_child(rib)
		Game.place(rib, [0.5, 1, 0.5, 1], [-330, -128, 330, -74])
		if eidi:
			Game.play_sfx("powerup", 0.0, -4.0)

	if Game.pending_world >= 0:   # Phase B: a "next level" in a locked world lands on that world's page
		call_deferred("open_level_select")
	Game.play_music(true)
	resized.connect(_layout)
	_layout()
	_intro([title, sub, play, levels, snd, daily, about, shop, settings])


## v0.11 menu polish: a short staggered fade/pop-in (visual only; buttons work from the first frame).
func _intro(nodes: Array) -> void:
	var i := 0
	for n in nodes:
		var c: Control = n
		c.modulate.a = 0.0
		var tw := c.create_tween()
		tw.tween_interval(0.05 * i)
		tw.tween_property(c, "modulate:a", 1.0, 0.35).set_trans(Tween.TRANS_SINE)
		i += 1
	_title.scale = Vector2(0.7, 0.7)
	_title.create_tween().tween_property(_title, "scale", Vector2.ONE, 0.55) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _make_shadow() -> TextureRect:
	var g := Gradient.new()
	g.set_color(0, Color(0, 0, 0, 0.45))
	g.set_color(1, Color(0, 0, 0, 0))
	var gt := GradientTexture2D.new()
	gt.gradient = g
	gt.fill = GradientTexture2D.FILL_RADIAL
	gt.fill_from = Vector2(0.5, 0.5)
	gt.fill_to = Vector2(0.5, 0.0)
	gt.width = 128
	gt.height = 128
	var t := TextureRect.new()
	t.name = "HeroShadow"
	t.texture = gt
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_SCALE
	t.size = Vector2(240, 44)
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return t


func _layout() -> void:
	var s := size
	var ground_y := s.y - 150 + 26
	_hero.position = Vector2(s.x * 0.2 - 127, ground_y - 300)
	_shadow.position = Vector2(s.x * 0.2 - 120, ground_y - 26)
	_truck.position = Vector2(maxf(-60.0, s.x * 0.2 - 380), ground_y - _truck.texture.get_height() + 14)


func _process(delta: float) -> void:
	_t += delta
	_hero.scale = Vector2(1.0 + sin(_t * 3.0) * 0.015, 1.0 - sin(_t * 3.0) * 0.015)
	if _title and _t > 0.6:   # slow, small sway of the title after its pop-in
		_title.rotation = sin(_t * 1.3) * 0.015
	if _play_btn and not _play_btn.is_pressed():   # gentle "press me" pulse
		var k := 1.0 + 0.035 * sin(_t * 4.0)
		_play_btn.scale = Vector2(k, k)


const ABOUT_TEXT := """موسیقی: آهنگ ورزشی و شاد که مخصوص همین بازی ساخته شده (۱۴۴ ضرب، ر ماژور)؛ بدون استفاده از ضبط یا ملودی کس دیگر.
نسخهٔ محلی مازندرانی قبلی با سامپل‌های CC0 از Freesound (نی: aliaref، کمانچه: mrsjones، دایره: cabled_mess، HarpDave، subax) در پوشهٔ tools نگه داشته شده.
متن کامل: assets/audio/LICENSE-music.txt
فونت: Vazirmatn (مجوز OFL)"""


func open_level_select() -> void:
	if find_child("LevelSelect", true, false):
		return
	var ls: Control = preload("res://scripts/level_select.gd").new()
	var cont := Game.continue_id()
	ls.world = ls.world_of(cont)
	if Game.pending_world >= 0:
		ls.world = Game.pending_world
		Game.pending_world = -1
	add_child(ls)


func open_shop() -> void:
	if find_child("ShopPanel", true, false):
		return
	add_child(preload("res://scripts/shop.gd").new())


func _show_about() -> void:
	if find_child("AboutPanel", true, false):
		return
	var dim := ColorRect.new()
	dim.name = "AboutPanel"
	dim.color = Color(0, 0, 0, 0.55)
	Game.full(dim)
	add_child(dim)
	var panel := Game.make_panel(Vector2(980, 520))
	Game.place(panel, [0.5, 0.5, 0.5, 0.5], [-490, -260, 490, 260])
	dim.add_child(panel)
	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 12)
	Game.place(box, [0, 0, 1, 1], [40, 30, -40, -30])
	panel.add_child(box)
	box.add_child(Game.make_label("درباره", Game.FS.head, Color(1.0, 0.86, 0.35), 10))
	var txt := Game.make_label(ABOUT_TEXT, Game.FS.small, Color.WHITE, 6)
	txt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	txt.custom_minimum_size = Vector2(880, 0)
	box.add_child(txt)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 24)
	box.add_child(row)
	var story := Game.make_button("داستان نقی", Vector2(260, 76))   # v0.15: replay the opening comic
	story.name = "StoryButton"
	story.pressed.connect(func(): Story.show_comic(get_tree()))
	row.add_child(story)
	var close := Game.make_button("باشه", Vector2(220, 76))
	close.name = "AboutClose"
	close.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	close.pressed.connect(dim.queue_free)
	row.add_child(close)


func _show_daily() -> void:
	if find_child("DailyPanel", true, false):
		return
	var dim := ColorRect.new()
	dim.name = "DailyPanel"
	dim.color = Color(0, 0, 0, 0.55)
	Game.full(dim)
	add_child(dim)
	var panel := Game.make_panel(Vector2(900, 470))
	Game.place(panel, [0.5, 0.5, 0.5, 0.5], [-450, -235, 450, 235])
	dim.add_child(panel)
	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 14)
	Game.place(box, [0, 0, 1, 1], [40, 30, -40, -30])
	panel.add_child(box)
	box.add_child(Game.make_label("چالش امروز", Game.FS.head, Color(1.0, 0.86, 0.35), 10))
	var c := Game.daily_challenge()
	var goal := Game.make_label(str(c.text), Game.FS.big, Color.WHITE, 8)
	goal.name = "DailyGoal"
	goal.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	goal.custom_minimum_size = Vector2(800, 0)
	box.add_child(goal)
	var streak := Game.current_streak()
	var st := "امروز انجامش دادی! فردا یک چالش تازه." if Game.daily_done_today() \
		else ("%s روز پشت‌سرهم؛ امروز هم بزن که قطع نشه!" % Game.fa(streak) if streak > 0 else "هر روز یکی بزن تا رکورد روزهای پشت‌سرهمت بالا بره.")
	box.add_child(Game.make_label(st, Game.FS.small, Color(1, 0.92, 0.75), 6))
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 18)
	box.add_child(row)
	var go := Game.make_button("بزن بریم!", Vector2(260, 84))
	go.name = "DailyStart"
	go.pressed.connect(Game.start_daily)
	row.add_child(go)
	var close := Game.make_button("بعداً", Vector2(200, 84))
	close.name = "DailyClose"
	close.pressed.connect(dim.queue_free)
	row.add_child(close)


func _on_play() -> void:
	_play_btn.emit_signal("pressed")


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("jump"):
		_on_play()
