extends CanvasLayer
## In-game HUD: hearts, coins, timer, touch controls, pause menu and end overlays.

signal pause_toggled(paused: bool)

var level
var hearts_box: HBoxContainer
var coin_label: Label
var time_label: Label
var toast: Label
var btn_left: TouchScreenButton
var btn_right: TouchScreenButton
var btn_jump: TouchScreenButton
var pause_btn: TextureButton
var pause_layer: Control
var root: Control


func _ready() -> void:
	layer = 10
	process_mode = Node.PROCESS_MODE_ALWAYS
	root = Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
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
	coin_label = Game.make_label("۰", 40, Color(1, 0.93, 0.6), 9)
	coin_box.add_child(coin_label)

	time_label = Game.make_label("۰:۰۰", 34, Color(1, 1, 1), 8)
	time_label.anchor_left = 0.5
	time_label.anchor_right = 0.5
	time_label.offset_left = -100
	time_label.offset_right = 100
	time_label.offset_top = 14
	time_label.offset_bottom = 64
	root.add_child(time_label)

	toast = Game.make_label("", 46, Color(1, 0.9, 0.4), 12)
	toast.anchor_left = 0
	toast.anchor_right = 1
	toast.anchor_top = 0.22
	toast.anchor_bottom = 0.22
	toast.offset_bottom = 70
	toast.modulate.a = 0.0
	root.add_child(toast)

	# --- top-right: pause ---
	pause_btn = TextureButton.new()
	pause_btn.texture_normal = load("res://assets/ui/btn_pause.png")
	pause_btn.ignore_texture_size = true
	pause_btn.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	pause_btn.anchor_left = 1
	pause_btn.anchor_right = 1
	pause_btn.offset_left = -112
	pause_btn.offset_right = -20
	pause_btn.offset_top = 12
	pause_btn.offset_bottom = 104
	pause_btn.pressed.connect(func(): set_paused(true))
	root.add_child(pause_btn)

	# --- touch controls ---
	btn_left = _touch("res://assets/ui/btn_left.png", "move_left")
	btn_right = _touch("res://assets/ui/btn_right.png", "move_right")
	btn_jump = _touch("res://assets/ui/btn_jump.png", "jump")
	btn_jump.scale = Vector2(1.15, 1.15)
	get_viewport().size_changed.connect(_layout)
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


func _layout() -> void:
	var s := get_viewport().get_visible_rect().size
	btn_left.position = Vector2(36, s.y - 186)
	btn_right.position = Vector2(220, s.y - 186)
	btn_jump.position = Vector2(s.x - 216, s.y - 210)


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


func set_time(t: float) -> void:
	time_label.text = Game.fa_time(t)


func show_toast(text: String, color := Color(1, 0.9, 0.4)) -> void:
	toast.text = text
	toast.add_theme_color_override("font_color", color)
	toast.pivot_offset = toast.size / 2
	toast.scale = Vector2(0.6, 0.6)
	var tw := toast.create_tween()
	tw.tween_property(toast, "modulate:a", 1.0, 0.12)
	tw.parallel().tween_property(toast, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_interval(1.1)
	tw.tween_property(toast, "modulate:a", 0.0, 0.35)


func set_controls_visible(v: bool) -> void:
	btn_left.visible = v
	btn_right.visible = v
	btn_jump.visible = v
	pause_btn.visible = v


# ---------------- pause ----------------

func _build_pause() -> void:
	pause_layer = _overlay_base()
	pause_layer.visible = false
	var panel := Game.make_panel(Vector2(560, 470))
	_center(panel, pause_layer)
	var box := _vbox(panel)
	box.add_child(Game.make_label("مکث", 64, Color(1, 0.88, 0.45), 12))
	var resume := Game.make_button("ادامه")
	resume.pressed.connect(func(): set_paused(false))
	box.add_child(resume)
	var restart := Game.make_button("شروع دوباره")
	restart.pressed.connect(Game.goto_level)
	box.add_child(restart)
	var menu := Game.make_button("منوی اصلی")
	menu.pressed.connect(Game.goto_menu)
	box.add_child(menu)


func set_paused(p: bool) -> void:
	if level and level.finished:
		return
	get_tree().paused = p
	pause_layer.visible = p
	set_controls_visible(not p)
	pause_toggled.emit(p)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		set_paused(not get_tree().paused)


func _overlay_base() -> Control:
	var c := Control.new()
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	var dim := ColorRect.new()
	dim.color = Color(0.08, 0.05, 0.02, 0.55)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	c.add_child(dim)
	root.add_child(c)
	return c


func _center(panel: Control, parent: Control) -> void:
	panel.anchor_left = 0.5
	panel.anchor_right = 0.5
	panel.anchor_top = 0.5
	panel.anchor_bottom = 0.5
	panel.offset_left = -panel.size.x / 2
	panel.offset_right = panel.size.x / 2
	panel.offset_top = -panel.size.y / 2
	panel.offset_bottom = panel.size.y / 2
	parent.add_child(panel)


func _vbox(panel: Control) -> VBoxContainer:
	var box := VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_FULL_RECT)
	box.offset_left = 40
	box.offset_right = -40
	box.offset_top = 30
	box.offset_bottom = -30
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 14)
	panel.add_child(box)
	return box


# ---------------- end screens ----------------

func show_victory(coins: int, total: int, time_s: float, stars: int) -> void:
	set_controls_visible(false)
	var o := _overlay_base()
	o.modulate.a = 0.0
	var panel := Game.make_panel(Vector2(640, 560))
	_center(panel, o)
	var box := _vbox(panel)
	box.add_child(Game.make_label("آفرین نقی!", 70, Color(1, 0.86, 0.35), 14))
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
	box.add_child(Game.make_label("سکه‌ها: %s از %s" % [Game.fa(coins), Game.fa(total)], 38, Color(1, 0.97, 0.88), 9))
	box.add_child(Game.make_label("زمان: %s" % Game.fa_time(time_s), 38, Color(1, 0.97, 0.88), 9))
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
	var tw := o.create_tween()
	tw.tween_property(o, "modulate:a", 1.0, 0.35)
	for i in stars:
		var s: TextureRect = star_nodes[i]
		tw.tween_callback(func():
			s.modulate = Color.WHITE
			s.scale = Vector2(1.6, 1.6)
			Game.play_sfx("coin", 0.0, -2.0))
		tw.tween_property(s, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func show_game_over() -> void:
	set_controls_visible(false)
	var o := _overlay_base()
	var panel := Game.make_panel(Vector2(600, 420))
	_center(panel, o)
	var box := _vbox(panel)
	box.add_child(Game.make_label("ای وای! نقی خسته شد", 52, Color(1, 0.7, 0.5), 12))
	var again := Game.make_button("یه بار دیگه")
	again.pressed.connect(Game.goto_level)
	box.add_child(again)
	var menu := Game.make_button("منوی اصلی")
	menu.pressed.connect(Game.goto_menu)
	box.add_child(menu)
