extends RefCounted
## Phase B: FAKE rewarded-ad driver (stand-in for the ad SDK; no SDK, no App/Zone ID, no network).
## Debug build: the "ad" is watched to the end at once. Release build: "unavailable", so no free
## reward can leak into a store build before the real driver exists.

## Calls done.call(result) with result "" (watched to the end), "unavailable" or "skipped".
func show_rewarded(done: Callable) -> void:
	if not OS.is_debug_build():
		done.call("unavailable")
		return
	print("FAKE AD watched")
	done.call("")
