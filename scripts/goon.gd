extends Node2D
## v0.5 world 4 "سوریه": the clumsy henchmen (cartoon, no flags/symbols/text, no blood).
## mode "chase": waits behind you; once you pass x_trigger it RUNS after you (a bit slower than
##   Naghi's run, so stopping is what gets you caught). Stomp or blaster -> dizzy for a while,
##   then it gets up and keeps chasing. Hops over pits (cartoon logic).
## mode "shoot": stands guard, turns to you, AIMS (0.6 s telegraph, aim pose) and fires a slow
##   cork shot at hip height (jump it). Stomp or blaster -> knocked out for good.

const RUN_SPEED := 320.0
const DIZZY_TIME := 3.0
const AIM_TIME := 0.6
const SHOT_SPEED := 330.0
const WAKE_DIST := 1100.0

var level: Node
var player: CharacterBody2D
var mode := "shoot"
var x_trigger := 0.0
var period := 2.6
var dead := false
var dizzy := 0.0
var shots := 0                # read by the smoke test
var chasing := false
var sprite: Sprite2D
var area: Area2D
var _t := 0.0
var _state := "idle"
var _tex_run: Texture2D
var _tex_aim: Texture2D
var _tex_hit: Texture2D
var _stars: Node2D


func _ready() -> void:
	# v0.6 polish: soft contact shadow at the feet (drawn before the sprite)
	var _sh: Polygon2D = load("res://scripts/effects.gd").make_shadow(36.0, 8.0)
	_sh.position = Vector2(0, -2)
	add_child(_sh)
	z_index = 2   # same layer as Naghi so the shadow shows on ice/stone overlays
	add_to_group("goons")
	_tex_run = load("res://assets/sprites/goon_run.png")
	_tex_aim = load("res://assets/sprites/goon_aim.png")
	_tex_hit = load("res://assets/sprites/goon_hit.png")
	sprite = Sprite2D.new()
	sprite.texture = _tex_run if mode == "chase" else _tex_aim
	sprite.position = Vector2(0, -75)
	add_child(sprite)
	area = Area2D.new()
	area.collision_layer = 0
	area.collision_mask = 2
	var cs := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(70, 130)
	cs.shape = r
	cs.position = Vector2(0, -68)
	area.add_child(cs)
	add_child(area)
	area.body_entered.connect(_on_body)
	_t = randf() * period


func _physics_process(delta: float) -> void:
	if dead or player == null:
		return
	var dx := player.global_position.x - global_position.x
	if dizzy > 0.0:
		dizzy -= delta
		sprite.rotation = sin(dizzy * 12.0) * 0.05
		if dizzy <= 0.0:
			sprite.texture = _tex_run
			sprite.rotation = 0.0
			area.set_deferred("monitoring", true)
		return
	if mode == "chase":
		if not chasing:
			if player.global_position.x > x_trigger:
				chasing = true
				if level:
					level.hud.show_toast("وای! دنبالمن! فرار کن!", Color(1.0, 0.6, 0.4))
			return
		if dx < -250.0:   # Naghi fell and respawned behind us: give him a fair head start
			position.x = player.global_position.x - 650.0
			return
		var dir := signf(dx)
		if absf(dx) > 30.0:
			position.x += dir * RUN_SPEED * delta
		sprite.flip_h = dir > 0.0   # art faces left
		sprite.position.y = -75.0 - absf(sin(Time.get_ticks_msec() * 0.018)) * 8.0
	else:
		if absf(dx) > WAKE_DIST:
			return
		sprite.flip_h = dx > 0.0
		_t += delta
		match _state:
			"idle":
				if _t >= period:
					_t = 0.0
					_state = "aim"
					sprite.scale = Vector2(1.08, 0.95)
			"aim":
				if _t >= AIM_TIME:
					_t = 0.0
					_state = "idle"
					sprite.scale = Vector2.ONE
					_fire(signf(dx))
	if absf(dx) < 140.0:
		for b in area.get_overlapping_bodies():
			_on_body(b)
			if dead or dizzy > 0.0:
				return


func _fire(dir: float) -> void:
	shots += 1
	Game.play_sfx("cork_pop", 0.06, -6.0, 0.82)  # v0.5.2: enemy cork = same pop, a little lower
	var s := Area2D.new()
	s.add_to_group("enemy_shots")
	s.collision_layer = 0
	s.collision_mask = 2
	var cs := CollisionShape2D.new()
	var c := CircleShape2D.new()
	c.radius = 12
	cs.shape = c
	s.add_child(cs)
	var dot := Polygon2D.new()
	var pts := PackedVector2Array()
	for k in 10:
		pts.append(Vector2(cos(k * TAU / 10.0), sin(k * TAU / 10.0)) * 11.0)
	dot.polygon = pts
	dot.color = Color(0.85, 0.65, 0.35)
	s.add_child(dot)
	s.position = global_position + Vector2(dir * 60.0, -62.0)
	get_parent().add_child(s)
	var tw := s.create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tw.tween_property(s, "position:x", s.position.x + dir * SHOT_SPEED * 3.0, 3.0)
	tw.tween_callback(s.queue_free)
	s.body_entered.connect(func(b):
		if b == player and player.has_method("take_hit"):
			player.take_hit(s.position.x - dir * 50.0)
			s.queue_free())


func _on_body(body: Node) -> void:
	if dead or dizzy > 0.0 or body != player:
		return
	var from_above: bool = body.velocity.y > 30.0 and body.global_position.y < global_position.y - 95.0
	if from_above or body.powered > 0.0:
		knock_out(body)
	else:
		body.take_hit(global_position.x)


## by = the player (stomp: bounce him) or null (blaster)
func knock_out(by: Node = null) -> void:
	if dead or dizzy > 0.0:
		return
	Game.play_sfx("stomp", 0.12, 0.0)
	if by != null:
		by.bounce(0.7)
	if level:
		level.on_goose_stomped(global_position)
	sprite.texture = _tex_hit
	sprite.scale = Vector2.ONE
	area.set_deferred("monitoring", false)
	if mode == "chase":
		dizzy = DIZZY_TIME
		return
	dead = true
	var tw := create_tween()
	tw.tween_interval(1.2)
	tw.tween_property(sprite, "modulate:a", 0.0, 0.5)
	tw.tween_callback(queue_free)
