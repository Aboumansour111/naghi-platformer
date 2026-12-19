extends ColorRect
## v0.8 «فروشگاه»: spend the in-game coin wallet (Game.wallet) on Game.SHOP_ITEMS.
## Coin items are bought with in-game coins only. Phase B adds a ticket row (daily gift, rewarded ad,
## full version) that goes through Game's store / ad drivers - for now the fake ones in scripts/store.
## Opened from the main menu (ShopButton). Node names are used by tests/smoke.gd.

var _wallet_label: Label
var _msg: Label
var _list: VBoxContainer
var _tickets_label: Label
var _stars_label: Label
var _full_label: Label
var _ticket_row: HBoxContainer
var _pack_row: HBoxContainer


func _ready() -> void:
	name = "ShopPanel"
	color = Color(0, 0, 0, 0.6)
	Game.full(self)
	var panel := Game.make_panel(Vector2(1100, 690))
	Game.place(panel, [0.5, 0.5, 0.5, 0.5], [-550, -345, 550, 345])
	add_child(panel)
	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 10)
	Game.place(box, [0, 0, 1, 1], [40, 26, -40, -26])
	panel.add_child(box)
	box.add_child(Game.make_label("فروشگاه", Game.FS.head, Color(1.0, 0.86, 0.35), 10))
	var head := HBoxContainer.new()   # v0.13.2 coin, star and ticket counters with icons, one row
	head.name = "ShopCounters"
	head.alignment = BoxContainer.ALIGNMENT_CENTER
	head.add_theme_constant_override("separation", 44)
	box.add_child(head)
	var wc := Game.make_counter("coin", "", Game.FS.big)
	wc.name = "ShopWallet"
	head.add_child(wc)
	_wallet_label = wc.get_node("Value")
	var sc := Game.make_counter("star", "", Game.FS.big)
	sc.name = "ShopStars"
	head.add_child(sc)
	_stars_label = sc.get_node("Value")
	var tc := Game.make_counter("ticket", "", Game.FS.big, Color(1, 0.85, 0.55))
	tc.name = "ShopTickets"
	head.add_child(tc)
	_tickets_label = tc.get_node("Value")
	_full_label = Game.make_label("نسخهٔ کامل داری", Game.FS.small, Color(0.75, 1.0, 0.6), 6)
	head.add_child(_full_label)
	_ticket_row = HBoxContainer.new()
	_ticket_row.name = "TicketRow"
	_ticket_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_ticket_row.add_theme_constant_override("separation", 14)
	box.add_child(_ticket_row)
	_pack_row = HBoxContainer.new()   # v0.13 ticket packs (fake store driver)
	_pack_row.name = "PackRow"
	_pack_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_pack_row.add_theme_constant_override("separation", 14)
	box.add_child(_pack_row)
	_list = VBoxContainer.new()
	_list.add_theme_constant_override("separation", 8)
	box.add_child(_list)
	_msg = Game.make_label("سکه‌ها فقط امتیاز و ستاره‌اند؛ خریدها با بلیت است.", 22, Color(1, 1, 1, 0.85), 6)
	_msg.name = "ShopMessage"
	_msg.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_msg.custom_minimum_size = Vector2(940, 0)
	box.add_child(_msg)
	var bottom := HBoxContainer.new()
	bottom.alignment = BoxContainer.ALIGNMENT_CENTER
	bottom.add_theme_constant_override("separation", 20)
	box.add_child(bottom)
	var wr := Game.make_button("کمد لباس", Vector2(260, 76))   # v0.13 wardrobe
	wr.name = "WardrobeButton"
	wr.pressed.connect(open_wardrobe)
	bottom.add_child(wr)
	var ac := Game.make_button("دستاوردها", Vector2(240, 76))
	ac.name = "AchievementsButton"
	ac.pressed.connect(open_achievements)
	bottom.add_child(ac)
	var close := Game.make_button("بستن", Vector2(220, 76))
	close.name = "ShopClose"
	close.pressed.connect(queue_free)
	bottom.add_child(close)
	refresh()


func open_wardrobe() -> Node:
	var w: Node = preload("res://scripts/wardrobe.gd").new()
	add_child(w)
	w.tree_exited.connect(func():
		if is_inside_tree():
			refresh())
	return w


