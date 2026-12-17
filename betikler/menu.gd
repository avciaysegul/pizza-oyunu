extends Control
## Ana menü: akşam saatinde pizzacının dükkân önü. Tabelada oyunun adı, vitrinde aşçı ve fırın.
## Vitrindeki aşçı bir konuşma balonuyla oyuncuyu karşılar. Menü her açıldığında kapı kısa bir
## beklemeden sonra kendiliğinden içeri doğru açılır ve açık kalır; ardında Oyuna başla, altında
## Siparişler (köşesinde bekleyen müşteri sayısı), Ayarlar ve Çıkış belirir. Beklemeyi istemeyen oyuncu için fare kapının üstüne gelince, bir yere
## tıklanınca ya da bir tuşa basılınca kapı hemen açılır. Düğmeler hiçbir zaman yalnızca fareyle
## bulunabilen bir hareketin arkasında kalmaz: dokunmatik ekranda ve klavyede de kapı kendiliğinden açılır.
## Dükkândan alınan süsler (betikler/dukkan.gd) dükkânın önünde görünür: ışıklı tabela, İtalyan
## tentesi, fener dizisi, kapının iki yanında saksılar, paspas, kaldırım panosu, teslimat bisikleti,
## çiçeklik, neon dilim, kaldırım masası, Vespa, sokak lambası,
## kedinin tasması, sepeti, mama kabı, yumağı; aşçının fuları, bıyığı, önlüğü ve altın şapkası. Depoya kaldırılan süsler görünmez.

const Tema := preload("res://betikler/tema.gd")
const Alev := preload("res://betikler/alev.gd")
const Siparisler := preload("res://betikler/siparisler.gd")
const Dukkan := preload("res://betikler/dukkan.gd")
const UrunResmi := preload("res://betikler/urun_resmi.gd")
const Bolumler := preload("res://betikler/bolumler.gd")
const Duzenleyici := preload("res://betikler/duzenleyici.gd")
const Sevme := preload("res://betikler/sevme.gd")

const KAPI_BEKLEME := 1.0  # saniye: ekran açıldıktan sonra kapı açılmadan önce (kapalı kapı görünsün)
const KAPI_SURESI := 0.9
const BALON_BEKLEME := 0.25  # saniye: aşçının konuşma balonu belirmeden önce
const GULME_SURESI := 1.5  # saniye: aşçı bu sürede üç kez "ha" diye zıplar
const ASCI_YERI := Rect2(74, 148, 60, 60)  # vitrindeki aşçı çizimi
const TEN := Color("f6c7a1")  # aşçının yüzü (çizimdeki renk)

## Aşçının karşılama sözleri; menü her açıldığında biri seçilir.
const SELAMLAR := [
	"Bugün nasıl bir pizza yapalım?",
	"Fırın hazır, hamur hazır. Ya sen?",
	"Bugün hangi pizzayı pişiriyoruz?",
	"Taş fırın kızdı, haydi başlayalım!",
]

## Dükkânın tabelası, seçili dilde. Lilita One'da ş yok: tabelada s yazılıp çengeli elle çizilir.
const DUKKAN_ADI := "Taş Fırın Pizzacısı"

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
const KAPI_BOSLUGU := 23.0  # düğmeler kapının iki yanından bu kadar içeride: açık kanatlarla aralarında boşluk kalır
const KAPI_BOSLUGU_PARMAK := 17.0  # telefonda: açık kanatlar ~14.5 piksel; düğmeler geniş ama kanatlara binmez
const KAPI_ICI_BOYU := 126.0  # kapının üstünden içerideki tahta zemine kadar
const PARMAK_DUGME_BOYU := 30.0
const ZEMIN_Y := 238.0

var _kapi := 0.0:  # 0 kapalı, 1 açık
	set(deger):
		_kapi = deger
		if _on:
			_on.queue_redraw()
var _balon := 0.0  # aşçının konuşma balonu: 0 görünmez, 1 tam
var _fare_kedide := false
var _sevme := Sevme.new()  # kediye dokununca (ya da tıklayınca) kedi yaylanır, kalpler çıkar
var _selam := ""  # _ready'de, dil ayarı uygulandıktan sonra seçilir
var _dugmeler: VBoxContainer  # kapının ardında: Oyuna başla, Ayarlar, Çıkış
var _kapi_alani: Control  # kapalı kapının üstünde görünmez alan: fare üstüne gelince kapıyı açar
var _cizimler := {}
var _tween: Tween
var _zaman := 0.0  # vitrindeki fırın ateşi için
var _gulme := -1.0  # aşçı gülmeye başlayalı geçen süre; gülmüyorsa eksi
var _fare_ascida := false
## Menü dört katmanda çizilir; sabit parçalar her karede yeniden çizilmesin diye (web'de menü
## takılıyordu). Sıra alttan üste: _draw (sabit arka plan, bir kez), _ates (fırının ateşi, her kare),
## _on (vitrinin önü, kapı, kaldırım, süsler: yalnızca aşçı güler, balon belirir ya da kapı açılırken),
## _canli (ampuller, saat, bayrak, kelebek gibi sürekli kıpırdayan küçük şeyler, her kare).
var _t: CanvasItem = self  # o an çizilen katman; bütün draw_ çağrıları buna gider
var _ates: Control
var _on: Control
var _canli: Control
var _on_suresi := 0.0  # _on katmanı bu kadar saniye daha her karede yeniden çizilir


