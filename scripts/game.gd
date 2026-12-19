extends Node
## Global singleton: input map, audio, shared helpers and the last level result.

const SFX_NAMES := ["jump", "coin", "stomp", "hurt", "powerup", "checkpoint", "victory", "click", "cork_pop"]
const FA_DIGITS := ["۰", "۱", "۲", "۳", "۴", "۵", "۶", "۷", "۸", "۹"]
## v0.13.2 one type scale for every screen (Vazirmatn Bold; Lalezar stays for popups and the record badge)
const FS := {"title": 56, "head": 42, "hud": 38, "big": 34, "body": 28, "small": 24, "tiny": 22}
## between two facts on one line: «·» looked exactly like the Persian zero «۰» in Vazirmatn
const SEP := "  |  "

var sfx: Dictionary = {}
var _players: Array[AudioStreamPlayer] = []
var music_player: AudioStreamPlayer
var last_result: Dictionary = {}
const LEVEL_COUNT := 51   # how many levels exist (= PLAY_ORDER.size(); ids run 1..LEVEL_COUNT)
## v0.11 play order: display position (1-based) -> level id. Level files and save records keep their id
## (levelN.gd/.tscn, best["levelN"], souvenirs); new levels get id 29+ and are slotted into their world here.
const PLAY_ORDER: Array[int] = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 29, 11, 12, 30, 31, 13, 14, 32, 33, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 34, 35, 25, 26, 36, 37, 27, 28, 38, 39, 40, 41, 42, 43, 44, 45, 46, 47, 48, 49, 50, 51]
const LEVEL_NAMES := {1: "روستا", 2: "شالیزار", 3: "بازار", 4: "جنگل", 5: "ساحل خزر", 6: "چالوس شب", 7: "تهران",
	8: "جادهٔ هراز", 9: "کویر", 10: "اتوبان", 11: "استانبول", 12: "کاپادوکیا", 13: "حلب", 14: "تدمر", 15: "سبلان", 16: "سرعین", 17: "بازار تبریز", 18: "ارسباران", 19: "اهواز", 20: "شوشتر و دزفول", 21: "مسجدسلیمان تا آبادان", 22: "اروند", 23: "هرمز", 24: "مرجان‌های کیش", 25: "ماه", 26: "مریخ", 27: "کویر لوت", 28: "ماهان و قنات", 29: "منجیل", 30: "بورسا و اولوداغ", 31: "پاموکاله", 32: "قلعهٔ حصن", 33: "نواعیر حماه", 34: "جزر و مد قشم", 35: "غار زیر آب", 36: "کمربند سیارک‌ها", 37: "ایستگاه فضایی", 38: "سراب", 39: "گرمای ظهر و آب", 40: "سی‌وسه‌پل", 41: "موتور کنار زاینده‌رود", 42: "کبوترخانه‌ها", 43: "بازار مسگرها", 44: "ستون‌های تخت جمشید", 45: "موتور در جادهٔ تخت جمشید", 46: "تاب‌های باغ ارم", 47: "شیر سنگی تخت جمشید", 48: "طناب‌های جنگل گلستان", 49: "قایق در خلیج گرگان", 50: "فرار از گراز در دره", 51: "گراز بزرگ جنگل گلستان"}
const SAVE_PATH := "user://progress.cfg"
var current_level := 1   # level id (not its display position)
## v0.11: ids that are open in the level select. `unlocked` stays as the furthest open display position.
var open_ids: Dictionary = {1: true}
## the order the helpers below use; = PLAY_ORDER (the smoke test swaps in a longer one to test migration)
var play_order: Array[int] = PLAY_ORDER.duplicate()
var unlocked := 1
## TESTING: every level open in the menu (progress/save logic unchanged). Set to false before store release.
## Phase B: it only ever works in a DEBUG build (see unlock_all()); a release build ignores it.
const UNLOCK_ALL_FOR_TESTING := true
var testing_gate := false   # tests: switch unlock_all() off to check the ticket gate in a debug build

