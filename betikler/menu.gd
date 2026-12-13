extends Control
## Ana menü: oyunun adı, Oyna, Ayarlar ve Çıkış. Fare ya da ok tuşları + Enter ile kullanılır.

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

	kutu.add_child(Tema.yazi("Pizza Oyunu", Tema.PEYNIR_SARISI, Tema.BASLIK_BOYU))
	kutu.add_child(Tema.yazi("Malzemeleri hamura it, pizzayı fırına götür", Tema.UN_BEYAZI.darkened(0.3)))
	kutu.add_child(Control.new())  # boşluk

	var oyna := Tema.dugme("Oyna", func(): Genel.ekrana_git(Genel.BOLUM_SECME))
	kutu.add_child(oyna)
	kutu.add_child(Tema.dugme("Ayarlar", func(): Genel.ekrana_git(Genel.AYARLAR)))
	# Web sürümünde oyunu kapatmak tarayıcı sekmesinin işi.
	if not OS.has_feature("web"):
		kutu.add_child(Tema.dugme("Çıkış", func(): get_tree().quit()))
	oyna.grab_focus()
