extends Control
## Ana menü: akşam saatinde pizzacının dükkân önü. Tabelada oyunun adı, vitrinde aşçı ve fırın.
## Ekran açılınca dükkânın kapısı içeri doğru açılır; kapının ardında Oyna, Ayarlar ve Çıkış
## belirir. Bir tuşa basmak ya da tıklamak kapıyı hemen açar. Oyun açıkken menüye yeniden
## dönülünce kapı açık gelir. Fare ya da ok tuşları + Enter ile kullanılır.

const Tema := preload("res://betikler/tema.gd")

const KAPI_BEKLEME := 0.5  # saniye: ekran açıldıktan sonra kapı açılmadan önce
const KAPI_SURESI := 0.7

# Dükkânın renkleri
const GOK := Color("243039")
const CEPHE := Color("ead9bd")
const CEPHE_ALT := Color("c9a77c")
const TABELA := Color("1f5a33")
const ALTIN := Color("e8c45a")
const AHSAP := Color("4a2a18")
const KAPI := Color("7a3b22")
const VITRIN_ISIGI := Color("f6b14a")
const ICERI := Color("f7c873")
const KALDIRIM := Color("8f989e")
const KIRMIZI := Tema.KIRMIZI
const KREM := Color("fff8ec")
const KONTUR := Tema.KONTUR

# Yerleşim (ekran 480x270)
const VITRIN := Rect2(56, 98, 214, 112)
const KAPI_YERI := Rect2(318, 94, 104, 144)
const ZEMIN_Y := 238.0

static var _kapi_acildi_mi := false  # oyun açıkken menüye dönülünce kapı açık gelsin

var _kapi := 0.0:  # 0 kapalı, 1 açık
	set(deger):
		_kapi = deger
		queue_redraw()
var _dugmeler: VBoxContainer
var _cizimler := {}
var _tween: Tween


func _ready() -> void:
	theme = Tema.olustur()
	set_anchors_preset(Control.PRESET_FULL_RECT)
	for ad in ["asci", "kedi"]:
		var yol := "res://varliklar/cizimler/%s.png" % ad
		if ResourceLoader.exists(yol):
			_cizimler[ad] = load(yol)

	_dugmeler = VBoxContainer.new()
	_dugmeler.add_theme_constant_override("separation", 6)
	_dugmeler.position = KAPI_YERI.position + Vector2(12, 30)
	_dugmeler.size = Vector2(KAPI_YERI.size.x - 24, 0)
	add_child(_dugmeler)
	var oyna := Tema.dugme("Oyna", func(): Genel.ekrana_git(Genel.BOLUM_SECME))
	Tema.birincil_yap(oyna)
	oyna.add_theme_font_size_override("font_size", 15)
	_dugmeler.add_child(oyna)
	_dugmeler.add_child(Tema.dugme("Ayarlar", func(): Genel.ekrana_git(Genel.AYARLAR)))
	# Web sürümünde oyunu kapatmak tarayıcı sekmesinin işi.
	if not OS.has_feature("web"):
		_dugmeler.add_child(Tema.dugme("Çıkış", func(): get_tree().quit()))

	if _kapi_acildi_mi:
		_kapi = 1.0
		_dugmeleri_goster(false)
	else:
		_dugmeler.modulate.a = 0.0
		_dugmeler.visible = false
		_tween = create_tween()
		_tween.tween_interval(KAPI_BEKLEME)
		_tween.tween_callback(_kapiyi_ac)


func _kapiyi_ac() -> void:
	_kapi_acildi_mi = true
	_tween = create_tween()
	_tween.tween_property(self, "_kapi", 1.0, KAPI_SURESI).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_tween.tween_callback(_dugmeleri_goster.bind(true))


func _dugmeleri_goster(yavas: bool) -> void:
	_dugmeler.visible = true
	if yavas:
		create_tween().tween_property(_dugmeler, "modulate:a", 1.0, 0.25)
	else:
		_dugmeler.modulate.a = 1.0
	(_dugmeler.get_child(0) as Button).grab_focus()


