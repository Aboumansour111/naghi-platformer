extends "res://scripts/level.gd"
## Level 26 "مریخ" (world 8: space). Gravity 0.6 (jumps ~1.5x as far). New idea: DUST STORMS (the
## wind zones of world 2, here red dust) on top of meteors and aliens; no crater inside a storm.
##  1. teach: a storm on flat ground with a coin line you only reach walking into the wind.
##  2. test: aliens between craters, meteor rings at the landing spots.
##  3. twist: a tail-wind storm that throws you too far - wait for the lull before the crater.
##  4. finale: a mesa climb (stone ledges) to the souvenir, then the camper.


## v0.11 (~30% longer): the dust-devil plain - two more craters, a headwind gust between them over
## a meteor, low mesa steps with an alien, and an old capsule hatch half buried in red dust.


func _setup() -> void:
	GADGETS = [["portal", 3000, 5000]]   # v0.16 second world mechanic (final coords, after the remix)
	LEVEL_END = 16300.0
	FAR_BG = "res://assets/bg/bg_far_mars.webp"
	FAR_Y = -60.0
	MID_TINT = Color(1, 1, 1, 0)
	SOIL_COLOR = Color(0.45, 0.22, 0.13)
	GROUND_TEX = "res://assets/sprites/ground_mars.png"
	START_TOAST = "مرحلهٔ ۲۶ — مریخ. توفان گرد و خاک در راهه!"
	GRAVITY_MUL = 0.6
	HELMET = true
	HINTS = [[700, "توفان! خلاف باد آروم‌تر میری"], [6900, "باد از پشت! قبل از چاله صبر کن باد بخوابه"]]
	GROUND = [[0, 3900], [4280, 5600], [5980, 9300], [9680, 11000], [11380, 12400], [12780, 13900], [14280, 16300]]
	WINDS = [[1000, 3300, -190.0, 4.5, 0.0], [7000, 8300, 200.0, 4.0, 1.0], [9800, 10800, -190.0, 4.0, 0.5], [14400, 15200, -170.0, 4.0, 2.0]]
	METEORS = [[4400, 3.0, 0.4], [5200, 2.8, 1.6], [6200, 3.0, 0.8], [8900, 2.8, 0.8], [10300, 3.0, 1.8], [12900, 2.8, 2.0], [13600, 3.0, 0.2], [15600, 2.8, 1.0]]
	ALIENS = [[4800, 4400, 5400], [6300, 6050, 6700], [12000, 11700, 12300], [13300, 12900, 13750], [15700, 15300, 15900]]
	GEESE = []
	GULLS = []
	PILLARS = []
	WALL_TEX = "res://assets/sprites/stone_block.png"
	STONE_WALLS = [[11450, 11650, 504], [11650, 11850, 408], [14500, 14700, 504], [14700, 14900, 408], [14900, 15100, 312]]
	PLATFORMS = [[2200, 400], [5000, 330], [15250, 200]]
	CROWS = []
	CRATE_TEX = "res://assets/sprites/stone_block.png"
	CRATES = [[1500, 1], [13100, 1], [13196, 2]]
	BRICKS = []
	COIN_BRICKS = [[2600, 360, 3], [13400, 330, 3]]
	SECRETS = [[5400, 330, 6], [15800, 360, 6]]
	TEA = [Vector2(5000, 270)]
	PIPES = [[10500, 6]]
	PIPE_STYLE = "hatch"   # v0.11: an old capsule half buried in red dust
	SOUVENIR = [15250, 110, "res://assets/sprites/souvenir_marsrock.png", "سنگ مریخ"]
	CHECKPOINTS = [3000.0, 6080.0, 8700.0, 11420.0, 14380.0]
	GOAL_X = 15950.0
	HOUSES = []
	BUSHES = []
	ROCKS = []
	CRUMBLES = []
	CARTS = []
	AWNINGS = []
	MUD = []


func _build_coins() -> void:
	var pts: Array[Vector2] = []
	for i in 5:
		pts.append(Vector2(300 + i * 70, GY - 60))
	for i in 10:                                  # into the storm
		pts.append(Vector2(1100 + i * 210, GY - 60))
	for i in 3:
		pts.append(Vector2(2140 + i * 60, 340))
	for k in GROUND.size() - 1:
		var a: float = GROUND[k][1]
		var b: float = GROUND[k + 1][0]
		if b - a > 50.0:
			_arc(pts, (a + b) / 2.0, GY - 260, 5, 80.0)
	for i in 3:
		pts.append(Vector2(4940 + i * 60, 270))
	for i in 6:
		pts.append(Vector2(7050 + i * 200, GY - 60))
	for i in 4:                                   # v0.11 into the gust
		pts.append(Vector2(9850 + i * 250, GY - 60))
	for i in 2:                                   # low mesa steps
		pts.append(Vector2(11550 + i * 200, 440 - i * 96))
	for i in 4:
		pts.append(Vector2(12800 + i * 70, GY - 60))
	for i in 3:                                   # mesa steps
		pts.append(Vector2(14600 + i * 200, 440 - i * 96))
	for i in 3:
		pts.append(Vector2(15190 + i * 60, 140))
	for i in 5:
		pts.append(Vector2(15600 + i * 70, GY - 60))
	for p in pts:
		_add_coin(p)
	total_coins = pts.size()
