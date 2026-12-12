extends RefCounted
## Phase B: FAKE payment driver (stand-in for Poolakey / Cafe Bazaar in-app billing).
## No SDK, no RSA key, no network. In a debug build a purchase "succeeds" at once so the flow can be
## tested; in a release build it always answers "unavailable", so a release can never give the full
## version away. The real Poolakey driver will have the same two functions.

## Calls done.call(result) with result "" (bought), "unavailable" or "cancelled".
func purchase(sku: String, done: Callable) -> void:
	if not OS.is_debug_build():
		done.call("unavailable")
		return
	print("FAKE STORE purchase ", sku)
	done.call("")


## The SKUs the store says this player already owns (restore after reinstall). Fake: none.
func owned_skus() -> Array:
	return []
