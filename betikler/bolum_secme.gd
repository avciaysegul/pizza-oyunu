extends Control
## Bölüm seçme ekranı: masada açık duran, deri kapaklı bir pizzacı menüsü. Her sayfa bir mutfak (8 bölümlük mutfaklar
## karşılıklı iki sayfa), her satır bir
## bölüm: pizzanın adı, tarifteki malzemelerin resimleri, bölümdeki araçların ve engellerin
## resimleri (rende, kedi...). Sağda biten bölümlerin yıldızları ve en iyi hamlesi; sıradaki bölümde "Şefin
## önerisi" etiketi; kilitli bölümlerde "Bugün yok" damgası. Menü iki sayfa birden gösterir; altında
## öbür sayfaların kalınlığı, ortada sırta doğru gölge, kapağın köşesinde pizzacının mum mührü.
## Sayfalar alttaki oklarla ya da sol/sağ ok tuşlarıyla çevrilir; çevrilen yaprak sırtın üstünden
## öbür yana kıvrılarak geçer. Esc ya da Ana menü: geri.

const Tema := preload("res://betikler/tema.gd")
const Bolumler := preload("res://betikler/bolumler.gd")
const Yildizlar := preload("res://betikler/yildizlar.gd")
const Istatistik := preload("res://betikler/istatistik.gd")
const Basarimlar := preload("res://betikler/basarimlar.gd")
const Kaydirma := preload("res://betikler/kaydirma.gd")

const MASA := Color("7a1020")
const KAGIT := Color("fbf4e4")
const YALDIZ := Color("c9a96e")
const YESIL := Color("1f5a33")
const SOLUK := Color("9a8c7c")
const KIRMIZI := Tema.KIRMIZI

const KAPAK := Color("24402e")  # yeşil deri kapak
const MUHUR := Color("a3141f")  # kırmızı mum

const KART := Rect2(22, 30, 436, 222)
const UST_DUGME_BOYU := 27.0  # telefonda üstteki düğmeler: kitabın (y 30) üstünde biter, ona binmez
const ALT_SERIT := 16.0  # kapağın sayfaların altında kalan kısmı: sayfa numarası ve oklar burada
const SATIR_BOYU := 33.0
## Bir sayfaya en çok bu kadar bölüm sığar; daha çok bölümü olan mutfak karşı sayfaya (ya da sonraki
## yaprağa) devam eder: 8 bölümlük mutfaklar kitabın iki sayfasını birlikte kaplar.
const SAYFA_BASINA := 5
const CEVIRME_SURESI := 0.38

var _yaprak := 0  # gösterilen sayfa çifti: 0 -> 1. ve 2. sayfa (1. ve 2. mutfak)
var _yaprak_sayisi := 1
var _sayfalar: Array[Control] = []  # soldan sağa: çift sıradakiler sol, tekler sağ sayfa
var _sayfa_no := {}  # bölüm no -> içinde bulunduğu sayfanın sırası (0'dan)
var _satirlar := {}  # bölüm no -> MenuSatiri
var _toplam_metni := ""
var _kaydirma := Kaydirma.new()
var _istatistik: ColorRect  # yıldız toplamına basınca açılan istatistik penceresi
var _onceki: Button
var _sonraki: Button
var _ust: Control  # çevrilen yaprak ve mühür, satırların önünde çizilir
var _cevirme := -1.0  # 0..1 çevrilirken; -1: durgun
var _cevirme_yonu := 1


