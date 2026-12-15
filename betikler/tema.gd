extends RefCounted
## Renk paleti ve menülerin görünümü (düğmeler, pencereler). Bütün ekranlar buradan alır.
## Yazı tipleri varliklar/yazitipleri'nde (OFL lisanslı): yazıların hepsi Baloo 2 (başlık ve
## düğmelerde en kalın hâli), dükkânın tabelasında Lilita One.

# Renkler: belgeler/TASARIM.md > Renk Paleti
const ARKA_PLAN := Color("2b1d16")
const DUVAR := Color("4a3428")
const KIRMIZI := Color("c8102e")
const UN_BEYAZI := Color("f5f0e6")
const PEYNIR_SARISI := Color("ffd23f")
const FESLEGEN_YESILI := Color("2e8b3a")
const KONTUR := Color("2b1d16")

const YAZI_BOYU := 10
const BASLIK_BOYU := 20

## Lilita One'da ş, ğ ve İ yok: yalnızca bu harflerin geçmediği tabela yazılarında kullanılır.
const LOGO_YAZISI := preload("res://varliklar/yazitipleri/LilitaOne-Regular.ttf")
const _BALOO := preload("res://varliklar/yazitipleri/Baloo2.ttf")
const METIN_KALINLIGI := 600
const BASLIK_KALINLIGI := 800
static var _yazilar := {}  # kalınlık -> FontVariation


## Baloo 2 (değişken kalınlıklı yazı tipi) istenen kalınlıkta.
static func baloo(kalinlik: int) -> Font:
	if not _yazilar.has(kalinlik):
		var f := FontVariation.new()
		f.base_font = _BALOO
		f.variation_opentype = {TextServerManager.get_primary_interface().name_to_tag("wght"): kalinlik}
		_yazilar[kalinlik] = f
	return _yazilar[kalinlik]


static func metin_yazisi() -> Font:
	return baloo(METIN_KALINLIGI)


static func baslik_yazisi() -> Font:
	return baloo(BASLIK_KALINLIGI)


static func olustur() -> Theme:
	var t := Theme.new()
	t.default_font = metin_yazisi()
	t.default_font_size = YAZI_BOYU
	t.set_font("font", "Button", baslik_yazisi())
	t.set_font_size("font_size", "Button", 12)

	t.set_stylebox("normal", "Button", _kutu(UN_BEYAZI, DUVAR))
	t.set_stylebox("hover", "Button", _kutu(PEYNIR_SARISI, DUVAR))
	t.set_stylebox("pressed", "Button", _kutu(PEYNIR_SARISI.darkened(0.2), DUVAR))
	t.set_stylebox("disabled", "Button", _kutu(Color("8a7d70"), DUVAR))
	var odak := _kutu(Color.TRANSPARENT, KIRMIZI)
	odak.draw_center = false
	t.set_stylebox("focus", "Button", odak)
	for ad in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color",
			"font_hover_pressed_color"]:
		t.set_color(ad, "Button", KONTUR)
	t.set_color("font_disabled_color", "Button", Color("4a3f36"))

	# Kaydıraçlar (ayarlar ekranı): koyu oluk, sarı dolu kısım.
	var oluk := _kutu(DUVAR.darkened(0.3), DUVAR, 0)
	oluk.content_margin_top = 3
	oluk.content_margin_bottom = 3
	t.set_stylebox("slider", "HSlider", oluk)
	var dolu := _kutu(PEYNIR_SARISI, DUVAR, 0)
	dolu.content_margin_top = 3
	dolu.content_margin_bottom = 3
	t.set_stylebox("grabber_area", "HSlider", dolu)
	t.set_stylebox("grabber_area_highlight", "HSlider", dolu)

	t.set_color("font_color", "Label", UN_BEYAZI)
	t.set_stylebox("panel", "PanelContainer", _kutu(UN_BEYAZI, DUVAR, 10))
	return t


static func _kutu(ic: Color, kenar: Color, bosluk := 4) -> StyleBoxFlat:
	var k := StyleBoxFlat.new()
	k.bg_color = ic
	k.border_color = kenar
	k.set_border_width_all(2)
	k.content_margin_left = bosluk + 4
	k.content_margin_right = bosluk + 4
	k.content_margin_top = bosluk
	k.content_margin_bottom = bosluk
	return k


## Dokunmatik ekranda (telefon, tablet) küçük düğmelerin en az yüksekliği, ekran pikseliyle (480x270).
## Telefon yatayken bu yaklaşık 45 nokta eder: parmak rahat sığar.
const PARMAK_BOYU := 38.0
## Telefonda bir pencere (duraklatma, bölüm sonu) ekrana sığmazsa düğmeleri en fazla bu kadar kısalır.
const PARMAK_EN_AZ := 26.0


