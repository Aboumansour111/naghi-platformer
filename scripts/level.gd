extends Node2D
## Level 1 "روستای سرسبز" (green village). The whole level is built from the
## data tables below. Other levels extend this script and replace the tables in
## _setup() (see level2.gd); the tables are vars for that reason.

const Effects = preload("res://scripts/effects.gd")
const PlayerScript = preload("res://scripts/player.gd")
const GooseScript = preload("res://scripts/goose.gd")
const HudScript = preload("res://scripts/hud.gd")

const GY := 600.0             # ground walking surface (y)
const GROUND_TOP_INSET := 28.0  # distance from the ground tile's top edge to the walking surface
var LEVEL_END := 11700.0

# Solid ground segments [x_from, x_to]; gaps between them are pits.
var GROUND: Array = [[0, 1950], [2160, 3550], [3800, 5300], [5510, 7400], [7650, 9700], [9910, 11700]]
# One-way floating grass platforms [center_x, top_y].
var PLATFORMS: Array = [[1720, 420], [3675, 470], [4020, 450], [4330, 330], [7525, 460], [9220, 430], [9480, 320]]
# Rock pillars standing on the ground [center_x]; optional sheep on top.
var PILLARS: Array = [[2520, true], [6820, false], [7120, true], [10700, false]]
# Crates [center_x, stack_height].
var CRATES: Array = [[900, 1], [1150, 1], [1246, 2], [2370, 1], [5020, 1], [5116, 2], [10350, 1], [10446, 2], [10542, 3]]
# Floating brick blocks [center_x, top_y] (solid).
var BRICKS: Array = [[3000, 370], [3110, 370], [3220, 370], [8000, 519], [8110, 519], [8110, 438], [8220, 519], [8220, 438], [8220, 357], [8330, 519], [8330, 438], [8440, 519]]
# Geese: x, or [x, patrol_min, patrol_max]. Without explicit bounds a goose patrols its ground
# segment minus GOOSE_EDGE_MARGIN on each side, so it turns before any pit edge.
const GOOSE_EDGE_MARGIN := 70.0
var GEESE: Array = [1520, 2900, 3250, 4450, 4700, 4950, 6200, 6550, 8700, 8950, 9100, 10150, 10900]
var TEA: Array = [Vector2(4330, 270)]
var CHECKPOINT_X := 5760.0
var GOAL_X := 11250.0
var HOUSES: Array = [[600, 1], [3330, 2], [6080, 1], [8800, 2], [11560, 1]]
var BUSHES: Array = [180, 1380, 2350, 3480, 3950, 5020, 5650, 6450, 7800, 9050, 9990, 10820]

# Bricks that pay out coins when bumped from below [center_x, top_y, coins].
var COIN_BRICKS: Array = []
# Invisible bonus blocks, revealed by jumping into them from below [center_x, top_y, coins].
var SECRETS: Array = []
# Sticky paddy mud on the ground [x_from, x_to]: slows Naghi down.
var MUD: Array = []
# v0.1.3 (level 3 bazaar): shop awnings = springy one-way platforms [center_x, top_y]
var AWNINGS: Array = []
# hand carts = moving one-way platforms [x_from, x_to, top_y, seconds_one_way]
var CARTS: Array = []
## crumbling planks: [center_x, top]. They shake when Naghi lands, drop after CRUMBLE_DELAY and come back.
var CRUMBLES: Array = []
const CRUMBLE_DELAY := 0.8
const CRUMBLE_BACK := 2.6
var FAR_BG := "res://assets/bg/bg_far.jpg"
var MID_TINT := Color(0.92, 0.95, 1.0)
var START_TOAST := "برو که رفتیم!"

var player: CharacterBody2D
var hud
var coins := 0
var total_coins := 0
var elapsed := 0.0
var finished := false
var hearts_lost := false
var _shake := 0.0
var _world: Node2D
var _fx: Node2D
var _goal_reached := false
var _checkpoint_flag: Sprite2D
var _checkpoint_done := false
var _combo := 0  # geese stomped since Naghi last touched the ground
var _coin_sprs: Array[Sprite2D] = []  # spin/bob driven from one loop, only near the camera
var _coin_x := PackedFloat32Array()     # sorted x of _coin_sprs (window lookup by binary search)
var bonus_coins := 0  # combo bonus: shown separately, never counts toward total / the 75% star


## Override in later levels to replace the data tables above.
func _setup() -> void:
	pass