func _ready() -> void:
	theme = Tema.olustur()
	set_anchors_preset(Control.PRESET_FULL_RECT)

	for sayfa in sayfalara_bol():
		_sayfalar.append(_sayfa_olustur(sayfa, _sayfalar.size()))
	_yaprak_sayisi = ceili(_sayfalar.size() / 2.0)

	var geri := Tema.dugme(tr("Ana menü"), _geri)
	geri.position = Vector2(KART.position.x - 6, 0 if Tema.dokunmatik() else 2)
	geri.focus_mode = Control.FOCUS_NONE
	geri.add_theme_font_size_override("font_size", 9)
	Tema.parmaga_gore(geri, 11, UST_DUGME_BOYU)
	add_child(geri)
	# Sipariş tahtası: üstte ortada, kırmızı (müşteriler bekliyor).
	var siparisler := Tema.dugme(tr("Siparişler"), func(): Genel.tahtaya_git(Genel.BOLUM_SECME))
	Tema.birincil_yap(siparisler)
	siparisler.focus_mode = Control.FOCUS_NONE
	siparisler.add_theme_font_size_override("font_size", 9)
	add_child(siparisler)
	# Günün Pizzası: Siparişler'in yanında, peynir sarısı; bugün bittiyse yanında rekor.
	var bugun_rekor: int = Genel.en_iyi(Bolumler.GUNLUK_NO)
	var gunluk := Tema.dugme(tr("Günün Pizzası") + ("  ✓ %d" % bugun_rekor if bugun_rekor > 0 else ""),
			Genel.gunun_pizzasi)
	gunluk.focus_mode = Control.FOCUS_NONE
	gunluk.add_theme_font_size_override("font_size", 9)
	gunluk.tooltip_text = tr("Her gün yeni, kısa bir bölüm: %s") % tr(Bolumler.Gunluk.bolum()["ad"])
	var seri := Bolumler.Gunluk.seri(Genel.ilerleme.gunluk, Bolumler.Gunluk.bugun())
	if seri > 0:
		gunluk.tooltip_text += "\n" + tr("Seri: %d gün üst üste!") % seri
	for durum in ["normal", "hover", "pressed"]:
		var kutu := (gunluk.get_theme_stylebox(durum) as StyleBoxFlat).duplicate() as StyleBoxFlat
		kutu.bg_color = Tema.PEYNIR_SARISI.lightened(0.15 if durum == "hover" else 0.0)
		kutu.border_color = Tema.KONTUR
		kutu.set_border_width_all(2)
		gunluk.add_theme_stylebox_override(durum, kutu)
	add_child(gunluk)
	# Bölüm düzenleyici: oyuncu kendi mutfağını kurar.
	var atolye := Tema.dugme(tr("Mutfağını kur"), func(): Genel.ekrana_git(Genel.DUZENLEYICI))
	atolye.focus_mode = Control.FOCUS_NONE
	atolye.add_theme_font_size_override("font_size", 9)
	atolye.tooltip_text = tr("Kendi bölümünü çiz, pişir, arkadaşına gönder")
	add_child(atolye)
	var x := 0.0
	var dugmeler: Array[Button] = [siparisler, gunluk, atolye]
	for d in dugmeler:
		Tema.parmaga_gore(d, 11, UST_DUGME_BOYU)  # yazı az büyür: üçü yan yana sığsın
	for d in dugmeler:
		x += d.get_combined_minimum_size().x + 6
	x = (get_viewport_rect().size.x - x + 6) / 2
	for d in dugmeler:
		d.position = Vector2(x, 0 if Tema.dokunmatik() else 2)
		x += d.get_combined_minimum_size().x + 6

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
	# Yıldız toplamına basınca oynanış istatistikleri açılır.
	var ist_dugme := Button.new()
	ist_dugme.flat = true
	ist_dugme.focus_mode = Control.FOCUS_NONE
	ist_dugme.tooltip_text = tr("İstatistiklerin")
	ist_dugme.position = Vector2(KART.end.x - 96, 0)
	ist_dugme.size = Vector2(100, 26)  # yazıdan büyük: parmakla rahat basılsın
	ist_dugme.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	ist_dugme.pressed.connect(_istatistikleri_ac)
	add_child(ist_dugme)
	_istatistik = Tema.pencere()
	_istatistik.hide()
	add_child(_istatistik)

	_odak_sirasini_kur()

	_ust = Control.new()
	_ust.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ust.set_anchors_preset(Control.PRESET_FULL_RECT)
	_ust.draw.connect(_ustu_ciz)
	add_child(_ust)

	# Oklar şeritteki yazıdan büyük: parmakla rahat basılsın. Yazı şeridin ortasında kalır, basılan alan
	# yukarı ve aşağı taşar (görünmez).
	_onceki = _ok_dugmesi(tr("◀ önceki sayfa"), -1)
	_sonraki = _ok_dugmesi(tr("sonraki sayfa ▶"), 1)
	for ok: Button in [_onceki, _sonraki]:
		ok.size = ok.get_combined_minimum_size() + Vector2(10, 0)
		ok.size.y = 26
	var ok_y := KART.end.y + ALT_SERIT / 2 + 2 - _onceki.size.y / 2
	_onceki.position = Vector2(KART.position.x - 5, ok_y)
	_sonraki.position = Vector2(KART.end.x + 5 - _sonraki.size.x, ok_y)

	# Açılışta son oynanan bölüm (açıksa) ya da açık olan son bölüm seçili gelir.
	var odak: int = Genel.secili_bolum
	if odak < 1 or odak > Bolumler.sayi() or not Genel.ilerleme.acik_mi(odak):
		odak = Genel.ilerleme.son_acik(Bolumler.sayi())
	_yapragi_goster(_sayfa_no[odak] / 2)
	_satirlar[odak].grab_focus()


