extends Control
## Ayarlar ekranı: müzik ve efekt sesi, dil, tam ekran. Değişiklik hemen duyulur ya da görülür;
## ekrandan çıkarken (Geri ya da Esc) dosyaya kaydedilir. Dil değişince ekran yeni dilde yeniden kurulur.
## Görünüş: mutfağın fayanslı duvarına raptiyeyle tutturulmuş krem bir kart; her satırın başında küçük
## bir simge, kaydırıcıların tutamağı dönen bir pizza. Soldaki rafta müzik açıldıkça nota saçan bir radyo,
## sağdaki rafta dükkânın kedisi.

const Tema := preload("res://betikler/tema.gd")
const Ceviri := preload("res://betikler/ceviri.gd")
const Sevme := preload("res://betikler/sevme.gd")

const FAYANS := Color("f4efe6")
const DERZ := Color("d8cdbb")
const RAF := Color("8a5a32")
const KART := Color("fff8ec")
const RAF_Y := 206.0
const PIZZA_BOYU := 20
# Her satır aynı üç sütun: simge | ad (AD_ENI) | kontrol (KONTROL_ENI). Telefonda satırlar parmak boyunda.
const AD_ENI := 60.0
const KONTROL_ENI := 120.0
const SATIR_BOYU := 24.0
const ANAHTAR := Vector2i(32, 16)  # aç/kapa anahtarının boyu
const KAPALI_RENGI := Color("9c8468")  # kapalı anahtarın koyu ahşap kahvesi
const KAYMA_SURESI := 0.12  # anahtarın topuzunun kayması, saniye
const PIZZA := ["hamur", "ustu_sos", "ustu_peynir", "ustu_sucuk", "ustu_feslegen"]

static var _dil_fareyle := false  # dil fareyle ya da parmakla seçildi: yeni ekranda odak çerçevesi olmasın
static var _dil_secili := false  # dil değişip ekran yeniden kurulunca odak dil düğmesinde kalsın

const KEDI_YERI := Rect2(392, RAF_Y - 42, 46, 42)  # sağdaki raftaki kedi
var _zaman := 0.0
var _kedi: Texture2D
var _fare_kedide := false
var _sevme := Sevme.new()  # kediye dokununca (ya da tıklayınca) kedi yaylanır, kalpler çıkar
var _arka: Control  # duvar, raflar, radyo ve kedi; kartın arkasında
var _pizza_katmanlari: Array[Texture2D] = []
var _ilk_odak: Control  # klavyeyle gezinmeye başlayınca odağın geleceği yer