## Oyun dokunmatik bir ekranda mı (telefon, tablet)?
static func dokunmatik() -> bool:
	return DisplayServer.is_touchscreen_available()


## Dokunmatik ekranda düğmeyi parmağa göre büyütür: en az PARMAK_BOYU yüksekliğinde, yazısı en az
## yazi_boyu, yanlarında da biraz boşluk. Bilgisayarda bir şey değiştirmez. Düğmenin yerini
## boyutu belli olduktan sonra (get_combined_minimum_size ile) hesaplayın.
static func parmaga_gore(d: Button, yazi_boyu := 11, boy := PARMAK_BOYU) -> void:
	if not dokunmatik():
		return
	d.custom_minimum_size = Vector2(maxf(d.custom_minimum_size.x, boy * 1.6), maxf(d.custom_minimum_size.y, boy))
	var simdiki := d.get_theme_font_size("font_size")
	if simdiki < yazi_boyu:
		d.add_theme_font_size_override("font_size", yazi_boyu)


static func dugme(metin: String, tiklaninca: Callable) -> Button:
	var d := Button.new()
	d.text = metin
	d.pressed.connect(tiklaninca)
	return d


## Ekranın asıl düğmesi (Oyna, Devam et): domates kırmızısı, krem yazılı.
static func birincil_yap(d: Button) -> void:
	d.add_theme_stylebox_override("normal", _kutu(KIRMIZI, KONTUR))
	d.add_theme_stylebox_override("hover", _kutu(KIRMIZI.lightened(0.12), KONTUR))
	d.add_theme_stylebox_override("pressed", _kutu(KIRMIZI.darkened(0.2), KONTUR))
	for ad in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color",
			"font_hover_pressed_color"]:
		d.add_theme_color_override(ad, UN_BEYAZI)


static func yazi(metin: String, renk := UN_BEYAZI, boy := YAZI_BOYU, baslik := false) -> Label:
	var y := Label.new()
	y.text = metin
	if baslik:
		y.add_theme_font_override("font", baslik_yazisi())
	y.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	y.add_theme_color_override("font_color", renk)
	y.add_theme_font_size_override("font_size", boy)
	return y


## Ekranın ortasında, arkası karartılmış bir pencere. Perdeyi döndürür; içerik perde.get_meta("icerik")
## altındaki dikey kutuya eklenir. Perde ekranı kapladığı için arkadaki tıklamaları da keser.
static func pencere(karartma := 0.55) -> ColorRect:
	var perde := ColorRect.new()
	perde.color = Color(0, 0, 0, karartma)
	perde.set_anchors_preset(Control.PRESET_FULL_RECT)
	var orta := CenterContainer.new()
	orta.set_anchors_preset(Control.PRESET_FULL_RECT)
	perde.add_child(orta)
	var panel := PanelContainer.new()
	orta.add_child(panel)
	var icerik := VBoxContainer.new()
	icerik.add_theme_constant_override("separation", 6)
	panel.add_child(icerik)
	perde.set_meta("icerik", icerik)
	# Telefonda içindeki düğmeler parmak boyunda: pencere açılınca (ya da içi doldurulup ağaca girince)
	# büyütülür.
	if dokunmatik():
		perde.visibility_changed.connect(func():
			if perde.visible:
				pencereyi_parmaga_gore(panel))
		perde.tree_entered.connect(func(): (func(): pencereyi_parmaga_gore(panel)).call_deferred())
	return perde


## Penceredeki bütün düğmeleri parmak boyuna büyütür; pencere ekrana (270) sığmazsa düğmeleri eşit
## kısaltır (en az PARMAK_EN_AZ).
static func pencereyi_parmaga_gore(panel: Control, en_fazla := 262.0) -> void:
	if not is_instance_valid(panel) or not panel.is_inside_tree():
		return
	var dugmeler: Array[Button] = []
	var satirlar := {}
	for d in panel.find_children("*", "Button", true, false):
		var b := d as Button
		if b.custom_minimum_size.y > PARMAK_BOYU or not b.visible:
			continue
		dugmeler.append(b)
		satirlar[b.get_parent() if b.get_parent() is HBoxContainer else b] = true
		if b.get_theme_font_size("font_size") < 12:
			b.add_theme_font_size_override("font_size", 12)
	if dugmeler.is_empty():
		return
	var boy := PARMAK_BOYU
	for d in dugmeler:
		d.custom_minimum_size.y = boy
	var fazla := panel.get_combined_minimum_size().y - en_fazla
	if fazla > 0:
		boy = maxf(PARMAK_EN_AZ, PARMAK_BOYU - ceilf(fazla / satirlar.size()))
		for d in dugmeler:
			d.custom_minimum_size.y = boy
