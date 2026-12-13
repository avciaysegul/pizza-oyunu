extends RefCounted
## Renk paleti ve menülerin görünümü (düğmeler, pencereler). Bütün ekranlar buradan alır.
## Kenney Pixel UI Pack gelince düğme kutuları buradan değiştirilecek.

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


static func olustur() -> Theme:
	var t := Theme.new()
	t.default_font_size = YAZI_BOYU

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


static func dugme(metin: String, tiklaninca: Callable) -> Button:
	var d := Button.new()
	d.text = metin
	d.pressed.connect(tiklaninca)
	return d


static func yazi(metin: String, renk := UN_BEYAZI, boy := YAZI_BOYU) -> Label:
	var y := Label.new()
	y.text = metin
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
	return perde