## Kapı açılırken basılan tuş ya da tıklama kapıyı hemen açar.
func _unhandled_input(olay: InputEvent) -> void:
	if _dugmeler.visible:
		return
	if (olay is InputEventKey and olay.pressed) or (olay is InputEventMouseButton and olay.pressed):
		if _tween:
			_tween.kill()
		_kapi_acildi_mi = true
		_kapi = 1.0
		_dugmeleri_goster(false)
		get_viewport().set_input_as_handled()


# --- Çizim ---

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), GOK)
	# Cephe
	draw_rect(Rect2(36, 30, 408, ZEMIN_Y - 30), CEPHE)
	draw_rect(Rect2(36, ZEMIN_Y - 20, 408, 20), CEPHE_ALT)
	draw_line(Vector2(36, ZEMIN_Y - 20), Vector2(444, ZEMIN_Y - 20), CEPHE_ALT.darkened(0.2), 1.0)
	_tabela()
	_tente()
	_vitrin()
	_kapi_ciz()
	_kaldirim()
	if _cizimler.has("kedi"):
		draw_texture_rect(_cizimler["kedi"], Rect2(430, ZEMIN_Y - 22, 30, 30), false)


func _tabela() -> void:
	var alan := Rect2(124, 6, 232, 42)
	draw_rect(alan.grow(2), ALTIN)
	draw_rect(alan, TABELA)
	draw_rect(alan.grow(-3), ALTIN, false, 1.0)
	var yazi := Tema.LOGO_YAZISI
	# Koyu gölge, üstünde altın harfler
	draw_string(yazi, Vector2(alan.position.x + 1, 40), "Pizza Oyunu",
			HORIZONTAL_ALIGNMENT_CENTER, alan.size.x, 26, TABELA.darkened(0.5))
	draw_string(yazi, Vector2(alan.position.x, 38), "Pizza Oyunu",
			HORIZONTAL_ALIGNMENT_CENTER, alan.size.x, 26, Color("f4d46a"))


## Kırmızı-beyaz çizgili tente, alt kenarı dalgalı.
func _tente() -> void:
	const UST := 56.0
	const ALT := 78.0
	const SERIT := 20.0
	var x := 28.0
	var i := 0
	while x < 452.0:
		var renk := KIRMIZI if i % 2 == 0 else KREM
		draw_rect(Rect2(x, UST, SERIT, ALT - UST), renk)
		draw_circle(Vector2(x + SERIT / 2, ALT), SERIT / 2, renk)
		x += SERIT
		i += 1
	draw_rect(Rect2(26, UST - 4, 428, 5), KIRMIZI.darkened(0.35))


func _vitrin() -> void:
	draw_rect(VITRIN.grow(5), AHSAP)
	var cam := VITRIN
	draw_rect(cam, VITRIN_ISIGI)
	# İçeride: tuğla fırın ve ateşi
	var firin := Vector2(cam.position.x + 150, cam.end.y - 4)
	_yarim_daire(firin, 46, Color("8a3b22"))
	_yarim_daire(firin, 30, Color("2b120a"))
	draw_colored_polygon(PackedVector2Array([
		firin + Vector2(-22, 0), firin + Vector2(-12, -22), firin + Vector2(-5, -10),
		firin + Vector2(2, -26), firin + Vector2(9, -11), firin + Vector2(15, -19),
		firin + Vector2(22, 0)]), Color("ff8a1c"))
	draw_colored_polygon(PackedVector2Array([
		firin + Vector2(-12, 0), firin + Vector2(-4, -14), firin + Vector2(2, -6),
		firin + Vector2(8, -15), firin + Vector2(13, 0)]), Tema.PEYNIR_SARISI)
	draw_rect(Rect2(cam.position.x, cam.end.y - 4, cam.size.x, 4), Color("8a3b22"))
	# Tezgâhın arkasındaki aşçı
	if _cizimler.has("asci"):
		draw_texture_rect(_cizimler["asci"], Rect2(cam.position.x + 18, cam.end.y - 62, 60, 60), false)
	# Cama boyanmış yazı
	draw_string(Tema.metin_yazisi(), Vector2(cam.position.x, cam.position.y + 16),
			"Malzemeleri hamura it, pizzayı fırına götür", HORIZONTAL_ALIGNMENT_CENTER, cam.size.x, 9, KREM)
	# Camdaki yansımalar
	var yansima := Color(1, 1, 1, 0.22)
	draw_line(cam.position + Vector2(150, 24), cam.position + Vector2(120, 70), yansima, 6.0)
	draw_line(cam.position + Vector2(176, 24), cam.position + Vector2(156, 54), yansima, 3.0)
	draw_rect(cam, AHSAP, false, 2.0)


