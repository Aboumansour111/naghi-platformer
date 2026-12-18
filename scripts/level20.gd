extends "res://scripts/level.gd"
## Level 20 "شوشتر و دزفول" (world 6). New move: the WALL JUMP.
##  1. teach: a stone chimney (hanging wall + tall wall, safe floor between) with a popup.
##  2. test: the Shushtar falls - river gaps, a crow, then a taller chimney with coins up its shaft.
##  3. twist: a ram on the bank, then the old Dezful bridge: two 400 px dash gaps between the arches.
##  v0.11 (~30% longer): the mill race - a third chimney, then wall jump and dash together: a 400 px
##     dash gap, a crow, a goose on the bank, a normal gap and a mill-yard well.
##  4. finale: a high ledge with the palm-leaf basket souvenir, then the Khavar truck.


func _setup() -> void:
	GADGETS = [["belt", 6700, 7900, 140.0]]   # v0.16 second world mechanic (final coords, after the remix)
	LEVEL_END = 18000.0
	FAR_BG = "res://assets/bg/bg_far_shushtar.webp"   # water mills + falls, Dezful old bridge on the right
	FAR_Y = -60.0
	MID_TINT = Color(1, 1, 1, 0)
	START_TOAST = "مرحلهٔ ۲۰ — شوشتر و دزفول. از دیوارها بالا برو!"
	GOAL_SPRITE = "res://assets/sprites/goal_khavar.png"
	HERO_SKIN = "suit"
	DASH = true
	WALL_JUMP = true
	PIT_WATER = true
	HINTS = [[1750, "بپر توی دیوار، بعد دوباره بپر! (پرش از دیوار)"], [12000, "یادت هست؟ بپر، بعد دَش!"]]
	GROUND = [[0, 3400], [3620, 5200], [5420, 9400], [9800, 10600], [10820, 12200], [12600, 14000], [14220, 15400], [15800, 18000]]
	HANG_WALLS = [[1900, 2020, GY - 560, GY - 210], [6200, 6320, GY - 660, GY - 210], [8300, 8420, GY - 560, GY - 210]]
	STONE_WALLS = [[2220, 2340, GY - 560], [6520, 6640, GY - 660], [8620, 8740, GY - 560]]
	CHIMNEYS = [[2020, 2220, GY - 560], [6320, 6520, GY - 660], [8420, 8620, GY - 560]]   # shaft interiors (bot + smoke)
	PILLARS = []
	PLATFORMS = [[16450, 440], [16700, 300]]
	CROWS = [[4400, 360], [9900, 380], [14800, 380, 200.0, true]]
	RAMS = [[6950, 6750, 7400]]
	CRATES = [[1300, 1], [4700, 1], [13300, 1], [13396, 2]]
	BRICKS = [[17050, 519], [17160, 519], [17160, 438]]   # decor ends before GOAL_X - 300
	COIN_BRICKS = [[900, 360, 3], [13800, 360, 3]]
	SECRETS = [[4000, 360, 6], [16000, 360, 6]]
	GEESE = [3000, [4300, 3900, 4600], [10000, 9650, 10400], [13000, 12800, 13200], [14600, 14400, 15000], 16300]
	TEA = [Vector2(6580, GY - 720)]
	PIPES = [[11300, 6]]
	PIPE_STYLE = "well"   # v0.11: a mill-yard well with a hidden cistern
	SOUVENIR = [16700, 200, "res://assets/sprites/souvenir_basket.png", "زنبیل حصیری"]
	CHECKPOINTS = [2500.0, 5520.0, 8150.0, 10900.0, 13600.0, 16300.0]
	GOAL_X = 17600.0
	HOUSES = []
	BUSHES = [300, 3700, 5600, 12700, 15900]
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
	for i in 4:                                   # v0.11 chimney C
		pts.append(Vector2(8520, GY - 120 - i * 120))
	for i in 3:
		pts.append(Vector2(8650 + i * 40, GY - 600))
	_arc(pts, 9600, GY - 240, 4, 90.0)            # new dash gap
	_arc(pts, 10710, GY - 170, 3, 80.0)           # new normal gap
	_arc(pts, 12400, GY - 240, 4, 90.0)            # dash gap (bridge 1)
	for i in 5:
		pts.append(Vector2(12800 + i * 90, GY - 60))
	_arc(pts, 14110, GY - 170, 3, 80.0)           # normal gap between arches
	for i in 4:
		pts.append(Vector2(14500 + i * 100, GY - 60))
	_arc(pts, 15600, GY - 240, 4, 90.0)           # dash gap (bridge 2)
	for i in 3:
		pts.append(Vector2(16410 + i * 40, 380))
	for i in 3:
		pts.append(Vector2(16660 + i * 40, 240))
	for i in 4:
		pts.append(Vector2(17250 + i * 70, GY - 60))
	for p in pts:
		_add_coin(p)
	total_coins = pts.size()
