extends CanvasLayer
## In-game HUD: hearts, coins, timer, touch controls, pause menu and end overlays.

signal pause_toggled(paused: bool)

var level
var hearts_box: HBoxContainer
var coin_label: Label
var time_label: Label
var toast: Label
const TOAST_FONT: FontFile = preload("res://assets/fonts/Lalezar-Regular.ttf")
const TOAST_FS := 50
var toast_fs := TOAST_FS   ## font size the last popup used (smoke checks it fits)
var btn_left: TouchScreenButton
var btn_right: TouchScreenButton
var btn_jump: TouchScreenButton
var btn_shoot: TouchScreenButton
var ammo_label: Label
var btn_dash: TouchScreenButton  # v0.7: only in levels with DASH (world 6)
var btn_down: TouchScreenButton  # v0.3: only shown while standing on a warp pipe
var pause_btn: TextureButton
var pause_layer: Control
var _pause_down_ms := 0
var bonus_label: Label
var root: Control


func _ready() -> void:
	layer = 10
	process_mode = Node.PROCESS_MODE_ALWAYS
	root = Control.new()
	Game.full(root)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

	# --- top-left: hearts + coins ---
	var top := HBoxContainer.new()
	top.position = Vector2(24, 16)
	top.add_theme_constant_override("separation", 26)
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(top)
	hearts_box = HBoxContainer.new()
	hearts_box.add_theme_constant_override("separation", 4)
	top.add_child(hearts_box)
	for i in 3:
		var h := TextureRect.new()
		h.texture = load("res://assets/ui/heart.png")
		h.pivot_offset = Vector2(26, 22)
		hearts_box.add_child(h)
	var coin_box := HBoxContainer.new()
	coin_box.add_theme_constant_override("separation", 8)
	top.add_child(coin_box)
	var ci := TextureRect.new()
	ci.texture = load("res://assets/ui/coin_icon.png")
	ci.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	coin_box.add_child(ci)
	coin_label = Game.make_label("۰", Game.FS.hud, Color(1, 0.93, 0.6), 9)
	coin_label.name = "CoinCount"
	coin_box.add_child(coin_label)
	bonus_label = Game.make_label("", Game.FS.small, Color(1, 0.8, 0.35), 7)  # combo bonus, separate from coins
	bonus_label.name = "BonusLabel"
	coin_box.add_child(bonus_label)

	time_label = Game.make_label("۰:۰۰", Game.FS.hud, Color(1, 1, 1), 8)
	time_label.name = "TimeLabel"
	root.add_child(time_label)
	Game.place(time_label, [0.5, 0, 0.5, 0], [-100, 14, 100, 64])

	# v0.6.1: mid-game popups use Lalezar (OFL, cartoon Persian display font, assets/fonts/OFL-Lalezar.txt)
	# with a thick outline + soft drop shadow, kept inside a 6 % side safe margin
	toast = Game.make_label("", TOAST_FS, Color(1, 0.9, 0.4), 14)
	toast.add_theme_font_override("font", TOAST_FONT)
	toast.add_theme_color_override("font_shadow_color", Color(0.1, 0.04, 0.0, 0.5))
	toast.add_theme_constant_override("shadow_offset_x", 3)
	toast.add_theme_constant_override("shadow_offset_y", 5)
	toast.add_theme_constant_override("shadow_outline_size", 14)
	toast.modulate.a = 0.0
	root.add_child(toast)
	Game.place(toast, [0.06, 0.2, 0.94, 0.2], [0, 0, 0, 90])

	# --- top-right: pause ---
	pause_btn = TextureButton.new()
	pause_btn.texture_normal = load("res://assets/ui/btn_pause.png")
	pause_btn.ignore_texture_size = true
	pause_btn.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	# tap = pause; long-press (>= 0.8 s) = toggle the FPS / frame-time debug overlay
	pause_btn.button_down.connect(func(): _pause_down_ms = Time.get_ticks_msec())
	pause_btn.pressed.connect(func():
		if Time.get_ticks_msec() - _pause_down_ms >= 800:
			Game.set_fps_overlay(not Game.fps_overlay_on())
		else:
			set_paused(true))
	root.add_child(pause_btn)
	Game.place(pause_btn, [1, 0, 1, 0], [-112, 12, -20, 104])

	# --- touch controls ---
	btn_left = _touch("res://assets/ui/btn_left.png", "move_left")
	btn_right = _touch("res://assets/ui/btn_right.png", "move_right")
	btn_jump = _touch("res://assets/ui/btn_jump.png", "jump")
	btn_down = _touch("res://assets/ui/btn_left.png", "move_down")
	btn_down.name = "DownButton"
	btn_down.rotation = -PI / 2.0
	btn_down.visible = false
	btn_shoot = _touch("res://assets/ui/btn_jump.png", "shoot")   # v0.5: only while armed
	btn_shoot.name = "ShootButton"
	btn_shoot.passby_press = false
	btn_shoot.visible = false
	var gun := Sprite2D.new()
	gun.texture = load("res://assets/sprites/blaster.png")
	gun.position = Vector2(95, 95)
	gun.scale = Vector2(1.3, 1.3)
	btn_shoot.add_child(gun)
	ammo_label = Game.make_label("", Game.FS.body, Color(1, 0.95, 0.7), 5)
	ammo_label.position = Vector2(150, 150)
	btn_shoot.add_child(ammo_label)
	btn_dash = _touch("res://assets/ui/btn_right.png", "dash")
	btn_dash.name = "DashButton"
	btn_dash.passby_press = false
	btn_dash.visible = false
	btn_dash.self_modulate = Color(1.0, 0.72, 0.35)
	for i in 3:   # speed streaks behind the arrow
		var ln := Line2D.new()
		ln.width = 7.0
		ln.default_color = Color(1, 1, 1, 0.85 - i * 0.2)
		ln.begin_cap_mode = Line2D.LINE_CAP_ROUND
		ln.end_cap_mode = Line2D.LINE_CAP_ROUND
		var y := 52.0 + i * 23.0
		ln.points = PackedVector2Array([Vector2(14 + i * 6, y), Vector2(44 + i * 2, y)])
		btn_dash.add_child(ln)
	get_viewport().size_changed.connect(_layout)
	Game.controls_changed.connect(_layout)
	_layout()

	_build_pause()


