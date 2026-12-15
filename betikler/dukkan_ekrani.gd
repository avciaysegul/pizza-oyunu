extends Control
## Dükkân ekranı: pizzacının duvarındaki tebeşirli fiyat tahtası. Üstte beş sayfa (dükkânı büyüten
## yükseltmeler, vitrin süsleri, kaldırım, aşçı, kedi) ve sağda ayrı bir Depo bölümü. Her satırda tebeşirle
## çizilmiş bir simge, ad, ne işe yaradığı ve fiyatı; satıra basınca (bahşiş yetiyorsa) alınır. Alınan
## süs hemen dükkânın önüne konur. Depo bölümünde alınan süsler listelenir: birine basınca dükkânın
## önünden kaldırılır ya da yerine konur. Kurallar betikler/dukkan.gd'de. Q/E ya da Tab: sayfalar arasında.
## Esc ya da Geri: sipariş tahtası.

const Tema := preload("res://betikler/tema.gd")
const Dukkan := preload("res://betikler/dukkan.gd")

const DUVAR := Color("ead9bd")
const TAHTA := Rect2(14, 40, 452, 220)  # üstünde Geri, başlık ve bahşiş için boşluk
const KARA := Color("2f3b33")
const TEBESIR := Color("eef0e8")
const SOLUK_TEBESIR := Color(0.93, 0.94, 0.9, 0.55)
const SARI_TEBESIR := Color("f6d86b")
const YESIL_TEBESIR := Color("9fdc8c")
const SATIR_Y := 72.0
const SATIR_BOYU := 43.0
const DEPO_SATIRI := 34.0
const DEPO_SAYFASI := 20  # dört sütun, beş sıra
const SEKMELER := ["yukseltme", "sus", "kaldirim", "asci", "kedi", "depo"]

var _satirlar: Array = []
var _kayan_yazilar: Array = []  # [konum, metin, yaş]
var _depo_sayfasi := 0  # Depo'da bir sayfaya DEPO_SAYFASI süs sığar
var _sekme := "yukseltme"
var _sekmeler := {}  # tür -> Button


func _ready() -> void:
	theme = Tema.olustur()
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var geri := Tema.dugme(tr("Geri"), _geri)
	geri.position = Vector2(8, 6)
	geri.focus_mode = Control.FOCUS_NONE
	geri.add_theme_font_size_override("font_size", 9)
	add_child(geri)
	var x := TAHTA.position.x + 10
	for tur in SEKMELER:
		var depo: bool = tur == "depo"
		var sekme := Sekme.new(tr("Depo") if depo else tr(Dukkan.SAYFA_ADLARI[tur]), depo)
		sekme.position = Vector2(x, TAHTA.position.y + 4)
		if depo:  # Depo ayrı: tahtanın sağ ucunda
			sekme.position.x = TAHTA.end.x - 10 - sekme.size.x
		sekme.pressed.connect(_sekmeyi_ac.bind(tur))
		add_child(sekme)
		_sekmeler[tur] = sekme
		x += sekme.size.x + 12
	_sekmeyi_ac("yukseltme")


## Bir sayfanın ürünlerini iki sütunda dizer (Depo: alınan süsleri üç sütunda).
func _sekmeyi_ac(tur: String) -> void:
	_sekme = tur
	for tur_ in _sekmeler:
		_sekmeler[tur_].secili = tur_ == tur
		_sekmeler[tur_].queue_redraw()
	for eski in _satirlar:
		eski.queue_free()
	_satirlar.clear()
	if tur == "depo":
		_depoyu_diz()
		return
	var urunler: Array = Dukkan.URUNLER.filter(func(u): return u["tur"] == tur)
	var satir_sayisi := ceili(urunler.size() / 2.0)
	for i in urunler.size():
		var satir := Satir.new(urunler[i])
		var sutun := i / satir_sayisi
		satir.position = Vector2(TAHTA.position.x + 12 + sutun * TAHTA.size.x / 2,
				SATIR_Y + (i % satir_sayisi) * SATIR_BOYU)
		satir.size = Vector2(TAHTA.size.x / 2 - 22, SATIR_BOYU - 3)
		satir.pressed.connect(_al.bind(satir))
		add_child(satir)
		_satirlar.append(satir)
	for i in _satirlar.size():  # ok tuşları: iki sütun arasında sağ/sol
		var karsi := i + satir_sayisi if i < satir_sayisi else i - satir_sayisi
		if karsi >= 0 and karsi < _satirlar.size():
			var yon := "focus_neighbor_right" if i < satir_sayisi else "focus_neighbor_left"
			_satirlar[i].set(yon, _satirlar[i].get_path_to(_satirlar[karsi]))
	_satirlar[0].grab_focus()
	queue_redraw()