# --- Phase B economy (numbers approved by the owner 2026-12-13). Worlds 1..FREE_WORLDS are free;
# every later world opens with WORLD_TICKET_COST tickets, or all of them with the full version.
const FREE_WORLDS := 3
const WORLD_TICKET_COST := 3
const DAILY_GIFT_TICKETS := 1
const AD_TICKETS := 1
const AD_MAX_PER_DAY := 2
const FULL_PRICE_TOMAN := 49000
const FULL_SKU := "full_version"
var tickets := 0
var pending_world := -1              # menu opens the level select on this world (locked "next level")
var worlds_bought: Dictionary = {}   # world index -> true
var full_version := false
var gift_last := ""                  # "YYYY-MM-DD" of the last daily gift
var ad_day := ""
var ad_count := 0                    # rewarded ads watched on ad_day
const Drivers = preload("res://scripts/store/drivers.gd")
var store = Drivers.make_store(Drivers.read_config())
var ads = Drivers.make_ads(Drivers.read_config())
## v0.4 souvenirs: one hidden keepsake per level of the Turkey world, kept forever (collection)
var souvenirs: Dictionary = {}  # level -> true
## how many levels hide a souvenir (Turkey 11-12, then one per Azerbaijan level as they are built)
const SOUVENIR_TOTAL := 39
var best: Dictionary = {}  # level number -> {"stars", "time", "coins"}
# --- v0.8 coin shop: ONLY in-game coins, never real money (no payment SDK). The wallet grows by the
# part of a level's coins that beats its old record (first clear = all coins), so replays can't farm.
var wallet := 0
var owned: Dictionary = {}       # item id -> count (consumables) or 1 (outfits)
var outfit := ""                 # worn outfit id ("" = the classic singlet)
var last_wallet_gain := 0
## id -> {"name", "price", "kind": "consumable" | "outfit", "desc"} (filled one item per commit)
const SHOP_ITEMS := {
	"heart": {"name": "یک دل اضافه", "price": 1, "kind": "consumable",
		"desc": "مرحلهٔ بعدی را با چهار دل شروع می‌کنی."},
	"tea": {"name": "چای اضافه", "price": 1, "kind": "consumable",
		"desc": "مرحلهٔ بعدی با یک استکان چای شروع می‌شود (۸ ثانیه شکست‌ناپذیر)."},
}
# --- v0.13 wardrobe (scripts/outfits.gd): outfits and hats are never bought with coins.
const Outfits = preload("res://scripts/outfits.gd")
const STAR_MAX := 153            # 51 levels x 3 stars
var hat := ""                    # worn hat id ("" = none)
var tutorial_seen := false       # v0.13.1: the first-play controls hint was shown once
var story_seen := false          # v0.15: the opening comic was shown (before the first level)
var intro_seen := {}             # v0.15: display worlds whose intro card was shown
## ~12 achievements: each gives tickets and/or an outfit (scripts/outfits.gd "ach" unlocks)
const ACHIEVEMENTS := {
	"first_clear": {"name": "اولین قدم", "desc": "اولین مرحله را تمام کن.", "tickets": 1},
	"world1": {"name": "قهرمان شمال", "desc": "همهٔ مرحله‌های شمال و تهران را تمام کن.", "tickets": 1, "item": "hat_cap"},
	"world3": {"name": "مسافر ترکیه", "desc": "دنیای ترکیه را تمام کن.", "tickets": 2},
	"world6": {"name": "شب عروسی", "desc": "دنیای خوزستان را تمام کن.", "tickets": 2},
	"world12": {"name": "سراسر ایران", "desc": "همهٔ دنیاها را تمام کن.", "tickets": 3},
	"three_star10": {"name": "ده سه‌ستاره", "desc": "ده مرحله را با سه ستاره تمام کن.", "tickets": 1, "item": "hat_straw"},
	"souvenirs10": {"name": "کلکسیونر", "desc": "ده سوغاتی پیدا کن.", "tickets": 1, "item": "yellow"},
	"no_hit10": {"name": "بی‌خط و خش", "desc": "ده مرحله را بی‌آنکه دلی از دست بدهی تمام کن.", "tickets": 1, "item": "kapshan_blue"},
	"all_coins5": {"name": "سکه‌جمع‌کن", "desc": "همهٔ سکه‌های پنج مرحله را جمع کن.", "tickets": 2},
	"fast10": {"name": "تندباد", "desc": "ده مرحله را زیر زمان استاندارد تمام کن.", "tickets": 2},
	"boss1": {"name": "غول‌کُش", "desc": "یک غول را شکست بده.", "tickets": 1},
	"streak7": {"name": "هفت روز پشت‌سرهم", "desc": "هفت روز پشت‌سرهم به بازی سر بزن.", "tickets": 2},
}
var achieved: Dictionary = {}    # achievement id -> true
# --- v0.13 rewards & monetization (fake drivers only; numbers from the owner's brief 2026-12-17).
# Coins are only score and stars now: tickets buy the consumables, the wardrobe never takes coins.
const LOGIN_REWARDS := [1, 1, 2, 1, 1, 1, 3]   # tickets on day 1..7 of the login streak
const LOGIN_RARE_ITEM := "hat_crown"            # + day 7
const STAR_MILESTONES := [25, 50, 80, 120, 153] # each opens an outfit (scripts/outfits.gd "stars")
const AD_DAY_CAP := 8                           # every rewarded ad of a day together
const AD_ITEM_ADS := 3
const INTERSTITIAL_ENABLED := false             # off until the owner turns it on
const INTERSTITIAL_EVERY := 3                   # only after every 3rd level completion
const INTERSTITIAL_GAP_S := 180.0
const TICKET_PACKS := {"tickets_5": [5, 9000], "tickets_15": [15, 19000]}   # v1.0: the 40 pack is gone (27 tickets open every paid world)
const DAILY_CHALLENGE_TICKETS := 1
const FULL_BONUS_TICKETS := 10
const STAR_FINISH := 1
const STAR_COINS := 2
const STAR_FAST := 4
const BIT_NOHIT := 8
const BIT_BOSS := 16
var login_day := 0             # day (1..7) of the streak claimed last, on gift_last
var last_login_reward := 0
var ad_total_day := ""
var last_seen := ""             # v0.15 clock guard: the latest real date ("YYYY-MM-DD") this save has seen
var clock_test := false         # tests only: run the clock guard with daily_date_override
var ad_total := 0              # rewarded ads of every kind on ad_total_day
var ad_items: Dictionary = {}  # item id -> ads watched for it
var day7_doubled := ""         # the date the day-7 reward was doubled with an ad
var sessions := 0              # app launches (no interstitial in the first one)
var completions := 0           # level completions (interstitial: every 3rd)
var last_interstitial := -100000.0
var last_event := ""           # "win" | "death" | "retry": an interstitial only follows a win
var interstitial_force := false   # tests: rules with the switch on
var now_override := -1.0          # tests
# --- daily challenge (one goal per calendar day, same for the whole day) + streak of days in a row
var daily_active := false       # true while the player is playing today's challenge
var daily_last := ""            # "YYYY-MM-DD" of the last completed daily challenge
var daily_streak := 0
var daily_date_override := ""   # tests only
const DAILY_PAR := {1: 155.0, 2: 90.0, 3: 140.0, 4: 170.0, 5: 170.0, 6: 180.0, 7: 195.0, 8: 170.0, 9: 170.0, 10: 180.0, 11: 180.0, 12: 190.0, 13: 170.0, 14: 195.0, 15: 185.0, 16: 195.0, 17: 195.0, 18: 205.0, 19: 180.0, 20: 220.0, 21: 120.0, 22: 250.0, 23: 195.0, 24: 220.0, 25: 195.0, 26: 205.0, 27: 205.0, 28: 215.0, 29: 150.0, 30: 160.0, 31: 160.0, 32: 170.0, 33: 180.0, 34: 190.0, 35: 215.0, 36: 180.0, 37: 205.0, 38: 180.0, 39: 215.0, 40: 190.0, 41: 110.0, 42: 180.0, 43: 200.0, 44: 185.0, 45: 120.0, 46: 190.0, 47: 210.0, 48: 190.0, 49: 200.0, 50: 170.0, 51: 210.0}  # seconds for the "finish fast" goal
var screenshot_mode := false  # set by tests/screenshot tooling to freeze random juice
# sound settings (saved in user://progress.cfg, section "settings")
var music_on := true
var sfx_on := true
# v0.15 control settings (saved under [settings]): touch-button size 0/1/2, left-handed layout,
# vibration, and separate music / sound-effect volumes (0..1, 1 = as before)
const BTN_SCALES := [0.8, 1.0, 1.25]
const BTN_SIZE_NAMES := ["کوچک", "معمولی", "بزرگ"]
var btn_size := 1
var left_handed := false
var vibrate_on := true
var music_vol := 1.0
var sfx_vol := 1.0
signal controls_changed
const MUSIC_DB_GAME := -9.0
const MUSIC_DB_MENU := -15.0   # calmer under the menu
const DUCK_DB := 4.0           # music dips a little while an SFX plays
var _music_base_db := MUSIC_DB_GAME
var _duck := 0.0
var _fps_layer: CanvasLayer
var _fps_label: Label
var _fps_acc := 0.0
var _fps_frames := 0
var _fps_worst := 0.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_setup_input()
	for n in SFX_NAMES:
		sfx[n] = load("res://assets/audio/%s.ogg" % n)
	for i in 8:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_players.append(p)
	reload_progress()
	restore_purchases()
	sessions += 1   # v0.13: no interstitial in the first session
	_save()
	music_player = AudioStreamPlayer.new()
	music_player.volume_db = -9.0
	add_child(music_player)
	_start_tests()


## (Re)reads the whole save file: records, souvenirs, open levels, shop, daily, settings.
## Migrates an old numeric save on the way (and writes the migrated file at once).
func reload_progress() -> void:
	best = {}
	souvenirs = {}
	open_ids = {1: true}
	_refresh_unlocked()
	var cfg := ConfigFile.new()
	if load_save(cfg) == OK:
		for n in range(1, LEVEL_COUNT + 1):
			var b = cfg.get_value("best", "level%d" % n, {})
			if b is Dictionary and not b.is_empty():
				best[n] = b
		var sv = cfg.get_value("souvenirs", "got", [])
		if sv is Array:
			for v in sv:
				souvenirs[int(v)] = true
		var migrated := _load_open(cfg)
		_load_economy(cfg)   # v0.13: before the wallet (the full-version outfit checks full_version)
		_load_wallet(cfg)
		daily_last = str(cfg.get_value("daily", "last", ""))
		daily_streak = int(cfg.get_value("daily", "streak", 0))
		music_on = bool(cfg.get_value("settings", "music", true))
		sfx_on = bool(cfg.get_value("settings", "sfx", true))
		btn_size = clampi(int(cfg.get_value("settings", "btn_size", 1)), 0, 2)
		left_handed = bool(cfg.get_value("settings", "left_handed", false))
		vibrate_on = bool(cfg.get_value("settings", "vibrate", true))
		music_vol = clampf(float(cfg.get_value("settings", "music_vol", 1.0)), 0.0, 1.0)
		sfx_vol = clampf(float(cfg.get_value("settings", "sfx_vol", 1.0)), 0.0, 1.0)
		if bool(cfg.get_value("settings", "fps_overlay", false)):
			set_fps_overlay(true)
		if migrated:
			_save()   # an old numeric save was migrated: write the id set right away


func _start_tests() -> void:
	# Test hooks: `godot -- --smoke` runs the automated smoke test,
	# `godot -- --shots=<dir>` additionally saves screenshots.
	var args := OS.get_cmdline_user_args()
	for a in args:
		if a == "--smoke" or a.begins_with("--shots"):
			var t: Node = load("res://tests/smoke.gd").new()
			add_child(t)
			break


