extends "res://scripts/level.gd"
## Level 14 "تدمر" (world 4: Syria). New idea: the BLASTER. A cork-gun pickup (+12 shots) puts a
## fire button on screen; a shot flies the way Naghi faces and knocks out henchmen and birds.
##  1. teach: the blaster lies on safe flat ground; one guard far ahead to try it on.
##  2. test: among the colonnades, guards on both levels; a second pack of corks.
##  3. twist: a chase while armed - shoot back or keep running; crows above the arches.
##  4. finale: a guard line before the blue Zamyad pickup (stomp or shoot), a cellar pipe.


func _setup() -> void:
	LEVEL_END = 13400.0
	FAR_BG = "res://assets/bg/bg_far_syria.jpg"
	MID_TINT = Color(1, 1, 1, 0)   # v0.6 polish: no ghosted green Mazandaran village layer here
	START_TOAST = "مرحلهٔ ۱۴ — تدمر. یه تفنگ پنبه‌ای اون جلوئه!"
	GOAL_SPRITE = "res://assets/sprites/goal_zamyad.png"
	GROUND = [[0, 2700], [2930, 5100], [5330, 7600], [7830, 10100], [10330, 13400]]
	BLASTERS = [[800, GY - 60], [5600, GY - 60], [10500, GY - 60]]
	GOONS = [[1800, "shoot", 2.6],
		[3600, "shoot", 2.4], [4300, "shoot", 2.2],
		[6400, "shoot", 2.4],
		[7600, "chase", 8200.0], [7450, "chase", 8200.0],
		[11300, "shoot", 2.0], [11900, "shoot", 2.2], [12400, "shoot", 2.4]]
	CROWS = [[8800, 380], [9500, 360, 200.0, true]]
	PILLARS = []
	PLATFORMS = [[3900, 430], [6200, 430], [6500, 320]]
	CRATES = [[2200, 1], [4700, 1], [4796, 2], [9800, 1]]
	BRICKS = [[12550, 519], [12660, 519], [12660, 438]]
	COIN_BRICKS = [[1200, 360, 3], [9200, 360, 3]]
	SECRETS = [[3200, 360, 6], [11000, 360, 6]]
	GEESE = [2500, 5000, [7000, 6800, 7300], 10000]
	TEA = [Vector2(6500, 250)]
	PIPES = [[10800, 20]]
	CHECKPOINTS = [3050.0, 5450.0, 7950.0, 10450.0]
	GOAL_X = 13050.0
	HOUSES = []
	BUSHES = [400, 3000, 5400, 7900, 10400, 13250]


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
	pts.append(Vector2(9800, GY - 96 - 60))
	_arc(pts, 10215, GY - 170, 3, 80.0)           # gap 4
	for i in 6:                                   # guard line
		pts.append(Vector2(11100 + i * 220, GY - 60 - (110 if i % 2 == 1 else 0)))
	for i in 3:
		pts.append(Vector2(12700 + i * 110, 300 - (40 if i == 1 else 0)))
	for p in pts:
		_add_coin(p)
	total_coins = pts.size()
