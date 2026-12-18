extends "res://scripts/level.gd"
## Level 13 "حلب" (world 4: Syria). New idea: the CHASE. Clumsy henchmen wake up behind you and
## run after you (320 px/s, Naghi runs 390): keep moving! Stomp one and it is dizzy for 3 s, then
## gets up again. Cartoon only - no flags, symbols, text or blood.
##  1. teach: a calm start; the first two chasers wake at x 1300 on open flat ground.
##  2. test: crate steps and pits while they are behind you (every stop costs distance).
##  3. twist: guards on the rooftops of the old town AIM (0.6 s) and fire slow corks - jump them.
##  v0.11 (~30% longer): the rooftop chase - a chaser wakes while a guard on a ledge fires, crate
##     steps over two more gaps, a goose in the alley.
##  4. finale: a second chase at the souk, a cellar pipe and the Peugeot Pars getaway car.


func _setup() -> void:
	HINTS = [[5150, "تشک فنری! پاتو بذار روش تا پرت شی بالا"]]
	GADGETS = [["pad", 5500, 7500, 650.0]]   # v0.16 second world mechanic (final coords, after the remix)
	LEVEL_END = 17000.0
	FAR_BG = "res://assets/bg/bg_far_syria.webp"
	MID_TINT = Color(1, 1, 1, 0)   # v0.6 polish: no ghosted green Mazandaran village layer here
	START_TOAST = "مرحلهٔ ۱۳ — حلب. یواش... انگار یکی پشت سرمونه!"
	GOAL_SPRITE = "res://assets/sprites/goal_pars.png"
	GROUND = [[0, 2800], [3030, 5200], [5430, 7600], [7830, 9100], [9330, 10700], [10930, 14000], [14230, 17000]]
	GOONS = [[60, "chase", 1300.0], [-120, "chase", 1300.0],
		[6100, "shoot", 2.8], [7000, "shoot", 2.4],
		[8350, "chase", 8800.0], [9900, "shoot", 2.6],
		[12600, "chase", 13300.0],
		[15200, "shoot", 2.2]]
	PILLARS = []
	CROWS = []
	PLATFORMS = [[6100, 430], [6600, 330], [9900, 430], [11500, 330], [15600, 430]]
	CRATES = [[1900, 1], [3500, 1], [3596, 2], [4400, 1], [10300, 1], [10396, 2], [13600, 1], [13696, 2]]
	BRICKS = [[2300, 380], [2410, 380], [16300, 380], [16410, 380]]
	COIN_BRICKS = [[4900, 360, 3], [14700, 360, 3]]
	SECRETS = [[5800, 360, 6], [15900, 360, 6]]
	GEESE = [2400, 4800, [7300, 7100, 7500], [11900, 11500, 12300], 14600]
	TEA = [Vector2(6600, 260)]
	PIPES = [[14900, 6]]
	PIPE_STYLE = "well"   # v0.11: a courtyard well instead of the green pipe
	CHECKPOINTS = [3150.0, 5700.0, 8450.0, 11200.0, 14350.0]
	GOAL_X = 16500.0
	HOUSES = []
	BUSHES = [500, 3100, 5500, 7900, 9450, 11050, 14300, 16850]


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
	for i in 4:                                   # v0.11 rooftop chase: run past the guard
		pts.append(Vector2(8450 + i * 120, GY - 60))
	_arc(pts, 9215, GY - 170, 3, 80.0)            # new gap a
	for i in 3:
		pts.append(Vector2(9840 + i * 60, 370))
	for c in [[10300, 1], [10396, 2]]:
		pts.append(Vector2(c[0], GY - 96 * c[1] - 60))
	_arc(pts, 10815, GY - 170, 3, 80.0)           # new gap b
	for i in 3:
		pts.append(Vector2(11440 + i * 60, 270))
	for i in 2:                                   # the alley goose: stomp it for the rest
		pts.append(Vector2(12250 + i * 120, GY - 170))
	for i in 6:                                   # chase 2
		pts.append(Vector2(12800 + i * 100, GY - 60))
	for c in [[13600, 1], [13696, 2]]:
		pts.append(Vector2(c[0], GY - 96 * c[1] - 60))
	_arc(pts, 14115, GY - 170, 3, 80.0)           # gap 4
	for i in 3:
		pts.append(Vector2(15540 + i * 60, 370))
	for i in 4:
		pts.append(Vector2(15800 + i * 80, GY - 60))
	for i in 3:
		pts.append(Vector2(16300 + i * 110, 300 - (40 if i == 1 else 0)))
	for p in pts:
		_add_coin(p)
	total_coins = pts.size()
