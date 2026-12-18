extends "res://scripts/level.gd"
## Level 11 "استانبول" (world 3: Turkey). New idea: SEAGULLS, the third enemy type. A crow dives
## DOWN at you; a gull STRAFES flat across the road at head height after a squawk-and-puff
## telegraph - you jump over it (or land on it).
##  1. teach: one gull over a long flat quay, nothing else.
##  2. test: ferries across the Bosphorus (water pits) with a gull patrolling the far quay.
##  3. twist: two gulls + geese on the Galata climb (crate stairs), a high route over it.
##  v0.11 (~30% longer): a third ferry and a harbour wall with two more gulls.
##  4. finale: a cellar pipe, the hidden souvenir (Turkish delight) and the Iranian tour bus.


func _setup() -> void:
	HINTS = [[3150, "فانوس‌ها تاب می‌خورن! وقتی رفت بالا، از زیرش رد شو"]]
	GADGETS = [["lantern", 3600, 5400, 2.6, 0.0], ["lantern", 13700, 15800, 2.3, 1.0]]   # v0.16 second world mechanic (final coords, after the remix)
	LEVEL_END = 17000.0
	FAR_BG = "res://assets/bg/bg_far_istanbul.webp"
	MID_TINT = Color(1, 1, 1, 0)
	START_TOAST = "مرحلهٔ ۱۱ — استانبول، مواظب مرغ‌های دریایی باش!"
	GOAL_SPRITE = "res://assets/sprites/goal_tourbus.png"
	PIT_WATER = true
	GROUND = [[0, 3000], [3450, 5600], [6050, 8200], [8430, 10400], [10630, 11700], [12150, 13300], [13530, 17000]]
	# [x, y, patrol_half_width] - the 3rd value is how far it patrols, NOT its speed (speed = crow SPEED)
	GULLS = [[1900, 330, 200.0],                  # teach: alone on the quay
		[4600, 320, 220.0],                       # far quay after ferry 1
		[7000, 330, 200.0], [7700, 300, 180.0],   # Galata: two of them
		[12650, 320, 200.0], [14100, 330, 200.0],   # v0.11: harbour wall after ferry 3
		[15300, 320, 220.0]]
	BOATS = [[2950, 3430, 596, 2.2],              # Bosphorus 1 (450 px)
		[5550, 6030, 596, 2.3],                   # Bosphorus 2
		[11650, 12130, 596, 2.2]]                 # v0.11 Bosphorus 3
	PILLARS = []
	PLATFORMS = [[6500, 440], [6750, 300], [9200, 430], [12900, 440]]
	CROWS = []
	CRATES = [[7200, 1], [7296, 2], [7392, 3], [9800, 1]]
	BRICKS = [[1300, 380], [1410, 380], [15300, 380], [15410, 380]]
	COIN_BRICKS = [[4100, 360, 3], [14900, 360, 3]]
	SECRETS = [[5000, 360, 6], [15800, 360, 6]]
	GEESE = [3900, 5200, [7600, 7500, 8100], 8900, [9900, 9900, 10300], 11200, 15500]
	TEA = [Vector2(6750, 230)]
	PIPES = [[10000, 14]]
	PIPE_STYLE = "well"   # v0.11: an old courtyard well instead of the green pipe
	SOUVENIR = [9200, 330, "res://assets/sprites/souvenir_lokum.png", "جعبهٔ لوکوم"]
	CHECKPOINTS = [3500.0, 6150.0, 8700.0, 11300.0, 13900.0]
	GOAL_X = 16500.0
	HOUSES = []
	BUSHES = [500, 3500, 6100, 8500, 10700, 12200, 13600, 16850]


func _build_coins() -> void:
	var pts: Array[Vector2] = []
	for i in 5:
		pts.append(Vector2(300 + i * 70, GY - 60))
	for i in 6:                                   # gull 1: the row arcs up where you jump it
		pts.append(Vector2(1600 + i * 110, GY - 60 - (110 if i in [2, 3] else 0)))
	for i in 4:
		pts.append(Vector2(2300 + i * 80, GY - 60))
	for i in 4:                                   # over the ferry
		pts.append(Vector2(3050 + i * 100, 420))
	for i in 4:
		pts.append(Vector2(3700 + i * 80, GY - 60))
	for i in 4:
		pts.append(Vector2(4450 + i * 100, GY - 60 - (110 if i in [1, 2] else 0)))
	for i in 4:                                   # ferry 2
		pts.append(Vector2(5650 + i * 100, 420))
	for i in 3:
		pts.append(Vector2(6440 + i * 60, 380))   # platform 1
	for i in 3:
		pts.append(Vector2(6690 + i * 60, 240))   # high route
	for c in [[7200, 1], [7296, 2], [7392, 3]]:
		pts.append(Vector2(c[0], GY - 96 * c[1] - 60))
	_arc(pts, 8315, GY - 170, 3, 80.0)            # gap 3
	for i in 4:
		pts.append(Vector2(8600 + i * 80, GY - 60))
	for i in 3:
		pts.append(Vector2(9140 + i * 60, 370))   # souvenir platform
	_arc(pts, 10515, GY - 170, 3, 80.0)           # gap 4
	for i in 4:                                   # v0.11 over ferry 3
		pts.append(Vector2(11750 + i * 100, 420))
	for i in 4:                                   # harbour wall: gull row
		pts.append(Vector2(12300 + i * 90, GY - 60 - (110 if i in [1, 2] else 0)))
	for i in 3:
		pts.append(Vector2(12840 + i * 60, 380))
	_arc(pts, 13415, GY - 170, 3, 80.0)           # gap 5
	for i in 5:                                   # last gull
		pts.append(Vector2(15000 + i * 110, GY - 60 - (110 if i in [2] else 0)))
	for i in 4:
		pts.append(Vector2(15850 + i * 70, GY - 60))
	for i in 3:
		pts.append(Vector2(16200 + i * 110, 300 - (40 if i == 1 else 0)))
	for p in pts:
		_add_coin(p)
	total_coins = pts.size()