func _ready() -> void:
	theme = Tema.olustur()
	set_anchors_preset(Control.PRESET_FULL_RECT)

	for katman in PIZZA:
		var yol := "res://varliklar/cizimler/%s.png" % katman
		if ResourceLoader.exists(yol):
			_pizza_katmanlari.append(load(yol))
	if ResourceLoader.exists("res://varliklar/cizimler/kedi.png"):
		_kedi = load("res://varliklar/cizimler/kedi.png")
	_arka = Control.new()
	_arka.set_anchors_preset(Control.PRESET_FULL_RECT)
	_arka.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_arka.draw.connect(_arkayi_ciz)
	add_child(_arka)

	var orta := CenterContainer.new()
	orta.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(orta)
	var kart := PanelContainer.new()
	var kagit := StyleBoxFlat.new()
	kagit.bg_color = KART
	kagit.border_color = Tema.KONTUR
	kagit.set_border_width_all(2)
	kagit.set_corner_radius_all(3)
	kagit.shadow_color = Color(0.17, 0.11, 0.09, 0.35)
	kagit.shadow_size = 0
	kagit.shadow_offset = Vector2(3, 4)
	kagit.content_margin_left = 18
	kagit.content_margin_right = 18
	kagit.content_margin_top = 6 if Tema.dokunmatik() else 10  # telefonda kart ekrana sığsın
	kagit.content_margin_bottom = 6 if Tema.dokunmatik() else 12
	kart.add_theme_stylebox_override("panel", kagit)
	kart.draw.connect(func(): _raptiye(kart))
	orta.add_child(kart)
	var kutu := VBoxContainer.new()
	kutu.add_theme_constant_override("separation", 3 if Tema.dokunmatik() else 4)  # telefonda satırlar daha yüksek
	kart.add_child(kutu)

	var baslik := Tema.yazi(tr("Ayarlar"), Tema.KIRMIZI, Tema.BASLIK_BOYU)
	baslik.add_theme_font_override("font", Tema.LOGO_YAZISI)
	kutu.add_child(baslik)
	var ayarlar = Ses.ayarlar
	var muzik := _kaydirac(kutu, "muzik", tr("Müzik"), ayarlar.muzik, func(deger: float):
		Ses.ayarlar.muzik = deger
		Ses.uygula())
	_kaydirac(kutu, "efekt", tr("Efektler"), ayarlar.efekt, func(deger: float):
		Ses.ayarlar.efekt = deger
		Ses.uygula()
		Ses.cal("itme"))  # ne kadar yüksek olduğu duyulsun
	# Ses ile görünüm ayarlarının arasında ince bir çizgi: göz ekranı iki grup olarak tarar.
	var cizgi := ColorRect.new()
	cizgi.color = Tema.KONTUR.lightened(0.7)
	cizgi.custom_minimum_size.y = 1
	kutu.add_child(cizgi)
	# Dil: iki parçalı seçici. İki dil de görünür; seçili olan kırmızı, ötekine basınca o dile geçilir.
	var dil_sirasi := HBoxContainer.new()
	dil_sirasi.add_theme_constant_override("separation", 8)
	dil_sirasi.add_child(Simge.new("dil"))
	var dil_yazisi := Tema.yazi(tr("Dil"), Tema.KONTUR)
	dil_yazisi.custom_minimum_size.x = AD_ENI
	dil_yazisi.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	dil_sirasi.add_child(dil_yazisi)
	# Anahtarla aynı aileden bir hap: aynı kontur, yuvarlak uçlar; seçili yarısı anahtarın açık hâli gibi
	# domates kırmızısı. Hapı seçicinin kendisi çizer, düğmeler yalnızca yazı ve basılacak yer.
	var secici := HBoxContainer.new()
	secici.add_theme_constant_override("separation", 0)
	secici.custom_minimum_size = Vector2(KONTROL_ENI, SATIR_BOYU if Tema.dokunmatik() else 18.0)
	secici.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var dil: Button
	var bos := StyleBoxEmpty.new()
	var odak := StyleBoxFlat.new()  # klavyeyle gelinince: yarının çevresinde kırmızı, yuvarlak bir çerçeve
	odak.draw_center = false
	odak.border_color = Tema.KIRMIZI
	odak.set_border_width_all(2)
	odak.set_corner_radius_all(int(secici.custom_minimum_size.y / 2.0) + 2)
	odak.set_expand_margin_all(2)
	for kod: String in Ceviri.DILLER:
		var d := Tema.dugme(Ceviri.DILLER[kod], _dili_sec.bind(kod))
		d.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		d.add_theme_font_size_override("font_size", 9)
		for durum in ["normal", "hover", "pressed", "hover_pressed", "disabled"]:
			d.add_theme_stylebox_override(durum, bos)
		d.add_theme_stylebox_override("focus", odak)
		var secili: bool = kod == ayarlar.dil
		for renk in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color",
				"font_hover_pressed_color"]:
			d.add_theme_color_override(renk, Tema.UN_BEYAZI if secili else Tema.KONTUR)
		d.mouse_entered.connect(secici.queue_redraw)
		d.mouse_exited.connect(secici.queue_redraw)
		d.gui_input.connect(func(olay: InputEvent):  # fareyle ya da parmakla seçilince odak çerçevesi olmasın
			if olay is InputEventMouseButton and olay.pressed:
				_dil_fareyle = true)
		d.set_meta("secili", secili)
		if secili:
			dil = d
		secici.add_child(d)
	secici.draw.connect(_seciciyi_ciz.bind(secici))
	dil_sirasi.add_child(secici)
	kutu.add_child(dil_sirasi)
	# Web sürümünde tam ekranı tarayıcı yönetir.
	if not OS.has_feature("web") and not OS.has_feature("android"):  # Android uygulaması hep tam ekran
		_secenek(kutu, "ekran", tr("Tam ekran"), "", ayarlar.tam_ekran, func(acik: bool):
			Ses.ayarlar.tam_ekran = acik
			Ses.uygula())
	_secenek(kutu, "goz", tr("Sade zemin"), tr("Kırmızı malzemeler daha kolay seçilir."), ayarlar.sade_zemin,
			func(acik: bool): Ses.ayarlar.sade_zemin = acik)
	_secenek(kutu, "hareket", tr("Az hareket"), tr("Sarsıntı ve zıplama olmaz."), ayarlar.az_hareket,
			func(acik: bool): Ses.ayarlar.az_hareket = acik)

	kutu.add_child(Control.new())  # boşluk
	var alt := HBoxContainer.new()
	alt.alignment = BoxContainer.ALIGNMENT_CENTER
	var geri := Tema.dugme(tr("Geri"), _geri)
	geri.add_theme_font_size_override("font_size", 9)
	Tema.parmaga_gore(geri, 12, 32)
	alt.add_child(geri)
	kutu.add_child(alt)
	if _dil_secili:
		_dil_secili = false
		if not _dil_fareyle:
			dil.grab_focus()
		_dil_fareyle = false
	else:
		muzik.grab_focus()
	_ilk_odak = muzik


