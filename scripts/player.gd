extends CharacterBody2D
## Naghi, the hero. Platformer controller with coyote time, jump buffering,
## variable jump height, squash & stretch, dust and a tea power-up.

signal hurt(hearts_left: int)
signal died
signal stomped

const Effects = preload("res://scripts/effects.gd")
const Outfits = preload("res://scripts/outfits.gd")

const RUN_SPEED := 390.0
const ACCEL_GROUND := 2800.0
const ACCEL_AIR := 1800.0
const FRICTION := 3200.0
const GRAVITY_UP := 2550.0
const GRAVITY_DOWN := 3600.0
const JUMP_VELOCITY := -1150.0
const JUMP_CUT := 0.45
const MAX_FALL := 1500.0
const COYOTE_TIME := 0.1
const JUMP_BUFFER := 0.13
const POWER_TIME := 8.0
# v0.7 world 6 moves (enabled per level by level.gd DASH / WALL_JUMP; older levels unchanged)
const DASH_SPEED := 1000.0    # 0.18 s -> ~180 px, gravity paused
const DASH_TIME := 0.18
const DASH_COOLDOWN := 0.3
const WALL_SLIDE_MAX := 170.0 # fall speed while pressing into a wall
const WALL_JUMP_VX := 440.0
const WALL_JUMP_VY := -1080.0
const WALL_LOCK := 0.16       # input toward the old wall ignored right after a kick

var hearts := 3
var controls_enabled := true
var powered := 0.0
var invuln := 0.0
var spawn_point := Vector2.ZERO
## v0.7 level 21: riding the donkey - it runs right on its own; only jump and dash are yours
var auto_run := false
var mount: AnimatedSprite2D
const MOUNT_POS := Vector2(0, -52)      # donkey centre: hooves on the floor
const RIDE_POS := Vector2(6.5, -28.3)   # rider sprite (in the 0.92 visual space): seat on the saddle
const DONKEY_STRIDE := 210.0            # px per 4-frame gallop cycle
var _gallop_phase := 0.0
## v0.12 level 41: the MOTORBIKE (set_mount(true, "bike")). Right = throttle up to BIKE_FAST, no input =
## it rolls on at BIKE_CRUISE, left / down = brake to a stop; it never rides backwards. Jump as usual;
## the level's ramps (level.ramp_boost) launch a fast bike much higher (BIKE_RAMP_VY).
var bike := false
const BIKE_FAST := 620.0
const BIKE_CRUISE := 280.0
const BIKE_ACCEL := 900.0     # throttle: 0 -> 620 in ~0.7 s
const BIKE_BRAKE := 1500.0
const BIKE_REVERSE := 260.0  # v0.13: left in a secret room backs the bike up (only there)
const BIKE_RAMP_MIN := 480.0  # slower than this a ramp just rolls you off its end
const BIKE_RAMP_VY := -1400.0 # ~384 px up (a jump is ~259)
const BIKE_POS := Vector2(0, -49)
const BIKE_RIDE_POS := Vector2(-6.0, -26.0)
var ramp_launches := 0        # read by the smoke test
var last_hurt := ""  # "hit" or "pit", read by the level for the right catchphrase
var speed_mul := 1.0  # set by the level (mud)
var wind := 0.0       # v0.3: horizontal push (px/s) set by the level (mountain gusts)
var grip := 1.0       # v0.3: ground grip, < 1 on oil slicks (slides)
var can_dash := false
## v0.9 world 7 (Hormozgan): set by the level while Naghi is inside a SEA zone
var swimming := false
## v0.11 space toys (set by the level each tick): pull = an asteroid's extra acceleration (px/s^2);
## lift_y < INF = inside an anti-gravity beam that floats Naghi up to lift_y and holds him there
var pull := Vector2.ZERO
var lift_y := INF
const LIFT_RISE := 330.0
const LIFT_ACCEL := 4200.0
var grav_mul := 1.0           # v0.9 world 8 (space): the level's GRAVITY_MUL (moon 0.4, Mars 0.6)
var jump_mul := 1.0           # sqrt(JUMP_HEIGHT_MUL * grav_mul): higher, much floatier jumps
var pit_y := 900.0            # falling below this = a pit (sea levels move it under the sea bed)
var swim_surface := 150.0     # water surface y (the level's SEA_SURFACE; v0.11: moves with a tide)
var deep_cam := false         # v0.11 tides: walking a sandbar down in a low-tide bay, the camera follows
var strokes := 0              # read by the smoke test
var _stroke_cd := 0.0
const SWIM_SPEED := 270.0
const SWIM_ACCEL := 1500.0
const SWIM_SINK := 640.0      # gravity under water
const SWIM_MAX_SINK := 300.0
const SWIM_STROKE := -560.0   # one tap = one breast stroke up
const SWIM_LEAP := -1150.0    # a stroke with the head at the surface leaps out (onto a quay)
const SWIM_STROKE_CD := 0.16
var can_wall_jump := false
## v0.13 world 12 (Golestan): a vine / rope Naghi grabs in the air (level ROPES). While he hangs he
## swings as a pendulum around the rope's branch; holding a direction pumps the swing; jump lets go
## with the swing's momentum (plus a small hop) and keeps that speed for a moment (FLING_TIME).
var rope: Dictionary = {}     # the level's rope dict while hanging, else {}
var rope_r := 0.0             # pivot -> hands distance while hanging
var rope_th := 0.0            # angle from straight down (+ = to the right of the pivot)
var rope_w := 0.0             # angular speed (rad/s, + = swinging right)
var rope_grabs := 0           # read by the smoke test
var _rope_cd := 0.0
var _rope_last: Dictionary = {}   # the rope just let go of (its cooldown only blocks that one)
var _fling_t := 0.0
const ROPE_HAND := 74.0
const GRIP_FLOOR_Y := 600.0 - 74.0 - 40.0   # hanging feet stay 40 px over the ground line       # hands this far above the feet (global_position)
const ROPE_G := 3000.0
const ROPE_PUMP := 2.2        # rad/s^2 while holding a direction
const ROPE_MIN_W := 1.9       # a grab always swings at least this fast the way you face
const ROPE_LET_GO_VY := -430.0
const FLING_TIME := 0.55
var dash_t := 0.0             # > 0 while dashing
var dashes := 0               # read by the smoke test
var wall_jumps := 0           # read by the smoke test
var wall_dir := 0.0           # side of a wall touched in the air (-1 left, 1 right, 0 none)
var _dash_dir := 1.0
var _dash_cd := 0.0
var _air_dash_ready := true
var _wall_lock := 0.0
var _ghost_t := 0.0
var level  # reference to level.gd (for camera shake / effects)