func _ok_dugmesi(metin: String, yon: int) -> Button:
	var d := Button.new()
	d.text = metin
	d.flat = true
	var bos := StyleBoxEmpty.new()  # şeride sığsın: iç boşluk yok
	for durum in ["normal", "hover", "pressed", "focus", "hover_pressed"]:
		d.add_theme_stylebox_override(durum, bos)
	d.focus_mode = Control.FOCUS_NONE
	d.add_theme_font_override("font", Tema.metin_yazisi())
	d.add_theme_font_size_override("font_size", 9)
	for ad in ["font_color", "font_focus_color", "font_pressed_color"]:
		d.add_theme_color_override(ad, YALDIZ)  # kapağın derisinde yaldız
	d.add_theme_color_override("font_hover_color", Tema.PEYNIR_SARISI)
	d.pressed.connect(func(): _cevir(yon))
	add_child(d)
	return d


## Bölümleri sayfalara böler: her mutfak yeni bir sayfada başlar; SAYFA_BASINA'dan çok bölümü olan
## mutfak eşit iki (ya da daha çok) sayfaya yayılır. Her sayfa bölüm numaralarının bir dizisi.
static func sayfalara_bol() -> Array:
	var mutfaklar := {}  # mutfak -> bölüm numaraları
	for no in range(1, Bolumler.sayi() + 1):
		var m: int = Bolumler.LISTE[no - 1]["mutfak"]
		if not mutfaklar.has(m):
			mutfaklar[m] = []
		mutfaklar[m].append(no)
	var sayfalar := []
	for m in mutfaklar:
		var nolar: Array = mutfaklar[m]
		var parca := ceili(nolar.size() / float(SAYFA_BASINA))
		var boy := ceili(nolar.size() / float(parca))
		for i in parca:
			sayfalar.append(nolar.slice(i * boy, (i + 1) * boy))
	return sayfalar


