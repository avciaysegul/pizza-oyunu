extends RefCounted
## Kediyi sevmek: kediye dokununca (ya da tıklayınca) kedi keyifle iki kez yaylanır, başından pembe
## kalpler yükselip söner. Ses değişmez: kedinin kendi miyavı çalar (çalmak çizenin işi).
## Oyun, ana menü ve ayarlar ekranındaki kediler kullanır; her kedinin kendi Sevme'si olur.

const SURE := 1.4  # saniye: kalpler bu sürede yükselip söner
const YAYLANMA_SURESI := 0.55
const KALP := Color("ff5d8f")
const KALP_KONTURU := Color("2b1d16")

var _zaman := -1.0  # sevileli geçen süre; sevilmiyorsa eksi


## Sevmeyi (yeniden) başlatır.
func sev() -> void:
	_zaman = 0.0


func suruyor() -> bool:
	return _zaman >= 0.0


func ilerlet(delta: float) -> void:
	if _zaman >= 0.0:
		_zaman += delta
		if _zaman > SURE:
			_zaman = -1.0


## Kedinin o anki ölçeği: yaylanırken biraz geniş ve basık, sonra biraz dar ve uzun; giderek söner.
## Az hareket ayarında kedi yaylanmaz.
func olcek(az_hareket := false) -> Vector2:
	if _zaman < 0.0 or _zaman > YAYLANMA_SURESI or az_hareket:
		return Vector2.ONE
	var t := _zaman / YAYLANMA_SURESI  # 0'dan 1'e
	var s := sin(t * TAU * 2.0) * (1.0 - t) * 0.14
	return Vector2(1.0 + s, 1.0 - s)


## Kedinin çizildiği dikdörtgen, yaylanırken: tabanı yerinde, ortası aynı hizada kalır.
func alan(r: Rect2, az_hareket := false) -> Rect2:
	var boy := r.size * olcek(az_hareket)
	return Rect2(Vector2(r.get_center().x - boy.x / 2, r.end.y - boy.y), boy)


## Kedinin başının üstünden yükselen üç kalp. bas: başın üst ortası; boy: bir kalbin eni.
## Az hareket ayarında kalpler yükselmez, başın üstünde belirip söner.
func kalpleri_ciz(ci: CanvasItem, bas: Vector2, boy: float, az_hareket := false) -> void:
	if _zaman < 0.0:
		return
	for i in 3:
		var t := (_zaman - i * 0.18) / (SURE - 0.36)  # her kalp biraz sonra çıkar; 0'dan 1'e
		if t < 0.0 or t > 1.0:
			continue
		var kay := Vector2((i - 1) * boy * 0.9, -boy * 0.6)
		if not az_hareket:
			kay = Vector2((i - 1) * boy * 0.9 + sin(t * 9.0 + i) * boy * 0.25, -boy * 0.3 - t * boy * 2.6)
		var renk := KALP
		renk.a = 1.0 - t * t
		var kontur := KALP_KONTURU
		kontur.a = renk.a * 0.8
		kalp(ci, bas + kay, boy * (0.6 + 0.4 * minf(t * 5.0, 1.0)), renk, kontur)


## Ortası m, eni boy olan bir kalp.
static func kalp(ci: CanvasItem, m: Vector2, boy: float, renk: Color, kontur := Color.TRANSPARENT) -> void:
	var r := boy * 0.27
	var sol := m + Vector2(-r, -r * 0.4)
	var sag := m + Vector2(r, -r * 0.4)
	var uc := m + Vector2(0, boy * 0.55)
	if kontur.a > 0.0:  # kontur: biraz büyük, koyu bir kalp arkada
		ci.draw_circle(sol, r + 0.8, kontur)
		ci.draw_circle(sag, r + 0.8, kontur)
		ci.draw_colored_polygon(PackedVector2Array([m + Vector2(-2 * r - 0.8, -r * 0.2),
				m + Vector2(2 * r + 0.8, -r * 0.2), uc + Vector2(0, 1.2)]), kontur)
	ci.draw_circle(sol, r, renk)
	ci.draw_circle(sag, r, renk)
	ci.draw_colored_polygon(PackedVector2Array([m + Vector2(-2 * r, -r * 0.2), m + Vector2(2 * r, -r * 0.2), uc]), renk)
