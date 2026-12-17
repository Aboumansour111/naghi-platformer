extends "res://scripts/level.gd"
## Level 50 "فرار از گراز در دره" (world 12: Golestan, 3rd level; a gorge in Golestan National Park -
## a rushing river far below, giant trees with lianas across it, a high waterfall). The vines of
## level 48, now in a chase: past the first stretch a grumpy wild boar (a CHASER) runs after Naghi;
## a bump hurts. The vines carry him over the ravines faster than the boar runs (it stops at the
## far end of the gorge).
##  1. warm-up: a single vine gap with no boar.
##  2. the boar wakes: single vines, a narrow pit, a two-vine chain.
##  3. a vine onto an island and on, a three-vine chain, the boar gives up.
##  4. finale: the well (secret cistern), a ledge with the souvenir (a wooden Turkmen horse), camper.


func _setup() -> void:
	LEVEL_END = 17800.0
	FAR_BG = "res://assets/bg/bg_far_gorge.webp"
	FAR_Y = -60.0
	MID_TINT = Color(1, 1, 1, 0)
	START_TOAST = "مرحلهٔ ۵۰ — درهٔ گلستان! یکی دنبالته..."
	HINTS = [[1600, "طناب! یادت هست؟"],
		[3400, "صدای خرخر میاد... تند برو!"],
		[14900, "یه چاه! پایین رو بزن"]]
	GROUND = [[0, 2000], [2480, 4500], [4980, 6400], [6620, 7800], [8580, 9800], [10280, 10600], [11080, 12000], [13180, 17800]]
	ROPES = [[2200, 120, 420],
		[4700, 120, 420],
		[8000, 120, 420], [8300, 120, 420],
		[10000, 120, 420], [10800, 120, 420],
		[12200, 120, 420], [12500, 120, 420], [12800, 120, 420]]
	# the boar waits off-screen, wakes when Naghi passes 3200 and gives up at the gorge's end
	CHASERS = [[2700, "boar", 3200, 13200]]
	PLATFORMS = [[16600, 430]]
	GEESE = [900, [15600, 15200, 16100]]
	CROWS = [[5600, 330, 150, false]]
	GULLS = []
	PILLARS = []
	CRATES = [[1300, 1], [14000, 1], [17100, 1]]
	BRICKS = []
	COIN_BRICKS = [[600, 360, 3], [14400, 360, 3]]
	SECRETS = [[1500, 360, 5], [13700, 360, 5]]
	PIPES = [[15000, 8]]
	PIPE_STYLE = "well"
	TEA = [Vector2(5700, 420)]
	SOUVENIR = [16600, 330, "res://assets/sprites/souvenir_horse.png", "اسب چوبی ترکمن"]
	CHECKPOINTS = [2600.0, 5400.0, 8700.0, 11200.0, 13800.0]
	GOAL_X = 17450.0
	HOUSES = []
	BUSHES = [300, 1900, 2600, 4400, 5100, 6700, 8700, 10400, 11200, 13300, 15800, 17600]
	ROCKS = []
	WINDS = []
	CRUMBLES = []
	CARTS = []
	AWNINGS = []
	MUD = []
	BOATS = []


func _build_coins() -> void:
	var pts: Array[Vector2] = []
	for i in 6:
		pts.append(Vector2(300 + i * 80, GY - 60))
	_arc(pts, 6510, GY - 200, 3, 90.0)   # the narrow pit
	for rp in ROPES:   # along each vine's forward swing
		var piv := Vector2(float(rp[0]), float(rp[1]))
		for k in 3:
			var th := -0.05 + 0.22 * k
			pts.append(piv + Vector2(sin(th), cos(th)) * 315.0 + Vector2(0, 30))
	for x0 in [1000, 2600, 4000, 5800, 7300, 8700, 11200, 13300, 14600]:
		for i in 4:
			pts.append(Vector2(x0 + i * 80, GY - 60))
	pts.append(Vector2(1300, GY - 96 - 60))   # on the crates
	pts.append(Vector2(14000, GY - 96 - 60))
	for i in 3:   # the souvenir ledge
		pts.append(Vector2(16520 + i * 80, 370))
	for p in pts:
		_add_coin(p)
	total_coins = pts.size()
