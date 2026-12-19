extends Control
## Level select: one painted page per world (its own backdrop), level medallions along a road,
## stars + best time under each, locks for closed ones, pulse on the next level.
## v0.5.2: swipe between worlds (the page follows the finger, ~0.3 s ease-out slide, rubber band
## at the first/last world), small round page dots you can tap, a soft pulsing chevron at the
## edge instead of the big arrow buttons, and a layout computed from the viewport size with
## safe margins (see layout_rects(), checked by tests/smoke.gd at several aspect ratios).

const BgTex = preload("res://scripts/bg_tex.gd")

const WORLDS := [
	{"name": "شمال و تهران", "from": 1, "to": 7, "bg": "res://assets/bg/bg_far.webp"},
	{"name": "جادهٔ سفر", "from": 8, "to": 11, "bg": "res://assets/bg/bg_far_haraz.webp"},
	{"name": "ترکیه", "from": 12, "to": 15, "bg": "res://assets/bg/bg_far_istanbul.webp"},
	{"name": "سوریه", "from": 16, "to": 19, "bg": "res://assets/bg/bg_far_syria.webp"},
	{"name": "آذربایجان ایران", "from": 20, "to": 23, "bg": "res://assets/bg/bg_far_sabalan.webp"},
	{"name": "خوزستان", "from": 24, "to": 27, "bg": "res://assets/bg/bg_far_arvand.webp"},
	{"name": "هرمزگان", "from": 28, "to": 31, "bg": "res://assets/bg/bg_far_hormuz.webp"},
	{"name": "فضا", "from": 32, "to": 35, "bg": "res://assets/bg/bg_far_moon.webp"},
	{"name": "کرمان", "from": 36, "to": 39, "bg": "res://assets/bg/bg_far_lut.webp"},
	{"name": "اصفهان", "from": 40, "to": 43, "bg": "res://assets/bg/bg_far_sioseh.webp"},
	{"name": "فارس", "from": 44, "to": 47, "bg": "res://assets/bg/bg_far_persepolis.webp"},
	{"name": "گلستان", "from": 48, "to": 51, "bg": "res://assets/bg/bg_far_golestan.webp"},
]

const SWIPE_START := 25.0      # px of horizontal travel before a press becomes a swipe
const SLIDE_TIME := 0.3
const EDGE := 16.0             # chevron distance from the screen edge
const CHEVRON_W := 34.0
const SAFE := 40.0             # medals keep this far from the chevrons and the screen edges
const DOT_GAP := 24.0          # labels stay this far above the page dots
const BANNER_H := 104.0

var world := 0
var view_size_override := Vector2.ZERO   # tests: lay the page out for another screen size
var launch: Callable = Game.goto_level   # tests: capture the level a tap would open

var _page: Control
var _side: Control            # neighbour page shown while dragging
var _side_dir := 0
var _t := 0.0
var _pulse: Control
var _chev_next: Control
var _chev_prev: Control
var _rects := {}

# press / swipe tracking
var _pressing := false
var _dragging := false        # true from the moment a press became a swipe until the next press
var _press_pos := Vector2.ZERO
var _drag_dx := 0.0
var _last_x := 0.0
var _vel := 0.0
var _last_ms := 0
var _anim: Tween


## World page of a level id. WORLDS from/to are display positions (Game.PLAY_ORDER), not ids.
func world_of(level: int) -> int:
	var p := Game.pos_of(level)
	for i in WORLDS.size():
		if p >= WORLDS[i].from and p <= WORLDS[i].to:
			return i
	return 0


func _ready() -> void:
	name = "LevelSelect"
	Game.full(self)
	mouse_filter = Control.MOUSE_FILTER_STOP
	clip_contents = true
	get_viewport().size_changed.connect(_rebuild)
	_rebuild()


func _view() -> Vector2:
	return view_size_override if view_size_override != Vector2.ZERO else get_viewport().get_visible_rect().size


func is_animating() -> bool:
	return _anim != null and _anim.is_valid() and _anim.is_running()


func _process(delta: float) -> void:
	_t += delta
	if is_instance_valid(_pulse):
		var s := 1.0 + sin(_t * 5.0) * 0.06
		_pulse.scale = Vector2(s, s)
	var a := 0.42 + 0.22 * (0.5 + 0.5 * sin(_t * 2.6))
	var nudge := 4.0 * (0.5 + 0.5 * sin(_t * 2.6))
	if is_instance_valid(_chev_next):
		_chev_next.modulate.a = a
		var h: Control = _chev_next.get_child(0)
		h.position.x = float(h.get_meta("base_x")) + nudge
	if is_instance_valid(_chev_prev):
		_chev_prev.modulate.a = a * 0.55
		var hp: Control = _chev_prev.get_child(0)
		hp.position.x = float(hp.get_meta("base_x")) - nudge