## Depo: alınan bütün süsler; her biri dükkânın önünde ya da depoda.
func _depoyu_diz() -> void:
	var hepsi := Dukkan.alinan_susler(Genel.ilerleme)
	var sayfa_sayisi := maxi(1, ceili(hepsi.size() / float(DEPO_SAYFASI)))
	_depo_sayfasi = clampi(_depo_sayfasi, 0, sayfa_sayisi - 1)
	var susler := hepsi.slice(_depo_sayfasi * DEPO_SAYFASI, (_depo_sayfasi + 1) * DEPO_SAYFASI)
	var sutun := 3 if hepsi.size() <= 15 else 4  # çok süs varsa dört sütun
	var en := (TAHTA.size.x - 24) / sutun
	for i in susler.size():
		var satir := Satir.new(susler[i], true)
		satir.position = Vector2(TAHTA.position.x + 12 + (i % sutun) * en, SATIR_Y + (i / sutun) * DEPO_SATIRI)
		satir.size = Vector2(en - 8, DEPO_SATIRI - 4)
		satir.pressed.connect(_yerini_degistir.bind(satir))
		add_child(satir)
		_satirlar.append(satir)
	var ilk_satir: Control = _satirlar[0] if not _satirlar.is_empty() else null
	if sayfa_sayisi > 1:  # sayfalar arasında tebeşir oklar
		for yon in [-1, 1]:
			var ok := Sekme.new(tr("◀ önceki sayfa") if yon < 0 else tr("sonraki sayfa ▶"))
			ok.position = Vector2(TAHTA.position.x + 10 if yon < 0 else TAHTA.end.x - 10 - ok.size.x, TAHTA.end.y - 21)
			ok.disabled = (_depo_sayfasi == 0) if yon < 0 else (_depo_sayfasi == sayfa_sayisi - 1)
			ok.visible = not ok.disabled
			ok.pressed.connect(func():
				_depo_sayfasi += yon
				Ses.cal("kayma")
				_sekmeyi_ac("depo"))
			add_child(ok)
			_satirlar.append(ok)
	if ilk_satir:
		ilk_satir.grab_focus()
	else:
		_sekmeler["depo"].grab_focus()
	queue_redraw()


func _yerini_degistir(satir: Satir) -> void:
	var yerinde: bool = Dukkan.sus_degistir(Genel.ilerleme, satir.urun["id"])
	Genel.ilerleme.kaydet()
	Ses.cal("itme" if yerinde else "geri")
	satir.queue_redraw()