func _touch(tex: String, action: String) -> TouchScreenButton:
	var b := TouchScreenButton.new()
	b.texture_normal = load(tex)
	b.action = action
	b.passby_press = action != "jump"
	b.visibility_mode = TouchScreenButton.VISIBILITY_ALWAYS
	var shape := CircleShape2D.new()
	shape.radius = 95
	b.shape = shape
	b.shape_centered = true
	b.modulate = Color(1, 1, 1, 0.82)
	b.pressed.connect(func(): b.modulate = Color(0.85, 0.85, 0.85, 1.0))
	b.released.connect(func(): b.modulate = Color(1, 1, 1, 0.82))
	add_child(b)
	return b


## v0.15: button centres at size «معمولی» (x from the near side, y from the bottom), base scales.
## Button size (Game.btn_size) scales them away from their corner; left-handed mirrors the two sides
## (jump / shoot / dash / down on the left, the arrows on the right, still left arrow left of right).
const BTN_BASE := {"left": [111.0, 111.0, 1.0], "right": [295.0, 111.0, 1.0], "jump": [130.0, 124.0, 1.15],
	"shoot": [360.0, 130.0, 0.8], "down": [325.0, 95.0, 1.0], "dash": [136.0, 336.0, 0.85]}


func _btn_k() -> float:
	return float(Game.BTN_SCALES[Game.btn_size])