# ---------------------------------------------------------------- swipe input

func _input(event: InputEvent) -> void:
	# Mouse events only: on Android touches arrive as emulated mouse events too, and with
	# emulate_touch_from_mouse on, desktop clicks also produce touch events (avoid handling both).
	if not is_visible_in_tree():
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			if is_animating():
				return
			_pressing = true
			_dragging = false
			_press_pos = event.position
			_drag_dx = 0.0
			_last_x = event.position.x
			_vel = 0.0
			_last_ms = Time.get_ticks_msec()
		elif _pressing:
			_pressing = false
			if _dragging:
				_end_drag()
				# keep _dragging true: the medal/dot under the finger gets this release next and
				# must not open; it is cleared on the next press
	elif event is InputEventMouseMotion and _pressing:
		var d: Vector2 = event.position - _press_pos
		if not _dragging and absf(d.x) > SWIPE_START and absf(d.x) > absf(d.y):
			_dragging = true
		if _dragging:
			var now := Time.get_ticks_msec()
			var dt := maxf(0.001, (now - _last_ms) / 1000.0)
			_vel = lerpf(_vel, (event.position.x - _last_x) / dt, 0.5)
			_last_x = event.position.x
			_last_ms = now
			_drag_to(d.x)
			get_viewport().set_input_as_handled()


func _drag_to(dx: float) -> void:
	var w := _view().x
	var dir := 1 if dx < 0.0 else -1   # finger moving left -> next world comes in from the right
	var target := world + dir
	if target < 0 or target >= WORLDS.size():
		# rubber band: resist, never more than ~18% of the screen
		var r := w * 0.18
		dx = r * tanh(dx / r * 0.55)
		_drop_side()
	else:
		if _side_dir != dir:
			_drop_side()
			_side = _make_page(target, false)
			_side_dir = dir
		_side.position.x = dx + dir * w
	_drag_dx = dx
	_page.position.x = dx


func _end_drag() -> void:
	var w := _view().x
	var dir := _side_dir
	var go := false
	if dir != 0 and is_instance_valid(_side):
		var far := absf(_drag_dx) > w * 0.2
		var flick := absf(_vel) > 900.0 and signf(-_vel) == float(dir)
		go = far or flick
	if go:
		_slide_to(world + dir)
	else:
		_snap_back()


func _snap_back() -> void:
	_kill_anim()
	_anim = create_tween().set_parallel(true).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_anim.tween_property(_page, "position:x", 0.0, SLIDE_TIME * 0.8)
	if is_instance_valid(_side):
		_anim.tween_property(_side, "position:x", _side_dir * _view().x, SLIDE_TIME * 0.8)
	_anim.chain().tween_callback(_drop_side)


## Animated page change (swipe, chevron, dot). Bounds-checked; same world = no-op.
func go_to_world(target: int, animate := true) -> void:
	target = clampi(target, 0, WORLDS.size() - 1)
	if target == world or is_animating():
		return
	if not animate:
		world = target
		_rebuild()
		return
	var dir := 1 if target > world else -1
	if _side_dir != dir or not is_instance_valid(_side) or int(_side.get_meta("world", -1)) != target:
		_drop_side()
		_side = _make_page(target, false)
		_side_dir = dir
		_side.position.x = _page.position.x + dir * _view().x
	_slide_to(target)


func _slide_to(target: int) -> void:
	_kill_anim()
	Game.play_sfx("click", 0.0, -6.0, 0.8)
	var w := _view().x
	var dir := _side_dir
	var old := _page
	_page = _side
	_side = null
	_side_dir = 0
	world = target
	_anim = create_tween().set_parallel(true).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_anim.tween_property(_page, "position:x", 0.0, SLIDE_TIME)
	_anim.tween_property(old, "position:x", -dir * w, SLIDE_TIME)
	_anim.chain().tween_callback(func():
		old.queue_free()
		_rebuild())   # rebuild with live widgets (chevrons, pulse) for the new world


func _kill_anim() -> void:
	if _anim and _anim.is_valid():
		_anim.kill()
	_anim = null