func _ready() -> void:
	_setup()
	_build_parallax()
	_world = Node2D.new()
	_world.name = "World"
	add_child(_world)
	_build_decor()
	_build_ground()
	for p in PLATFORMS:
		_add_platform(p[0], p[1])
	for p in PILLARS:
		_add_pillar(p[0], p[1])
	# v0.1.3c: one collision box per crate stack / brick column (separate stacked boxes left seams
	# that the hero's capsule could catch on while sliding up or along a wall); sprites unchanged.
	for c in CRATES:
		for i in c[1]:
			_add_block("res://assets/sprites/crate.png", Vector2(c[0], GY - 48 - 96 * i), Vector2(96, 96), false)
		_add_solid(Vector2(c[0], GY - 48 * c[1]), Vector2(96, 96 * c[1]))
	var cols := {}
	for b in BRICKS:
		_add_block("res://assets/sprites/bricks.png", Vector2(b[0], b[1] + 40.5), Vector2(110, 81), false)
		var col: Array = cols.get(b[0], [])
		col.append(float(b[1]))
		cols[b[0]] = col
	for x in cols:
		var tops: Array = cols[x]
		tops.sort()
		var start: float = tops[0]
		var prev: float = tops[0]
		for k in range(1, tops.size() + 1):
			if k < tops.size() and absf(tops[k] - prev - 81.0) < 1.0:
				prev = tops[k]
				continue
			_add_solid(Vector2(x, (start + prev + 81.0) / 2.0), Vector2(110, prev + 81.0 - start))
			if k < tops.size():
				start = tops[k]
				prev = tops[k]
	_build_coins()
	for c in COIN_BRICKS:
		_add_coin_brick(c[0], c[1], c[2])
	for c in SECRETS:
		_add_secret(c[0], c[1], c[2])
	for m in MUD:
		_add_mud(m[0], m[1])
	for t in TEA:
		_add_tea(t)
	for a in AWNINGS:
		_add_awning(a[0], a[1])
	for cr in CRUMBLES:
		_add_crumble(cr[0], cr[1])
	for c in CARTS:
		_add_cart(c[0], c[1], c[2], c[3])
	_add_checkpoint()
	_add_goal()
	_add_walls()
	_index_coins()

	player = PlayerScript.new()
	player.name = "Player"
	player.level = self
	player.position = Vector2(220, GY)
	player.spawn_point = player.position
	_world.add_child(player)
	player.camera.limit_right = int(LEVEL_END)
	player.hurt.connect(_on_player_hurt)
	player.died.connect(_on_player_died)

	for ge in GEESE:
		var gx: float = ge[0] if ge is Array else float(ge)
		var g := GooseScript.new()
		g.position = Vector2(gx, _ground_y_at(gx))
		if ge is Array:
			g.patrol_min = ge[1]
			g.patrol_max = ge[2]
		else:
			var b := _goose_bounds(gx)
			g.patrol_min = b.x
			g.patrol_max = b.y
			# a goose placed against a crate/pillar starts inside its range instead of touching it
			if b.x < b.y:
				g.position.x = clampf(gx, b.x, b.y)
		g.player = player
		g.level = self
		_world.add_child(g)

	_fx = Node2D.new()
	_fx.z_index = 20
	_world.add_child(_fx)

	hud = HudScript.new()
	hud.level = self
	add_child(hud)
	hud.set_hearts(player.hearts)
	hud.set_coins(0)
	Game.play_music()
	hud.show_toast(START_TOAST)


func _process(delta: float) -> void:
	_animate_coins()
	if not finished:
		elapsed += delta
		hud.set_time(elapsed)
	if _shake > 0.0:
		_shake = maxf(_shake - delta * 40.0, 0.0)
		player.camera.offset = Vector2(randf_range(-_shake, _shake), randf_range(-_shake, _shake))
	else:
		player.camera.offset = Vector2.ZERO


func _index_coins() -> void:
	var pairs := []
	for spr in _coin_sprs:
		pairs.append([(spr.get_parent() as Node2D).position.x, spr])
	pairs.sort_custom(func(p, q): return p[0] < q[0])
	_coin_sprs.clear()
	_coin_x.resize(pairs.size())
	for i in pairs.size():
		_coin_x[i] = pairs[i][0]
		_coin_sprs.append(pairs[i][1])


## Number of coin sprites the last _animate_coins() touched (smoke test / debug overlay).
var coins_animated := 0


func _animate_coins() -> void:
	var cam: Camera2D = player.camera
	var cx: float = cam.get_screen_center_position().x
	var v := Time.get_ticks_msec() * 0.001 * TAU / 1.6
	coins_animated = 0
	# only the coins inside the camera window [cx-900, cx+900]: binary search, then walk right
	var i := _coin_x.bsearch(cx - 900.0)
	var n := _coin_x.size()
	while i < n and _coin_x[i] <= cx + 900.0:
		var spr := _coin_sprs[i]
		i += 1
		if spr == null:
			continue
		var phase: float = _coin_x[i - 1] * 0.01
		spr.scale.x = 0.25 + 0.75 * absf(cos(v + phase))
		spr.position.y = sin(v * 0.5 + phase) * 5.0
		coins_animated += 1


# ------------------------------------------------------------------ build

func _build_parallax() -> void:
	var far_tex: Texture2D = load(FAR_BG)
	var far := Parallax2D.new()
	far.scroll_scale = Vector2(0.12, 1.0)
	var k := 860.0 / far_tex.get_height()
	far.repeat_size = Vector2(far_tex.get_width() * k, 0)
	far.repeat_times = 3
	var fs := Sprite2D.new()
	fs.texture = far_tex
	fs.centered = false
	fs.scale = Vector2(k, k)
	fs.position = Vector2(0, -140)
	far.add_child(fs)
	add_child(far)

	var mid_tex: Texture2D = load("res://assets/bg/bg_mid.png")
	var mid := Parallax2D.new()
	mid.scroll_scale = Vector2(0.4, 1.0)
	mid.repeat_size = Vector2(mid_tex.get_width(), 0)
	mid.repeat_times = 3
	var ms := Sprite2D.new()
	ms.texture = mid_tex
	ms.centered = false
	ms.position = Vector2(0, GY - mid_tex.get_height() + 40)
	ms.modulate = MID_TINT
	mid.add_child(ms)
	add_child(mid)