## Simgeli, açılıp kapanan bir ayar satırı: adı öteki satırlardaki adlarla aynı sütunda, anahtarı
## kaydırıcıların sağ ucunda; kutusu yok. Satırın tamamı (adı da) basılabilir. Açıklama adın altında küçük
## yazıyla hep görünür (telefonda fareyle üstüne gelinemez).
func _secenek(kutu: VBoxContainer, simge: String, ad: String, aciklama: String, acik: bool,
		degisince: Callable) -> void:
	var sira := HBoxContainer.new()
	sira.add_theme_constant_override("separation", 8)
	var boy := SATIR_BOYU if Tema.dokunmatik() else 18.0
	var s := Simge.new(simge)
	s.custom_minimum_size.y = boy  # simge adın hizasında dursun, açıklamanın değil
	s.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	sira.add_child(s)
	var sag := VBoxContainer.new()
	sag.add_theme_constant_override("separation", 0)  # odak çerçevesi açıklamanın üstünden geçmesin
	sag.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var dugme := CheckButton.new()
	dugme.text = ad
	dugme.button_pressed = acik
	dugme.custom_minimum_size.y = boy
	dugme.add_theme_font_size_override("font_size", Tema.YAZI_BOYU)
	var bos := StyleBoxEmpty.new()
	for durum in ["normal", "hover", "pressed", "hover_pressed", "disabled"]:
		dugme.add_theme_stylebox_override(durum, bos)
	for renk in ["font_color", "font_focus_color", "font_pressed_color"]:
		dugme.add_theme_color_override(renk, Tema.KONTUR)
	# Fareyle üstüne gelince satır kızarır. Telefonda değil: orada "üstünde" hâli dokunuştan sonra kalır, satır
	# seçili gibi görünürdü.
	for renk in ["font_hover_color", "font_hover_pressed_color"]:
		dugme.add_theme_color_override(renk, Tema.KONTUR if Tema.dokunmatik() else Tema.KIRMIZI)
	# Kırmızı odak çerçevesi yalnızca klavyeyle gezinene: fareyle ya da parmakla basınca odak bırakılır, çerçeve
	# hiç görünmez (web'deki :focus-visible gibi).
	# Odak basma bitince bırakılır: basarken bırakılırsa Godot basmayı iptal eder.
	dugme.gui_input.connect(func(olay: InputEvent):
		if olay is InputEventMouseButton and olay.pressed:
			dugme.set_meta("fareyle", true))
	dugme.pressed.connect(func():
		if dugme.get_meta("fareyle", false):
			dugme.set_meta("fareyle", false)
			dugme.release_focus())
	# Anahtar Godot'nun küçük resmi değil (büyütülünce bulanıklaşıyor): oyunun çizgileriyle, koyu konturlu
	# ve keskin çizilir. Resimlerin yerine aynı boyda boş bir resim konur ki yazı anahtara binmesin.
	var bos_resim := ImageTexture.create_from_image(Image.create(ANAHTAR.x, ANAHTAR.y, false, Image.FORMAT_RGBA8))
	for ad_ in ["checked", "unchecked", "checked_disabled", "unchecked_disabled"]:
		dugme.add_theme_icon_override(ad_, bos_resim)
	dugme.set_meta("konum", 1.0 if acik else 0.0)
	dugme.draw.connect(_anahtari_ciz.bind(dugme))
	dugme.toggled.connect(_anahtari_kaydir.bind(dugme))
	dugme.toggled.connect(degisince)
	sag.add_child(dugme)
	if aciklama != "":
		var a := Tema.yazi(aciklama, Tema.KONTUR.lightened(0.25), 8)
		a.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		sag.add_child(a)
	sira.add_child(sag)
	kutu.add_child(sira)