## Reads the open level ids. Saves from before v0.11 only have progress/unlocked (a number: in those
## versions every level up to it was open and the order was id order). Never loses progress: every level
## with a record or souvenir is open, and so is the level that follows any cleared one (so a level that
## was slotted in after a cleared level opens too). Returns true when an old save was migrated.
func _load_open(cfg: ConfigFile) -> bool:
	open_ids = {1: true}
	var migrated := false
	var ids = cfg.get_value("progress", "open", []) if cfg.has_section_key("progress", "open") else null
	if ids is Array:
		for v in ids:
			if play_order.has(int(v)):
				open_ids[int(v)] = true
	else:
		migrated = cfg.has_section_key("progress", "unlocked")
		var old := clampi(int(cfg.get_value("progress", "unlocked", 1)), 1, 28)
		for n in range(1, old + 1):
			open_ids[n] = true
		for n in range(1, old):   # reaching `old` meant clearing every level before it
			_open_next(n)
	for n in best:
		open_ids[int(n)] = true
		_open_next(int(n))
	for n in souvenirs:
		if play_order.has(int(n)):
			open_ids[int(n)] = true
	_refresh_unlocked()
	return migrated


func _open_next(id: int) -> void:
	var nx := next_id(id)
	if nx > 0:
		open_ids[nx] = true


func _refresh_unlocked() -> void:
	unlocked = 1
	for p in range(play_order.size(), 0, -1):
		if open_ids.has(play_order[p - 1]):
			unlocked = p
			return


## Display position (1-based) of a level id, 0 if it is in no world.
func pos_of(id: int) -> int:
	return play_order.find(id) + 1


## Level id at a display position (1-based), 0 when out of range.
func id_at(pos: int) -> int:
	return play_order[pos - 1] if pos >= 1 and pos <= play_order.size() else 0


## The level played after this one ("next level" button), 0 after the last.
func next_id(id: int) -> int:
	return id_at(pos_of(id) + 1) if pos_of(id) > 0 else 0


func is_open(id: int) -> bool:
	return unlock_all() or (open_ids.has(id) and world_unlocked(world_of_id(id)))


## Phase B: UNLOCK_ALL_FOR_TESTING counts only in a debug build.
func unlock_all() -> bool:
	return UNLOCK_ALL_FOR_TESTING and OS.is_debug_build() and not testing_gate


## World index (0-based, as in level_select.gd WORLDS) of a level id; -1 if in none.
func world_of_id(id: int) -> int:
	var p := pos_of(id)
	var worlds: Array = preload("res://scripts/level_select.gd").WORLDS
	for i in worlds.size():
		if p >= int(worlds[i].from) and p <= int(worlds[i].to):
			return i
	return -1


func world_unlocked(wi: int) -> bool:
	return wi < FREE_WORLDS or full_version or worlds_bought.has(wi) or unlock_all()


## v1.0: a world can be bought only after the previous world is finished (its last level has a record).
## Worlds bought earlier stay open (world_unlocked checks worlds_bought first); the full version opens all.
func prev_world_done(wi: int) -> bool:
	if wi <= 0:
		return true
	var worlds: Array = preload("res://scripts/level_select.gd").WORLDS
	if wi > worlds.size():
		return false
	return best.has(id_at(int(worlds[wi - 1].to)))


## Opens a world with tickets. Returns "" (opened), "open" (already open), "prev" (the previous world
## is not finished yet) or "tickets" (not enough).
func unlock_world(wi: int) -> String:
	if world_unlocked(wi):
		return "open"
	if not prev_world_done(wi):
		return "prev"
	if tickets < WORLD_TICKET_COST:
		return "tickets"
	tickets -= WORLD_TICKET_COST
	worlds_bought[wi] = true
	_save()
	return ""


func gift_ready() -> bool:
	return gift_last != today_key() and not clock_back()


## v0.15 clock-rollback guard: true while the date is earlier than the latest date this save has seen
## (the phone's clock was turned back). Then no daily gift, no streak day and no fresh ad caps are given.
func clock_back() -> bool:
	if daily_date_override != "" and not clock_test:
		return false
	return last_seen != "" and today_key() < last_seen


## v0.15 Nowruz event (offline, from the phone's own date): 20 March .. 2 April (Farvardin 1..13 give or
## take a day). While it runs: a Nowruz ribbon on the menu, blossom petals in the levels and once per
## Nowruz (per year) an «عیدی» of NOWRUZ_EIDI tickets. Never while the clock was turned back.
const NOWRUZ_EIDI := 2
var nowruz_year := 0          # the year whose عیدی was already given
func nowruz_active() -> bool:
	if clock_back():
		return false
	var md := today_key().substr(5)   # "MM-DD"
	return md >= "03-20" and md <= "04-02"


## Gives this year's عیدی once. Returns true when it was given now.
func claim_nowruz_eidi() -> bool:
	if not nowruz_active():
		return false
	var y := int(today_key().substr(0, 4))
	if nowruz_year >= y:
		return false
	nowruz_year = y
	tickets += NOWRUZ_EIDI
	_save()
	return true


## Moves last_seen forward to today (never back).
func note_today() -> void:
	if daily_date_override != "" and not clock_test:
		return
	var t := today_key()
	if t > last_seen:
		last_seen = t


## v0.13 the daily gift is a 7-day login streak: LOGIN_REWARDS tickets (day 1 = DAILY_GIFT_TICKETS),
## day 7 also the rare hat; a missed day starts again at day 1. Returns true when given.
func claim_daily_gift() -> bool:
	if not gift_ready():
		return false
	var cont := gift_last != "" and _day_number(gift_last) == _day_number(today_key()) - 1
	login_day = (login_day % 7) + 1 if cont else 1
	gift_last = today_key()
	last_login_reward = int(LOGIN_REWARDS[login_day - 1])
	tickets += last_login_reward
	if login_day == 7:
		grant_item(LOGIN_RARE_ITEM)
	check_achievements()
	_save()
	return true


## The streak day the next claim would be (1..7).
func next_login_day() -> int:
	if gift_last != "" and _day_number(gift_last) == _day_number(today_key()) - 1:
		return (login_day % 7) + 1
	return login_day if gift_last == today_key() else 1


func day7_double_ready() -> bool:
	return login_day == 7 and gift_last == today_key() and day7_doubled != today_key()


## Doubles today's day-7 tickets with a rewarded ad (once). done.call(result).
func watch_ad_double_day7(done: Callable) -> void:
	if not day7_double_ready():
		done.call("unavailable")
		return
	_rewarded(func(r: String):
		if r == "":
			day7_doubled = today_key()
			tickets += int(LOGIN_REWARDS[6])
			_save()
		done.call(r))


## Rewarded ads of every kind left today (global cap AD_DAY_CAP).
func ads_total_left() -> int:
	return AD_DAY_CAP - (ad_total if ad_total_day == today_key() or clock_back() else 0)


## Every rewarded ad goes through here (the global daily cap).
func _rewarded(done: Callable) -> void:
	if ads_total_left() <= 0:
		done.call("limit")
		return
	ads.show_rewarded(func(r: String):
		if r == "":
			if ad_total_day != today_key() and not clock_back():
				ad_total_day = today_key()
				ad_total = 0
			ad_total += 1
			_save()
		done.call(r))


## One ad towards an ad outfit (AD_ITEM_ADS each, progress saved). done.call(result).
func watch_ad_for_item(id: String, done: Callable) -> void:
	if not Outfits.ITEMS.has(id) or str(Outfits.ITEMS[id].unlock[0]) != "ads":
		done.call("unavailable")
		return
	if item_unlocked(id):
		done.call("owned")
		return
	_rewarded(func(r: String):
		if r == "":
			ad_items[id] = int(ad_items.get(id, 0)) + 1
			if int(ad_items[id]) >= int(Outfits.ITEMS[id].unlock[1]):
				grant_item(id)
			_save()
		done.call(r))


## The revive ad (the level allows one per level). done.call(result).
func watch_ad_revive(done: Callable) -> void:
	_rewarded(done)