## where a button's centre goes now (screen px)
func btn_centre(id: String) -> Vector2:
	var s := get_viewport().get_visible_rect().size
	var k := _btn_k()
	var b: Array = BTN_BASE[id]
	if Game.left_handed and id in ["left", "right"]:
		b = BTN_BASE["right" if id == "left" else "left"]   # keep the left arrow on the left
	var move_side := id in ["left", "right"]
	var on_left := move_side != Game.left_handed
	var x := float(b[0]) * k
	return Vector2(x if on_left else s.x - x, s.y - float(b[1]) * k)


func _place_btn(btn: TouchScreenButton, id: String) -> void:
	var sc := float(BTN_BASE[id][2]) * _btn_k()
	btn.scale = Vector2(sc, sc)
	btn.position = btn_centre(id) - (Vector2(75, 75) * sc).rotated(btn.rotation)


func _layout() -> void:
	_place_btn(btn_left, "left")
	_place_btn(btn_right, "right")
	_place_btn(btn_jump, "jump")
	_place_btn(btn_shoot, "shoot")
	_place_btn(btn_down, "down")   # rotated -90 deg: arrow points down
	_place_btn(btn_dash, "dash")   # above jump, clear of pause and shoot


## v0.13.1 first-play hint: soft pulsing rings around the move and jump buttons with a word each.
## Purely visual (ignores touches); fades after a few seconds or as soon as Naghi moves. Shown once.
var tutorial: Control
func show_tutorial() -> void:
	Game.tutorial_seen = true
	Game._save()
	var s := get_viewport().get_visible_rect().size
	tutorial = Control.new()
	tutorial.name = "Tutorial"
	Game.full(tutorial)
	tutorial.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(tutorial)
	var spots := [[(btn_centre("left") + btn_centre("right")) / 2.0 + Vector2(0, 15), 230.0 * _btn_k(), "برای راه رفتن"], [btn_centre("jump") + Vector2(4, 4), 120.0 * _btn_k(), "برای پریدن"]]
	for sp in spots:
		var ring := Panel.new()
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(1, 1, 1, 0.0)
		sb.border_color = Color(1, 0.88, 0.4, 0.9)
		sb.set_border_width_all(6)
		sb.set_corner_radius_all(int(sp[1]))
		ring.add_theme_stylebox_override("panel", sb)
		var half := Vector2(float(sp[1]), 115.0)
		ring.position = sp[0] - half
		ring.size = half * 2.0
		ring.pivot_offset = half
		ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tutorial.add_child(ring)
		var t := ring.create_tween().set_loops(4)
		t.tween_property(ring, "scale", Vector2(1.08, 1.08), 0.45).set_trans(Tween.TRANS_SINE)
		t.tween_property(ring, "scale", Vector2.ONE, 0.45).set_trans(Tween.TRANS_SINE)
		var l := Game.make_label(sp[2], 34, Color(1, 0.92, 0.6), 9)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.size = Vector2(320, 50)
		l.position = sp[0] + Vector2(-160, -190)
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tutorial.add_child(l)
	tutorial.modulate.a = 0.0
	var tw := tutorial.create_tween()
	tw.tween_property(tutorial, "modulate:a", 1.0, 0.4)
	tw.tween_interval(5.5)
	tw.tween_callback(hide_tutorial)


func hide_tutorial() -> void:
	if tutorial == null or not is_instance_valid(tutorial) or tutorial.has_meta("going"):
		return
	tutorial.set_meta("going", true)
	var tw := tutorial.create_tween()
	tw.tween_property(tutorial, "modulate:a", 0.0, 0.4)
	tw.tween_callback(tutorial.queue_free)


func _process(_d: float) -> void:
	if tutorial != null and is_instance_valid(tutorial) and not tutorial.has_meta("going") and tutorial.modulate.a > 0.9:
		if level != null and level.player != null and absf(level.player.velocity.x) > 50.0:
			hide_tutorial()


