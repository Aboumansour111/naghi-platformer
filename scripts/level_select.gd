extends Control
## v0.5.1 level select: one painted page per world (its own backdrop), level medallions along a
## dotted road, stars under each, locks for closed ones, arrows to flip between worlds.

const WORLDS := [
	{"name": "شمال و تهران", "from": 1, "to": 7, "bg": "res://assets/bg/bg_far.jpg"},
	{"name": "جادهٔ سفر", "from": 8, "to": 10, "bg": "res://assets/bg/bg_far_haraz.jpg"},
	{"name": "ترکیه", "from": 11, "to": 12, "bg": "res://assets/bg/bg_far_istanbul.jpg"},
	{"name": "سوریه", "from": 13, "to": 14, "bg": "res://assets/bg/bg_far_syria.jpg"},
]

var world := 0
var _page: Control
var _t := 0.0
var _pulse: Control


static func world_of(level: int) -> int:
	for i in WORLDS.size():
		if level >= WORLDS[i].from and level <= WORLDS[i].to:
			return i
	return 0


func _ready() -> void:
	name = "LevelSelect"
	Game.full(self)
	mouse_filter = Control.MOUSE_FILTER_STOP
	get_viewport().size_changed.connect(_build_page)
	_build_page()


func _process(delta: float) -> void:
	_t += delta
	if is_instance_valid(_pulse):
		var s := 1.0 + sin(_t * 5.0) * 0.06
		_pulse.scale = Vector2(s, s)