func _ready() -> void:
	if Genel.gelen_kod != "":
		var gelen := Duzenleyici.koddan(Genel.gelen_kod)
		Genel.gelen_kod = ""
		if not gelen.is_empty():
			Genel.ozel_oyna.call_deferred(Duzenleyici.ozel_bolum(gelen["harita"], gelen["rekor"],
					tr("Arkadaşının pizzası")), false)
			return
	_selam = tr(SELAMLAR.pick_random())
	theme = Tema.olustur()
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_ates = _katman(_ates_ciz)
	_on = _katman(_on_ciz)
	_canli = _katman(_canli_ciz)
	_on_suresi = BALON_BEKLEME + 0.6
	for ad in ["asci", "kedi"]:
		var yol := "res://varliklar/cizimler/%s.png" % ad
		if ResourceLoader.exists(yol):
			_cizimler[ad] = load(yol)

	# Kapının ardı. Açık kapının iki kanadı iki yanda dar birer şerit olarak kalır; düğmeler aralarında,
	# içerinin ortasında, hepsi aynı enle.
	_dugmeler = VBoxContainer.new()
	_dugmeler.add_theme_constant_override("separation", 5)
	_dugmeler.position = KAPI_YERI.position + Vector2(KAPI_BOSLUGU, 30)
	_dugmeler.size = Vector2(KAPI_YERI.size.x - KAPI_BOSLUGU * 2, 0)
	_dugmeler.modulate.a = 0.0
	_dugmeler.visible = false
	add_child(_dugmeler)
	var basla := Tema.dugme(tr("Oyuna başla"), func(): Genel.ekrana_git(Genel.BOLUM_SECME))
	Tema.birincil_yap(basla)
	basla.add_theme_font_size_override("font_size", 9)
	for durum in ["normal", "hover", "pressed"]:  # dar kapıya sığsın diye yan boşluklar az
		var kutu := basla.get_theme_stylebox(durum) as StyleBoxFlat
		kutu.content_margin_left = 4
		kutu.content_margin_right = 4
	basla.custom_minimum_size.y = 21
	_dugmeler.add_child(basla)
	_dugmeler.add_child(_siparisler_dugmesi())
	_dugmeler.add_child(Tema.dugme(tr("Ayarlar"), func(): Genel.ekrana_git(Genel.AYARLAR)))
	# Web sürümünde oyunu kapatmak tarayıcı sekmesinin, telefonda telefonun işi.
	if not OS.has_feature("web") and not OS.has_feature("mobile"):
		_dugmeler.add_child(Tema.dugme(tr("Çıkış"), func(): get_tree().quit()))
	# Dört düğme kapıya sığsın: ikincil düğmelerin üst ve alt boşlukları az. Web'de (telefonda) Çıkış
	# yok; kalan üç düğme parmakla rahat basılsın diye birincil düğme kadar yüksek.
	var ikincil_boy := 18 if _dugmeler.get_child_count() > 3 else 23
	# Telefonda (üç düğme) hepsi parmak boyunda (30) ve aynı yazı boyunda. Düğmeler açık kanatların
	# arasına sığsın diye kanatlara daha yakın; üçü birlikte kapının içinde dikey olarak ortada durur.
	var telefon := _ucu_parmakla()
	if telefon:
		ikincil_boy = PARMAK_DUGME_BOYU
		basla.custom_minimum_size.y = PARMAK_DUGME_BOYU
		basla.add_theme_font_size_override("font_size", 10)
		_dugmeler.add_theme_constant_override("separation", 6)
		_dugmeler.position.x = KAPI_YERI.position.x + KAPI_BOSLUGU_PARMAK
		_dugmeler.size.x = KAPI_YERI.size.x - KAPI_BOSLUGU_PARMAK * 2
		var toplam := PARMAK_DUGME_BOYU * 3 + 6 * 2
		_dugmeler.position.y = KAPI_YERI.position.y + (KAPI_ICI_BOYU - toplam) / 2
	for d: Button in _dugmeler.get_children().slice(1):
		d.add_theme_font_size_override("font_size", 10 if telefon else 9)
		d.custom_minimum_size.y = ikincil_boy
		for durum in ["normal", "hover", "pressed", "focus"]:
			var kutu := d.get_theme_stylebox(durum).duplicate() as StyleBoxFlat
			if kutu:
				kutu.content_margin_top = 2
				kutu.content_margin_bottom = 2
				d.add_theme_stylebox_override(durum, kutu)

	# Fare kapalı kapının üstüne gelince kapı beklemeden açılır.
	_kapi_alani = Control.new()
	_kapi_alani.position = KAPI_YERI.position
	_kapi_alani.size = KAPI_YERI.size
	_kapi_alani.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_kapi_alani.mouse_entered.connect(_kapiyi_ac)
	add_child(_kapi_alani)

	# Aşçının konuşma balonu biraz bekleyip belirir.
	var balon := create_tween()
	balon.tween_interval(BALON_BEKLEME)
	balon.tween_callback(_gul)  # aşçı selam verirken güler
	balon.tween_property(self, "_balon", 1.0, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	# Kapı kendiliğinden de açılır.
	_tween = create_tween()
	_tween.tween_interval(KAPI_BEKLEME)
	_tween.tween_callback(_kapiyi_ac)


## Kapıyı açar ve ardındaki düğmeleri gösterir. Kapı açıkken ya da açılırken bir şey yapmaz.
func _kapiyi_ac() -> void:
	if _kapi_alani.mouse_filter == Control.MOUSE_FILTER_IGNORE:
		return
	_kapi_alani.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_kapi_alani.mouse_default_cursor_shape = Control.CURSOR_ARROW
	if _tween:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(self, "_kapi", 1.0, KAPI_SURESI).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_tween.tween_callback(_dugmeleri_goster)


## Peynir sarısı Siparişler düğmesi; sağ kenarına oturan kırmızı bir yuvarlakta bugün bekleyen müşteri sayısı.
## Kapıda üç düğme var (Çıkış yok) ve parmakla basılıyor: telefonda ya da tablette.
func _ucu_parmakla() -> bool:
	return Tema.dokunmatik() and (OS.has_feature("web") or OS.has_feature("mobile"))


func _siparisler_dugmesi() -> Button:
	var ilerleme = Genel.ilerleme
	if Siparisler.tahtayi_doldur(ilerleme, RandomNumberGenerator.new()):
		ilerleme.kaydet()
	var d := Tema.dugme(tr("Siparişler"), func(): Genel.tahtaya_git(Genel.ANA_MENU))
	var sari := Tema.PEYNIR_SARISI
	for durum in ["normal", "hover", "pressed", "focus"]:
		var kutu := StyleBoxFlat.new()
		kutu.bg_color = sari.lightened(0.15) if durum == "hover" else (sari.darkened(0.1) if durum == "pressed" else sari)
		kutu.border_color = KONTUR
		kutu.set_border_width_all(2)
		kutu.content_margin_left = 4
		kutu.content_margin_right = 4
		kutu.content_margin_top = 2
		kutu.content_margin_bottom = 2
		d.add_theme_stylebox_override(durum, kutu)
	for ad in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
		d.add_theme_color_override(ad, KONTUR)
	var sayi: int = Siparisler.bekleyen(ilerleme)
	# Telefonda düğmeler kanatlara yakın: rozet düğmenin dışına taşmasın, içinde yazının sağında dursun.
	var iceride := _ucu_parmakla()
	if sayi > 0 and iceride:
		for durum in ["normal", "hover", "pressed", "focus"]:
			(d.get_theme_stylebox(durum) as StyleBoxFlat).content_margin_right = 16
	if sayi > 0:
		var rozet := Control.new()
		rozet.mouse_filter = Control.MOUSE_FILTER_IGNORE
		rozet.set_anchors_preset(Control.PRESET_FULL_RECT)
		rozet.draw.connect(func():
			var m := Vector2(rozet.size.x - (9 if iceride else 1), rozet.size.y / 2)
			rozet.draw_circle(m, 6.5, KONTUR)
			rozet.draw_circle(m, 5.3, KIRMIZI)
			rozet.draw_string(Tema.baslik_yazisi(), m + Vector2(-6, 3.2), str(sayi), HORIZONTAL_ALIGNMENT_CENTER,
					12, 9, KREM))
		d.add_child(rozet)
		d.tooltip_text = tr("Bugün %d müşteri bekliyor") % sayi
	return d


func _dugmeleri_goster() -> void:
	_dugmeler.visible = true
	create_tween().tween_property(_dugmeler, "modulate:a", 1.0, 0.25)
	(_dugmeler.get_child(0) as Button).grab_focus()


## Kediye dokunmak (ya da tıklamak) onu sever. Olay işlenmiş sayılmaz: kapı yine açılır.
func _input(olay: InputEvent) -> void:
	var fare := olay as InputEventMouseButton
	if fare and fare.pressed and fare.button_index == MOUSE_BUTTON_LEFT and _cizimler.has("kedi") \
			and _kedi_yeri().grow(4).has_point(get_local_mouse_position()):
		_sevme.sev()
		Ses.cal("miyav")
		_fare_kedide = true  # parmak kediye indi diye bir kez daha miyavlamasın
		_on_suresi = maxf(_on_suresi, Sevme.SURE + 0.1)  # kedi _on katmanında: sevilirken her kare çizilsin


## Kapı açılırken basılan tuş ya da tıklama kapıyı hemen açar.
func _unhandled_input(olay: InputEvent) -> void:
	if _dugmeler.visible:
		return
	if (olay is InputEventKey and olay.pressed) or (olay is InputEventMouseButton and olay.pressed) \
			or (olay is InputEventScreenTouch and olay.pressed):
		_kapiyi_ac()
		get_viewport().set_input_as_handled()


## Fırının ateşi sürekli yanar; her karede yeniden çizilir.
## Aşçının gülmesi de burada ilerler; fare aşçının üstüne gelince yeniden güler.
func _process(delta: float) -> void:
	_zaman += delta
	_sevme.ilerlet(delta)
	if _gulme >= 0.0:
		_gulme += delta
		if _gulme > GULME_SURESI:
			_gulme = -1.0
	var ustunde := ASCI_YERI.has_point(get_local_mouse_position())
	if ustunde and not _fare_ascida:
		_gul()
	_fare_ascida = ustunde
	# Fare ya da parmak kediye her gelişinde kedi miyavlar (kaydettiğimiz kedi sesi).
	var kedide := _cizimler.has("kedi") and _kedi_yeri().grow(2).has_point(get_local_mouse_position())
	if kedide and not _fare_kedide:
		Ses.cal("miyav")
	_fare_kedide = kedide
	_ates.queue_redraw()
	_canli.queue_redraw()
	if _on_suresi > 0.0 or _gulme >= 0.0:
		_on_suresi -= delta
		_on.queue_redraw()


## Kedinin menüdeki yeri: saksı varsa onun yanına kayar.
func _kedi_yeri() -> Rect2:
	return Rect2(446 if Dukkan.yerinde_mi(Genel.ilerleme, "saksi") else 430, ZEMIN_Y - 22, 30, 30)


func _gul() -> void:
	if _gulme < 0.0:
		_gulme = 0.0
	_on_suresi = GULME_SURESI + 0.1  # güldükten sonra bir kez daha çizilip normal yüzüne döner


## Menünün üstünde, fareyi geçiren, tam ekran bir çizim katmanı.
func _katman(ciz: Callable) -> Control:
	var k := Control.new()
	k.set_anchors_preset(Control.PRESET_FULL_RECT)
	k.mouse_filter = Control.MOUSE_FILTER_IGNORE
	k.draw.connect(func():
		_t = k
		ciz.call()
		_t = self)
	add_child(k)
	move_child(k, _katman_sayisi)
	_katman_sayisi += 1
	return k


var _katman_sayisi := 0  # katmanlar düğmelerin altında kalsın diye en başa sırayla konur


# --- Çizim ---

func _draw() -> void:
	_t = self
	_t.draw_rect(Rect2(Vector2.ZERO, size), GOK)
	# Cephe
	_t.draw_rect(Rect2(36, 30, 408, ZEMIN_Y - 30), CEPHE)
	_t.draw_rect(Rect2(36, ZEMIN_Y - 20, 408, 20), CEPHE_ALT)
	_t.draw_line(Vector2(36, ZEMIN_Y - 20), Vector2(444, ZEMIN_Y - 20), CEPHE_ALT.darkened(0.2), 1.0)
	_tabela()
	_tente()
	_vitrin_arkasi()


## Fırının içi ve ateşi: her karede.
func _ates_ciz() -> void:
	var firin := Vector2(VITRIN.position.x + 150, VITRIN.end.y - 4)
	# Fırının içi ateşin ışığıyla hafifçe aydınlanıp kararır.
	var isik := 0.5 + 0.3 * sin(_zaman * 3.1) + 0.2 * sin(_zaman * 7.7)
	_yarim_daire(firin, 30, Color("2b120a").lerp(Color("5a240e"), isik * 0.6))
	Alev.ciz(_t, firin, 46, 27, _zaman)


## Ateşin önündeki her şey: vitrinin önü, kapı, kaldırım ve üstündeki süsler.
func _on_ciz() -> void:
	var ilerleme = Genel.ilerleme
	_vitrin_onu()
	if Dukkan.yerinde_mi(ilerleme, "cicek"):
		_ciceklik()
	_kapi_ciz()
	_kaldirim()
	if Dukkan.yerinde_mi(ilerleme, "paspas"):
		var paspas := Rect2(KAPI_YERI.position.x + 14, ZEMIN_Y + 1, KAPI_YERI.size.x - 28, 7)
		_t.draw_rect(paspas, KIRMIZI.darkened(0.1))
		_t.draw_rect(paspas.grow(-1.5), KIRMIZI.lightened(0.15), false, 1.0)
		_t.draw_rect(paspas, KONTUR, false, 1.0)
	if Dukkan.yerinde_mi(ilerleme, "bisiklet"):
		_bisiklet(Vector2(30, ZEMIN_Y + 26))
	if Dukkan.yerinde_mi(ilerleme, "masa"):
		_masa(Vector2(120, ZEMIN_Y + 28))
	if Dukkan.yerinde_mi(ilerleme, "vespa"):
		_vespa(Vector2(180, ZEMIN_Y + 27))
	if Dukkan.yerinde_mi(ilerleme, "pano"):
		_pano(Vector2(236, ZEMIN_Y + 30))
	if Dukkan.yerinde_mi(ilerleme, "saksi"):
		_saksi(Vector2(296, ZEMIN_Y))
		_saksi(Vector2(436, ZEMIN_Y))
	if _cizimler.has("kedi"):
		var kedi := _kedi_yeri()
		var govde := _sevme.alan(kedi, Ses.ayarlar.az_hareket)  # sevilirken yaylanır; süsleri de onunla
		var sepet := Dukkan.yerinde_mi(ilerleme, "yatak")
		if sepet:
			_kedi_sepeti(Vector2(kedi.get_center().x, ZEMIN_Y + 5), true)
		if Dukkan.yerinde_mi(ilerleme, "balik"):
			_oyuncak_balik(Vector2(kedi.position.x - 15, ZEMIN_Y + 24))
		if Dukkan.yerinde_mi(ilerleme, "mama"):
			_mama_kabi(Vector2(kedi.position.x - 2, ZEMIN_Y + 21))
		if Dukkan.yerinde_mi(ilerleme, "yumak"):
			_yumak(Vector2(kedi.end.x - 4, ZEMIN_Y + 23))
		_t.draw_texture_rect(_cizimler["kedi"], govde, false)
		if sepet:
			_kedi_sepeti(Vector2(kedi.get_center().x, ZEMIN_Y + 5), false)
		if Dukkan.yerinde_mi(ilerleme, "fiyonk"):
			_t.draw_set_transform(govde.position, 0.0, govde.size / 128.0)
			_fiyonk(Vector2(100, 22))
			_t.draw_set_transform(Vector2.ZERO)
		if Dukkan.yerinde_mi(ilerleme, "tasma"):
			_t.draw_set_transform(govde.position, 0.0, govde.size / 128.0)  # kedi çiziminin birimleriyle
			_t.draw_arc(Vector2(64, 30), 52.0, PI * 0.36, PI * 0.64, 14, KONTUR, 9.0)
			_t.draw_arc(Vector2(64, 30), 52.0, PI * 0.36, PI * 0.64, 14, KIRMIZI, 6.0)
			_t.draw_circle(Vector2(64, 90), 7.0, KONTUR)
			_t.draw_circle(Vector2(64, 90), 5.5, ALTIN)
			_t.draw_line(Vector2(59, 91), Vector2(69, 91), KONTUR, 1.5)
			_t.draw_set_transform(Vector2.ZERO)
		_sevme.kalpleri_ciz(_t, Vector2(kedi.get_center().x, kedi.position.y + 2), 8.0, Ses.ayarlar.az_hareket)


## Sürekli kıpırdayan küçük şeyler, en üstte: her karede.
func _canli_ciz() -> void:
	var ilerleme = Genel.ilerleme
	if ilerleme.alindi_mi("tabela"):
		_tabela_ampulleri()
	if Dukkan.yerinde_mi(ilerleme, "saat"):
		_duvar_saati(Vector2(424, 39))
	if Dukkan.yerinde_mi(ilerleme, "guvercin"):
		_guvercin(Vector2(370, 48), 1.0, 0.0)
		_guvercin(Vector2(390, 48), -1.0, 1.7)
	if Dukkan.yerinde_mi(ilerleme, "neon"):
		_neon_dilim(Vector2(79, 37))
	if Dukkan.yerinde_mi(ilerleme, "can"):
		_kapi_cani(Vector2(KAPI_YERI.get_center().x, KAPI_YERI.position.y))
	if Dukkan.yerinde_mi(ilerleme, "bayrak"):
		_bayrak(Vector2(441, 124))
	if Dukkan.yerinde_mi(ilerleme, "fener"):
		_fener_dizisi()
	if Dukkan.yerinde_mi(ilerleme, "lamba"):
		_sokak_lambasi(Vector2(14, ZEMIN_Y + 24))
	if _cizimler.has("kedi") and Dukkan.yerinde_mi(ilerleme, "kelebek"):
		var kedi := _kedi_yeri()
		_kelebek(kedi.get_center() + Vector2(sin(_zaman * 1.1) * 16.0, -24.0 + sin(_zaman * 2.3) * 5.0))


## Tentenin altında sarkan renkli ampuller; yavaşça sırayla parlar.
func _fener_dizisi() -> void:
	var renkler := [Color("ff6b6b"), Color("ffd23f"), Color("6bd4ff"), Color("8be07a")]
	var onceki := Vector2.ZERO
	for i in 41:
		var x := 40.0 + i * 10.0
		var y := 86.0 + sin(fposmod(x - 40.0, 100.0) / 100.0 * PI) * 7.0  # dört sarkma
		var nokta := Vector2(x, y)
		if i > 0:
			_t.draw_line(onceki, nokta, KONTUR, 1.0)
		onceki = nokta
		if i % 2 == 1:
			var renk: Color = renkler[(i / 2) % renkler.size()]
			var parlak := 0.6 + 0.4 * sin(_zaman * 2.0 + i * 0.7)
			_t.draw_circle(nokta + Vector2(0, 3), 4.0, Color(renk, 0.25 * parlak))
			_t.draw_circle(nokta + Vector2(0, 3), 2.2, renk.lerp(Color.WHITE, 0.3 * parlak))


## Kaldırımda sepetli teslimat bisikleti; taban: arka tekerleğin altı.
func _bisiklet(taban: Vector2) -> void:
	var arka := taban + Vector2(0, -8)
	var on := arka + Vector2(30, 0)
	for teker in [arka, on]:
		_t.draw_arc(teker, 8.0, 0, TAU, 20, KONTUR, 2.5)
		_t.draw_arc(teker, 6.5, 0, TAU, 20, Color("5a5f68"), 1.0)
	var sele := arka + Vector2(8, -13)
	var gidon := on + Vector2(-4, -17)
	for cizgi in [[arka, sele + Vector2(2, 2)], [arka, arka + Vector2(13, 0)], [arka + Vector2(13, 0), sele + Vector2(2, 2)],
			[arka + Vector2(13, 0), gidon + Vector2(1, 4)], [sele + Vector2(2, 2), gidon + Vector2(1, 4)], [on, gidon]]:
		_t.draw_line(cizgi[0], cizgi[1], KONTUR, 3.5)
		_t.draw_line(cizgi[0], cizgi[1], KIRMIZI, 2.0)
	_t.draw_line(sele + Vector2(-3, 0), sele + Vector2(5, 0), KONTUR, 2.5)
	_t.draw_line(gidon, gidon + Vector2(-5, -1), KONTUR, 2.0)
	var sepet := Rect2(on + Vector2(-3, -22), Vector2(12, 8))  # gidonun önünde, içinde pizza kutusu
	_t.draw_rect(sepet, Color("c99a5a"))
	_t.draw_rect(sepet, KONTUR, false, 1.0)
	_t.draw_rect(Rect2(sepet.position + Vector2(1, -3), Vector2(10, 3)), KREM)
	_t.draw_rect(Rect2(sepet.position + Vector2(1, -3), Vector2(10, 3)), KONTUR, false, 1.0)


## Kapının önündeki kara tahta pano: günün pizzası (açılmış bölümlerden, güne göre değişir).
func _pano(taban: Vector2) -> void:
	_t.draw_line(taban + Vector2(-22, 0), taban + Vector2(-16, -34), AHSAP, 2.5)
	_t.draw_line(taban + Vector2(22, 0), taban + Vector2(16, -34), AHSAP, 2.5)
	var tahta := PackedVector2Array([taban + Vector2(-20, -6), taban + Vector2(-15, -33), taban + Vector2(15, -33),
			taban + Vector2(20, -6)])
	_t.draw_colored_polygon(tahta, Color("2f3b33"))
	_t.draw_polyline(tahta + PackedVector2Array([tahta[0]]), AHSAP, 1.5)
	# Bölüm kitabındaki Günün Pizzası'nın (betikler/gunluk.gd) bugünkü pizzası.
	var satirlar := [[Tema.metin_yazisi(), tr("Günün pizzası"), 6, -24, Color("f6d86b")],
			[Tema.baslik_yazisi(), tr(Bolumler.Gunluk.bolum()["ad"]), 7, -14, Color("eef0e8")]]
	for satir in satirlar:  # tahtaya sığmazsa küçülür
		var boy: int = satir[2]
		while boy > 3 and satir[0].get_string_size(satir[1], HORIZONTAL_ALIGNMENT_LEFT, -1, boy).x > 30:
			boy -= 1
		_t.draw_string(satir[0], taban + Vector2(-19, satir[3]), satir[1], HORIZONTAL_ALIGNMENT_CENTER, 38, boy, satir[4])


## Sardunyalı saksı; taban: saksının dibinin ortası.
func _saksi(taban: Vector2) -> void:
	for yaprak in [Vector2(-6, -15), Vector2(6, -15), Vector2(0, -19)]:
		_t.draw_circle(taban + yaprak, 4.5, Color("2e6b34"))
	for cicek in [Vector2(-5, -20), Vector2(5, -21), Vector2(0, -25), Vector2(-1, -17)]:
		_t.draw_circle(taban + cicek, 3.2, Color("e2384d"))
		_t.draw_circle(taban + cicek, 1.1, Color("ffd8a0"))
	var saksi := PackedVector2Array([taban + Vector2(-8, -12), taban + Vector2(8, -12), taban + Vector2(6, 0),
			taban + Vector2(-6, 0)])
	_t.draw_colored_polygon(saksi, Color("c0623a"))
	_t.draw_polyline(saksi + PackedVector2Array([saksi[0]]), KONTUR, 1.0)
	_t.draw_rect(Rect2(taban + Vector2(-9, -14), Vector2(18, 3)), Color("a24f2c"))


func _tabela() -> void:
	var alan := Rect2(124, 6, 232, 42)
	_t.draw_rect(alan.grow(2), ALTIN)
	_t.draw_rect(alan, TABELA)
	_t.draw_rect(alan.grow(-3), ALTIN, false, 1.0)
	_tabela_yazisi(alan)


## Işıklı tabela: kenarında sırayla yanıp sönen ampuller.
func _tabela_ampulleri() -> void:
	var alan := Rect2(124, 6, 232, 42)
	var adim := 0
	for kenar in [[alan.position, Vector2(alan.end.x, alan.position.y)],
			[Vector2(alan.position.x, alan.end.y), alan.end]]:
		for i in 15:
			var m: Vector2 = kenar[0].lerp(kenar[1], (i + 0.5) / 15.0)
			var yanik := (adim + int(_zaman * 4.0)) % 3 != 0
			if yanik:
				_t.draw_circle(m, 3.4, Color(1.0, 0.85, 0.4, 0.3))
			_t.draw_circle(m, 1.7, Color("fff3b0") if yanik else Color("8a7a4a"))
			adim += 1


func _tabela_yazisi(alan: Rect2) -> void:
	var yazi := Tema.LOGO_YAZISI
	var ad := tr(DUKKAN_ADI)
	var metin := ad.replace("ş", "s")
	var boy := 26
	while boy > 12 and yazi.get_string_size(metin, HORIZONTAL_ALIGNMENT_LEFT, -1, boy).x > alan.size.x - 18:
		boy -= 1
	var sol := alan.get_center().x - yazi.get_string_size(metin, HORIZONTAL_ALIGNMENT_LEFT, -1, boy).x / 2
	var taban := alan.get_center().y + yazi.get_ascent(boy) * 0.36
	# ş'lerin çengeli: s'nin ortasından aşağı küçük bir kanca
	var cengeller: Array[float] = []
	for i in ad.length():
		if ad[i] == "ş":
			var once := yazi.get_string_size(metin.substr(0, i), HORIZONTAL_ALIGNMENT_LEFT, -1, boy).x
			var s_genislik := yazi.get_string_size("s", HORIZONTAL_ALIGNMENT_LEFT, -1, boy).x
			cengeller.append(sol + once + s_genislik / 2)
	# Koyu gölge, üstünde altın harfler
	for kat in [[Vector2(1, 2), TABELA.darkened(0.5)], [Vector2.ZERO, Color("f4d46a")]]:
		var kay: Vector2 = kat[0]
		_t.draw_string(yazi, Vector2(sol, taban) + kay, metin, HORIZONTAL_ALIGNMENT_LEFT, -1, boy, kat[1])
		var k := boy / 26.0
		for x in cengeller:
			var u := Vector2(x, taban) + kay
			var cengel := PackedVector2Array()
			for nokta in [Vector2(0, -1.5), Vector2(0.4, 1.6), Vector2(2.1, 3.0), Vector2(1.6, 4.9),
					Vector2(-1.8, 5.6)]:
				cengel.append(u + nokta * k)
			_t.draw_polyline(cengel, kat[1], 2.6 * k, true)


## Kırmızı-beyaz çizgili tente, alt kenarı dalgalı.
func _tente() -> void:
	const UST := 56.0
	const ALT := 78.0
	const SERIT := 20.0
	var x := 28.0
	var i := 0
	var italyan: bool = Dukkan.yerinde_mi(Genel.ilerleme, "tente")
	while x < 452.0:
		var renk := KIRMIZI if i % 2 == 0 else KREM
		if italyan:  # yeşil, beyaz, kırmızı
			renk = [Color("1f8a4c"), KREM, KIRMIZI][i % 3]
		_t.draw_rect(Rect2(x, UST, SERIT, ALT - UST), renk)
		_t.draw_circle(Vector2(x + SERIT / 2, ALT), SERIT / 2, renk)
		x += SERIT
		i += 1
	_t.draw_rect(Rect2(26, UST - 4, 428, 5), (Color("1f8a4c") if italyan else KIRMIZI).darkened(0.35))


## Vitrinin arkası: çerçeve, ışık ve tuğla fırının dış kemeri (ateşi _ates_ciz'de).
func _vitrin_arkasi() -> void:
	_t.draw_rect(VITRIN.grow(5), AHSAP)
	var cam := VITRIN
	_t.draw_rect(cam, VITRIN_ISIGI)
	_yarim_daire(Vector2(cam.position.x + 150, cam.end.y - 4), 46, Color("8a3b22"))


## Ateşin önü: tezgâh, süsler, aşçı, cam yansımaları ve konuşma balonu.
func _vitrin_onu() -> void:
	var cam := VITRIN
	_t.draw_rect(Rect2(cam.position.x, cam.end.y - 4, cam.size.x, 4), Color("8a3b22"))
	if Dukkan.yerinde_mi(Genel.ilerleme, "sarimsak"):
		_sarimsak(cam.position + Vector2(10, 0))
	_oduller(cam)
	# Tezgâhın arkasındaki aşçı
	if _cizimler.has("asci"):
		# Gülerken her "ha"da hafifçe yukarı esner ve başını geriye atar; ayakları yerinde kalır.
		var ha := absf(sin(_gulme / GULME_SURESI * PI * 3.0)) if _gulme >= 0.0 else 0.0
		var ayak := Vector2(ASCI_YERI.get_center().x, ASCI_YERI.end.y)
		var donus := Transform2D(-0.06 * ha, Vector2(1.0 - 0.02 * ha, 1.0 + 0.05 * ha), 0.0,
				ayak + Vector2(0, -1.5 * ha))
		var olcek := ASCI_YERI.size.x / 128.0
		_t.draw_set_transform_matrix(donus * Transform2D(0.0, Vector2(olcek, olcek), 0.0,
				Vector2(-ASCI_YERI.size.x / 2, -ASCI_YERI.size.y)))
		_t.draw_texture_rect(_cizimler["asci"], Rect2(0, 0, 128, 128), false)
		_asci_kiyafeti()
		if Dukkan.yerinde_mi(Genel.ilerleme, "sapka"):
			_altin_sapka()
		if _gulme >= 0.0:
			_gulen_yuz(ha)
		_t.draw_set_transform(Vector2.ZERO)
	# Camdaki yansımalar
	var yansima := Color(1, 1, 1, 0.22)
	_t.draw_line(cam.position + Vector2(150, 24), cam.position + Vector2(120, 70), yansima, 6.0)
	_t.draw_line(cam.position + Vector2(176, 24), cam.position + Vector2(156, 54), yansima, 3.0)
	_t.draw_rect(cam, AHSAP, false, 2.0)
	_konusma_balonu(cam)


## Yıldız ödülleri vitrinin sağ üst köşesinde: kupalar küçük bir rafta, diploma rafın üstünde asılı.
func _oduller(cam: Rect2) -> void:
	var kupalar := ["kupa_bronz", "kupa_gumus", "kupa_altin"].filter(
			func(id): return Dukkan.yerinde_mi(Genel.ilerleme, id))
	var diploma := Dukkan.yerinde_mi(Genel.ilerleme, "diploma")
	if kupalar.is_empty() and not diploma:
		return
	var raf := Vector2(cam.end.x - 52, cam.position.y + 40)
	if not kupalar.is_empty():
		_t.draw_rect(Rect2(raf, Vector2(46, 3)), AHSAP)
		_t.draw_rect(Rect2(raf, Vector2(46, 3)), KONTUR, false, 1.0)
		var renkler := {"kupa_bronz": Color("c27a3a"), "kupa_gumus": Color("c9d1d8"), "kupa_altin": UrunResmi.ALTIN}
		for i in kupalar.size():
			_t.draw_set_transform(raf + Vector2(9 + i * 14, 0), 0.0, Vector2(0.4, 0.4))
			UrunResmi.kupa(_t, Vector2.ZERO, renkler[kupalar[i]])
		_t.draw_set_transform(Vector2.ZERO)
	if diploma:
		UrunResmi.diploma(_t, raf + Vector2(23, -28 if not kupalar.is_empty() else 4), 0.5)


## Aşçının başının üstünde, ona kuyruğuyla bağlanan konuşma balonu; belirirken hafifçe büyür.
func _konusma_balonu(cam: Rect2) -> void:
	if _balon <= 0.01:
		return
	const BOY := 10
	var yazi := Tema.metin_yazisi()
	var genislik := yazi.get_string_size(_selam, HORIZONTAL_ALIGNMENT_LEFT, -1, BOY).x + 16
	var kuyruk := Vector2(cam.position.x + 56, cam.end.y - 60)  # aşçının başının üstü
	var alan := Rect2(cam.position.x + 30, cam.position.y + 10, genislik, 24)
	# Balon kuyruğun ucundan büyür.
	var olcek := clampf(_balon, 0.0, 1.2)
	_t.draw_set_transform(kuyruk * (1.0 - olcek), 0.0, Vector2(olcek, olcek))
	var kutu := StyleBoxFlat.new()
	kutu.bg_color = KREM
	kutu.border_color = KONTUR
	kutu.set_border_width_all(1)
	kutu.set_corner_radius_all(10)
	kutu.shadow_color = Color(0, 0, 0, 0.18)
	kutu.shadow_offset = Vector2(1, 2)
	kutu.shadow_size = 1
	var uc := PackedVector2Array([Vector2(alan.position.x + 18, alan.end.y - 1),
			Vector2(alan.position.x + 32, alan.end.y - 1), kuyruk])
	_t.draw_colored_polygon(uc, KREM)
	_t.draw_polyline(PackedVector2Array([uc[0], uc[2], uc[1]]), KONTUR, 1.0)
	_t.draw_style_box(kutu, alan)
	_t.draw_line(uc[0] + Vector2(1, 0), uc[1] - Vector2(1, 0), KREM, 2.0)  # kuyruğun dibindeki çizgiyi sil
	_t.draw_string(yazi, Vector2(alan.position.x, alan.position.y + 16), _selam,
			HORIZONTAL_ALIGNMENT_CENTER, alan.size.x, BOY, KONTUR)
	_t.draw_set_transform(Vector2.ZERO)


## Gülen aşçının yüzü, çizimin üstüne ve onun 128x128'lik ölçüsünde: mutlu kapanmış gözler,
## kızaran yanaklar ve bıyığın altında her "ha"da açılan, üst dişleri görünen geniş bir ağız.
func _gulen_yuz(ha: float) -> void:
	for x in [52.0, 76.0]:
		_t.draw_circle(Vector2(x, 57), 6.5, TEN)  # açık gözü kapat
		_t.draw_arc(Vector2(x, 61), 5.0, PI * 1.12, PI * 1.88, 10, KONTUR, 2.6)  # ^ biçiminde göz
	for x in [44.0, 84.0]:
		_t.draw_circle(Vector2(x, 66), 6.0, Color("f49a8a", 0.25 + 0.3 * ha))
	# D biçimli ağız: üstü bıyığın altında düz, altı yuvarlak
	var derinlik := 3.5 + 5.0 * ha
	var agiz := PackedVector2Array([Vector2(55, 75), Vector2(73, 75)])
	for i in range(1, 12):
		var aci := PI * i / 12.0
		agiz.append(Vector2(64 + cos(aci) * 9.0, 75 + sin(aci) * derinlik))
	_t.draw_colored_polygon(agiz, Color("7a1f1f"))
	_t.draw_rect(Rect2(57.5, 75, 13, minf(2.2, derinlik * 0.4)), Color("fff8ec"))  # üst dişler
	_t.draw_polyline(agiz + PackedVector2Array([agiz[0]]), KONTUR, 1.2)


## Aşçının dükkândan alınan giysileri (aşçı çiziminin 128'lik birimleriyle): önlük, fular, kıvrık bıyık.
func _asci_kiyafeti() -> void:
	var ilerleme = Genel.ilerleme
	if Dukkan.yerinde_mi(ilerleme, "onluk"):
		var onluk := PackedVector2Array([Vector2(46, 88), Vector2(82, 88), Vector2(86, 124), Vector2(42, 124)])
		_t.draw_colored_polygon(onluk, KIRMIZI)
		_t.draw_polyline(onluk + PackedVector2Array([onluk[0]]), KONTUR, 2.0)
		_t.draw_circle(Vector2(64, 106), 9.0, Color("e8a24a"))  # göğsündeki pizza
		_t.draw_circle(Vector2(64, 106), 7.0, Color("f6d26b"))
		for c in [Vector2(61, 103), Vector2(67, 105), Vector2(62, 109)]:
			_t.draw_circle(c, 1.8, KIRMIZI)
	if Dukkan.yerinde_mi(ilerleme, "fular"):
		var fular := PackedVector2Array([Vector2(50, 84), Vector2(78, 84), Vector2(64, 100)])
		_t.draw_colored_polygon(fular, Color("1f8a4c"))
		_t.draw_polyline(fular + PackedVector2Array([fular[0]]), KONTUR, 2.0)
		_t.draw_circle(Vector2(64, 86), 4.5, Color("1f8a4c"))
		_t.draw_arc(Vector2(64, 86), 4.5, 0, TAU, 12, KONTUR, 1.5)
	if Dukkan.yerinde_mi(ilerleme, "rozet"):  # sol göğüste altın yıldız
		var yildiz := PackedVector2Array()
		for i in 10:
			yildiz.append(Vector2(50, 97) + Vector2.from_angle(-PI / 2 + PI * i / 5.0) * (7.0 if i % 2 == 0 else 3.2))
		_t.draw_colored_polygon(yildiz, ALTIN)
		_t.draw_polyline(yildiz + PackedVector2Array([yildiz[0]]), KONTUR, 1.5)
	if Dukkan.yerinde_mi(ilerleme, "gozluk"):
		for g in [Vector2(52, 56), Vector2(76, 56)]:
			_t.draw_arc(g, 8.0, 0, TAU, 18, KONTUR, 2.5)
			_t.draw_circle(g + Vector2(-3, -3), 1.6, Color(1, 1, 1, 0.6))
		_t.draw_arc(Vector2(64, 58), 4.0, PI * 1.15, PI * 1.85, 6, KONTUR, 2.0)
	if Dukkan.yerinde_mi(ilerleme, "elde_kurek"):  # sağ elinde, omzunun üstünden yükselen kürek
		_t.draw_line(Vector2(104, 112), Vector2(116, 30), Color("6b4226"), 5.0)
		_t.draw_line(Vector2(104, 112), Vector2(116, 30), Color("a8743f"), 3.0)
		var kurek := Rect2(106, 2, 22, 26)
		_t.draw_rect(kurek, Color("c99556"))
		_t.draw_rect(kurek, KONTUR, false, 2.0)
		_t.draw_circle(Vector2(104, 106), 8.0, TEN)  # el sapı kavrar
		_t.draw_arc(Vector2(104, 106), 8.0, 0, TAU, 14, KONTUR, 2.0)
	if Dukkan.yerinde_mi(ilerleme, "dilim"):  # sol elinde bir dilim pizza
		var dilim := PackedVector2Array([Vector2(10, 82), Vector2(34, 82), Vector2(22, 104)])
		_t.draw_colored_polygon(dilim, Color("ffd23f"))
		_t.draw_rect(Rect2(9, 78, 26, 5), Color("e0a04a"))
		for c in [Vector2(17, 87), Vector2(26, 89), Vector2(21, 95)]:
			_t.draw_circle(c, 2.5, KIRMIZI)
		_t.draw_polyline(PackedVector2Array([Vector2(9, 78), Vector2(35, 78), Vector2(35, 83), Vector2(22, 104),
				Vector2(9, 83), Vector2(9, 78)]), KONTUR, 1.8)
		_t.draw_circle(Vector2(24, 104), 8.0, TEN)
		_t.draw_arc(Vector2(24, 104), 8.0, 0, TAU, 14, KONTUR, 2.0)
	if Dukkan.yerinde_mi(ilerleme, "biyik"):
		for yon in [-1.0, 1.0]:  # bıyığın uçları yukarı kıvrılır
			var uc := Vector2(64 + 21 * yon, 69)
			_t.draw_arc(uc + Vector2(4 * yon, -4), 5.0, PI * 0.5 if yon > 0 else 0.0,
					PI * 2.0 if yon > 0 else PI * 1.5, 12, Color("5a3320"), 4.0)


## Tabelanın sağında, oyuncunun saatini gösteren yuvarlak duvar saati.
func _duvar_saati(m: Vector2) -> void:
	var zaman := Time.get_time_dict_from_system()
	_t.draw_circle(m, 8.5, KONTUR)
	_t.draw_circle(m, 7.2, KREM)
	for i in 12:
		_t.draw_line(m + Vector2.from_angle(TAU * i / 12.0) * 5.6, m + Vector2.from_angle(TAU * i / 12.0) * 6.6, KONTUR, 0.8)
	var dakika: float = zaman["minute"] + zaman["second"] / 60.0
	var saat: float = fmod(zaman["hour"], 12.0) + dakika / 60.0
	_t.draw_line(m, m + Vector2.from_angle(TAU * saat / 12.0 - PI / 2) * 3.6, KONTUR, 1.5)
	_t.draw_line(m, m + Vector2.from_angle(TAU * dakika / 60.0 - PI / 2) * 5.4, KONTUR, 1.0)
	_t.draw_line(m, m + Vector2.from_angle(TAU * zaman["second"] / 60.0 - PI / 2) * 5.8, KIRMIZI, 0.6)
	_t.draw_circle(m, 1.0, KIRMIZI)


## Tentenin üstünde gezinen güvercin; yon: baktığı yan, faz: başını sallama zamanı.
func _guvercin(ayak: Vector2, yon: float, faz: float) -> void:
	var gaga := fposmod(_zaman * 1.3 + faz, 3.0) < 0.35  # arada bir eğilip gagalar
	var bas := ayak + Vector2(5 * yon, -9 + (4.0 if gaga else 0.0))
	var govde := PackedVector2Array([ayak + Vector2(-7 * yon, -6), ayak + Vector2(-2 * yon, -10),
			ayak + Vector2(5 * yon, -7), ayak + Vector2(4 * yon, -2), ayak + Vector2(-3 * yon, -1)])
	_t.draw_colored_polygon(govde, Color("8d95a8"))
	_t.draw_polyline(govde + PackedVector2Array([govde[0]]), KONTUR, 1.0)
	_t.draw_line(ayak + Vector2(-1 * yon, -6), ayak + Vector2(3 * yon, -5), Color("6b7284"), 1.5)  # kanat
	_t.draw_circle(bas, 2.6, Color("7d8598"))
	_t.draw_arc(bas, 2.6, 0, TAU, 10, KONTUR, 0.8)
	_t.draw_circle(bas + Vector2(0.8 * yon, -0.6), 0.6, KONTUR)
	_t.draw_line(bas + Vector2(2.4 * yon, 0.4), bas + Vector2(4 * yon, 1), Color("e0a04a"), 1.2)
	_t.draw_line(ayak + Vector2(-1, -1), ayak + Vector2(-1, 0), Color("e07a5f"), 1.0)
	_t.draw_line(ayak + Vector2(1, -1), ayak + Vector2(1, 0), Color("e07a5f"), 1.0)


## Kapının üstünde, iki kanadın ortasında asılı pirinç çan; kapı açılırken sallanır.
func _kapi_cani(tepe: Vector2) -> void:
	var sallanma := sin(clampf(_kapi, 0.0, 1.0) * PI) * 0.5 * sin(_zaman * 14.0) + sin(_zaman * 1.4) * 0.04
	_t.draw_line(tepe, tepe + Vector2(0, 4), KONTUR, 1.0)
	_t.draw_set_transform(tepe + Vector2(0, 4), sallanma)
	var can := PackedVector2Array([Vector2(-2.5, 0), Vector2(2.5, 0), Vector2(4, 6), Vector2(6, 9), Vector2(-6, 9),
			Vector2(-4, 6)])
	_t.draw_colored_polygon(can, ALTIN)
	_t.draw_polyline(can + PackedVector2Array([can[0]]), KONTUR, 1.0)
	_t.draw_line(Vector2(-1.5, 2), Vector2(-2.5, 7), Color(1, 1, 1, 0.5), 1.0)
	_t.draw_circle(Vector2(0, 10), 1.5, KONTUR)
	_t.draw_set_transform(Vector2.ZERO)


## Cepheden kaldırıma doğru eğik direkte dalgalanan İtalyan bayrağı. dip: direğin duvardaki ucu.
func _bayrak(dip: Vector2) -> void:
	var uc := dip + Vector2(26, -20)
	_t.draw_line(dip, uc, KONTUR, 1.8)
	_t.draw_circle(uc, 1.6, ALTIN)
	var renkler := [Color("1f8a4c"), KREM, KIRMIZI]
	for i in 3:  # direkten sarkan üç şerit, rüzgârla dalgalanır
		var ust := dip.lerp(uc, 0.35 + i * 0.2)
		var alt_ust := dip.lerp(uc, 0.55 + i * 0.2)
		var dalga := sin(_zaman * 3.0 + i * 0.9) * 1.5
		_t.draw_colored_polygon(PackedVector2Array([ust, alt_ust, alt_ust + Vector2(dalga, 16), ust + Vector2(dalga * 0.6, 16)]),
				renkler[i])
	var ilk := dip.lerp(uc, 0.35)
	var son := dip.lerp(uc, 0.95)
	_t.draw_polyline(PackedVector2Array([ilk, son, son + Vector2(sin(_zaman * 3.0 + 1.8) * 1.5, 16),
			ilk + Vector2(sin(_zaman * 3.0) * 0.9, 16), ilk]), KONTUR, 1.0)


## Vitrinin köşesinde iple asılı sarımsak örgüsü. tepe: ipin bağlandığı yer.
func _sarimsak(tepe: Vector2) -> void:
	_t.draw_line(tepe, tepe + Vector2(0, 34), Color("c9a86a"), 2.0)
	for i in 6:
		var m := tepe + Vector2(-3.0 if i % 2 == 0 else 3.0, 7 + i * 5)
		_t.draw_circle(m, 4.0, Color("f5efe0"))
		_t.draw_arc(m, 4.0, 0, TAU, 12, KONTUR, 0.8)
		_t.draw_line(m + Vector2(0, -3), m + Vector2(0, 3), Color("d9c9a8"), 0.8)


func _oyuncak_balik(m: Vector2) -> void:
	var govde := PackedVector2Array([m + Vector2(-6, 0), m + Vector2(-1, -3.5), m + Vector2(5, -1), m + Vector2(8, -4),
			m + Vector2(8, 4), m + Vector2(5, 1), m + Vector2(-1, 3.5)])
	_t.draw_colored_polygon(govde, Color("6bd4ff"))
	_t.draw_polyline(govde + PackedVector2Array([govde[0]]), KONTUR, 1.0)
	_t.draw_circle(m + Vector2(-3, -0.5), 0.9, KONTUR)


## Kedinin kulağındaki pembe fiyonk (kedi çiziminin birimleriyle).
func _fiyonk(m: Vector2) -> void:
	var pembe := Color("ff6fae")
	for yon in [-1.0, 1.0]:
		var kanat := PackedVector2Array([m, m + Vector2(14 * yon, -9), m + Vector2(14 * yon, 9)])
		_t.draw_colored_polygon(kanat, pembe)
		_t.draw_polyline(kanat + PackedVector2Array([kanat[0]]), KONTUR, 3.0)
	_t.draw_circle(m, 5.0, pembe.darkened(0.15))
	_t.draw_arc(m, 5.0, 0, TAU, 12, KONTUR, 3.0)


## Kedinin başında dönen kelebek: kanatları çırpar.
func _kelebek(m: Vector2) -> void:
	var cirp := 0.35 + 0.65 * absf(sin(_zaman * 12.0))
	for yon in [-1.0, 1.0]:
		_t.draw_set_transform(m, 0.0, Vector2(cirp * yon, 1.0))
		_t.draw_colored_polygon(PackedVector2Array([Vector2.ZERO, Vector2(4, -4), Vector2(5, 0), Vector2(0, 1)]), Color("ffb347"))
		_t.draw_colored_polygon(PackedVector2Array([Vector2.ZERO, Vector2(4, 1), Vector2(3, 4)]), Color("ff7f50"))
	_t.draw_set_transform(Vector2.ZERO)
	_t.draw_line(m + Vector2(0, -2), m + Vector2(0, 2), KONTUR, 1.0)


## Dükkânın köşesinde eski bir sokak lambası; ışığı hafifçe titrer. taban: direğin dibi.
func _sokak_lambasi(taban: Vector2) -> void:
	var tepe := taban + Vector2(0, -140)
	var isik := 0.85 + sin(_zaman * 7.0) * 0.04 + sin(_zaman * 2.3) * 0.05
	_t.draw_circle(tepe + Vector2(8, 6), 26.0, Color(1.0, 0.85, 0.45, 0.10 * isik))
	_t.draw_circle(tepe + Vector2(8, 6), 14.0, Color(1.0, 0.85, 0.45, 0.16 * isik))
	_t.draw_rect(Rect2(taban.x - 2, tepe.y, 4, taban.y - tepe.y), KONTUR)
	_t.draw_rect(Rect2(taban.x - 5, taban.y - 6, 10, 6), KONTUR)
	_t.draw_arc(tepe + Vector2(5, 0), 5.0, PI, TAU, 8, KONTUR, 2.0)  # kıvrık kol
	var fener := PackedVector2Array([tepe + Vector2(3, 3), tepe + Vector2(13, 3), tepe + Vector2(11, 13), tepe + Vector2(5, 13)])
	_t.draw_colored_polygon(fener, Color("ffe08a").lerp(Color("fff6d0"), isik - 0.8))
	_t.draw_polyline(fener + PackedVector2Array([fener[0]]), KONTUR, 1.5)
	_t.draw_rect(Rect2(tepe + Vector2(2, 1), Vector2(12, 3)), KONTUR)
	_t.draw_line(tepe + Vector2(8, 3), tepe + Vector2(8, 13), KONTUR, 1.0)


## Kedinin hasır sepeti: önce arkası ve minderi (arka: true), kediden sonra önü.
func _kedi_sepeti(m: Vector2, arka: bool) -> void:
	var elips := func(r: Vector2, a0: float, a1: float) -> PackedVector2Array:
		var p := PackedVector2Array()
		for i in 17:
			p.append(m + Vector2.from_angle(lerpf(a0, a1, i / 16.0)) * r)
		return p
	if arka:
		var dis: PackedVector2Array = elips.call(Vector2(15, 6), 0.0, TAU)
		var minder: PackedVector2Array = elips.call(Vector2(12.5, 4), 0.0, TAU)
		_t.draw_colored_polygon(dis, Color("a8743f"))
		_t.draw_colored_polygon(minder, KIRMIZI)
		return
	var on: PackedVector2Array = elips.call(Vector2(15, 6), 0.0, PI)
	var alt := PackedVector2Array(on)
	for i in alt.size():
		alt[i].y += 3.0
	var govde := PackedVector2Array([m + Vector2(15, 0)]) + alt + PackedVector2Array([m + Vector2(-15, 0)])
	_t.draw_colored_polygon(govde, Color("c99556"))
	for x in range(-12, 14, 4):  # hasır örgüsü
		_t.draw_line(m + Vector2(x, 1), m + Vector2(x - 1, 8.5 - absf(x) * 0.2), Color("8a5a2b"), 1.0)
	_t.draw_polyline(govde, KONTUR, 1.2)
	_t.draw_polyline(on, Color("e2b77a"), 1.5)  # kenar


func _mama_kabi(m: Vector2) -> void:
	var kap := PackedVector2Array([m + Vector2(-7, -3), m + Vector2(7, -3), m + Vector2(5, 3), m + Vector2(-5, 3)])
	for c in [Vector2(-4, -4), Vector2(-1, -5), Vector2(2, -4.5), Vector2(4.5, -3.5), Vector2(0.5, -3.5)]:
		_t.draw_circle(m + c, 1.6, Color("b5713a"))
	_t.draw_colored_polygon(kap, Color("4a8fd6"))
	_t.draw_polyline(kap + PackedVector2Array([kap[0]]), KONTUR, 1.2)
	_t.draw_line(m + Vector2(-6, -1.5), m + Vector2(6, -1.5), Color("8fc8ff"), 1.0)


func _yumak(m: Vector2) -> void:
	var pembe := Color("ff8ac0")
	_t.draw_polyline(PackedVector2Array([m + Vector2(-4, 3), m + Vector2(-9, 5), m + Vector2(-13, 2),
			m + Vector2(-17, 5)]), pembe.darkened(0.15), 1.0)
	_t.draw_circle(m, 4.5, pembe)
	_t.draw_arc(m + Vector2(-1.5, 0.5), 3.0, -0.6, 1.8, 6, pembe.darkened(0.25), 1.0)
	_t.draw_arc(m + Vector2(2, -1), 3.0, 2.2, 4.6, 6, pembe.darkened(0.25), 1.0)
	_t.draw_arc(m, 4.5, 0, TAU, 14, KONTUR, 1.0)


## Cephede, tabelanın solunda yanıp sönen neon pizza dilimi.
func _neon_dilim(m: Vector2) -> void:
	var yanik := fposmod(_zaman, 3.0) > 0.25  # arada bir göz kırpar
	var pembe := Color("ff5fa2") if yanik else Color("7a3a55")
	var sari := Color("ffd23f") if yanik else Color("7a6a3a")
	var dilim := PackedVector2Array([m + Vector2(-12, -9), m + Vector2(12, -9), m + Vector2(0, 12)])
	_t.draw_rect(Rect2(m + Vector2(-16, -12), Vector2(32, 26)), Color("2b1d16"))
	if yanik:
		_t.draw_colored_polygon(dilim, Color(1.0, 0.37, 0.64, 0.18))
	_t.draw_polyline(dilim + PackedVector2Array([dilim[0]]), pembe, 2.0)
	_t.draw_line(m + Vector2(-12, -6), m + Vector2(12, -6), sari, 2.0)
	for c in [Vector2(-4, -2), Vector2(3, 0), Vector2(-1, 5)]:
		_t.draw_arc(m + c, 1.8, 0, TAU, 8, pembe, 1.2)


## Vitrinin altında rengârenk çiçekli saksı kutusu.
func _ciceklik() -> void:
	var kutu := Rect2(VITRIN.position.x + 6, VITRIN.end.y + 4, VITRIN.size.x - 12, 7)
	var renkler := [Color("e2384d"), Color("ffd23f"), Color("ff8ac0"), Color("f5f0e6")]
	for i in 22:
		var x := kutu.position.x + 5 + i * (kutu.size.x - 10) / 21.0
		_t.draw_circle(Vector2(x, kutu.position.y - 1), 3.0, Color("2e6b34"))
		_t.draw_circle(Vector2(x + 1, kutu.position.y - 4 - (i % 3)), 2.2, renkler[i % renkler.size()])
	_t.draw_rect(kutu, Color("8a5a32"))
	_t.draw_rect(kutu, KONTUR, false, 1.0)


## Kaldırımda şemsiyeli masa ve iki sandalye; taban: masanın ayağının altı.
func _masa(taban: Vector2) -> void:
	for yon in [-1.0, 1.0]:  # sandalyeler
		var s := taban + Vector2(17 * yon, 0)
		_t.draw_line(s + Vector2(-4, 0), s + Vector2(-4, -9), AHSAP, 2.0)
		_t.draw_line(s + Vector2(4, 0), s + Vector2(4, -9), AHSAP, 2.0)
		_t.draw_rect(Rect2(s + Vector2(-5, -10), Vector2(10, 2.5)), AHSAP)
		_t.draw_line(s + Vector2(5 * yon, -10), s + Vector2(5 * yon, -19), AHSAP, 2.0)
	_t.draw_line(taban, taban + Vector2(0, -42), Color("cfcfcf"), 1.5)  # şemsiye direği: vitrinin çiçekliğine değmez
	_t.draw_rect(Rect2(taban + Vector2(-11, -15), Vector2(22, 3)), KREM)
	_t.draw_rect(Rect2(taban + Vector2(-11, -15), Vector2(22, 3)), KONTUR, false, 1.0)
	_t.draw_line(taban + Vector2(-1, -12), taban + Vector2(-1, 0), KONTUR, 2.0)
	var semsiye := PackedVector2Array([taban + Vector2(-24, -33), taban + Vector2(0, -43), taban + Vector2(24, -33)])
	for i in 4:  # kırmızı-beyaz dilimler
		var a := semsiye[0].lerp(semsiye[2], i / 4.0)
		var b := semsiye[0].lerp(semsiye[2], (i + 1) / 4.0)
		_t.draw_colored_polygon(PackedVector2Array([semsiye[1], a, b]), KIRMIZI if i % 2 == 0 else KREM)
	_t.draw_polyline(semsiye + PackedVector2Array([semsiye[0]]), KONTUR, 1.0)


## Kırmızı Vespa; taban: tekerleklerin altı, ortası.
func _vespa(taban: Vector2) -> void:
	var arka := taban + Vector2(-13, -5)
	var on := taban + Vector2(14, -5)
	for teker in [arka, on]:
		_t.draw_circle(teker, 5.5, KONTUR)
		_t.draw_circle(teker, 2.5, Color("9a9a9a"))
	var govde := PackedVector2Array([taban + Vector2(-20, -8), taban + Vector2(-18, -17), taban + Vector2(-4, -18),
			taban + Vector2(-2, -10), taban + Vector2(8, -10), taban + Vector2(13, -28), taban + Vector2(17, -28),
			taban + Vector2(18, -9), taban + Vector2(-20, -8)])
	_t.draw_colored_polygon(govde, KIRMIZI)
	_t.draw_polyline(govde, KONTUR, 1.2)
	_t.draw_rect(Rect2(taban + Vector2(-17, -21), Vector2(12, 3.5)), Color("5a3320"))  # sele
	_t.draw_line(taban + Vector2(10, -30), taban + Vector2(21, -30), KONTUR, 2.0)  # gidon
	_t.draw_circle(taban + Vector2(18, -24), 2.2, Color("fff3b0"))  # far


## Aşçının beyaz şapkasının üstüne altın şapka (aşçı çiziminin 128'lik birimleriyle).
func _altin_sapka() -> void:
	var koyu := Color("b8902e")
	for top in [[Vector2(45, 19), 15.0], [Vector2(83, 19), 15.0], [Vector2(64, 13), 17.0]]:
		_t.draw_circle(top[0], top[1] + 2.0, KONTUR)
	_t.draw_rect(Rect2(34, 24, 60, 22), KONTUR)
	for top in [[Vector2(45, 19), 15.0], [Vector2(83, 19), 15.0], [Vector2(64, 13), 17.0]]:
		_t.draw_circle(top[0], top[1], ALTIN)
	_t.draw_rect(Rect2(36, 26, 56, 18), ALTIN)
	_t.draw_rect(Rect2(36, 36, 56, 8), koyu)
	_t.draw_circle(Vector2(56, 8), 4.0, Color("fff3b0"))  # parıltı
	_t.draw_line(Vector2(76, 30), Vector2(80, 30), Color("fff3b0"), 2.0)


func _yarim_daire(merkez: Vector2, yaricap: float, renk: Color) -> void:
	var noktalar := PackedVector2Array()
	for i in 25:
		noktalar.append(merkez + Vector2.from_angle(PI + PI * i / 24.0) * yaricap)
	_t.draw_colored_polygon(noktalar, renk)


func _kapi_ciz() -> void:
	var yer := KAPI_YERI
	_t.draw_rect(yer.grow(5), AHSAP)
	# Kapının ardı: içerinin sıcak ışığı ve tahta zemin
	_t.draw_rect(yer, ICERI)
	_t.draw_rect(Rect2(yer.position.x, yer.end.y - 18, yer.size.x, 18), Color("d99a4e"))
	for x in range(int(yer.position.x) + 10, int(yer.end.x), 14):
		_t.draw_line(Vector2(x, yer.end.y - 18), Vector2(x - 6, yer.end.y), Color("c2833a"), 1.0)
	# Çift kanatlı kapı: iki kanat iki yandaki menteşelerinden içeri döner, açıldıkça daralır ve kararır.
	# İki kanat birbirinin aynası; açıkken iki yanda aynı enli birer şerit kalır.
	var k := maxf(_kapi, 0.0)
	var yari := yer.size.x / 2.0
	var genislik := maxf(yari * cos(minf(k, 1.06) * PI * 0.41), 2.0)  # açıkken iki yanda yarım kanat kalır: kapı olduğu belli
	var daralma := 9.0 * minf(k, 1.0)
	var renk := KAPI.darkened(0.3 * minf(k, 1.0))
	var cam_rengi := VITRIN_ISIGI.lerp(renk, 0.25 + 0.5 * minf(k, 1.0))
	for yon: float in [1.0, -1.0]:  # 1: soldaki kanat (menteşesi solda), -1: sağdaki
		var mentese := yer.position.x if yon > 0 else yer.end.x
		# Kanadın üstündeki her şey kanatla birlikte döner: u kanadın eninde (0 menteşe, 1 ortadaki
		# kenar), v boyunda (0 üst, 1 alt) bir nokta.
		var nokta := func(u: float, v: float) -> Vector2:
			return Vector2(mentese + yon * genislik * u, lerpf(yer.position.y + daralma * u, yer.end.y - daralma * u, v))
		var dortgen := func(u0: float, v0: float, u1: float, v1: float) -> PackedVector2Array:
			return PackedVector2Array([nokta.call(u0, v0), nokta.call(u1, v0), nokta.call(u1, v1), nokta.call(u0, v1)])
		var kanat: PackedVector2Array = dortgen.call(0.0, 0.0, 1.0, 1.0)
		_t.draw_colored_polygon(kanat, renk)
		_t.draw_polyline(kanat + PackedVector2Array([kanat[0]]), KONTUR, 1.2)
		if genislik < 5.0:
			continue
		var cam: PackedVector2Array = dortgen.call(0.18, 12.0 / yer.size.y, 0.82, 66.0 / yer.size.y)
		_t.draw_colored_polygon(cam, cam_rengi)
		_t.draw_polyline(cam + PackedVector2Array([cam[0]]), KONTUR, 1.0)
		var pano: PackedVector2Array = dortgen.call(0.18, 80.0 / yer.size.y, 0.82, 130.0 / yer.size.y)
		_t.draw_polyline(pano + PackedVector2Array([pano[0]]), renk.darkened(0.25), 1.5)
		var kol: Vector2 = nokta.call(0.88, 73.0 / yer.size.y)
		var r := 2.4 * lerpf(1.0, 0.7, minf(k, 1.0))
		_t.draw_circle(kol, r, ALTIN)
		_t.draw_arc(kol, r, 0, TAU, 10, KONTUR, 0.8)
	# Ortadaki camlara asılı "Açık" levhası: kapı açılmaya başlayınca solup kaybolur.
	if k < 0.2:
		var a := 1.0 - k / 0.2
		var levha := Rect2(yer.get_center().x - 24, yer.position.y + 30, 48, 20)
		var ip := Vector2(yer.get_center().x, yer.position.y + 18)
		_t.draw_line(ip, levha.position + Vector2(6, 0), Color(KONTUR, a), 1.0)
		_t.draw_line(ip, levha.position + Vector2(levha.size.x - 6, 0), Color(KONTUR, a), 1.0)
		_t.draw_rect(levha, Color(KIRMIZI, a))
		_t.draw_rect(levha, Color(KONTUR, a), false, 1.0)
		_t.draw_string(Tema.LOGO_YAZISI, Vector2(levha.position.x, levha.position.y + 15), tr("Açık"),
				HORIZONTAL_ALIGNMENT_CENTER, levha.size.x, 13, Color(KREM, a))


func _kaldirim() -> void:
	_t.draw_rect(Rect2(0, ZEMIN_Y, size.x, size.y - ZEMIN_Y), KALDIRIM)
	_t.draw_line(Vector2(0, ZEMIN_Y), Vector2(size.x, ZEMIN_Y), KALDIRIM.darkened(0.3), 2.0)
	for x in range(30, int(size.x), 90):
		_t.draw_line(Vector2(x, ZEMIN_Y), Vector2(x - 10, size.y), KALDIRIM.darkened(0.15), 1.0)