var _coyote := 0.0
var _buffer := 0.0
var _was_on_floor := true
var _hurt_lock := 0.0
var _victory := false
var _dead := false
var _run_dust_t := 0.0
# v0.1.3 smoothness: everything purely visual (squash, run cycle, idle breath, camera) is
# computed per RENDER frame in _process from the body's interpolated transform; the body itself
# moves only in _physics_process. Visual nodes have physics interpolation OFF so the two never fight.
var _sq := Vector2.ONE        # squash/stretch start, relaxed per frame (ease-out-back)
var _sq_t := 1.0              # 0 -> 1 progress of the current squash
var _run_phase := 0.0         # advanced by distance run, drives run frames + procedural bob
var _cam_pos := Vector2.ZERO
var _cam_look := 140.0
var _cam_ready := false
const CAM_ZOOM := 0.9
var _phys_prev := Vector2.ZERO  # body position at the previous / current physics tick: the camera
var _phys_cur := Vector2.ZERO   # follows their lerp by Engine.get_physics_interpolation_fraction()
const CAM_SMOOTH := 7.0       # same feel as the old position_smoothing_speed
const RUN_STRIDE := 172.0     # px per full 8-frame run cycle (v0.5.2: measured planted-foot travel ~22 px/frame x 8 x 0.92 scale, so feet do not slide)

var visual: Node2D
var visual_scale_node: Node2D
var sprite: AnimatedSprite2D
var camera: Camera2D
var dust: CPUParticles2D
var shadow: Polygon2D
var glow: Sprite2D
var _hit_flash_ms := 0


## v0.1.3c anti-snag: (1) head bumps a ceiling corner while jumping -> slide around it,
## (2) running into a small ledge (<= 22 px) on the ground -> step up onto it,
## (3) pressed into a wall in the air while falling slowly -> keep sliding down (no "sticking").
func _unstick(pre_vel: Vector2, dir: float) -> void:
	if pre_vel.y < -80.0 and is_on_ceiling():
		for dx in [8.0, -8.0, 16.0, -16.0, 24.0, -24.0]:
			var t := global_transform.translated(Vector2(dx, 0))
			if not test_move(global_transform, Vector2(dx, 0)) and not test_move(t, Vector2(0, -12)):
				global_position.x += dx
				velocity.y = pre_vel.y
				return
	if dir != 0.0 and is_on_wall() and is_on_floor():
		var up := Vector2(0, -22)
		var fwd := Vector2(dir * 6.0, 0)
		if not test_move(global_transform, up) and not test_move(global_transform.translated(up), fwd):
			global_position += up + fwd
			velocity.x = pre_vel.x
			return
	if is_on_wall() and not is_on_floor() and velocity.y >= 0.0 and velocity.y < 60.0:
		velocity.y = 60.0


