extends RefCounted
## Phase B: FAKE payment driver (stand-in for Poolakey / Cafe Bazaar in-app billing).
## No SDK, no RSA key, no network. In a debug build a purchase "succeeds" at once so the flow can be
## tested; in a release build it always answers "unavailable", so a release can never give the full
## version away. The real Poolakey driver must have the same functions: purchase, consume, owned_skus,
## price_of.

## v1.0: ticket packs bought but not consumed yet. Like Bazaar, the same pack can't be bought again
## until it has been consumed.
var unconsumed: Array = []
## v1.0: non-consumable SKUs bought in this run (the full version), answered by owned_skus().
var owned: Array = []


## Calls done.call(result) with result "" (bought), "owned" (not consumed yet / already owned),
## "unavailable" or "cancelled".
func purchase(sku: String, done: Callable) -> void:
	if not OS.is_debug_build():
		done.call("unavailable")
		return
	if sku in unconsumed or sku in owned:
		done.call("owned")
		return
	print("FAKE STORE purchase ", sku)
	if sku == Game.FULL_SKU:
		owned.append(sku)
	else:
		unconsumed.append(sku)
	done.call("")


## v1.0: marks a bought ticket pack as used so it can be bought again. done.call(result): "" or "not_owned".
func consume(sku: String, done: Callable) -> void:
	if not sku in unconsumed:
		done.call("not_owned")
		return
	unconsumed.erase(sku)
	done.call("")


## The SKUs the store says this player already owns (restore after reinstall). Game.restore_purchases()
## only acts on FULL_SKU, so an unconsumed pack never gives tickets again.
func owned_skus() -> Array:
	return owned + unconsumed


## v1.0: the store's own price text for a SKU, e.g. "۴۹٬۰۰۰ تومان"; "" when unknown or when the store
## can't sell (release build with this fake driver). The shop shows "—" for "".
func price_of(sku: String) -> String:
	if not OS.is_debug_build():
		return ""
	var toman := 0
	if sku == Game.FULL_SKU:
		toman = Game.FULL_PRICE_TOMAN
	elif Game.TICKET_PACKS.has(sku):
		toman = int(Game.TICKET_PACKS[sku][1])
	if toman <= 0:
		return ""
	var s := str(toman)
	var out := ""
	for i in s.length():
		if i > 0 and (s.length() - i) % 3 == 0:
			out += "٬"
		out += s[i]
	return Game.fa(out) + " تومان"