## Aç/kapa anahtarı: kalın koyu konturlu bir hap. Kapalıyken koyu ahşap kahvesi, topuz solda ve boş; açıkken
## domates kırmızısı (seçili dil ve kaydırıcının dolu kısmıyla aynı renk), topuz sağda ve içinde bir ✓: durum
## yalnızca renkle anlatılmaz. Topuz kısa bir kaymayla gider (Az hareket açıksa anında). Fareyle üstüne
## gelince içi biraz açılır (telefonda değil); kontur hep koyu kalır ki kırmızı anahtarda kaybolmasın.
func _anahtari_ciz(d: CheckButton) -> void:
	var a := Rect2(Vector2(d.size.x - ANAHTAR.x, (d.size.y - ANAHTAR.y) / 2.0), Vector2(ANAHTAR))
	var t: float = d.get_meta("konum", 1.0 if d.button_pressed else 0.0)  # 0 kapalı, 1 açık
	var kontur := Tema.KONTUR
	var ic := KAPALI_RENGI.lerp(Tema.KIRMIZI, t)
	if d.is_hovered() and not Tema.dokunmatik():
		ic = ic.lightened(0.15)
	_yuvarlak(d, a, ic, kontur, 2)
	var r := a.size.y / 2.0
	var topuz := Vector2(lerpf(a.position.x + r, a.end.x - r, t), a.get_center().y)
	_yuvarlak(d, Rect2(topuz - Vector2(r - 1.0, r - 1.0), Vector2(2.0 * r - 2.0, 2.0 * r - 2.0)), Tema.UN_BEYAZI, kontur, 2)
	if t > 0.5:
		_yumusak_cizgi(d, PackedVector2Array([topuz + Vector2(-2.5, 0), topuz + Vector2(-0.7, 2),
				topuz + Vector2(2.6, -2.2)]), Tema.KIRMIZI, 1.6)


## Anahtarın topuzunu yeni yerine kaydırır.
func _anahtari_kaydir(acik: bool, d: CheckButton) -> void:
	var hedef := 1.0 if acik else 0.0
	if Ses.ayarlar.az_hareket:
		d.set_meta("konum", hedef)
		d.queue_redraw()
		return
	var ilerlet := func(v: float) -> void:
		d.set_meta("konum", v)
		d.queue_redraw()
	var tw := d.create_tween()
	tw.tween_method(ilerlet, d.get_meta("konum", 1.0 - hedef), hedef, KAYMA_SURESI) \
			.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


## Dil seçici: anahtarla aynı konturda bir hap; seçili dilin yarısı domates kırmızısı, ötekinin üstüne fareyle
## gelince hafifçe koyulaşır; ortada ayırıcı çizgi.
func _seciciyi_ciz(s: HBoxContainer) -> void:
	var a := Rect2(Vector2.ZERO, s.size)
	var orta := a.size.x / 2.0
	_yuvarlak(s, a, KART, Tema.KONTUR, 2)
	var ic := a.grow(-2.0)
	for i in s.get_child_count():
		var d := s.get_child(i) as Button
		var secili: bool = d.get_meta("secili", false)
		var renk := Tema.KIRMIZI if secili else (Color("efe2cb") if d.is_hovered() and not Tema.dokunmatik() else KART)
		if i == 0:
			_yuvarlak(s, Rect2(ic.position, Vector2(orta - ic.position.x, ic.size.y)), renk, Color.TRANSPARENT, 0, true, false)
		else:
			_yuvarlak(s, Rect2(orta, ic.position.y, ic.end.x - orta, ic.size.y), renk, Color.TRANSPARENT, 0, false, true)
	s.draw_rect(Rect2(orta - 1, 0, 2, a.size.y), Tema.KONTUR)


## Yuvarlak uçlu kutu (hap ya da daire), isteğe bağlı konturlu. Kenarları tam bir ekran pikseli genişliğinde
## yumuşatılır: oyun 480×270'te çizilip büyütüldüğü için yumuşatmasız kenar basamak basamak, tuval biriminde
## yumuşatılan kenar da (3 kat büyütmede 3 piksel) bulanık görünürdü.
static func _yuvarlak(d: CanvasItem, a: Rect2, ic: Color, kenar := Color.TRANSPARENT, kalinlik := 0,
		sol := true, sag := true) -> void:
	var s := StyleBoxFlat.new()
	s.bg_color = ic
	var r := int(a.size.y / 2.0)
	s.corner_radius_top_left = r if sol else 0
	s.corner_radius_bottom_left = r if sol else 0
	s.corner_radius_top_right = r if sag else 0
	s.corner_radius_bottom_right = r if sag else 0
	s.corner_detail = 24
	s.anti_aliasing = true
	s.anti_aliasing_size = _piksel(d)
	if kalinlik > 0:
		s.border_color = kenar
		s.set_border_width_all(kalinlik)
	s.draw(d.get_canvas_item(), a)


