extends CharacterBody2D
## Angry village goose: patrols, turns at walls and ledges. Stomp it from above.

const SPEED := 95.0
const GRAVITY := 2400.0

var dir := -1.0
var dead := false
var player: Node2D
var level
var sprite: AnimatedSprite2D
var area: Area2D
var ledge_ray: RayCast2D
var _honk_t := 0.0
var _honk_k := 0.0  # 1 -> 0 after a honk: drives a procedural squash (no per-honk tween)
var _walk_phase := 0.0
var _awake := false
## Geese wake well before they can be on screen (screen is 1280 px wide, wider on long phones,
## camera looks ahead) and sleep again only further out (hysteresis), so a goose is always
## already walking when it scrolls into view.
const WAKE_DIST := 2000.0
const SLEEP_DIST := 2300.0
## Edge jitter fix (v0.1.3): after a turn the goose may not turn again for TURN_COOLDOWN s,
## the ledge ray probes RAY_AHEAD px in front of the feet, a turn nudges the body TURN_NUDGE px
## back, and each goose patrols only inside [patrol_min, patrol_max] (set by the level from its
## ground segment / table) so it normally never reaches a pit edge at all.
const TURN_COOLDOWN := 0.25
const MIN_TURN_GAP := 1.05  # in a narrow pen the goose pauses instead of turning twice in 1 s
var _waiting := false
const RAY_AHEAD := 46.0
const TURN_NUDGE := 4.0
var patrol_min := -INF
var patrol_max := INF
var _turn_cd := 0.0
var turn_log: Array[float] = []  # times (s since ready) of each turn, read by the smoke test
var _age := 0.0


func _ready() -> void:
	# v0.6 polish: soft contact shadow at the feet (drawn before the sprite)
	var _sh: Polygon2D = load("res://scripts/effects.gd").make_shadow(34.0, 8.0)
	_sh.position = Vector2(0, -2)
	add_child(_sh)
	z_index = 2   # same layer as Naghi so the shadow shows on ice/stone overlays
	add_to_group("geese")
	collision_layer = 4
	collision_mask = 1
	var cs := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(70, 60)
	cs.shape = r
	cs.position = Vector2(0, -30)
	add_child(cs)

	sprite = AnimatedSprite2D.new()
	var f := SpriteFrames.new()
	f.add_frame("default", load("res://assets/sprites/goose_walk1.png"))
	f.add_frame("default", load("res://assets/sprites/goose_walk2.png"))
	f.set_animation_speed("default", 5.0)  # matches the 2.5 Hz waddle in _process
	f.add_animation("squash")
	f.add_frame("squash", load("res://assets/sprites/goose_squash.png"))
	sprite.sprite_frames = f
	sprite.offset = Vector2(0, -47)
	sprite.position = Vector2(0, 2)
	add_child(sprite)
	sprite.play("default")
	sprite.frame = randi() % 2
	# hop/sway/squash are computed on physics ticks too, so the sprite simply inherits the body's
	# physics interpolation (nothing fights it between ticks)
	sprite.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_INHERIT
	_walk_phase = randf() * TAU

	area = Area2D.new()
	area.collision_layer = 0
	area.collision_mask = 2
	var acs := CollisionShape2D.new()
	var ar := RectangleShape2D.new()
	ar.size = Vector2(74, 70)
	acs.shape = ar
	acs.position = Vector2(0, -38)
	area.add_child(acs)
	add_child(area)
	area.body_entered.connect(_on_body)

	ledge_ray = RayCast2D.new()
	ledge_ray.target_position = Vector2(0, 40)
	ledge_ray.position = Vector2(-RAY_AHEAD, -10)
	ledge_ray.collision_mask = 1
	add_child(ledge_ray)
	_honk_t = randf_range(1.0, 3.0)


