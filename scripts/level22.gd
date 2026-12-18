extends "res://scripts/level.gd"
## Level 22 "اروند" - world 6 finale. Khorramshahr / Arvand palm groves. Everything of world 6:
##  1. palm-trunk chimneys (wall jump), irrigation canals that need jump + dash.
##  v0.11 (~30% longer): the date grove - a dash canal, a palm chimney between canals, a crow and
##     a goose by a stone well-head with a hidden cistern.
##  2. a river boat across the Arvand, a second, taller trunk chimney with the dates souvenir on top.
##  3. boss «گاومیش اروند»: the Arvand water buffalo paces the grove, scrapes (0.9 s telegraph), then
##     charges into the palm trunk and stands dazed; three stomps on its head and it wanders off.
##  4. the camper waits past the fallen trunk gate.


func _setup() -> void:
	GADGETS = [["belt", 2400, 4260, -130.0]]   # v0.16 second world mechanic (final coords, after the remix)
	LEVEL_END = 18500.0
	FAR_BG = "res://assets/bg/bg_far_arvand.webp"   # palm groves, canals, river boats at sunset
	FAR_Y = -60.0
	MID_TINT = Color(1, 1, 1, 0)
	START_TOAST = "مرحلهٔ ۲۲ — اروند. نخلستون‌ها... یه گاومیش منتظرته!"
	GOAL_SPRITE = "res://assets/sprites/goal_camper.png"
	HERO_SKIN = "suit"
	DASH = true
	WALL_JUMP = true
	PIT_WATER = true
	WALL_TEX = "res://assets/sprites/palm_trunk.png"
	BOSS_SCRIPT = "res://scripts/boss_ram.gd"
	BOSS_SKIN = "buffalo"
	BOSS_GATE_TEX = "res://assets/sprites/palm_trunk.png"
	HINTS = [[14400, "گاومیش! بذار بخوره به نخل، بعد بپر رو سرش"]]
	GROUND = [[0, 4300], [4700, 6300], [6520, 7400], [7800, 9600], [10000, 11000], [11450, 13800], [14020, 18500]]
	HANG_WALLS = [[1900, 2020, GY - 560, GY - 210], [5100, 5220, GY - 560, GY - 210], [12400, 12520, GY - 660, GY - 210]]
	STONE_WALLS = [[2220, 2340, GY - 560], [5420, 5540, GY - 560], [12720, 12840, GY - 660]]
	CHIMNEYS = [[2020, 2220, GY - 560], [5220, 5420, GY - 560], [12520, 12720, GY - 660]]
	BOATS = [[10920, 11430, 596, 2.2]]               # Arvand river boat (450 px)
	PILLARS = []
	PLATFORMS = [[8600, 440], [13300, 440]]
	CROWS = [[6600, 360], [8800, 360]]
	RAMS = []
	CRATES = [[1200, 1], [9000, 1], [9096, 2]]
	BRICKS = []
	COIN_BRICKS = [[1500, 360, 3], [10500, 360, 3]]
	SECRETS = [[8200, 360, 6], [13200, 360, 6]]
	GEESE = [[2900, 2600, 3200], [7100, 6950, 7300], [8400, 8100, 8500], [10300, 10150, 10500], [13000, 12900, 13400]]
	TEA = [Vector2(8600, 360)]
	PIPES = [[6700, 6]]
	PIPE_STYLE = "well"   # v0.11: a grove well-head with a hidden cistern
	SOUVENIR = [12780, GY - 740, "res://assets/sprites/souvenir_dates.png", "خرمای خوزستان"]
	CHECKPOINTS = [2500.0, 5600.0, 8800.0, 11500.0, 14200.0]
	BOSS = [14500.0, 16200.0]
	GOAL_X = 17700.0
	HOUSES = []
	BUSHES = [300, 4800, 6600, 7900, 10100, 11600, 17000]
	ROCKS = []
	WINDS = []
	CRUMBLES = []
	CARTS = []
	AWNINGS = []
	MUD = []
	GULLS = []
	FLARES = []
	CHASERS = []


func _build_coins() -> void:
	var pts: Array[Vector2] = []
	for i in 6:
		pts.append(Vector2(300 + i * 80, GY - 60))
	for i in 4:                                   # palm chimney 1
		pts.append(Vector2(2120, GY - 120 - i * 120))
	for i in 3:
		pts.append(Vector2(2250 + i * 40, GY - 600))
	for i in 4:
		pts.append(Vector2(2500 + i * 90, GY - 60))
	_arc(pts, 4500, GY - 240, 4, 90.0)            # v0.11 new dash canal
	for i in 4:                                   # palm chimney between the canals
		pts.append(Vector2(5320, GY - 120 - i * 120))
	for i in 3:
		pts.append(Vector2(5450 + i * 40, GY - 600))
	_arc(pts, 6410, GY - 170, 3, 80.0)            # new normal canal
	_arc(pts, 7600, GY - 240, 4, 90.0)            # canal 1 (dash)
	for i in 3:
		pts.append(Vector2(8560 + i * 40, 380))
	_arc(pts, 9800, GY - 240, 4, 90.0)            # canal 2 (dash)
	for i in 4:
		pts.append(Vector2(11050 + i * 100, GY - 130))   # boat
	for i in 4:
		pts.append(Vector2(11700 + i * 90, GY - 60))
	for i in 5:                                   # palm chimney 2
		pts.append(Vector2(12620, GY - 120 - i * 120))
	for i in 3:
		pts.append(Vector2(13260 + i * 40, 380))
	_arc(pts, 13910, GY - 170, 3, 80.0)
	for i in 8:                                   # boss grove floor
		pts.append(Vector2(14700 + i * 180, GY - 60))
	for i in 6:
		pts.append(Vector2(16500 + i * 90, GY - 60 - (60 if i in [2, 3] else 0)))
	for i in 4:
		pts.append(Vector2(17100 + i * 80, GY - 60))
	for p in pts:
		_add_coin(p)
	total_coins = pts.size()