func _ready() -> void:
	collision_layer = 2
	collision_mask = 1
	floor_snap_length = 12.0
	var shape := CollisionShape2D.new()
	var cap := CapsuleShape2D.new()
	cap.radius = 22
	cap.height = 118   # hitbox kept (forgiving); only the drawing grew 15%
	shape.shape = cap
	shape.position = Vector2(0, -59)
	add_child(shape)

	glow = Sprite2D.new()
	glow.texture = Effects.glow_texture(Color(1.0, 0.85, 0.3))
	glow.scale = Vector2(2.6, 3.0)
	glow.position = Vector2(0, -70)
	glow.visible = false
	add_child(glow)

	visual = Node2D.new()
	visual.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(visual)
	visual_scale_node = Node2D.new()
	visual_scale_node.scale = Vector2(0.92, 0.92)  # v0.1.3c: Naghi 15% bigger (was 0.8)
	visual.add_child(visual_scale_node)
	sprite = AnimatedSprite2D.new()
	sprite.sprite_frames = _build_frames()
	sprite.offset = Vector2(0, -100)
	sprite.position = Vector2(0, 4)
	visual_scale_node.add_child(sprite)
	sprite.play("idle")
	sprite.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	Outfits.dress(sprite, outfit_id())   # v0.13: recolour + hat

	dust = Effects.make_dust()
	add_child(dust)

	# v0.6 polish: soft contact shadow on the floor below Naghi (shrinks/fades with height)
	# drawn at z 2 with Naghi (above ice/oil/mud/stone-wall overlays at z 1-2 that were added earlier)
	z_index = 2
	shadow = Effects.make_shadow(46.0, 11.0)
	shadow.top_level = true
	add_child(shadow)
	move_child(shadow, 0)

	# The camera is top-level and follows the body's INTERPOLATED position once per render frame
	# with its own frame-rate-independent smoothing. Godot's built-in smoothing is off, so there is
	# exactly one follower (no manual follow + smoothing fighting, no physics/idle beat on 90/120 Hz).
	camera = Camera2D.new()
	camera.top_level = true
	camera.position_smoothing_enabled = false
	camera.process_callback = Camera2D.CAMERA2D_PROCESS_IDLE
	camera.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	# v0.1.3b: ground sits at ~72% of the screen (was on the bottom edge), pits show their depth
	camera.zoom = Vector2(CAM_ZOOM, CAM_ZOOM)
	camera.limit_top = 0
	camera.limit_bottom = 820
	camera.limit_left = 0
	add_child(camera)
	camera.make_current()


func _build_frames() -> SpriteFrames:
	var f := SpriteFrames.new()
	f.remove_animation("default")
	var anims := {
		"idle": [["idle"], 1.0, true],
		"run": [["run1", "run2", "run3", "run4", "run5", "run6", "run7", "run8"], 14.0, true],  # v0.5.2: 8 poses (contact, down, passing, up) x2
		"jump": [["jump"], 1.0, false],
		"fall": [["fall"], 1.0, false],
		"hurt": [["hurt"], 1.0, false],
		"victory": [["victory"], 1.0, false],
		"ride": [["ride"], 1.0, false],   # v0.7.1: seated astride the donkey, knee bent
	}
	for a in anims:
		f.add_animation(a)
		f.set_animation_speed(a, anims[a][1])
		f.set_animation_loop(a, anims[a][2])
		for frame in anims[a][0]:
			f.add_frame(a, load("res://assets/sprites/hero_%s%s.png" % [skin_prefix(), frame]))
	return f


## v0.7: world 6 dresses Naghi in a dark suit + yellow tie (level.HERO_SKIN = "suit"); same poses.
func skin_prefix() -> String:
	if level and str(level.HERO_SKIN) != "":
		return str(level.HERO_SKIN) + "_"
	return Outfits.prefix_of(outfit_id())


## v0.13 wardrobe: the outfit worn in this level (the chosen one, else the world's own).
func outfit_id() -> String:
	if level and str(level.HERO_SKIN) != "":
		return str(level.HERO_SKIN)
	return Outfits.resolve(level)


