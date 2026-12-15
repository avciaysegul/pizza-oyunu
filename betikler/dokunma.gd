extends RefCounted
## Dokunmatik ekran (ve fare) ile yürüme: parmak kaydırılınca kaydırılan yöne, kısa bir dokunuşta
## aşçıya göre dokunulan yöne bir kare. Ekran koordinatlarıyla çalışır, kurallara dokunmaz.

const KAYDIRMA_ESIGI := 12.0  # piksel: bundan uzun kaydırma "kaydırma", kısası "dokunma" sayılır
const ASCI_YARICAPI := 10.0  # aşçının tam üstüne dokunmak bir şey yapmaz
const SURUKLEME_ADIMI := 22.0  # piksel: parmak basılıyken bu kadar kayınca aşçı bir kare yürür


## Parmak basılıyken sürüklendikçe yürüme: son adımın yerinden SURUKLEME_ADIMI kadar uzaklaşınca
## o yöne bir kare; parmağı kaldırmadan art arda yürünür. Daha az kaydıysa Vector2i.ZERO.
static func surukleme(bas: Vector2, simdi: Vector2) -> Vector2i:
	var kayma := simdi - bas
	if kayma.length() < SURUKLEME_ADIMI:
		return Vector2i.ZERO
	return _baskin_yon(kayma)


## Parmağın indiği ve kalktığı yerlere göre yürüme yönü; yürünmeyecekse Vector2i.ZERO.
static func yon(bas: Vector2, son: Vector2, asci: Vector2) -> Vector2i:
	var kayma := son - bas
	if kayma.length() >= KAYDIRMA_ESIGI:
		return _baskin_yon(kayma)
	var fark := son - asci
	if fark.length() < ASCI_YARICAPI:
		return Vector2i.ZERO
	return _baskin_yon(fark)


## Yatay ve dikeyden hangisi büyükse o yöndeki birim adım.
static func _baskin_yon(v: Vector2) -> Vector2i:
	if absf(v.x) >= absf(v.y):
		return Vector2i(int(signf(v.x)), 0)
	return Vector2i(0, int(signf(v.y)))
