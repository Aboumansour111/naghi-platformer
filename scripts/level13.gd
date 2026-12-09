extends "res://scripts/level.gd"
## Level 13 "حلب" (world 4: Syria). New idea: the CHASE. Clumsy henchmen wake up behind you and
## run after you (320 px/s, Naghi runs 390): keep moving! Stomp one and it is dizzy for 3 s, then
## gets up again. Cartoon only - no flags, symbols, text or blood.
##  1. teach: a calm start; the first two chasers wake at x 1300 on open flat ground.
##  2. test: crate steps and pits while they are behind you (every stop costs distance).
##  3. twist: guards on the rooftops of the old town AIM (0.6 s) and fire slow corks - jump them.
##  4. finale: a second chase at the souk, a cellar pipe and the Peugeot Pars getaway car.


func _setup() -> void:
	LEVEL_END = 13000.0
	FAR_BG = "res://assets/bg/bg_far_syria.jpg"
	MID_TINT = Color(1, 1, 1, 0)   # v0.6 polish: no ghosted green Mazandaran village layer here
	START_TOAST = "مرحلهٔ ۱۳ — حلب. یواش... انگار یکی پشت سرمونه!"
	GOAL_SPRITE = "res://assets/sprites/goal_pars.png"
	GROUND = [[0, 2800], [3030, 5200], [5430, 7600], [7830, 10000], [10230, 13000]]
	GOONS = [[60, "chase", 1300.0], [-120, "chase", 1300.0],
		[6100, "shoot", 2.8], [7000, "shoot", 2.4],
		[8600, "chase", 9300.0],
		[11200, "shoot", 2.2]]
	PILLARS = []
	CROWS = []
	PLATFORMS = [[6100, 430], [6600, 330], [11600, 430]]
	CRATES = [[1900, 1], [3500, 1], [3596, 2], [4400, 1], [9600, 1], [9696, 2]]
	BRICKS = [[2300, 380], [2410, 380], [12300, 380], [12410, 380]]
	COIN_BRICKS = [[4900, 360, 3], [10700, 360, 3]]
	SECRETS = [[5800, 360, 6], [11900, 360, 6]]
	GEESE = [2400, 4800, [7300, 7100, 7500], 10600]
	TEA = [Vector2(6600, 260)]
	PIPES = [[10900, 20]]
	CHECKPOINTS = [3150.0, 5550.0, 7950.0, 10350.0]
	GOAL_X = 12500.0
	HOUSES = []
	BUSHES = [500, 3100, 5500, 7900, 10300, 12850]


func _build_coins() -> void:
	var pts: Array[Vector2] = []
	for i in 6:
		pts.append(Vector2(300 + i * 80, GY - 60))
	for i in 6:                                   # run! a straight line pulls you forward
		pts.append(Vector2(1400 + i * 90, GY - 60))
	pts.append(Vector2(1900, GY - 96 - 60))
	_arc(pts, 2915, GY - 170, 3, 80.0)            # gap 1
	for c in [[3500, 1], [3596, 2]]:
		pts.append(Vector2(c[0], GY - 96 * c[1] - 60))
	for i in 4:
		pts.append(Vector2(3800 + i * 90, GY - 60))
	pts.append(Vector2(4400, GY - 96 - 60))
	_arc(pts, 5315, GY - 170, 3, 80.0)            # gap 2
	for i in 3:
		pts.append(Vector2(6040 + i * 60, 370))
	for i in 3:
		pts.append(Vector2(6540 + i * 60, 270))
	for i in 5:                                   # under the guards: hop rhythm
		pts.append(Vector2(6800 + i * 110, GY - 60 - (110 if i % 2 == 1 else 0)))
	_arc(pts, 7715, GY - 170, 3, 80.0)            # gap 3
	for i in 6:                                   # chase 2
		pts.append(Vector2(8800 + i * 100, GY - 60))
	for c in [[9600, 1], [9696, 2]]:
		pts.append(Vector2(c[0], GY - 96 * c[1] - 60))
	_arc(pts, 10115, GY - 170, 3, 80.0)           # gap 4
	for i in 3:
		pts.append(Vector2(11540 + i * 60, 370))
	for i in 4:
		pts.append(Vector2(11800 + i * 80, GY - 60))
	for i in 3:
		pts.append(Vector2(12300 + i * 110, 300 - (40 if i == 1 else 0)))
	for p in pts:
		_add_coin(p)
	total_coins = pts.size()