func open_achievements() -> Node:
	var p := ColorRect.new()
	p.name = "AchievementsPanel"
	p.color = Color(0, 0, 0, 0.7)
	Game.full(p)
	var panel := Game.make_panel(Vector2(1100, 690))
	Game.place(panel, [0.5, 0.5, 0.5, 0.5], [-550, -345, 550, 345])
	p.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 4)
	Game.place(box, [0, 0, 1, 1], [36, 18, -36, -18])
	panel.add_child(box)
	box.add_child(Game.make_label("دستاوردها (%s از %s)" % [Game.fa(Game.achieved.size()), Game.fa(Game.ACHIEVEMENTS.size())], 36, Color(1.0, 0.86, 0.35), 6))
	for id in Game.ACHIEVEMENTS:
		var a: Dictionary = Game.ACHIEVEMENTS[id]
		var got := Game.achieved.has(id)
		var reward := "%s بلیت" % Game.fa(int(a.get("tickets", 0)))
		if a.has("item"):
			reward += " + " + str(Game.Outfits.ITEMS[a.item].name)
		var l := Game.make_label("%s %s: %s  (%s)" % ["گرفتی!" if got else "•", str(a.name), str(a.desc), reward], 21, Color(0.75, 1.0, 0.6) if got else Color(1, 1, 1, 0.8), 3)
		l.name = "Ach_" + str(id)
		box.add_child(l)
	var close := Game.make_button("بستن", Vector2(200, 60))
	close.name = "AchievementsClose"
	close.pressed.connect(p.queue_free)
	box.add_child(close)
	add_child(p)
	return p


func refresh() -> void:
	_wallet_label.text = Game.fa(Game.wallet)
	_stars_label.text = "%s از %s" % [Game.fa(Game.total_stars()), Game.fa(Game.STAR_MAX)]
	_refresh_tickets()
	for c in _list.get_children():
		_list.remove_child(c)   # v1.0: out of the row first, so a second refresh in the same frame keeps the names
		c.queue_free()
	if Game.SHOP_ITEMS.is_empty():
		_list.add_child(Game.make_label("به‌زودی…", 28, Color.WHITE, 6))
		return
	for id in Game.SHOP_ITEMS:
		_list.add_child(_make_row(str(id), Game.SHOP_ITEMS[id]))


func _make_row(id: String, it: Dictionary) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.name = "ShopRow_" + id
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 16)
	var have := int(Game.owned.get(id, 0))
	var label := str(it.name) + Game.SEP + "%s بلیت" % Game.fa(int(it.price))
	if it.kind == "consumable" and have > 0:
		label += Game.SEP + "داری: %s" % Game.fa(have)
	var l := Game.make_label(label, Game.FS.body, Color.WHITE, 6)
	l.custom_minimum_size = Vector2(560, 0)
	row.add_child(l)
	if it.kind == "outfit" and have > 0:
		var on := Game.outfit == id
		var wb := Game.make_button("درش بیار" if on else "بپوش", Vector2(200, 64))
		wb.name = "Wear_" + id
		wb.pressed.connect(func():
			Game.wear("" if on else id)
			refresh())
		row.add_child(wb)
	else:
		var b := Game.make_button("بخر", Vector2(200, 64))
		b.name = "Buy_" + id
		b.pressed.connect(func(): try_buy(id))
		row.add_child(b)
	return row


## Returns Game.buy's answer and shows it ("" = bought).
func try_buy(id: String) -> String:
	var r := Game.buy(id)
	match r:
		"":
			_msg.text = "خریدی! %s" % str(Game.SHOP_ITEMS[id].desc)
		"tickets":
			_msg.text = "بلیت‌هات کافی نیست؛ هدیهٔ روزانه، دستاوردها و تبلیغ بلیت می‌دهند."
		"owned":
			_msg.text = "این را داری."
	refresh()
	return r


# ---------------------------------------------------------------- Phase B: tickets