func _al(satir: Satir) -> void:
	var id: String = satir.urun["id"]
	if Genel.ilerleme.alindi_mi(id):
		return
	if not Dukkan.satin_al(Genel.ilerleme, id):
		satir.salla()
		Ses.cal("carpma")
		return
	Genel.ilerleme.kaydet()
	Ses.cal("miyav" if satir.urun["tur"] == "kedi" else "bitti")
	satir.yeni_alindi()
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
	var tus := olay as InputEventKey
	if tus and tus.pressed and not tus.echo and tus.keycode in [KEY_Q, KEY_E, KEY_TAB]:
		var yon := -1 if tus.keycode == KEY_Q or tus.shift_pressed else 1
		_sekmeyi_ac(SEKMELER[(SEKMELER.find(_sekme) + yon + SEKMELER.size()) % SEKMELER.size()])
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
	# Ahşap çerçeve ve kara tahta
	draw_rect(TAHTA.grow(6), Color("8a5a32"))
	draw_rect(TAHTA.grow(6), Tema.KONTUR, false, 1.5)
	draw_rect(TAHTA, KARA)
	draw_rect(TAHTA, Color("23302a"), false, 2.0)
	# Sekmelerin altında tebeşir çizgisi ve sütunların arası
	var metin := Tema.metin_yazisi()
	draw_line(Vector2(TAHTA.position.x + 10, TAHTA.position.y + 26), Vector2(TAHTA.end.x - 10, TAHTA.position.y + 27),
			SOLUK_TEBESIR, 1.0)
	# Depo bölümünü öbür sayfalardan ayıran dikey çizgi
	var depo_x: float = _sekmeler["depo"].position.x - 8
	draw_line(Vector2(depo_x, TAHTA.position.y + 6), Vector2(depo_x, TAHTA.position.y + 24), SOLUK_TEBESIR, 1.0)
	var ipucu := ""
	match _sekme:
		"yukseltme":
			ipucu = tr("Bahşişini dükkânına yatır. Bölümler yalnızca pizza yaparak açılır.")
		"depo":
			ipucu = tr("Bir süse basınca dükkânın önünden kaldırılır ya da yerine konur.")
			var sayi := Dukkan.alinan_susler(Genel.ilerleme).size()
			if sayi > DEPO_SAYFASI:
				ipucu = tr("sayfa %d / %d") % [_depo_sayfasi + 1, ceili(sayi / float(DEPO_SAYFASI))] + "   ·   " + ipucu
			if _satirlar.is_empty():  # (sayfa okları yalnızca süs varken çıkar)
				draw_string(metin, Vector2(TAHTA.position.x, TAHTA.get_center().y), tr("Depo boş. Aldığın süsler burada durur."),
						HORIZONTAL_ALIGNMENT_CENTER, TAHTA.size.x, 10, SOLUK_TEBESIR)
		_:
			ipucu = tr("Alınan süs hemen dükkânın önüne konur. Depodan istediğin zaman kaldırabilirsin.")
	if _sekme != "depo":
		draw_line(Vector2(TAHTA.get_center().x - 2, TAHTA.position.y + 34),
				Vector2(TAHTA.get_center().x + 1, TAHTA.end.y - 16), SOLUK_TEBESIR, 1.0)
	draw_string(metin, Vector2(TAHTA.position.x, TAHTA.end.y - 4),
			ipucu, HORIZONTAL_ALIGNMENT_CENTER, TAHTA.size.x, 8, SOLUK_TEBESIR)
	for k in _kayan_yazilar:
		var renk := Tema.KIRMIZI
		renk.a = 1.0 - k[2]
		draw_string(baslik, k[0] + Vector2(0, -14 * k[2]), k[1], HORIZONTAL_ALIGNMENT_LEFT, -1, 11, renk)


