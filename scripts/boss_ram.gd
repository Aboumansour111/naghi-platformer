extends CharacterBody2D
## Level 18 boss: "the old ram of Babak Castle" (قوچ پیر قلعه). A big mountain ram that paces the
## castle courtyard, stops to scrape the ground (0.9 s telegraph: head down, hoof, puff) and then
## charges across the yard until it hits the wall, where it stands dazed for a moment.
## Jump on its head three times: each hit makes it dizzy (no damage then) and a little faster.
## On the third hit it gives up, trots off over the wall and the stone gate to the goal drops.
## Same fair rules as the level-7 big goose (boss_goose.gd); kept as its own script so level 7
## does not change.

signal defeated

## v0.7: level 22 reuses this boss as «گاومیش اروند» (the Arvand water buffalo) with skin "buffalo"
var skin := "ram"
var coat := Color(0.92, 0.86, 0.8)
## v0.11.1: the toasts per skin: [wake, first hit, second hit, gives up]. A skin not listed keeps
## the ram's lines.
const LINES := {
	"ram": ["قوچ پیر قلعه! سه بار بپر رو سرش", "ایشه! شاخش گیج رفت", "دو تا! رو به رشدی؟", "مگه داریم؟! قوچ پیر قهر کرد و رفت بالای کوه"],
	"crab": ["خرچنگ گندهٔ هرمز! سه بار بپر رو لاکش", "ایشه! چنگالش گیج رفت", "دو تا! رو به رشدی؟", "مگه داریم؟! خرچنگ قهر کرد و رفت تو دریا"],
	"camel": ["شتر قهرو! سه بار بپر رو کوهانش", "ایشه! شتره گیج رفت", "دو تا! رو به رشدی؟", "مگه داریم؟! شتر قهر کرد و رفت تو کویر"],
	"buffalo": ["گاومیش اروند! سه بار بپر رو کله‌ش", "ایشه! گاومیشه گیج رفت", "دو تا! گِلی شد، رو به رشدی؟", "مگه داریم؟! گاومیش قهر کرد و رفت تو نیزار"],
	"pot": ["دیگ مسی بداخلاق! سه بار بپر رو درش", "دینگ! درش کج شد", "دو تا! داره قل‌قل می‌کنه، رو به رشدی؟", "مگه داریم؟! دیگ قهر کرد و رفت تو بازار مسگرها"],
	"lion": ["شیر سنگی بداخلاق! سه بار بپر رو یالش", "ایشه! یالش ترک برداشت", "دو تا! داره خاک می‌شه، رو به رشدی؟", "مگه داریم؟! شیر سنگی قهر کرد و رفت لای ستون‌ها"],
	"boar": ["گراز بزرگ جنگل! سه بار بپر رو پشتش", "ایشه! موهاش سیخ شد", "دو تا! داره خسته می‌شه، رو به رشدی؟", "مگه داریم؟! گراز قهر کرد و رفت تو جنگل"],
	"rover": ["ماه‌نورد بداخلاق! سه بار بپر رو کله‌ش", "ایشه! چراغاش گیج رفت", "دو تا! رو به رشدی؟", "مگه داریم؟! ماه‌نورد قهر کرد و رفت پشت سیاره"],
}

const SCALE := 1.45
const WALK := 110.0
const CHARGE := 470.0
const GRAVITY := 2400.0
const HP := 3
const TELEGRAPH := 0.9

var arena_min := 0.0
var arena_max := 0.0
var player: Node2D
var level
var hp := HP
var dead := false
var state := "walk"     # walk | tele | charge | dazed | dizzy
var hits_taken := 0     # read by the smoke test
var charges := 0        # read by the smoke test
var _dir := -1.0
var _t := 0.0
var _next_charge := 1.6
var sprite: Sprite2D
var area: Area2D
var _woke := false
var _tex_walk: Texture2D
var _tex_charge: Texture2D
var _tex_dizzy: Texture2D


func _ready() -> void:
	add_to_group("boss")
	collision_layer = 4
	collision_mask = 1
	_tex_walk = load("res://assets/sprites/%s_walk.png" % skin)
	_tex_charge = load("res://assets/sprites/%s_charge.png" % skin)
	_tex_dizzy = load("res://assets/sprites/%s_dizzy.png" % skin)
	var cs := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(150, 120)
	cs.shape = r
	cs.position = Vector2(0, -60)
	add_child(cs)
	sprite = Sprite2D.new()
	sprite.scale = Vector2(SCALE, SCALE)
	sprite.modulate = coat   # ram: an older, greyer coat than the small rams
	_set_tex(_tex_walk)
	add_child(sprite)
	area = Area2D.new()
	area.collision_layer = 0
	area.collision_mask = 2
	var acs := CollisionShape2D.new()
	var ar := RectangleShape2D.new()
	ar.size = Vector2(170, 150)
	acs.shape = ar
	acs.position = Vector2(0, -80)
	area.add_child(acs)
	add_child(area)


func _line(i: int) -> String:
	return (LINES[skin] if LINES.has(skin) else LINES["ram"])[i]