func _refresh_tickets() -> void:
	_tickets_label.text = Game.fa(Game.tickets)
	_full_label.visible = Game.full_version
	for c in _ticket_row.get_children():
		_ticket_row.remove_child(c)   # v1.0: out of the row first, so a second refresh in the same frame keeps the names
		c.queue_free()
	var nd := Game.next_login_day()
	if Game.day7_double_ready():
		var dbl := _small_button("روز هفتم: دو برابرش کن (تبلیغ)", "DoubleButton")
		dbl.pressed.connect(func(): double_day7())
	else:
		var gift := _small_button("هدیهٔ روز %s از ۷: +%s بلیت" % [Game.fa(nd), Game.fa(int(Game.LOGIN_REWARDS[nd - 1]))] if Game.gift_ready() else "هدیهٔ امروز را گرفتی (روز %s)" % Game.fa(Game.login_day), "GiftButton")
		gift.disabled = not Game.gift_ready()
		gift.modulate = Color.WHITE if Game.gift_ready() else Color(0.65, 0.65, 0.65)
		gift.pressed.connect(func(): claim_gift())
	var left := mini(Game.ads_left_today(), Game.ads_total_left())
	var ad := _small_button("تبلیغ ببین: +%s بلیت (%s از %s)" % [Game.fa(Game.AD_TICKETS), Game.fa(left), Game.fa(Game.AD_MAX_PER_DAY)], "AdButton")
	ad.modulate = Color.WHITE if left > 0 else Color(0.65, 0.65, 0.65)
	ad.pressed.connect(func(): watch_ad())
	if not Game.full_version:
		var full := _small_button("نسخهٔ کامل: %s" % price_text(Game.FULL_SKU), "FullButton")
		full.texture_normal = load("res://assets/ui/button_play.png")
		full.pressed.connect(func(): buy_full())
	for c in _pack_row.get_children():
		_pack_row.remove_child(c)   # v1.0: out of the row first, so a second refresh in the same frame keeps the names
		c.queue_free()
	for sku in Game.TICKET_PACKS:
		var pk: Array = Game.TICKET_PACKS[sku]
		var b := Game.make_button("%s بلیت: %s" % [Game.fa(int(pk[0])), price_text(str(sku))], Vector2(330, 64))
		b.name = "Pack_" + str(sku)
		(b.get_child(0) as Label).add_theme_font_size_override("font_size", 21)
		b.pressed.connect(func(): buy_pack(str(sku)))
		_pack_row.add_child(b)


func _small_button(text: String, nm: String) -> TextureButton:
	var b := Game.make_button(text, Vector2(330, 70))
	b.name = nm
	(b.get_child(0) as Label).add_theme_font_size_override("font_size", 21)
	_ticket_row.add_child(b)
	return b


## v1.0: the price text only from the store driver (Game.store.price_of); "—" when there is no store,
## the driver has no price_of, or it gives an empty string.
static func price_text(sku: String) -> String:
	var st = Game.store
	if st == null or not st.has_method("price_of"):
		return "—"
	var t := str(st.price_of(sku))
	return "—" if t.strip_edges() == "" else t


## 49000 -> "۴۹٬۰۰۰"
static func fa_money(n: int) -> String:
	var s := str(n)
	var out := ""
	for i in s.length():
		if i > 0 and (s.length() - i) % 3 == 0:
			out += "٬"
		out += s[i]
	return Game.fa(out)


func claim_gift() -> bool:
	var ok := Game.claim_daily_gift()
	_msg.text = "روز %s از ۷: %s بلیت!%s" % [Game.fa(Game.login_day), Game.fa(Game.last_login_reward), " و تاج طلایی!" if Game.login_day == 7 else ""] if ok else "هدیهٔ امروز را گرفتی؛ فردا دوباره سر بزن (یک روز جا بیفتد، از روز اول)."
	if ok:
		Game.play_sfx("powerup")
	refresh()
	return ok


func watch_ad() -> void:
	Game.watch_ad(func(r: String):
		match r:
			"":
				_msg.text = "ممنون! %s بلیت گرفتی." % Game.fa(Game.AD_TICKETS)
				Game.play_sfx("powerup")
			"limit":
				_msg.text = "تبلیغ امروز تمام شد؛ فردا دوباره."
			_:
				_msg.text = "الان تبلیغی در دسترس نیست."
		if is_inside_tree():
			refresh())


func double_day7() -> void:
	Game.watch_ad_double_day7(func(r: String):
		_msg.text = "دو برابر شد! %s بلیت دیگر." % Game.fa(int(Game.LOGIN_REWARDS[6])) if r == "" else "الان تبلیغی در دسترس نیست."
		if is_inside_tree():
			refresh())


func buy_pack(sku: String) -> void:
	Game.buy_tickets(sku, func(r: String):
		match r:
			"":
				_msg.text = "%s بلیت اضافه شد." % Game.fa(int(Game.TICKET_PACKS[sku][0]))
				Game.play_sfx("powerup")
			"cancelled":
				_msg.text = "خرید لغو شد."
			_:
				_msg.text = "الان پرداخت در دسترس نیست."
		if is_inside_tree():
			refresh())


func buy_full() -> void:
	Game.buy_full_version(func(r: String):
		match r:
			"", "owned":
				_msg.text = "نسخهٔ کامل باز شد: همهٔ دنیاها، ۱۰ بلیت، دوبندهٔ قهرمانی و بی‌تبلیغ میان‌مرحله‌ای!"
				Game.play_sfx("victory")
			"cancelled":
				_msg.text = "خرید لغو شد."
			_:
				_msg.text = "الان پرداخت در دسترس نیست."
		if is_inside_tree():
			refresh())