## v0.8 shop: room for more than three hearts (the extra heart bought in the shop)
func ensure_heart_slots(n: int) -> void:
	while hearts_box.get_child_count() < n:
		var h := TextureRect.new()
		h.texture = load("res://assets/ui/heart.png")
		h.pivot_offset = Vector2(26, 22)
		hearts_box.add_child(h)


func set_hearts(n: int) -> void:
	for i in hearts_box.get_child_count():
		var h: TextureRect = hearts_box.get_child(i)
		var full := i < n
		if not full and h.modulate.a > 0.5:
			var tw := h.create_tween()
			tw.tween_property(h, "scale", Vector2(1.5, 1.5), 0.1)
			tw.tween_property(h, "scale", Vector2.ONE, 0.15)
		h.modulate = Color(1, 1, 1, 1) if full else Color(0.2, 0.2, 0.2, 0.45)


func set_coins(n: int) -> void:
	coin_label.text = Game.fa(n)
	coin_label.pivot_offset = coin_label.size / 2
	var tw := coin_label.create_tween()
	tw.tween_property(coin_label, "scale", Vector2(1.3, 1.3), 0.06)
	tw.tween_property(coin_label, "scale", Vector2.ONE, 0.12)


func set_bonus(n: int) -> void:
	bonus_label.text = "+%s جایزه" % Game.fa(n) if n > 0 else ""


func set_time(t: float) -> void:
	time_label.text = Game.fa_time(t)


func show_toast(text: String, color := Color(1, 0.9, 0.4)) -> void:
	toast.text = text
	toast.add_theme_color_override("font_color", color)
	# shrink a long line (down to 30) so it never runs past the safe margins
	var fs := TOAST_FS
	while fs > 30 and TOAST_FONT.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x + 40.0 > toast.size.x:
		fs -= 2
	toast.add_theme_font_size_override("font_size", fs)
	toast_fs = fs
	toast.pivot_offset = toast.size / 2
	toast.scale = Vector2(0.45, 0.45)
	toast.rotation = -0.07
	var tw := toast.create_tween()
	tw.tween_property(toast, "modulate:a", 1.0, 0.1)
	# cartoon pop: overshoot, a tiny tilt that settles
	tw.parallel().tween_property(toast, "scale", Vector2.ONE, 0.32).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(toast, "rotation", 0.0, 0.4).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	tw.tween_interval(1.1)
	tw.tween_property(toast, "modulate:a", 0.0, 0.35)


func set_ammo(n: int) -> void:
	btn_shoot.visible = n > 0
	ammo_label.text = Game.fa(n)


func set_dash_visible(v: bool) -> void:
	btn_dash.visible = v