## Kenarı bir ekran pikseli genişliğinde yumuşatılmış kırık çizgi (✓ gibi).
static func _yumusak_cizgi(d: CanvasItem, noktalar: PackedVector2Array, renk: Color, kalinlik: float) -> void:
	# Godot yumuşatmayı yerel birimle yapar: çizimi ekran pikseline ölçekleyip öyle çizeriz.
	var p := _piksel(d)
	var buyuk := PackedVector2Array()
	for n in noktalar:
		buyuk.append(n / p)
	d.draw_set_transform(Vector2.ZERO, 0.0, Vector2(p, p))
	d.draw_polyline(buyuk, renk, kalinlik / p, true)
	d.draw_set_transform(Vector2.ZERO)


## Bir ekran pikselinin bu düğümün çizim birimindeki boyu.
static func _piksel(d: CanvasItem) -> float:
	var olcek := (d.get_viewport().get_final_transform() * d.get_global_transform_with_canvas()).get_scale().x
	return 1.0 / maxf(olcek, 0.01)


func _dili_sec(kod: String) -> void:
	if kod == Ses.ayarlar.dil:
		return
	Ses.ayarlar.dil = kod
	Ses.uygula()
	_dil_secili = true
	Genel.ekrana_git(Genel.AYARLAR)


func _kaydirac(kutu: VBoxContainer, simge: String, ad: String, deger: float, degisince: Callable) -> HSlider:
	var sira := HBoxContainer.new()
	sira.add_theme_constant_override("separation", 8)
	sira.add_child(Simge.new(simge))
	var yazi := Tema.yazi(ad, Tema.KONTUR)
	yazi.custom_minimum_size.x = AD_ENI
	yazi.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	sira.add_child(yazi)
	var k := HSlider.new()
	k.min_value = 0.0
	k.max_value = 1.0
	k.step = 0.1
	k.value = deger
	k.custom_minimum_size = Vector2(KONTROL_ENI, SATIR_BOYU if Tema.dokunmatik() else 16.0)  # telefonda parmak boyunda
	k.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_kaydirac_gorunusu(k)
	k.value_changed.connect(degisince)
	k.value_changed.connect(func(_d): _arka.queue_redraw())
	sira.add_child(k)
	kutu.add_child(sira)
	return k


func _geri() -> void:
	Ses.ayarlar.kaydet()
	Genel.ekrana_git(Genel.ANA_MENU)


## Kediye dokunmak (ya da tıklamak) onu sever.
func _input(olay: InputEvent) -> void:
	var fare := olay as InputEventMouseButton
	if fare and fare.pressed and fare.button_index == MOUSE_BUTTON_LEFT and _kedi \
			and KEDI_YERI.has_point(get_local_mouse_position()):
		_sevme.sev()
		Ses.cal("miyav")
		_fare_kedide = true  # parmak kediye indi diye bir kez daha miyavlamasın


func _unhandled_input(olay: InputEvent) -> void:
	if olay.is_action_pressed("ui_cancel"):
		_geri()
		return
	# Fareyle basılınca odak bırakılmıştı: klavyeyle gezinmeye başlayınca odak yine ilk ayara gelir.
	if get_viewport().gui_get_focus_owner() == null:
		for eylem in ["ui_up", "ui_down", "ui_left", "ui_right", "ui_focus_next", "ui_focus_prev"]:
			if olay.is_action_pressed(eylem):
				_ilk_odak.grab_focus()
				get_viewport().set_input_as_handled()
				return


