extends "res://scripts/crow.gd"
## v0.4 Istanbul seagull (third enemy type). Unlike the crow (which dives DOWN at you), the gull
## STRAFES: it hovers high, squawks and puffs up (telegraph), then sweeps flat across the road at
## head height toward where you are, flies on past you and climbs back home. Jump over it, or land
## on it (stomp, combo, bounce) - knock_out() and the touch rule are the crow's.

const STRAFE_RANGE := 620.0   # horizontal distance at which it starts a strafe
const STRAFE_SPEED := 600.0
const STRAFE_WARN := 0.7
const STRAFE_LEN := 1100.0    # how far the sweep carries it
const STRAFE_COOLDOWN := 2.6
var strafe_count := 0         # read by the smoke test
var _sweep_dir := -1.0
var _sweep_from := 0.0


func _ready() -> void:
	super._ready()
	remove_from_group("crows")
	add_to_group("gulls")
	var f := SpriteFrames.new()
	f.add_frame("default", load("res://assets/sprites/gull_fly1.png"))
	f.add_frame("default", load("res://assets/sprites/gull_fly2.png"))
	f.set_animation_speed("default", 8.0)
	f.add_animation("hit")
	f.add_frame("hit", load("res://assets/sprites/gull_hit.png"))
	sprite.sprite_frames = f
	sprite.play("default")


func _physics_process(delta: float) -> void:
	if dead:
		return
	var sh: Sprite2D = get_node("Shadow")
	if level:
		sh.global_position = Vector2(global_position.x, level.GY + 4)
	if player == null:
		return
	var dx := player.global_position.x - global_position.x
	if not _awake:
		if absf(dx) < WAKE_DIST:
			_awake = true
		else:
			return
	_t += delta
	_cd = maxf(0.0, _cd - delta)
	var lane: float = (level.GY if level else 600.0) - 95.0   # head height of a standing Naghi
	match state:
		"glide":
			position.x += _dir * SPEED * delta
			if position.x < home.x - span:
				_dir = 1.0
			elif position.x > home.x + span:
				_dir = -1.0
			position.y = lerpf(position.y, home.y + sin(_t * 2.6) * amp, minf(1.0, delta * 4.0))
			sprite.flip_h = _dir > 0.0
			if dives and _cd <= 0.0 and absf(dx) < STRAFE_RANGE and absf(dx) > 120.0:
				state = "warn"
				_t = 0.0
				_sweep_dir = signf(dx)
				sprite.flip_h = _sweep_dir > 0.0
		"warn":
			var k := sin(minf(_t / STRAFE_WARN, 1.0) * PI)
			sprite.scale = Vector2(1.0 + 0.18 * k, 1.0 - 0.12 * k)
			position.y = lerpf(position.y, lane - 40.0, minf(1.0, delta * 3.0))
			if _t >= STRAFE_WARN:
				sprite.scale = Vector2.ONE
				state = "dive"
				strafe_count += 1
				dive_count += 1
				_sweep_from = position.x
				Game.play_sfx("jump", 0.1, -8.0, 1.6)
		"dive":   # the flat sweep
			position.x += _sweep_dir * STRAFE_SPEED * delta
			position.y = lerpf(position.y, lane, minf(1.0, delta * 10.0))
			sprite.rotation = 0.0
			if absf(position.x - _sweep_from) > STRAFE_LEN:
				state = "climb"
		"climb":
			var back := Vector2(clampf(position.x, home.x - span, home.x + span), home.y) - position
			if back.length() < 12.0:
				state = "glide"
				_cd = STRAFE_COOLDOWN
			else:
				position += back.normalized() * CLIMB_SPEED * 1.3 * delta
				sprite.flip_h = back.x > 0.0
	if absf(dx) < 160.0:
		for b in area.get_overlapping_bodies():
			_on_body(b)
			if dead:
				return
