extends "res://scripts/level.gd"
## Level 37 "ایستگاه فضایی" (world 8: space, 4th level; in orbit over the Earth, the space station in
## the sky). Gravity 0.5. New idea: ANTI-GRAVITY BEAMS (ANTIGRAV) - a column of blue light from a pad:
## inside it Naghi floats up to the beam's height and hovers there; he can walk (and jump) in it and
## drops when he leaves it. Wide voids are crossed floating in a beam.
##  1. teach: a beam on safe ground that lifts you to a ledge of coins.
##  2. test: beams that carry you over voids (the second one hovers higher, over a rock pillar).
##  3. twist: TIMED beams over a void with an island: they flicker before they switch off - go when
##     one just came on.
##  4. finale: a long beam with the souvenir (astronaut ice cream) a jump above the hover height,
##     the capsule hatch (secret cargo bay), then (v0.11.1) the world's boss on the plain - the grumpy
##     moon rover (boss_ram.gd skin "rover", three stomps on its dome, the gate drops) - and the camper.


func _setup() -> void:
	LEVEL_END = 19300.0   # v0.11.1: +2500 for the boss plain
	FAR_BG = "res://assets/bg/bg_far_station.webp"
	FAR_Y = -60.0
	MID_TINT = Color(1, 1, 1, 0)
	SOIL_COLOR = Color(0.3, 0.3, 0.34)
	GROUND_TEX = "res://assets/sprites/ground_moon.png"
	SKY_TOP = Color(0.02, 0.03, 0.08)
	START_TOAST = "مرحلهٔ ۳۷ — ایستگاه فضایی!"
	GRAVITY_MUL = 0.5
	HELMET = true
	HINTS = [[1200, "نور آبی ضدجاذبه‌ست! برو توش، می‌بردت بالا"],
		[2700, "تو نور راه برو، از رو چاله رد شو"],
		[8500, "این نورها خاموش روشن میشن! وقتی تازه روشن شد برو"],
		[12000, "تو نور هم میشه پرید..."]]
	GROUND = [[0, 2900], [3900, 5400], [6900, 8700], [9300, 9700], [10300, 12200], [13800, 19300]]
	# [x0, x1, hover height] or [x0, x1, hover height, period, on seconds, phase]
	ANTIGRAV = [[1500, 1700, 300],
		[2800, 4000, 380],
		[5300, 6150, 380], [6150, 7000, 300],
		[8600, 9350, 380, 6.0, 4.0, 0.0], [9650, 10400, 380, 6.0, 4.0, 3.0],
		[12100, 13900, 380]]
	STONE_WALLS = [[6050, 6250, 470]]
	METEORS = [[4600, 3.0, 0.4], [7700, 2.8, 1.6], [11000, 3.0, 0.9], [15300, 2.8, 1.2]]
	ALIENS = [[4700, 4100, 5200], [7900, 7100, 8500], [11500, 10600, 12000], [15700, 15000, 16200]]
	GEESE = []
	GULLS = []
	PILLARS = []
	WALL_TEX = "res://assets/sprites/stone_block.png"
	PLATFORMS = [[1800, 300]]
	CROWS = []
	CRATE_TEX = "res://assets/sprites/stone_block.png"
	CRATES = [[700, 1], [8200, 1], [15500, 1], [15596, 2]]
	BRICKS = []
	COIN_BRICKS = [[4300, 360, 3], [16100, 360, 3]]
	SECRETS = [[2400, 360, 5], [11800, 360, 5]]
	PIPES = [[14800, 10]]
	PIPE_STYLE = "hatch"
	TEA = []
	SOUVENIR = [13000, 170, "res://assets/sprites/souvenir_spaceicecream.png", "بستنی فضانورد"]
	CHECKPOINTS = [2500.0, 5100.0, 8100.0, 10600.0, 14100.0]
	# v0.11.1 boss of the space world: the grumpy moon rover (boss_ram.gd, skin "rover": rolls about,
	# revs 0.9 s with dust, rushes across the plain; three stomps on its dome)
	BOSS = [16500.0, 17900.0]
	BOSS_SCRIPT = "res://scripts/boss_ram.gd"
	BOSS_SKIN = "rover"
	BOSS_GATE_TEX = "res://assets/sprites/stone_block.png"
	GOAL_X = 18950.0
	HOUSES = []
	BUSHES = []
	ROCKS = []
	WINDS = []
	CRUMBLES = []
	CARTS = []
	AWNINGS = []
	MUD = []


func _build_coins() -> void:
	var pts: Array[Vector2] = []
	for i in 5:
		pts.append(Vector2(300 + i * 80, GY - 60))
	pts.append(Vector2(700, GY - 96 - 60))
	for i in 4:   # up the teaching beam and on its ledge
		pts.append(Vector2(1600, 520 - i * 70))
	for i in 3:
		pts.append(Vector2(1760 + i * 70, 240))
	for i in 3:
		pts.append(Vector2(2100 + i * 90, GY - 60))
	# coin lines along the hover height of each beam over a void
	for b in ANTIGRAV:
		if float(b[1]) - float(b[0]) < 500.0:
			continue
		var n := int((float(b[1]) - float(b[0])) / 220.0)
		for i in n:
			pts.append(Vector2(float(b[0]) + 110.0 + i * 220.0, float(b[2]) - 70.0))
	for i in 4:
		pts.append(Vector2(4100 + i * 90, GY - 60))
	for i in 3:
		pts.append(Vector2(4800 + i * 90, GY - 60))
	for i in 4:
		pts.append(Vector2(7100 + i * 90, GY - 60))
	pts.append(Vector2(8200, GY - 96 - 60))
	pts.append(Vector2(9460, GY - 60))   # on the island
	pts.append(Vector2(9540, GY - 60))
	for i in 4:
		pts.append(Vector2(10500 + i * 90, GY - 60))
	_arc(pts, 11300, GY - 260, 5, 80.0)
	pts.append(Vector2(12930, 170))   # beside the souvenir (a jump up from the hover)
	pts.append(Vector2(13070, 170))
	for i in 3:
		pts.append(Vector2(14000 + i * 90, GY - 60))
	pts.append(Vector2(15500, GY - 96 - 60))
	pts.append(Vector2(15596, GY - 192 - 60))
	_arc(pts, 15950, GY - 260, 5, 80.0)
	for i in 3:
		pts.append(Vector2(16200 + i * 70, GY - 60))
	for p in pts:
		_add_coin(p)
	total_coins = pts.size()
