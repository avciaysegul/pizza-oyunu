extends Control
## Bölüm seçme ekranı: masada açık duran bir pizzacı menüsü. Her sayfa bir mutfak, her satır bir
## bölüm: pizzanın adı, tarifteki malzemelerin resimleri, bölümdeki araçların ve engellerin
## resimleri (rende, kedi...). Sağda biten bölümlerin yıldızları ve en iyi hamlesi; sıradaki bölümde "Şefin
## önerisi" etiketi; kilitli bölümlerde "Bugün yok" damgası. Kart iki sayfa birden gösterir;
## sayfalar alttaki oklarla ya da sol/sağ ok tuşlarıyla çevrilir. Esc ya da Ana menü: geri.

const Tema := preload("res://betikler/tema.gd")
const Bolumler := preload("res://betikler/bolumler.gd")
const Yildizlar := preload("res://betikler/yildizlar.gd")

const MASA := Color("7a1020")
const KAGIT := Color("fbf4e4")
const YALDIZ := Color("c9a96e")
const YESIL := Color("1f5a33")
const SOLUK := Color("9a8c7c")
const KIRMIZI := Tema.KIRMIZI

const KART := Rect2(16, 24, 448, 236)
const SATIR_BOYU := 34.0

var _yaprak := 0  # gösterilen sayfa çifti: 0 -> 1. ve 2. mutfak
var _yaprak_sayisi := 1
var _sayfalar: Array[Control] = []  # her biri bir mutfak
var _satirlar := {}  # bölüm no -> MenuSatiri
var _toplam_metni := ""
var _onceki: Button
var _sonraki: Button


func _ready() -> void:
	theme = Tema.olustur()
	set_anchors_preset(Control.PRESET_FULL_RECT)

	var mutfak_sayisi := 0
	for bolum in Bolumler.LISTE:
		mutfak_sayisi = maxi(mutfak_sayisi, bolum["mutfak"])
	_yaprak_sayisi = ceili(mutfak_sayisi / 2.0)
	for m in range(1, mutfak_sayisi + 1):
		_sayfalar.append(_sayfa_olustur(m))

	var geri := Tema.dugme(tr("Ana menü"), _geri)
	geri.position = Vector2(KART.position.x, 2)
	geri.focus_mode = Control.FOCUS_NONE
	geri.add_theme_font_size_override("font_size", 9)
	add_child(geri)
	# Sipariş tahtası: üstte ortada, kırmızı (müşteriler bekliyor).
	var siparisler := Tema.dugme(tr("Siparişler"), func(): Genel.tahtaya_git(Genel.BOLUM_SECME))
	Tema.birincil_yap(siparisler)
	siparisler.focus_mode = Control.FOCUS_NONE
	siparisler.add_theme_font_size_override("font_size", 9)
	add_child(siparisler)
	siparisler.position = Vector2((get_viewport_rect().size.x - siparisler.get_combined_minimum_size().x) / 2, 2)

	var toplam := 0
	for no in range(1, Bolumler.sayi() + 1):
		if Genel.ilerleme.bitti_mi(no):
			toplam += Bolumler.yildiz(no, Genel.ilerleme.en_iyi(no))
	_toplam_metni = "%d / %d" % [toplam, Bolumler.sayi() * Yildizlar.TOPLAM]
	var toplam_yazi := Tema.yazi(_toplam_metni,
			Tema.PEYNIR_SARISI, 11, true)
	toplam_yazi.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	toplam_yazi.position = Vector2(KART.end.x - 80, 2)
	toplam_yazi.size = Vector2(80, 20)
	add_child(toplam_yazi)

	_odak_sirasini_kur()

	_onceki = _ok_dugmesi(tr("◀ önceki sayfa"), -1)
	_onceki.position = Vector2(KART.position.x + 10, KART.end.y - 21)
	_sonraki = _ok_dugmesi(tr("sonraki sayfa ▶"), 1)
	_sonraki.position = Vector2(KART.end.x - 84, KART.end.y - 21)

	# Açılışta son oynanan bölüm (açıksa) ya da açık olan son bölüm seçili gelir.
	var odak: int = Genel.secili_bolum
	if odak < 1 or odak > Bolumler.sayi() or not Genel.ilerleme.acik_mi(odak):
		odak = Genel.ilerleme.son_acik(Bolumler.sayi())
	_yapragi_goster((Bolumler.LISTE[odak - 1]["mutfak"] - 1) / 2)
	_satirlar[odak].grab_focus()


func _ok_dugmesi(metin: String, yon: int) -> Button:
	var d := Button.new()
	d.text = metin
	d.flat = true
	d.focus_mode = Control.FOCUS_NONE
	d.add_theme_font_override("font", Tema.metin_yazisi())
	d.add_theme_font_size_override("font_size", 9)
	for ad in ["font_color", "font_focus_color", "font_pressed_color"]:
		d.add_theme_color_override(ad, SOLUK.darkened(0.25))
	d.add_theme_color_override("font_hover_color", KIRMIZI)
	d.pressed.connect(func(): _cevir(yon))
	add_child(d)
	return d