func _build_ground() -> void:
	var tex: Texture2D = load("res://assets/sprites/ground.png")
	# v0.1.3b: the lower camera shows what is under the ground strip: soil below each segment
	# and a dark shaded depth inside each pit (otherwise the sky colour would show through).
	var deep := ColorRect.new()
	deep.color = Color(0.07, 0.045, 0.03)
	deep.position = Vector2(-200, GY + 230)
	deep.size = Vector2(LEVEL_END + 400, 400)
	_world.add_child(deep)
	for i in range(GROUND.size() - 1):
		var a: float = GROUND[i][1]
		var b: float = GROUND[i + 1][0]
		var pit := Polygon2D.new()
		pit.polygon = PackedVector2Array([Vector2(a, GY + 20), Vector2(b, GY + 20), Vector2(b, GY + 240), Vector2(a, GY + 240)])
		var top_c := Color(0.22, 0.15, 0.1, 0.0)
		var bot_c := Color(0.07, 0.045, 0.03, 1.0)
		pit.vertex_colors = PackedColorArray([top_c, top_c, bot_c, bot_c])
		_world.add_child(pit)
	for seg in GROUND:
		var soil := ColorRect.new()
		soil.color = Color(0.33, 0.21, 0.13)
		soil.position = Vector2(seg[0] + 4, GY - GROUND_TOP_INSET + 150)
		soil.size = Vector2(seg[1] - seg[0] - 8, 120)
		_world.add_child(soil)
	for seg in GROUND:
		var x0: float = seg[0]
		var x1: float = seg[1]
		var body := StaticBody2D.new()
		body.collision_layer = 1
		var cs := CollisionShape2D.new()
		var r := RectangleShape2D.new()
		r.size = Vector2(x1 - x0, 400)
		cs.shape = r
		cs.position = Vector2((x0 + x1) / 2.0, GY + 200)
		body.add_child(cs)
		_world.add_child(body)
		var spr := Sprite2D.new()
		spr.texture = tex
		spr.centered = false
		spr.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
		spr.region_enabled = true
		spr.region_rect = Rect2(x0 * 0.37, 0, x1 - x0, tex.get_height())
		spr.position = Vector2(x0, GY - GROUND_TOP_INSET)
		_world.add_child(spr)
		# soft rounded edges at the pit borders
		for edge_x in [x0, x1]:
			if edge_x <= 0.0 or edge_x >= LEVEL_END:
				continue
			var cap := Sprite2D.new()
			cap.texture = load("res://assets/sprites/pillar.png")
			cap.region_enabled = true
			cap.region_rect = Rect2(0, 0, 170, 218)
			cap.scale = Vector2(0.55, 1.0)
			cap.position = Vector2(edge_x, GY + 95)
			cap.z_index = 1
			_world.add_child(cap)


## Patrol range for a goose standing at gx: its ground segment minus GOOSE_EDGE_MARGIN, cut by
## the nearest crate stack / pillar on either side (so it turns before touching them too).
func _goose_bounds(gx: float) -> Vector2:
	var lo := -INF
	var hi := INF
	for seg in GROUND:
		if gx >= seg[0] and gx <= seg[1]:
			lo = seg[0] + GOOSE_EDGE_MARGIN
			hi = seg[1] - GOOSE_EDGE_MARGIN
	var obst := []  # [center_x, half_width]
	for c in CRATES:
		obst.append([c[0], 48.0])
	for p in PILLARS:
		obst.append([p[0], 70.0])
	for o in obst:
		if o[0] < gx:
			lo = maxf(lo, o[0] + o[1] + 45.0)
		else:
			hi = minf(hi, o[0] - o[1] - 45.0)
	return Vector2(lo, hi)


func _ground_y_at(_x: float) -> float:
	return GY


func _add_platform(cx: float, top: float) -> void:
	var body := StaticBody2D.new()
	body.position = Vector2(cx, top)
	var cs := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(220, 24)
	cs.shape = r
	cs.position = Vector2(0, 12)
	cs.one_way_collision = true
	body.add_child(cs)
	var spr := Sprite2D.new()
	spr.texture = load("res://assets/sprites/platform_float.png")
	spr.centered = false
	spr.position = Vector2(-130, -18)
	body.add_child(spr)
	_world.add_child(body)
	# idle bob for life
	var tw := body.create_tween().set_loops()
	tw.tween_property(spr, "position:y", -14.0, 1.4).set_trans(Tween.TRANS_SINE)
	tw.tween_property(spr, "position:y", -18.0, 1.4).set_trans(Tween.TRANS_SINE)


