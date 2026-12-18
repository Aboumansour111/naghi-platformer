extends "res://scripts/level.gd"
## Level 49 "قایق در خلیج گرگان" (world 12: Golestan, 2nd level, owner's idea; the Gorgan Bay lagoon -
## the long sandy Ashuradeh spit, reeds, fishing stakes, the green hills across the water). The bay =
## water pits (PIT_WATER). Fishing boats ferry Naghi over the channels (as on the Caspian shore of
## level 5) and the vines of level 48 hang from shore trees over the narrower ones: boat, vine, boat,
## a two-vine chain, a boat to an island and a vine on from it.
##  1. warm-up: the beach, a narrow channel, the first boat.
##  2. a vine channel, a second boat, a two-vine chain.
##  3. a boat to a reed island and a vine on.
##  4. finale: the fishermen's well, a ledge with the souvenir (a Turkmen embroidered pouch), camper.


func _setup() -> void:
	GADGETS = [["bees", 8000, 9400, 700.0]]   # v0.16 second world mechanic (final coords, after the remix)
	LEVEL_END = 17600.0
	FAR_BG = "res://assets/bg/bg_far_gorgan.webp"
	FAR_Y = -60.0
	MID_TINT = Color(1, 1, 1, 0)
	START_TOAST = "مرحلهٔ ۴۹ — خلیج گرگان! قایق یا طناب؟"
	PIT_WATER = true
	HINTS = [[2300, "قایق! صبر کن بیاد، بعد سوار شو"],
		[4700, "طناب از درخت ساحل... بپر بگیرش"],
		[9300, "دو تا طناب پشت هم"],
		[14000, "چاه ماهیگیرها! پایین رو بزن"]]
	GROUND = [[0, 1500], [1720, 2600], [3000, 5000], [5480, 7300], [7800, 9600], [10380, 12000], [12450, 13300], [13780, 17600]]
	BOATS = [[2550, 2980, 596, 2.4],      # channel 1 (400 px)
		[7250, 7780, 596, 2.8],           # channel 3 (500 px)
		[11950, 12430, 596, 2.6]]         # to the reed island (450 px)
	ROPES = [[5200, 120, 420],
		[9800, 120, 420], [10100, 120, 420],
		[13500, 120, 420]]
	PLATFORMS = [[16300, 430]]
	GEESE = [900, [3900, 3400, 4600], [6300, 5800, 6900], [8600, 8100, 9200], [11000, 10600, 11600], [15000, 14600, 15500]]
	CROWS = [[4000, 330, 150, false], [15400, 300, 200, true]]
	GULLS = []
	PILLARS = []
	CRATES = [[3600, 1], [6200, 1], [6296, 2], [16900, 1]]
	BRICKS = []
	COIN_BRICKS = [[1000, 360, 3], [11100, 360, 3]]
	SECRETS = [[3400, 360, 5], [8400, 360, 5]]
	PIPES = [[14300, 8]]
	PIPE_STYLE = "well"
	TEA = [Vector2(6700, 420)]
	SOUVENIR = [16300, 330, "res://assets/sprites/souvenir_turkmen.png", "کیسهٔ سوزن‌دوزی ترکمن"]
	CHECKPOINTS = [3300.0, 6100.0, 8900.0, 11600.0, 14400.0]
	GOAL_X = 17250.0
	HOUSES = []
	BUSHES = [300, 1400, 2400, 3200, 4800, 5600, 7900, 10500, 12600, 13900, 15700, 17400]
	ROCKS = []
	WINDS = []
	CRUMBLES = []
	CARTS = []
	AWNINGS = []
	MUD = []


func _build_coins() -> void:
	var pts: Array[Vector2] = []
	for i in 6:
		pts.append(Vector2(300 + i * 80, GY - 60))
	_arc(pts, 1610, GY - 200, 3, 90.0)   # the narrow channel
	for rp in ROPES:   # along each vine's forward swing
		var piv := Vector2(float(rp[0]), float(rp[1]))
		for k in 3:
			var th := -0.05 + 0.22 * k
			pts.append(piv + Vector2(sin(th), cos(th)) * 315.0 + Vector2(0, 30))
	for b in BOATS:   # over each boat channel
		for k in 3:
			pts.append(Vector2(lerpf(float(b[0]) + 120.0, float(b[1]) - 60.0, k / 2.0), GY - 120))
	for x0 in [1800, 3300, 4200, 5700, 7900, 10500, 11300, 12550, 14000, 15800]:
		for i in 4:
			pts.append(Vector2(x0 + i * 80, GY - 60))
	pts.append(Vector2(3600, GY - 96 - 60))   # on the crates
	pts.append(Vector2(6200, GY - 96 - 60))
	pts.append(Vector2(6296, GY - 192 - 60))
	for i in 3:   # the souvenir ledge
		pts.append(Vector2(16220 + i * 80, 370))
	for p in pts:
		_add_coin(p)
	total_coins = pts.size()