## Kaydırıcı: ahşap bir oluk, dolan kısmı domates kırmızısı, tutamağı bir pizza.
func _kaydirac_gorunusu(k: HSlider) -> void:
	var oluk := StyleBoxFlat.new()
	oluk.bg_color = Color("e6d3b3")
	oluk.border_color = Tema.KONTUR
	oluk.set_border_width_all(1)
	oluk.set_corner_radius_all(4)
	oluk.content_margin_top = 3
	oluk.content_margin_bottom = 3
	k.add_theme_stylebox_override("slider", oluk)
	for ad in ["grabber_area", "grabber_area_highlight"]:
		var dolu := StyleBoxFlat.new()
		dolu.bg_color = Tema.KIRMIZI if ad == "grabber_area" else Tema.KIRMIZI.lightened(0.15)
		dolu.set_corner_radius_all(4)
		dolu.content_margin_top = 3
		dolu.content_margin_bottom = 3
		k.add_theme_stylebox_override(ad, dolu)
	# Tutamak yeri boş bir doku kadar ayrılır; pizza kaydırıcının üstüne büyük çizimlerden keskin çizilir.
	var bos := ImageTexture.create_from_image(Image.create(PIZZA_BOYU, PIZZA_BOYU, false, Image.FORMAT_RGBA8))
	k.add_theme_icon_override("grabber", bos)
	k.add_theme_icon_override("grabber_highlight", bos)
	k.draw.connect(_pizzayi_ciz.bind(k))
	k.mouse_entered.connect(func(): k.set_meta("ustunde", true); k.queue_redraw())
	k.mouse_exited.connect(func(): k.set_meta("ustunde", false); k.queue_redraw())
	k.focus_entered.connect(k.queue_redraw)
	k.focus_exited.connect(k.queue_redraw)


## Kaydırıcının tutamağı: oyundaki pizzanın kendisi (hamur, sos, peynir, sucuk, fesleğen). Değer
## değiştikçe döner; üstüne gelince ya da seçiliyken biraz büyür.
func _pizzayi_ciz(k: HSlider) -> void:
	var oran := (k.value - k.min_value) / (k.max_value - k.min_value)
	var m := Vector2(PIZZA_BOYU / 2.0 + oran * (k.size.x - PIZZA_BOYU), k.size.y / 2)
	var boy := PIZZA_BOYU * (1.15 if k.get_meta("ustunde", false) or k.has_focus() else 1.0)
	k.draw_circle(m + Vector2(1, 1.5), boy / 2, Color(0.17, 0.11, 0.09, 0.3))  # gölge
	k.draw_set_transform(m, oran * TAU, Vector2.ONE * boy / 128.0)
	for katman in _pizza_katmanlari:
		k.draw_texture_rect(katman, Rect2(-64, -64, 128, 128), false)
	k.draw_set_transform(Vector2.ZERO)


func _process(delta: float) -> void:
	_zaman += delta
	_sevme.ilerlet(delta)
	# Fare ya da parmak rafın üstündeki kediye her gelişinde kedi miyavlar.
	var kedide := _kedi != null and KEDI_YERI.has_point(get_local_mouse_position())
	if kedide and not _fare_kedide:
		Ses.cal("miyav")
	_fare_kedide = kedide
	_arka.queue_redraw()


## Kartın üst ortasındaki kırmızı raptiye.
func _raptiye(kart: Control) -> void:
	var m := Vector2(kart.size.x / 2, 2)
	kart.draw_circle(m + Vector2(1, 2), 4.5, Color(0, 0, 0, 0.25))
	kart.draw_circle(m, 4.5, Tema.KIRMIZI)
	kart.draw_arc(m, 4.5, 0, TAU, 12, Tema.KONTUR, 1.0)
	kart.draw_circle(m + Vector2(-1.5, -1.5), 1.4, Color(1, 1, 1, 0.6))


func _arkayi_ciz() -> void:
	var a := _arka
	var ekran := a.size
	# Beyaz metro fayansı, aralarda derz; altta kırmızı bir şerit ve ahşap lambri
	a.draw_rect(Rect2(Vector2.ZERO, ekran), FAYANS)
	var satir := 0
	for y in range(0, int(RAF_Y) + 40, 12):
		# Ekranın kenarına (x = 0, y = 0) derz çizilmez: oraya düşen çizgi yarısı görünen, kesik kesik
		# bir şerit olarak kalıyordu (çift satırlardaki x = 0 dikey derzleri sol kenarda alt alta diziliyordu).
		if y > 0:
			a.draw_line(Vector2(0, y), Vector2(ekran.x, y), DERZ, 1.0)
		var kay := 12 if satir % 2 == 1 else 0
		for x in range(24 - kay, int(ekran.x), 24):
			a.draw_line(Vector2(x, y), Vector2(x, y + 12), DERZ, 1.0)
		satir += 1
	a.draw_rect(Rect2(0, 228, ekran.x, 6), Tema.KIRMIZI)
	a.draw_rect(Rect2(0, 234, ekran.x, ekran.y - 234), Color("c9a77c"))
	a.draw_line(Vector2(0, 234), Vector2(ekran.x, 234), Tema.KONTUR, 1.0)
	# İki raf
	for raf in [Rect2(10, RAF_Y, 112, 6), Rect2(358, RAF_Y, 112, 6)]:
		a.draw_rect(raf, RAF)
		a.draw_rect(raf, Tema.KONTUR, false, 1.0)
		for x in [raf.position.x + 14, raf.end.x - 14]:  # raf ayakları
			a.draw_colored_polygon(PackedVector2Array([Vector2(x - 3, raf.end.y), Vector2(x + 3, raf.end.y),
					Vector2(x, raf.end.y + 10)]), RAF.darkened(0.2))
	_radyo(Vector2(66, RAF_Y))
	if _kedi:
		# çizimin üst kenarındaki gölgesiz kısmı al: kedi rafa otursun
		var az: bool = Ses.ayarlar.az_hareket
		a.draw_texture_rect_region(_kedi, _sevme.alan(KEDI_YERI, az), Rect2(0, 10, 128, 118))
		_sevme.kalpleri_ciz(a, Vector2(KEDI_YERI.get_center().x, KEDI_YERI.position.y + 4), 9.0, az)