func _physics_process(delta: float) -> void:
	if _dead:
		return
	var on_floor := is_on_floor()
	var dir := 0.0
	if controls_enabled and _hurt_lock <= 0.0:
		dir = Input.get_axis("move_left", "move_right")
		if auto_run:
			dir = 1.0

	# timers
	invuln = maxf(invuln - delta, 0.0)
	_hurt_lock = maxf(_hurt_lock - delta, 0.0)
	if powered > 0.0:
		powered -= delta
		if powered <= 0.0:
			_end_power()
	_coyote = COYOTE_TIME if on_floor else _coyote - delta
	_buffer -= delta
	if controls_enabled and Input.is_action_just_pressed("jump"):
		_buffer = JUMP_BUFFER
	_dash_cd = maxf(_dash_cd - delta, 0.0)
	_wall_lock = maxf(_wall_lock - delta, 0.0)
	if on_floor:
		_air_dash_ready = true
	wall_dir = 0.0
	if can_wall_jump and not on_floor:
		for side in [1.0, -1.0]:
			if test_move(global_transform, Vector2(side * 3.0, 0)):
				wall_dir = side
				_air_dash_ready = true   # touching a wall refreshes the air dash
				break
	if _wall_lock > 0.0:
		dir = 0.0
	if can_dash and controls_enabled and _hurt_lock <= 0.0 and dash_t <= 0.0 and _dash_cd <= 0.0 \
			and Input.is_action_just_pressed("dash") and (on_floor or _air_dash_ready):
		_start_dash(dir, on_floor)
	if dash_t > 0.0:
		_dash_tick(delta)
		return
	if swimming:
		_swim_tick(delta, dir)
		return
	_rope_cd = maxf(_rope_cd - delta, 0.0)
	_fling_t = maxf(_fling_t - delta, 0.0)
	if not rope.is_empty():
		_rope_tick(delta, dir)
		return
	if not on_floor and level and "_ropes" in level and not level._ropes.is_empty():
		var rg: Dictionary = level.rope_near(global_position + Vector2(0, -ROPE_HAND))
		if not rg.is_empty() and (_rope_cd <= 0.0 or rg != _rope_last):
			_grab_rope(rg, dir)
			return

	# horizontal
	var speed := RUN_SPEED * (1.3 if powered > 0.0 else 1.0) * speed_mul
	var g_mul := grip if on_floor else 1.0
	if bike:
		var want_v := BIKE_CRUISE
		# v0.13 fix: in a secret room the bike does not roll on by itself and left reverses, so it
		# can never get stuck behind the exit well (it used to roll past it to the end wall)
		var in_room: bool = level != null and "in_room" in level and int(level.in_room) >= 0
		if in_room:
			want_v = 0.0
		if dir > 0.0:
			want_v = BIKE_FAST * speed_mul
		elif dir < 0.0 and in_room:
			want_v = -BIKE_REVERSE
		elif dir < 0.0 or (controls_enabled and Input.is_action_pressed("move_down")):
			want_v = 0.0
		if _hurt_lock > 0.0 or not controls_enabled:
			want_v = 0.0 if not controls_enabled else BIKE_CRUISE * 0.5
		velocity.x = move_toward(velocity.x, want_v + wind, (BIKE_ACCEL if absf(want_v) > absf(velocity.x) else BIKE_BRAKE) * delta)
		sprite.flip_h = false
	elif _fling_t > 0.0 and not on_floor and (dir == 0.0 or signf(dir) == signf(velocity.x)):
		if dir != 0.0:
			sprite.flip_h = dir < 0.0   # a fling off a rope keeps its speed for a moment
	elif dir != 0.0:
		var acc := ACCEL_GROUND if on_floor else ACCEL_AIR
		velocity.x = move_toward(velocity.x, dir * speed + wind, acc * g_mul * delta)
		sprite.flip_h = dir < 0.0
	elif on_floor or pull == Vector2.ZERO:   # v0.11: no air drag while an asteroid pulls
		velocity.x = move_toward(velocity.x, wind, (FRICTION if on_floor else ACCEL_AIR * 0.5) * g_mul * delta)

	# vertical
	var g := (GRAVITY_UP if velocity.y < 0.0 else GRAVITY_DOWN) * grav_mul
	velocity.y = minf(velocity.y + g * delta, MAX_FALL * (0.6 if grav_mul < 1.0 else 1.0))
	if pull != Vector2.ZERO:   # v0.11 level 36: an asteroid's pull bends the fall toward it
		velocity += pull * delta
	if lift_y < INF:   # v0.11 level 37: an anti-gravity beam (a jump from the hover is left alone while it rises fast)
		if velocity.y > -LIFT_RISE - 20.0:
			velocity.y = move_toward(velocity.y, clampf((lift_y - global_position.y) * 4.0, -LIFT_RISE, 240.0), LIFT_ACCEL * delta)
		if absf(global_position.y - lift_y) < 16.0:
			_coyote = COYOTE_TIME   # hovering counts as standing: you can jump from it
	if _buffer > 0.0 and _coyote > 0.0:
		_do_jump(JUMP_VELOCITY * (1.12 if powered > 0.0 else 1.0))
	elif _buffer > 0.0 and wall_dir != 0.0:
		_wall_jump()
	elif wall_dir != 0.0 and dir == wall_dir and velocity.y > WALL_SLIDE_MAX:
		velocity.y = WALL_SLIDE_MAX   # wall slide: grip the wall you push into
	if controls_enabled and velocity.y < 0.0 and Input.is_action_just_released("jump"):
		velocity.y *= JUMP_CUT  # variable jump height

	if bike and on_floor and velocity.x >= BIKE_RAMP_MIN and level and level.has_method("ramp_boost") and level.ramp_boost(global_position.x):
		velocity.y = minf(velocity.y, BIKE_RAMP_VY)
		_coyote = 0.0
		_buffer = 0.0
		ramp_launches += 1
		_squash(Vector2(0.85, 1.2))
	var pre_vel := velocity
	move_and_slide()
	_unstick(pre_vel, dir)
	_phys_prev = _phys_cur
	_phys_cur = global_position
	if _phys_prev.distance_to(_phys_cur) > 300.0:
		_phys_prev = _phys_cur

	# landing
	if is_on_floor() and not _was_on_floor:
		_squash(Vector2(1.22, 0.8))
		dust.restart()
		dust.emitting = true
	_was_on_floor = is_on_floor()

	# running dust
	if is_on_floor() and absf(get_real_velocity().x) > 200.0:
		_run_dust_t -= delta
		if _run_dust_t <= 0.0:
			_run_dust_t = 0.22
			if level:
				level.spawn_puff(global_position + Vector2(-signf(velocity.x) * 20, -6), 0.5)

	_update_anim()
	_update_flash()

	if global_position.y > pit_y:
		fell_in_pit()


func _process(delta: float) -> void:
	_update_visual(delta)
	_update_camera(delta)
	_update_shadow()