func _drop_side() -> void:
	if is_instance_valid(_side):
		_side.queue_free()
	_side = null
	_side_dir = 0


func _rebuild() -> void:
	_kill_anim()
	_drop_side()
	if is_instance_valid(_page):
		_page.queue_free()
	_page = _make_page(world, true)


# ---------------------------------------------------------------- page

## live = the interactive page (records rects, chevrons, pulse); false = a neighbour preview.
func _make_page(wi: int, live: bool) -> Control:
	var w: Dictionary = WORLDS[wi]
	var vs := _view()
	var page := Control.new()
	page.name = "WorldPage%d" % wi if live else "WorldPreview%d" % wi
	page.set_meta("world", wi)
	page.position = Vector2.ZERO
	page.size = vs
	page.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(page)
	var rects := {"medals": [], "labels": [], "chevrons": [], "dots": Rect2(), "banner": Rect2(),
		"back": Rect2(), "screen": Rect2(Vector2.ZERO, vs)}

	var bg := TextureRect.new()
	bg.texture = BgTex.load_tex(w.bg)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.size = vs
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	page.add_child(bg)
	var shade := ColorRect.new()
	shade.color = Color(0.05, 0.03, 0.0, 0.28)
	shade.size = vs
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	page.add_child(shade)

	# --- fixed chrome: back button (top-left), banner (top-centre), dots (bottom), chevrons
	var back_r := Rect2(16, 16, 200, 72)
	var banner_w := minf(620.0, vs.x - 2.0 * (back_r.end.x + 24.0))
	var banner_r := Rect2((vs.x - banner_w) / 2.0, 14, banner_w, BANNER_H)
	var dot_big := 18.0
	var dot_small := 12.0
	var dot_sep := 18.0
	var dots_w := dot_big + (WORLDS.size() - 1) * (dot_small + dot_sep)
	var dots_r := Rect2((vs.x - dots_w) / 2.0, vs.y - 30.0 - dot_big, dots_w, dot_big)
	var chev_h := 84.0
	var chev_next_r := Rect2(vs.x - EDGE - CHEVRON_W, vs.y * 0.5 - chev_h / 2.0, CHEVRON_W, chev_h)
	var chev_prev_r := Rect2(EDGE, vs.y * 0.5 - chev_h / 2.0, CHEVRON_W, chev_h)

	var banner := Game.make_panel(banner_r.size)
	banner.position = banner_r.position
	banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	page.add_child(banner)
	var title_txt := "دنیای %s — %s" % [Game.fa(wi + 1), w.name]
	var title_fs := 42   # v0.6.1: shrink a long world title (down to 30) so it stays inside the banner
	while title_fs > 30 and _text_w(title_txt, title_fs, 10) > banner_w - 32.0:
		title_fs -= 2
	var title := Game.make_label(title_txt, title_fs, Color(1.0, 0.86, 0.35), 10)
	Game.full(title)
	banner.add_child(title)
	rects.banner = banner_r
	rects.title_w = _text_w(title_txt, title_fs, 10)

	# --- medallions: safe content box between the chrome
	var n0: int = w.from
	var cnt: int = w.to - w.from + 1
	var med := 132.0 if cnt <= 4 else 116.0
	var x_lo0 := chev_prev_r.end.x + SAFE
	var x_hi0 := chev_next_r.position.x - SAFE
	# biggest name font (28 -> 20) that lets neighbouring medals + labels sit side by side
	var name_fs := 28 if cnt <= 4 else 25
	var half := 0.0
	var sx := 0.0
	while true:
		var label_w := 3.0 * 34.0 + 2.0 * 4.0   # star row
		for i in cnt:
			label_w = maxf(label_w, _text_w(Game.LEVEL_NAMES.get(Game.id_at(n0 + i), ""), name_fs, 8))
		half = maxf(med, label_w + 12.0) / 2.0
		sx = 0.0 if cnt == 1 else (x_hi0 - x_lo0 - 2.0 * half) / float(cnt - 1)
		if cnt == 2:
			sx = minf(sx, vs.x * 0.36)
		elif cnt > 2:
			sx = minf(sx, 270.0)   # very wide screens: keep the road together
		if cnt == 1 or sx >= half * 2.0 + 16.0 or name_fs <= 20:
			break
		name_fs -= 1
	var name_h := _ink_h(name_fs, 8)
	var time_h := _ink_h(22, 5)
	var below := 6.0 + name_h + 2.0 + 32.0 + 2.0 + time_h   # gap, name, stars, time under the medal
	var item_h := med + below
	var y_top := banner_r.end.y + 26.0
	var y_bot := dots_r.position.y - DOT_GAP
	# zig-zag rows: if neighbours would overlap side by side, drop the odd row below the even
	# row's labels; otherwise a gentle wave
	var overlap := cnt > 1 and sx < half * 2.0 + 16.0
	var dy := (item_h + 14.0) if overlap else minf(110.0, vs.y * 0.15)
	var block_h := item_h + (dy if cnt > 1 else 0.0)
	var top0 := y_top + maxf(0.0, (y_bot - y_top - block_h) * 0.45)
	var mid_x := vs.x / 2.0
	var span := sx * float(cnt - 1)
	var pts: Array[Vector2] = []
	for i in cnt:
		# Persian reads right-to-left: level order runs from the right edge to the left
		var cx := mid_x + span / 2.0 - sx * float(i)
		var cy := top0 + med / 2.0 + (dy if i % 2 == 1 else 0.0)
		pts.append(Vector2(cx, cy))

	var road := Line2D.new()
	road.width = 14
	road.default_color = Color(1.0, 0.93, 0.7, 0.85)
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
	page.add_child(road_bg)
	page.add_child(road)

	if live:
		_pulse = null
	var next := Game.frontier_id()
	for i in cnt:
		var pos := n0 + i          # number shown on the medal (play order)
		var n := Game.id_at(pos)   # level id: scene, records, button name
		var open := Game.is_open(n)
		var c := pts[i]
		var node := TextureButton.new()
		node.name = "Level%dButton" % n
		node.texture_normal = load("res://assets/ui/level_node.png")
		node.ignore_texture_size = true
		node.stretch_mode = TextureButton.STRETCH_SCALE
		node.size = Vector2(med, med)
		node.pivot_offset = Vector2(med, med) / 2.0
		node.position = c - Vector2(med, med) / 2.0
		node.mouse_filter = Control.MOUSE_FILTER_STOP if live else Control.MOUSE_FILTER_IGNORE
		page.add_child(node)
		rects.medals.append(Rect2(node.position, node.size))
		var num := Game.make_label(Game.fa(pos) if open else "قفل", int(med * 0.41) if open else 28, Color(1, 0.97, 0.85), 8)
		Game.full(num)
		num.mouse_filter = Control.MOUSE_FILTER_IGNORE
		node.add_child(num)
		var y := c.y + med / 2.0 + 6.0
		rects.labels.append(_sub_label(page, Game.LEVEL_NAMES.get(n, ""), name_fs, Color.WHITE, 8, c.x, y))
		y += name_h + 2.0
		var stars := HBoxContainer.new()
		stars.alignment = BoxContainer.ALIGNMENT_CENTER
		stars.add_theme_constant_override("separation", 4)
		stars.mouse_filter = Control.MOUSE_FILTER_IGNORE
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
		stars.size = Vector2(110, 32)
		stars.position = Vector2(c.x - 55.0, y)
		page.add_child(stars)
		rects.labels.append(Rect2(stars.position, stars.size))
		y += 32.0 + 2.0
		if Game.best.has(n) and Game.best[n].has("time"):
			rects.labels.append(_sub_label(page, Game.fa_time(float(Game.best[n].time)), 22, Color(1, 0.95, 0.75), 5, c.x, y))
		else:
			rects.labels.append(Rect2(c.x - 40.0, y, 80.0, time_h))   # reserve the time row
		if open:
			if live:
				node.pressed.connect(_on_medal.bind(n))
				if n == next:
					_pulse = node
		else:
			node.disabled = true
			node.modulate = Color(0.5, 0.5, 0.5, 0.9)

	# --- Phase B: a locked world shows a sign over its road: open it with tickets, or get tickets
	if not Game.world_unlocked(wi):
		_lock_sign(page, wi, vs, live)

	# --- page dots (round, tappable)
	var dots := Control.new()
	dots.name = "PageDots"
	dots.position = dots_r.position
	dots.size = dots_r.size
	dots.mouse_filter = Control.MOUSE_FILTER_IGNORE
	page.add_child(dots)
	var x := 0.0
	for i in WORLDS.size():
		var cur := i == wi
		var ds := dot_big if cur else dot_small
		# tap target a bit larger than the dot (never wider than half the gap on each side)
		var hit := Button.new()
		hit.name = "DotHit%d" % i
		hit.flat = true
		hit.focus_mode = Control.FOCUS_NONE
		for st_name in ["normal", "hover", "pressed", "disabled", "focus"]:
			hit.add_theme_stylebox_override(st_name, StyleBoxEmpty.new())
		hit.size = Vector2(ds + 16.0, ds + 16.0)
		hit.position = Vector2(x - 8.0, (dot_big - ds) / 2.0 - 8.0)
		hit.mouse_filter = Control.MOUSE_FILTER_STOP if live else Control.MOUSE_FILTER_IGNORE
		dots.add_child(hit)
		var d := _Dot.new()
		d.name = "Dot%d" % i
		d.fill = Color(1.0, 0.84, 0.3) if cur else Color(1, 1, 1, 0.6)
		d.size = Vector2(ds, ds)
		d.position = Vector2(8, 8)
		d.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hit.add_child(d)
		if live:
			hit.pressed.connect(_on_dot.bind(i))
		x += ds + dot_sep
	rects.dots = dots_r

	# --- edge chevrons (next on the right, a fainter one on the left for the previous world)
	if live:
		_chev_next = null
		_chev_prev = null
		if wi < WORLDS.size() - 1:
			_chev_next = _chevron(page, "NextWorld", chev_next_r, 1)
			rects.chevrons.append(chev_next_r)
		if wi > 0:
			_chev_prev = _chevron(page, "PrevWorld", chev_prev_r, -1)
			rects.chevrons.append(chev_prev_r)

		var back := Game.make_button("برگشت", back_r.size)
		back.name = "LevelSelectClose"
		back.position = back_r.position
		back.pressed.connect(queue_free)
		page.add_child(back)
		rects.back = back_r

		if wi == 2:
			var sv := Game.make_label("سوغاتی: %s از %s" % [Game.fa(Game.souvenirs.size()), Game.fa(Game.SOUVENIR_TOTAL)], 30, Color(1, 0.95, 0.7), 7)
			sv.size = Vector2(minf(280.0, vs.x - banner_r.end.x - 24.0), 50)
			sv.position = Vector2(vs.x - sv.size.x - 20.0, 30)
			sv.mouse_filter = Control.MOUSE_FILTER_IGNORE
			page.add_child(sv)
		_rects = rects
	return page


