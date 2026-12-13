extends Control
## Ayarlar ekranı: müzik ve efekt sesi, tam ekran. Değişiklik hemen duyulur ya da görülür;
## ekrandan çıkarken (Geri ya da Esc) dosyaya kaydedilir.

const Tema := preload("res://betikler/tema.gd")


func _ready() -> void:
	theme = Tema.olustur()
	set_anchors_preset(Control.PRESET_FULL_RECT)

	var arka := ColorRect.new()
	arka.color = Tema.ARKA_PLAN
	arka.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(arka)

	var orta := CenterContainer.new()
	orta.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(orta)
	var kutu := VBoxContainer.new()
	kutu.add_theme_constant_override("separation", 8)
	orta.add_child(kutu)

	kutu.add_child(Tema.yazi("Ayarlar", Tema.PEYNIR_SARISI, Tema.BASLIK_BOYU))
	var ayarlar = Ses.ayarlar
	var muzik := _kaydirac(kutu, "Müzik", ayarlar.muzik, func(deger: float):
		Ses.ayarlar.muzik = deger
		Ses.uygula())
	_kaydirac(kutu, "Efektler", ayarlar.efekt, func(deger: float):
		Ses.ayarlar.efekt = deger
		Ses.uygula()
		Ses.cal("itme"))  # ne kadar yüksek olduğu duyulsun
	# Web sürümünde tam ekranı tarayıcı yönetir.
	if not OS.has_feature("web"):
		var tam := CheckButton.new()
		tam.text = "Tam ekran"
		tam.button_pressed = ayarlar.tam_ekran
		# Düğme kutusu beyaz olduğu için yazı koyu.
		for ad in ["font_color", "font_hover_color", "font_focus_color", "font_pressed_color",
				"font_hover_pressed_color"]:
			tam.add_theme_color_override(ad, Tema.KONTUR)
		tam.toggled.connect(func(acik: bool):
			Ses.ayarlar.tam_ekran = acik
			Ses.uygula())
		kutu.add_child(tam)

	kutu.add_child(Control.new())  # boşluk
	var geri := Tema.dugme("Geri", _geri)
	geri.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	kutu.add_child(geri)
	muzik.grab_focus()


func _kaydirac(kutu: VBoxContainer, ad: String, deger: float, degisince: Callable) -> HSlider:
	var sira := HBoxContainer.new()
	sira.add_theme_constant_override("separation", 8)
	var yazi := Tema.yazi(ad)
	yazi.custom_minimum_size.x = 60
	yazi.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	sira.add_child(yazi)
	var k := HSlider.new()
	k.min_value = 0.0
	k.max_value = 1.0
	k.step = 0.1
	k.value = deger
	k.custom_minimum_size = Vector2(120, 16)
	k.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	k.value_changed.connect(degisince)
	sira.add_child(k)
	kutu.add_child(sira)
	return k


func _geri() -> void:
	Ses.ayarlar.kaydet()
	Genel.ekrana_git(Genel.ANA_MENU)


func _unhandled_input(olay: InputEvent) -> void:
	if olay.is_action_pressed("ui_cancel"):
		_geri()
