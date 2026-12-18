extends "res://scripts/level.gd"
## Level 15 "سبلان" (world 5: Azerbaijan). New ideas: ICE (slippery ground: you keep sliding, plan
## your stops) and the MOUNTAIN RAM (it scrapes the snow for 0.8 s, then charges along the ground:
## jump over it or land on its back).
##  1. teach: a long ice sheet on flat, safe ground with a coin line (feel the slide, nothing hurts);
##     then one ram alone on a wide snowfield with a coin arc that says "jump over it".
##  2. test: ice under a ram, ledges above as a way out; ice-block stacks.
##  3. twist: ice right after a pit landing + a ram + a crow; a coin brick over the ice.
##  v0.11 (~30% longer): the frozen pass - a ram patrols an ice sheet between two more gaps; the
##     ledge above is the calm way, an ice-block step and a crow lead on.
##  4. finale: the salt-white shore of Lake Urmia (backdrop cross-fades in), the hidden souvenir
##     (Sabalan honey) on a high ledge, a cellar pipe, a Paykan.


func _setup() -> void:
	HINTS = [[2700, "قندیل‌ها می‌ریزن! وقتی لرزید، تند رد شو"]]
	GADGETS = [["icicle", 3000, 4600, 450.0]]   # v0.16 second world mechanic (final coords, after the remix)
	LEVEL_END = 17400.0
	FAR_BG = "res://assets/bg/bg_far_sabalan.webp"   # Sabalan peak + crater lake, Kandovan cliff houses
	FAR_BG2 = [7700.0, "res://assets/bg/bg_far_urmia.webp"]   # then the salt-white shore of Lake Urmia
	MID_TINT = Color(1, 1, 1, 0)          # no green summer hills/trees layer in the snow
	FAR_Y = 0.0                           # keep Sabalan's summit crater lake in view
	START_TOAST = "مرحلهٔ ۱۵ — سبلان. یخه، لیز نخوری!"
	GOAL_SPRITE = "res://assets/sprites/goal_paykan.png"
	CRATE_TEX = "res://assets/sprites/ice_block.png"
	GROUND_TINT = Color(0.93, 0.95, 1.0)
	SNOW = true
	GROUND = [[0, 2700], [2930, 5100], [5330, 7600], [7830, 9900], [10130, 11700], [11930, 14100], [14330, 17400]]
	ICE = [[900, 1750], [5650, 6500], [8000, 8900], [10200, 11000], [15300, 15900]]
	RAMS = [[3900, 3500, 4550], [6300, 5600, 6900], [10600, 10250, 10950], [13500, 13150, 13950]]
	PILLARS = []
	PLATFORMS = [[5900, 430], [6250, 320], [10500, 430], [10800, 320], [15000, 430], [15250, 310], [15500, 190]]
	CRATES = [[2200, 1], [4700, 1], [4796, 2], [7200, 1], [12400, 1], [12496, 2]]
	BRICKS = [[16550, 519], [16660, 519], [16660, 438]]
	COIN_BRICKS = [[1300, 360, 3], [8450, 360, 3]]
	SECRETS = [[3300, 360, 6], [16000, 360, 6]]
	GEESE = [2450, 7400, 14600, [16300, 16100, 16450]]
	CROWS = [[8800, 380], [12900, 380]]
	TEA = [Vector2(6250, 260)]
	PIPES = [[14800, 6]]
	PIPE_STYLE = "well"   # v0.11: a snowy village well instead of the green pipe
	SOUVENIR = [15560, 110, "res://assets/sprites/souvenir_honey.png", "عسل سبلان"]
	CHECKPOINTS = [3050.0, 5550.0, 8300.0, 11300.0, 14450.0]
	GOAL_X = 17050.0
	HOUSES = []
	BUSHES = []


func _build_coins() -> void:
	var pts: Array[Vector2] = []
	for i in 5:
		pts.append(Vector2(300 + i * 80, GY - 60))
	for i in 8:                                   # ice teach: a coin line along the slide
		pts.append(Vector2(950 + i * 100, GY - 60))
	pts.append(Vector2(2200, GY - 96 - 60))
	_arc(pts, 2815, GY - 170, 3, 80.0)            # gap 1
	for i in 5:                                   # ram teach: arc = "jump over it"
		pts.append(Vector2(3600 + i * 70, GY - 150 - 60 * sin(i * PI / 4.0)))
	for c in [[4700, 1], [4796, 2]]:
		pts.append(Vector2(c[0], GY - 96 * c[1] - 60))
	_arc(pts, 5215, GY - 170, 3, 80.0)            # gap 2
	for i in 3:                                   # ledges over the ice ram
		pts.append(Vector2(5840 + i * 60, 370))
	for i in 3:
		pts.append(Vector2(6190 + i * 60, 200))
	for i in 4:
		pts.append(Vector2(5700 + i * 220, GY - 60))
	pts.append(Vector2(7200, GY - 96 - 60))
	_arc(pts, 7715, GY - 170, 3, 80.0)            # gap 3
	for i in 6:                                   # ice after the landing
		pts.append(Vector2(8050 + i * 140, GY - 60))
	_arc(pts, 9785, GY - 170, 3, 80.0)            # v0.11 new gap a
	for i in 3:                                   # the ram on the ice sheet
		pts.append(Vector2(10300 + i * 250, GY - 60))
	for i in 3:
		pts.append(Vector2(10740 + i * 60, 260))
	_arc(pts, 11815, GY - 170, 3, 80.0)           # new gap b
	for c in [[12400, 1], [12496, 2]]:
		pts.append(Vector2(c[0], GY - 96 * c[1] - 60))
	for i in 3:
		pts.append(Vector2(13350 + i * 70, GY - 200))
	_arc(pts, 14215, GY - 170, 3, 80.0)           # gap 4
	for i in 3:                                   # ledges to the honey
		pts.append(Vector2(14940 + i * 60, 370))
	for i in 3:
		pts.append(Vector2(15190 + i * 60, 250))
	for i in 5:                                   # last ice sheet
		pts.append(Vector2(15350 + i * 120, GY - 60))
	for i in 3:
		pts.append(Vector2(16700 + i * 110, 300 - (40 if i == 1 else 0)))
	for p in pts:
		_add_coin(p)
	total_coins = pts.size()
