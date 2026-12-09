extends Node2D
## v0.6 world 5 "آذربایجان": the mountain ram (قوچ کوهی). Trots along its patch of ground; when
## Naghi is in front of it on the same level it TELEGRAPHS (0.8 s: head down, hoof scrape, puff of
## breath, little shake) and then CHARGES straight ahead, fast, until the end of its patch. After a
## charge it stands still to catch its breath (the safe moment to jump on it).
## Fair rules: the charge only ever goes along the ground (jump it), the telegraph is long and loud,
## it never leaves its patrol range (never falls into a pit), a stomp from above knocks it out for
## good (dizzy stars, it trots off the screen), the cork blaster knocks it out too. No blood.

const WALK := 70.0
const CHARGE := 560.0
const TELEGRAPH := 0.8
const RECOVER := 0.9
const SIGHT := 640.0
const COOLDOWN := 1.4
const WAKE_DIST := 1500.0

var level: Node
var player: CharacterBody2D
var patrol_min := -INF
var patrol_max := INF
var dead := false
var state := "walk"          # walk | tele | charge | recover
var charges := 0             # read by the smoke test
var tele_time := 0.0         # how long the last telegraph lasted (smoke test)
var sprite: Sprite2D
var area: Area2D
var _dir := -1.0
var _t := 0.0
var _cool := 0.6
var _tex_walk: Texture2D
var _tex_charge: Texture2D
var _tex_dizzy: Texture2D


func _ready() -> void:
	# v0.6 polish: soft contact shadow at the feet (drawn before the sprite)
	var _sh: Polygon2D = load("res://scripts/effects.gd").make_shadow(52.0, 10.0)
	_sh.position = Vector2(0, -2)
	add_child(_sh)
	z_index = 2   # same layer as Naghi so the shadow shows on ice/stone overlays
	add_to_group("rams")
	_tex_walk = load("res://assets/sprites/ram_walk.png")
	_tex_charge = load("res://assets/sprites/ram_charge.png")
	_tex_dizzy = load("res://assets/sprites/ram_dizzy.png")
	sprite = Sprite2D.new()
	sprite.centered = true
	_set_tex(_tex_walk)
	sprite.scale = Vector2(0.82, 0.82)
	add_child(sprite)
	area = Area2D.new()
	area.collision_layer = 0
	area.collision_mask = 2
	var cs := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(110, 90)
	cs.shape = r
	cs.position = Vector2(0, -48)
	area.add_child(cs)
	add_child(area)
	area.body_entered.connect(_on_body)
	_face()


## feet of every pose on the ground line (the poses have different heights)
func _set_tex(t: Texture2D) -> void:
	sprite.texture = t
	sprite.offset = Vector2(0, -t.get_height() / 2.0 + 4.0)


func _face() -> void:
	sprite.flip_h = _dir < 0.0   # the painted ram faces right


func _physics_process(delta: float) -> void:
	if dead or player == null:
		return
	var dx := player.global_position.x - global_position.x
	if absf(dx) > WAKE_DIST:
		return
	_t += delta
	sprite.position = Vector2.ZERO
	match state:
		"walk":
			position.x += _dir * WALK * delta
			if position.x <= patrol_min:
				_dir = 1.0
			elif position.x >= patrol_max:
				_dir = -1.0
			sprite.position.y = -absf(sin(_t * 9.0)) * 3.0
			_cool -= delta
			var same_level := absf(player.global_position.y - global_position.y) < 170.0
			var in_range := absf(dx) < SIGHT and absf(dx) > 60.0
			var room := (dx > 0.0 and position.x < patrol_max - 40.0) or (dx < 0.0 and position.x > patrol_min + 40.0)
			if _cool <= 0.0 and same_level and in_range and room:
				state = "tele"
				_t = 0.0
				_dir = signf(dx)
				_set_tex(_tex_charge)
				Game.play_sfx("stomp", 0.1, -10.0, 0.6)
				if level:
					level.spawn_puff(global_position + Vector2(_dir * 70.0, -30.0), 0.7)
		"tele":
			sprite.position.x = sin(_t * 55.0) * 3.0          # pawing / trembling
			sprite.scale = Vector2(0.82 * (1.0 + 0.06 * sin(_t * 12.0)), 0.82)
			if _t >= TELEGRAPH:
				tele_time = _t
				state = "charge"
				_t = 0.0
				charges += 1
				sprite.scale = Vector2(0.82, 0.82)
				Game.play_sfx("stomp", 0.1, -6.0, 0.75)
		"charge":
			position.x += _dir * CHARGE * delta
			sprite.position.y = -absf(sin(_t * 20.0)) * 4.0
			if level and fmod(_t, 0.12) < delta:
				level.spawn_puff(global_position + Vector2(-_dir * 50.0, -6.0), 0.5)
			if (_dir > 0.0 and position.x >= patrol_max) or (_dir < 0.0 and position.x <= patrol_min) or _t > 1.8:
				state = "recover"
				_t = 0.0
				_set_tex(_tex_walk)
				if level:
					level.spawn_puff(global_position + Vector2(_dir * 60.0, -20.0), 0.9)
		"recover":
			sprite.rotation = sin(_t * 10.0) * 0.04
			if _t >= RECOVER:
				sprite.rotation = 0.0
				state = "walk"
				_t = 0.0
				_cool = COOLDOWN
	position.x = clampf(position.x, patrol_min, patrol_max)
	_face()
	if absf(dx) < 170.0:
		for b in area.get_overlapping_bodies():
			_on_body(b)
			if dead:
				return


func _on_body(body: Node) -> void:
	if dead or body != player:
		return
	# one-tick tolerance like the crow: a fast fall can be a little inside the box already
	var from_above: bool = body.velocity.y > 30.0 and body.global_position.y < global_position.y - 62.0
	if from_above or body.powered > 0.0:
		knock_out(body)
	else:
		body.take_hit(global_position.x)


## by = the player (stomp: bounce him) or null (cork blaster)
func knock_out(by: Node = null) -> void:
	if dead:
		return
	dead = true
	Game.play_sfx("stomp", 0.12, 0.0)
	if by != null:
		by.bounce(0.75)
	if level:
		level.on_goose_stomped(global_position + Vector2(0, -50))
	_set_tex(_tex_dizzy)
	sprite.position = Vector2.ZERO
	sprite.scale = Vector2(0.82, 0.82)
	area.set_deferred("monitoring", false)
	var tw := create_tween()
	tw.tween_interval(1.0)
	tw.tween_property(self, "position:x", position.x + 260.0 * (1.0 if _dir < 0.0 else -1.0), 0.9)
	tw.parallel().tween_property(sprite, "modulate:a", 0.0, 0.9)
	tw.tween_callback(queue_free)