func _sayfa_olustur(mutfak: int) -> Control:
	var sayfa := Control.new()
	var yari := KART.size.x / 2
	sayfa.position = KART.position + Vector2(0.0 if mutfak % 2 == 1 else yari, 0.0)
	sayfa.size = Vector2(yari, KART.size.y)
	sayfa.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(sayfa)
	var baslik := Tema.yazi(Bolumler.mutfak_adi(mutfak), YESIL, 15, true)
	baslik.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	baslik.position = Vector2(16, 6)
	sayfa.add_child(baslik)
	var not_yazisi := Tema.yazi(Bolumler.mutfak_notu(mutfak), SOLUK.darkened(0.2), 8)
	not_yazisi.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	not_yazisi.position = Vector2(16, 27)
	sayfa.add_child(not_yazisi)
	var y := 44.0
	for no in range(1, Bolumler.sayi() + 1):
		if Bolumler.LISTE[no - 1]["mutfak"] != mutfak:
			continue
		var satir := MenuSatiri.new(no)
		satir.position = Vector2(8, y)
		satir.size = Vector2(yari - 16, SATIR_BOYU - 2)
		satir.pressed.connect(_oyna.bind(no))
		sayfa.add_child(satir)
		_satirlar[no] = satir
		y += SATIR_BOYU
	return sayfa


## Ok tuşlarıyla gezinme: yukarı/aşağı aynı sayfada (uçlarda başa döner), sol/sağ karşı sayfanın
## aynı sıradaki (yoksa en yakın) açık satırına. Sayfanın dışına çıkan sol/sağ _input'ta sayfa çevirir.
func _odak_sirasini_kur() -> void:
	var sayfa_satirlari := {}  # mutfak -> açık satırlar, sırayla
	for no in _satirlar:
		var satir: MenuSatiri = _satirlar[no]
		if not satir.disabled:
			var mutfak: int = Bolumler.LISTE[no - 1]["mutfak"]
			if not sayfa_satirlari.has(mutfak):
				sayfa_satirlari[mutfak] = []
			sayfa_satirlari[mutfak].append(satir)
	for mutfak in sayfa_satirlari:
		var satirlar: Array = sayfa_satirlari[mutfak]
		var karsi: Array = sayfa_satirlari.get(mutfak + 1 if mutfak % 2 == 1 else mutfak - 1, [])
		for i in satirlar.size():
			var satir: MenuSatiri = satirlar[i]
			satir.focus_neighbor_top = satir.get_path_to(satirlar[i - 1])
			satir.focus_neighbor_bottom = satir.get_path_to(satirlar[(i + 1) % satirlar.size()])
			var yan: NodePath = satir.get_path_to(karsi[mini(i, karsi.size() - 1)]) if karsi else satir.get_path_to(satir)
			if mutfak % 2 == 1:
				satir.focus_neighbor_right = yan
			else:
				satir.focus_neighbor_left = yan


func _yapragi_goster(yaprak: int) -> void:
	_yaprak = clampi(yaprak, 0, _yaprak_sayisi - 1)
	for i in _sayfalar.size():
		_sayfalar[i].visible = i / 2 == _yaprak
	_onceki.visible = _yaprak > 0
	_sonraki.visible = _yaprak < _yaprak_sayisi - 1
	queue_redraw()


## Sayfayı çevirir; seçim yeni sayfadaki (sag_sayfa: sağdaki) ilk açık satıra geçer.
func _cevir(yon: int, sag_sayfa := false) -> void:
	var yeni := _yaprak + yon
	if yeni < 0 or yeni >= _yaprak_sayisi:
		return
	_yapragi_goster(yeni)
	Ses.cal("kayma")
	var mutfak := yeni * 2 + (2 if sag_sayfa else 1)
	if mutfak > _sayfalar.size():
		mutfak = yeni * 2 + 1
	var ilk_acik: MenuSatiri = null
	for no in _satirlar:
		var satir: MenuSatiri = _satirlar[no]
		if satir.is_visible_in_tree() and not satir.disabled:
			if Bolumler.LISTE[no - 1]["mutfak"] == mutfak:
				satir.grab_focus()
				return
			if ilk_acik == null:
				ilk_acik = satir
	if ilk_acik:
		ilk_acik.grab_focus()
	else:
		get_viewport().gui_release_focus()


func _oyna(no: int) -> void:
	Genel.secili_bolum = no
	Genel.ekrana_git(Genel.OYUN)


func _geri() -> void:
	Genel.ekrana_git(Genel.ANA_MENU)