func set_down_visible(v: bool) -> void:
	if btn_down.visible == v:
		return
	btn_down.visible = v
	if v:
		var full_sc := Vector2.ONE * _btn_k()
		btn_down.scale = full_sc * 0.6
		var tw := btn_down.create_tween()
		tw.tween_property(btn_down, "scale", full_sc, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func set_controls_visible(v: bool) -> void:
	btn_left.visible = v
	btn_right.visible = v
	btn_jump.visible = v
	pause_btn.visible = v
	if not v:
		btn_dash.visible = false
	elif level and level.DASH:
		btn_dash.visible = true


# ---------------- pause ----------------

func _build_pause() -> void:
	pause_layer = _overlay_base()
	pause_layer.visible = false
	var panel := Game.make_panel(Vector2(560, 690))
	_center(panel, pause_layer)
	var box := _vbox(panel)
	box.add_child(Game.make_label("مکث", Game.FS.title, Color(1, 0.88, 0.45), 12))
	box.add_theme_constant_override("separation", 10)
	_pause_goals = VBoxContainer.new()   # v0.15: this level's three goals (filled on pause)
	_pause_goals.name = "PauseGoals"
	box.add_child(_pause_goals)
	var resume := Game.make_button("ادامه")
	resume.pressed.connect(func(): set_paused(false))
	box.add_child(resume)
	var restart := Game.make_button("شروع دوباره")
	restart.pressed.connect(Game.goto_level)
	box.add_child(restart)
	var menu := Game.make_button("منوی اصلی")
	menu.pressed.connect(Game.goto_menu)
	box.add_child(menu)
	var snd := Game.make_sound_toggles(Vector2(220, 70))
	snd.name = "SoundToggles"
	box.add_child(snd)
	var settings := Game.make_button("تنظیمات", Vector2(300, 70))   # v0.15
	settings.name = "SettingsButton"
	settings.pressed.connect(func():
		if get_tree().root.find_child("Settings", false, false) == null:
			Game.open_settings())
	box.add_child(settings)


var _pause_goals: VBoxContainer


## v0.15 the three level goals (all coins, under the par time, no hit) as chips: bright gold = reached
## in this run, pale gold = reached in an earlier run (saved in the record bits), grey = not yet.
func objectives_row(run_bits: int, saved_bits: int, par: float) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.name = "Objectives"
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 12)
	row.add_child(Game.make_label("هدف‌ها:", Game.FS.tiny, Color(1, 0.92, 0.75), 6))
	var goals := [[Game.STAR_COINS, "همهٔ سکه‌ها"], [Game.STAR_FAST, "زیر %s" % Game.fa_time(par)], [Game.BIT_NOHIT, "بی‌آسیب"]]
	for g in goals:
		var bit: int = g[0]
		var now := (run_bits & bit) != 0
		var before := (saved_bits & bit) != 0
		var col := Color(1, 0.84, 0.25) if now else (Color(0.95, 0.88, 0.6) if before else Color(0.6, 0.6, 0.6, 0.8))
		var chip := PanelContainer.new()
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.25, 0.15, 0.02, 0.7) if (now or before) else Color(0.1, 0.1, 0.1, 0.5)
		sb.border_color = col
		sb.set_border_width_all(2)
		sb.set_corner_radius_all(12)
		sb.content_margin_left = 10
		sb.content_margin_right = 10
		chip.add_theme_stylebox_override("panel", sb)
		chip.add_child(Game.make_label(str(g[1]), Game.FS.tiny, col, 5))
		row.add_child(chip)
	return row


func set_paused(p: bool) -> void:
	if level and level.finished:
		return
	get_tree().paused = p
	pause_layer.visible = p
	if p and _pause_goals and level:
		for c in _pause_goals.get_children():
			c.queue_free()
		_pause_goals.add_child(objectives_row(0, int(Game.best.get(Game.current_level, {}).get("bits", 0)), level.par_time()))
	set_controls_visible(not p)
	pause_toggled.emit(p)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		set_paused(not get_tree().paused)


func _overlay_base() -> Control:
	var c := Control.new()
	root.add_child(c)
	Game.full(c)
	var dim := ColorRect.new()
	dim.color = Color(0.08, 0.05, 0.02, 0.55)
	c.add_child(dim)
	Game.full(dim)
	return c


func _center(panel: Control, parent: Control) -> void:
	var cc := CenterContainer.new()
	parent.add_child(cc)
	Game.full(cc)
	cc.add_child(panel)


func _vbox(panel: Control) -> VBoxContainer:
	var box := VBoxContainer.new()
	panel.add_child(box)
	Game.place(box, [0, 0, 1, 1], [40, 30, -40, -30])
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 14)
	return box


# ---------------- end screens ----------------