## The shadow sits on the first solid floor under Naghi (ray down, world layer 1); looks only.
func _update_shadow() -> void:
	var p := _phys_prev.lerp(_phys_cur, Engine.get_physics_interpolation_fraction())
	var q := PhysicsRayQueryParameters2D.create(p + Vector2(0, -4), p + Vector2(0, 520), 1)
	var hit := get_world_2d().direct_space_state.intersect_ray(q)
	if hit.is_empty() or _dead:
		shadow.visible = false
		return
	var h: float = maxf(hit.position.y - p.y, 0.0)
	var k := clampf(1.0 - h / 420.0, 0.25, 1.0)
	shadow.visible = true
	shadow.global_position = Vector2(p.x, hit.position.y - 3.0)
	shadow.scale = Vector2(k, k)
	shadow.modulate.a = k


var cam_lead := 40.0   # v0.7.1: 150 on levels with an automatic CAM_TOP (camera lifts only near the top)

func _target_cam(p: Vector2) -> Vector2:
	# keep the camera vertically still for normal jumps; follow only big bounces / high ledges
	if swimming or deep_cam:   # v0.9: under water the camera follows Naghi down (the level lowers limit_bottom)
		return Vector2(p.x + _cam_look, p.y - 80.0)
	return Vector2(p.x + _cam_look, minf(400.0, p.y + cam_lead))


func _update_camera(delta: float) -> void:
	var p := _phys_prev.lerp(_phys_cur, Engine.get_physics_interpolation_fraction())
	if _phys_cur.distance_to(global_position) > 300.0:  # teleported since the last tick
		_phys_prev = global_position
		_phys_cur = global_position
		p = global_position
	_cam_look = lerpf(_cam_look, 140.0 if not sprite.flip_h else -60.0, 1.0 - exp(-2.0 * delta))
	var tgt := _target_cam(p)
	if not _cam_ready or _cam_pos.distance_to(tgt) > 900.0:
		_cam_pos = tgt  # first frame or teleport (respawn, test placement): snap
		_cam_ready = true
	else:
		_cam_pos = _cam_pos.lerp(tgt, 1.0 - exp(-CAM_SMOOTH * delta))
	camera.global_position = _cam_pos


func snap_camera() -> void:
	_cam_ready = false


func _update_visual(delta: float) -> void:
	# squash & stretch: ease back to 1 over ~0.22 s with a small overshoot (was a tween on idle time)
	if _sq_t < 1.0:
		_sq_t = minf(1.0, _sq_t + delta / 0.22)
		visual.scale = _sq.lerp(Vector2.ONE, _ease_out_back(_sq_t))
	else:
		visual.scale = Vector2.ONE
	var anim := sprite.animation
	if anim == "ride" and mount != null and mount.visible:
		_update_mount(delta)
	elif anim == "run" and swimming and not is_on_floor():
		_run_phase = fmod(_run_phase + delta * (0.9 + absf(velocity.x) / SWIM_SPEED * 0.6), 1.0)
		sprite.frame = int(_run_phase * 8.0) % 8
		var t := Time.get_ticks_msec() / 1000.0
		var lean := clampf(absf(velocity.x) / SWIM_SPEED, 0.0, 1.0) * 0.55 + 0.15
		sprite.rotation = lean if not sprite.flip_h else -lean
		sprite.position = Vector2(0, -20.0 + sin(t * 4.0) * 5.0)
		sprite.scale = Vector2.ONE
	elif anim == "run":
		# 8 painted frames: frame index follows distance run, plus a soft procedural bob/lean
		_run_phase = fmod(_run_phase + absf(get_real_velocity().x) * delta / RUN_STRIDE, 1.0)
		sprite.frame = int(_run_phase * 8.0) % 8
		var c := absf(sin(_run_phase * TAU * 2.0))  # two steps per cycle
		sprite.position = Vector2(0, 4.0 - c * 2.0)  # v0.5.2: subtler, the frames carry the bounce
		sprite.rotation = (0.035 if not sprite.flip_h else -0.035) * clampf(absf(get_real_velocity().x) / RUN_SPEED, 0.0, 1.3)
		sprite.scale = Vector2(1.0 + c * 0.015, 1.0 - c * 0.015)
	elif anim == "idle":
		var t := Time.get_ticks_msec() / 1000.0
		sprite.position = Vector2(0, 4)
		sprite.rotation = 0.0
		sprite.scale = Vector2(1.0, 1.0 + sin(t * 3.2) * 0.012)
	else:
		sprite.position = Vector2(0, 4)
		sprite.rotation = 0.0
		sprite.scale = Vector2.ONE


static func _ease_out_back(x: float) -> float:
	var c1 := 1.70158
	var c3 := c1 + 1.0
	return 1.0 + c3 * pow(x - 1.0, 3.0) + c1 * pow(x - 1.0, 2.0)


## v0.7 short dash: a fixed burst the way Naghi faces (or the held direction); on the ground any
## time, in the air once (refilled by landing or touching a wall). Gravity is paused while dashing.
func _start_dash(dir: float, on_floor: bool) -> void:
	_dash_dir = dir if dir != 0.0 else (-1.0 if sprite.flip_h else 1.0)
	sprite.flip_h = _dash_dir < 0.0
	dash_t = DASH_TIME
	_dash_cd = DASH_TIME + DASH_COOLDOWN
	if not on_floor:
		_air_dash_ready = false
	dashes += 1
	_ghost_t = 0.0
	_squash(Vector2(1.28, 0.84))
	Game.play_sfx("jump", 0.03, -6.0, 0.62)
	if level:
		level.spawn_puff(global_position + Vector2(-_dash_dir * 24.0, -10), 0.8)