## Eski bir radyo; müzik açıksa hoparlöründen notalar yükselir (ses arttıkça daha çok).
func _radyo(taban: Vector2) -> void:
	var a := _arka
	var muzik: float = Ses.ayarlar.muzik
	var govde := Rect2(taban + Vector2(-30, -36), Vector2(60, 36))
	a.draw_line(govde.position + Vector2(44, 0), govde.position + Vector2(56, -20), Tema.KONTUR, 1.5)  # anten
	a.draw_circle(govde.position + Vector2(56, -20), 1.6, Tema.KONTUR)
	a.draw_rect(govde, Color("9b3b2a"))
	a.draw_rect(govde.grow(-3), Color("b5523c"), false, 1.0)
	a.draw_rect(govde, Tema.KONTUR, false, 1.5)
	var hoparlor := govde.position + Vector2(18, 18)
	var titre := 1.0 + sin(_zaman * 18.0) * 0.6 * muzik
	a.draw_circle(hoparlor, 11.0, Color("e6d3b3"))
	for r in [3.0, 6.0, 9.0]:
		a.draw_arc(hoparlor, r + titre * 0.3, 0, TAU, 16, Color("a8916c"), 1.0)
	a.draw_arc(hoparlor, 11.0, 0, TAU, 20, Tema.KONTUR, 1.2)
	var ayar := Rect2(govde.position + Vector2(33, 7), Vector2(22, 10))  # istasyon göstergesi
	a.draw_rect(ayar, Color("ffe9a8"))
	a.draw_rect(ayar, Tema.KONTUR, false, 1.0)
	a.draw_line(ayar.position + Vector2(4 + 14 * muzik, 1), ayar.position + Vector2(4 + 14 * muzik, 9), Tema.KIRMIZI, 1.2)
	for i in 2:  # düğmeler
		var d := govde.position + Vector2(38 + i * 12, 27)
		a.draw_circle(d, 3.5, Color("e8c45a"))
		a.draw_arc(d, 3.5, 0, TAU, 10, Tema.KONTUR, 1.0)
	if muzik <= 0.0:
		return
	var sayi := 2 + int(muzik * 3.0)
	for i in sayi:
		var t := fposmod(_zaman * 0.45 + i / float(sayi), 1.0)
		var yer := hoparlor + Vector2(sin(t * 6.0 + i) * 10.0 + (i % 2) * 8.0 - 4.0, -14.0 - t * 52.0)
		var renk := Tema.KIRMIZI if i % 2 == 0 else Tema.FESLEGEN_YESILI
		renk.a = (1.0 - t) * clampf(muzik * 1.5, 0.3, 1.0)
		var sallan := sin(_zaman * 3.0 + i) * 0.25
		_nota_ciz(a, yer, i % 2 == 1, renk, sallan)