## A ticket pack through the store driver. done.call(result).
func buy_tickets(sku: String, done: Callable) -> void:
	if not TICKET_PACKS.has(sku):
		done.call("unavailable")
		return
	store.purchase(sku, func(r: String):
		if r == "":
			tickets += int(TICKET_PACKS[sku][0])
			_save()   # v1.0: tickets saved first, then the pack is consumed (a crash in between loses nothing)
			if store != null and store.has_method("consume"):
				store.consume(sku, func(_c: String): pass)
		done.call(r))


func _now() -> float:
	return now_override if now_override >= 0.0 else Time.get_unix_time_from_system()


## Is an interstitial due now? Only when switched on, never for full-version owners, never in the first
## session, never before world 2, only right after a win, every INTERSTITIAL_EVERY-th completion,
## and at least INTERSTITIAL_GAP_S after the last one.
func interstitial_due() -> bool:
	if not (INTERSTITIAL_ENABLED or interstitial_force):
		return false
	if full_version or sessions <= 1 or last_event != "win":
		return false
	if world_of_id(current_level) < 1:
		return false
	if completions <= 0 or completions % INTERSTITIAL_EVERY != 0:
		return false
	return _now() - last_interstitial >= INTERSTITIAL_GAP_S


## Called by the "next level" button: shows an interstitial when due, then done.call().
func maybe_interstitial(done: Callable) -> void:
	if not interstitial_due():
		done.call()
		return
	last_interstitial = _now()
	last_event = ""
	ads.show_interstitial(func(_r: String): done.call())


## A level was won: counts towards the interstitial rhythm.
func note_win() -> void:
	completions += 1
	last_event = "win"


func note_death() -> void:
	last_event = "death"


static func _popcount(v: int) -> int:
	var n := 0
	while v > 0:
		n += v & 1
		v >>= 1
	return n


## A world is cleared when every level of it has a record.
func world_cleared(wi: int) -> bool:
	var w: Dictionary = preload("res://scripts/level_select.gd").WORLDS[wi]
	for p in range(int(w.from), int(w.to) + 1):
		if not best.has(id_at(p)):
			return false
	return true


func _count_bits(bit: int) -> int:
	var n := 0
	for id in best:
		if int(best[id].get("bits", 0)) & bit:
			n += 1
	return n


func achievement_done(id: String) -> bool:
	match id:
		"first_clear": return best.size() >= 1
		"world1": return world_cleared(0)
		"world3": return world_cleared(2)
		"world6": return world_cleared(5)
		"world12":
			for wi in preload("res://scripts/level_select.gd").WORLDS.size():
				if not world_cleared(wi):
					return false
			return true
		"three_star10":
			var n := 0
			for k in best:
				if int(best[k].get("stars", 0)) >= 3:
					n += 1
			return n >= 10
		"souvenirs10": return souvenirs.size() >= 10
		"no_hit10": return _count_bits(BIT_NOHIT) >= 10
		"all_coins5": return _count_bits(STAR_COINS) >= 5
		"fast10": return _count_bits(STAR_FAST) >= 10
		"boss1": return _count_bits(BIT_BOSS) >= 1
		"streak7": return login_day >= 7
	return false


## Gives every newly reached achievement (tickets + item). Returns their ids.
func check_achievements() -> Array:
	var out := []
	for id in ACHIEVEMENTS:
		if achieved.has(id) or not achievement_done(id):
			continue
		achieved[id] = true
		tickets += int(ACHIEVEMENTS[id].get("tickets", 0))
		grant_item(str(ACHIEVEMENTS[id].get("item", "")))
		out.append(id)
	if not out.is_empty():
		_save()
	return out


## Star milestones reached between two star totals (each opens its outfit).
func milestones_between(a: int, b: int) -> Array:
	var out := []
	for m in STAR_MILESTONES:
		if a < m and b >= m:
			out.append(m)
	return out


func ads_left_today() -> int:
	return AD_MAX_PER_DAY - (ad_count if ad_day == today_key() or clock_back() else 0)


## Shows a rewarded ad; done.call(result): "" (+AD_TICKETS), "limit", "unavailable" or "skipped".
func watch_ad(done: Callable) -> void:
	if ads_left_today() <= 0:
		done.call("limit")
		return
	_rewarded(func(r: String):
		if r == "":
			if ad_day != today_key() and not clock_back():
				ad_day = today_key()
				ad_count = 0
			ad_count += 1
			tickets += AD_TICKETS
			_save()
		done.call(r))


## Buys the full version through the store driver; done.call(result): "" / "owned" / driver's answer.
func buy_full_version(done: Callable) -> void:
	if full_version:
		done.call("owned")
		return
	store.purchase(FULL_SKU, func(r: String):
		if r == "":
			full_version = true
			tickets += FULL_BONUS_TICKETS   # v0.13: + 10 tickets (+ the champion outfit, + no interstitials)
			_save()
		done.call(r))


## v0.15: on start, asks the store driver which SKUs this player owns (a reinstall or a new phone) and
## gives the full version back. Ticket packs are consumed, so only FULL_SKU is restored (no bonus tickets
## again). The real Poolakey driver must answer owned_skus() the same way as fake_store.gd.
func restore_purchases() -> bool:
	if full_version or store == null or not store.has_method("owned_skus"):
		return false
	if FULL_SKU in store.owned_skus():
		full_version = true
		_save()
		return true
	return false


func _load_economy(cfg: ConfigFile) -> void:
	tickets = int(cfg.get_value("economy", "tickets", 0))
	var wb = cfg.get_value("economy", "worlds", [])
	worlds_bought = {}
	if wb is Array:
		for v in wb:
			worlds_bought[int(v)] = true
	full_version = bool(cfg.get_value("economy", "full", false))
	gift_last = str(cfg.get_value("economy", "gift_last", ""))
	nowruz_year = int(cfg.get_value("economy", "nowruz_year", 0))
	ad_day = str(cfg.get_value("economy", "ad_day", ""))
	ad_count = int(cfg.get_value("economy", "ad_count", 0))
	# v0.13: saves from the old one-ticket daily gift continue as day 1 of the streak
	login_day = int(cfg.get_value("economy", "login_day", 1 if gift_last != "" else 0))
	ad_total_day = str(cfg.get_value("economy", "ad_total_day", ""))
	ad_total = int(cfg.get_value("economy", "ad_total", 0))
	var ai = cfg.get_value("economy", "ad_items", {})
	ad_items = ai if ai is Dictionary else {}
	day7_doubled = str(cfg.get_value("economy", "day7_doubled", ""))
	last_seen = str(cfg.get_value("economy", "last_seen", ""))
	sessions = int(cfg.get_value("economy", "sessions", 0))
	completions = int(cfg.get_value("economy", "completions", 0))
	if not cfg.has_section_key("economy", "tickets"):
		# saves from before Phase B: never lose progress - a world already played in stays open
		for id in open_ids:
			var wi := world_of_id(int(id))
			if wi >= FREE_WORLDS:
				worlds_bought[wi] = true


## Re-reads the ticket economy from disk (the smoke test checks save + load with it).
func reload_economy() -> void:
	var cfg := ConfigFile.new()
	if load_save(cfg) == OK:
		_load_economy(cfg)


## The first open level (in play order) that has no record yet, or 0 when every open level is cleared.
func frontier_id() -> int:
	for id in play_order:
		if open_ids.has(id) and not best.has(id):
			return id
	return 0


## Where "play / continue" starts: the frontier level, else level 1.
func continue_id() -> int:
	var f := frontier_id()
	return f if f > 0 else 1


## Open ids in play order (the daily challenge picks among these).
func open_in_order() -> Array[int]:
	var out: Array[int] = []
	for id in play_order:
		if open_ids.has(id) and world_unlocked(world_of_id(id)):
			out.append(id)
	return out


