extends "res://scripts/level.gd"
## Level 34 "جزر و مد قشم" (world 7: Hormozgan, 3rd level; Qeshm island: Valley of Stars rocks,
## tidal flats, Hara mangroves, lenj boats). New idea: the TIDE (TIDES) - the sea in each bay rises
## and falls. At low water the sandbars are dry paths; at high water they are under water (swim,
## watch the air) and the flood lifts rafts (and swimmers) up to high ledges. The foam line flashes
## and froths for 2 s before the flood comes back.
##  1. teach: a shallow lagoon, nothing that hurts: walk the bars at low water or swim at high
##     water; a raft on a bar rises with the flood to a ledge of coins.
##  2. test: a wide bay under a rock arch (Chahkooh-style canyon): at low water you run under it on
##     the sand; at high water the arch is flooded to its roof - no air (one bubble). Wait, then run.
##  3. twist: a bay with jellyfish in the channels, urchins on the bars and a surface current pushing
##     back (level 24); at high water a raft lifts you to a dry high road of ledges over it all.
##  4. finale: the old lenj hatch (secret hold), a short happy bay where the flood lifts a raft to the
##     souvenir (a jar of mahyaveh), then the camper bus.


func _setup() -> void:
	GADGETS = [["crab", 950, 2400, 480.0]]   # v0.16 second world mechanic (final coords, after the remix)
	LEVEL_END = 16800.0
	FAR_BG = "res://assets/bg/bg_far_qeshm.webp"
	FAR_Y = -60.0
	MID_TINT = Color(1, 1, 1, 0)
	START_TOAST = "مرحلهٔ ۳۴ — جزر و مد قشم!"
	HINTS = [[2250, "جزر و مد! آب تالاب میره پایین و میاد بالا"],
		[3150, "مد که بیاد، کَلَک چوبی می‌برتت بالا!"],
		[5450, "زیر صخره موقع مد هوا نیست! صبر کن آب بره پایین، بعد بدو"],
		[8950, "عروس دریایی تو آب‌راهه‌ها! موقع مد، کلک می‌برتت بالا"],
		[13000, "یه کلک دیگه... اون بالا چیه؟"]]
	GROUND = [[0, 2700], [4100, 5900], [8700, 9400], [12200, 13300], [14500, 16800]]
	SEA = [[2700, 4100], [5900, 8700], [9400, 12200], [13300, 14500]]
	# [x0, x1, low-water y, high-water y, period, phase]
	TIDES = [[2700, 4100, 1000, 650, 14.0, 6.0],
		[5900, 8700, 1000, 640, 20.0, 4.0],
		[9400, 12200, 1000, 640, 18.0, 2.0],
		[13300, 14500, 1000, 650, 12.0, 0.0]]
	SANDBARS = [
		# lagoon: three bars and a step up to the far quay
		[2760, 3050, 900], [3250, 3560, 880], [3760, 3900, 900], [3900, 4100, 790],
		# arch bay: a long bar under the rock arch, then steps up
		[5900, 6120, 950], [6200, 8200, 950], [8200, 8480, 870], [8480, 8700, 790],
		# jelly bay: bars between channels
		[9400, 9700, 900], [9880, 10220, 880], [10400, 10740, 900], [10920, 11260, 880],
		[11440, 11800, 900], [11800, 12000, 860], [12000, 12200, 790],
		# finale bay
		[13360, 13980, 880], [14180, 14320, 880], [14320, 14500, 790]]
	FLOATS = [[3420, 880], [9560, 900], [13700, 880]]
	WALL_TEX = "res://assets/sprites/stone_block.png"
	HANG_WALLS = [[6400, 8150, 300, 720]]   # the rock arch: flooded to its roof at high water
	PLATFORMS = [[3420, 420],
		[9860, 420], [10200, 400], [10540, 420], [10880, 400], [11220, 420], [11560, 400], [11900, 420],
		[13940, 410]]
	AIR_BUBBLES = [[7250, 830]]
	JELLIES = [[9790, 1090, 45, 2.6], [10310, 1100, 45, 3.0], [10830, 1090, 45, 2.4], [11350, 1100, 45, 2.8]]
	URCHINS = [10100, 11000, 11600]
	CURRENTS = [[9400, 12200, 640, 820, -130.0]]
	GULLS = [[15800, 330, 220.0]]
	GEESE = [1200, [5000, 4400, 5400], 12500, 15200, 16000]
	CROWS = []
	PILLARS = []
	CRATES = [[800, 1], [4700, 1], [15500, 1], [15596, 2]]
	BRICKS = []
	COIN_BRICKS = [[4900, 360, 3], [16100, 360, 3]]
	SECRETS = [[1700, 360, 5], [12550, 360, 5]]
	PIPES = [[12900, 10]]
	PIPE_STYLE = "lenj"
	TEA = [Vector2(9000, 420)]
	SOUVENIR = [13940, 300, "res://assets/sprites/souvenir_mahyaveh.png", "مهیاوهٔ هرمزگان"]
	CHECKPOINTS = [2550.0, 5500.0, 8800.0, 12300.0, 14700.0]
	GOAL_X = 16450.0
	HOUSES = []
	BUSHES = [400, 2300, 4300, 5700, 9100, 12350, 14900, 16300]
	ROCKS = []
	WINDS = []
	CRUMBLES = []
	CARTS = []
	AWNINGS = []
	MUD = []