func _text_w(text: String, fs: int, outline: int) -> float:
	return get_theme_default_font().get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x + float(outline)


## Height of the visible text (glyphs + outline + shadow), not the Label's padded line box.
func _ink_h(fs: int, outline: int) -> float:
	return roundf(fs * 1.2) + float(outline) + 2.0


## Adds a label whose visible text is centred at x = cx with its top at y; returns that ink rect.
## (The Label control itself is taller: Vazirmatn's line box has a lot of padding, so it is
## centred on the ink rect and ignores the mouse.)
func _sub_label(page: Control, text: String, fs: int, col: Color, outline: int, cx: float, y: float) -> Rect2:
	var l := Game.make_label(text, fs, col, outline)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	page.add_child(l)
	var ms := l.get_combined_minimum_size()
	l.size = ms
	var ink := Rect2(cx - _text_w(text, fs, outline) / 2.0, y, _text_w(text, fs, outline), _ink_h(fs, outline))
	l.position = Vector2(cx - ms.x / 2.0, ink.get_center().y - ms.y / 2.0)
	return ink


func _chevron(page: Control, nm: String, r: Rect2, dir: int) -> Button:
	var b := Button.new()
	b.name = nm
	b.flat = true
	b.focus_mode = Control.FOCUS_NONE
	for st_name in ["normal", "hover", "pressed", "focus"]:
		b.add_theme_stylebox_override(st_name, StyleBoxEmpty.new())
	# a slightly larger hit area, but only inside the edge strip (never over a medal)
	b.position = Vector2(r.position.x - (8.0 if dir > 0 else EDGE), r.position.y - 20.0)
	b.size = Vector2(r.size.x + EDGE + 8.0, r.size.y + 40.0)
	page.add_child(b)
	var holder := Control.new()   # _process nudges this holder around its base offset
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.position = r.position - b.position
	holder.set_meta("base_x", holder.position.x)
	b.add_child(holder)
	var art := _ChevronArt.new()
	art.dir = dir
	art.size = r.size
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(art)
	b.pressed.connect(func():
		if not _dragging:
			go_to_world(world + dir))
	return b


