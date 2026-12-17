extends ColorRect
## v0.8 «فروشگاه»: spend the in-game coin wallet (Game.wallet) on Game.SHOP_ITEMS.
## Coin items are bought with in-game coins only. Phase B adds a ticket row (daily gift, rewarded ad,
## full version) that goes through Game's store / ad drivers - for now the fake ones in scripts/store.
## Opened from the main menu (ShopButton). Node names are used by tests/smoke.gd.

var _wallet_label: Label
var _msg: Label
var _list: VBoxContainer
var _tickets_label: Label
var _ticket_row: HBoxContainer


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
	box.add_child(Game.make_label("فروشگاه", 46, Color(1.0, 0.86, 0.35), 10))
	_wallet_label = Game.make_label("", 30, Color(1, 0.95, 0.6), 8)
	_wallet_label.name = "ShopWallet"
	box.add_child(_wallet_label)
	_tickets_label = Game.make_label("", 30, Color(1, 0.85, 0.55), 8)
	_tickets_label.name = "ShopTickets"
	box.add_child(_tickets_label)
	_ticket_row = HBoxContainer.new()
	_ticket_row.name = "TicketRow"
	_ticket_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_ticket_row.add_theme_constant_override("separation", 14)
	box.add_child(_ticket_row)
	_list = VBoxContainer.new()
	_list.add_theme_constant_override("separation", 8)
	box.add_child(_list)
	_msg = Game.make_label("فقط با سکه‌های خود بازی؛ هر مرحله، سکه‌های بیشتر از رکوردت را به کیف می‌ریزد.", 22, Color(1, 1, 1, 0.85), 6)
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


func refresh() -> void:
	_wallet_label.text = "سکه‌های تو: %s" % Game.fa(Game.wallet)
	_refresh_tickets()
	for c in _list.get_children():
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
	var label := "%s  ·  %s سکه" % [str(it.name), Game.fa(int(it.price))]
	if it.kind == "consumable" and have > 0:
		label += "  ·  داری: %s" % Game.fa(have)
	var l := Game.make_label(label, 26, Color.WHITE, 6)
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
		"coins":
			_msg.text = "سکه‌هات کافی نیست؛ چند مرحله را با سکهٔ بیشتر تمام کن."
		"owned":
			_msg.text = "این را داری."
	refresh()
	return r


# ---------------------------------------------------------------- Phase B: tickets

func _refresh_tickets() -> void:
	_tickets_label.text = "بلیت‌های تو: %s" % Game.fa(Game.tickets) + ("  ·  نسخهٔ کامل داری" if Game.full_version else "")
	for c in _ticket_row.get_children():
		c.queue_free()
	var gift := _small_button("هدیهٔ روزانه: +%s بلیت" % Game.fa(Game.DAILY_GIFT_TICKETS) if Game.gift_ready() else "هدیهٔ امروز را گرفتی", "GiftButton")
	gift.disabled = not Game.gift_ready()
	gift.modulate = Color.WHITE if Game.gift_ready() else Color(0.65, 0.65, 0.65)
	gift.pressed.connect(func(): claim_gift())
	var left := Game.ads_left_today()
	var ad := _small_button("تبلیغ ببین: +%s بلیت (%s از %s)" % [Game.fa(Game.AD_TICKETS), Game.fa(left), Game.fa(Game.AD_MAX_PER_DAY)], "AdButton")
	ad.modulate = Color.WHITE if left > 0 else Color(0.65, 0.65, 0.65)
	ad.pressed.connect(func(): watch_ad())
	if not Game.full_version:
		var full := _small_button("نسخهٔ کامل: %s تومان" % fa_money(Game.FULL_PRICE_TOMAN), "FullButton")
		full.texture_normal = load("res://assets/ui/button_play.png")
		full.pressed.connect(func(): buy_full())


func _small_button(text: String, nm: String) -> TextureButton:
	var b := Game.make_button(text, Vector2(330, 70))
	b.name = nm
	(b.get_child(0) as Label).add_theme_font_size_override("font_size", 21)
	_ticket_row.add_child(b)
	return b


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
	_msg.text = "هدیهٔ امروز: %s بلیت!" % Game.fa(Game.DAILY_GIFT_TICKETS) if ok else "هدیهٔ امروز را گرفتی؛ فردا دوباره سر بزن."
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


func buy_full() -> void:
	Game.buy_full_version(func(r: String):
		match r:
			"", "owned":
				_msg.text = "نسخهٔ کامل باز شد؛ همهٔ دنیاها مال تو!"
				Game.play_sfx("victory")
			"cancelled":
				_msg.text = "خرید لغو شد."
			_:
				_msg.text = "الان پرداخت در دسترس نیست."
		if is_inside_tree():
			refresh())
