extends Node2D
## Hooded crow (level 4+): glides along a sine wave around its home point and, when Naghi
## walks underneath, telegraphs (a short hover + caw squash) and dives at where he WAS, then
## climbs back. Jump on its head to knock it out (counts like a goose stomp: combo, bounce).
## Not a physics body: it flies through everything; only an Area2D touches the hero.

const SPEED := 70.0          # px/s of the horizontal patrol glide
const WAKE_DIST := 1900.0
const DIVE_RANGE := 260.0    # horizontal distance at which it decides to dive
const DIVE_WARN := 0.55      # hover before the dive (fair telegraph)
const DIVE_SPEED := 560.0
const CLIMB_SPEED := 260.0
const DIVE_COOLDOWN := 2.4

var home := Vector2.ZERO
var span := 220.0            # patrol half-width around home.x
var amp := 34.0              # sine amplitude
var dives := true
var player: Node2D
var level
var dead := false
var state := "glide"         # glide | warn | dive | climb
var dive_count := 0          # read by the smoke test
var _t := 0.0
var _dir := -1.0
var _cd := 1.0
var _target := Vector2.ZERO
var _awake := false
var sprite: AnimatedSprite2D
var area: Area2D


func _ready() -> void:
	add_to_group("crows")
	z_index = 2   # draw over the travertine slides and other z=1 terrain (owner bug: the gull vanished into the slope)
	home = position
	_t = randf() * TAU
	sprite = AnimatedSprite2D.new()
	var f := SpriteFrames.new()
	f.add_frame("default", load("res://assets/sprites/crow_fly1.png"))
	f.add_frame("default", load("res://assets/sprites/crow_fly2.png"))
	f.set_animation_speed("default", 7.0)
	f.add_animation("hit")
	f.add_frame("hit", load("res://assets/sprites/crow_hit.png"))
	sprite.sprite_frames = f
	sprite.play("default")
	add_child(sprite)
	# shadow on the ground: tells the player where the crow is when it is high up
	var sh := Sprite2D.new()
	sh.name = "Shadow"
	sh.texture = preload("res://scripts/effects.gd").glow_texture(Color(0, 0, 0))
	sh.scale = Vector2(1.6, 0.35)
	sh.modulate.a = 0.35
	sh.top_level = true
	add_child(sh)
	area = Area2D.new()
	area.collision_layer = 0
	area.collision_mask = 2
	var cs := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(66, 46)
	cs.shape = r
	area.add_child(cs)
	add_child(area)
	area.body_entered.connect(_on_body)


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
	match state:
		"glide":
			position.x += _dir * SPEED * delta
			if position.x < home.x - span:
				_dir = 1.0
			elif position.x > home.x + span:
				_dir = -1.0
			var ty := home.y + sin(_t * 2.2) * amp
			position.y = lerpf(position.y, ty, minf(1.0, delta * 4.0))
			sprite.flip_h = _dir > 0.0
			if dives and _cd <= 0.0 and absf(dx) < DIVE_RANGE and player.global_position.y > global_position.y + 60.0:
				state = "warn"
				_t = 0.0
				_target = player.global_position + Vector2(0, -40)
				sprite.flip_h = dx > 0.0
		"warn":
			# hover and puff up: the player sees it coming
			var k := sin(minf(_t / DIVE_WARN, 1.0) * PI)
			sprite.scale = Vector2(1.0 + 0.15 * k, 1.0 - 0.1 * k)
			position.y -= 30.0 * delta
			if _t >= DIVE_WARN:
				sprite.scale = Vector2.ONE
				state = "dive"
				dive_count += 1
		"dive":
			var to := _target - global_position
			if to.length() < 16.0 or global_position.y > (level.GY - 50.0 if level else 560.0):
				state = "climb"
			else:
				global_position += to.normalized() * DIVE_SPEED * delta
			sprite.rotation = -0.35 if to.x < 0.0 else 0.35
		"climb":
			sprite.rotation = 0.0
			var back := Vector2(clampf(position.x, home.x - span, home.x + span), home.y) - position
			if back.length() < 12.0:
				state = "glide"
				_cd = DIVE_COOLDOWN
			else:
				position += back.normalized() * CLIMB_SPEED * delta
	if absf(dx) < 160.0:
		for b in area.get_overlapping_bodies():
			_on_body(b)
			if dead:
				return


func _on_body(body: Node) -> void:
	if dead or not body.has_method("take_hit"):
		return
	var from_above: bool = body.velocity.y > 30.0 and body.global_position.y < global_position.y + 14.0  # area lags a tick at fall speed
	if from_above or body.powered > 0.0:
		knock_out(body)
	else:
		body.take_hit(global_position.x)


func knock_out(by: Node = null) -> void:
	if dead:
		return
	dead = true
	state = "dead"
	sprite.play("hit")
	sprite.rotation = 0.0
	area.set_deferred("monitoring", false)
	Game.play_sfx("stomp", 0.12, 0.0)
	if level:
		level.on_goose_stomped(global_position)
	if by != null and (by.powered <= 0.0 or by.velocity.y > 0.0):
		by.bounce(0.7)
	get_node("Shadow").visible = false
	var tw := create_tween()
	tw.tween_property(self, "position:y", position.y - 40.0, 0.2).set_ease(Tween.EASE_OUT)
	tw.tween_property(self, "position:y", position.y + 700.0, 1.0).set_ease(Tween.EASE_IN)
	tw.parallel().tween_property(self, "rotation", 2.5, 1.0)
	tw.tween_callback(queue_free)
