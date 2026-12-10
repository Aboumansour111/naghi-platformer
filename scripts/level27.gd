extends "res://scripts/level.gd"
## Level 27 "کویر لوت" (world 9: Kerman). New ideas: QUICKSAND and SCORPIONS, then a SAND STORM.
##  1. teach: a quicksand patch on safe flat ground with coins above it (keep hopping across).
##  2. test: scorpions - they sting from every side, even from above: jump OVER them, never on them.
##  3. twist: kaluts (tall sandstone blocks), quicksand right before a kalut, scorpions next to sand.
##  4. finale: a sand storm (head wind + only a circle of sight) with quicksand and a scorpion in it,
##     then a high ledge with the pistachio souvenir and the camper.


func _setup() -> void:
	LEVEL_END = 12500.0
	FAR_BG = "res://assets/bg/bg_far_lut.jpg"
	FAR_Y = -60.0
	MID_TINT = Color(1, 1, 1, 0)
	GROUND_TEX = "res://assets/sprites/ground_sand.png"
	SOIL_COLOR = Color(0.55, 0.4, 0.22)
	START_TOAST = "مرحلهٔ ۲۷ — کویر لوت. داغِ داغ!"
	HINTS = [[650, "شن روان! تند تند بپر وگرنه فرو میری"], [1450, "عقرب رو له نکن! از روش بپر"],
		[7550, "توفان شن! جلوتو نمی‌بینی، آروم برو"]]
	GROUND = [[0, 2400], [2630, 4800], [5030, 7400], [7630, 9800], [10030, 12500]]
	QUICKSAND = [[900, 1300], [3200, 3650], [5600, 6000], [8250, 8650], [10800, 11150]]
	ALIEN_TEX = "res://assets/sprites/scorpion.png"
	ALIEN_HOP = false
	ALIEN_STOMP = false
	ALIENS = [[1850, 1550, 2200], [4250, 3950, 4600], [6550, 6250, 6950], [9250, 8950, 9600], [11650, 11400, 12000]]
	WALL_TEX = "res://assets/sprites/stone_block.png"
	STONE_WALLS = [[3750, 3850, 408], [7100, 7200, 312]]
	WINDS = [[7700, 9750, -150.0, 5.0, 0.0]]
	FOG = [[7700, 9750]]
	GEESE = []
	GULLS = [[2000, 330, 200.0]]
	PILLARS = []
	PLATFORMS = [[4450, 430], [10480, 420], [10760, 290]]
	CROWS = []
	CRATES = []
	BRICKS = []
	COIN_BRICKS = [[1500, 360, 3], [5300, 360, 3]]
	SECRETS = [[2900, 360, 6], [11400, 360, 6]]
	TEA = [Vector2(4450, 370)]
	PIPES = []
	SOUVENIR = [10760, 200, "res://assets/sprites/souvenir_pistachio.png", "پستهٔ رفسنجان"]
	CHECKPOINTS = [2730.0, 5130.0, 7730.0, 10130.0]
	GOAL_X = 12150.0
	HOUSES = []
	BUSHES = []
	ROCKS = []
	CRUMBLES = []
	CARTS = []
	AWNINGS = []
	MUD = []


func _build_coins() -> void:
	var pts: Array[Vector2] = []
	for i in 5:
		pts.append(Vector2(300 + i * 70, GY - 60))
	for i in 5:                                   # over the first quicksand: hop, hop
		pts.append(Vector2(900 + i * 100, GY - 150 - (50 if i % 2 == 1 else 0)))
	_arc(pts, 1850, GY - 260, 3, 80.0)            # over the first scorpion
	for k in GROUND.size() - 1:
		var a: float = GROUND[k][1]
		var b: float = GROUND[k + 1][0]
		_arc(pts, (a + b) / 2.0, GY - 170, 3, 80.0)
	for i in 5:
		pts.append(Vector2(3200 + i * 110, GY - 150))
	pts.append(Vector2(3800, 408 - 60))            # on top of the kalut
	for i in 3:
		pts.append(Vector2(4390 + i * 60, 370))
	for i in 4:
		pts.append(Vector2(5600 + i * 110, GY - 150))
	_arc(pts, 6550, GY - 260, 3, 80.0)
	pts.append(Vector2(7150, 312 - 60))
	for i in 8:                                   # inside the storm
		pts.append(Vector2(7800 + i * 230, GY - 60 - (90 if i % 3 == 1 else 0)))
	_arc(pts, 9250, GY - 260, 3, 80.0)
	for i in 3:
		pts.append(Vector2(10420 + i * 60, 360))
	for i in 3:
		pts.append(Vector2(10700 + i * 60, 230))
	for i in 4:
		pts.append(Vector2(10820 + i * 100, GY - 150))
	_arc(pts, 11650, GY - 260, 3, 80.0)
	for i in 4:
		pts.append(Vector2(11850 + i * 70, GY - 60))
	for p in pts:
		_add_coin(p)
	total_coins = pts.size()