func _dash_tick(delta: float) -> void:
	dash_t -= delta
	velocity = Vector2(_dash_dir * DASH_SPEED * speed_mul, 0.0)
	# jump out of a ground dash keeps a little extra speed
	if _buffer > 0.0 and _coyote > 0.0:
		dash_t = 0.0
		velocity.x = _dash_dir * RUN_SPEED * 1.15
		_do_jump(JUMP_VELOCITY)
	_ghost_t -= delta
	if _ghost_t <= 0.0:
		_ghost_t = 0.045
		_spawn_ghost()
	move_and_slide()
	if is_on_wall():
		dash_t = 0.0
	if dash_t <= 0.0 and velocity.y == 0.0:
		velocity.x = _dash_dir * RUN_SPEED
	_phys_prev = _phys_cur
	_phys_cur = global_position
	_was_on_floor = is_on_floor()
	_update_anim()
	_update_flash()
	if global_position.y > pit_y:
		fell_in_pit()


## Fading after-image while dashing (looks only).
func _spawn_ghost() -> void:
	var tex := sprite.sprite_frames.get_frame_texture(sprite.animation, sprite.frame)
	if tex == null or get_parent() == null:
		return
	var g := Sprite2D.new()
	g.texture = tex
	g.offset = sprite.offset
	g.flip_h = sprite.flip_h
	g.scale = visual_scale_node.scale
	g.global_position = sprite.global_position   # follows the sprite (also when seated on the donkey)
	g.modulate = Color(1.0, 0.78, 0.4, 0.55)
	g.z_index = 1
	g.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	get_parent().add_child(g)
	var tw := g.create_tween()
	tw.tween_property(g, "modulate:a", 0.0, 0.25)
	tw.tween_callback(g.queue_free)


## v0.7 wall jump: in the air against a wall, jump kicks off up and away from it.
func _wall_jump() -> void:
	velocity = Vector2(-wall_dir * WALL_JUMP_VX, WALL_JUMP_VY)
	sprite.flip_h = wall_dir > 0.0
	_wall_lock = WALL_LOCK
	_buffer = 0.0
	wall_jumps += 1
	_squash(Vector2(0.8, 1.2))
	Game.play_sfx("jump", 0.05, -4.0, 1.1)
	if level:
		level.spawn_puff(global_position + Vector2(wall_dir * 22.0, -40), 0.7)


## v0.13: take hold of a rope (see `rope`).
func _grab_rope(rg: Dictionary, dir: float) -> void:
	rope = rg
	var piv: Vector2 = rg.pivot
	var hand := global_position + Vector2(0, -ROPE_HAND)
	rope_r = clampf(hand.distance_to(piv), float(rg.length) * 0.75, float(rg.length))   # hands slide down to a good grip
	rope_th = atan2(hand.x - piv.x, hand.y - piv.y)
	rope_r = minf(rope_r, (GRIP_FLOOR_Y - piv.y) if level and "GY" in level else rope_r)
	var tang := Vector2(cos(rope_th), -sin(rope_th))
	rope_w = velocity.dot(tang) / rope_r
	var face := (-1.0 if sprite.flip_h else 1.0) if dir == 0.0 else signf(dir)
	if rope_w * face < ROPE_MIN_W:
		rope_w = ROPE_MIN_W * face
	velocity = Vector2.ZERO
	_fling_t = 0.0
	dash_t = 0.0
	rope_grabs += 1
	_squash(Vector2(0.85, 1.15))
	Game.play_sfx("jump", 0.05, -8.0, 0.8)
	_place_on_rope()


func _place_on_rope() -> void:
	var piv: Vector2 = rope.pivot
	var hand := piv + Vector2(sin(rope_th), cos(rope_th)) * rope_r
	global_position = hand + Vector2(0, ROPE_HAND)
	_phys_prev = _phys_cur
	_phys_cur = global_position


func _rope_tick(delta: float, dir: float) -> void:
	rope_w += (-ROPE_G / rope_r * sin(rope_th) + dir * ROPE_PUMP) * delta
	rope_w *= 1.0 - 0.08 * delta
	rope_th += rope_w * delta
	if absf(rope_th) > 1.25:   # never over the branch
		rope_th = clampf(rope_th, -1.25, 1.25)
		rope_w = 0.0
	_place_on_rope()
	if dir != 0.0:
		sprite.flip_h = dir < 0.0
	sprite.play("jump" if rope_w * (-1.0 if sprite.flip_h else 1.0) > 0.0 else "fall")
	_update_flash()
	var let_go := controls_enabled and (_buffer > 0.0 or Input.is_action_just_pressed("move_down"))
	if not controls_enabled and _hurt_lock <= 0.0:
		let_go = false
	if let_go:
		var tang := Vector2(cos(rope_th), -sin(rope_th))
		velocity = tang * rope_w * rope_r
		if _buffer > 0.0:
			velocity.y = minf(velocity.y, 0.0) + ROPE_LET_GO_VY
		_buffer = 0.0
		_coyote = 0.0
		_rope_last = rope
		rope = {}
		_rope_cd = 0.35
		_fling_t = FLING_TIME
		_squash(Vector2(0.8, 1.2))
		Game.play_sfx("jump", 0.05, -4.0, 1.15)