func _build_page() -> void:
	if is_instance_valid(_page):
		_page.queue_free()
	var w: Dictionary = WORLDS[world]
	var vs := get_viewport().get_visible_rect().size
	_page = Control.new()
	Game.full(_page)
	add_child(_page)

	var bg := TextureRect.new()
	bg.texture = load(w.bg)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	Game.full(bg)
	_page.add_child(bg)
	var shade := ColorRect.new()
	shade.color = Color(0.05, 0.03, 0.0, 0.28)
	Game.full(shade)
	_page.add_child(shade)

	# banner
	var banner := Game.make_panel(Vector2(620, 110))
	Game.place(banner, [0.5, 0, 0.5, 0], [-310, 14, 310, 124])
	_page.add_child(banner)
	var title := Game.make_label("دنیای %s — %s" % [Game.fa(world + 1), w.name], 44, Color(1.0, 0.86, 0.35), 10)
	Game.full(title)
	banner.add_child(title)

	# the road + medallions
	var n0: int = w.from
	var cnt: int = w.to - w.from + 1
	var pts: Array[Vector2] = []
	for i in cnt:
		var fx := 0.5 if cnt == 1 else lerpf(0.14, 0.86, float(i) / float(cnt - 1))
		if cnt == 2:
			fx = [0.32, 0.68][i]
		var fy := 0.48 + (0.16 if i % 2 == 1 else 0.0)
		# Persian reads right-to-left: level order runs from the right edge to the left
		pts.append(Vector2(vs.x * (1.0 - fx), vs.y * fy))
	var road := Line2D.new()
	road.width = 14
	road.default_color = Color(1.0, 0.93, 0.7, 0.85)
	road.texture_mode = Line2D.LINE_TEXTURE_NONE
	road.joint_mode = Line2D.LINE_JOINT_ROUND
	road.begin_cap_mode = Line2D.LINE_CAP_ROUND
	road.end_cap_mode = Line2D.LINE_CAP_ROUND
	for i in pts.size():
		if i > 0:
			var a := pts[i - 1]
			var b := pts[i]
			var mid := (a + b) / 2.0 + Vector2(0, -50)
			for k in range(1, 11):
				var t := k / 10.0
				road.add_point(a.lerp(mid, t).lerp(mid.lerp(b, t), t))
		else:
			road.add_point(pts[0])
	var road_bg := road.duplicate()
	road_bg.width = 24
	road_bg.default_color = Color(0.35, 0.2, 0.08, 0.7)
	_page.add_child(road_bg)
	_page.add_child(road)

	_pulse = null
	var next := Game.unlocked if not Game.best.has(Game.unlocked) else -1
	for i in cnt:
		var n := n0 + i
		var open := Game.UNLOCK_ALL_FOR_TESTING or Game.unlocked >= n
		var node := TextureButton.new()
		node.name = "Level%dButton" % n
		node.texture_normal = load("res://assets/ui/level_node.png")
		node.ignore_texture_size = true
		node.stretch_mode = TextureButton.STRETCH_SCALE
		node.size = Vector2(132, 132)
		node.pivot_offset = Vector2(66, 66)
		node.position = pts[i] - Vector2(66, 66)
		_page.add_child(node)
		var num := Game.make_label(Game.fa(n) if open else "قفل", 54 if open else 30, Color(1, 0.97, 0.85), 8)
		Game.full(num)
		num.mouse_filter = Control.MOUSE_FILTER_IGNORE
		node.add_child(num)
		var nm := Game.make_label(Game.LEVEL_NAMES.get(n, ""), 28, Color.WHITE, 8)
		nm.position = Vector2(-60, 132)
		nm.size = Vector2(252, 40)
		nm.mouse_filter = Control.MOUSE_FILTER_IGNORE
		node.add_child(nm)
		var stars := HBoxContainer.new()
		stars.alignment = BoxContainer.ALIGNMENT_CENTER
		stars.position = Vector2(-24, 172)
		stars.size = Vector2(180, 34)
		stars.mouse_filter = Control.MOUSE_FILTER_IGNORE
		node.add_child(stars)
		var got := int(Game.best.get(n, {}).get("stars", 0))
		for k in 3:
			var st := TextureRect.new()
			st.texture = load("res://assets/ui/star.png")
			st.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			st.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			st.custom_minimum_size = Vector2(34, 32)
			st.modulate = Color.WHITE if k < got else Color(0.2, 0.15, 0.1, 0.5)
			st.mouse_filter = Control.MOUSE_FILTER_IGNORE
			stars.add_child(st)
		if Game.best.has(n) and Game.best[n].has("time"):
			var bt := Game.make_label(Game.fa_time(float(Game.best[n].time)), 22, Color(1, 0.95, 0.75), 5)
			bt.position = Vector2(-24, 204)
			bt.size = Vector2(180, 28)
			bt.mouse_filter = Control.MOUSE_FILTER_IGNORE
			node.add_child(bt)
		if open:
			node.pressed.connect(func(): Game.goto_level(n))
			node.button_down.connect(func(): Game.play_sfx("click"))
			if n == next:
				_pulse = node
		else:
			node.disabled = true
			node.modulate = Color(0.5, 0.5, 0.5, 0.9)

	# world arrows (right arrow = previous world, since pages read right-to-left)
	if world > 0:
		var prev := _arrow("res://assets/ui/btn_right.png", "PrevWorld")
		Game.place(prev, [1, 0.5, 1, 0.5], [-180, -80, -20, 80])
		prev.pressed.connect(func(): _flip(-1))
	if world < WORLDS.size() - 1:
		var nxt := _arrow("res://assets/ui/btn_left.png", "NextWorld")
		Game.place(nxt, [0, 0.5, 0, 0.5], [20, -80, 180, 80])
		nxt.pressed.connect(func(): _flip(1))

	# page dots
	var dots := HBoxContainer.new()
	dots.alignment = BoxContainer.ALIGNMENT_CENTER
	dots.add_theme_constant_override("separation", 14)
	Game.place(dots, [0, 1, 1, 1], [0, -64, 0, -30])
	_page.add_child(dots)
	for i in WORLDS.size():
		var d := ColorRect.new()
		d.custom_minimum_size = Vector2(22, 22) if i == world else Vector2(14, 14)
		d.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		d.color = Color(1.0, 0.85, 0.3) if i == world else Color(1, 1, 1, 0.55)
		dots.add_child(d)

	var back := Game.make_button("برگشت", Vector2(200, 72))
	back.name = "LevelSelectClose"
	Game.place(back, [0, 0, 0, 0], [16, 16, 216, 88])
	back.pressed.connect(queue_free)
	_page.add_child(back)

	if world == 2:
		var sv := Game.make_label("سوغاتی: %s از ۲" % Game.fa(Game.souvenirs.size()), 30, Color(1, 0.95, 0.7), 7)
		Game.place(sv, [1, 0, 1, 0], [-300, 30, -20, 80])
		_page.add_child(sv)


func _arrow(tex: String, nm: String) -> TextureButton:
	var b := TextureButton.new()
	b.name = nm
	b.texture_normal = load(tex)
	b.ignore_texture_size = true
	b.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	b.button_down.connect(func(): Game.play_sfx("click"))
	_page.add_child(b)
	return b


func _flip(d: int) -> void:
	world = clampi(world + d, 0, WORLDS.size() - 1)
	_build_page()