func _setup_input() -> void:
	var map := {
		"move_left": [KEY_LEFT, KEY_A],
		"move_right": [KEY_RIGHT, KEY_D],
		"move_down": [KEY_DOWN, KEY_S],
		"jump": [KEY_SPACE, KEY_UP, KEY_W],
		"pause": [KEY_ESCAPE, KEY_P],
		"shoot": [KEY_F, KEY_X, KEY_J],
		"dash": [KEY_SHIFT, KEY_K, KEY_C],
	}
	for action in map:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
		for key in map[action]:
			var ev := InputEventKey.new()
			ev.physical_keycode = key
			InputMap.action_add_event(action, ev)


func play_sfx(name: String, pitch_jitter := 0.0, volume_db := 0.0, pitch := 1.0) -> void:
	if not sfx_on or not sfx.has(name):
		return
	_duck = 1.0
	for p in _players:
		if not p.playing:
			p.stream = sfx[name]
			p.pitch_scale = pitch + randf_range(-pitch_jitter, pitch_jitter)
			p.volume_db = volume_db + vol_db(sfx_vol)
			p.play()
			return


## menu = true plays it quieter (calmer menu). Does nothing while music is switched off.
func play_music(menu := false) -> void:
	_music_base_db = MUSIC_DB_MENU if menu else MUSIC_DB_GAME
	music_player.volume_db = _music_base_db + vol_db(music_vol)
	if not music_on or music_player.playing:
		return
	if music_player.stream == null:
		var s: AudioStreamOggVorbis = load("res://assets/audio/music.ogg")
		s.loop = true
		music_player.stream = s
	music_player.play()


func _process(delta: float) -> void:
	if _duck > 0.0:
		_duck = maxf(0.0, _duck - delta * 2.5)
		music_player.volume_db = _music_base_db + vol_db(music_vol) - DUCK_DB * minf(1.0, _duck * 1.5)
	if _fps_label and _fps_layer.visible:
		_fps_acc += delta
		_fps_frames += 1
		_fps_worst = maxf(_fps_worst, delta)
		if _fps_acc >= 0.5:
			_fps_label.text = "FPS %d  ·  %.1f ms avg  ·  %.1f ms worst  ·  phys %d Hz" % [
				Engine.get_frames_per_second(), _fps_acc / _fps_frames * 1000.0, _fps_worst * 1000.0,
				Engine.physics_ticks_per_second]
			_fps_acc = 0.0; _fps_frames = 0; _fps_worst = 0.0


func set_music_on(on: bool) -> void:
	music_on = on
	if not on:
		music_player.stop()
	_save()


## v0.15 volume slider value (0..1) -> dB offset added to the usual levels (1 = unchanged, 0 = silent).
static func vol_db(v: float) -> float:
	return -80.0 if v <= 0.01 else linear_to_db(v)


func set_music_vol(v: float) -> void:
	music_vol = clampf(v, 0.0, 1.0)
	if music_player:
		music_player.volume_db = _music_base_db + vol_db(music_vol)
	_save()


func set_sfx_vol(v: float) -> void:
	sfx_vol = clampf(v, 0.0, 1.0)
	_save()


func set_btn_size(i: int) -> void:
	btn_size = clampi(i, 0, 2)
	_save()
	controls_changed.emit()


func set_left_handed(on: bool) -> void:
	left_handed = on
	_save()
	controls_changed.emit()


func set_vibrate(on: bool) -> void:
	vibrate_on = on
	_save()
	if on:
		buzz(40)


## v0.15 settings window («تنظیمات»), from the main menu and the pause menu; works while paused.
func open_settings() -> CanvasLayer:
	var cl := CanvasLayer.new()
	cl.name = "Settings"
	cl.layer = 90
	cl.process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().root.add_child(cl)
	var root := Control.new()
	cl.add_child(root)
	full(root)
	var dim := ColorRect.new()
	dim.color = Color(0.08, 0.05, 0.02, 0.6)
	root.add_child(dim)
	full(dim)
	var cc := CenterContainer.new()
	root.add_child(cc)
	full(cc)
	var panel := make_panel(Vector2(820, 640))
	cc.add_child(panel)
	var box := VBoxContainer.new()
	panel.add_child(box)
	place(box, [0, 0, 1, 1], [56, 34, -56, -34])
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 14)
	box.add_child(make_label("تنظیمات", FS.title, Color(1, 0.88, 0.45), 12))
	var sz := make_button("", Vector2(260, 70))
	sz.name = "SizeButton"
	var lh := make_button("", Vector2(260, 70))
	lh.name = "LeftHandButton"
	var vb := make_button("", Vector2(260, 70))
	vb.name = "VibrateButton"
	var refresh := func():
		(sz.get_child(0) as Label).text = BTN_SIZE_NAMES[btn_size]
		(lh.get_child(0) as Label).text = "روشن" if left_handed else "خاموش"
		(vb.get_child(0) as Label).text = "روشن" if vibrate_on else "خاموش"
		lh.modulate = Color.WHITE if left_handed else Color(0.75, 0.75, 0.75)
		vb.modulate = Color.WHITE if vibrate_on else Color(0.75, 0.75, 0.75)
	sz.pressed.connect(func():
		set_btn_size((btn_size + 1) % 3)
		refresh.call())
	lh.pressed.connect(func():
		set_left_handed(not left_handed)
		refresh.call())
	vb.pressed.connect(func():
		set_vibrate(not vibrate_on)
		refresh.call())
	box.add_child(_settings_row("اندازهٔ دکمه‌ها", sz))
	box.add_child(_settings_row("دکمه‌ها برای چپ‌دست‌ها", lh))
	box.add_child(_settings_row("لرزش گوشی", vb))
	var ms := _vol_slider(music_vol, set_music_vol)
	ms.name = "MusicSlider"
	box.add_child(_settings_row("بلندی موسیقی", ms))
	var fs := _vol_slider(sfx_vol, func(v: float):
		set_sfx_vol(v)
		play_sfx("coin"))
	fs.name = "SfxSlider"
	box.add_child(_settings_row("بلندی صداها", fs))
	var close := make_button("بستن", Vector2(260, 76))
	close.name = "CloseButton"
	close.pressed.connect(cl.queue_free)
	box.add_child(close)
	refresh.call()
	return cl


## one row of the settings window: the name on the right (RTL), the control on the left
func _settings_row(text: String, ctl: Control) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 20)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	var l := make_label(text, FS.body, Color(1, 0.97, 0.85), 8)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	l.custom_minimum_size = Vector2(330, 60)
	row.add_child(ctl)
	row.add_child(l)
	return row


## a big, thumb-friendly volume slider: a rounded track and the coin as the knob
func _vol_slider(v: float, on_change: Callable) -> HSlider:
	var sl := HSlider.new()
	sl.min_value = 0.0
	sl.max_value = 1.0
	sl.step = 0.1
	sl.value = v
	sl.custom_minimum_size = Vector2(320, 60)
	sl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var track := StyleBoxFlat.new()
	track.bg_color = Color(0.25, 0.13, 0.05, 0.85)
	track.set_corner_radius_all(10)
	track.content_margin_top = 10
	track.content_margin_bottom = 10
	var fill := track.duplicate()
	fill.bg_color = Color(1.0, 0.66, 0.18)
	sl.add_theme_stylebox_override("slider", track)
	sl.add_theme_stylebox_override("grabber_area", fill)
	sl.add_theme_stylebox_override("grabber_area_highlight", fill)
	var kt: Texture2D = load("res://assets/ui/coin_icon.png")
	sl.add_theme_icon_override("grabber", kt)
	sl.add_theme_icon_override("grabber_highlight", kt)
	sl.value_changed.connect(on_change)
	return sl


func set_sfx_on(on: bool) -> void:
	sfx_on = on
	_save()