func _sayfa_olustur(nolar: Array, sira: int) -> Control:
	var mutfak: int = Bolumler.LISTE[nolar[0] - 1]["mutfak"]
	var sayfa := Control.new()
	var yari := KART.size.x / 2
	sayfa.position = KART.position + Vector2(0.0 if sira % 2 == 0 else yari, 0.0)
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
	var boy := 8
	while boy > 6 and Tema.metin_yazisi().get_string_size(not_yazisi.text, HORIZONTAL_ALIGNMENT_LEFT, -1, boy).x > yari - 34:
		boy -= 1  # uzun not sayfaya sığsın
	not_yazisi.add_theme_font_size_override("font_size", boy)
	sayfa.add_child(not_yazisi)
	var y := 42.0
	for no in nolar:
		_sayfa_no[no] = sira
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
	var sayfa_satirlari := {}  # sayfa sırası -> açık satırlar, sırayla
	for no in _satirlar:
		var satir: MenuSatiri = _satirlar[no]
		if not satir.disabled:
			var sira: int = _sayfa_no[no]
			if not sayfa_satirlari.has(sira):
				sayfa_satirlari[sira] = []
			sayfa_satirlari[sira].append(satir)
	for sira in sayfa_satirlari:
		var satirlar: Array = sayfa_satirlari[sira]
		var karsi: Array = sayfa_satirlari.get(sira + 1 if sira % 2 == 0 else sira - 1, [])
		for i in satirlar.size():
			var satir: MenuSatiri = satirlar[i]
			satir.focus_neighbor_top = satir.get_path_to(satirlar[i - 1])
			satir.focus_neighbor_bottom = satir.get_path_to(satirlar[(i + 1) % satirlar.size()])
			var yan: NodePath = satir.get_path_to(karsi[mini(i, karsi.size() - 1)]) if karsi else satir.get_path_to(satir)
			if sira % 2 == 0:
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
	_cevirme = 0.0
	_cevirme_yonu = yon
	var hedef := yeni * 2 + (1 if sag_sayfa else 0)
	if hedef >= _sayfalar.size():
		hedef = yeni * 2
	var ilk_acik: MenuSatiri = null
	for no in _satirlar:
		var satir: MenuSatiri = _satirlar[no]
		if satir.is_visible_in_tree() and not satir.disabled:
			if _sayfa_no[no] == hedef:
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
	if _istatistik.visible:
		_istatistik.hide()
		return
	Genel.ekrana_git(Genel.ANA_MENU)


## Başarımlar: kazanılanlar renkli kupayla ve tarihiyle, kazanılmayanlar soluk.
func _basarimlari_ac() -> void:
	var icerik: VBoxContainer = _istatistik.get_meta("icerik")
	for eski in icerik.get_children():
		icerik.remove_child(eski)
		eski.queue_free()
	var kazanilan: Dictionary = Genel.ilerleme.basarimlar
	icerik.add_child(Tema.yazi(tr("Başarımlar: %d / %d") % [kazanilan.size(), Basarimlar.LISTE.size()],
			Tema.KIRMIZI, 14, true))
	var izgara := GridContainer.new()
	izgara.columns = 2
	izgara.add_theme_constant_override("h_separation", 10)
	izgara.add_theme_constant_override("v_separation", 1)
	for b in Basarimlar.LISTE:
		var var_mi: bool = kazanilan.has(b["id"])
		var satir := HBoxContainer.new()
		satir.add_theme_constant_override("separation", 4)
		satir.custom_minimum_size.x = 150
		var kupa := Control.new()
		kupa.custom_minimum_size = Vector2(12, 16)
		kupa.draw.connect(func(): _kupa_ciz(kupa, var_mi))
		satir.add_child(kupa)
		var yazilar := VBoxContainer.new()
		yazilar.add_theme_constant_override("separation", -4)
		var ad := Tema.yazi(tr(b["ad"]), Tema.KONTUR if var_mi else SOLUK, 9, true)
		ad.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		yazilar.add_child(ad)
		var aciklama := Tema.yazi(tr(b["aciklama"]), Tema.KONTUR if var_mi else SOLUK, 7)
		aciklama.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		yazilar.add_child(aciklama)
		satir.add_child(yazilar)
		if var_mi:
			satir.tooltip_text = tr("Kazanıldı: %s") % kazanilan[b["id"]]
		izgara.add_child(satir)
	icerik.add_child(izgara)
	var sira := HBoxContainer.new()
	sira.alignment = BoxContainer.ALIGNMENT_CENTER
	sira.add_theme_constant_override("separation", 6)
	var geri := Tema.dugme(tr("İstatistikler"), _istatistikleri_ac)
	var kapat := Tema.dugme(tr("Kapat"), func(): _istatistik.hide())
	Tema.birincil_yap(kapat)
	for d: Button in [geri, kapat]:
		d.add_theme_font_size_override("font_size", 9)
		sira.add_child(d)
	icerik.add_child(sira)
	kapat.grab_focus()