## Tahtanın üstünde tebeşirle yazılmış bir sekme; seçiliyken sarı ve altı çizili.
class Sekme extends Button:
	const Tema := preload("res://betikler/tema.gd")
	var secili := false
	var _metin: String
	var _depo := false

	func _init(metin: String, depo := false) -> void:
		_metin = metin
		_depo = depo
		focus_mode = Control.FOCUS_ALL
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		var bos := StyleBoxEmpty.new()
		for durum in ["normal", "hover", "pressed", "focus", "hover_pressed"]:
			add_theme_stylebox_override(durum, bos)
		size = Vector2(Tema.baslik_yazisi().get_string_size(metin, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x + 4
				+ (14.0 if depo else 0.0), 22)

	func _process(_delta: float) -> void:
		queue_redraw()

	func _draw() -> void:
		var renk := Color("f6d86b") if secili else Color(0.93, 0.94, 0.9, 0.5 if not is_hovered() else 0.8)
		var x := 2.0
		if _depo:  # küçük bir sandık
			draw_rect(Rect2(2, 6, 11, 9), renk, false, 1.2)
			draw_line(Vector2(2, 9.5), Vector2(13, 9.5), renk, 1.0)
			draw_line(Vector2(6.5, 9.5), Vector2(8.5, 9.5), renk, 2.5)
			x = 16.0
		draw_string(Tema.baslik_yazisi(), Vector2(x, 15), _metin, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, renk)
		if secili:
			draw_line(Vector2(x, 19), Vector2(size.x - 2, 20), renk, 1.5)
		if has_focus():
			draw_line(Vector2(2, 21), Vector2(size.x - 2, 21), renk, 1.0)


## Tahtadaki bir satır: simge, ad, açıklama ve fiyat (alındıysa "Alındı").
class Satir extends Button:
	const Tema := preload("res://betikler/tema.gd")
	const TEBESIR := Color("eef0e8")
	const SOLUK_TEBESIR := Color(0.93, 0.94, 0.9, 0.55)
	const SARI_TEBESIR := Color("f6d86b")
	const YESIL_TEBESIR := Color("9fdc8c")
	const PEMBE_TEBESIR := Color("f2a1a8")

	var urun: Dictionary
	var depo := false  # Depo bölümündeki satır: yalnızca simge, ad ve yerinde/depoda
	var _salla := -1.0
	var _parilti := -1.0  # yeni alındı: kısa bir parıltı

	func _init(u: Dictionary, depoda := false) -> void:
		urun = u
		depo = depoda
		focus_mode = Control.FOCUS_ALL
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		var bos := StyleBoxEmpty.new()
		for durum in ["normal", "hover", "pressed", "focus", "hover_pressed", "disabled"]:
			add_theme_stylebox_override(durum, bos)

	func salla() -> void:
		_salla = 0.0

	func yeni_alindi() -> void:
		_parilti = 0.0

	func _process(delta: float) -> void:
		if _salla >= 0.0:
			_salla += delta
			if _salla > 0.35:
				_salla = -1.0
		if _parilti >= 0.0:
			_parilti += delta
			if _parilti > 0.8:
				_parilti = -1.0
		queue_redraw()

	func _draw() -> void:
		var ilerleme = Genel.ilerleme
		var alindi: bool = ilerleme.alindi_mi(urun["id"])
		var yetiyor: bool = ilerleme.bahsis >= urun["fiyat"]
		var kay := Vector2(sin(_salla * 50.0) * 2.5 * (1.0 - _salla / 0.35), 0) if _salla >= 0.0 else Vector2.ZERO
		draw_set_transform(kay)
		var yerinde: bool = depo and not urun["id"] in ilerleme.depodakiler
		var secili := (is_hovered() or has_focus()) and (not alindi or depo)
		if _parilti >= 0.0:
			draw_rect(Rect2(Vector2(-4, -2), size + Vector2(6, 2)), Color(1, 0.9, 0.5, 0.25 * (1.0 - _parilti / 0.8)))
		if secili:  # tebeşirle çizilmiş bir çerçeve
			var r := Rect2(Vector2(-4, -2), size + Vector2(6, 2))
			draw_polyline(PackedVector2Array([r.position + Vector2(2, 1), Vector2(r.end.x, r.position.y),
					r.end - Vector2(1, 0), Vector2(r.position.x, r.end.y - 1), r.position + Vector2(2, 1)]),
					SARI_TEBESIR, 1.0)
		var yazi_rengi := TEBESIR if yerinde or not alindi else SOLUK_TEBESIR
		_simge(Vector2(14, 15 if depo else 17), Color.WHITE if yerinde or not alindi else SOLUK_TEBESIR)
		var baslik := Tema.baslik_yazisi()
		var metin := Tema.metin_yazisi()
		if depo:
			var boy := 9
			while boy > 7 and baslik.get_string_size(tr(urun["ad"]), HORIZONTAL_ALIGNMENT_LEFT, -1, boy).x > size.x - 32:
				boy -= 1  # dar sütunda uzun ad küçülür
			draw_string(baslik, Vector2(32, 12), tr(urun["ad"]), HORIZONTAL_ALIGNMENT_LEFT, -1, boy, yazi_rengi)
			var t := tr("Dükkânın önünde") if yerinde else tr("Depoda")
			var renk := YESIL_TEBESIR if yerinde else SOLUK_TEBESIR
			var kutu := Rect2(32, 17, 8, 8)
			draw_rect(kutu, renk, false, 1.2)
			if yerinde:
				draw_polyline(PackedVector2Array([kutu.position + Vector2(1.5, 4), kutu.position + Vector2(3.5, 6.5),
						kutu.position + Vector2(7.5, 0.5)]), renk, 1.5)
			draw_string(metin, Vector2(44, 25), t, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, renk)
			draw_set_transform(Vector2.ZERO)
			tooltip_text = tr("Depoya kaldır") if yerinde else tr("Dükkânın önüne koy")
			return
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
			"kavanoz":
				draw_polyline(PackedVector2Array([m + Vector2(-7, -6), m + Vector2(-8, 10), m + Vector2(8, 10),
						m + Vector2(7, -6)]), renk, k)
				draw_line(m + Vector2(-8, -9), m + Vector2(8, -9), renk, 2.0)
				for c in [Vector2(-3, 6), Vector2(3, 6), Vector2(0, 2), Vector2(-3, -1), Vector2(3, 0)]:
					draw_arc(m + c, 2.3, 0, TAU, 8, SARI_TEBESIR, 1.2)
			"cay":
				draw_polyline(PackedVector2Array([m + Vector2(-5, -9), m + Vector2(-3, -1), m + Vector2(-5, 7),
						m + Vector2(5, 7), m + Vector2(3, -1), m + Vector2(5, -9)]), renk, k)
				draw_rect(Rect2(m + Vector2(-4, -1), Vector2(8, 7)), Color("e08a5a"))
				draw_line(m + Vector2(-8, 10), m + Vector2(8, 10), renk, k)
				for dx in [-2.0, 2.0]:
					draw_polyline(PackedVector2Array([m + Vector2(dx, -11), m + Vector2(dx + 1.5, -13),
							m + Vector2(dx, -15)]), SOLUK_TEBESIR, 1.0)
			"paspas":
				draw_rect(Rect2(m + Vector2(-12, -2), Vector2(24, 10)), PEMBE_TEBESIR, false, k)
				for dx in range(-9, 11, 4):
					draw_line(m + Vector2(dx, 0), m + Vector2(dx, 6), PEMBE_TEBESIR, 1.0)
			"fener":
				draw_polyline(PackedVector2Array([m + Vector2(-13, -6), m + Vector2(-6, 0), m + Vector2(0, 2),
						m + Vector2(6, 0), m + Vector2(13, -6)]), renk, 1.0)
				for c in [[Vector2(-8, 2), PEMBE_TEBESIR], [Vector2(0, 6), SARI_TEBESIR], [Vector2(8, 2), YESIL_TEBESIR]]:
					draw_circle(m + c[0], 2.6, c[1])
			"pano":
				draw_polyline(PackedVector2Array([m + Vector2(-8, 10), m + Vector2(-4, -10), m + Vector2(4, -10),
						m + Vector2(8, 10)]), renk, k)
				draw_rect(Rect2(m + Vector2(-4, -6), Vector2(8, 9)), SOLUK_TEBESIR, false, 1.0)
			"bisiklet":
				draw_arc(m + Vector2(-7, 5), 5.5, 0, TAU, 14, renk, k)
				draw_arc(m + Vector2(7, 5), 5.5, 0, TAU, 14, renk, k)
				draw_polyline(PackedVector2Array([m + Vector2(-7, 5), m + Vector2(-1, -3), m + Vector2(5, -3),
						m + Vector2(7, 5)]), renk, k)
				draw_line(m + Vector2(-1, -3), m + Vector2(0, 5), renk, k)
				draw_rect(Rect2(m + Vector2(4, -8), Vector2(7, 5)), SARI_TEBESIR, false, 1.2)
			"defter":
				draw_rect(Rect2(m + Vector2(-8, -10), Vector2(16, 20)), renk, false, k)
				draw_line(m + Vector2(-5, -10), m + Vector2(-5, 10), renk, 1.0)
				for dy in [-4.0, 0.0, 4.0]:
					draw_line(m + Vector2(-2, dy), m + Vector2(5, dy), SOLUK_TEBESIR, 1.0)
				draw_line(m + Vector2(3, -12), m + Vector2(3, -6), PEMBE_TEBESIR, 1.5)
			"kurek":
				draw_line(m + Vector2(-10, 10), m + Vector2(4, -4), SARI_TEBESIR, 2.0)
				draw_polyline(PackedVector2Array([m + Vector2(2, -8), m + Vector2(10, -12), m + Vector2(12, -6),
						m + Vector2(8, 2), m + Vector2(2, -8)]), SARI_TEBESIR, k)
			"cicek":
				draw_rect(Rect2(m + Vector2(-12, 2), Vector2(24, 7)), renk, false, k)
				for dx in [-8.0, -2.0, 4.0, 9.0]:
					draw_line(m + Vector2(dx, 2), m + Vector2(dx, -4), YESIL_TEBESIR, 1.0)
					draw_circle(m + Vector2(dx, -6), 2.4, [PEMBE_TEBESIR, SARI_TEBESIR][int(dx) % 2 & 1])
			"neon":
				var dilim := PackedVector2Array([m + Vector2(-9, -8), m + Vector2(9, -8), m + Vector2(0, 11), m + Vector2(-9, -8)])
				draw_polyline(dilim, PEMBE_TEBESIR, 2.0)
				draw_line(m + Vector2(-9, -6), m + Vector2(9, -6), SARI_TEBESIR, 1.5)
				draw_circle(m + Vector2(-2, -2), 1.6, PEMBE_TEBESIR)
				draw_circle(m + Vector2(3, 1), 1.6, PEMBE_TEBESIR)
			"masa":
				draw_arc(m + Vector2(0, -4), 12, PI, TAU, 14, PEMBE_TEBESIR, k)
				draw_line(m + Vector2(-12, -4), m + Vector2(12, -4), PEMBE_TEBESIR, k)
				draw_line(m + Vector2(0, -4), m + Vector2(0, 10), renk, k)
				draw_line(m + Vector2(-7, 4), m + Vector2(7, 4), renk, k)
				draw_line(m + Vector2(-5, 4), m + Vector2(-6, 10), renk, 1.0)
				draw_line(m + Vector2(5, 4), m + Vector2(6, 10), renk, 1.0)
			"vespa":
				draw_arc(m + Vector2(-8, 6), 4.0, 0, TAU, 12, renk, k)
				draw_arc(m + Vector2(8, 6), 4.0, 0, TAU, 12, renk, k)
				draw_polyline(PackedVector2Array([m + Vector2(-12, 3), m + Vector2(-10, -2), m + Vector2(0, -2),
						m + Vector2(4, 3), m + Vector2(8, -8), m + Vector2(11, -8)]), PEMBE_TEBESIR, 1.6)
				draw_line(m + Vector2(-9, -4), m + Vector2(-2, -4), renk, 2.0)
			"fular":
				draw_colored_polygon(PackedVector2Array([m + Vector2(-9, -6), m + Vector2(9, -6), m + Vector2(0, 8)]),
						Color(PEMBE_TEBESIR, 0.6))
				draw_polyline(PackedVector2Array([m + Vector2(-9, -6), m + Vector2(9, -6), m + Vector2(0, 8),
						m + Vector2(-9, -6)]), PEMBE_TEBESIR, k)
				draw_circle(m + Vector2(0, -5), 2.5, PEMBE_TEBESIR)
			"biyik":
				for yon in [-1.0, 1.0]:
					draw_polyline(PackedVector2Array([m + Vector2(0, 0), m + Vector2(5 * yon, 2), m + Vector2(10 * yon, 0),
							m + Vector2(12 * yon, -4), m + Vector2(9 * yon, -6)]), renk, 2.0)
			"onluk":
				draw_polyline(PackedVector2Array([m + Vector2(-5, -10), m + Vector2(5, -10), m + Vector2(5, -5),
						m + Vector2(9, -2), m + Vector2(8, 11), m + Vector2(-8, 11), m + Vector2(-9, -2),
						m + Vector2(-5, -5), m + Vector2(-5, -10)]), PEMBE_TEBESIR, k)
				draw_arc(m + Vector2(0, 3), 3.5, 0, TAU, 10, SARI_TEBESIR, 1.2)
			"lamba":
				draw_line(m + Vector2(0, 12), m + Vector2(0, -6), renk, k)
				draw_line(m + Vector2(-4, 12), m + Vector2(4, 12), renk, k)
				draw_polyline(PackedVector2Array([m + Vector2(-5, -6), m + Vector2(5, -6), m + Vector2(3, -13),
						m + Vector2(-3, -13), m + Vector2(-5, -6)]), renk, k)
				draw_circle(m + Vector2(0, -9), 2.0, SARI_TEBESIR)
			"yumak":
				draw_arc(m + Vector2(2, 2), 7.0, 0, TAU, 16, PEMBE_TEBESIR, k)
				draw_arc(m + Vector2(-1, 2), 5.0, -0.8, 1.6, 8, PEMBE_TEBESIR, 1.0)
				draw_arc(m + Vector2(5, 0), 4.0, 2.0, 4.4, 8, PEMBE_TEBESIR, 1.0)
				draw_polyline(PackedVector2Array([m + Vector2(-5, 7), m + Vector2(-9, 9), m + Vector2(-11, 5),
						m + Vector2(-13, 9)]), PEMBE_TEBESIR, 1.0)
			"mama":
				draw_polyline(PackedVector2Array([m + Vector2(-10, -1), m + Vector2(10, -1), m + Vector2(7, 7),
						m + Vector2(-7, 7), m + Vector2(-10, -1)]), Color("8fc8ff"), k)
				for c in [Vector2(-5, -3), Vector2(0, -4), Vector2(5, -3), Vector2(-2, -2), Vector2(3, -2)]:
					draw_circle(m + c, 1.5, SARI_TEBESIR)
			"yatak":
				draw_arc(m + Vector2(0, 0), 11.0, 0, PI, 14, renk, k)
				draw_line(m + Vector2(-11, 0), m + Vector2(11, 0), renk, k)
				draw_arc(m + Vector2(0, 0), 8.0, PI, TAU, 12, PEMBE_TEBESIR, 1.5)
				for dx in [-6.0, 0.0, 6.0]:
					draw_line(m + Vector2(dx, 2), m + Vector2(dx, 8), SOLUK_TEBESIR, 1.0)
			"sarimsak":
				draw_line(m + Vector2(0, -12), m + Vector2(0, 10), SOLUK_TEBESIR, 1.0)
				for i in 4:
					draw_arc(m + Vector2(-3.0 if i % 2 == 0 else 3.0, -7 + i * 5), 3.2, 0, TAU, 10, renk, 1.2)
			"can":
				draw_polyline(PackedVector2Array([m + Vector2(-3, -8), m + Vector2(3, -8), m + Vector2(5, 2),
						m + Vector2(9, 6), m + Vector2(-9, 6), m + Vector2(-5, 2), m + Vector2(-3, -8)]), SARI_TEBESIR, k)
				draw_circle(m + Vector2(0, 9), 2.0, SARI_TEBESIR)
				draw_arc(m + Vector2(0, -2), 13.0, -0.5, 0.3, 5, SOLUK_TEBESIR, 1.0)
			"saat":
				draw_arc(m, 10.0, 0, TAU, 20, renk, k)
				draw_line(m, m + Vector2(0, -7), renk, k)
				draw_line(m, m + Vector2(5, 2), renk, k)
				draw_circle(m, 1.5, PEMBE_TEBESIR)
			"bayrak":
				draw_line(m + Vector2(-10, 10), m + Vector2(6, -10), renk, k)
				draw_rect(Rect2(m + Vector2(-3, -8), Vector2(5, 13)), YESIL_TEBESIR)
				draw_rect(Rect2(m + Vector2(2, -8), Vector2(5, 13)), TEBESIR)
				draw_rect(Rect2(m + Vector2(7, -8), Vector2(5, 13)), PEMBE_TEBESIR)
			"guvercin":
				draw_polyline(PackedVector2Array([m + Vector2(-10, 2), m + Vector2(-3, -4), m + Vector2(5, -2),
						m + Vector2(7, 4), m + Vector2(-4, 6), m + Vector2(-10, 2)]), renk, k)
				draw_arc(m + Vector2(6, -6), 3.5, 0, TAU, 10, renk, k)
				draw_line(m + Vector2(9, -6), m + Vector2(12, -5), SARI_TEBESIR, k)
				draw_line(m + Vector2(-2, 6), m + Vector2(-2, 10), PEMBE_TEBESIR, 1.0)
				draw_line(m + Vector2(2, 6), m + Vector2(2, 10), PEMBE_TEBESIR, 1.0)
			"gozluk":
				draw_arc(m + Vector2(-6, 0), 5.0, 0, TAU, 12, renk, k)
				draw_arc(m + Vector2(6, 0), 5.0, 0, TAU, 12, renk, k)
				draw_arc(m + Vector2(0, 1), 2.0, PI * 1.1, PI * 1.9, 5, renk, k)
			"rozet":
				var y := PackedVector2Array()
				for i in 11:
					y.append(m + Vector2.from_angle(-PI / 2 + PI * i / 5.0) * (10.0 if i % 2 == 0 else 4.5))
				draw_polyline(y, SARI_TEBESIR, k)
			"elde_kurek":
				draw_line(m + Vector2(-8, 12), m + Vector2(4, -2), renk, 2.0)
				draw_rect(Rect2(m + Vector2(1, -12), Vector2(11, 12)), renk, false, k)
			"dilim":
				draw_polyline(PackedVector2Array([m + Vector2(-9, -8), m + Vector2(9, -8), m + Vector2(0, 11),
						m + Vector2(-9, -8)]), SARI_TEBESIR, k)
				draw_line(m + Vector2(-10, -10), m + Vector2(10, -10), renk, 2.0)
				for c in [Vector2(-3, -3), Vector2(3, -2), Vector2(0, 3)]:
					draw_circle(m + c, 1.8, PEMBE_TEBESIR)
			"fiyonk":
				for yon in [-1.0, 1.0]:
					draw_polyline(PackedVector2Array([m, m + Vector2(10 * yon, -7), m + Vector2(10 * yon, 7), m]),
							PEMBE_TEBESIR, k)
				draw_circle(m, 3.0, PEMBE_TEBESIR)
			"balik":
				draw_polyline(PackedVector2Array([m + Vector2(-10, 0), m + Vector2(-2, -6), m + Vector2(5, -1),
						m + Vector2(10, -6), m + Vector2(10, 6), m + Vector2(5, 1), m + Vector2(-2, 6), m + Vector2(-10, 0)]),
						Color("8fc8ff"), k)
				draw_circle(m + Vector2(-5, -1), 1.2, renk)
			"kelebek":
				for yon in [-1.0, 1.0]:
					draw_polyline(PackedVector2Array([m, m + Vector2(9 * yon, -9), m + Vector2(10 * yon, -1), m]),
							SARI_TEBESIR, k)
					draw_polyline(PackedVector2Array([m, m + Vector2(8 * yon, 3), m + Vector2(5 * yon, 9), m]),
							PEMBE_TEBESIR, k)
				draw_line(m + Vector2(0, -6), m + Vector2(0, 7), renk, k)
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