func _add_crumble(cx: float, top: float) -> void:
	var body := StaticBody2D.new()
	body.add_to_group("crumbles")
	body.position = Vector2(cx, top)
	body.collision_layer = 1
	var cs := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(200, 24)
	cs.shape = r
	cs.position = Vector2(0, 12)
	cs.one_way_collision = true
	body.add_child(cs)
	var spr := Sprite2D.new()
	spr.texture = load("res://assets/sprites/platform_float.png")
	spr.centered = false
	spr.scale = Vector2(0.9, 1.0)
	spr.position = Vector2(-117, -18)
	spr.modulate = Color(0.95, 0.72, 0.5)   # warmer, cracked-looking: tells it apart from safe platforms
	body.add_child(spr)
	_world.add_child(body)
	var sense := Area2D.new()
	sense.collision_layer = 0
	sense.collision_mask = 2
	var ss := CollisionShape2D.new()
	var sr := RectangleShape2D.new()
	sr.size = Vector2(190, 16)
	ss.shape = sr
	ss.position = Vector2(0, -8)
	sense.add_child(ss)
	body.add_child(sense)
	var state := {"busy": false}
	sense.body_entered.connect(func(b):
		if b != player or state.busy or player.velocity.y < -10.0:
			return
		state.busy = true
		var tw := body.create_tween()
		for i in 5:   # warning shake
			tw.tween_property(spr, "position:x", -117.0 + (6.0 if i % 2 == 0 else -6.0), CRUMBLE_DELAY / 5.0)
		tw.tween_callback(func():
			cs.set_deferred("disabled", true)
			Game.play_sfx("stomp", 0.1, -6.0))
		tw.tween_property(spr, "position:y", 260.0, 0.45).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tw.parallel().tween_property(spr, "modulate:a", 0.0, 0.45)
		tw.tween_interval(CRUMBLE_BACK)
		tw.tween_callback(func():
			spr.position = Vector2(-117, -18)
			cs.set_deferred("disabled", false)
			state.busy = false)
		tw.tween_property(spr, "modulate:a", 1.0, 0.3))


func _add_pillar(cx: float, with_sheep: bool) -> void:
	var tex: Texture2D = load("res://assets/sprites/pillar.png")
	var top := GY - tex.get_height() + 16 + 20
	var body := StaticBody2D.new()
	body.position = Vector2(cx, top)
	var cs := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(140, GY - top + 20)
	cs.shape = r
	cs.position = Vector2(0, r.size.y / 2.0)
	body.add_child(cs)
	var spr := Sprite2D.new()
	spr.texture = tex
	spr.centered = false
	spr.position = Vector2(-85, -16)
	body.add_child(spr)
	_world.add_child(body)
	if with_sheep:
		_add_sheep(Vector2(cx, top))


func _add_sheep(feet: Vector2) -> void:
	var sheep := StaticBody2D.new()
	sheep.position = feet
	var cs := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(110, 70)
	cs.shape = r
	cs.position = Vector2(0, -35)
	sheep.add_child(cs)
	var spr := Sprite2D.new()
	spr.texture = load("res://assets/sprites/sheep.png")
	spr.offset = Vector2(0, -spr.texture.get_height() / 2.0 + 6)
	sheep.add_child(spr)
	var area := Area2D.new()
	area.collision_layer = 0
	area.collision_mask = 2
	var acs := CollisionShape2D.new()
	var ar := RectangleShape2D.new()
	ar.size = Vector2(100, 20)
	acs.shape = ar
	acs.position = Vector2(0, -78)
	area.add_child(acs)
	sheep.add_child(area)
	_world.add_child(sheep)
	area.body_entered.connect(func(b):
		if b == player and player.velocity.y >= 0.0:
			player.super_bounce()
			Game.play_sfx("jump", 0.0, 0.0)
			spr.scale = Vector2(1.25, 0.75)
			var tw := spr.create_tween()
			tw.tween_property(spr, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
			spawn_puff(feet + Vector2(0, -70), 1.2))


## Shop awning: a striped canvas roof; landing on it from above launches Naghi high.
func _add_awning(cx: float, top: float) -> void:
	const W := 210.0
	var body := StaticBody2D.new()
	body.position = Vector2(cx, top)
	var cs := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(W, 18)
	cs.shape = r
	cs.position = Vector2(0, 9)
	cs.one_way_collision = true
	body.add_child(cs)
	var vis := Node2D.new()
	body.add_child(vis)
	# poles down to the ground so it reads as a stall
	for sx in [-W / 2 + 14, W / 2 - 14]:
		var pole := Line2D.new()
		pole.points = PackedVector2Array([Vector2(sx, 10), Vector2(sx, GY - top)])
		pole.width = 9
		pole.default_color = Color(0.42, 0.26, 0.13)
		body.add_child(pole)
		body.move_child(pole, 0)
	var n := 7
	var sw := W / n
	for i in n:
		var stripe := Polygon2D.new()
		var x0 := -W / 2 + i * sw
		stripe.polygon = PackedVector2Array([Vector2(x0 + 6, -14), Vector2(x0 + sw + 6, -14),
			Vector2(x0 + sw, 16), Vector2(x0 + sw * 0.5, 26), Vector2(x0, 16)])
		stripe.color = Color(0.86, 0.2, 0.17) if i % 2 == 0 else Color(0.98, 0.93, 0.8)
		vis.add_child(stripe)
	var edge := Line2D.new()
	edge.points = PackedVector2Array([Vector2(-W / 2 + 6, -14), Vector2(W / 2 + 6, -14)])
	edge.width = 6
	edge.default_color = Color(0.45, 0.12, 0.08)
	vis.add_child(edge)
	_world.add_child(body)
	var area := Area2D.new()
	area.collision_layer = 0
	area.collision_mask = 2
	var acs := CollisionShape2D.new()
	var ar := RectangleShape2D.new()
	ar.size = Vector2(W - 20, 16)
	acs.shape = ar
	acs.position = Vector2(0, -10)
	area.add_child(acs)
	body.add_child(area)
	area.body_entered.connect(func(b):
		if b == player and player.velocity.y >= 0.0:
			player.spring_bounce(1.28)
			Game.play_sfx("jump", 0.1, 0.0)
			vis.scale = Vector2(1.12, 0.6)
			var tw := vis.create_tween()
			tw.tween_property(vis, "scale", Vector2.ONE, 0.45).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT))
	body.add_to_group("awnings")