## Sol sayfada sola, sağ sayfada (ya da tek sayfalı yaprakta) sağa basınca sayfa çevrilir.
func _input(olay: InputEvent) -> void:
	var odak := get_viewport().gui_get_focus_owner() as MenuSatiri
	if odak == null:  # açık bölümü olmayan sayfalarda seçili satır yok
		if olay.is_action_pressed("ui_right"):
			_cevir(1)
			get_viewport().set_input_as_handled()
		elif olay.is_action_pressed("ui_left"):
			_cevir(-1, true)
			get_viewport().set_input_as_handled()
		return
	var mutfak: int = Bolumler.LISTE[odak.no - 1]["mutfak"]
	var sag_sayfada := mutfak % 2 == 0
	if olay.is_action_pressed("ui_right") and (sag_sayfada or mutfak == _sayfalar.size()):
		_cevir(1)
		get_viewport().set_input_as_handled()
	elif olay.is_action_pressed("ui_left") and not sag_sayfada:
		_cevir(-1, true)
		get_viewport().set_input_as_handled()


func _unhandled_input(olay: InputEvent) -> void:
	if olay.is_action_pressed("ui_cancel"):
		_geri()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), MASA)
	for x in range(0, int(size.x), 12):  # masa örtüsünün dokusu
		draw_line(Vector2(x, 0), Vector2(x, size.y), MASA.darkened(0.08), 1.0)
	# Kartın gölgesi, kâğıdı, yaldızlı çerçevesi ve ortadaki kırım
	draw_rect(Rect2(KART.position + Vector2(0, 5), KART.size), MASA.darkened(0.45))
	draw_rect(KART, KAGIT)
	draw_rect(KART.grow(-5), YALDIZ, false, 1.5)
	draw_rect(KART.grow(-8), YALDIZ, false, 0.5)
	var orta := KART.position.x + KART.size.x / 2
	draw_dashed_line(Vector2(orta, KART.position.y + 12), Vector2(orta, KART.end.y - 12), YALDIZ, 1.0, 3.0)
	# Toplam yıldız sayısının yanındaki yıldız
	var yildiz := PackedVector2Array()
	var yazi_eni := Tema.baslik_yazisi().get_string_size(_toplam_metni, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x
	for i in 10:
		var r := 6.0 if i % 2 == 0 else 2.6
		yildiz.append(Vector2(KART.end.x - yazi_eni - 10, 12) + Vector2.from_angle(-PI / 2 + PI * i / 5.0) * r)
	draw_colored_polygon(yildiz, Tema.PEYNIR_SARISI)
	draw_polyline(yildiz + PackedVector2Array([yildiz[0]]), Tema.KONTUR, 1.0)
	if _yaprak_sayisi > 1:
		draw_string(Tema.metin_yazisi(), Vector2(KART.position.x, KART.end.y - 10),
				tr("sayfa %d / %d") % [_yaprak + 1, _yaprak_sayisi], HORIZONTAL_ALIGNMENT_CENTER, KART.size.x, 8, SOLUK)


## Menüdeki bir pizza satırı (bir bölüm). İçini kendisi çizer; fareyle ya da odakla sarı yanar.
class MenuSatiri extends Button:
	const Tema := preload("res://betikler/tema.gd")
	const Bolumler := preload("res://betikler/bolumler.gd")
	const Yildizlar := preload("res://betikler/yildizlar.gd")
	const RESIMLER := "res://varliklar/cizimler/%s.png"
	## Araçların ve engellerin resimleri (Bolumler.ETIKETLER'deki adlarla)
	const ARAC_RESIMLERI := {"rende": "rende", "bıçak": "bicak", "çöp": "cop", "yağlı zemin": "yagli", "kedi": "kedi"}
	const SOLUK_YAZI := Color("b3a593")

	var no: int
	var _bitti: bool
	var _acik: bool
	var _resimler: Array[Texture2D] = []
	var _araclar: Array[Texture2D] = []

	func _init(bolum_no: int) -> void:
		no = bolum_no
		var ilerleme = Genel.ilerleme
		_bitti = ilerleme.bitti_mi(no)
		_acik = ilerleme.acik_mi(no)
		disabled = not _acik
		focus_mode = Control.FOCUS_ALL if _acik else Control.FOCUS_NONE
		if _acik:
			mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		var bos := StyleBoxEmpty.new()
		var yanan := StyleBoxFlat.new()
		yanan.bg_color = Color("ffe89a")
		yanan.set_corner_radius_all(4)
		for durum in ["normal", "disabled"]:
			add_theme_stylebox_override(durum, bos)
		for durum in ["hover", "pressed", "focus", "hover_pressed"]:
			add_theme_stylebox_override(durum, yanan)
		for ad in Bolumler.LISTE[no - 1]["tarif"]:
			var yol: String = RESIMLER % ad
			if ResourceLoader.exists(yol):
				_resimler.append(load(yol))
		for ad in Bolumler.etiketler(no):
			var yol: String = RESIMLER % ARAC_RESIMLERI[ad]
			if ResourceLoader.exists(yol):
				_araclar.append(load(yol))
		if _bitti:
			tooltip_text = tr("En iyi: %d hamle") % ilerleme.en_iyi(no)
			# Sağ üst köşede
			var yildizlar := Yildizlar.new(Bolumler.yildiz(no, ilerleme.en_iyi(no)), 4.5)
			yildizlar.anchor_left = 1.0
			yildizlar.anchor_right = 1.0
			yildizlar.offset_left = -yildizlar.custom_minimum_size.x - 6
			yildizlar.offset_right = -6
			yildizlar.offset_top = 3
			yildizlar.offset_bottom = 3 + yildizlar.custom_minimum_size.y
			add_child(yildizlar)

	func _draw() -> void:
		var bolum: Dictionary = Bolumler.LISTE[no - 1]
		var metin := Tema.metin_yazisi()
		var kalin := Tema.baslik_yazisi()
		var koyu := Tema.KONTUR if _acik else SOLUK_YAZI
		var kirmizi := Tema.KIRMIZI if _acik else Color("d2b2a8")
		draw_string(kalin, Vector2(2, 23), str(no), HORIZONTAL_ALIGNMENT_CENTER, 24, 16, kirmizi)
		draw_string(kalin, Vector2(30, 14), Bolumler.bolum_adi(no), HORIZONTAL_ALIGNMENT_LEFT, -1, 11, koyu)
		# Tarifteki malzemelerin resimleri; ince bir çizgiden sonra araçlar ve engeller
		var x := 30.0
		if _acik:
			for resim in _resimler:
				draw_texture_rect(resim, Rect2(x, 17, 13, 13), false)
				x += 14.0
			if not _araclar.is_empty():
				draw_line(Vector2(x + 2, 18), Vector2(x + 2, 29), Color("d9c7a0"), 1.0)
				x += 6.0
				for resim in _araclar:
					draw_texture_rect(resim, Rect2(x, 17, 13, 13), false)
					x += 14.0
		else:
			var adlar := PackedStringArray()
			for ad in bolum["tarif"]:
				adlar.append(Bolumler.malzeme_adi(ad).to_lower())
			# Sağdaki damgaya değmesin: sığmazsa küçülür, yine sığmazsa sonu "…" ile kesilir.
			var yer := size.x - 6 - 58 - 30
			var boy := 8
			var yazi := ", ".join(adlar)
			if metin.get_string_size(yazi, HORIZONTAL_ALIGNMENT_LEFT, -1, boy).x > yer:
				boy = 7
			while adlar.size() > 1 and metin.get_string_size(yazi, HORIZONTAL_ALIGNMENT_LEFT, -1, boy).x > yer:
				adlar.remove_at(adlar.size() - 1)
				yazi = ", ".join(adlar) + "…"
			draw_string(metin, Vector2(30, 27), yazi, HORIZONTAL_ALIGNMENT_LEFT, -1, boy, koyu)
		# Sağda: yıldızlar ve en iyi hamle; sıradaki bölümde öneri; kilitlide damga
		var sag := size.x - 6
		if _bitti:
			draw_string(metin, Vector2(sag - 60, 27), tr("%d hamle") % Genel.ilerleme.en_iyi(no),
					HORIZONTAL_ALIGNMENT_RIGHT, 60, 8, Color("8a7a6a"))
		elif _acik:
			_egik_etiket(Vector2(sag - 32, 23), tr("Şefin önerisi"), Tema.FESLEGEN_YESILI, Tema.UN_BEYAZI, true)
		else:
			_egik_etiket(Vector2(sag - 26, 23), tr("Bugün yok"), Color.TRANSPARENT, Color("b5485a"), false)

	## Hafif eğik bir etiket (dolu: zeminli) ya da damga (yalnız çerçeve).
	func _egik_etiket(merkez: Vector2, yazi: String, zemin: Color, renk: Color, dolu: bool) -> void:
		var font := Tema.baslik_yazisi()
		var boy := font.get_string_size(yazi, HORIZONTAL_ALIGNMENT_LEFT, -1, 9)
		var kutu := Rect2(-boy.x / 2 - 5, -8, boy.x + 10, 15)
		draw_set_transform(merkez, deg_to_rad(5.0 if dolu else -6.0))
		if dolu:
			draw_rect(kutu, zemin)
		else:
			draw_rect(kutu, renk, false, 1.5)
		draw_string(font, Vector2(-boy.x / 2, 4), yazi, HORIZONTAL_ALIGNMENT_LEFT, -1, 9, renk)
		draw_set_transform_matrix(Transform2D.IDENTITY)