## v0.13: let go of the rope (hurt, respawn).
func drop_rope() -> void:
	if not rope.is_empty():
		rope = {}
		_rope_cd = 0.5


func _do_jump(v: float) -> void:
	velocity.y = v * jump_mul
	_buffer = 0.0
	_coyote = 0.0
	_squash(Vector2(0.8, 1.2))
	Game.play_sfx("jump", 0.05, -4.0)
	if level:
		level.spawn_puff(global_position, 1.0)


func bounce(strength := 0.75) -> void:
	velocity.y = JUMP_VELOCITY * strength * jump_mul
	if Input.is_action_pressed("jump"):
		velocity.y = JUMP_VELOCITY * (strength + 0.25) * jump_mul
	_squash(Vector2(0.82, 1.18))


func super_bounce() -> void:
	velocity.y = JUMP_VELOCITY * 1.05
	_squash(Vector2(0.75, 1.3))


## Shop awning spring (level 3): stronger than the sheep, never weaker than a normal jump.
func spring_bounce(mult: float) -> void:
	velocity.y = JUMP_VELOCITY * mult
	_squash(Vector2(0.7, 1.35))


func _squash(s: Vector2) -> void:
	_sq = s
	_sq_t = 0.0
	visual.scale = s


func set_mount(on: bool, kind := "donkey") -> void:
	bike = on and kind == "bike"
	auto_run = on and not bike
	if on and mount == null:
		mount = AnimatedSprite2D.new()
		mount.name = "Motorbike" if bike else "Donkey"
		var fr := SpriteFrames.new()
		fr.add_animation("gallop")
		fr.set_animation_loop("gallop", true)
		if bike:
			fr.add_frame("gallop", load("res://assets/sprites/motorbike.png"))
		else:
			for i in 4:
				fr.add_frame("gallop", load("res://assets/sprites/donkey_run%d.png" % (i + 1)))
		mount.sprite_frames = fr
		mount.animation = "gallop"
		mount.position = BIKE_POS if bike else MOUNT_POS
		mount.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		add_child(mount)
		move_child(mount, visual.get_index())   # same z as Naghi, drawn just under him: his bent leg hangs over its side
	if mount != null:
		mount.visible = on


func _update_mount(delta: float) -> void:
	if bike:   # one sprite: a small engine judder on the ground, a nose-up tilt in the air
		var vb := absf(get_real_velocity().x)
		var jud := 0.0
		if is_on_floor() and vb > 30.0:
			_gallop_phase = fmod(_gallop_phase + delta * 18.0, 1.0)
			jud = -absf(sin(_gallop_phase * TAU)) * 1.5
		mount.rotation = 0.0 if is_on_floor() else clampf(velocity.y / 1400.0, -0.25, 0.2)
		mount.position = BIKE_POS + Vector2(0, jud)
		mount.flip_h = false
		sprite.position = BIKE_RIDE_POS + Vector2(0, jud / visual_scale_node.scale.y)
		sprite.rotation = mount.rotation
		sprite.scale = Vector2.ONE
		return
	# 4 gallop frames driven by distance run (like Naghi's run cycle); in the air the legs stay stretched
	var vx := absf(get_real_velocity().x)
	var bob := 0.0
	if is_on_floor() and vx > 30.0 and not _victory:
		_gallop_phase = fmod(_gallop_phase + vx * delta / DONKEY_STRIDE, 1.0)
		mount.frame = int(_gallop_phase * 4.0) % 4
		bob = -absf(sin(_gallop_phase * TAU)) * 5.0
	elif is_on_floor():
		mount.frame = 1
	else:
		mount.frame = 0
	mount.position = MOUNT_POS + Vector2(0, bob)
	mount.flip_h = false
	sprite.position = RIDE_POS + Vector2(0, bob / visual_scale_node.scale.y)
	sprite.rotation = 0.0
	sprite.scale = Vector2.ONE
	sprite.flip_h = false


