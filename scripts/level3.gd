extends "res://scripts/level.gd"
## Level 3 "بازار" (the covered bazaar of a northern town).
## Classic platformer patterns, original content:
##  1. teach-then-test: the first shop awning and the first hand cart stand on safe flat
##     ground; only later does an awning lift you to a sky path and carts roll over pits.
##  2. coin trails show the way (a coin column above the first awning, a line on each cart).
##  3. risk-reward arcs over every pit; carts are the safe, slower way across.
##  4. secrets: two invisible bonus blocks and a high awning path over pit 2 full of coins.
##  5. set pieces: goods crates with geese between, a sheep stall, a brick pyramid with tea,
##     a goose parade, and a stair-step climb with a jump-off trail before the truck.
##  A little harder than level 2 (more geese, longer level), generous checkpoint.
##  Rule kept: no brick within 150 px above a pit run-up.


func _setup() -> void:
	LEVEL_END = 16500.0
	FAR_BG = "res://assets/bg/bg_far_bazaar.webp"
	MID_TINT = Color(1, 1, 1, 0)          # indoors: no hills layer
	START_TOAST = "مرحلهٔ ۳ — بازار"
	GROUND = [[0, 2000], [2210, 3700], [3920, 5400], [5620, 7250], [7660, 9900],
		[10120, 11300], [11710, 13400],   # v0.11: the spice row
		[13620, 16500]]
	PLATFORMS = [[3650, 230], [3990, 200], [4330, 230]]          # sky path from awning 2
	AWNINGS = [[1200, 470], [3300, 470], [12300, 470], [14200, 470]]
	CARTS = [[1500, 1800, 520, 1.8],       # tutorial: on safe ground
		[1900, 2310, 560, 2.0],            # over pit 1
		[5300, 5720, 560, 2.0],            # over pit 3
		[9800, 10220, 560, 2.0],           # spice row pit
		[13300, 13720, 560, 2.2]]           # over pit 5
	CRUMBLES = [[7353, GY], [7557, GY], [11403, GY], [11607, GY]]   # risky section: crumbling plank bridge over the wide pit 4 (keep running!)
	PILLARS = [[7100, true]]
	CRATES = [[4600, 1], [4696, 2], [6000, 1], [8600, 1], [8900, 2],
		[15200, 1], [15296, 2], [15392, 3], [15488, 4]]   # stair-step climb
	BRICKS = [[6500, 519], [6610, 519], [6610, 438], [6720, 519]]
	COIN_BRICKS = [[700, 360, 1], [810, 360, 3], [920, 360, 1], [8200, 360, 5]]
	SECRETS = [[2600, 360, 6], [14700, 360, 8]]
	MUD = []
	GEESE = [2500, 3000, 4200, 4450, 5000, 6250, 6950, 8150, 8400, 8750, 9200, 9500,
		10500, 10800, 11950, 14000, 14350, 14650, 14950]
	TEA = [Vector2(6610, 370)]
	CHECKPOINT_X = 2800.0
	CHECKPOINTS = [2800.0, 5850.0, 8450.0, 11000.0, 13800.0]
	PIPES = [[12700, 4]]   # secret: an old courtyard well in the spice row
	PIPE_STYLE = "well"
	GOAL_X = 16000.0
	HOUSES = []
	BUSHES = []


func _build_coins() -> void:
	var pts: Array[Vector2] = []
	for i in 5:                                   # follow me ->
		pts.append(Vector2(260 + i * 70, GY - 60))
	for x in [700, 810, 920]:                     # on the golden bricks
		pts.append(Vector2(x, 300))
	for i in 4:                                   # awning 1: coin column (teach the spring)
		pts.append(Vector2(1200, 380 - i * 80))
	for i in 3:                                   # cart 1 tutorial
		pts.append(Vector2(1580 + i * 70, 460))
	_arc(pts, 2105, GY - 190, 5, 70.0)            # pit 1 risky arc
	for i in 4:                                   # awning 2 column
		pts.append(Vector2(3300, 380 - i * 80))
	for i in 9:                                   # sky path over pit 2
		pts.append(Vector2(3580 + i * 100, 140))
	_arc(pts, 3810, GY - 160, 3, 80.0)            # pit 2 (ground route)
	for c in [[4600, 1], [4696, 2]]:
		pts.append(Vector2(c[0], GY - 96 * c[1] - 60))
	_arc(pts, 5510, GY - 180, 5, 60.0)            # pit 3
	pts.append(Vector2(6500, 460))
	pts.append(Vector2(6720, 460))
	for i in 5:                                   # sheep stall bounce
		pts.append(Vector2(6980 + i * 75, 150))
	_arc(pts, 7455, GY - 150, 5, 60.0)            # pit 4: over the crumbling bridge
	pts.append(Vector2(8200, 300))
	for c in [[8600, 1], [8900, 2]]:
		pts.append(Vector2(c[0], GY - 96 * c[1] - 60))
	# v0.11 spice row: a cart over a pit, a second crumbling bridge, an awning, a well cellar
	_arc(pts, 11505, GY - 150, 1, 70.0)           # over the second crumbling bridge
	for i in 2:                                   # awning column
		pts.append(Vector2(12300, 380 - i * 80))
	_arc(pts, 13510, GY - 150, 3, 80.0)            # pit 5
	for i in 3:                                   # awning 3 column
		pts.append(Vector2(14200, 380 - i * 80))
	for i in 4:                                   # stair-step climb
		pts.append(Vector2(15200 + i * 96, GY - 96 * (i + 1) - 60))
	pts.append(Vector2(15600, 160))               # jump off the top
	pts.append(Vector2(15680, 220))
	pts.append(Vector2(15760, 300))
	for i in 2:
		pts.append(Vector2(15820 + i * 70, GY - 60))
	for p in pts:
		_add_coin(p)
	total_coins = pts.size()