## Hand cart: a wooden cart that rolls back and forth; Naghi rides on it (AnimatableBody2D).
func _add_cart(x_from: float, x_to: float, top: float, secs: float) -> void:
	var cart := AnimatableBody2D.new()
	cart.sync_to_physics = true
	cart.position = Vector2(x_from, top)
	var cs := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(190, 20)
	cs.shape = r
	cs.position = Vector2(0, 10)
	cs.one_way_collision = true
	cart.add_child(cs)
	var bed := Sprite2D.new()
	bed.texture = load("res://assets/sprites/crate.png")
	bed.scale = Vector2(2.0, 0.55)
	bed.position = Vector2(0, 26)
	cart.add_child(bed)
	for wx in [-62, 62]:
		var wheel := Polygon2D.new()
		var pts := PackedVector2Array()
		for k in 14:
			pts.append(Vector2(cos(k * TAU / 14), sin(k * TAU / 14)) * 22)
		wheel.polygon = pts
		wheel.color = Color(0.3, 0.18, 0.09)
		wheel.position = Vector2(wx, 62)
		var hub := Polygon2D.new()
		hub.polygon = PackedVector2Array([Vector2(-6, -6), Vector2(6, -6), Vector2(6, 6), Vector2(-6, 6)])
		hub.color = Color(0.75, 0.6, 0.3)
		wheel.add_child(hub)
		cart.add_child(wheel)
	_world.add_child(cart)
	cart.add_to_group("carts")
	var tw := cart.create_tween().set_loops().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tw.tween_property(cart, "position:x", x_to, secs).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_interval(0.5)
	tw.tween_property(cart, "position:x", x_from, secs).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_interval(0.5)


func _add_solid(center: Vector2, size: Vector2) -> void:
	var body := StaticBody2D.new()
	body.position = center
	var cs := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = size
	cs.shape = r
	body.add_child(cs)
	_world.add_child(body)


func _add_block(tex_path: String, center: Vector2, size: Vector2, solid := true) -> void:
	if not solid:
		var s := Sprite2D.new()
		s.texture = load(tex_path)
		s.position = center
		_world.add_child(s)
		return
	var body := StaticBody2D.new()
	body.position = center
	var cs := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = size
	cs.shape = r
	body.add_child(cs)
	var spr := Sprite2D.new()
	spr.texture = load(tex_path)
	body.add_child(spr)
	_world.add_child(body)


func _add_walls() -> void:
	for x in [-20.0, LEVEL_END + 20.0]:
		var body := StaticBody2D.new()
		var cs := CollisionShape2D.new()
		var r := RectangleShape2D.new()
		r.size = Vector2(40, 2000)
		cs.shape = r
		cs.position = Vector2(x, 0)
		body.add_child(cs)
		_world.add_child(body)


func _build_decor() -> void:
	for h in HOUSES:
		var s := Sprite2D.new()
		s.texture = load("res://assets/sprites/house%d.png" % h[1])
		s.position = Vector2(h[0], GY + 8 - s.texture.get_height() / 2.0)
		s.modulate = Color(0.93, 0.93, 0.93)
		_world.add_child(s)
	for bx in BUSHES:
		var s := Sprite2D.new()
		s.texture = load("res://assets/sprites/bush.png")
		s.position = Vector2(bx, GY + 6 - s.texture.get_height() / 2.0)
		_world.add_child(s)


# ------------------------------------------------------------------ coins

