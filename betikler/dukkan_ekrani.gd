extends Control
## Dükkân ekranı: pizzacının duvarındaki tebeşirli fiyat tahtası. Solda dükkânı büyüten yükseltmeler,
## sağda vitrin süsleri; her satırda tebeşirle çizilmiş bir simge, ad, ne işe yaradığı ve fiyatı.
## Satıra basınca (bahşiş yetiyorsa) alınır. Kurallar betikler/dukkan.gd'de. Esc ya da Geri: tahta.

const Tema := preload("res://betikler/tema.gd")
const Dukkan := preload("res://betikler/dukkan.gd")

const DUVAR := Color("ead9bd")
const TAHTA := Rect2(14, 32, 452, 226)
const KARA := Color("2f3b33")
const TEBESIR := Color("eef0e8")
const SOLUK_TEBESIR := Color(0.93, 0.94, 0.9, 0.55)
const SARI_TEBESIR := Color("f6d86b")
const YESIL_TEBESIR := Color("9fdc8c")
const SATIR_Y := 62.0
const SATIR_BOYU := 47.0

var _satirlar: Array = []
var _kayan_yazilar: Array = []  # [konum, metin, yaş]


func _ready() -> void:
	theme = Tema.olustur()
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var geri := Tema.dugme(tr("Geri"), _geri)
	geri.position = Vector2(8, 6)
	geri.focus_mode = Control.FOCUS_NONE
	geri.add_theme_font_size_override("font_size", 9)
	add_child(geri)
	var sutun := {"yukseltme": 0, "sus": 0}
	for urun in Dukkan.URUNLER:
		var x := TAHTA.position.x + 12 + (0.0 if urun["tur"] == "yukseltme" else TAHTA.size.x / 2)
		var satir := Satir.new(urun)
		satir.position = Vector2(x, SATIR_Y + sutun[urun["tur"]] * SATIR_BOYU)
		satir.size = Vector2(TAHTA.size.x / 2 - 22, SATIR_BOYU - 3)
		satir.pressed.connect(_al.bind(satir))
		add_child(satir)
		_satirlar.append(satir)
		sutun[urun["tur"]] += 1
	# Ok tuşları: iki sütun arasında sağ/sol
	for i in 4:
		_satirlar[i].focus_neighbor_right = _satirlar[i].get_path_to(_satirlar[i + 4])
		_satirlar[i + 4].focus_neighbor_left = _satirlar[i + 4].get_path_to(_satirlar[i])
	_satirlar[0].grab_focus()


func _al(satir: Satir) -> void:
	var id: String = satir.urun["id"]
	if Genel.ilerleme.alindi_mi(id):
		return
	if not Dukkan.satin_al(Genel.ilerleme, id):
		satir.salla()
		Ses.cal("carpma")
		return
	Genel.ilerleme.kaydet()
	Ses.cal("miyav" if id == "tasma" else "bitti")
	_kayan_yazilar.append([satir.position + Vector2(satir.size.x - 20, 4), "-%d" % satir.urun["fiyat"], 0.0])
	for s in _satirlar:
		s.queue_redraw()
	queue_redraw()


func _geri() -> void:
	Genel.ekrana_git(Genel.SIPARISLER)


func _unhandled_input(olay: InputEvent) -> void:
	if olay.is_action_pressed("ui_cancel"):
		_geri()
		get_viewport().set_input_as_handled()


func _process(delta: float) -> void:
	if _kayan_yazilar.is_empty():
		return
	for k in _kayan_yazilar:
		k[2] += delta
	_kayan_yazilar = _kayan_yazilar.filter(func(k): return k[2] < 1.0)
	queue_redraw()