func _physics_process(delta: float) -> void:
	if dead:
		return
	var dx: float = 0.0
	if player:
		dx = absf(player.global_position.x - global_position.x)
	if _awake and dx > SLEEP_DIST:
		_awake = false
	elif not _awake and dx <= WAKE_DIST:
		_awake = true
		reset_physics_interpolation()
	if not _awake:
		return
	_age += delta
	_turn_cd = maxf(0.0, _turn_cd - delta)
	velocity.y = minf(velocity.y + GRAVITY * delta, 1200.0)
	velocity.x = 0.0 if _waiting else dir * SPEED
	ledge_ray.position.x = dir * RAY_AHEAD
	move_and_slide()
	ledge_ray.force_raycast_update()
	if _turn_cd <= 0.0:
		var at_bound := (dir < 0.0 and global_position.x <= patrol_min) or (dir > 0.0 and global_position.x >= patrol_max)
		var at_ledge := is_on_floor() and not ledge_ray.is_colliding()
		var into_wall := is_on_wall() and get_wall_normal().x * dir < 0.0  # only a wall we walk into
		if _waiting and _age - turn_log[-1] >= MIN_TURN_GAP:
			_waiting = false
			_turn()
		elif at_bound or at_ledge or into_wall:
			if turn_log.size() > 0 and _age - turn_log[-1] < MIN_TURN_GAP:
				_waiting = true  # stand (and honk) until the last turn is >1 s ago
			else:
				_waiting = false
				_turn()
	sprite.flip_h = dir > 0.0
	# procedural waddle (hop, sway, soft squash) + timer-driven honk squash, all on the physics tick
	_walk_phase = fmod(_walk_phase + delta * TAU * 2.5, TAU * 2.0)
	var s := sin(_walk_phase)
	_honk_t -= delta
	if _honk_t <= 0.0:
		_honk_t = randf_range(2.0, 4.0)
		_honk_k = 1.0
	_honk_k = maxf(0.0, _honk_k - delta / 0.23)
	var hk := sin(_honk_k * PI) * 0.08
	sprite.position.y = 2.0 - absf(s) * 4.0
	sprite.rotation = s * 0.05
	sprite.skew = cos(_walk_phase) * 0.04
	sprite.scale = Vector2(1.0 + hk, 1.0 - hk)
	# body_entered only fires once; re-check overlaps only when the player is close
	if dx < 140.0:
		for b in area.get_overlapping_bodies():
			_on_body(b)
			if dead:
				return
	if global_position.y > 1000.0:
		queue_free()


func _turn() -> void:
	dir = -dir
	_turn_cd = TURN_COOLDOWN
	# step back from the edge/wall so the next tick's probes start from safe ground
	global_position.x += dir * TURN_NUDGE
	ledge_ray.position.x = dir * RAY_AHEAD
	turn_log.append(_age)
	if turn_log.size() > 16:
		turn_log.remove_at(0)


## Most turns inside any 1 s window (smoke test: must be <= 1).
func max_turns_per_second() -> int:
	var best := 0
	for i in turn_log.size():
		var n := 0
		for j in range(i, turn_log.size()):
			if turn_log[j] - turn_log[i] < 1.0:
				n += 1
		best = maxi(best, n)
	return best


func is_awake() -> bool:
	return _awake


func _on_body(body: Node) -> void:
	if dead or not body.has_method("take_hit"):
		return
	var falling_onto: bool = body.velocity.y > 50.0 and body.global_position.y < global_position.y - 30.0
	if falling_onto or body.powered > 0.0:
		squash(body)
	else:
		body.take_hit(global_position.x)


func squash(by: Node) -> void:
	dead = true
	sprite.play("squash")
	sprite.position = Vector2(0, 2)
	sprite.rotation = 0.0
	sprite.skew = 0.0
	sprite.scale = Vector2(1.3, 0.7)
	var tw := create_tween()
	tw.tween_property(sprite, "scale", Vector2.ONE, 0.2).set_trans(Tween.TRANS_BACK)
	tw.tween_interval(0.6)
	tw.tween_property(sprite, "modulate:a", 0.0, 0.3)
	tw.tween_callback(queue_free)
	collision_layer = 0
	area.set_deferred("monitoring", false)
	Game.play_sfx("stomp", 0.08)
	if level:
		level.on_goose_stomped(global_position)
	if by.powered <= 0.0 or by.velocity.y > 0.0:
		by.bounce(0.62)