func _build_coins() -> void:
	var pts: Array[Vector2] = []
	# tutorial line
	for i in 5:
		pts.append(Vector2(420 + i * 70, GY - 60))
	# over crate stairs
	for i in 4:
		pts.append(Vector2(1110 + i * 70, GY - 290 - (20 if i in [1, 2] else 0)))
	# floating platform
	for i in 3:
		pts.append(Vector2(1650 + i * 70, 360))
	_arc(pts, 2055, GY - 140, 3, 90.0)       # pit 1
	# sheep bounce reward (high)
	for i in 6:
		pts.append(Vector2(2420 + i * 70, 150))
	for i in 3:
		pts.append(Vector2(3040 + i * 70 - 30, 300))   # above bricks
	_arc(pts, 3675, 330, 3, 70.0)            # pit 2
	for i in 3:
		pts.append(Vector2(3960 + i * 60, 390))
	for i in 5:
		pts.append(Vector2(4500 + i * 80, GY - 60))
	_arc(pts, 5405, GY - 150, 3, 90.0)       # pit 3
	for i in 4:
		pts.append(Vector2(6250 + i * 70, GY - 60))
	for i in 3:
		pts.append(Vector2(6750 + i * 70, 300))   # on pillar
	for i in 5:
		pts.append(Vector2(7000 + i * 75, 140))   # sheep bounce 2
	_arc(pts, 7525, 400, 3, 70.0)            # pit 4
	for i in 3:
		pts.append(Vector2(8110 + i * 110, 300 - i * 40))   # brick pyramid
	for i in 3:
		pts.append(Vector2(9160 + i * 60, 370))
	for i in 3:
		pts.append(Vector2(9420 + i * 60, 260))
	_arc(pts, 9805, GY - 170, 4, 80.0)       # pit 5
	for i in 6:
		pts.append(Vector2(10500 + i * 70, 270 - (40 if i < 3 else 0)))
	for i in 4:
		pts.append(Vector2(10950 + i * 70, GY - 60))
	for p in pts:
		_add_coin(p)
	total_coins = pts.size()


func _arc(pts: Array[Vector2], cx: float, top: float, n: int, step: float) -> void:
	for i in n:
		var t := (i - (n - 1) / 2.0)
		pts.append(Vector2(cx + t * step, top + t * t * 18.0))


func _add_coin(pos: Vector2) -> void:
	var a := Area2D.new()
	a.position = pos
	a.collision_layer = 0
	a.collision_mask = 2
	var cs := CollisionShape2D.new()
	var c := CircleShape2D.new()
	c.radius = 30
	cs.shape = c
	a.add_child(cs)
	var spr := Sprite2D.new()
	spr.texture = load("res://assets/sprites/coin.png")
	a.add_child(spr)
	_world.add_child(a)
	spr.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF  # animated per frame
	_coin_sprs.append(spr)
	a.body_entered.connect(func(b):
		if b != player or a.get_meta("taken", false):
			return
		a.set_meta("taken", true)
		coins += 1
		hud.set_coins(coins)
		Game.play_sfx("coin", 0.04, -3.0)
		Effects.burst(_fx, a.position, Color(1.0, 0.86, 0.3), 12, 220.0, 0.45, 0.7, 200.0)
		var ci := _coin_sprs.find(spr)
		if ci >= 0:
			_coin_sprs[ci] = null  # keep indices aligned with _coin_x
		spr.scale.x = 1.0
		var t2 := a.create_tween()
		t2.tween_property(spr, "position:y", -60.0, 0.25).set_ease(Tween.EASE_OUT)
		t2.parallel().tween_property(spr, "modulate:a", 0.0, 0.25)
		t2.tween_callback(a.queue_free))


# ------------------------------------------------------------------ bonus bricks / secrets / mud

func _physics_process(_delta: float) -> void:
	if player == null:
		return
	if _combo > 0 and player.is_on_floor():
		_combo = 0
	if MUD.is_empty():
		return
	var mul := 1.0
	if player.is_on_floor():
		var x := player.global_position.x
		for m in MUD:
			if x >= m[0] and x <= m[1]:
				mul = 0.55
				break
	player.speed_mul = mul


func _bump_area(cx: float, bottom: float) -> Area2D:
	var a := Area2D.new()
	a.position = Vector2(cx, bottom + 9)
	a.collision_layer = 0
	a.collision_mask = 2
	var cs := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(84, 16)
	cs.shape = r
	a.add_child(cs)
	_world.add_child(a)
	return a


func _pop_coin(pos: Vector2, bonus := false) -> void:
	if bonus:
		bonus_coins += 1
		hud.set_bonus(bonus_coins)
	else:
		coins = mini(coins + 1, total_coins)
		hud.set_coins(coins)
	Game.play_sfx("coin", 0.04, -3.0)
	var spr := Sprite2D.new()
	spr.texture = load("res://assets/sprites/coin.png")
	spr.position = pos
	_fx.add_child(spr)
	var tw := spr.create_tween()
	tw.tween_property(spr, "position:y", pos.y - 110.0, 0.28).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	tw.parallel().tween_property(spr, "scale:x", 0.3, 0.28)
	tw.tween_property(spr, "modulate:a", 0.0, 0.15)
	tw.tween_callback(spr.queue_free)


