extends RefCounted
## Parmakla (ya da fareyle) yatay kaydırmayı tanır: kitapta sayfa çevirmek, dükkânda sekme
## değiştirmek için. Dokunmatik ekranda dokunuşlar fare olayı olarak da gelir; ikisi aynı yoldan geçer.

const ESIK := 36.0  # piksel (480x270 ekranda): bundan kısa kayma dokunuş sayılır
const YATAYLIK := 1.4  # yatay kayma dikeyin en az bu katı olmalı; çapraz ya da dikey sayılmaz

var _bas = null  # Vector2: parmağın indiği yer; basılı değilse null
var _dugme: BaseButton  # parmağın indiği düğme: kaydırınca tıklanmış sayılmasın




## Olayı (_input'tan) işler. Parmak sola kaydırılıp kalktıysa 1 (sonraki sayfa), sağa kaydırıldıysa -1,
## değilse 0. Kaydırma başladığı düğmeye tıklama sayılmaz: düğme bırakılırken bir anlığına kapatılır.
## Sayfayı çevirmek gibi düğmeleri gizleyen işler call_deferred ile yapılmalı.
func olay(e: InputEvent, gorunum: Viewport) -> int:
	var f := e as InputEventMouseButton
	if f == null or f.button_index != MOUSE_BUTTON_LEFT:
		return 0
	if f.pressed:
		_bas = f.position
		_dugme = gorunum.gui_get_hovered_control() as BaseButton
		return 0
	if _bas == null:
		return 0
	var yon := yon_bul(_bas, f.position)
	_bas = null
	if yon != 0 and is_instance_valid(_dugme) and not _dugme.disabled:
		_dugme.disabled = true
		_dugme.set_deferred("disabled", false)
	_dugme = null
	return yon


static func yon_bul(bas: Vector2, son: Vector2) -> int:
	var k := son - bas
	if absf(k.x) < ESIK or absf(k.x) < absf(k.y) * YATAYLIK:
		return 0
	return -1 if k.x > 0 else 1