func _kupa_ciz(yer: Control, var_mi: bool) -> void:
	var altin := Color("e0a82e") if var_mi else Color("cfc4b4")
	var kontur := Tema.KONTUR if var_mi else SOLUK
	var govde := PackedVector2Array([Vector2(2, 3), Vector2(10, 3), Vector2(9, 8), Vector2(6, 10), Vector2(3, 8)])
	yer.draw_colored_polygon(govde, altin)
	yer.draw_polyline(govde + PackedVector2Array([govde[0]]), kontur, 1.0)
	yer.draw_rect(Rect2(5, 10, 2, 3), kontur)
	yer.draw_rect(Rect2(3, 13, 6, 2), kontur)


## Oynanış istatistikleri: toplamlar, en çok uğraştıran bölümler, CSV olarak kopyalama.
func _istatistikleri_ac() -> void:
	var icerik: VBoxContainer = _istatistik.get_meta("icerik")
	for eski in icerik.get_children():
		icerik.remove_child(eski)
		eski.queue_free()
	icerik.add_theme_constant_override("separation", 3)
	var ilerleme = Genel.ilerleme
	var t := Istatistik.toplam(ilerleme)
	icerik.add_child(Tema.yazi(tr("İstatistiklerin"), Tema.KIRMIZI, 15, true))
	for satir in [
		tr("Oynanan süre: %s") % Istatistik.sure_metni(t["sure"]),
		tr("Biten bölüm: %d / %d") % [t["biten"], Bolumler.sayi()],
		tr("Deneme: %d   Geri alma: %d   İpucu: %d") % [t["deneme"], t["geri"], t["ipucu"]],
	]:
		icerik.add_child(Tema.yazi(satir, Tema.KONTUR, 10))
	var zorlar := Istatistik.en_zorlar(ilerleme)
	if not zorlar.is_empty():
		icerik.add_child(Tema.yazi(tr("En çok uğraştıranlar:"), Tema.KONTUR, 10, true))
		for no in zorlar:
			var i: Dictionary = ilerleme.istatistigi(no)
			icerik.add_child(Tema.yazi("%d. %s: %s, %d %s" % [no, Bolumler.bolum_adi(no),
					Istatistik.sure_metni(i["sure"]), i["deneme"], tr("deneme")], Tema.KONTUR, 9))
	icerik.add_child(Tema.yazi(tr("Bu sayılar yalnızca bu cihazdaki kayıtta durur."), Tema.KONTUR.lightened(0.4), 8))
	var sira := HBoxContainer.new()
	sira.alignment = BoxContainer.ALIGNMENT_CENTER
	sira.add_theme_constant_override("separation", 6)
	var basarim := Tema.dugme(tr("Başarımlar: %d / %d") % [Genel.ilerleme.basarimlar.size(), Basarimlar.LISTE.size()],
			_basarimlari_ac)
	var kopyala := Tema.dugme(tr("CSV olarak kopyala"), func(): pass)
	kopyala.pressed.connect(func():
		DisplayServer.clipboard_set(Istatistik.csv(ilerleme))
		kopyala.text = tr("Kopyalandı!")
		Ses.cal("tik"))
	var kapat := Tema.dugme(tr("Kapat"), func(): _istatistik.hide())
	Tema.birincil_yap(kapat)
	for d: Button in [basarim, kopyala, kapat]:
		d.add_theme_font_size_override("font_size", 9)
		sira.add_child(d)
	icerik.add_child(sira)
	_istatistik.show()
	kapat.grab_focus()


## Sol sayfada sola, sağ sayfada (ya da tek sayfalı yaprakta) sağa basınca sayfa çevrilir.
## Telefonda parmakla sola ya da sağa kaydırınca da çevrilir; kaydırılan satır seçilmez.
func _input(olay: InputEvent) -> void:
	if not _istatistik.visible:
		var kayma := _kaydirma.olay(olay, get_viewport())
		if kayma != 0:
			_cevir.call_deferred(kayma, kayma < 0)
			return
	var odak := get_viewport().gui_get_focus_owner() as MenuSatiri
	if odak == null:  # açık bölümü olmayan sayfalarda seçili satır yok
		if olay.is_action_pressed("ui_right"):
			_cevir(1)
			get_viewport().set_input_as_handled()
		elif olay.is_action_pressed("ui_left"):
			_cevir(-1, true)
			get_viewport().set_input_as_handled()
		return
	var sira: int = _sayfa_no[odak.no]
	var sag_sayfada := sira % 2 == 1
	if olay.is_action_pressed("ui_right") and (sag_sayfada or sira == _sayfalar.size() - 1):
		_cevir(1)
		get_viewport().set_input_as_handled()
	elif olay.is_action_pressed("ui_left") and not sag_sayfada:
		_cevir(-1, true)
		get_viewport().set_input_as_handled()


