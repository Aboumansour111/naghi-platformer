extends "res://scripts/level.gd"
## Level 14 "تدمر" (world 4: Syria). New idea: the BLASTER. A cork-gun pickup (+12 shots) puts a
## fire button on screen; a shot flies the way Naghi faces and knocks out henchmen and birds.
##  1. teach: the blaster lies on safe flat ground; one guard far ahead to try it on.
##  2. test: among the colonnades, guards on both levels; a second pack of corks.
##  3. twist: a chase while armed - shoot back or keep running; crows above the arches.
##  v0.11 (~30% longer): the upper colonnade - guards on ledges and on the ground, a crow, a
##     third pack of corks; shoot up or climb past.
##  4. finale: a guard line before the blue Zamyad pickup (stomp or shoot), a cellar pipe.


func _setup() -> void:
	GADGETS = [["pad", 5400, 7400, 700.0]]   # v0.16 second world mechanic (final coords, after the remix)
	LEVEL_END = 17400.0
	FAR_BG = "res://assets/bg/bg_far_syria.webp"
	MID_TINT = Color(1, 1, 1, 0)   # v0.6 polish: no ghosted green Mazandaran village layer here
	START_TOAST = "مرحلهٔ ۱۴ — تدمر. یه تفنگ پنبه‌ای اون جلوئه!"
	GOAL_SPRITE = "res://assets/sprites/goal_zamyad.png"
	GROUND = [[0, 2700], [2930, 5100], [5330, 7600], [7830, 10000], [10230, 11600], [11830, 14100], [14330, 17400]]
	BLASTERS = [[800, GY - 60], [5600, GY - 60], [9100, GY - 60], [14500, GY - 60]]
	GOONS = [[1800, "shoot", 2.6],
		[3600, "shoot", 2.4], [4300, "shoot", 2.2],
		[6400, "shoot", 2.4],
		[7600, "chase", 8200.0], [7450, "chase", 8200.0],
		[9800, "shoot", 2.4], [10900, "shoot", 2.2],
		[15300, "shoot", 2.0], [15900, "shoot", 2.2], [16400, "shoot", 2.4]]
	CROWS = [[8800, 380], [11300, 360], [13500, 360, 200.0, true]]
	PILLARS = []
	PLATFORMS = [[3900, 430], [6200, 430], [6500, 320], [9500, 430], [10900, 430]]
	CRATES = [[2200, 1], [4700, 1], [4796, 2], [12300, 1], [12396, 2], [13800, 1]]
	BRICKS = [[16550, 519], [16660, 519], [16660, 438]]
	COIN_BRICKS = [[1200, 360, 3], [13200, 360, 3]]
	SECRETS = [[3200, 360, 6], [15000, 360, 6]]
	GEESE = [2500, 5000, [7000, 6800, 7300], [12700, 12550, 13000], 14000]
	TEA = [Vector2(6500, 250)]
	PIPES = [[14800, 6]]
	PIPE_STYLE = "well"   # v0.11: a courtyard well among the ruins instead of the green pipe
	CHECKPOINTS = [3050.0, 5700.0, 8400.0, 11000.0, 14450.0]
	GOAL_X = 17050.0
	HOUSES = []
	BUSHES = [400, 3000, 5400, 7900, 10350, 11950, 14400, 17250]


func _build_coins() -> void:
	var pts: Array[Vector2] = []
	for i in 7:
		pts.append(Vector2(300 + i * 70, GY - 60))
	for i in 5:
		pts.append(Vector2(1000 + i * 90, GY - 60))
	pts.append(Vector2(2200, GY - 96 - 60))
	_arc(pts, 2815, GY - 170, 3, 80.0)            # gap 1
	for i in 3:
		pts.append(Vector2(3840 + i * 60, 370))
	for i in 5:
		pts.append(Vector2(3300 + i * 100, GY - 60 - (110 if i == 2 else 0)))
	for c in [[4700, 1], [4796, 2]]:
		pts.append(Vector2(c[0], GY - 96 * c[1] - 60))
	_arc(pts, 5215, GY - 170, 3, 80.0)            # gap 2
	for i in 3:
		pts.append(Vector2(6140 + i * 60, 370))
	for i in 3:
		pts.append(Vector2(6440 + i * 60, 260))
	_arc(pts, 7715, GY - 170, 3, 80.0)            # gap 3
	for i in 6:                                   # armed chase
		pts.append(Vector2(8300 + i * 110, GY - 60))
	for i in 3:                                   # v0.11 upper colonnade
		pts.append(Vector2(9440 + i * 60, 370))
	_arc(pts, 10115, GY - 170, 3, 80.0)           # new gap a
	for i in 3:
		pts.append(Vector2(10840 + i * 60, 370))
	_arc(pts, 11715, GY - 170, 3, 80.0)           # new gap b
	for c in [[12300, 1], [12396, 2]]:
		pts.append(Vector2(c[0], GY - 96 * c[1] - 60))
	pts.append(Vector2(13800, GY - 96 - 60))
	_arc(pts, 14215, GY - 170, 3, 80.0)           # gap 4
	for i in 6:                                   # guard line
		pts.append(Vector2(15100 + i * 220, GY - 60 - (110 if i % 2 == 1 else 0)))
	for i in 3:
		pts.append(Vector2(16700 + i * 110, 300 - (40 if i == 1 else 0)))
	for p in pts:
		_add_coin(p)
	total_coins = pts.size()