func show_victory(coins: int, total: int, time_s: float, stars: int, record := false, bonus := 0) -> void:
	set_controls_visible(false)
	var o := _overlay_base()
	o.modulate.a = 0.0
	var has_next := Game.next_id(Game.current_level) > 0
	var daily: int = Game.last_result.get("daily", -1)
	var news_h := 44 if not Game.last_result.get("news", []).is_empty() else 0
	var want_h := (670 if has_next else 560) + (44 if daily >= 0 else 0) + news_h + 40   # +40: v0.15 goals row
	var panel := Game.make_panel(Vector2(680, mini(want_h, 716)))
	_center(panel, o)
	var box := _vbox(panel)
	if want_h > 716:
		box.add_theme_constant_override("separation", 6 if want_h > 760 else 9)
	box.add_child(Game.make_label("فدایی داری!" if stars == 3 else "من نوکرتم!", Game.FS.title, Color(1, 0.86, 0.35), 14))
	var star_row := HBoxContainer.new()
	star_row.alignment = BoxContainer.ALIGNMENT_CENTER
	star_row.add_theme_constant_override("separation", 10)
	box.add_child(star_row)
	var star_nodes := []
	for i in 3:
		var s := TextureRect.new()
		s.texture = load("res://assets/ui/star.png")
		s.pivot_offset = Vector2(50, 47)
		s.modulate = Color(0.25, 0.2, 0.15, 0.6)
		star_row.add_child(s)
		star_nodes.append(s)
	# v0.13: which of the three star goals this run reached
	var bits: int = Game.last_result.get("bits", 1)
	var par: float = Game.last_result.get("par", 0.0)
	var ct := "سکه‌ها: %s از %s" % [Game.fa(mini(coins, total)), Game.fa(total)]
	if bonus > 0:
		ct += Game.SEP + "جایزهٔ کمبو: +%s" % Game.fa(bonus)
	if bits & Game.STAR_COINS:
		ct += Game.SEP + "همه!"
	var cl := Game.make_label(ct, Game.FS.big, Color(1, 0.97, 0.88), 9)
	cl.name = "CoinsLabel"
	box.add_child(cl)
	var tl := Game.make_label(("زمان: %s" + Game.SEP + "استاندارد: %s%s") % [Game.fa_time(time_s), Game.fa_time(par), Game.SEP + "ستاره!" if bits & Game.STAR_FAST else ""], Game.FS.small, Color(1, 0.97, 0.88), 9)
	tl.name = "StarGoals"
	box.add_child(tl)
	box.add_child(objectives_row(bits, int(Game.best.get(Game.current_level, {}).get("bits", 0)), par))
	var best := Game.best_text(Game.current_level)   # v0.13.2: «رکورد تازه!» is now the badge on the panel
	var best_l := Game.make_label(best, Game.FS.small, Color(0.75, 1.0, 0.6) if record else Color(1, 0.92, 0.75), 7)
	best_l.name = "BestLabel"
	box.add_child(best_l)
	var news: Array = Game.last_result.get("news", [])
	if not news.is_empty():
		var nl := Game.make_label("باز شد: " + "، ".join(news), Game.FS.tiny, Color(0.75, 1.0, 0.6), 6)
		nl.name = "NewsLabel"
		nl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		nl.custom_minimum_size = Vector2(580, 0)
		box.add_child(nl)
	if daily >= 0:
		var dt := "چالش روزانه انجام شد! %s روز پشت‌سرهم" % Game.fa(Game.current_streak()) if daily == 1 \
			else "چالش روزانه: این بار نشد، دوباره بزن!"
		var dl := Game.make_label(dt, Game.FS.small, Color(1.0, 0.8, 0.35) if daily == 1 else Color(1, 0.75, 0.6), 7)
		dl.name = "DailyLabel"
		box.add_child(dl)
	if has_next:
		var nxt := Game.make_button("مرحلهٔ بعد", Vector2(340, 90))
		nxt.name = "NextButton"
		nxt.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		nxt.pressed.connect(func(): Game.maybe_interstitial(func(): Game.play_or_gate(Game.next_id(Game.current_level))))
		box.add_child(nxt)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 18)
	box.add_child(row)
	var again := Game.make_button("دوباره", Vector2(250, 90))
	again.pressed.connect(Game.goto_level)
	row.add_child(again)
	var menu := Game.make_button("منوی اصلی", Vector2(250, 90))
	menu.pressed.connect(Game.goto_menu)
	row.add_child(menu)
	o.name = "VictoryOverlay"
	var badge: Node2D = null
	if record:
		badge = _record_badge(panel)
	var tw := o.create_tween()
	tw.tween_property(o, "modulate:a", 1.0, 0.35)
	for i in stars:
		var s: TextureRect = star_nodes[i]
		tw.tween_callback(func():
			s.modulate = Color.WHITE
			s.scale = Vector2(1.6, 1.6)
			Game.play_sfx("coin", 0.0, -2.0))
		tw.tween_property(s, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if badge != null:   # the badge pops in after the stars, then breathes gently
		tw.tween_callback(func():
			badge.visible = true
			Game.play_sfx("powerup", 0.0, -4.0))
		tw.tween_property(badge, "scale", Vector2.ONE, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.tween_callback(func():
			var p := badge.create_tween().set_loops()
			p.tween_property(badge, "scale", Vector2(1.07, 1.07), 0.7).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
			p.tween_property(badge, "scale", Vector2.ONE, 0.7).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT))


## v0.13.2 festive «رکورد تازه!» badge on the corner of the victory panel: a gold burst with slowly
## turning rays, a red ribbon with the words, and gold sparkles drifting up from it.
func _record_badge(panel: Control) -> Node2D:
	var b := Node2D.new()
	b.name = "RecordBadge"
	b.position = Vector2(panel.custom_minimum_size.x - 36, 80)
	b.rotation = 0.16
	b.scale = Vector2(0.2, 0.2)
	b.visible = false
	panel.add_child(b)
	var sparks := CPUParticles2D.new()   # gold sparkles drifting up around the badge (added last = on top)
	sparks.name = "Sparkles"
	sparks.texture = load("res://assets/ui/star.png")
	sparks.amount = 30
	sparks.lifetime = 1.6
	sparks.preprocess = 1.6
	sparks.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
	sparks.emission_sphere_radius = 105.0
	sparks.direction = Vector2(0, -1)
	sparks.local_coords = false
	sparks.spread = 70.0
	sparks.gravity = Vector2(0, -30)
	sparks.initial_velocity_min = 20.0
	sparks.initial_velocity_max = 60.0
	sparks.angular_velocity_min = -120.0
	sparks.angular_velocity_max = 120.0
	sparks.scale_amount_min = 0.13
	sparks.scale_amount_max = 0.26
	var ramp := Gradient.new()
	ramp.offsets = PackedFloat32Array([0.0, 0.15, 1.0])
	ramp.colors = PackedColorArray([Color(1, 0.92, 0.45, 0.0), Color(1, 0.88, 0.35, 1.0), Color(1, 0.75, 0.2, 0.0)])
	sparks.color_ramp = ramp
	var rays := RecordRays.new()
	rays.name = "Rays"
	b.add_child(rays)
	var spin := rays.create_tween().set_loops()
	spin.tween_property(rays, "rotation", TAU / 12.0, 3.0).from(0.0)
	var face := RecordFace.new()
	b.add_child(face)
	var l := Label.new()
	l.name = "RecordText"
	l.text = "رکورد تازه!"
	l.add_theme_font_override("font", TOAST_FONT)
	l.add_theme_font_size_override("font_size", 34)
	l.add_theme_color_override("font_color", Color(1, 0.97, 0.85))
	l.add_theme_color_override("font_outline_color", Color(0.4, 0.05, 0.03))
	l.add_theme_constant_override("outline_size", 9)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.size = Vector2(200, 56)
	l.position = Vector2(-100, 4)
	b.add_child(l)
	b.add_child(sparks)
	return b


## the gold burst: 12 soft rays (turned slowly by a tween) around a star-edged medal
class RecordRays extends Node2D:
	func _draw() -> void:
		for i in 12:
			var a := TAU * i / 12.0
			var p := PackedVector2Array([Vector2.ZERO, Vector2(cos(a - 0.11), sin(a - 0.11)) * 118.0, Vector2(cos(a + 0.11), sin(a + 0.11)) * 118.0])
			draw_colored_polygon(p, Color(1, 0.9, 0.45, 0.33))


## the medal and the ribbon (static)
class RecordFace extends Node2D:
	func _draw() -> void:
		var burst := PackedVector2Array()
		for i in 32:
			var a := TAU * i / 32.0
			burst.append(Vector2(cos(a), sin(a)) * (74.0 if i % 2 == 0 else 62.0))
		var outl := PackedVector2Array()
		for p in burst:
			outl.append(p * 1.06)
		draw_colored_polygon(outl, Color(0.55, 0.3, 0.02))
		draw_colored_polygon(burst, Color(1.0, 0.76, 0.12))
		draw_circle(Vector2.ZERO, 54.0, Color(1.0, 0.86, 0.3))
		draw_arc(Vector2.ZERO, 54.0, 0.0, TAU, 40, Color(0.75, 0.48, 0.05), 3.0)
		draw_arc(Vector2(0, 2), 44.0, PI * 1.1, PI * 1.9, 16, Color(1, 1, 0.9, 0.7), 4.0)   # shine
		var st := PackedVector2Array()   # a star on the medal, above the ribbon
		for i in 10:
			var a := -PI / 2 + PI * i / 5.0
			st.append(Vector2(0, -24) + Vector2(cos(a), sin(a)) * (20.0 if i % 2 == 0 else 8.5))
		draw_colored_polygon(st, Color(1, 0.98, 0.8))
		# ribbon across the medal with notched tails
		var red := Color(0.86, 0.13, 0.12)
		var dark := Color(0.55, 0.06, 0.05)
		for sgn in [-1.0, 1.0]:
			var x0: float = sgn * 92.0
			var tail := PackedVector2Array([Vector2(x0, 12), Vector2(x0 + sgn * 40.0, 12), Vector2(x0 + sgn * 26.0, 34), Vector2(x0 + sgn * 40.0, 56), Vector2(x0, 56)])
			draw_colored_polygon(tail, dark)
		var band := PackedVector2Array([Vector2(-100, 4), Vector2(100, 4), Vector2(104, 60), Vector2(-104, 60)])
		var band_o := PackedVector2Array([Vector2(-103, 1), Vector2(103, 1), Vector2(107, 63), Vector2(-107, 63)])
		draw_colored_polygon(band_o, Color(0.35, 0.03, 0.02))
		draw_colored_polygon(band, red)
		draw_rect(Rect2(-98, 7, 196, 8), Color(1, 0.45, 0.4, 0.55))


var _game_over: Control


func close_game_over() -> void:
	if is_instance_valid(_game_over):
		_game_over.queue_free()
	_game_over = null


func show_game_over() -> void:
	set_controls_visible(false)
	var o := _overlay_base()
	_game_over = o
	var can_revive: bool = level != null and not level.revive_used and Game.ads_total_left() > 0
	var panel := Game.make_panel(Vector2(640, 520 if can_revive else 420))
	_center(panel, o)
	var box := _vbox(panel)
	box.add_child(Game.make_label("مگه میشه؟ مگه داریم؟", 52, Color(1, 0.7, 0.5), 12))
	if can_revive:   # v0.13: one rewarded ad per level brings Naghi back at the last checkpoint
		var rv := Game.make_button("تبلیغ ببین و از آخرین ایست ادامه بده", Vector2(560, 90))
		rv.name = "ReviveButton"
		(rv.get_child(0) as Label).add_theme_font_size_override("font_size", 24)
		rv.pressed.connect(func():
			Game.watch_ad_revive(func(r: String):
				if r == "" and is_instance_valid(level):
					level.revive()))
		box.add_child(rv)
	var again := Game.make_button("فقط بذارین برم من!", Vector2(420, 96))
	again.pressed.connect(Game.goto_level)
	box.add_child(again)
	var menu := Game.make_button("منوی اصلی")
	menu.pressed.connect(Game.goto_menu)
	box.add_child(menu)
