extends "res://scripts/level.gd"
## Level 9 "کویر" (the desert highway near Qom). New ideas: OIL slicks and TRAFFIC.
##  1. teach: oil on flat, safe ground - you slide; let go early.
##  2. test: a Peugeot Pars drives at you on a clear stretch: jump it or ride its roof.
##  3. twist: oil + traffic together (no braking on the oil, so jump from the edge).
##  4. finale: a cellar pipe, geese, and the red Scania at the truck stop.


func _setup() -> void:
	LEVEL_END = 12800.0
	FAR_BG = "res://assets/bg/bg_far_desert.jpg"
	MID_TINT = Color(1, 1, 1, 0)   # v0.6 polish: no ghosted green Mazandaran village layer here
	START_TOAST = "مرحلهٔ ۹ — کویر، مواظب ماشین‌ها باش!"
	GOAL_SPRITE = "res://assets/sprites/goal_scania.png"
	GROUND = [[0, 2600], [2830, 5200], [5430, 8000], [8230, 10200], [10430, 12800]]
	OIL = [[900, 1250], [1700, 2000], [6200, 6600], [11000, 11300]]
	TRAFFIC = [[5150, 2880, 3.2, "res://assets/sprites/goal_pars.png", 1.0],
		[7950, 5480, 3.4, "res://assets/sprites/goal_pars.png", 0.4],
		[10150, 8280, 3.0, "res://assets/sprites/goal_khavar.png", 2.2]]
	CROWS = [[10900, 380], [11800, 360]]
	PILLARS = []   # (level 1 defaults would leak in otherwise)
	PLATFORMS = [[3700, 400], [6400, 420], [9300, 430]]
	CRATES = [[2200, 1], [11700, 1], [11796, 2]]
	BRICKS = [[1450, 380], [1560, 380], [11150, 300]]
	COIN_BRICKS = [[1330, 360, 3], [9700, 360, 3]]
	SECRETS = [[4300, 360, 6], [11500, 360, 6]]
	GEESE = [3300, 4500, 6900, [8600, 8300, 8800], [9900, 9020, 10100], 11050]
	TEA = [Vector2(6400, 330)]
	PIPES = [[8900, 20]]
	CHECKPOINTS = [2950.0, 5550.0, 8350.0, 10550.0]
	GOAL_X = 12250.0
	HOUSES = []
	BUSHES = [500, 2700, 5300, 8100, 10300, 12600]


func _build_coins() -> void:
	var pts: Array[Vector2] = []
	for i in 5:                                   # oil 1: slide through the row
		pts.append(Vector2(880 + i * 90, GY - 60))
	for i in 4:
		pts.append(Vector2(1680 + i * 100, GY - 60))
	for i in 3:
		pts.append(Vector2(2300 + i * 80, GY - 60))
	_arc(pts, 2715, GY - 170, 3, 80.0)            # gap 1
	for i in 4:                                   # traffic stretch: jump coins
		pts.append(Vector2(3100 + i * 120, 380))
	for i in 3:
		pts.append(Vector2(3640 + i * 60, 340))   # platform
	for i in 5:
		pts.append(Vector2(4650 + i * 100, GY - 60))
	_arc(pts, 5315, GY - 170, 3, 80.0)            # gap 2
	for i in 5:
		pts.append(Vector2(5600 + i * 110, GY - 60))
	for i in 4:                                   # oil + traffic: coins over the slick
		pts.append(Vector2(6230 + i * 110, 360))
	for i in 4:
		pts.append(Vector2(7000 + i * 120, GY - 60))
	_arc(pts, 8115, GY - 170, 3, 80.0)            # gap 3
	for i in 3:
		pts.append(Vector2(8400 + i * 70, GY - 60))
	for i in 3:
		pts.append(Vector2(9240 + i * 60, 370))
	for i in 4:
		pts.append(Vector2(9450 + i * 140, GY - 60))
	_arc(pts, 10315, GY - 170, 3, 80.0)           # gap 4
	for i in 4:
		pts.append(Vector2(10600 + i * 80, GY - 60))
	for i in 3:
		pts.append(Vector2(11050 + i * 90, 400))  # over the last slick
	for c in [[11700, 1], [11796, 2]]:
		pts.append(Vector2(c[0], GY - 96 * c[1] - 60))
	for i in 4:                                   # victory lap
		pts.append(Vector2(11900 + i * 70, GY - 60 - (40 if i % 2 == 0 else 0)))
	for p in pts:
		_add_coin(p)
	total_coins = pts.size()
