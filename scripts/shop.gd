extends ColorRect
## v0.8 «فروشگاه»: spend the in-game coin wallet (Game.wallet) on Game.SHOP_ITEMS.
## In-game coins only - there is no real money, no in-app purchase and no payment SDK anywhere.
## Opened from the main menu (ShopButton). Node names are used by tests/smoke.gd.

var _wallet_label: Label
var _msg: Label
var _list: VBoxContainer


func _ready() -> void:
	name = "ShopPanel"
	color = Color(0, 0, 0, 0.6)
	Game.full(self)
	var panel := Game.make_panel(Vector2(1040, 600))
	Game.place(panel, [0.5, 0.5, 0.5, 0.5], [-520, -300, 520, 300])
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
	_list = VBoxContainer.new()
	_list.add_theme_constant_override("separation", 8)
	box.add_child(_list)
	_msg = Game.make_label("فقط با سکه‌های خود بازی؛ هر مرحله، سکه‌های بیشتر از رکوردت را به کیف می‌ریزد.", 22, Color(1, 1, 1, 0.85), 6)
	_msg.name = "ShopMessage"
	_msg.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_msg.custom_minimum_size = Vector2(940, 0)
	box.add_child(_msg)
	var close := Game.make_button("بستن", Vector2(220, 76))
	close.name = "ShopClose"
	close.pressed.connect(queue_free)
	box.add_child(close)
	refresh()


func refresh() -> void:
	_wallet_label.text = "سکه‌های تو: %s" % Game.fa(Game.wallet)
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
