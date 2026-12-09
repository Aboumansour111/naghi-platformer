extends Control
## Main menu: painted village backdrop, hero, Persian title and a play button.

var _hero: TextureRect
var _truck: TextureRect
var _play_btn: Control
var _t := 0.0


func _ready() -> void:
	Game.full(self)
	var far := TextureRect.new()
	far.texture = load("res://assets/bg/bg_far.jpg")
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
	box.add_child(title)
	var sub := Game.make_label("پلنگ مازندران راهی سفر شده!", 34, Color(1, 0.98, 0.9), 10)
	sub.name = "Subtitle"
	box.add_child(sub)
	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(0, 8)
	box.add_child(spacer)
	var cont := Game.unlocked if Game.unlocked > 1 and not Game.best.has(Game.unlocked) else 1
	var play := Game.make_button("بزن بریم!" if cont == 1 else "ادامه: مرحلهٔ %s" % Game.fa(cont), Vector2(380, 94) if Game.LEVEL_COUNT > 4 else Vector2(400, 110))
	play.name = "PlayButton"
	play.pressed.connect(func(): Game.goto_level(cont))
	box.add_child(play)
	_play_btn = play
	var spacer2 := Control.new()
	spacer2.custom_minimum_size = Vector2(0, 6)
	box.add_child(spacer2)

	# v0.2: up to 4 cards per row (7 levels = two rows), centred
	var row := GridContainer.new()
	row.name = "LevelRow"
	row.columns = 5 if Game.LEVEL_COUNT > 12 else 6 if Game.LEVEL_COUNT > 10 else 5 if Game.LEVEL_COUNT > 8 else mini(4, Game.LEVEL_COUNT)  # v0.3: 10 levels = two rows of 5
	row.add_theme_constant_override("h_separation", 12)
	row.add_theme_constant_override("v_separation", 4)
	row.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	box.add_child(row)
	for n in range(1, Game.LEVEL_COUNT + 1):
		var card := VBoxContainer.new()
		card.add_theme_constant_override("separation", 2)
		row.add_child(card)
		var open := Game.UNLOCK_ALL_FOR_TESTING or Game.unlocked >= n
		var lb := Game.make_button("%s. %s" % [Game.fa(n), Game.LEVEL_NAMES.get(n, "")] if open else "قفل", Vector2(150, 48) if Game.LEVEL_COUNT > 12 else Vector2(142, 58) if Game.LEVEL_COUNT > 10 else Vector2(152, 62) if Game.LEVEL_COUNT > 8 else Vector2(180, 66))
		lb.name = "Level%dButton" % n
		if open:
			lb.pressed.connect(func(): Game.goto_level(n))
		else:
			lb.disabled = true
			lb.modulate = Color(0.55, 0.55, 0.55, 0.85)
		card.add_child(lb)
		var stars := HBoxContainer.new()
		stars.alignment = BoxContainer.ALIGNMENT_CENTER
		stars.add_theme_constant_override("separation", 2)
		card.add_child(stars)
		var got := int(Game.best.get(n, {}).get("stars", 0))
		for k in 3:
			var st := TextureRect.new()
			st.texture = load("res://assets/ui/star.png")
			st.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			st.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			st.custom_minimum_size = Vector2(24, 22) if Game.LEVEL_COUNT > 12 else Vector2(30, 28)
			st.modulate = Color.WHITE if k < got else Color(0.2, 0.15, 0.1, 0.45)
			stars.add_child(st)
		if Game.LEVEL_COUNT <= 12 and Game.best.has(n) and Game.best[n].has("time"):  # v0.5: 3 rows, no room
			var bt := Game.make_label(Game.fa_time(float(Game.best[n].time)), 20, Color(1, 0.95, 0.75), 5)
			card.add_child(bt)

	var hint := Game.make_label("سکه جمع کن، روی غازها بپر، چای بخور و به ماشین آخر مرحله برس!" + ("  ·  سوغاتی: %s از ۲" % Game.fa(Game.souvenirs.size()) if Game.unlocked >= 11 or Game.UNLOCK_ALL_FOR_TESTING else ""), 26, Color(1, 1, 1, 0.95), 7)
	Game.place(hint, [0, 1, 1, 1], [0, -60, 0, -14])
	add_child(hint)

	var ver := Game.make_label("نسخهٔ " + Game.fa(str(ProjectSettings.get_setting("application/config/version", ""))), 18, Color(1, 1, 1, 0.8), 4)
	ver.position = Vector2(16, 10)
	add_child(ver)

	var snd := Game.make_sound_toggles(Vector2(200, 64))
	snd.name = "SoundToggles"
	Game.place(snd, [0, 0, 0, 0], [12, 40, 436, 104])  # top-left, under the version (clear of the title)
	add_child(snd)

	var about := Game.make_button("درباره", Vector2(170, 64))
	about.name = "AboutButton"
	Game.place(about, [1, 0, 1, 0], [-186, 12, -16, 76])
	about.pressed.connect(_show_about)
	add_child(about)

	var streak := Game.current_streak()
	var dtext := "چالش روزانه" + ("  ·  %s روز" % Game.fa(streak) if streak > 0 else "")
	var daily := Game.make_button(dtext, Vector2(300, 64))
	daily.name = "DailyButton"
	Game.place(daily, [0, 0, 0, 0], [12, 114, 312, 178])  # top-left, under the sound toggles (clear of title + hero)
	daily.pressed.connect(_show_daily)
	add_child(daily)
	if not Game.daily_done_today():
		var tw := daily.create_tween().set_loops()
		daily.pivot_offset = Vector2(150, 32)
		tw.tween_property(daily, "scale", Vector2(1.05, 1.05), 0.6).set_trans(Tween.TRANS_SINE)
		tw.tween_property(daily, "scale", Vector2.ONE, 0.6).set_trans(Tween.TRANS_SINE)

	Game.play_music(true)
	resized.connect(_layout)
	_layout()