func _set_tex(t: Texture2D) -> void:
	sprite.texture = t
	sprite.offset = Vector2(0, -t.get_height() / 2.0 + 4.0)


func _physics_process(delta: float) -> void:
	if dead or player == null:
		return
	if not _woke:
		if player.global_position.x > arena_min - 200.0:
			_woke = true
			if level:
				level.hud.show_toast(_line(0), Color(1.0, 0.85, 0.4))
		else:
			return
	_t += delta
	velocity.y = minf(velocity.y + GRAVITY * delta, 1200.0)
	sprite.position = Vector2.ZERO
	match state:
		"walk":
			velocity.x = _dir * (WALK + 30.0 * hits_taken)
			sprite.position.y = -absf(sin(_t * 8.0)) * 4.0
			_next_charge -= delta
			if _next_charge <= 0.0:
				state = "tele"
				_t = 0.0
				_dir = signf(player.global_position.x - global_position.x)
				if _dir == 0.0:
					_dir = -1.0
				_set_tex(_tex_charge)
				Game.play_sfx("stomp", 0.1, -8.0, 0.55)
		"tele":
			velocity.x = 0.0
			sprite.position.x = sin(_t * 50.0) * 4.0
			if level and fmod(_t, 0.25) < delta:
				level.spawn_puff(global_position + Vector2(_dir * 110.0, -40.0), 0.8)
			if _t >= TELEGRAPH:
				state = "charge"
				_t = 0.0
				charges += 1
				Game.play_sfx("stomp", 0.2, -4.0, 0.7)
		"charge":
			velocity.x = _dir * (CHARGE + 40.0 * hits_taken)
			if level and fmod(_t, 0.1) < delta:
				level.spawn_puff(global_position + Vector2(-_dir * 80.0, -8.0), 0.7)
			if _t > 2.2:
				_end_charge(false)
		"dazed":
			velocity.x = 0.0
			sprite.rotation = sin(_t * 14.0) * 0.06
			if _t > 1.1:
				sprite.rotation = 0.0
				_set_tex(_tex_walk)
				state = "walk"
				_next_charge = randf_range(1.3, 2.0)
		"dizzy":
			velocity.x = 0.0
			sprite.rotation = sin(_t * 18.0) * 0.1
			if _t > 1.3:
				sprite.rotation = 0.0
				_set_tex(_tex_walk)
				state = "walk"
				_next_charge = 1.1
	move_and_slide()
	if (global_position.x <= arena_min and _dir < 0.0) or (global_position.x >= arena_max and _dir > 0.0):
		if state == "charge":
			_end_charge(true)
		_dir = -_dir
	global_position.x = clampf(global_position.x, arena_min - 2.0, arena_max + 2.0)
	sprite.flip_h = _dir < 0.0   # the painted ram faces right
	if absf(player.global_position.x - global_position.x) < 280.0:
		for b in area.get_overlapping_bodies():
			_on_body(b)
			if dead:
				return


## A charge ends at the courtyard wall (thud, shake, short daze) or after a while in the open.
func _end_charge(wall: bool) -> void:
	_t = 0.0
	if wall:
		state = "dazed"
		_set_tex(_tex_dizzy)
		Game.play_sfx("stomp", 0.05, -2.0, 0.5)
		if level:
			level.shake(9.0)
			level.spawn_puff(global_position + Vector2(_dir * 90.0, -80.0), 1.4)
	else:
		state = "walk"
		_set_tex(_tex_walk)
		_next_charge = randf_range(1.3, 2.0)


func _on_body(body: Node) -> void:
	if dead or not body.has_method("take_hit"):
		return
	var from_above: bool = body.velocity.y > 50.0 and body.global_position.y < global_position.y - 105.0
	if from_above:
		hit(body)
	elif state != "dizzy" and state != "dazed":
		body.take_hit(global_position.x)


## One stomp on its head. Public so the smoke test can drive the fight directly.
func hit(by: Node = null) -> void:
	if dead or state == "dizzy":
		return
	hits_taken += 1
	hp -= 1
	state = "dizzy"
	_t = 0.0
	_set_tex(_tex_dizzy)
	Game.play_sfx("stomp", 0.05)
	if by != null:
		by.bounce(0.95)
	if level:
		level.shake(12.0)
		level.on_goose_stomped(global_position + Vector2(0, -90))
		if hp > 0:
			level.hud.show_toast(_line(hits_taken), Color(1.0, 0.85, 0.4))
	if hp <= 0:
		_give_up()


func _give_up() -> void:
	dead = true
	collision_layer = 0
	area.set_deferred("monitoring", false)
	if level:
		level.hud.show_toast(_line(3), Color(0.7, 1.0, 0.6))
	defeated.emit()
	var tw := create_tween()
	tw.tween_interval(0.6)
	tw.tween_callback(func(): _set_tex(_tex_walk); sprite.flip_h = false)
	tw.tween_property(self, "position", position + Vector2(500, -700), 1.6).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.parallel().tween_property(sprite, "rotation", -0.4, 1.6)
	tw.tween_callback(queue_free)
