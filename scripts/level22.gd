extends "res://scripts/level.gd"
## Level 22 "اروند" - world 6 finale. Khorramshahr / Arvand palm groves. Everything of world 6:
##  1. palm-trunk chimneys (wall jump), irrigation canals that need jump + dash.
##  2. a river boat across the Arvand, a second, taller trunk chimney with the dates souvenir on top.
##  3. boss «گاومیش اروند»: the Arvand water buffalo paces the grove, scrapes (0.9 s telegraph), then
##     charges into the palm trunk and stands dazed; three stomps on its head and it wanders off.
##  4. the camper waits past the fallen trunk gate.


func _setup() -> void:
	LEVEL_END = 14500.0
	FAR_BG = "res://assets/bg/bg_far_arvand.jpg"   # palm groves, canals, river boats at sunset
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
	HINTS = [[10400, "گاومیش! بذار بخوره به نخل، بعد بپر رو سرش"]]
	GROUND = [[0, 3400], [3800, 5600], [6000, 7000], [7450, 9800], [10020, 14500]]
	HANG_WALLS = [[1900, 2020, GY - 560, GY - 210], [8400, 8520, GY - 660, GY - 210]]
	STONE_WALLS = [[2220, 2340, GY - 560], [8720, 8840, GY - 660]]
	CHIMNEYS = [[2020, 2220, GY - 560], [8520, 8720, GY - 660]]
	BOATS = [[6920, 7430, 596, 2.2]]               # Arvand river boat (450 px)
	PILLARS = []
	PLATFORMS = [[4600, 440], [9300, 440]]
	CROWS = [[4800, 360]]
	RAMS = []
	CRATES = [[1200, 1], [5000, 1], [5096, 2]]
	BRICKS = []
	COIN_BRICKS = [[1500, 360, 3], [6500, 360, 3]]
	SECRETS = [[4200, 360, 6], [9200, 360, 6]]
	GEESE = [[2900, 2600, 3200], [4400, 4100, 4500], [6300, 6150, 6500], [9000, 8900, 9400]]
	TEA = [Vector2(4600, 360)]
	PIPES = []
	SOUVENIR = [8780, GY - 740, "res://assets/sprites/souvenir_dates.png", "خرمای خوزستان"]
	CHECKPOINTS = [2500.0, 3900.0, 6100.0, 7550.0, 10200.0]
	BOSS = [10500.0, 12200.0]
	GOAL_X = 13700.0
	HOUSES = []
	BUSHES = [300, 3900, 6100, 7600, 13000]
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
	_arc(pts, 3600, GY - 240, 4, 90.0)            # canal 1 (dash)
	for i in 3:
		pts.append(Vector2(4560 + i * 40, 380))
	_arc(pts, 5800, GY - 240, 4, 90.0)            # canal 2 (dash)
	for i in 4:
		pts.append(Vector2(7050 + i * 100, GY - 130))   # boat
	for i in 4:
		pts.append(Vector2(7700 + i * 90, GY - 60))
	for i in 5:                                   # palm chimney 2
		pts.append(Vector2(8620, GY - 120 - i * 120))
	for i in 3:
		pts.append(Vector2(9260 + i * 40, 380))
	_arc(pts, 9910, GY - 170, 3, 80.0)
	for i in 8:                                   # boss grove floor
		pts.append(Vector2(10700 + i * 180, GY - 60))
	for i in 6:
		pts.append(Vector2(12500 + i * 90, GY - 60 - (60 if i in [2, 3] else 0)))
	for i in 4:
		pts.append(Vector2(13100 + i * 80, GY - 60))
	for p in pts:
		_add_coin(p)
	total_coins = pts.size()
