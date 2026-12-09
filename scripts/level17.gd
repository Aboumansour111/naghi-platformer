extends "res://scripts/level.gd"
## Level 17 "بازار تبریز" (world 5: Azerbaijan). New ideas: ROLLED-UP CARPETS carried back and forth
## over wide gaps (ride them like carts) and SWINGING CHANDELIERS (a brass crown on a rope you can
## stand on; it carries you along its swing - jump off at the right moment).
##  1. teach: a carpet on safe ground, then one chandelier over safe ground with coins at its ends.
##  2. test: a wide gap with a carpet ferry; a chandelier over a normal pit as the coin route.
##  3. twist: two chandeliers up to a high shelf, a ram in the carpet aisle, geese among the stalls.
##  4. finale: the second carpet ferry, a chandelier to the hidden souvenir (Tabriz qurabiya),
##     a cellar pipe and the Iranian tour bus.


func _setup() -> void:
	LEVEL_END = 13400.0
	FAR_BG = "res://assets/bg/bg_far_elgoli.jpg"     # starts outside at the El-Goli pavilion
	FAR_BG2 = [3600.0, "res://assets/bg/bg_far_tabriz.jpg"]  # then into the brick vaults (timches) of the bazaar
	MID_TINT = Color(1, 1, 1, 0)          # indoors: no hills layer
	START_TOAST = "مرحلهٔ ۱۷ — بازار تبریز. سوار فرش شو!"
	GOAL_SPRITE = "res://assets/sprites/goal_tourbus.png"
	GROUND = [[0, 2600], [2830, 4900], [5350, 7400], [7630, 9700], [10160, 13400]]
	CARPETS = [[1300, 1750, 560, 1.8],    # tutorial on safe ground
		[4800, 5330, 560, 2.2],           # over the wide gap 2
		[9600, 10140, 560, 2.2]]          # over the wide gap 4
	CHANDELIERS = [[2150, 100, 320, 3.0, 0.45],   # teach over safe ground
		[2715, 100, 320, 3.2, 0.5],               # over pit 1
		[6000, 100, 320, 3.0, 0.45], [6450, 40, 320, 3.0, -0.45],   # up to the shelf
		[7515, 100, 320, 3.2, 0.5],               # over pit 3
		[11000, 100, 320, 3.0, 0.45]]             # to the souvenir
	PLATFORMS = [[6800, 200], [11340, 220]]
	RAMS = [[8500, 8100, 9000]]
	PILLARS = []
	CRATES = [[3600, 1], [3696, 2], [12000, 1]]
	BRICKS = [[12550, 519], [12660, 519], [12660, 438]]
	COIN_BRICKS = [[900, 360, 3], [8000, 360, 3]]
	SECRETS = [[4300, 360, 6], [11800, 360, 6]]
	GEESE = [2000, [4300, 3900, 4600], [7000, 6900, 7300], 9200, 12300]
	CROWS = []
	TEA = [Vector2(6800, 140)]
	PIPES = [[10600, 20]]
	SOUVENIR = [11400, 150, "res://assets/sprites/souvenir_qurabiya.png", "قرابیهٔ تبریز"]
	CHECKPOINTS = [2950.0, 5470.0, 7750.0, 10280.0]
	GOAL_X = 13050.0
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
	for i in 4:                                   # carpet ferry over gap 4
		pts.append(Vector2(9750 + i * 100, GY - 130))
	for i in 3:                                   # chandelier to the souvenir shelf
		pts.append(Vector2(10940 + i * 60, 290))
	for i in 3:
		pts.append(Vector2(11280 + i * 60, 160))
	for i in 3:
		pts.append(Vector2(12700 + i * 110, 300 - (40 if i == 1 else 0)))
	for p in pts:
		_add_coin(p)
	total_coins = pts.size()
