extends "res://scripts/level.gd"
## Level 39 "گرمای ظهر و آب" (world 9: Kerman, 4th level; the cliff village of Meymand at noon). New
## idea: THIRST - a water bar like the breath bar. It drains in the sun, much slower in the shade of
## a reed awning or a palm grove; a canteen fills it at once, a spring fills it while you stand in it.
## Empty = one heart.
##  1. teach: a spring right at the start, a canteen on the path, the first shade.
##  2. test: canteens a little off the path (a hop up), shades between them.
##  3. twist: a long dry stretch where the canteen sits on a ledge and scorpions hide in the shade:
##     go from shade to shade, or climb for the water.
##  4. finale: a spring, the qanat shaft (secret gallery), the climb to the souvenir (ghavoot) in the
##     full sun, then (v0.11.1) the world's boss in a yard - the cross caravan camel (boss_ram.gd skin
##     "camel", three stomps on its hump, the gate drops; a spring before it, an awning in it) - and the camper.


func _setup() -> void:
	LEVEL_END = 19300.0   # v0.11.1: +2500 for the boss yard
	FAR_BG = "res://assets/bg/bg_far_meymand.webp"
	FAR_Y = -60.0
	MID_TINT = Color(1, 1, 1, 0)
	GROUND_TEX = "res://assets/sprites/ground_sand.png"
	SOIL_COLOR = Color(0.5, 0.36, 0.22)
	START_TOAST = "مرحلهٔ ۳۹ — گرمای ظهر! آب یادت نره"
	THIRST = true
	HINTS = [[400, "نوار آب رو ببین! تو آفتاب زود تشنه میشی"],
		[850, "چشمه! وایسا توش تا آب پر بشه"],
		[1900, "زیر سایه آب دیرتر تموم میشه"],
		[7300, "تا چشمهٔ بعدی راه زیاده! از سایه به سایه برو، یا قمقمهٔ اون بالا رو بگیر"]]
	GROUND = [[0, 3000], [3240, 5600], [5840, 8400], [8640, 11000], [11240, 13600], [13840, 19300]]
	SPRINGS = [900, 5000, 11700, 15300, 16250]   # v0.11.1: a spring right before the boss yard
	CANTEENS = [[2600, 510], [4500, 380], [6450, 260], [9800, 260], [13050, 510]]
	SHADES = [[2000, 2450], [3700, 4200], [6800, 7300], [8000, 8350], [8800, 9300], [10150, 10650], [12200, 12700], [14000, 14350], [17000, 17400]]
	ALIEN_TEX = "res://assets/sprites/scorpion.png"
	ALIEN_HOP = false
	ALIEN_STOMP = false
	ALIENS = [[4000, 3750, 4250], [7050, 6850, 7300], [9050, 8850, 9300], [10400, 10200, 10650], [15900, 15500, 16200]]
	GEESE = [[1500, 1200, 1800], [12000, 11700, 12500]]
	GULLS = []
	PILLARS = []
	WALL_TEX = "res://assets/sprites/stone_block.png"
	PLATFORMS = [[4500, 450], [6200, 430], [6450, 320], [9550, 430], [9800, 320], [14400, 430], [14700, 300], [15000, 180]]
	CROWS = []
	CRATE_TEX = "res://assets/sprites/crate.png"
	CRATES = [[700, 1], [7700, 1], [12400, 1], [16000, 1], [16096, 2]]
	BRICKS = []
	COIN_BRICKS = [[3500, 360, 3], [11500, 360, 3]]
	SECRETS = [[2300, 360, 5], [10900, 360, 5]]
	PIPES = [[12900, 10]]
	PIPE_STYLE = "qanat"
	TEA = [Vector2(8200, 300)]
	SOUVENIR = [15000, 100, "res://assets/sprites/souvenir_ghavoot.png", "قاووت کرمونی"]
	CHECKPOINTS = [2800.0, 5400.0, 8100.0, 10800.0, 13900.0]
	# v0.11.1 boss of the Kerman world: the cross caravan camel (boss_ram.gd, skin "camel": ambles,
	# stamps and snorts 0.9 s, gallops across the yard; three stomps on its hump). A spring just before
	# the yard and a reed awning in it keep the water bar up during the fight.
	BOSS = [16500.0, 17900.0]
	BOSS_SCRIPT = "res://scripts/boss_ram.gd"
	BOSS_SKIN = "camel"
	BOSS_GATE_TEX = "res://assets/sprites/stone_block.png"
	GOAL_X = 18950.0
	HOUSES = []
	BUSHES = [300, 3300, 8700, 13950]
	ROCKS = []
	WINDS = []
	CRUMBLES = []
	CARTS = []
	AWNINGS = []
	MUD = []


func _build_coins() -> void:
	var pts: Array[Vector2] = []
	for i in 6:
		pts.append(Vector2(300 + i * 70, GY - 60))
	pts.append(Vector2(700, GY - 96 - 60))
	for i in 4:
		pts.append(Vector2(1100 + i * 80, GY - 60))
	for i in 4:   # through the first shade
		pts.append(Vector2(2050 + i * 100, GY - 60))
	for k in GROUND.size() - 1:   # a hop arc over every pit
		var a: float = GROUND[k][1]
		var b: float = GROUND[k + 1][0]
		_arc(pts, (a + b) / 2.0, GY - 170, 3, 80.0)
	for i in 3:
		pts.append(Vector2(4430 + i * 70, 390))
	for i in 4:
		pts.append(Vector2(4700 + i * 80, GY - 60))
	for i in 3:
		pts.append(Vector2(6130 + i * 70, 370))
	pts.append(Vector2(6400, 260))
	pts.append(Vector2(6500, 260))
	for i in 5:   # the long dry stretch, shade to shade
		pts.append(Vector2(6850 + i * 100, GY - 60))
	pts.append(Vector2(7700, GY - 96 - 60))
	for i in 4:
		pts.append(Vector2(8850 + i * 100, GY - 60))
	for i in 3:
		pts.append(Vector2(9480 + i * 70, 370))
	pts.append(Vector2(9750, 260))
	pts.append(Vector2(9850, 260))
	for i in 4:
		pts.append(Vector2(10200 + i * 100, GY - 60))
	pts.append(Vector2(12400, GY - 96 - 60))
	for i in 4:
		pts.append(Vector2(12250 + i * 100, GY - 60))
	for i in 3:   # up to the souvenir
		pts.append(Vector2(14330 + i * 70, 370))
	for i in 3:
		pts.append(Vector2(14630 + i * 70, 240))
	pts.append(Vector2(14930, 120))
	pts.append(Vector2(15070, 120))
	for i in 4:
		pts.append(Vector2(15400 + i * 80, GY - 60))
	pts.append(Vector2(16000, GY - 96 - 60))
	pts.append(Vector2(16096, GY - 192 - 60))
	for i in 3:
		pts.append(Vector2(16250 + i * 60, GY - 60))
	for p in pts:
		_add_coin(p)
	total_coins = pts.size()