func _lock_sign(page: Control, wi: int, vs: Vector2, live: bool) -> void:
	var board := Game.make_panel(Vector2(640, 300))
	board.name = "WorldLock" if live else "WorldLockPreview"
	board.position = Vector2((vs.x - 640.0) / 2.0, (vs.y - 300.0) / 2.0 + 20.0)
	board.mouse_filter = Control.MOUSE_FILTER_IGNORE
	page.add_child(board)
	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 10)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	Game.place(box, [0, 0, 1, 1], [30, 22, -30, -22])
	board.add_child(box)
	box.add_child(Game.make_label("این دنیا قفله", 40, Color(1.0, 0.86, 0.35), 10))
	var have_row := Game.make_counter("ticket", "بلیت‌های تو: %s" % Game.fa(Game.tickets), Game.FS.body, Color.WHITE)   # v0.13.2 icon
	have_row.get_node("Value").name = "LockTickets"
	box.add_child(have_row)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 16)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(row)
	var open_b := Game.make_button("باز کن با %s بلیت" % Game.fa(Game.WORLD_TICKET_COST), Vector2(300, 80))
	open_b.name = "UnlockWorldButton"
	open_b.texture_normal = load("res://assets/ui/button_play.png")
	row.add_child(open_b)
	var get_b := Game.make_button("گرفتن بلیت", Vector2(240, 80))
	get_b.name = "GetTicketsButton"
	row.add_child(get_b)
	if not live:
		open_b.mouse_filter = Control.MOUSE_FILTER_IGNORE
		get_b.mouse_filter = Control.MOUSE_FILTER_IGNORE
		return
	open_b.pressed.connect(func(): try_unlock(wi))
	get_b.pressed.connect(func():
		var m := get_parent()
		if m and m.has_method("open_shop"):
			m.open_shop()
			var sp: Node = m.find_child("ShopPanel", false, false)
			if sp:   # back from the shop: show the new ticket count on this page
				sp.tree_exited.connect(func():
					if is_inside_tree():
						_rebuild()))


