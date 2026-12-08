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


func _ready() -> void:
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
	f.set_animation_speed("default", 5.0)
	f.add_animation("squash")
	f.add_frame("squash", load("res://assets/sprites/goose_squash.png"))
	sprite.sprite_frames = f
	sprite.offset = Vector2(0, -47)
	sprite.position = Vector2(0, 2)
	add_child(sprite)
	sprite.play("default")
	sprite.frame = randi() % 2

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
	ledge_ray.collision_mask = 1
	add_child(ledge_ray)
	_honk_t = randf_range(1.0, 3.0)


func _physics_process(delta: float) -> void:
	if dead:
		return
	# sleep when far from the player to save work
	if player and absf(player.global_position.x - global_position.x) > 1500.0:
		return
	velocity.y = minf(velocity.y + GRAVITY * delta, 1200.0)
	velocity.x = dir * SPEED
	ledge_ray.position = Vector2(dir * 40.0, -10)
	move_and_slide()
	if is_on_wall() or (is_on_floor() and not ledge_ray.is_colliding()):
		dir = -dir
	sprite.flip_h = dir > 0.0
	# little honk-bob
	_honk_t -= delta
	if _honk_t <= 0.0:
		_honk_t = randf_range(2.0, 4.0)
		var tw := create_tween()
		tw.tween_property(sprite, "scale", Vector2(1.08, 0.92), 0.08)
		tw.tween_property(sprite, "scale", Vector2.ONE, 0.15)
	for b in area.get_overlapping_bodies():
		_on_body(b)
		if dead:
			return
	if global_position.y > 1000.0:
		queue_free()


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