func _draw() -> void:
	var ekran := get_viewport_rect().size
	draw_rect(Rect2(Vector2.ZERO, ekran), DUVAR)
	var baslik := Tema.baslik_yazisi()
	draw_string(baslik, Vector2(0, 21), tr("Dükkân"), HORIZONTAL_ALIGNMENT_CENTER, ekran.x, 17, Tema.KIRMIZI)
	var bahsis := str(Genel.ilerleme.bahsis)
	var eni := baslik.get_string_size(bahsis, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x
	draw_string(baslik, Vector2(ekran.x - 10 - eni, 20), bahsis, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Tema.KONTUR)
	Satir.bozuk_para(self, Vector2(ekran.x - 20 - eni, 16), 6.0)
	# Tahtayı asan ip ve çivi
	var orta := TAHTA.get_center().x
	draw_polyline(PackedVector2Array([Vector2(orta - 90, TAHTA.position.y + 2), Vector2(orta, 22),
			Vector2(orta + 90, TAHTA.position.y + 2)]), Color("8a6a48"), 1.2)
	draw_circle(Vector2(orta, 22), 2.2, Tema.KONTUR)
	# Ahşap çerçeve ve kara tahta
	draw_rect(TAHTA.grow(6), Color("8a5a32"))
	draw_rect(TAHTA.grow(6), Tema.KONTUR, false, 1.5)
	draw_rect(TAHTA, KARA)
	draw_rect(TAHTA, Color("23302a"), false, 2.0)
	# Sütun başlıkları ve aradaki çizgi
	var metin := Tema.metin_yazisi()
	var sol := TAHTA.position.x + 12
	var yarim := TAHTA.size.x / 2
	for b in [[sol, tr("Dükkân için")], [sol + yarim, tr("Vitrin süsleri")]]:
		draw_string(baslik, Vector2(b[0], TAHTA.position.y + 18), b[1], HORIZONTAL_ALIGNMENT_LEFT, -1, 12, SARI_TEBESIR)
		var w := baslik.get_string_size(b[1], HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x
		draw_line(Vector2(b[0], TAHTA.position.y + 22), Vector2(b[0] + w, TAHTA.position.y + 23), SARI_TEBESIR, 1.0)
	draw_line(Vector2(TAHTA.get_center().x - 2, TAHTA.position.y + 12),
			Vector2(TAHTA.get_center().x + 1, TAHTA.end.y - 10), SOLUK_TEBESIR, 1.0)
	draw_string(metin, Vector2(TAHTA.position.x, TAHTA.end.y - 4),
			tr("Bahşişini dükkânına yatır. Bölümler yalnızca pizza yaparak açılır."),
			HORIZONTAL_ALIGNMENT_CENTER, TAHTA.size.x, 8, SOLUK_TEBESIR)
	for k in _kayan_yazilar:
		var renk := Tema.KIRMIZI
		renk.a = 1.0 - k[2]
		draw_string(baslik, k[0] + Vector2(0, -14 * k[2]), k[1], HORIZONTAL_ALIGNMENT_LEFT, -1, 11, renk)


## Tahtadaki bir satır: simge, ad, açıklama ve fiyat (alındıysa "Alındı").
class Satir extends Button:
	const Tema := preload("res://betikler/tema.gd")
	const TEBESIR := Color("eef0e8")
	const SOLUK_TEBESIR := Color(0.93, 0.94, 0.9, 0.55)
	const SARI_TEBESIR := Color("f6d86b")
	const YESIL_TEBESIR := Color("9fdc8c")
	const PEMBE_TEBESIR := Color("f2a1a8")

	var urun: Dictionary
	var _salla := -1.0

	func _init(u: Dictionary) -> void:
		urun = u
		focus_mode = Control.FOCUS_ALL
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		var bos := StyleBoxEmpty.new()
		for durum in ["normal", "hover", "pressed", "focus", "hover_pressed", "disabled"]:
			add_theme_stylebox_override(durum, bos)

	func salla() -> void:
		_salla = 0.0

	func _process(delta: float) -> void:
		if _salla >= 0.0:
			_salla += delta
			if _salla > 0.35:
				_salla = -1.0
		queue_redraw()

	func _draw() -> void:
		var ilerleme = Genel.ilerleme
		var alindi: bool = ilerleme.alindi_mi(urun["id"])
		var yetiyor: bool = ilerleme.bahsis >= urun["fiyat"]
		var kay := Vector2(sin(_salla * 50.0) * 2.5 * (1.0 - _salla / 0.35), 0) if _salla >= 0.0 else Vector2.ZERO
		draw_set_transform(kay)
		var secili := (is_hovered() or has_focus()) and not alindi
		if secili:  # tebeşirle çizilmiş bir çerçeve
			var r := Rect2(Vector2(-4, -2), size + Vector2(6, 2))
			draw_polyline(PackedVector2Array([r.position + Vector2(2, 1), Vector2(r.end.x, r.position.y),
					r.end - Vector2(1, 0), Vector2(r.position.x, r.end.y - 1), r.position + Vector2(2, 1)]),
					SARI_TEBESIR, 1.0)
		var yazi_rengi := SOLUK_TEBESIR if alindi else TEBESIR
		_simge(Vector2(14, 17), yazi_rengi if alindi else Color.WHITE)
		var baslik := Tema.baslik_yazisi()
		var metin := Tema.metin_yazisi()
		draw_string(baslik, Vector2(34, 13), tr(urun["ad"]), HORIZONTAL_ALIGNMENT_LEFT, size.x - 84, 10, yazi_rengi)
		draw_multiline_string(metin, Vector2(34, 24), tr(urun["aciklama"]), HORIZONTAL_ALIGNMENT_LEFT,
				size.x - 40, 8, 2, SOLUK_TEBESIR)
		# Fiyat ya da Alındı, sağ üstte
		if alindi:
			var t := tr("Alındı")
			var w := baslik.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 9).x
			draw_string(baslik, Vector2(size.x - w, 13), t, HORIZONTAL_ALIGNMENT_LEFT, -1, 9, YESIL_TEBESIR)
			draw_polyline(PackedVector2Array([Vector2(size.x - w - 11, 8), Vector2(size.x - w - 8, 11),
					Vector2(size.x - w - 3, 4)]), YESIL_TEBESIR, 1.5)
		else:
			var fiyat := str(urun["fiyat"])
			var w := baslik.get_string_size(fiyat, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x
			var renk := SARI_TEBESIR if yetiyor else SOLUK_TEBESIR
			draw_string(baslik, Vector2(size.x - w, 13), fiyat, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, renk)
			draw_arc(Vector2(size.x - w - 7, 9), 4.0, 0, TAU, 16, renk, 1.2)
			# Ad ile fiyat arasında menülerdeki gibi noktalar
			var ad_w := minf(baslik.get_string_size(tr(urun["ad"]), HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x, size.x - 84)
			var x := 38.0 + ad_w
			while x < size.x - w - 15:
				draw_circle(Vector2(x, 12), 0.6, SOLUK_TEBESIR)
				x += 4.0
		draw_set_transform(Vector2.ZERO)
		tooltip_text = "" if alindi or yetiyor else tr("Bahşiş yetmiyor: %d daha gerek") % (urun["fiyat"] - ilerleme.bahsis)

	## Tebeşirle çizilmiş küçük simge; m: ortası.
	func _simge(m: Vector2, renk: Color) -> void:
		var k := 1.3
		match urun["id"]:
			"tabure":
				draw_arc(m + Vector2(0, -6), 9, PI, TAU, 12, renk, k)
				draw_line(m + Vector2(-9, -6), m + Vector2(9, -6), renk, k)
				for dx in [-6, 6]:
					draw_line(m + Vector2(dx, -6), m + Vector2(dx * 1.4, 10), renk, k)
				draw_line(m + Vector2(-7, 4), m + Vector2(7, 4), renk, k)
				draw_arc(m + Vector2(0, -9), 6, PI * 1.15, PI * 1.85, 8, PEMBE_TEBESIR, 2.0)  # minder
			"usta":
				draw_arc(m + Vector2(0, 6), 11, PI, TAU, 16, renk, k)
				draw_line(m + Vector2(-11, 6), m + Vector2(11, 6), renk, k)
				draw_arc(m + Vector2(0, 6), 5, PI, TAU, 10, renk, k)
				draw_polyline(PackedVector2Array([m + Vector2(-2, 5), m + Vector2(-1, 1), m + Vector2(0, 3),
						m + Vector2(1, -1), m + Vector2(2, 5)]), SARI_TEBESIR, 1.2)
				draw_line(m + Vector2(3, -5), m + Vector2(3, -12), renk, k)  # baca
				draw_line(m + Vector2(7, -3), m + Vector2(7, -12), renk, k)
			"dorduncu":
				for i in 4:
					var x := -10.5 + i * 7.0
					draw_line(m + Vector2(x - 2.5, 0), m + Vector2(x + 2.5, 0), renk if i < 3 else SARI_TEBESIR, k)
					draw_line(m + Vector2(x, 0), m + Vector2(x, 9), renk if i < 3 else SARI_TEBESIR, k)
				draw_line(m + Vector2(-13, -4), m + Vector2(13, -4), renk, k)
				draw_string(Tema.baslik_yazisi(), m + Vector2(6, -7), "+1", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, SARI_TEBESIR)
			"tabela":
				draw_rect(Rect2(m + Vector2(-11, -6), Vector2(22, 12)), renk, false, k)
				for i in 5:
					draw_circle(m + Vector2(-9 + i * 4.5, -9), 1.5, SARI_TEBESIR)
					draw_circle(m + Vector2(-9 + i * 4.5, 9), 1.5, SARI_TEBESIR)
				draw_line(m + Vector2(-6, 0), m + Vector2(6, 0), renk, k)
			"saksi":
				draw_polyline(PackedVector2Array([m + Vector2(-7, 2), m + Vector2(7, 2), m + Vector2(5, 11),
						m + Vector2(-5, 11), m + Vector2(-7, 2)]), renk, k)
				draw_line(m + Vector2(0, 2), m + Vector2(0, -6), YESIL_TEBESIR, k)
				for a in 5:
					draw_circle(m + Vector2(0, -9) + Vector2(3.2, 0).rotated(a * TAU / 5), 2.0, PEMBE_TEBESIR)
				draw_circle(m + Vector2(0, -9), 1.4, SARI_TEBESIR)
			"tasma":
				draw_arc(m + Vector2(0, -2), 8, 0, TAU, 20, PEMBE_TEBESIR, 2.0)
				draw_circle(m + Vector2(0, 8), 3.2, SARI_TEBESIR)
				draw_line(m + Vector2(-2, 8), m + Vector2(2, 8), KARA_RENK, 1.0)
			"tente":
				var renkler := [YESIL_TEBESIR, renk, PEMBE_TEBESIR]
				for i in 6:
					var x := -12.0 + i * 4.0
					draw_rect(Rect2(m + Vector2(x, -8), Vector2(4, 10)), renkler[i % 3])
					draw_arc(m + Vector2(x + 2, 2), 2.0, 0, PI, 6, renkler[i % 3], 1.5)
				draw_line(m + Vector2(-13, -9), m + Vector2(13, -9), renk, k)
			"sapka":
				for dx in [-5, 0, 5]:
					draw_arc(m + Vector2(dx, -5), 5, PI * 0.9, PI * 2.1, 10, SARI_TEBESIR, k)
				draw_rect(Rect2(m + Vector2(-8, -2), Vector2(16, 10)), SARI_TEBESIR, false, k)
				draw_line(m + Vector2(-8, 4), m + Vector2(8, 4), SARI_TEBESIR, 1.0)

	const KARA_RENK := Color("2f3b33")

	## Bahşiş simgesi: sarı bir bozuk para.
	static func bozuk_para(tuval: CanvasItem, merkez: Vector2, r: float) -> void:
		tuval.draw_circle(merkez, r + 1.0, Tema.KONTUR)
		tuval.draw_circle(merkez, r, Tema.PEYNIR_SARISI)