func _layout() -> void:
	var s := size
	var ground_y := s.y - 150 + 26
	_hero.position = Vector2(s.x * 0.2 - 127, ground_y - 300)
	_truck.position = Vector2(maxf(-60.0, s.x * 0.2 - 380), ground_y - _truck.texture.get_height() + 14)


func _process(delta: float) -> void:
	_t += delta
	_hero.scale = Vector2(1.0 + sin(_t * 3.0) * 0.015, 1.0 - sin(_t * 3.0) * 0.015)
	if _play_btn and not _play_btn.is_pressed():   # gentle "press me" pulse
		var k := 1.0 + 0.035 * sin(_t * 4.0)
		_play_btn.scale = Vector2(k, k)


const ABOUT_TEXT := """موسیقی: آهنگ ورزشی و شاد که مخصوص همین بازی ساخته شده (۱۴۴ ضرب، ر ماژور)؛ بدون استفاده از ضبط یا ملودی کس دیگر.
نسخهٔ محلی مازندرانی قبلی با سامپل‌های CC0 از Freesound (نی: aliaref، کمانچه: mrsjones، دایره: cabled_mess، HarpDave، subax) در پوشهٔ tools نگه داشته شده.
متن کامل: assets/audio/LICENSE-music.txt
فونت: Vazirmatn (مجوز OFL)"""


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
	box.add_child(Game.make_label("درباره", 44, Color(1.0, 0.86, 0.35), 10))
	var txt := Game.make_label(ABOUT_TEXT, 24, Color.WHITE, 6)
	txt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	txt.custom_minimum_size = Vector2(880, 0)
	box.add_child(txt)
	var close := Game.make_button("باشه", Vector2(220, 76))
	close.name = "AboutClose"
	close.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	close.pressed.connect(dim.queue_free)
	box.add_child(close)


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
	box.add_child(Game.make_label("چالش امروز", 46, Color(1.0, 0.86, 0.35), 10))
	var c := Game.daily_challenge()
	var goal := Game.make_label(str(c.text), 32, Color.WHITE, 8)
	goal.name = "DailyGoal"
	goal.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	goal.custom_minimum_size = Vector2(800, 0)
	box.add_child(goal)
	var streak := Game.current_streak()
	var st := "امروز انجامش دادی! فردا یک چالش تازه." if Game.daily_done_today() \
		else ("%s روز پشت‌سرهم؛ امروز هم بزن که قطع نشه!" % Game.fa(streak) if streak > 0 else "هر روز یکی بزن تا رکورد روزهای پشت‌سرهمت بالا بره.")
	box.add_child(Game.make_label(st, 26, Color(1, 0.92, 0.75), 6))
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
