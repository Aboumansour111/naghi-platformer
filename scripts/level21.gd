extends "res://scripts/level.gd"
## Level 21 "مسجدسلیمان تا آبادان" (world 6). New idea: the DONKEY RIDE - an auto-run chase.
## Naghi rides a donkey that always gallops right; only JUMP and DASH are his. Angry geese and
## cartoon rams run after him (340 px/s vs the donkey's 390, level.CHASER_SLOWER = 50): every crate
## bump or flame costs ground. If one CATCHES him: he loses one heart (then 1.6 s invulnerable) and
## that chaser drops back CHASER_GAP = 520 px behind him; nothing else resets.
##  1. teach: a calm start on flat ground, then the first gas flare: it sputters sparks for 0.8 s,
##     then burns; jump over it (the flame is short).
##  2. test: river gaps and the first dash gap with the pack behind; oil-pipe platforms.
##  3. twist: flares in a row with different rhythms, crates to hop at full gallop.
##  v0.11 (~30% longer): the pipeline flats - one more flare, a river gap, a flare pair with a
##     crate between, a dash gap and a stone well-head to hop at full gallop.
##  4. finale: Abadan refinery: a last dash gap and the Scania. No souvenir here (owner's map).


func _setup() -> void:
	LEVEL_END = 17000.0
	FAR_BG = "res://assets/bg/bg_far_oil.webp"   # derricks on the hills -> pipelines -> Abadan refinery
	FAR_Y = -60.0
	MID_TINT = Color(1, 1, 1, 0)
	START_TOAST = "مرحلهٔ ۲۱ — سوار الاغ! غازها و قوچ‌ها دنبالتن!"
	GOAL_SPRITE = "res://assets/sprites/goal_scania.png"
	HERO_SKIN = "suit"
	DASH = true
	WALL_JUMP = false
	AUTO_RUN = true
	PIT_WATER = false
	HINTS = [[900, "الاغ خودش می‌دوه! فقط بپر و دَش بزن"], [1200, "جرقه زد؟ آماده باش، از روی آتیش بپر!"]]
	GROUND = [[0, 2600], [2820, 4200], [4600, 6000], [6220, 8400], [8620, 10000], [10400, 11800], [12200, 13600], [13820, 15400], [15800, 17000]]
	FLARES = [[1700, 3.2, 0.0], [3500, 2.6, 1.0], [5200, 2.8, 0.5], [6900, 2.4, 0.0], [7300, 2.4, 1.2], [8000, 2.4, 0.6], [9300, 2.6, 0.2], [9650, 2.6, 1.5],
		[13000, 2.6, 0.8], [14600, 2.2, 0.3], [16200, 2.6, 1.5]]
	CHASERS = [[-300, "goose"], [-420, "ram"], [-540, "goose"]]
	PLATFORMS = [[3900, 440], [12900, 440], [14300, 440]]   # oil-pipe platforms
	PILLARS = []
	CROWS = []
	CRATES = [[2200, 1], [5600, 1], [8950, 1], [14000, 1]]
	BRICKS = []
	COIN_BRICKS = []
	SECRETS = [[6600, 360, 6], [14900, 360, 6]]
	GEESE = []
	TEA = [Vector2(12900, 360)]
	PIPES = [[11000, 6]]
	PIPE_STYLE = "well"   # v0.11: a stone well-head to hop (a hidden cistern for a sharp rider)
	SOUVENIR = []
	CHECKPOINTS = [2920.0, 6320.0, 9100.0, 12300.0, 15000.0]
	GOAL_X = 16650.0
	HOUSES = []
	BUSHES = [300, 2900, 4700, 12300, 15900]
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
	for i in 6:
		pts.append(Vector2(400 + i * 110, GY - 60))
	_arc(pts, 1700, GY - 260, 5, 70.0)           # over the first flare
	for i in 4:
		pts.append(Vector2(2200 + (i - 1.5) * 70, GY - 200))   # over the crate
	_arc(pts, 2710, GY - 200, 3, 80.0)
	for i in 6:
		pts.append(Vector2(3000 + i * 80, GY - 60))
	_arc(pts, 3500, GY - 260, 3, 70.0)
	for i in 3:
		pts.append(Vector2(3860 + i * 40, 380))
	_arc(pts, 4400, GY - 240, 4, 90.0)           # dash gap 1
	_arc(pts, 5200, GY - 260, 3, 70.0)
	_arc(pts, 6110, GY - 200, 3, 80.0)
	_arc(pts, 7100, GY - 260, 5, 90.0)           # the flare pair
	_arc(pts, 8000, GY - 260, 3, 70.0)           # v0.11 flare
	_arc(pts, 8510, GY - 200, 3, 80.0)           # new river gap
	_arc(pts, 10200, GY - 240, 4, 90.0)          # new dash gap
	_arc(pts, 11000, GY - 330, 3, 80.0)          # over the well-head
	_arc(pts, 12000, GY - 240, 4, 90.0)           # dash gap 2
	for i in 3:
		pts.append(Vector2(12860 + i * 40, 380))
	_arc(pts, 13710, GY - 200, 3, 80.0)
	_arc(pts, 14600, GY - 260, 3, 70.0)
	_arc(pts, 15600, GY - 240, 4, 90.0)          # dash gap 3
	_arc(pts, 16200, GY - 260, 3, 70.0)
	for i in 3:
		pts.append(Vector2(16350 + i * 70, GY - 60))
	for p in pts:
		_add_coin(p)
	total_coins = pts.size()
