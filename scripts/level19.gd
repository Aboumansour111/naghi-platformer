extends "res://scripts/level.gd"
## Level 19 "اهواز" (world 6: Khuzestan). Naghi in his suit along the Karun. New move: the DASH.
##  1. teach: a dash button popup and a low coin line on long safe ground (dash through it).
##  2. test: the first gap over the river that a jump alone cannot cross (400 px): jump, then dash.
##  3. twist: a motor-boat ferry, gulls over the quay, a dash gap under a gull, geese on the bank.
##  4. finale: a high dash route to the hidden souvenir (Ahvaz falafel), a cellar pipe, the Paykan.
## Gaps: normal ones 210-230 px; DASH gaps 400 px (a plain jump reaches ~325 px; jump + dash ~520).


func _setup() -> void:
	LEVEL_END = 13000.0
	FAR_BG = "res://assets/bg/bg_far_ahvaz.jpg"   # Karun: white suspension bridge + old black steel bridge
	FAR_Y = -60.0
	MID_TINT = Color(1, 1, 1, 0)
	START_TOAST = "مرحلهٔ ۱۹ — اهواز. کنار کارون بدو!"
	GOAL_SPRITE = "res://assets/sprites/goal_paykan.png"
	HERO_SKIN = "suit"
	DASH = true
	WALL_JUMP = false
	PIT_WATER = true
	HINTS = [[700, "دکمهٔ نارنجی = دَش! یه جهش کوتاه"], [3150, "بپر، بعد تو هوا دَش بزن!"]]
	GROUND = [[0, 2400], [2620, 3500], [3900, 5300], [5750, 7200], [7600, 8900], [9120, 10400], [10800, 13000]]
	BOATS = [[5200, 5770, 596, 2.3]]               # motor boat over the wide river 3 (450 px)
	GULLS = [[4500, 330, 200.0], [8200, 320, 200.0], [11400, 330, 220.0]]
	PILLARS = []
	PLATFORMS = [[6300, 440], [6620, 320], [11600, 300]]
	CROWS = []
	CRATES = [[1900, 1], [4500, 1], [4596, 2], [9600, 1], [12000, 1]]
	BRICKS = [[12100, 519], [12210, 519], [12210, 438]]   # decor ends before GOAL_X - 300
	COIN_BRICKS = [[1500, 360, 3], [8300, 360, 3]]
	SECRETS = [[4200, 360, 6], [9800, 360, 6]]
	GEESE = [[2100, 1980, 2330], 3000, [4900, 4700, 5230], 6800, [8500, 8000, 8830], [9300, 9200, 9550], [11200, 10950, 11500]]
	TEA = [Vector2(6620, 260)]
	PIPES = [[10000, 20]]
	SOUVENIR = [11700, 200, "res://assets/sprites/souvenir_falafel.png", "فلافل اهوازی"]
	CHECKPOINTS = [2720.0, 4000.0, 5850.0, 7700.0, 10900.0]
	GOAL_X = 12650.0
	HOUSES = []
	BUSHES = [300, 2800, 6000, 7900, 11000]
	ROCKS = []
	WINDS = []
	CRUMBLES = []
	CARTS = []
	AWNINGS = []
	MUD = []


func _build_coins() -> void:
	var pts: Array[Vector2] = []
	for i in 5:
		pts.append(Vector2(300 + i * 70, GY - 60))
	for i in 6:                                   # dash teach: a low tight line you blast through
		pts.append(Vector2(900 + i * 40, GY - 40))
	_arc(pts, 2510, GY - 170, 3, 80.0)            # gap 1 (normal)
	for i in 5:                                   # dash gap 2: rise, then a flat line = the dash
		pts.append(Vector2(3540 + i * 80, GY - 240 + (40 if i == 0 else 0)))
	for c in [[4500, 1], [4596, 2]]:
		pts.append(Vector2(c[0], GY - 96 * c[1] - 60))
	for i in 4:                                   # boat ferry
		pts.append(Vector2(5350 + i * 100, GY - 130))
	for i in 3:                                   # platforms up to the tea
		pts.append(Vector2(6260 + i * 50, 380))
	for i in 3:
		pts.append(Vector2(6580 + i * 50, 260))
	_arc(pts, 7400, GY - 240, 4, 90.0)            # dash gap 4
	for i in 4:                                   # under the gull
		pts.append(Vector2(8000 + i * 100, GY - 60))
	for i in 6:                                   # second low dash line on the bank before the pipe
		pts.append(Vector2(9300 + i * 40, GY - 40))
	for i in 3:
		pts.append(Vector2(12350 + i * 70, GY - 60))
	_arc(pts, 9010, GY - 170, 3, 80.0)            # gap 5 (normal)
	_arc(pts, 10600, GY - 240, 4, 90.0)           # dash gap 6
	for i in 3:                                   # high shelf to the souvenir
		pts.append(Vector2(11540 + i * 60, 240))
	for i in 3:
		pts.append(Vector2(12650 - 400 + i * 110, 300 - (40 if i == 1 else 0)))
	for p in pts:
		_add_coin(p)
	total_coins = pts.size()
