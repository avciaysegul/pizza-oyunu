extends Control
## Sipariş tahtası: dükkânın tezgâhında bekleyen müşteriler. Her müşterinin balonunda istediği
## pizza, hamle sınırı ve bırakacağı bahşiş yazar. Balona (ya da müşteriye) basınca o bölüm sipariş
## olarak açılır. Kurallar betikler/siparisler.gd'de. Esc ya da Geri: bölüm seçme ekranı.

const Tema := preload("res://betikler/tema.gd")
const Bolumler := preload("res://betikler/bolumler.gd")
const Siparisler := preload("res://betikler/siparisler.gd")

const DUVAR := Color("ead9bd")
const DUVAR_ALTI := Color("d9bf94")
const TEZGAH_Y := 206.0
const TEZGAH_UST := Color("6b3f22")
const TEZGAH := Color("a0703c")
const YER_ENI := 160.0

var _yerler: Array[MusteriYeri] = []


func _ready() -> void:
	theme = Tema.olustur()
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var ilerleme = Genel.ilerleme
	Genel.aktif_siparis = -1
	if Siparisler.tahtayi_doldur(ilerleme, RandomNumberGenerator.new()):
		ilerleme.kaydet()

	var geri := Tema.dugme(tr("Geri"), _geri)
	geri.position = Vector2(8, 6)
	geri.focus_mode = Control.FOCUS_NONE
	geri.add_theme_font_size_override("font_size", 9)
	add_child(geri)

	for sira in ilerleme.siparisler.size():
		var siparis: Dictionary = ilerleme.siparisler[sira]
		var yer := MusteriYeri.new(siparis)
		var orta: float = YER_ENI / 2 + siparis["yer"] * YER_ENI
		yer.position = Vector2(orta - 72, 38)
		yer.size = Vector2(144, TEZGAH_Y - 38)
		yer.pressed.connect(Genel.siparis_al.bind(sira))
		add_child(yer)
		_yerler.append(yer)
	_yerler.sort_custom(func(a, b): return a.position.x < b.position.x)
	for i in _yerler.size():  # sol/sağ ok tuşları yan yana müşteriler arasında gezer
		var sol := _yerler[(i - 1 + _yerler.size()) % _yerler.size()]
		var sag := _yerler[(i + 1) % _yerler.size()]
		_yerler[i].focus_neighbor_left = _yerler[i].get_path_to(sol)
		_yerler[i].focus_neighbor_right = _yerler[i].get_path_to(sag)
	if not _yerler.is_empty():
		_yerler[0].grab_focus()


func _geri() -> void:
	Genel.ekrana_git(Genel.BOLUM_SECME)


func _unhandled_input(olay: InputEvent) -> void:
	if olay.is_action_pressed("ui_cancel"):
		_geri()


