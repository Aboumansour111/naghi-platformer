extends "res://scripts/level.gd"
## Level 7 "تهران" (the capital, the finale). No new mechanic until the end: every old idea
## comes back once, short and in a new combination (kishōtenketsu "ten" = the twist is the
## mix), then a light, silly boss: the big goose of the capital. Three stomps and it sulks
## off; the gate opens and the camper waits on the far side. Beats:
##  1. awnings + a gliding crow over Tehran street stalls.
##  2. scaffolding planks (crumbling) over a gap with falling debris before it; a cart.
##  3. a short timed run under a highway underpass with a rock and geese.
##  4. checkpoint, rest, the big goose arena (flat, no pits), camper.


func _setup() -> void:
	LEVEL_END = 17600.0
	FAR_BG = "res://assets/bg/bg_far_tehran.webp"
	MID_TINT = Color(1, 1, 1, 0)
	START_TOAST = "مرحلهٔ ۷ — تهران، پایتخت!"
	GROUND = [[0, 2000], [2230, 4200], [4620, 6500], [6950, 9000],
		[9450, 10900], [11320, 12600],   # v0.11: the old Tehran streets
		[12830, 17600]]
	AWNINGS = [[800, 470], [5300, 470], [10400, 470]]
	CROWS = [[1500, 400], [5000, 400], [6000, 390], [10750, 400]]
	ROCKS = [[3700, 3.0, 0.0], [7900, 2.8, 0.8], [11900, 2.6, 0.5]]
	CRUMBLES = [[4305, GY], [4515, GY],               # scaffolding bridge
		[6600, 390], [6830, 390],
		[11005, GY], [11215, GY]]                     # risky high planks over the cart gap
	PLATFORMS = [[6420, 470], [4980, 300]]
	CARTS = [[6400, 6930, 560, 2.0], [8900, 9450, 560, 2.0]]
	TUNNELS = [[7300, 8400]]
	TIMED = [[7350, 8350, 7.0]]
	PILLARS = [[3100, true]]
	CRATES = [[2600, 1], [2696, 2], [13100, 1], [13196, 2]]
	BRICKS = [[5800, 519], [5910, 519], [5910, 438], [6020, 519]]
	COIN_BRICKS = [[1250, 360, 3], [12950, 360, 3]]
	SECRETS = [[3400, 360, 6], [16150, 360, 8]]
	GEESE = [1700, 2900, 3550, 5500, 7550, 8100, 9800, 12350, 12950]
	TEA = [Vector2(5910, 370)]
	CHECKPOINT_X = 2300.0
	CHECKPOINTS = [2300.0, 4800.0, 7300.0, 10050.0, 13450.0]
	PIPES = [[11650, 4]]   # secret: an old courtyard well
	PIPE_STYLE = "well"
	BOSS = [13800.0, 15300.0]
	GOAL_X = 16900.0
	HOUSES = [[400, 2], [15900, 1]]
	BUSHES = [1100, 2300, 4700, 7050, 13500, 15600, 17300]


func _build_coins() -> void:
	var pts: Array[Vector2] = []
	for i in 5:
		pts.append(Vector2(300 + i * 70, GY - 60))
	for i in 4:                                   # awning column
		pts.append(Vector2(800, 380 - i * 80))
	for x in [1200, 1300]:
		pts.append(Vector2(x, 300))
	_arc(pts, 2115, GY - 170, 3, 80.0)            # gap 1
	for c in [[2600, 1], [2696, 2]]:
		pts.append(Vector2(c[0], GY - 96 * c[1] - 60))
	for i in 5:                                   # sheep bounce
		pts.append(Vector2(3050 + i * 75, 150))
	pts.append(Vector2(3700, GY - 60))            # under the debris
	_arc(pts, 4410, GY - 130, 5, 80.0)            # scaffolding bridge
	for i in 3:
		pts.append(Vector2(4900 + i * 60, 240))   # high platform
	for i in 4:                                   # awning 2 column
		pts.append(Vector2(5300, 380 - i * 80))
	for i in 3:                                   # brick pyramid
		pts.append(Vector2(5800 + i * 110, 300 - (40 if i == 1 else 0)))
	for i in 7:                                   # risky high planks
		pts.append(Vector2(6540 + i * 60, 320))
	for i in 3:                                   # cart (safe way)
		pts.append(Vector2(6550 + i * 120, 470))
	for i in 6:                                   # underpass run
		pts.append(Vector2(7450 + i * 140, GY - 60))
	for i in 2:                                   # v0.11: second cart
		pts.append(Vector2(9050 + i * 150, 470))
	for i in 2:                                   # awning column
		pts.append(Vector2(10400, 380 - i * 80))
	_arc(pts, 11110, GY - 150, 1, 90.0)           # scaffolding bridge 2
	_arc(pts, 12715, GY - 170, 3, 80.0)            # gap 4
	for x in [12950]:
		pts.append(Vector2(x, 300))
	for i in 4:                                   # rest before the boss
		pts.append(Vector2(13300 + i * 70, GY - 60))
	for i in 5:                                   # boss arena: high coins for the stomp bounces
		pts.append(Vector2(14200 + i * 160, 220))
	for i in 6:                                   # victory lap
		pts.append(Vector2(15700 + i * 70, GY - 60 - (40 if i % 2 == 0 else 0)))
	for i in 3:
		pts.append(Vector2(16400 + i * 70, GY - 60))
	for p in pts:
		_add_coin(p)
	total_coins = pts.size()