## v0.9 swimming: slow sinking, each jump tap is a stroke up, steering left/right is slower than
## running; the head above the surface makes the body fall back (bobbing), a stroke there leaps out.
func _swim_tick(delta: float, dir: float) -> void:
	_stroke_cd = maxf(_stroke_cd - delta, 0.0)
	var speed := SWIM_SPEED * (1.25 if powered > 0.0 else 1.0)
	velocity.x = move_toward(velocity.x, dir * speed + wind, SWIM_ACCEL * delta)
	if dir != 0.0:
		sprite.flip_h = dir < 0.0
	var at_top := global_position.y - 120.0 < swim_surface   # chest out of the water
	if at_top:
		velocity.y = minf(velocity.y + GRAVITY_UP * delta, MAX_FALL)
	else:
		velocity.y = minf(velocity.y + SWIM_SINK * delta, SWIM_MAX_SINK)
	if _buffer > 0.0 and _stroke_cd <= 0.0:
		_buffer = 0.0
		_stroke_cd = SWIM_STROKE_CD
		strokes += 1
		velocity.y = SWIM_LEAP if global_position.y - 175.0 < swim_surface + 20.0 else minf(velocity.y, 0.0) + SWIM_STROKE
		velocity.y = maxf(velocity.y, SWIM_LEAP)
		_squash(Vector2(0.9, 1.12))
		Game.play_sfx("jump", 0.05, -9.0, 0.7)
		if level:
			level.spawn_bubbles(global_position + Vector2(0, -150))
	var pre_vel := velocity
	move_and_slide()
	_unstick(pre_vel, dir)
	_phys_prev = _phys_cur
	_phys_cur = global_position
	if _phys_prev.distance_to(_phys_cur) > 300.0:
		_phys_prev = _phys_cur
	_was_on_floor = is_on_floor()
	_update_anim()
	_update_flash()
	if global_position.y > pit_y:
		fell_in_pit()


func _update_anim() -> void:
	if mount != null and mount.visible:
		sprite.play("ride")   # seated on the donkey whatever happens (jump, hurt flash, victory)
		return
	if _victory:
		sprite.play("victory")
		return
	if _hurt_lock > 0.0:
		sprite.play("hurt")
		return
	if swimming and not is_on_floor():
		if sprite.animation != "run":
			sprite.play("run")
			sprite.pause()   # paddling: run frames at a slow fixed pace, body tilted (see _update_visual)
		return
	if is_on_floor():
		# v0.3.1: decide on the distance actually moved, not the requested velocity. Pressed into a
		# crate/wall the requested velocity flips 0 <-> ~46 px/s every tick, which toggled run/idle
		# 30x a second (sprite bob/lean snapping = the "hop/lag" at obstacles).
		if absf(get_real_velocity().x) > 30.0:
			if sprite.animation != "run":
				sprite.play("run")
				sprite.pause()  # frames are driven by distance in _update_visual
		else:
			sprite.play("idle")
	else:
		sprite.play("jump" if velocity.y < 0.0 else "fall")


func _update_flash() -> void:
	if invuln > 0.0 and powered <= 0.0:
		sprite.visible = int(invuln * 14.0) % 2 == 0
	else:
		sprite.visible = true
	if powered > 0.0:
		var t := Time.get_ticks_msec() / 1000.0
		var k := 0.5 + 0.5 * sin(t * 10.0)
		sprite.modulate = Color(1.0, 0.92 + 0.08 * k, 0.65 + 0.2 * k)
		glow.visible = true
		glow.modulate.a = 0.35 + 0.25 * k if powered > 1.5 else (0.6 if int(powered * 8) % 2 == 0 else 0.0)
	else:
		sprite.modulate = Color.WHITE
		glow.visible = false
	if Time.get_ticks_msec() < _hit_flash_ms:
		sprite.visible = true
		sprite.modulate = Color(1.0, 0.42, 0.4)


func is_invincible() -> bool:
	return powered > 0.0 or invuln > 0.0


func power_up() -> void:
	powered = POWER_TIME
	Game.play_sfx("powerup")
	_squash(Vector2(1.25, 0.8))


func _end_power() -> void:
	powered = 0.0
	invuln = 1.0


func take_hit(from_x: float) -> void:
	if is_invincible() or _victory or _dead:
		return
	drop_rope()
	hearts -= 1
	last_hurt = "hit"
	Game.play_sfx("hurt")
	Game.buzz(120)
	if level:
		level.shake(10.0)
	_hit_flash_ms = Time.get_ticks_msec() + 160   # v0.13.1: a short red flash on the hit
	invuln = 1.6
	_hurt_lock = 0.45
	velocity = Vector2(signf(global_position.x - from_x) * 420.0, -620.0)
	hurt.emit(hearts)
	if hearts <= 0:
		_die()


func fell_in_pit() -> void:
	if _dead or _victory:
		return
	drop_rope()
	dash_t = 0.0
	hearts -= 1
	last_hurt = "pit"
	Game.play_sfx("hurt")
	Game.buzz(120)
	hurt.emit(hearts)
	if hearts <= 0:
		_die()
		return
	global_position = spawn_point
	velocity = Vector2.ZERO
	invuln = 1.6
	reset_physics_interpolation()
	snap_camera()


func _die() -> void:
	_dead = true
	controls_enabled = false
	sprite.play("hurt")
	var tw := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tw.tween_property(self, "position:y", position.y - 120, 0.35).set_ease(Tween.EASE_OUT)
	tw.tween_property(self, "position:y", position.y + 700, 0.8).set_ease(Tween.EASE_IN)
	tw.tween_callback(func(): died.emit())


## v0.13: the revive ad - back at the last checkpoint with one heart.
func revive() -> void:
	_dead = false
	controls_enabled = true
	hearts = 1
	global_position = spawn_point
	velocity = Vector2.ZERO
	invuln = 2.0
	sprite.play("idle")
	reset_physics_interpolation()
	snap_camera()


func win() -> void:
	_victory = true
	controls_enabled = false
	velocity.x = 0.0
	sprite.flip_h = false
	_squash(Vector2(0.8, 1.25))
