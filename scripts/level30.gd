extends "res://scripts/level.gd"
## Level 30 "بورسا و اولوداغ" (world 3: Turkey, 3rd level). New idea: the CABLE CAR (GONDOLAS).
##  1. teach: a flat cabin over a gap at ground height - step in, ride, step out.
##  2. test: a cabin that climbs to a cliff station, seagulls on the way up.
##  3. twist: two cabins in a row: up to a pylon island (tea on top), then down the other side,
##     a gull crossing the downhill cable.
##  4. finale: Uludag's snow: ice slides, geese, and an optional cabin from a raised station up to
##     the souvenir ledge (candied chestnuts of Bursa); the tour bus at the end.


func _setup() -> void:
	GADGETS = [["lantern", 3800, 5400, 2.5, 2.0]]   # v0.16 second world mechanic (final coords, after the remix)
	LEVEL_END = 16500.0
	FAR_BG = "res://assets/bg/bg_far_bursa.webp"
	FAR_Y = -60.0
	MID_TINT = Color(1, 1, 1, 0)
	START_TOAST = "مرحلهٔ ۳۰ — بورسا و اولوداغ، تله‌کابین!"
	HINTS = [[2500, "تله‌کابین! برو توش و صبر کن"], [5500, "این یکی میره بالای صخره"],
		[11600, "برف و یخ! زود ترمز کن"]]
	GROUND = [[0, 3000], [3600, 6000], [6800, 9500], [10100, 10500], [11400, 16500]]
	STONE_WALLS = [[6800, 7400, 330], [10100, 10500, 300]]
	GONDOLAS = [[2940, 600, 3540, 600, 3.2], [5940, 600, 6720, 330, 3.6],
		[9440, 600, 10020, 300, 3.2], [10440, 300, 11320, 600, 3.6],
		[12650, 470, 13500, 260, 3.5]]
	PLATFORMS = [[12650, 470], [13720, 260]]
	ICE = [[12000, 12500], [14500, 15200]]
	GULLS = [[6300, 330, 220.0], [10900, 330, 240.0]]
	GEESE = [1500, 4300, 5200, 8100, 8900, 13200, 15600]
	CROWS = [[4800, 320, 200.0, false]]
	PILLARS = []
	CRATES = []
	BRICKS = []
	COIN_BRICKS = [[4600, 360, 3], [8600, 360, 3]]
	SECRETS = [[2000, 360, 6], [15900, 360, 6]]
	TEA = [Vector2(10300, 240)]
	PIPES = []
	SOUVENIR = [13760, 150, "res://assets/sprites/souvenir_chestnut.png", "شاه‌بلوط شکری بورسا"]
	CHECKPOINTS = [3700.0, 7600.0, 11500.0, 14000.0]
	GOAL_X = 16150.0
	GOAL_SPRITE = "res://assets/sprites/goal_tourbus.png"
	HOUSES = []
	BUSHES = [500, 2600, 4000, 7900, 9200, 11800]
	ROCKS = []
	CRUMBLES = []
	CARTS = []
	AWNINGS = []
	MUD = []


func _build_coins() -> void:
	var pts: Array[Vector2] = []
	for i in 4:
		pts.append(Vector2(300 + i * 80, GY - 60))
	_arc(pts, 1500, GY - 250, 3, 80.0)            # over a goose
	for i in 4:                                   # along the first cable
		pts.append(Vector2(3060 + i * 140, GY - 120))
	for i in 4:
		pts.append(Vector2(3800 + i * 120, GY - 60))
	_arc(pts, 5200, GY - 250, 3, 80.0)
	for i in 5:                                   # up the cliff cable
		var u := (i + 1) / 6.0
		pts.append(Vector2(lerpf(5940, 6720, u), lerpf(600, 330, u) - 110))
	for i in 4:                                   # on the cliff
		pts.append(Vector2(6900 + i * 120, 330 - 60))
	_arc(pts, 8100, GY - 250, 3, 80.0)
	_arc(pts, 8900, GY - 250, 3, 80.0)
	for i in 4:                                   # up to the pylon island
		var u := (i + 1) / 5.0
		pts.append(Vector2(lerpf(9440, 10020, u), lerpf(600, 300, u) - 110))
	for i in 3:
		pts.append(Vector2(10180 + i * 120, 300 - 60))
	for i in 5:                                   # down the other side
		var u := (i + 1) / 6.0
		pts.append(Vector2(lerpf(10440, 11320, u), lerpf(300, 600, u) - 110))
	for i in 5:                                   # on the snow
		pts.append(Vector2(11600 + i * 100, GY - 60))
	for i in 4:                                   # slide on the ice
		pts.append(Vector2(12050 + i * 120, GY - 60))
	for i in 4:                                   # optional cabin to the souvenir ledge
		var u := (i + 1) / 5.0
		pts.append(Vector2(lerpf(12650, 13500, u), lerpf(470, 260, u) - 110))
	for i in 3:
		pts.append(Vector2(13660 + i * 60, 200))
	_arc(pts, 13200, GY - 250, 3, 80.0)
	for i in 5:
		pts.append(Vector2(14550 + i * 130, GY - 60))
	_arc(pts, 15600, GY - 250, 3, 80.0)
	for i in 3:
		pts.append(Vector2(15800 + i * 90, GY - 60))
	for p in pts:
		_add_coin(p)
	total_coins = pts.size()
