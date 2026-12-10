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
##  4. finale: Abadan refinery: a last dash gap and the Scania. No souvenir here (owner's map).


func _setup() -> void:
	LEVEL_END = 13000.0
	FAR_BG = "res://assets/bg/bg_far_oil.jpg"   # derricks on the hills -> pipelines -> Abadan refinery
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
	GROUND = [[0, 2600], [2820, 4200], [4600, 6000], [6220, 7800], [8200, 9600], [9820, 11400], [11800, 13000]]
	FLARES = [[1700, 3.2, 0.0], [3500, 2.6, 1.0], [5200, 2.8, 0.5], [6900, 2.4, 0.0], [7300, 2.4, 1.2],
		[9000, 2.6, 0.8], [10600, 2.2, 0.3], [12200, 2.6, 1.5]]
	CHASERS = [[-300, "goose"], [-420, "ram"], [-540, "goose"]]
	PLATFORMS = [[3900, 440], [8900, 440], [10300, 440]]   # oil-pipe platforms
	PILLARS = []
	CROWS = []
	CRATES = [[2200, 1], [5600, 1], [10000, 1]]
	BRICKS = []
	COIN_BRICKS = []
	SECRETS = [[6600, 360, 6], [10900, 360, 6]]
	GEESE = []
	TEA = [Vector2(8900, 360)]
	PIPES = []
	SOUVENIR = []
	CHECKPOINTS = [2920.0, 4700.0, 6320.0, 8300.0, 9920.0, 11900.0]
	GOAL_X = 12650.0
	HOUSES = []
	BUSHES = [300, 2900, 4700, 8300, 11900]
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
	for i in 8:
		pts.append(Vector2(400 + i * 90, GY - 60))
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
	_arc(pts, 8000, GY - 240, 4, 90.0)           # dash gap 2
	for i in 3:
		pts.append(Vector2(8860 + i * 40, 380))
	_arc(pts, 9710, GY - 200, 3, 80.0)
	_arc(pts, 10600, GY - 260, 3, 70.0)
	_arc(pts, 11600, GY - 240, 4, 90.0)          # dash gap 3
	_arc(pts, 12200, GY - 260, 3, 70.0)
	for i in 3:
		pts.append(Vector2(12350 + i * 70, GY - 60))
	for p in pts:
		_add_coin(p)
	total_coins = pts.size()
