extends Node
## Telefonda (dokunmatik ekranda) ıskalanan düğmeler: parmak bir düğmenin hemen yanındaki boş bir yere
## (bir panelin, pencerenin ya da ekranın düğme olmayan bir yerine) değerse, dokunuş YAKALAMA kadar
## yakındaki en yakın düğmeye kaydırılır. Parmak kalkana kadar aynı kayma sürer ki düğme basılı kalsın.
## Dokunuş bir düğmeye, kaydırıcıya, oyun alanına (hiçbir denetimin olmadığı yere) ya da kendi dokunma işi
## olan bir denetime (düzenleyicinin ızgarası ve paleti) düşerse hiçbir şey değişmez.
## Kendi dokunma işi olan bir denetim dokunma_bos_mu(nokta) -> bool yazarsa boş yerlerinde yakalama çalışır.
## Proje ayarlarında "Parmak" adıyla otomatik yüklenir. Bilgisayarda (fareyle) çalışmaz.
##
## Autoload'lar ağacın başında olduğundan _input'u en son onlar alır: ekranların kendi _input'ları (kitapta
## kaydırma, kediyi sevme) parmağın gerçek yerini görür; düğmeler ise kaydırılmış yeri.

const YAKALAMA := 16.0  # ekran pikseli (480x270): telefonda aşağı yukarı bir parmak ucu

## Kaydırılıp yeniden gönderilen olayların aygıt numarası: kendi gönderdiklerimiz yeniden kaydırılmasın.
const AYGIT := 7531

var acik := false
var _kayma := Vector2.ZERO
var _basili := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	acik = DisplayServer.is_touchscreen_available() and DisplayServer.get_name() != "headless"


func _input(olay: InputEvent) -> void:
	if not acik or olay.device == AYGIT:
		return
	var fare := olay as InputEventMouseButton
	if fare and fare.button_index == MOUSE_BUTTON_LEFT:
		if fare.pressed:
			_kayma = hedef(get_tree().root, fare.position) - fare.position
			_basili = true
		_kaydirip_gonder(fare)
		if not fare.pressed:
			_basili = false
			_kayma = Vector2.ZERO
		return
	var hareket := olay as InputEventMouseMotion
	if hareket and _basili:
		_kaydirip_gonder(hareket)


## Olayın yerini değiştirmek düğmelere ulaşmıyor (Godot olayı kendi kopyasıyla işliyor): asıl olay
## durdurulur, kaydırılmış kopyası aynı karenin sonunda ekrana yeniden verilir.
func _kaydirip_gonder(olay: InputEventMouse) -> void:
	if _kayma == Vector2.ZERO:
		return
	var kopya := olay.duplicate() as InputEventMouse
	kopya.position += _kayma
	kopya.global_position += _kayma
	kopya.device = AYGIT
	var gorunum := get_viewport()
	gorunum.set_input_as_handled()
	gorunum.push_input.call_deferred(kopya, true)
	if OS.has_feature("web") and olay is InputEventMouseButton:  # telefonda denemek için iz: window.parmak
		JavaScriptBridge.eval("window.parmak = %s" % JSON.stringify({"yer": str(kopya.position),
				"basili": (olay as InputEventMouseButton).pressed}))


## Dokunuşun gideceği yer: boş bir yere düştüyse yakındaki düğmenin içi, değilse dokunulan yerin kendisi.
static func hedef(kok: Node, nokta: Vector2, yakalama := YAKALAMA) -> Vector2:
	var denetimler := _siradakiler(kok)
	var ustteki := _ustteki(denetimler, nokta)
	if ustteki == null or not _bos_mu(ustteki, nokta):
		return nokta
	var en_iyi := nokta
	var en_yakin := yakalama
	for d: Control in denetimler:
		if not d is BaseButton or (d as BaseButton).disabled:
			continue
		var alan := d.get_global_rect()
		var uzaklik := _uzaklik(alan, nokta)
		if uzaklik > en_yakin:
			continue
		var ic := alan.grow(-minf(3.0, minf(alan.size.x, alan.size.y) / 2 - 0.5))
		var yer := nokta.clamp(ic.position, ic.end)
		var orada := _ustteki(denetimler, yer)  # düğme orada başka bir şeyin altında kalmasın
		if orada == null or (orada != d and not d.is_ancestor_of(orada)):
			continue
		en_yakin = uzaklik
		en_iyi = yer
	return en_iyi


## Noktanın dikdörtgene uzaklığı; içindeyse 0.
static func _uzaklik(alan: Rect2, nokta: Vector2) -> float:
	return nokta.distance_to(nokta.clamp(alan.position, alan.end))


## Fareyi tutan (IGNORE olmayan), görünür denetimler; alttakinden üsttekine. Godot önce sonraki
## CanvasLayer'ı (büyük layer), aynı katmanda ağaçta sonra geleni üstte çizer.
static func _siradakiler(kok: Node) -> Array:
	var liste: Array = []  # [katman, sıra, denetim]
	_topla(kok, 0, liste)
	liste.sort_custom(func(a, b): return a[0] < b[0] or (a[0] == b[0] and a[1] < b[1]))
	return liste.map(func(x): return x[2])


static func _topla(dugum: Node, katman: int, liste: Array) -> void:
	if dugum is CanvasLayer:
		if not (dugum as CanvasLayer).visible:
			return
		katman = (dugum as CanvasLayer).layer
	elif dugum is CanvasItem and not (dugum as CanvasItem).visible:
		return
	elif dugum is Window and dugum.get_parent() != null:
		return  # açılır pencerelerin kendi dokunma işi var
	if dugum is Control and (dugum as Control).mouse_filter != Control.MOUSE_FILTER_IGNORE:
		liste.append([katman, liste.size(), dugum])
	for cocuk in dugum.get_children():
		_topla(cocuk, katman, liste)


## Noktadaki en üstteki denetim; yoksa null.
static func _ustteki(denetimler: Array, nokta: Vector2) -> Control:
	for i in range(denetimler.size() - 1, -1, -1):
		var d: Control = denetimler[i]
		if d.get_global_rect().has_point(nokta):
			return d
	return null


## Dokunuş bu denetime düşerse boşa mı gider? Düğmeler, kaydırıcılar, yazı kutuları ve kendi dokunma
## işi olan denetimler (dokunma_bos_mu yazmadıysa) dolu sayılır. Olayı üstüne geçiren (PASS) bir
## denetimde karar, olayı alacak üst denetimindir; kimse almıyorsa dokunuş oyuna gider: dolu.
static func _bos_mu(d: Control, nokta: Vector2) -> bool:
	while d != null:
		if d is BaseButton or d is Range or d is LineEdit or d is TextEdit or d is ItemList or d is Tree:
			return false
		if d.has_method("dokunma_bos_mu"):
			return d.call("dokunma_bos_mu", nokta)
		if d.get_script() != null and (d.get_script() as Script).get_script_method_list().any(
				func(m: Dictionary) -> bool: return m["name"] == "_gui_input"):
			return false
		if d.mouse_filter == Control.MOUSE_FILTER_STOP:
			return true
		d = d.get_parent() as Control
	return false
