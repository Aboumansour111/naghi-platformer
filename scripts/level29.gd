extends "res://scripts/level.gd"
## Level 29 "منجیل" (world 2 "the road", 4th level; the Qazvin-Rasht road past the Manjil wind farm).
## New ideas: STOPLIGHTS (road crossings) and a TRUCK CHASE.
##  1. teach: one crossing on safe flat ground with a long green - wait for green, then walk.
##  2. test: shorter greens, geese before/after the crossings, Manjil's headwind (never over a pit).
##  3. twist: a crossing whose green is too short to walk - take the footbridge over it;
##     a tailwind under the high souvenir ledge (Rudbar olives).
##  4. finale: a runaway truck chases you; two crossings on the way: no time to wait for green,
##     so it is footbridge, footbridge, then the Zamyad pickup at the end.


func _setup() -> void:
	ROLLERS = [[11270, 12540, 5.0, "tire"], [24530, 25500, 4.5, "tire", 1.0]]   # v0.15 world mechanic (final coords, after the remix)
	LEVEL_END = 16800.0
	FAR_BG = "res://assets/bg/bg_far_manjil.webp"
	FAR_Y = -60.0
	MID_TINT = Color(1, 1, 1, 0)
	START_TOAST = "مرحلهٔ ۲۹ — منجیل، شهر باد!"
	HINTS = [[1050, "چراغ قرمز! صبر کن سبز بشه"], [4650, "باد منجیل! وقتی آروم شد برو"],
		[8950, "چراغ تند عوض میشه! از پل عابر برو"]]
	GROUND = [[0, 3000], [3220, 5600], [5830, 8400], [8630, 11000], [11230, 13600], [13830, 16800]]
	STOPLIGHTS = [[1500, 1800, 7.0, 3.5, 0.0], [3900, 4200, 6.0, 2.8, 1.0], [6400, 6700, 6.0, 2.5, 3.0],
		[9300, 9700, 5.0, 1.6, 0.0], [12600, 12900, 4.0, 1.2, 0.0], [14600, 14900, 4.0, 1.0, 2.0]]
	# footbridges over the short-green crossings: up 130, up 110, down
	PLATFORMS = [[9150, 470], [9500, 360], [9850, 470],
		[10400, 430], [10650, 300],
		[12450, 470], [12750, 360], [13050, 470],
		[14450, 470], [14750, 360], [15050, 470]]
	WINDS = [[4650, 5500, -160.0, 4.0, 0.0], [10000, 10900, 170.0, 5.0, 0.0]]
	CHASERS = [[10880, "truck", 11400, 15900]]
	GEESE = [2300, 4500, 5300, 6100, 7250, 8150, 10200]
	GULLS = []
	CROWS = [[8000, 330, 220.0, false]]
	PILLARS = []
	CRATES = []
	BRICKS = []
	COIN_BRICKS = [[1000, 360, 3], [5200, 360, 3]]
	SECRETS = [[2500, 360, 6], [6950, 360, 6]]
	TEA = [Vector2(9500, 300)]
	PIPES = [[7600, 8]]
	SOUVENIR = [10650, 190, "res://assets/sprites/souvenir_olive.png", "زیتون رودبار"]
	CHECKPOINTS = [3320.0, 5930.0, 8730.0, 11330.0, 13930.0]
	GOAL_X = 16350.0
	GOAL_SPRITE = "res://assets/sprites/goal_zamyad.png"
	HOUSES = []
	BUSHES = [400, 2700, 5000, 7000, 8800, 11600, 16000]
	ROCKS = []
	CRUMBLES = []
	CARTS = []
	AWNINGS = []
	MUD = []


func _build_coins() -> void:
	var pts: Array[Vector2] = []
	for i in 3:
		pts.append(Vector2(300 + i * 70, GY - 60))
	for i in 2:                                   # walk the first crossing on green
		pts.append(Vector2(1580 + i * 120, GY - 60))
	for k in GROUND.size() - 1:                   # an arc over every pit
		var a: float = GROUND[k][1]
		var b: float = GROUND[k + 1][0]
		_arc(pts, (a + b) / 2.0, GY - 170, 3, 80.0)
	for i in 4:
		pts.append(Vector2(3930 + i * 80, GY - 60))
	for i in 3:                                   # in the headwind
		pts.append(Vector2(4750 + i * 240, GY - 60 - (80 if i % 2 == 1 else 0)))
	for i in 4:
		pts.append(Vector2(6430 + i * 80, GY - 60))
	_arc(pts, 7300, GY - 250, 3, 80.0)            # over a goose
	for i in 3:                                   # footbridge 1
		pts.append(Vector2(9090 + i * 60, 410))
	for i in 3:
		pts.append(Vector2(9440 + i * 60, 300 if i != 1 else 240))
	for i in 3:
		pts.append(Vector2(9790 + i * 60, 410))
	for i in 4:                                   # long tailwind jump line
		pts.append(Vector2(10050 + i * 110, GY - 120 - (60 if i % 2 == 0 else 0)))
	for i in 3:
		pts.append(Vector2(10340 + i * 60, 370))
	for i in 3:
		pts.append(Vector2(10590 + i * 60, 240))
	for i in 3:                                   # the chase: run!
		pts.append(Vector2(11500 + i * 250, GY - 60))
	for br in [12450, 14450]:                     # chase footbridges
		for i in 3:
			pts.append(Vector2(br - 60 + i * 60, 410))
		for i in 3:
			pts.append(Vector2(br + 240 + i * 60, 300))
	for i in 4:
		pts.append(Vector2(13950 + i * 120, GY - 60))
	for i in 3:
		pts.append(Vector2(15400 + i * 160, GY - 60 - (70 if i % 2 == 1 else 0)))
	for i in 2:
		pts.append(Vector2(16000 + i * 90, GY - 60))
	for p in pts:
		_add_coin(p)
	total_coins = pts.size()