func _add_coin_brick(cx: float, top: float, n: int) -> void:
	total_coins += n
	var body := StaticBody2D.new()
	body.position = Vector2(cx, top + 40.5)
	var cs := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(110, 81)
	cs.shape = r
	body.add_child(cs)
	var spr := Sprite2D.new()
	spr.texture = load("res://assets/sprites/bricks.png")
	spr.modulate = Color(1.25, 1.05, 0.6)  # golden tint = "hit me"
	body.add_child(spr)
	_world.add_child(body)
	var a := _bump_area(cx, top + 81.0)
	var left := [n]
	a.body_entered.connect(func(b):
		if b != player or left[0] <= 0 or player.velocity.y > 60.0:
			return
		left[0] -= 1
		_pop_coin(Vector2(cx, top - 30))
		var tw := spr.create_tween()
		tw.tween_property(spr, "position:y", -14.0, 0.06)
		tw.tween_property(spr, "position:y", 0.0, 0.1)
		if left[0] <= 0:
			spr.modulate = Color(0.62, 0.55, 0.5))


func _add_secret(cx: float, top: float, n: int) -> void:
	total_coins += n
	var hint := Sprite2D.new()  # a faint shimmer: curious players will jump into it
	hint.texture = Effects.glow_texture(Color(1.0, 0.95, 0.6))
	hint.position = Vector2(cx, top + 40)
	hint.modulate.a = 0.28
	hint.scale = Vector2(1.4, 1.4)
	_world.add_child(hint)
	var a := _bump_area(cx, top + 81.0)
	a.body_entered.connect(func(b):
		if b != player or a.has_meta("open"):
			return
		a.set_meta("open", true)
		hint.queue_free()
		# adding a physics body inside a physics callback must be deferred
		_add_block.call_deferred("res://assets/sprites/bricks.png", Vector2(cx, top + 40.5), Vector2(110, 81))
		for i in n:
			get_tree().create_timer(0.07 * i, false).timeout.connect(func(): _pop_coin(Vector2(cx + randf_range(-30, 30), top - 20)))
		hud.show_toast("گنج پنهان! +%s سکه" % Game.fa(n), Color(1.0, 0.9, 0.4))
		Effects.burst(_fx, Vector2(cx, top + 40), Color(1.0, 0.88, 0.35), 22, 300.0, 0.6, 1.0, 200.0)
		shake(5.0))


func _add_mud(x0: float, x1: float) -> void:
	var poly := Polygon2D.new()
	var pts := PackedVector2Array()
	var steps := int((x1 - x0) / 40.0)
	for i in steps + 1:  # wobbly top edge
		var x := x0 + (x1 - x0) * i / steps
		pts.append(Vector2(x, GY - 6 - sin(i * 1.7) * 3.0 - (0.0 if i == 0 or i == steps else 4.0)))
	pts.append(Vector2(x1 + 10, GY + 16))
	pts.append(Vector2(x0 - 10, GY + 16))
	poly.polygon = pts
	poly.color = Color(0.36, 0.25, 0.15)
	poly.z_index = 2
	_world.add_child(poly)
	var shine := Polygon2D.new()  # wet highlight
	shine.polygon = PackedVector2Array([Vector2(x0 + 30, GY - 6), Vector2(x1 - 30, GY - 8), Vector2(x1 - 60, GY - 2), Vector2(x0 + 60, GY - 1)])
	shine.color = Color(0.62, 0.72, 0.78, 0.45)
	shine.z_index = 2
	_world.add_child(shine)


# ------------------------------------------------------------------ pickups / goal

func _add_tea(pos: Vector2) -> void:
	var a := Area2D.new()
	a.position = pos
	a.collision_layer = 0
	a.collision_mask = 2
	var cs := CollisionShape2D.new()
	var c := CircleShape2D.new()
	c.radius = 40
	cs.shape = c
	a.add_child(cs)
	var glow := Sprite2D.new()
	glow.texture = Effects.glow_texture(Color(1.0, 0.75, 0.3))
	glow.scale = Vector2(2.6, 2.6)
	a.add_child(glow)
	var spr := Sprite2D.new()
	spr.texture = load("res://assets/sprites/tea.png")
	a.add_child(spr)
	_world.add_child(a)
	var tw := a.create_tween().set_loops()
	tw.tween_property(glow, "scale", Vector2(3.2, 3.2), 0.6).set_trans(Tween.TRANS_SINE)
	tw.parallel().tween_property(spr, "position:y", -8.0, 0.6).set_trans(Tween.TRANS_SINE)
	tw.tween_property(glow, "scale", Vector2(2.4, 2.4), 0.6).set_trans(Tween.TRANS_SINE)
	tw.parallel().tween_property(spr, "position:y", 0.0, 0.6).set_trans(Tween.TRANS_SINE)
	a.body_entered.connect(func(b):
		if b != player:
			return
		player.power_up()
		hud.show_toast("من نوکرتم! چای قندپهلو، قدرت دوبرابر", Color(1.0, 0.8, 0.35))
		Effects.burst(_fx, a.position, Color(1.0, 0.7, 0.3), 26, 320.0, 0.7, 1.2, 100.0)
		a.queue_free())