## Lightweight FPS / frame-time overlay (hidden by default). Toggle: long-press the pause button.
func set_fps_overlay(on: bool) -> void:
	if _fps_layer == null:
		_fps_layer = CanvasLayer.new()
		_fps_layer.layer = 100
		add_child(_fps_layer)
		_fps_label = Label.new()
		_fps_label.position = Vector2(12, 680)
		_fps_label.add_theme_font_size_override("font_size", 22)
		_fps_label.add_theme_color_override("font_color", Color(0.6, 1.0, 0.6))
		_fps_label.add_theme_color_override("font_outline_color", Color.BLACK)
		_fps_label.add_theme_constant_override("outline_size", 6)
		_fps_label.text = "FPS …"
		_fps_layer.add_child(_fps_label)
	_fps_layer.visible = on
	_save()


func fps_overlay_on() -> bool:
	return _fps_layer != null and _fps_layer.visible


## Two toggle buttons (music / sound effects) for the main menu and the pause menu.
func make_sound_toggles(size := Vector2(230, 76)) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 14)
	var mus := make_button("", size)
	mus.name = "MusicToggle"
	var fx := make_button("", size)
	fx.name = "SfxToggle"
	var refresh := func():
		(mus.get_child(0) as Label).text = "موسیقی: " + ("روشن" if music_on else "خاموش")
		(fx.get_child(0) as Label).text = "صدا: " + ("روشن" if sfx_on else "خاموش")
		mus.modulate = Color.WHITE if music_on else Color(0.7, 0.7, 0.7)
		fx.modulate = Color.WHITE if sfx_on else Color(0.7, 0.7, 0.7)
	(mus.get_child(0) as Label).add_theme_font_size_override("font_size", int(size.y * 0.34))
	(fx.get_child(0) as Label).add_theme_font_size_override("font_size", int(size.y * 0.34))
	mus.pressed.connect(func():
		set_music_on(not music_on)
		if music_on:
			play_music(get_tree().current_scene != null and get_tree().current_scene.name == "MainMenu")
		refresh.call())
	fx.pressed.connect(func():
		set_sfx_on(not sfx_on)
		refresh.call())
	refresh.call()
	row.add_child(mus)
	row.add_child(fx)
	return row


func stop_music() -> void:
	music_player.stop()


## Converts an integer (or any string of ASCII digits) to Persian digits.
func fa(value) -> String:
	var s := str(value)
	var out := ""
	for ch in s:
		var c := ch.unicode_at(0)
		if c >= 48 and c <= 57:
			out += FA_DIGITS[c - 48]
		else:
			out += ch
	return out


func fa_time(seconds: float) -> String:
	var t := int(seconds)
	return fa("%d:%02d" % [t / 60, t % 60])


func goto_menu() -> void:
	daily_active = false
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
	fade_in()


## Phase B: plays a level, or - when its world is still locked - goes to that world's page instead.
func play_or_gate(id: int) -> void:
	if is_open(id):
		goto_level(id)
		return
	pending_world = world_of_id(id)
	goto_menu()


## n = 0 restarts the current level.
func goto_level(n := 0) -> void:
	if n > 0:
		if daily_active and n != int(daily_challenge().level):
			daily_active = false
		current_level = n if play_order.has(n) else 1
	get_tree().paused = false
	var path := "res://scenes/level.tscn" if current_level == 1 else "res://scenes/level%d.tscn" % current_level
	get_tree().change_scene_to_file(path)
	fade_in()


## v0.13.1: every menu / level change opens from black with a short fade (looks only; the new scene
## works from its first frame, the veil ignores touches). Off in screenshot mode (deterministic shots).
var _veil: ColorRect
func fade_in(sec := 0.35) -> void:
	if screenshot_mode:
		return
	if _veil == null:
		var cl := CanvasLayer.new()
		cl.layer = 200
		cl.process_mode = Node.PROCESS_MODE_ALWAYS
		add_child(cl)
		_veil = ColorRect.new()
		_veil.color = Color(0.03, 0.02, 0.05)
		_veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_veil.set_anchors_preset(Control.PRESET_FULL_RECT)
		cl.add_child(_veil)
	_veil.modulate.a = 1.0
	_veil.visible = true
	var t := _veil.create_tween()
	t.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	t.tween_interval(0.05)
	t.tween_property(_veil, "modulate:a", 0.0, sec).set_ease(Tween.EASE_OUT)
	t.tween_callback(func(): _veil.visible = false)


## The game's display name lives in ONE place: application/config/name in project.godot
## (the Android label falls back to it because package/name is empty in export_presets.cfg).
func title() -> String:
	return str(ProjectSettings.get_setting("application/config/name", ""))


## Opens a level id (0 / unknown ids are ignored).
func unlock_level(n: int) -> void:
	if not play_order.has(n) or open_ids.has(n):
		return
	open_ids[n] = true
	_refresh_unlocked()
	_save()


## Stores the best stars / time / coins of a level. Returns true when anything improved.
## v0.8: coins above the old coin record go into the shop wallet.
func record_result(n: int, coins: int, time_s: float, stars: int, bits := 0) -> bool:
	var b: Dictionary = best.get(n, {})
	last_wallet_gain = maxi(0, coins - (0 if b.is_empty() else int(b.coins)))
	wallet += last_wallet_gain
	var improved := b.is_empty()
	var nb := b.duplicate()
	if bits != 0:   # v0.13: each star goal is kept on its own, so a fast run and an all-coins run add up
		var ob := int(b.get("bits", 0))
		nb.bits = ob | bits
		if nb.bits != ob:
			improved = true
		stars = maxi(stars, _popcount(int(nb.bits) & 7))
	if b.is_empty() or stars > int(b.stars):
		nb.stars = stars; improved = true
	if b.is_empty() or time_s < float(b.time):
		nb.time = time_s; improved = true
	if b.is_empty() or coins > int(b.coins):
		nb.coins = coins; improved = true
	best[n] = nb
	if improved or last_wallet_gain > 0:
		_save()
	return improved


func _load_wallet(cfg: ConfigFile) -> void:
	if cfg.has_section_key("shop", "wallet"):
		wallet = int(cfg.get_value("shop", "wallet", 0))
	else:   # saves from before v0.8: start with every coin record already earned
		wallet = 0
		for n in best:
			wallet += int(best[n].get("coins", 0))
	var o = cfg.get_value("shop", "owned", {})
	owned = o if o is Dictionary else {}
	outfit = str(cfg.get_value("shop", "outfit", ""))
	hat = str(cfg.get_value("shop", "hat", ""))
	tutorial_seen = bool(cfg.get_value("progress", "tutorial_seen", false))
	story_seen = bool(cfg.get_value("progress", "story_seen", tutorial_seen))   # old players skip it
	intro_seen = {}
	var isn = cfg.get_value("progress", "intro_seen", [])
	if isn is Array:
		for v in isn:
			intro_seen[int(v)] = true
	var a = cfg.get_value("rewards", "achieved", [])
	achieved = {}
	if a is Array:
		for v in a:
			achieved[str(v)] = true
	if outfit != "" and not item_unlocked(outfit):
		outfit = ""
	if hat != "" and not item_unlocked(hat):
		hat = ""


## Re-reads wallet / owned / outfit from disk (the smoke test checks save + load with it).
func reload_shop() -> void:
	var cfg := ConfigFile.new()
	if load_save(cfg) == OK:
		_load_wallet(cfg)


## Buys one consumable with tickets (v0.13: coins buy nothing). Returns "" on success, else why not
## ("tickets", "unknown").
func buy(id: String) -> String:
	if not SHOP_ITEMS.has(id):
		return "unknown"
	var it: Dictionary = SHOP_ITEMS[id]
	if tickets < int(it.price):
		return "tickets"
	tickets -= int(it.price)
	owned[id] = int(owned.get(id, 0)) + 1
	play_sfx("coin")
	_save()
	return ""


## Wears an unlocked outfit ("" = «پیش‌فرض دنیا», each world's own). Returns false if locked.
func wear(id: String) -> bool:
	if id != "" and (not Outfits.ITEMS.has(id) or Outfits.ITEMS[id].slot != "outfit" or not item_unlocked(id)):
		return false
	outfit = id
	_save()
	return true