## Phase B: opens world wi with tickets. Returns Game.unlock_world's answer and redraws the page.
func try_unlock(wi: int) -> String:
	var r := Game.unlock_world(wi)
	if r == "":
		Game.play_sfx("powerup")
		_rebuild()
	elif r == "tickets":
		var l: Label = find_child("LockTickets", true, false)
		if l:
			l.text = "بلیت کافی نداری (%s از %s)" % [Game.fa(Game.tickets), Game.fa(Game.WORLD_TICKET_COST)]
	elif r == "prev":
		var l2: Label = find_child("LockTickets", true, false)
		if l2:
			l2.text = "اول دنیای قبلی را تمام کن"
	return r


func _on_medal(n: int) -> void:
	if _dragging or is_animating():
		return   # the press turned into a swipe: never open a level
	Game.play_sfx("click")
	launch.call(n)


func _on_dot(i: int) -> void:
	if _dragging:
		return
	go_to_world(i)


## Rects of the live page (page-local, i.e. screen coordinates when the page rests at x=0).
func layout_rects() -> Dictionary:
	return _rects


class _ChevronArt extends Control:
	var dir := 1

	func _draw() -> void:
		var w := size.x
		var h := size.y
		var pts: PackedVector2Array
		if dir > 0:
			pts = PackedVector2Array([Vector2(w * 0.28, h * 0.18), Vector2(w * 0.78, h * 0.5), Vector2(w * 0.28, h * 0.82)])
		else:
			pts = PackedVector2Array([Vector2(w * 0.72, h * 0.18), Vector2(w * 0.22, h * 0.5), Vector2(w * 0.72, h * 0.82)])
		draw_polyline(pts, Color(0.2, 0.1, 0.03, 0.45), 9.0, true)   # soft dark under-stroke
		draw_polyline(pts, Color(1.0, 0.96, 0.82), 5.0, true)


## A small round page dot (drawn, so it stays a clean circle at any size).
class _Dot extends Control:
	var fill := Color.WHITE

	func _draw() -> void:
		var r := size.x / 2.0
		var c := size / 2.0
		var pts := PackedVector2Array()
		for k in 32:
			pts.append(c + Vector2.from_angle(TAU * k / 32.0) * r)
		draw_colored_polygon(pts, fill)
		draw_arc(c, r - 0.5, 0.0, TAU, 32, Color(0.3, 0.16, 0.05, 0.6), 1.5, true)