func _add_checkpoint() -> void:
	var a := Area2D.new()
	a.position = Vector2(CHECKPOINT_X, GY)
	a.collision_layer = 0
	a.collision_mask = 2
	var cs := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(80, 300)
	cs.shape = r
	cs.position = Vector2(0, -150)
	a.add_child(cs)
	_checkpoint_flag = Sprite2D.new()
	_checkpoint_flag.texture = load("res://assets/sprites/checkpoint.png")
	_checkpoint_flag.offset = Vector2(0, -_checkpoint_flag.texture.get_height() / 2.0 + 6)
	_checkpoint_flag.modulate = Color(0.75, 0.75, 0.75)
	a.add_child(_checkpoint_flag)
	_world.add_child(a)
	a.body_entered.connect(func(b):
		if b != player or _checkpoint_done:
			return
		_checkpoint_done = true
		player.spawn_point = Vector2(CHECKPOINT_X, GY - 10)
		Game.play_sfx("checkpoint")
		hud.show_toast("فدایی داری! ایست بازرسی ذخیره شد", Color(0.7, 1.0, 0.6))
		_checkpoint_flag.modulate = Color.WHITE
		_checkpoint_flag.scale = Vector2(1.2, 0.8)
		var tw := _checkpoint_flag.create_tween()
		tw.tween_property(_checkpoint_flag, "scale", Vector2.ONE, 0.5).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
		Effects.burst(_fx, a.position + Vector2(0, -150), Color(0.6, 1.0, 0.5), 20, 260.0, 0.6, 1.0, 200.0))


func _add_goal() -> void:
	# goal: Arastoo's old camper bus (from the series), door side facing the hero
	var camper := Sprite2D.new()
	camper.texture = load("res://assets/sprites/camper.png")
	camper.position = Vector2(GOAL_X, GY + 10 - camper.texture.get_height() / 2.0)
	_world.add_child(camper)
	var a := Area2D.new()
	a.position = Vector2(GOAL_X - 150, GY)
	a.collision_layer = 0
	a.collision_mask = 2
	var cs := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(60, 400)
	cs.shape = r
	cs.position = Vector2(0, -200)
	a.add_child(cs)
	_world.add_child(a)
	a.body_entered.connect(func(b):
		if b == player:
			_win())


func _win() -> void:
	if _goal_reached:
		return
	_goal_reached = true
	finished = true
	player.win()
	Game.stop_music()
	Game.play_sfx("victory")
	hud.set_controls_visible(false)
	for i in 4:
		Effects.burst(_fx, player.position + Vector2(randf_range(-200, 200), randf_range(-320, -160)),
			[Color(1, 0.85, 0.3), Color(1, 0.4, 0.3), Color(0.5, 0.9, 1.0), Color(0.6, 1, 0.5)][i], 24, 380.0, 1.0, 1.1, 500.0)
	var stars := 1
	if coins >= int(ceil(total_coins * 0.75)):
		stars += 1
	if not hearts_lost:
		stars += 1
	if stars == 3:  # the crowd cheers (a line others shout about Naghi in the series)
		hud.show_toast("پلنگ مازندران، معمولیِ قهرمان!", Color(1.0, 0.9, 0.4))
	Game.unlock_level(Game.current_level + 1)
	var record := Game.record_result(Game.current_level, coins, elapsed, stars)
	var daily := Game.daily_check(coins, total_coins, elapsed, not hearts_lost)
	Game.last_result = {"coins": coins, "total": total_coins, "bonus": bonus_coins, "time": elapsed, "stars": stars, "record": record, "daily": daily}
	# a tween bound to this level node dies with it (scene change during the 1.6 s is safe)
	var tw := create_tween()
	tw.tween_interval(1.6)
	tw.tween_callback(_show_victory_delayed)


func _show_victory_delayed() -> void:
	if is_instance_valid(hud) and hud.is_inside_tree():
		hud.show_victory(coins, total_coins, elapsed, Game.last_result.get("stars", 1), Game.last_result.get("record", false), bonus_coins)


# ------------------------------------------------------------------ events / juice

func _on_player_hurt(hearts_left: int) -> void:
	hearts_lost = true
	_combo = 0
	hud.set_hearts(hearts_left)
	if hearts_left > 0:
		var line := "ایشه!" if player.last_hurt == "hit" else "مگه میشه؟ مگه داریم؟"
		hud.show_toast(line, Color(1.0, 0.65, 0.5))


func _on_player_died() -> void:
	finished = true
	Game.stop_music()
	hud.show_game_over()


func on_goose_stomped(pos: Vector2) -> void:
	shake(9.0)
	Game.buzz(40)
	_combo += 1
	if _combo >= 2:  # chain stomps without landing: x2 gives 2 bonus coins, x3 gives 3...
		for i in _combo:
			get_tree().create_timer(0.06 * i, false).timeout.connect(func(): _pop_coin(pos + Vector2(0, -60), true))
		hud.show_toast("کمبو ×%s — رو به رشدی؟" % Game.fa(_combo), Color(1.0, 0.85, 0.35))
	Effects.burst(_fx, pos + Vector2(0, -30), Color(1, 1, 1), 14, 260.0, 0.5, 1.0, 300.0)


func shake(amount: float) -> void:
	if Game.screenshot_mode:
		return
	_shake = maxf(_shake, amount)


func spawn_puff(pos: Vector2, size := 1.0) -> void:
	if _fx:
		Effects.burst(_fx, pos, Color(0.92, 0.84, 0.68), int(6 * size) + 2, 90.0 * size, 0.4, 0.8 * size, -60.0)
