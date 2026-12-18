extends "res://scripts/level.gd"
## Level 17 "بازار تبریز" (world 5: Azerbaijan). New ideas: ROLLED-UP CARPETS carried back and forth
## over wide gaps (ride them like carts) and SWINGING CHANDELIERS (a brass crown on a rope you can
## stand on; it carries you along its swing - jump off at the right moment).
##  1. teach: a carpet on safe ground, then one chandelier over safe ground with coins at its ends.
##  2. test: a wide gap with a carpet ferry; a chandelier over a normal pit as the coin route.
##  3. twist: two chandeliers up to a high shelf, a ram in the carpet aisle, geese among the stalls.
##  v0.11 (~30% longer): the carpet sellers' row - a third carpet ferry, then a chandelier over a
##     pit, a chandelier up to a shelf and a ram in the aisle under it.
##  4. finale: the second carpet ferry, a chandelier to the hidden souvenir (Tabriz qurabiya),
##     a cellar pipe and the Iranian tour bus.


func _setup() -> void:
	ICE = [[5400, 7200], [7700, 9200], [12100, 13400]]   # v0.15: the snow world's signature - frozen patches in every level
	ICE_COLD = false   # the outfit default stays «everyday» (owner decision pending)
	LEVEL_END = 17400.0
	FAR_BG = "res://assets/bg/bg_far_elgoli.webp"     # starts outside at the El-Goli pavilion
	FAR_BG2 = [3600.0, "res://assets/bg/bg_far_tabriz.webp"]  # then into the brick vaults (timches) of the bazaar
	MID_TINT = Color(1, 1, 1, 0)          # indoors: no hills layer
	START_TOAST = "مرحلهٔ ۱۷ — بازار تبریز. سوار فرش شو!"
	GOAL_SPRITE = "res://assets/sprites/goal_tourbus.png"
	GROUND = [[0, 2600], [2830, 4900], [5350, 7400], [7630, 10450], [10900, 11800], [12030, 13700], [14160, 17400]]
	CARPETS = [[1300, 1750, 560, 1.8],    # tutorial on safe ground
		[4800, 5330, 560, 2.2],           # over the wide gap 2
		[10350, 10880, 560, 2.2],         # v0.11 new wide gap
		[13600, 14140, 560, 2.2]]          # over the wide gap 4
	CHANDELIERS = [[2150, 100, 320, 3.0, 0.45],   # teach over safe ground
		[2715, 100, 320, 3.2, 0.5],               # over pit 1
		[6000, 100, 320, 3.0, 0.45], [6450, 40, 320, 3.0, -0.45],   # up to the shelf
		[7515, 100, 320, 3.2, 0.5],               # over pit 3
		[11915, 100, 320, 3.2, 0.5],              # v0.11 over the new pit
		[12500, 100, 320, 3.0, 0.45],             # up to the new shelf
		[15000, 100, 320, 3.0, 0.45]]             # to the souvenir
	PLATFORMS = [[6800, 200], [12850, 200], [15340, 220]]
	RAMS = [[8500, 8100, 9000], [13300, 13050, 13550]]
	PILLARS = []
	CRATES = [[3600, 1], [3696, 2], [16000, 1]]
	BRICKS = [[16550, 519], [16660, 519], [16660, 438]]
	COIN_BRICKS = [[900, 360, 3], [8000, 360, 3]]
	SECRETS = [[4300, 360, 6], [15800, 360, 6]]
	GEESE = [2000, [4300, 3900, 4600], [7000, 6900, 7300], 13200, 16300]
	CROWS = []
	TEA = [Vector2(6800, 140)]
	PIPES = [[14600, 6]]
	PIPE_STYLE = "well"   # v0.11: a caravanserai courtyard well instead of the green pipe
	SOUVENIR = [15400, 150, "res://assets/sprites/souvenir_qurabiya.png", "قرابیهٔ تبریز"]
	CHECKPOINTS = [2950.0, 5470.0, 8000.0, 11000.0, 14280.0]
	GOAL_X = 17050.0
	HOUSES = []
	BUSHES = []


func _build_coins() -> void:
	var pts: Array[Vector2] = []
	for i in 6:
		pts.append(Vector2(300 + i * 80, GY - 60))
	for i in 4:                                   # carpet teach
		pts.append(Vector2(1350 + i * 120, GY - 130))
	for i in 2:                                   # chandelier teach: the two ends of its swing
		pts.append(Vector2(2150 - 160 + i * 320, 300))
	_arc(pts, 2715, GY - 170, 3, 80.0)            # gap 1 (low route)
	for i in 3:                                   # gap 1 high route (chandelier)
		pts.append(Vector2(2655 + i * 60, 260))
	for c in [[3600, 1], [3696, 2]]:
		pts.append(Vector2(c[0], GY - 96 * c[1] - 60))
	for i in 4:                                   # carpet ferry over gap 2
		pts.append(Vector2(4950 + i * 100, GY - 130))
	for i in 3:                                   # chandeliers up to the shelf
		pts.append(Vector2(6000 + i * 60, 280))
	for i in 3:
		pts.append(Vector2(6420 + i * 60, 220))
	for i in 3:
		pts.append(Vector2(6740 + i * 60, 140))
	_arc(pts, 7515, GY - 170, 3, 80.0)            # gap 3
	for i in 3:
		pts.append(Vector2(7455 + i * 60, 260))
	for i in 5:                                   # ram aisle: coins over its head
		pts.append(Vector2(8300 + i * 110, GY - 210))
	for i in 4:                                   # v0.11 carpet ferry over the new gap
		pts.append(Vector2(10450 + i * 100, GY - 130))
	_arc(pts, 11915, GY - 170, 3, 80.0)           # new pit (low route)
	for i in 3:                                   # new pit high route (chandelier)
		pts.append(Vector2(11855 + i * 60, 260))
	for i in 3:                                   # chandelier to the new shelf
		pts.append(Vector2(12790 + i * 60, 140))
	for i in 4:                                   # carpet ferry over gap 4
		pts.append(Vector2(13750 + i * 100, GY - 130))
	for i in 3:                                   # chandelier to the souvenir shelf
		pts.append(Vector2(14940 + i * 60, 290))
	for i in 3:
		pts.append(Vector2(15280 + i * 60, 160))
	for i in 3:
		pts.append(Vector2(16700 + i * 110, 300 - (40 if i == 1 else 0)))
	for p in pts:
		_add_coin(p)
	total_coins = pts.size()
