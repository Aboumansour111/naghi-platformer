extends "res://scripts/level.gd"
## Level 9 "کویر" (the desert highway near Qom). New ideas: OIL slicks and TRAFFIC.
##  1. teach: oil on flat, safe ground - you slide; let go early.
##  2. test: a Peugeot Pars drives at you on a clear stretch: jump it or ride its roof.
##  3. twist: oil + traffic together (no braking on the oil, so jump from the edge).
##  4. finale: a cellar pipe, geese, and the red Scania at the truck stop.


func _setup() -> void:
	ROLLERS = [[15080, 15960, 4.5, "tire"], [26170, 27340, 5.0, "tire", 1.0]]   # v0.15 world mechanic (final coords, after the remix)
	LEVEL_END = 16500.0
	FAR_BG = "res://assets/bg/bg_far_desert.webp"
	MID_TINT = Color(1, 1, 1, 0)   # v0.6 polish: no ghosted green Mazandaran village layer here
	START_TOAST = "مرحلهٔ ۹ — کویر، مواظب ماشین‌ها باش!"
	GOAL_SPRITE = "res://assets/sprites/goal_scania.png"
	GROUND = [[0, 2600], [2830, 5200], [5430, 8000], [8230, 10200],
		[10430, 11900], [12130, 13900],   # v0.11: the salt flats
		[14130, 16500]]
	OIL = [[900, 1250], [1700, 2000], [6200, 6600], [11000, 11350], [12600, 12900], [14700, 15000]]
	TRAFFIC = [[5150, 2880, 3.2, "res://assets/sprites/goal_pars.png", 1.0],
		[7950, 5480, 3.4, "res://assets/sprites/goal_pars.png", 0.4],
		[10150, 8280, 3.0, "res://assets/sprites/goal_khavar.png", 2.2],
		[11850, 10480, 3.0, "res://assets/sprites/goal_pars.png", 1.2],   # v0.11: the salt flats
		[13850, 12180, 3.2, "res://assets/sprites/goal_khavar.png", 0.6]]
	CROWS = [[12400, 380], [14600, 380], [15500, 360]]
	PILLARS = []   # (level 1 defaults would leak in otherwise)
	PLATFORMS = [[3700, 400], [6400, 420], [9300, 430]]
	CRATES = [[2200, 1], [15400, 1], [15496, 2]]
	BRICKS = [[1450, 380], [1560, 380], [14850, 300]]
	COIN_BRICKS = [[1330, 360, 3], [9700, 360, 3]]
	SECRETS = [[4300, 360, 6], [15200, 360, 6]]
	GEESE = [3300, 4500, 6900, [8600, 8300, 8800], [9900, 9020, 10100], 11550, 14750]
	TEA = [Vector2(6400, 330)]
	PIPES = [[8900, 20]]
	PIPE_STYLE = "well"   # v0.11: a caravan well instead of the green pipe
	CHECKPOINTS = [2950.0, 5550.0, 8350.0, 10900.0, 14250.0]
	GOAL_X = 15950.0
	HOUSES = []
	BUSHES = [500, 2700, 5300, 8100, 14000, 16300]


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
	_arc(pts, 10315, GY - 170, 2, 80.0)           # v0.11: salt flats
	for i in 3:
		pts.append(Vector2(11020 + i * 140, GY - 60))   # slide through the new slick
	_arc(pts, 12015, GY - 170, 2, 80.0)
	_arc(pts, 14015, GY - 170, 3, 80.0)           # gap 4
	for i in 4:
		pts.append(Vector2(14300 + i * 80, GY - 60))
	for i in 3:
		pts.append(Vector2(14750 + i * 90, 400))  # over the last slick
	for c in [[15400, 1], [15496, 2]]:
		pts.append(Vector2(c[0], GY - 96 * c[1] - 60))
	for i in 4:                                   # victory lap
		pts.append(Vector2(15600 + i * 70, GY - 60 - (40 if i % 2 == 0 else 0)))
	for p in pts:
		_add_coin(p)
	total_coins = pts.size()
