extends CharacterBody2D
## Level 7 light, silly boss: "the big goose of the capital". A goose about 2.3x the size of
## the normal ones that paces its arena, stops to honk (fair telegraph) and then charges.
## Jump on its head three times: each hit makes it dizzy for a moment (no damage then) and a
## little faster. On the third hit it gives up, flaps away and the gate to the camper opens.

signal defeated

const SCALE := 2.3
const WALK := 120.0
const CHARGE := 330.0
const GRAVITY := 2400.0
const HP := 3

var arena_min := 0.0
var arena_max := 0.0
var player: Node2D
var level
var hp := HP
var dead := false
var state := "walk"     # walk | honk | charge | dizzy
var hits_taken := 0     # read by the smoke test
var _dir := -1.0
var _t := 0.0
var _next_honk := 2.0
var sprite: AnimatedSprite2D
var area: Area2D
var _woke := false


func _ready() -> void:
	add_to_group("boss")
	collision_layer = 4
	collision_mask = 1
	var cs := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(70 * SCALE, 56 * SCALE)
	cs.shape = r
	cs.position = Vector2(0, -28 * SCALE)
	add_child(cs)
	sprite = AnimatedSprite2D.new()
	var f := SpriteFrames.new()
	f.add_frame("default", load("res://assets/sprites/goose_walk1.png"))
	f.add_frame("default", load("res://assets/sprites/goose_walk2.png"))
	f.set_animation_speed("default", 4.0)
	f.add_animation("hit")
	f.add_frame("hit", load("res://assets/sprites/goose_squash.png"))
	sprite.sprite_frames = f
	sprite.offset = Vector2(0, -47)
	sprite.scale = Vector2(SCALE, SCALE)
	sprite.play("default")
	add_child(sprite)
	area = Area2D.new()
	area.collision_layer = 0
	area.collision_mask = 2
	var acs := CollisionShape2D.new()
	var ar := RectangleShape2D.new()
	ar.size = Vector2(74 * SCALE, 66 * SCALE)
	acs.shape = ar
	acs.position = Vector2(0, -36 * SCALE)
	area.add_child(acs)
	add_child(area)


func _physics_process(delta: float) -> void:
	if dead:
		return
	if player == null:
		return
	if not _woke:
		if player.global_position.x > arena_min - 200.0:
			_woke = true
			if level:
				level.hud.show_toast("اینم از غاز گندهٔ پایتخت! سه بار بپر رو سرش", Color(1.0, 0.85, 0.4))
		else:
			return
	_t += delta
	velocity.y = minf(velocity.y + GRAVITY * delta, 1200.0)
	match state:
		"walk":
			velocity.x = _dir * (WALK + 35.0 * hits_taken)
			_next_honk -= delta
			if _next_honk <= 0.0:
				state = "honk"
				_t = 0.0
				_dir = signf(player.global_position.x - global_position.x)
				if _dir == 0.0:
					_dir = -1.0
		"honk":
			velocity.x = 0.0
			var k := sin(minf(_t / 0.7, 1.0) * PI)
			sprite.scale = Vector2(SCALE * (1.0 + 0.12 * k), SCALE * (1.0 - 0.1 * k))
			if _t >= 0.7:
				sprite.scale = Vector2(SCALE, SCALE)
				state = "charge"
				_t = 0.0
				Game.play_sfx("stomp", 0.3, -8.0)
		"charge":
			velocity.x = _dir * (CHARGE + 40.0 * hits_taken)
			if _t > 1.6:
				state = "walk"
				_next_honk = randf_range(1.6, 2.6)
		"dizzy":
			velocity.x = 0.0
			sprite.rotation = sin(_t * 18.0) * 0.12
			if _t > 1.3:
				sprite.rotation = 0.0
				sprite.play("default")
				state = "walk"
				_next_honk = 1.2
	move_and_slide()
	if (global_position.x <= arena_min and _dir < 0.0) or (global_position.x >= arena_max and _dir > 0.0):
		_dir = -_dir
		if state == "charge":
			state = "walk"
			_next_honk = randf_range(1.4, 2.2)
	global_position.x = clampf(global_position.x, arena_min - 2.0, arena_max + 2.0)
	sprite.flip_h = _dir > 0.0
	if absf(player.global_position.x - global_position.x) < 260.0:
		for b in area.get_overlapping_bodies():
			_on_body(b)
			if dead:
				return


func _on_body(body: Node) -> void:
	if dead or not body.has_method("take_hit"):
		return
	var from_above: bool = body.velocity.y > 50.0 and body.global_position.y < global_position.y - 40.0 * SCALE
	if from_above:
		hit(body)
	elif state != "dizzy":
		body.take_hit(global_position.x)


## One stomp on its head. Public so the smoke test can drive the fight directly.
func hit(by: Node = null) -> void:
	if dead or state == "dizzy":
		return
	hits_taken += 1
	hp -= 1
	state = "dizzy"
	_t = 0.0
	sprite.play("hit")
	Game.play_sfx("stomp", 0.05)
	if by != null:
		by.bounce(0.95)
	if level:
		level.shake(12.0)
		level.on_goose_stomped(global_position + Vector2(0, -60))
		var lines := ["ایشه! حالا شد یکی", "دو تا! رو به رشدی؟", ""]
		if hp > 0:
			level.hud.show_toast(lines[hits_taken - 1], Color(1.0, 0.85, 0.4))
	if hp <= 0:
		_give_up()


func _give_up() -> void:
	dead = true
	collision_layer = 0
	area.set_deferred("monitoring", false)
	if level:
		level.hud.show_toast("مگه داریم؟! غاز گنده قهر کرد و رفت", Color(0.7, 1.0, 0.6))
	defeated.emit()
	var tw := create_tween()
	tw.tween_interval(0.6)
	tw.tween_callback(func(): sprite.play("default"); sprite.flip_h = true)
	tw.tween_property(self, "position", position + Vector2(500, -700), 1.6).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.parallel().tween_property(sprite, "rotation", -0.5, 1.6)
	tw.tween_callback(queue_free)
