extends "res://scripts/level.gd"
## Level 31 "پاموکاله" (world 3: Turkey, 4th level). New idea: SLIDES - wet white travertine slopes.
## Climb the terraces like stairs, then slide down: no grip, the water pushes you, you can only jump.
##  1. teach: three low steps and one gentle slide onto safe flat ground.
##  2. test: a steeper slide with two geese waiting at the bottom - jump them at full speed.
##  3. twist: a slide that ends 300 px before a pit: keep the speed and take a long, high coin jump;
##     seagulls over the terraces.
##  4. finale: two big terraces in a row, the souvenir (dried figs of Aydin)
##     above the highest step, then the last slide to the khavar.


func _setup() -> void:
	CHASERS = [[13000, "goose", 28450, 31150]]   # v0.15 end-of-world climax: a goose stampede to the goal (start < remix cut, so trigger/stop are final coords)
	LEVEL_END = 16500.0
	FAR_BG = "res://assets/bg/bg_far_pamukkale.webp"
	FAR_Y = -60.0
	MID_TINT = Color(1, 1, 1, 0)
	GROUND_TINT = Color(1.0, 0.98, 0.92)
	START_TOAST = "مرحلهٔ ۳۱ — پاموکاله، سرسرهٔ سفید!"
	HINTS = [[1000, "از پله‌ها برو بالا، بعد سُر بخور!"], [4100, "پایین سرسره غازه! بپر"],
		[9000, "با سرعت سرسره از چاله بپر"]]
	GROUND = [[0, 3000], [3230, 6200], [6430, 9800], [10030, 13000], [13230, 16500]]
	STONE_WALLS = [[1200, 1400, 500], [1400, 1600, 400], [1600, 1800, 300],
		[3800, 4000, 480], [4000, 4200, 360],
		[8500, 8700, 480], [8700, 8900, 370], [8900, 9100, 260],
		[10800, 11000, 480], [11000, 11200, 370], [11200, 11400, 260],
		[13600, 13800, 480], [13800, 14000, 360], [14000, 14200, 240]]
	WALL_TEX = "res://assets/sprites/stone_block.png"
	SLIDES = [[1800, 300, 2600, 600], [4200, 360, 4900, 600], [9100, 260, 9500, 600],
		[11400, 260, 12300, 600], [14200, 240, 15000, 600]]
	GULLS = [[8000, 330, 200.0], [12000, 300, 220.0]]
	GEESE = [700, 3550, 5300, 5700, 7200, 10400, 12650, 13100, 15500]
	CROWS = []
	PILLARS = []
	PLATFORMS = []
	CRATES = []
	BRICKS = []
	COIN_BRICKS = [[5900, 360, 3], [10500, 360, 3]]
	SECRETS = [[2850, 360, 6], [12850, 360, 6]]
	TEA = [Vector2(7000, 540)]
	PIPES = []
	SOUVENIR = [14100, 130, "res://assets/sprites/souvenir_figs.png", "انجیر خشک آیدین"]
	CHECKPOINTS = [3330.0, 6530.0, 10130.0, 13330.0]
	GOAL_X = 16150.0
	GOAL_SPRITE = "res://assets/sprites/goal_khavar.png"
	HOUSES = []
	BUSHES = [300, 3400, 6600, 10200, 15800]
	ROCKS = []
	CRUMBLES = []
	CARTS = []
	AWNINGS = []
	MUD = []


func _build_coins() -> void:
	var pts: Array[Vector2] = []
	for i in 4:
		pts.append(Vector2(300 + i * 80, GY - 60))
	_arc(pts, 700, GY - 250, 3, 80.0)
	for w in STONE_WALLS:                         # one coin on every terrace step
		pts.append(Vector2((float(w[0]) + float(w[1])) / 2.0, float(w[2]) - 60))
	for sd in SLIDES:                             # a line down every slide
		for i in 4:
			var u := (i + 0.5) / 4.0
			pts.append(Vector2(lerpf(float(sd[0]), float(sd[2]), u), lerpf(float(sd[1]), float(sd[3]), u) - 70))
	for k in GROUND.size() - 1:
		var a: float = GROUND[k][1]
		var b: float = GROUND[k + 1][0]
		_arc(pts, (a + b) / 2.0, GY - 170, 3, 80.0)
	_arc(pts, 5300, GY - 250, 3, 80.0)
	_arc(pts, 5700, GY - 250, 3, 80.0)
	for i in 4:
		pts.append(Vector2(6600 + i * 120, GY - 60))
	for i in 5:                                   # the long high jump after the twist slide
		pts.append(Vector2(9700 + i * 110, GY - 220 - (40 if i == 2 else 0)))
	_arc(pts, 12650, GY - 250, 3, 80.0)
	for i in 4:
		pts.append(Vector2(15200 + i * 120, GY - 60))
	for i in 3:
		pts.append(Vector2(15900 + i * 90, GY - 60))
	for p in pts:
		_add_coin(p)
	total_coins = pts.size()
