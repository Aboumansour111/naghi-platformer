extends "res://scripts/level.gd"
## Level 40 "سی‌وسه‌پل" (world 10: Isfahan, 1st level; the Zayandeh-rud, Si-o-se-pol style arches,
## plane trees on the banks). World idea: the RIVER rises and falls (the tide engine, TIDES, as a
## river: the sluice upstream opens and shuts). At low water the river bed is a dry sandy road (the
## Zayandeh-rud is often dry); at high water it is full: swim (watch the air) or ride a raft up.
## New in this level: the BRIDGE - a long brick deck with arches over the bed (HANG_WALLS with the
## bridge_deck texture), with gaps in its gallery. At low water you run the bed under the arches; at
## high water the arches are flooded to their roof (breathe at the gallery gaps) and the deck top is a
## high road you reach by leaping out of the water.
##  1. teach: a calm shallow reach, nothing that hurts: walk the bars at low water or swim at high
##     water; a raft on a bar rises with the water to a ledge of coins.
##  2. test: the bridge reach: under the arches at low water, or over the deck at high water.
##  3. twist: a wide reach with the river current pushing back at high water and crows over the
##     high road of ledges a raft lifts you to.
##  4. finale: the well (secret cistern), a short reach where the water lifts a raft to the souvenir
##     (a tin of Isfahan gaz), then the camper.