func _unhandled_input(olay: InputEvent) -> void:
	if olay.is_action_pressed("ui_cancel"):
		_geri()


func _process(delta: float) -> void:
	if _cevirme >= 0.0:
		_cevirme += delta / CEVIRME_SURESI
		if _cevirme >= 1.0:
			_cevirme = -1.0
		_ust.queue_redraw()


## Sayfanın kâğıdı: sırta doğru hafifçe çöker (sol: -1, sağ: 1).
func _sayfa_kagidi(yan: int) -> PackedVector2Array:
	var orta := KART.get_center().x
	var dis := KART.position.x if yan < 0 else KART.end.x
	return PackedVector2Array([Vector2(dis, KART.position.y), Vector2(orta, KART.position.y + 4),
			Vector2(orta, KART.end.y + 3), Vector2(dis, KART.end.y)])


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), MASA)
	for x in range(0, int(size.x), 12):  # masa örtüsünün dokusu
		draw_line(Vector2(x, 0), Vector2(x, size.y), MASA.darkened(0.08), 1.0)
	var orta := KART.get_center().x
	# Masadaki gölge ve deri kapak (dikişli kenarıyla)
	var kapak := KART.grow_individual(9, 5, 9, ALT_SERIT)
	draw_rect(Rect2(kapak.position + Vector2(3, 6), kapak.size), MASA.darkened(0.5))
	draw_rect(kapak, KAPAK)
	draw_rect(kapak.grow(-3), KAPAK.lightened(0.25), false, 0.6)
	draw_rect(kapak, Tema.KONTUR, false, 1.5)
	draw_rect(Rect2(orta - 5, kapak.position.y, 10, KART.end.y + 6 - kapak.position.y), KAPAK.darkened(0.3))  # sırt
	# Alttaki sayfaların kalınlığı: her yaprak biraz daha aşağıda ve dışarıda
	for i in range(5, 0, -1):
		for yan in [-1, 1]:
			var kagit := _sayfa_kagidi(yan)
			for k in kagit.size():
				var kay := Vector2(yan * i * 1.1 if k in [0, 3] else 0.0, i * 1.0)
				kagit[k] += kay
			draw_colored_polygon(kagit, KAGIT.darkened(0.05 + i * 0.03))
			draw_polyline(PackedVector2Array([kagit[0], kagit[3], kagit[2]]), Color(0.55, 0.47, 0.38, 0.6), 0.5)
	# Açık iki sayfa
	for yan in [-1, 1]:
		var kagit := _sayfa_kagidi(yan)
		draw_colored_polygon(kagit, KAGIT)
		draw_polyline(kagit + PackedVector2Array([kagit[0]]), Color(0.55, 0.47, 0.38, 0.8), 0.8)
		var ic := Rect2(KART.position.x + 6 if yan < 0 else orta + 8, KART.position.y + 8, KART.size.x / 2 - 14, KART.size.y - 14)
		draw_rect(ic, YALDIZ, false, 1.2)
		draw_rect(ic.grow(-3), YALDIZ, false, 0.5)
	# Sırta doğru koyulaşan gölge ve sayfaların kabarıklığı
	for i in 12:
		var a := 0.16 * pow(1.0 - i / 12.0, 2.0)
		draw_rect(Rect2(orta - i - 1, KART.position.y + 4, 1, KART.size.y - 1), Color(0.25, 0.15, 0.08, a))
		draw_rect(Rect2(orta + i, KART.position.y + 4, 1, KART.size.y - 1), Color(0.25, 0.15, 0.08, a))
	for yan in [-1, 1]:  # dış kenarlardaki ışık
		var x := KART.position.x + 1 if yan < 0 else KART.end.x - 4
		draw_rect(Rect2(x, KART.position.y + 1, 3, KART.size.y - 1), Color(1, 1, 1, 0.35))
	# Kıvrılmış alt köşeler: çevrilecek sayfa varsa
	if _yaprak < _yaprak_sayisi - 1:
		_kivrik_kose(Vector2(KART.end.x, KART.end.y), -1)
	if _yaprak > 0:
		_kivrik_kose(Vector2(KART.position.x, KART.end.y), 1)
	# Toplam yıldız sayısının yanındaki yıldız
	var yildiz := PackedVector2Array()
	var yazi_eni := Tema.baslik_yazisi().get_string_size(_toplam_metni, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x
	for i in 10:
		var r := 6.0 if i % 2 == 0 else 2.6
		yildiz.append(Vector2(KART.end.x - yazi_eni - 10, 12) + Vector2.from_angle(-PI / 2 + PI * i / 5.0) * r)
	draw_colored_polygon(yildiz, Tema.PEYNIR_SARISI)
	draw_polyline(yildiz + PackedVector2Array([yildiz[0]]), Tema.KONTUR, 1.0)
	if _yaprak_sayisi > 1:
		# Kapağın alt şeridinde, sayfaların altında ortada: hiçbir çizginin üstüne binmez
		draw_string(Tema.metin_yazisi(), Vector2(KART.position.x, KART.end.y + ALT_SERIT - 3),
				tr("sayfa %d / %d") % [_yaprak + 1, _yaprak_sayisi], HORIZONTAL_ALIGNMENT_CENTER, KART.size.x, 8, YALDIZ)


## Sayfanın alt köşesi hafifçe kalkmış: altında gölge, arkası biraz koyu (yon: köşeden içeri).
func _kivrik_kose(kose: Vector2, yon: int) -> void:
	var b := 13.0
	draw_colored_polygon(PackedVector2Array([kose, kose + Vector2(yon * b, 0), kose + Vector2(0, -b)]), MASA.darkened(0.2))
	var kivrim := PackedVector2Array([kose + Vector2(yon * b, 0), kose + Vector2(0, -b), kose + Vector2(yon * b * 0.85, -b * 0.85)])
	draw_colored_polygon(kivrim, KAGIT.darkened(0.12))
	draw_polyline(kivrim + PackedVector2Array([kivrim[0]]), Color(0.55, 0.47, 0.38, 0.9), 0.8)


## Satırların önünde: sayfa çevrilirken sırtın üstünden geçen yaprak ve kapağın köşesindeki mühür.
func _ustu_ciz() -> void:
	if _cevirme >= 0.0:
		var t := ease(_cevirme, -1.8)  # yavaş başlar, ortada hızlanır, yavaş iner
		var aci := PI * t
		var orta := KART.get_center().x
		var yari := KART.size.x / 2
		# Sağdan sola çevrilirken yaprağın dış kenarı sırtın üstünden geçer; okuyucuya yaklaştıkça büyür
		var x := orta + _cevirme_yonu * yari * cos(aci)
		var kalk := sin(aci)
		var ust := KART.position.y - kalk * 12.0
		var alt := KART.end.y + kalk * 6.0
		var yaprak := PackedVector2Array([Vector2(orta, KART.position.y + 4), Vector2(x, ust),
				Vector2(x, alt), Vector2(orta, KART.end.y + 3)])
		_ust.draw_colored_polygon(PackedVector2Array([yaprak[0] + Vector2(0, 4), yaprak[1] + Vector2(6 * _cevirme_yonu, 10),
				yaprak[2] + Vector2(6 * _cevirme_yonu, 4), yaprak[3]]), Color(0.2, 0.1, 0.05, 0.18 * kalk))
		var golge := absf(cos(aci))  # yaprak dikleştikçe koyulaşır
		_ust.draw_colored_polygon(yaprak, KAGIT.darkened(0.18 * (1.0 - golge)))
		for i in 7:  # yapraktaki yazıların silik izleri
			var f := 0.18 + i * 0.1
			var y1 := lerpf(ust, alt, f)
			_ust.draw_line(Vector2(lerpf(orta, x, 0.15), lerpf(KART.position.y, KART.end.y, f)),
					Vector2(lerpf(orta, x, 0.8), y1), Color(0.6, 0.53, 0.44, 0.35 * golge), 2.0)
		_ust.draw_polyline(yaprak + PackedVector2Array([yaprak[0]]), Color(0.55, 0.47, 0.38, 0.9), 1.0)
	_mum_muhur(Vector2(KART.end.x - 3, KART.position.y + 3))


## Pizzacının mührü: kırmızı mum, içinde taş fırının kemeri ve "TF".
func _mum_muhur(m: Vector2) -> void:
	var u := _ust
	var kenar := PackedVector2Array()
	for i in 22:  # mumun eğri büğrü kenarı
		var a := TAU * i / 22.0
		kenar.append(m + Vector2.from_angle(a) * (13.0 + sin(a * 5.0 + 1.3) * 0.9 + sin(a * 3.0) * 0.6))
	u.draw_colored_polygon(PackedVector2Array(Array(kenar).map(func(n): return n + Vector2(1.2, 2))), Color(0.2, 0.05, 0.03, 0.35))
	u.draw_colored_polygon(kenar, MUHUR)
	u.draw_polyline(kenar + PackedVector2Array([kenar[0]]), MUHUR.darkened(0.45), 1.0)
	u.draw_colored_polygon(PackedVector2Array([m + Vector2(-3, 12), m + Vector2(2, 12.5), m + Vector2(0, 17)]), MUHUR)  # damla
	u.draw_arc(m, 9.5, 0, TAU, 24, MUHUR.darkened(0.3), 1.4)
	u.draw_arc(m, 8.3, 0, TAU, 24, MUHUR.lightened(0.18), 0.7)
	var acik := MUHUR.lightened(0.35)
	u.draw_arc(m + Vector2(0, 4), 6.0, PI, TAU, 12, acik, 1.4)  # fırının kemeri
	u.draw_line(m + Vector2(-6, 4), m + Vector2(-6, 5.5), acik, 1.4)
	u.draw_line(m + Vector2(6, 4), m + Vector2(6, 5.5), acik, 1.4)
	u.draw_line(m + Vector2(-8, 5.5), m + Vector2(8, 5.5), acik, 1.4)
	u.draw_string(Tema.baslik_yazisi(), m + Vector2(-8, 3.6), "TF", HORIZONTAL_ALIGNMENT_CENTER, 16, 7, acik)
	u.draw_arc(m + Vector2(-1, -1), 11.0, PI * 1.05, PI * 1.45, 6, Color(1, 1, 1, 0.35), 1.2)  # parıltı


## Menüdeki bir pizza satırı (bir bölüm). İçini kendisi çizer; fareyle ya da odakla sarı yanar.
class MenuSatiri extends Button:
	const Tema := preload("res://betikler/tema.gd")
	const Bolumler := preload("res://betikler/bolumler.gd")
	const Yildizlar := preload("res://betikler/yildizlar.gd")
	const RESIMLER := "res://varliklar/cizimler/%s.png"
	## Araçların ve engellerin resimleri (Bolumler.ETIKETLER'deki adlarla)
	const ARAC_RESIMLERI := {"rende": "rende", "bıçak": "bicak", "soyacak": "soyacak", "tava": "tava",
			"ızgara": "izgara", "havan": "havan", "çöp": "cop",
			"yağlı zemin": "yagli", "kedi": "kedi"}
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
		# Üç haneli numara (100) iki hanenin yerine sığsın diye küçülür.
		draw_string(kalin, Vector2(1, 22 if no >= 100 else 23), str(no), HORIZONTAL_ALIGNMENT_CENTER, 26,
				12 if no >= 100 else 16, kirmizi)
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
