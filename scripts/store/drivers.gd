extends RefCounted
## v1.0: picks the store and ad drivers. The real Poolakey / Adivery drivers need their Android plugins
## (gradle build + INTERNET), which are NOT in this build. Until the owner fills store_config.cfg AND the
## plugin singleton is present, the fake drivers stay. Interstitials stay off (Game.INTERSTITIAL_ENABLED).

const CONFIG_PATH := "res://store_config.cfg"
const POOLAKEY_SINGLETON := "GodotPoolakey"
const ADIVERY_SINGLETON := "GodotAdivery"


## Reads the owner's config; missing file or keys -> empty strings.
static func read_config(path: String = CONFIG_PATH) -> Dictionary:
	var c := ConfigFile.new()
	var ok := c.load(path) == OK
	return {
		"rsa": str(c.get_value("bazaar", "rsa_public_key", "")).strip_edges() if ok else "",
		"ad_app": str(c.get_value("adivery", "app_id", "")).strip_edges() if ok else "",
		"ad_rewarded": str(c.get_value("adivery", "rewarded_placement_id", "")).strip_edges() if ok else "",
	}


## Why the real store driver is (not) used: "empty_config", "no_plugin" or "ready".
static func store_state(cfg: Dictionary) -> String:
	if str(cfg.get("rsa", "")) == "":
		return "empty_config"
	if not Engine.has_singleton(POOLAKEY_SINGLETON):
		return "no_plugin"
	return "ready"


static func ads_state(cfg: Dictionary) -> String:
	if str(cfg.get("ad_app", "")) == "" or str(cfg.get("ad_rewarded", "")) == "":
		return "empty_config"
	if not Engine.has_singleton(ADIVERY_SINGLETON):
		return "no_plugin"
	return "ready"


## The store driver for this build. Only the fake exists for 1.0, so "ready" still falls back to it
## with a warning until the plugin round adds poolakey_store.gd with the same four functions.
static func make_store(cfg: Dictionary):
	var st := store_state(cfg)
	if st != "empty_config":
		push_warning("store config filled but real driver not in this build (%s); fake store kept" % st)
	return preload("res://scripts/store/fake_store.gd").new()


static func make_ads(cfg: Dictionary):
	var st := ads_state(cfg)
	if st != "empty_config":
		push_warning("ad config filled but real driver not in this build (%s); fake ads kept" % st)
	return preload("res://scripts/store/fake_ads.gd").new()
