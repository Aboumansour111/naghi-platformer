extends RefCounted
## پس‌زمینه‌های .jpg با واردکنندهٔ Image و با همان بایت‌های اصلی JPEG داخل APK می‌روند
## (بدون بازفشرده‌سازی) و این‌جا به Texture2D تبدیل می‌شوند. پیکسل‌ها با بافت قبلی یکسان است.
## اگر مسیر هنوز به‌صورت بافت وارد شده باشد، همان را برمی‌گرداند.

static var _cache := {}

static func load_tex(path: String) -> Texture2D:
	if _cache.has(path):
		var hit = _cache[path].get_ref()
		if hit != null:
			return hit
	var r = load(path)
	var tex: Texture2D
	if r is Texture2D:
		tex = r
	elif r is Image:
		tex = ImageTexture.create_from_image(r)
	else:
		return null
	_cache[path] = weakref(tex)
	return tex