func _draw() -> void:
	var ekran := get_viewport_rect().size
	draw_rect(Rect2(Vector2.ZERO, ekran), DUVAR)
	# Tezgâhın arkasındaki lambri
	draw_rect(Rect2(0, TEZGAH_Y - 46, ekran.x, 46), DUVAR_ALTI)
	draw_line(Vector2(0, TEZGAH_Y - 46), Vector2(ekran.x, TEZGAH_Y - 46), Tema.KONTUR.lightened(0.45), 1.0)
	# Başlık ve bahşiş
	draw_string(Tema.baslik_yazisi(), Vector2(0, 21), tr("Siparişler"), HORIZONTAL_ALIGNMENT_CENTER,
			ekran.x, 17, Tema.KIRMIZI)
	var bahsis := str(Genel.ilerleme.bahsis)
	var font := Tema.baslik_yazisi()
	var eni := font.get_string_size(bahsis, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x
	draw_string(font, Vector2(ekran.x - 10 - eni, 20), bahsis, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Tema.KONTUR)
	MusteriYeri.bozuk_para(self, Vector2(ekran.x - 20 - eni, 16), 6.0)
	# Tezgâh
	draw_rect(Rect2(0, TEZGAH_Y, ekran.x, ekran.y - TEZGAH_Y), TEZGAH)
	for x in range(0, int(ekran.x), 40):
		draw_line(Vector2(x, TEZGAH_Y + 8), Vector2(x, ekran.y), TEZGAH.darkened(0.15), 1.0)
	draw_rect(Rect2(0, TEZGAH_Y, ekran.x, 8), TEZGAH_UST)
	# Müşterilerin adları tezgâhın önünde; boş yerlerde not
	var yazi := Tema.metin_yazisi()
	var dolu := {}
	for siparis in Genel.ilerleme.siparisler:
		dolu[siparis["yer"]] = true
		draw_string(Tema.baslik_yazisi(), Vector2(siparis["yer"] * YER_ENI, TEZGAH_Y + 26),
				Siparisler.musteri(siparis)["ad"], HORIZONTAL_ALIGNMENT_CENTER, YER_ENI, 10, Tema.UN_BEYAZI)
	if dolu.size() < Siparisler.MASA:
		var bos_x := dolu.size() * YER_ENI
		draw_string(yazi, Vector2(bos_x, TEZGAH_Y - 70), tr("Yeni bölümler açtıkça"), HORIZONTAL_ALIGNMENT_CENTER,
				ekran.x - bos_x, 10, Tema.KONTUR.lightened(0.35))
		draw_string(yazi, Vector2(bos_x, TEZGAH_Y - 57), tr("yeni müşteriler gelir."), HORIZONTAL_ALIGNMENT_CENTER,
				ekran.x - bos_x, 10, Tema.KONTUR.lightened(0.35))
	draw_string(yazi, Vector2(0, ekran.y - 14), tr("Pizzayı hamle sınırını aşmadan fırına götür, bahşişi kap."),
			HORIZONTAL_ALIGNMENT_CENTER, ekran.x, 9, Color("f3dfbf"))


## Bir müşteri ve konuşma balonu. Kendi içini çizer; fareyle ya da odakla balon yanar ve kalkar.
class MusteriYeri extends Button:
	const Tema := preload("res://betikler/tema.gd")
	const Bolumler := preload("res://betikler/bolumler.gd")
	const Siparisler := preload("res://betikler/siparisler.gd")
	const BALON := Rect2(2, 0, 140, 88)
	const PORTRE := Rect2(34, 98, 76, 76)  # alt kısmını tezgâh örter
	const KAGIT := Color("fffaf0")
	const SOLUK := Color("8a7a6a")

	var siparis: Dictionary
	var _musteri: Texture2D
	var _katmanlar: Array[Texture2D] = []
	var _istek: Label
	var _kalkma := 0.0  # balonun yukarı kalkışı (piksel), fare ya da odakla

	func _init(s: Dictionary) -> void:
		siparis = s
		focus_mode = Control.FOCUS_ALL
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		var bos := StyleBoxEmpty.new()
		for durum in ["normal", "hover", "pressed", "focus", "hover_pressed", "disabled"]:
			add_theme_stylebox_override(durum, bos)
		var yol := "res://varliklar/cizimler/%s.png" % Siparisler.musteri(siparis)["cizim"]
		if ResourceLoader.exists(yol):
			_musteri = load(yol)
		var bolum: Dictionary = Bolumler.LISTE[siparis["bolum"] - 1]
		for ad in ["hamur"] + Bolumler.pizza_katmanlari(bolum["tarif"], bolum["tarif"]):
			var cizim := "res://varliklar/cizimler/%s.png" % ad
			if ResourceLoader.exists(cizim):
				_katmanlar.append(load(cizim))
		tooltip_text = tr("Siparişi al")
		_istek = Tema.yazi(Siparisler.istek(siparis), Tema.KONTUR, 9)
		_istek.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_istek.add_theme_constant_override("line_spacing", -4)
		_istek.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		_istek.position = BALON.position + Vector2(8, 37)
		_istek.size = Vector2(BALON.size.x - 16, 26)
		_istek.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_istek)

	func _process(delta: float) -> void:
		var hedef := 3.0 if (is_hovered() or has_focus()) else 0.0
		var onceki := _kalkma
		_kalkma = move_toward(_kalkma, hedef, delta * 30.0)
		if _kalkma != onceki:
			_istek.position.y = BALON.position.y + 37 - _kalkma
			queue_redraw()

	func _draw() -> void:
		var secili := is_hovered() or has_focus()
		# Müşteri (tezgâhın üstünde kalan kısmı)
		if _musteri:
			var gorunen := (size.y - PORTRE.position.y) / PORTRE.size.y
			draw_texture_rect_region(_musteri, Rect2(PORTRE.position, Vector2(PORTRE.size.x, size.y - PORTRE.position.y)),
					Rect2(0, 0, 128, 128 * gorunen))
		# Balon
		var balon := BALON
		balon.position.y -= _kalkma
		var kenar := Tema.PEYNIR_SARISI.darkened(0.15) if secili else Tema.KONTUR
		var kuyruk := PackedVector2Array([Vector2(62, balon.end.y - 1), Vector2(80, balon.end.y - 1),
				Vector2(70, PORTRE.position.y + 2)])
		draw_rect(Rect2(balon.position + Vector2(2, 3), balon.size), Color(0, 0, 0, 0.18))
		draw_colored_polygon(kuyruk, KAGIT)
		draw_polyline(PackedVector2Array([kuyruk[0], kuyruk[2], kuyruk[1]]), kenar, 2.0 if secili else 1.5)
		draw_rect(balon, KAGIT)
		draw_rect(balon, kenar, false, 2.0 if secili else 1.5)
		draw_line(kuyruk[0] + Vector2(1.5, 0), kuyruk[1] - Vector2(1.5, 0), KAGIT, 2.0)
		# Pizza, adı ve bölümü
		var pizza := Rect2(balon.position + Vector2(6, 5), Vector2(32, 32))
		for i in _katmanlar.size():
			draw_texture_rect(_katmanlar[i], pizza, false, Color("ffd9a8") if i == 0 else Color.WHITE)
		var kalin := Tema.baslik_yazisi()
		var metin := Tema.metin_yazisi()
		draw_string(kalin, balon.position + Vector2(42, 19), Bolumler.bolum_adi(siparis["bolum"]),
				HORIZONTAL_ALIGNMENT_LEFT, balon.size.x - 46, 12, Tema.KIRMIZI)
		draw_string(metin, balon.position + Vector2(42, 31), tr("%d. bölüm") % siparis["bolum"],
				HORIZONTAL_ALIGNMENT_LEFT, -1, 8, SOLUK)
		# Alt satır: hamle sınırı solda, bahşiş sağda
		var alt := balon.position.y + balon.size.y - 8
		draw_line(Vector2(balon.position.x + 6, alt - 12), Vector2(balon.end.x - 6, alt - 12), Color("eadcc4"), 1.0)
		draw_string(kalin, Vector2(balon.position.x + 8, alt), tr("En çok %d hamle") % Siparisler.sinir(siparis),
				HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Tema.KONTUR)
		var kazanc := "+%d" % Siparisler.bahsis(siparis)
		var eni := kalin.get_string_size(kazanc, HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x
		draw_string(kalin, Vector2(balon.end.x - 8 - eni, alt), kazanc, HORIZONTAL_ALIGNMENT_LEFT, -1, 10,
				Tema.FESLEGEN_YESILI)
		bozuk_para(self, Vector2(balon.end.x - 16 - eni, alt - 3.5), 4.5)
		if siparis["aceleci"]:
			_acele_etiketi(Vector2(balon.end.x - 26, balon.position.y - 1))

	## Sağ üst köşede eğik kırmızı etiket: aceleci müşteri.
	func _acele_etiketi(merkez: Vector2) -> void:
		var font := Tema.baslik_yazisi()
		var yazi := tr("Acelesi var!")
		var boy := font.get_string_size(yazi, HORIZONTAL_ALIGNMENT_LEFT, -1, 9)
		var kutu := Rect2(-boy.x / 2 - 5, -8, boy.x + 10, 15)
		draw_set_transform(merkez, deg_to_rad(6.0))
		draw_rect(kutu, Tema.KIRMIZI)
		draw_string(font, Vector2(-boy.x / 2, 4), yazi, HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Tema.UN_BEYAZI)
		draw_set_transform_matrix(Transform2D.IDENTITY)

	## Bahşiş simgesi: sarı bir bozuk para.
	static func bozuk_para(tuval: CanvasItem, merkez: Vector2, r: float) -> void:
		tuval.draw_circle(merkez, r + 1.0, Tema.KONTUR)
		tuval.draw_circle(merkez, r, Tema.PEYNIR_SARISI)
		tuval.draw_arc(merkez, r * 0.6, 0, TAU, 16, Tema.PEYNIR_SARISI.darkened(0.25), 1.0)