## Wears an unlocked hat ("" = none). Returns false if locked.
func wear_hat(id: String) -> bool:
	if id != "" and (not Outfits.ITEMS.has(id) or Outfits.ITEMS[id].slot != "hat" or not item_unlocked(id)):
		return false
	hat = id
	_save()
	return true


## Every star earned (best of each level).
func total_stars() -> int:
	var n := 0
	for id in best:
		n += int(best[id].get("stars", 0))
	return n


## Is a wardrobe item open? (owned = earned once and kept; stars / full version count live)
func item_unlocked(id: String) -> bool:
	if not Outfits.ITEMS.has(id):
		return false
	if int(owned.get(id, 0)) > 0:
		return true
	var u: Array = Outfits.ITEMS[id].unlock
	match str(u[0]):
		"free":
			return true
		"stars":
			return total_stars() >= int(u[1])
		"full":
			return full_version
	return false


## Opens a ticket item. Returns "" (opened), "owned", "tickets" (not enough) or "locked" (not a ticket item).
func unlock_item(id: String) -> String:
	if not Outfits.ITEMS.has(id):
		return "locked"
	if item_unlocked(id):
		return "owned"
	var u: Array = Outfits.ITEMS[id].unlock
	if str(u[0]) != "tickets":
		return "locked"
	if tickets < int(u[1]):
		return "tickets"
	tickets -= int(u[1])
	owned[id] = 1
	_save()
	return ""


## Gives an item for good (achievement, streak, ads). Returns true if it was new.
func grant_item(id: String) -> bool:
	if id == "" or int(owned.get(id, 0)) > 0:
		return false
	owned[id] = 1
	_save()
	return true


## Uses up one consumable (called by the level at its start). Returns true if one was there.
func use_item(id: String) -> bool:
	if int(owned.get(id, 0)) <= 0:
		return false
	owned[id] = int(owned[id]) - 1
	_save()
	return true


func best_text(n: int) -> String:
	if not best.has(n):
		return ""
	var b: Dictionary = best[n]
	return ("رکورد: %s ستاره" + SEP + "%s" + SEP + "%s سکه") % [fa(int(b.stars)), fa_time(float(b.time)), fa(int(b.coins))]


func collect_souvenir(n: int) -> void:
	souvenirs[n] = true
	_save()


func _save() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("progress", "unlocked", unlocked)   # kept for older builds (furthest open position)
	var ids := open_ids.keys()
	ids.sort()
	cfg.set_value("progress", "open", ids)
	cfg.set_value("settings", "music", music_on)
	cfg.set_value("settings", "sfx", sfx_on)
	cfg.set_value("settings", "btn_size", btn_size)
	cfg.set_value("settings", "left_handed", left_handed)
	cfg.set_value("settings", "vibrate", vibrate_on)
	cfg.set_value("settings", "music_vol", music_vol)
	cfg.set_value("settings", "sfx_vol", sfx_vol)
	cfg.set_value("settings", "fps_overlay", fps_overlay_on())
	for n in best:
		cfg.set_value("best", "level%d" % n, best[n])
	cfg.set_value("souvenirs", "got", souvenirs.keys())
	cfg.set_value("shop", "wallet", wallet)
	cfg.set_value("shop", "owned", owned)
	cfg.set_value("shop", "outfit", outfit)
	cfg.set_value("shop", "hat", hat)
	cfg.set_value("progress", "tutorial_seen", tutorial_seen)
	cfg.set_value("progress", "story_seen", story_seen)
	cfg.set_value("progress", "intro_seen", intro_seen.keys())
	cfg.set_value("rewards", "achieved", achieved.keys())
	cfg.set_value("daily", "last", daily_last)
	cfg.set_value("daily", "streak", daily_streak)
	cfg.set_value("economy", "tickets", tickets)
	var wb := worlds_bought.keys()
	wb.sort()
	cfg.set_value("economy", "worlds", wb)
	cfg.set_value("economy", "full", full_version)
	cfg.set_value("economy", "gift_last", gift_last)
	cfg.set_value("economy", "ad_day", ad_day)
	cfg.set_value("economy", "ad_count", ad_count)
	cfg.set_value("economy", "login_day", login_day)
	cfg.set_value("economy", "ad_total_day", ad_total_day)
	cfg.set_value("economy", "ad_total", ad_total)
	cfg.set_value("economy", "ad_items", ad_items)
	note_today()
	cfg.set_value("economy", "day7_doubled", day7_doubled)
	cfg.set_value("economy", "last_seen", last_seen)
	cfg.set_value("economy", "nowruz_year", nowruz_year)
	cfg.set_value("economy", "sessions", sessions)
	cfg.set_value("economy", "completions", completions)
	_write_sealed(cfg)


func today_key() -> String:
	if daily_date_override != "":
		return daily_date_override
	var d := Time.get_date_dict_from_system()
	return "%04d-%02d-%02d" % [d.year, d.month, d.day]


func _day_number(key: String) -> int:
	return int(Time.get_unix_time_from_datetime_string(key + "T12:00:00") / 86400)


## Today's challenge: {"level", "kind" ("coins" | "time" | "nohit"), "value", "text"}.
## Seeded by the date, so it stays the same all day and changes at midnight.
func daily_challenge() -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(today_key() + "naghi")
	var pool := open_in_order()
	var level: int = pool[rng.randi_range(0, pool.size() - 1)]
	var kind: String = ["coins", "time", "nohit"][rng.randi_range(0, 2)]
	var c := {"level": level, "kind": kind, "value": 0.0}
	var where := "مرحلهٔ %s" % fa(pos_of(level))
	match kind:
		"coins":
			c.value = [60.0, 70.0, 80.0][rng.randi_range(0, 2)]
			c.text = "%s را با دست‌کم %s٪ سکه‌ها تمام کن" % [where, fa(int(c.value))]
		"time":
			c.value = daily_time_goal(level)
			c.text = "%s را زیر %s تمام کن" % [where, fa_time(c.value)]
		_:
			c.text = "%s را بدون از دست دادن حتی یک دل تمام کن" % where
	return c


## v0.12 levels are 1.6-2x longer: the "finish fast" goal is never under the level's par time + 15 s
## (par = the third star's time, see level.par_time(), from the remixed length in scripts/level_ext.gd).
func daily_time_goal(id: int) -> float:
	var v := float(DAILY_PAR.get(id, 120.0))
	var ext: Dictionary = preload("res://scripts/level_ext.gd").EXT
	if ext.has(id):
		v = maxf(v, ceilf((float(ext[id].end) / 230.0 + 10.0) / 5.0) * 5.0 + 15.0)
	return v


func daily_done_today() -> bool:
	return daily_last == today_key()


## Streak as it stands today: it survives while the last success was today or yesterday.
func current_streak() -> int:
	if daily_last == "":
		return 0
	return daily_streak if _day_number(today_key()) - _day_number(daily_last) <= 1 else 0


func start_daily() -> void:
	daily_active = true
	goto_level(int(daily_challenge().level))


## Called on a win. -1 = not playing the daily, 0 = goal missed, 1 = goal met.
func daily_check(coins: int, total: int, time_s: float, no_hit: bool) -> int:
	if not daily_active:
		return -1
	var c := daily_challenge()
	if int(c.level) != current_level:
		return -1
	var ok := false
	match c.kind:
		"coins": ok = coins * 100.0 >= total * float(c.value)
		"time": ok = time_s <= float(c.value)
		_: ok = no_hit
	if not ok:
		return 0
	daily_active = false
	if not daily_done_today() and not clock_back():
		daily_streak = current_streak() + 1
		daily_last = today_key()
		tickets += DAILY_CHALLENGE_TICKETS   # v1.0: one ticket, once a day (clock guard above)
		_save()
	return 1


## Short haptic tick on phones (VIBRATE permission is enabled in the Android preset).
func buzz(ms: int) -> void:
	if vibrate_on and OS.has_feature("mobile") and not screenshot_mode:
		Input.vibrate_handheld(ms)