## Elle çizilmiş nota (yazı tipinde ♪ yok; olmayınca yerinde "26 6A" gibi bir kutu çıkar). yer: notanın
## yuvarlak başının ortası. cift: iki notalı, bağlı (♫); değilse tek, bayraklı (♪).
static func _nota_ciz(a: CanvasItem, yer: Vector2, cift: bool, renk: Color, aci: float) -> void:
	a.draw_set_transform(yer, aci)
	var bas := func(m: Vector2) -> void:
		a.draw_set_transform(yer + m.rotated(aci), aci - 0.35, Vector2(1.0, 0.75))
		a.draw_circle(Vector2.ZERO, 2.6, renk)
		a.draw_set_transform(yer, aci)
	bas.call(Vector2.ZERO)
	a.draw_line(Vector2(2.2, -0.6), Vector2(2.2, -10.0), renk, 1.3)  # sap
	if cift:
		bas.call(Vector2(7.0, -2.0))
		a.draw_line(Vector2(9.2, -2.6), Vector2(9.2, -12.0), renk, 1.3)
		a.draw_colored_polygon(PackedVector2Array([Vector2(2.2, -10.0), Vector2(9.2, -12.0), Vector2(9.2, -9.8),
				Vector2(2.2, -7.8)]), renk)  # bağ
	else:
		a.draw_polyline(PackedVector2Array([Vector2(2.2, -10.0), Vector2(5.6, -7.2), Vector2(5.0, -3.6)]), renk, 1.4)  # bayrak
	a.draw_set_transform(Vector2.ZERO)


## Satırların başındaki küçük simgeler: müzik notası, hoparlör, dünya, ekran.
class Simge extends Control:
	const Tema := preload("res://betikler/tema.gd")
	var tur: String

	func _init(t: String) -> void:
		tur = t
		custom_minimum_size = Vector2(16, 16)
		size_flags_vertical = Control.SIZE_SHRINK_CENTER
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var m := size / 2
		var k := Tema.KONTUR
		match tur:
			"muzik":
				draw_line(m + Vector2(-2, 5), m + Vector2(-2, -6), k, 1.5)
				draw_line(m + Vector2(-2, -6), m + Vector2(5, -4), k, 2.0)
				draw_line(m + Vector2(5, -4), m + Vector2(5, 3), k, 1.5)
				draw_circle(m + Vector2(-4, 5), 2.5, Tema.KIRMIZI)
				draw_circle(m + Vector2(3, 3), 2.5, Tema.KIRMIZI)
			"efekt":
				draw_colored_polygon(PackedVector2Array([m + Vector2(-7, -2), m + Vector2(-4, -2), m + Vector2(0, -6),
						m + Vector2(0, 6), m + Vector2(-4, 2), m + Vector2(-7, 2)]), Tema.KIRMIZI)
				draw_arc(m + Vector2(0, 0), 4.0, -0.8, 0.8, 6, k, 1.2)
				draw_arc(m + Vector2(0, 0), 7.0, -0.8, 0.8, 8, k, 1.2)
			"dil":
				draw_circle(m, 6.5, Color("6bb8e8"))
				draw_arc(m, 6.5, 0, TAU, 16, k, 1.2)
				draw_line(m + Vector2(-6.5, 0), m + Vector2(6.5, 0), k, 1.0)
				draw_arc(m, 6.5, PI * 0.5, PI * 1.5, 10, k, 0.8)
				draw_line(m + Vector2(0, -6.5), m + Vector2(0, 6.5), k, 1.0)
				draw_arc(m + Vector2(-3, 0), 6.0, -0.9, 0.9, 8, k, 0.8)
			"ekran":
				draw_rect(Rect2(m + Vector2(-7, -5), Vector2(14, 10)), Color("ffe9a8"))
				draw_rect(Rect2(m + Vector2(-7, -5), Vector2(14, 10)), k, false, 1.2)
				for kose in [Vector2(-5, -3), Vector2(5, -3), Vector2(5, 3), Vector2(-5, 3)]:
					var ic := Vector2(-signf(kose.x), -signf(kose.y)) * 2.5
					draw_line(m + kose, m + kose + Vector2(ic.x, 0), Tema.KIRMIZI, 1.2)
					draw_line(m + kose, m + kose + Vector2(0, ic.y), Tema.KIRMIZI, 1.2)
			"goz":  # sade zemin: iki açık kare
				for i in 4:
					var kare := Rect2(m + Vector2(-7 + (i % 2) * 7, -7 + (i / 2) * 7), Vector2(7, 7))
					draw_rect(kare, Color("efe3cc") if (i % 3 == 0) else Color("dcc9a6"))
				draw_rect(Rect2(m - Vector2(7, 7), Vector2(14, 14)), k, false, 1.2)
				draw_circle(m + Vector2(3.5, 3.5), 2.2, Tema.KIRMIZI)
			"hareket":  # az hareket: duran bir yay
				draw_arc(m, 6.0, PI * 0.15, PI * 1.85, 14, k, 1.4)
				draw_line(m + Vector2(-2, -3), m + Vector2(-2, 3), Tema.KIRMIZI, 1.6)
				draw_line(m + Vector2(2, -3), m + Vector2(2, 3), Tema.KIRMIZI, 1.6)
