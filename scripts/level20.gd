extends "res://scripts/level.gd"
## Level 20 "شوشتر و دزفول" (world 6). New move: the WALL JUMP.
##  1. teach: a stone chimney (hanging wall + tall wall, safe floor between) with a popup.
##  2. test: the Shushtar falls - river gaps, a crow, then a taller chimney with coins up its shaft.
##  3. twist: a ram on the bank, then the old Dezful bridge: two 400 px dash gaps between the arches.
##  4. finale: a high ledge with the palm-leaf basket souvenir, then the Khavar truck.


func _setup() -> void:
	LEVEL_END = 14000.0
	FAR_BG = "res://assets/bg/bg_far_shushtar.jpg"   # water mills + falls, Dezful old bridge on the right
	FAR_Y = -60.0
	MID_TINT = Color(1, 1, 1, 0)
	START_TOAST = "مرحلهٔ ۲۰ — شوشتر و دزفول. از دیوارها بالا برو!"
	GOAL_SPRITE = "res://assets/sprites/goal_khavar.png"
	HERO_SKIN = "suit"
	DASH = true
	WALL_JUMP = true
	PIT_WATER = true
	HINTS = [[1750, "بپر توی دیوار، بعد دوباره بپر! (پرش از دیوار)"], [8000, "یادت هست؟ بپر، بعد دَش!"]]
	GROUND = [[0, 3400], [3620, 5200], [5420, 8200], [8600, 10000], [10220, 11400], [11800, 14000]]
	HANG_WALLS = [[1900, 2020, GY - 560, GY - 210], [6200, 6320, GY - 660, GY - 210]]
	STONE_WALLS = [[2220, 2340, GY - 560], [6520, 6640, GY - 660]]
	CHIMNEYS = [[2020, 2220, GY - 560], [6320, 6520, GY - 660]]   # shaft interiors (bot + smoke)
	PILLARS = []
	PLATFORMS = [[12450, 440], [12700, 300]]
	CROWS = [[4400, 360], [10800, 380, 200.0, true]]
	RAMS = [[6950, 6750, 7400]]
	CRATES = [[1300, 1], [4700, 1], [9300, 1], [9396, 2]]
	BRICKS = [[13050, 519], [13160, 519], [13160, 438]]   # decor ends before GOAL_X - 300
	COIN_BRICKS = [[900, 360, 3], [9800, 360, 3]]
	SECRETS = [[4000, 360, 6], [12000, 360, 6]]
	GEESE = [3000, [4300, 3900, 4600], [9000, 8800, 9200], [10600, 10400, 11000], 12300]
	TEA = [Vector2(6580, GY - 720)]
	PIPES = []
	SOUVENIR = [12700, 200, "res://assets/sprites/souvenir_basket.png", "زنبیل حصیری"]
	CHECKPOINTS = [2500.0, 3720.0, 5520.0, 7700.0, 8700.0, 11900.0]
	GOAL_X = 13600.0
	HOUSES = []
	BUSHES = [300, 3700, 5600, 8700, 11900]
	ROCKS = []
	WINDS = []
	CRUMBLES = []
	CARTS = []
	AWNINGS = []
	MUD = []
	BOATS = []
	GULLS = []


func _build_coins() -> void:
	var pts: Array[Vector2] = []
	for i in 5:
		pts.append(Vector2(300 + i * 70, GY - 60))
	for i in 4:                                   # chimney A: a column up the shaft
		pts.append(Vector2(2120, GY - 120 - i * 120))
	for i in 3:                                   # on top of the tall wall
		pts.append(Vector2(2250 + i * 40, GY - 600))
	_arc(pts, 3510, GY - 170, 3, 80.0)            # fall gap 1
	for i in 5:
		pts.append(Vector2(3800 + i * 90, GY - 60))
	_arc(pts, 5310, GY - 170, 3, 80.0)            # fall gap 2
	for i in 5:                                   # chimney B: a taller column
		pts.append(Vector2(6420, GY - 120 - i * 120))
	for i in 4:
		pts.append(Vector2(7100 + i * 90, GY - 60 - (90 if i in [1, 2] else 0)))
	_arc(pts, 8400, GY - 240, 4, 90.0)            # dash gap (bridge 1)
	for i in 5:
		pts.append(Vector2(8800 + i * 90, GY - 60))
	_arc(pts, 10110, GY - 170, 3, 80.0)           # normal gap between arches
	for i in 4:
		pts.append(Vector2(10500 + i * 100, GY - 60))
	_arc(pts, 11600, GY - 240, 4, 90.0)           # dash gap (bridge 2)
	for i in 3:
		pts.append(Vector2(12410 + i * 40, 380))
	for i in 3:
		pts.append(Vector2(12660 + i * 40, 240))
	for i in 4:
		pts.append(Vector2(13250 + i * 70, GY - 60))
	for p in pts:
		_add_coin(p)
	total_coins = pts.size()