## Sets anchors and offsets explicitly (anchors first, without Godot re-deriving offsets).
func place(c: Control, anchors: Array, offsets := [0, 0, 0, 0]) -> void:
	# two passes: Godot clamps an anchor that would cross its opposite one
	for _pass in 2:
		for i in 4:
			c.set_anchor(i, anchors[i], true, false)
	for i in 4:
		c.set_offset(i, offsets[i])


func full(c: Control) -> void:
	place(c, [0, 0, 1, 1])


# ---------- small UI factory helpers shared by menus/overlays ----------

func make_label(text: String, size: int, color := Color.WHITE, outline := 10) -> Label:
	var l := Label.new()
	l.text = text
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_outline_color", Color(0.25, 0.12, 0.04))
	l.add_theme_constant_override("outline_size", outline)
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.35))
	l.add_theme_constant_override("shadow_offset_y", 4)
	return l


func make_button(text: String, size := Vector2(340, 96)) -> TextureButton:
	var b := TextureButton.new()
	b.texture_normal = load("res://assets/ui/button.png")
	b.ignore_texture_size = true
	b.stretch_mode = TextureButton.STRETCH_SCALE
	b.custom_minimum_size = size
	b.pivot_offset = size / 2
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var l := make_label(text, int(size.y * 0.38), Color(1, 0.97, 0.85), 8)
	full(l)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(l)
	b.button_down.connect(func():
		b.scale = Vector2(0.94, 0.94)
		play_sfx("click"))
	b.button_up.connect(func(): b.scale = Vector2.ONE)
	return b


## v0.13.2 a counter: icon (coin / star / ticket) + a Persian number. The number label is the child
## named "Value"; set its text with Game.fa(...).
func make_counter(kind: String, text: String, size: int = 28, color := Color(1, 0.95, 0.7)) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", int(size * 0.3))
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var ic: Control
	if kind == "ticket":
		ic = TicketIcon.new()
	else:
		var tr := TextureRect.new()
		tr.texture = load("res://assets/ui/star.png" if kind == "star" else "res://assets/ui/coin_icon.png")
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ic = tr
	ic.name = "Icon"
	ic.custom_minimum_size = Vector2(size * 1.3, size * 1.3)
	ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(ic)
	var l := make_label(text, size, color, maxi(5, int(size * 0.25)))
	l.name = "Value"
	row.add_child(l)
	return row


## A small drawn ticket (no new texture): notched sides, a perforation, a star on the stub.
class TicketIcon extends Control:
	func _draw() -> void:
		var w := size.x * 0.92
		var h := size.y * 0.6
		var r := h * 0.2
		draw_set_transform(size / 2.0, -0.2, Vector2.ONE)
		var pts := PackedVector2Array([Vector2(-w / 2, -h / 2), Vector2(w / 2, -h / 2)])
		for i in 9:   # right notch
			var t := PI * i / 8.0
			pts.append(Vector2(w / 2 - r * sin(t), -r * cos(t)))
		pts.append(Vector2(w / 2, h / 2))
		pts.append(Vector2(-w / 2, h / 2))
		for i in 9:   # left notch
			var t := PI * i / 8.0
			pts.append(Vector2(-w / 2 + r * sin(t), r * cos(t)))
		var dark := Color(0.35, 0.16, 0.03)
		var outline := pts.duplicate()
		outline.append(pts[0])
		draw_colored_polygon(pts, Color(1.0, 0.66, 0.18))
		draw_rect(Rect2(-w / 2 + 2, -h / 2 + 2, w - 4, h * 0.22), Color(1, 0.85, 0.45, 0.8))
		draw_polyline(outline, dark, maxf(1.5, size.y * 0.06), true)
		var px := w * 0.2
		var y := -h / 2 + 3.0
		while y < h / 2 - 3.0:   # perforation
			draw_line(Vector2(px, y), Vector2(px, minf(y + h * 0.1, h / 2 - 3.0)), Color(dark, 0.7), maxf(1.0, size.y * 0.04))
			y += h * 0.18
		var st := PackedVector2Array()
		for i in 10:
			var a := -PI / 2 + PI * i / 5.0
			var rr := h * (0.3 if i % 2 == 0 else 0.13)
			st.append(Vector2(-w * 0.12, 0) + Vector2(cos(a), sin(a)) * rr)
		draw_colored_polygon(st, Color(0.85, 0.2, 0.12))


func make_panel(size: Vector2) -> NinePatchRect:
	var p := NinePatchRect.new()
	p.texture = load("res://assets/ui/panel.png")
	p.patch_margin_left = 48
	p.patch_margin_right = 48
	p.patch_margin_top = 44
	p.patch_margin_bottom = 44
	p.custom_minimum_size = size
	p.size = size
	return p


# --- v1.0 save integrity: the file carries [integrity] sum = sha256(SAVE_SALT + the rest of the file).
# Every save first copies the current (valid) file to SAVE_BAK. A file whose sum is wrong, or that has
# no sum while a sealed backup exists, is not trusted: the backup is loaded instead (and written back).
# A save with no sum and no backup is an old (pre-1.0) save: accepted once and sealed on the next save.
const SAVE_BAK := "user://progress.bak.cfg"
const SAVE_SALT := "naghi-maamooli-1.0"
var save_rejected := 0          # tests: how many tampered files load_save() refused


## The text a ConfigFile settles on after a few parse/encode rounds (so float printing can never make
## a good save look tampered).
static func _canon(text: String) -> String:
	for k in 3:
		var c := ConfigFile.new()
		if c.parse(text) != OK:
			return text
		text = c.encode_to_text()
	return text


static func _seal_sum(body: String) -> String:
	return (SAVE_SALT + _canon(body)).sha256_text()


## "ok", "legacy" (no sum), "bad" or "missing" for the file at path; fills cfg when it is ok/legacy.
func _read_checked(path: String, cfg: ConfigFile) -> String:
	if not FileAccess.file_exists(path):
		return "missing"
	var c := ConfigFile.new()
	if c.load(path) != OK:
		return "bad"
	var sum := str(c.get_value("integrity", "sum", ""))
	if c.has_section("integrity"):
		c.erase_section("integrity")
	if sum != "" and sum != _seal_sum(c.encode_to_text()):
		return "bad"
	cfg.clear()
	if cfg.parse(c.encode_to_text()) != OK:
		return "bad"
	return "ok" if sum != "" else "legacy"


## Loads the save into cfg with the integrity check; returns OK or an error (never crashes).
func load_save(cfg: ConfigFile) -> Error:
	var st := _read_checked(SAVE_PATH, cfg)
	if st == "ok":
		return OK
	if st == "missing":
		return ERR_FILE_NOT_FOUND
	var bak_cfg := ConfigFile.new()
	var bst := _read_checked(SAVE_BAK, bak_cfg)
	if st == "legacy" and bst == "missing":
		return OK                       # an old save from before 1.0
	save_rejected += 1
	push_warning("save file failed its integrity check; restoring the backup")
	if bst == "ok":
		cfg.clear()
		cfg.parse(bak_cfg.encode_to_text())
		_write_file(SAVE_PATH, _sealed_text(bak_cfg))
		return OK
	cfg.clear()
	return ERR_FILE_CORRUPT


func _sealed_text(cfg: ConfigFile) -> String:
	var c := ConfigFile.new()
	c.parse(cfg.encode_to_text())
	if c.has_section("integrity"):
		c.erase_section("integrity")
	var body := c.encode_to_text()
	c.set_value("integrity", "sum", _seal_sum(body))
	return c.encode_to_text()


func _write_file(path: String, text: String) -> void:
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f:
		f.store_string(text)
		f.close()


func _write_sealed(cfg: ConfigFile) -> void:
	var cur := ConfigFile.new()
	if _read_checked(SAVE_PATH, cur) == "ok":
		_write_file(SAVE_BAK, _sealed_text(cur))
	_write_file(SAVE_PATH, _sealed_text(cfg))