func _setup() -> void:
	GADGETS = [["boost", 4700, 5000, 300.0]]   # v0.16 second world mechanic (final coords, after the remix)
	LEVEL_END = 17200.0
	FAR_BG = "res://assets/bg/bg_far_sioseh.webp"
	FAR_Y = -60.0
	MID_TINT = Color(1, 1, 1, 0)
	SEA_BG = "res://assets/bg/bg_river_under.webp"
	WATER_TOP = Color(0.35, 0.7, 0.6, 0.14)
	WATER_DEEP = Color(0.05, 0.22, 0.18, 0.42)
	SEA_SAND = Color(0.78, 0.66, 0.46)
	START_TOAST = "مرحلهٔ ۴۰ — زاینده‌رود! آب رودخونه میره و میاد"
	HINTS = [[2150, "آب رودخونه کم و زیاد میشه! کم که شد، کف رودخونه راهه"], [3150, "آب که بیاد بالا، کَلَک چوبی می‌برتت بالا!"], [4400, "کاشی فیروزه‌ای! پات بهش برسه پرت میشی جلو"], [5350, "پل! آب کم: از زیر طاق‌ها بدو. آب زیاد: بپر روی پل"], [9100, "آب زیاد که بشه، رودخونه هُلت میده! کلک می‌برتت بالا"], [13100, "یه کلک دیگه... اون بالا چیه؟"]]
	GROUND = [[0, 2600], [3900, 5600], [8600, 9400], [11800, 13400], [14600, 17200]]
	SEA = [[2600, 3900], [5600, 8600], [9400, 11800], [13400, 14600]]
	# [x0, x1, low-water y, high-water y, period, phase]
	TIDES = [[2600, 3900, 1000, 650, 14.0, 6.0],
		[5600, 8600, 1000, 640, 20.0, 4.0],
		[9400, 11800, 1000, 640, 18.0, 2.0],
		[13400, 14600, 1000, 650, 12.0, 0.0]]
	SANDBARS = [
		# shallow reach: three bars and a step up to the far bank
		[2660, 2950, 900], [3150, 3460, 880], [3660, 3800, 900], [3800, 3900, 790],
		# bridge reach: the dry bed under the arches, then steps up
		[5600, 5820, 950], [5900, 7900, 950], [7900, 8180, 870], [8180, 8600, 790],
		# current reach: bars between channels
		[9400, 9700, 900], [9880, 10220, 880], [10400, 10740, 900], [10920, 11260, 880],
		[11440, 11600, 900], [11600, 11800, 790],
		# finale reach
		[13460, 14080, 880], [14280, 14420, 880], [14420, 14600, 790]]
	FLOATS = [[3320, 880], [9560, 900], [13800, 880]]
	WALL_TEX = "res://assets/sprites/bridge_deck.png"
	# the bridge deck: four brick spans, gallery gaps between them (air at high water)
	HANG_WALLS = [[6100, 6460, 580, 740], [6560, 6920, 580, 740], [7020, 7380, 580, 740], [7480, 7720, 580, 740]]
	PLATFORMS = [[3320, 420],
		[9860, 420], [10200, 400], [10540, 420], [10880, 400], [11220, 420], [11560, 400],
		[14040, 410]]
	AIR_BUBBLES = []
	JELLIES = []
	URCHINS = []
	CURRENTS = [[9400, 11800, 640, 820, -130.0]]
	CROWS = [[10400, 300], [11100, 300]]
	GULLS = []
	GEESE = [1200, [4900, 4300, 5300], 13000, 15200, 16500]
	PILLARS = []
	CRATES = [[800, 1], [4600, 1], [15700, 1], [15796, 2]]
	BRICKS = []
	COIN_BRICKS = [[4800, 360, 3], [16300, 360, 3]]
	SECRETS = [[1700, 360, 5], [12500, 360, 5]]
	PIPES = [[12950, 8]]
	PIPE_STYLE = "well"
	TEA = [Vector2(9000, 420)]
	SOUVENIR = [14040, 300, "res://assets/sprites/souvenir_gaz.png", "گز اصفهان"]
	CHECKPOINTS = [2500.0, 5500.0, 8700.0, 11900.0, 14800.0]
	GOAL_X = 16850.0
	HOUSES = []
	BUSHES = [400, 2300, 4200, 5400, 9000, 12000, 13300, 14900, 16200]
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
	for i in 2:
		pts.append(Vector2(1950 + i * 90, GY - 60))
	# shallow reach: on the bars (low water) ...
	for i in 2:
		pts.append(Vector2(2720 + i * 90, 840))
	for i in 2:
		pts.append(Vector2(3220 + i * 90, 820))
	# ... under the surface (high water), and on the raft's ledge
	for i in 2:
		pts.append(Vector2(3020 + i * 200, 720))
	for i in 3:
		pts.append(Vector2(3260 + i * 60, 360))
	for i in 3:
		pts.append(Vector2(4050 + i * 90, GY - 60))
	pts.append(Vector2(4600, GY - 96 - 60))
	_arc(pts, 5150, GY - 250, 3, 80.0)
	# bridge reach: a coin line in the dry bed under the arches (low water) ...
	for i in 8:
		pts.append(Vector2(6000 + i * 230, 890))
	# ... and on the deck top (high water)
	for k in [6280, 6740, 7200, 7600]:
		for i in 2:
			pts.append(Vector2(k - 40 + i * 80, 520))
	for i in 2:
		pts.append(Vector2(8300 + i * 90, 730))
	# current reach: low road on the bars ...
	for i in 2:
		pts.append(Vector2(9950 + i * 100, 820))
	for i in 2:
		pts.append(Vector2(10470 + i * 100, 840))
	for i in 2:
		pts.append(Vector2(10990 + i * 100, 820))
	# ... high road on the ledges (reached from the raft at high water)
	for k in [9860, 10540, 11220]:
		for i in 2:
			pts.append(Vector2(k - 40 + i * 80, 360))
	for k in [10200, 10880, 11560]:
		pts.append(Vector2(k, 340))
	for i in 3:
		pts.append(Vector2(12000 + i * 80, GY - 60))
	pts.append(Vector2(13100, GY - 60))
	# finale reach
	for i in 3:
		pts.append(Vector2(13550 + i * 90, 820))
	for i in 2:
		pts.append(Vector2(14140 + i * 80, 1120))   # low-water channel floor
	pts.append(Vector2(13950, 350))   # beside the souvenir
	pts.append(Vector2(14130, 350))
	# run to the camper
	for i in 3:
		pts.append(Vector2(14850 + i * 90, GY - 60))
	pts.append(Vector2(15700, GY - 96 - 60))
	pts.append(Vector2(15796, GY - 192 - 60))
	_arc(pts, 16000, GY - 250, 3, 80.0)
	for i in 2:
		pts.append(Vector2(16450 + i * 80, GY - 60))
	for p in pts:
		_add_coin(p)
	total_coins = pts.size()