func _build_coins() -> void:
	var pts: Array[Vector2] = []
	for i in 4:
		pts.append(Vector2(300 + i * 80, GY - 60))
	pts.append(Vector2(800, GY - 96 - 60))
	_arc(pts, 1250, GY - 250, 3, 80.0)
	for i in 3:
		pts.append(Vector2(2000 + i * 90, GY - 60))
	# lagoon: on the bars (low water) ...
	for i in 2:
		pts.append(Vector2(2820 + i * 90, 840))
	for i in 2:
		pts.append(Vector2(3320 + i * 90, 820))
	# ... under the surface (high water), and on the raft's ledge
	for i in 2:
		pts.append(Vector2(3100 + i * 200, 720))
	for i in 3:
		pts.append(Vector2(3360 + i * 60, 360))
	for i in 3:
		pts.append(Vector2(4250 + i * 90, GY - 60))
	pts.append(Vector2(4700, GY - 96 - 60))
	_arc(pts, 5250, GY - 250, 3, 80.0)
	# arch bay: a coin line on the sand under the arch (run it at low water)
	for i in 8:
		pts.append(Vector2(6500 + i * 210, 890))
	for i in 2:
		pts.append(Vector2(8300 + i * 90, 810))
	for i in 2:
		pts.append(Vector2(8850 + i * 90, GY - 60))
	# jelly bay: low road on the bars ...
	for i in 2:
		pts.append(Vector2(9950 + i * 100, 820))
	for i in 2:
		pts.append(Vector2(10470 + i * 100, 840))
	for i in 2:
		pts.append(Vector2(10990 + i * 100, 820))
	for i in 2:
		pts.append(Vector2(11500 + i * 100, 840))
	# ... high road on the ledges (reached from the raft at high water)
	for k in [9860, 10540, 11220, 11900]:
		for i in 2:
			pts.append(Vector2(k - 40 + i * 80, 360))
	for k in [10200, 10880, 11560]:
		pts.append(Vector2(k, 340))
	for i in 3:
		pts.append(Vector2(12350 + i * 80, GY - 60))
	# finale bay
	for i in 3:
		pts.append(Vector2(13450 + i * 90, 820))
	for i in 2:
		pts.append(Vector2(14140 + i * 80, 1120))   # low-water channel floor
	pts.append(Vector2(13850, 350))   # beside the souvenir
	pts.append(Vector2(14030, 350))
	# run to the camper
	for i in 3:
		pts.append(Vector2(14750 + i * 90, GY - 60))
	pts.append(Vector2(15500, GY - 96 - 60))
	pts.append(Vector2(15596, GY - 192 - 60))
	_arc(pts, 15900, GY - 250, 3, 80.0)
	for i in 2:
		pts.append(Vector2(16150 + i * 80, GY - 60))
	for p in pts:
		_add_coin(p)
	total_coins = pts.size()
