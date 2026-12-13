extends Control
## Bölüm seçme ekranı: mutfaklara göre bölümler, kilitli olanlar ve her bölümdeki en iyi hamle.
## Esc ya da Geri ile ana menüye dönülür.

const Tema := preload("res://betikler/tema.gd")
const Bolumler := preload("res://betikler/bolumler.gd")

var _dugmeler := {}  # bölüm no -> Button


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
	kutu.add_theme_constant_override("separation", 6)
	orta.add_child(kutu)

	kutu.add_child(Tema.yazi("Bölüm Seç", Tema.PEYNIR_SARISI, Tema.BASLIK_BOYU))

	var ilerleme = Genel.ilerleme
	var mutfak := 0
	var sira: HBoxContainer
	for no in range(1, Bolumler.sayi() + 1):
		var bolum: Dictionary = Bolumler.LISTE[no - 1]
		if bolum["mutfak"] != mutfak:
			mutfak = bolum["mutfak"]
			var ad: String = Bolumler.MUTFAKLAR[mutfak - 1]
			kutu.add_child(Tema.yazi("%d. %s" % [mutfak, ad], Tema.UN_BEYAZI.darkened(0.2)))
			sira = HBoxContainer.new()
			sira.alignment = BoxContainer.ALIGNMENT_CENTER
			sira.add_theme_constant_override("separation", 6)
			kutu.add_child(sira)
		var d := Tema.dugme(_dugme_yazisi(no), _oyna.bind(no))
		d.custom_minimum_size = Vector2(52, 34)
		d.disabled = not ilerleme.acik_mi(no)
		sira.add_child(d)
		_dugmeler[no] = d

	kutu.add_child(Control.new())  # boşluk
	var geri := Tema.dugme("Geri", _geri)
	geri.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	kutu.add_child(geri)

	# Odak: son oynanan bölüm açıksa o, değilse açık olan son bölüm.
	var odak: int = Genel.secili_bolum
	if not ilerleme.acik_mi(odak):
		odak = ilerleme.son_acik(Bolumler.sayi())
	_dugmeler[odak].grab_focus()


func _dugme_yazisi(no: int) -> String:
	var ilerleme = Genel.ilerleme
	if not ilerleme.acik_mi(no):
		return "%d\nkilitli" % no
	if ilerleme.bitti_mi(no):
		return "%d\n%d hamle" % [no, ilerleme.en_iyi(no)]
	return "%d\n" % no


func _oyna(no: int) -> void:
	Genel.secili_bolum = no
	Genel.ekrana_git(Genel.OYUN)


func _geri() -> void:
	Genel.ekrana_git(Genel.ANA_MENU)


func _unhandled_input(olay: InputEvent) -> void:
	if olay.is_action_pressed("ui_cancel"):
		_geri()