func _yarim_daire(merkez: Vector2, yaricap: float, renk: Color) -> void:
	var noktalar := PackedVector2Array()
	for i in 25:
		noktalar.append(merkez + Vector2.from_angle(PI + PI * i / 24.0) * yaricap)
	draw_colored_polygon(noktalar, renk)


func _kapi_ciz() -> void:
	var yer := KAPI_YERI
	draw_rect(yer.grow(5), AHSAP)
	# Kapının ardı: içerinin sıcak ışığı ve tahta zemin
	draw_rect(yer, ICERI)
	draw_rect(Rect2(yer.position.x, yer.end.y - 18, yer.size.x, 18), Color("d99a4e"))
	for x in range(int(yer.position.x) + 10, int(yer.end.x), 14):
		draw_line(Vector2(x, yer.end.y - 18), Vector2(x - 6, yer.end.y), Color("c2833a"), 1.0)
	# Kapı kanadı: sol kenarındaki menteşeden içeri döner; açıldıkça daralır ve kararır.
	var k := maxf(_kapi, 0.0)
	var genislik := yer.size.x * cos(minf(k, 1.15) * PI * 0.43)
	var daralma := 8.0 * k
	var sol_ust := yer.position
	var sol_alt := Vector2(yer.position.x, yer.end.y)
	var sag_ust := Vector2(yer.position.x + genislik, yer.position.y + daralma)
	var sag_alt := Vector2(yer.position.x + genislik, yer.end.y - daralma)
	var renk := KAPI.darkened(0.35 * minf(k, 1.0))
	draw_colored_polygon(PackedVector2Array([sol_ust, sag_ust, sag_alt, sol_alt]), renk)
	if genislik < 6.0:
		return
	draw_polyline(PackedVector2Array([sol_ust, sag_ust, sag_alt, sol_alt, sol_ust]), KONTUR, 1.5)
	var oran := genislik / yer.size.x
	# Üstte cam, altta tahta pano, sağda kol
	var cam := Rect2(yer.position.x + 12 * oran, yer.position.y + 14, (yer.size.x - 24) * oran, 52)
	draw_rect(cam, VITRIN_ISIGI.lerp(renk, 0.25 + 0.5 * minf(k, 1.0)))
	draw_rect(cam, KONTUR, false, 1.0)
	var pano := Rect2(yer.position.x + 12 * oran, yer.position.y + 80, (yer.size.x - 24) * oran, 48)
	draw_rect(pano, renk.darkened(0.2), false, 2.0)
	draw_circle(Vector2(yer.position.x + genislik - 10 * oran, yer.position.y + 76), 3.0, ALTIN)
	# Camdaki "Açık" levhası; kapı döndükçe yan döner ve kaybolur
	if k < 0.5:
		var levha := Rect2(yer.position.x + 26 * oran, yer.position.y + 30, 52 * oran, 22)
		var ip := levha.position + Vector2(levha.size.x / 2, -10)
		draw_line(ip, levha.position + Vector2(6 * oran, 0), KONTUR, 1.0)
		draw_line(ip, levha.position + Vector2(levha.size.x - 6 * oran, 0), KONTUR, 1.0)
		draw_rect(levha, KIRMIZI)
		draw_rect(levha, KONTUR, false, 1.0)
		draw_string(Tema.LOGO_YAZISI, Vector2(levha.position.x, levha.position.y + 16), "Açık",
				HORIZONTAL_ALIGNMENT_CENTER, levha.size.x, 13, KREM)


func _kaldirim() -> void:
	draw_rect(Rect2(0, ZEMIN_Y, size.x, size.y - ZEMIN_Y), KALDIRIM)
	draw_line(Vector2(0, ZEMIN_Y), Vector2(size.x, ZEMIN_Y), KALDIRIM.darkened(0.3), 2.0)
	for x in range(30, int(size.x), 90):
		draw_line(Vector2(x, ZEMIN_Y), Vector2(x - 10, size.y), KALDIRIM.darkened(0.15), 1.0)
