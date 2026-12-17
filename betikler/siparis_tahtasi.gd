extends Control
## Sipariş tahtası: dükkânın tezgâhında bekleyen müşteriler; arkalarındaki büyük pencereden, saate
## göre sabah, öğle, akşam ya da gece olan cadde görünür (betikler/cadde.gd). Yeni gelen müşteriler sırayla
## tezgâhın arkasından çıkar, gülümseyip el sallar, sonra sipariş balonları açılır. Balonda istenen
## pizza, hamle sınırı, bahşiş ve müşterinin kalan sabrı (saatler) yazar. Balona (ya da müşteriye)
## basınca o bölüm sipariş olarak açılır. Üstte kapıda sırada bekleyenler;
## gün bitince gün sonu özeti. Kurallar betikler/siparisler.gd'de. Esc ya da Geri: önceki ekran.

const Tema := preload("res://betikler/tema.gd")
const Bolumler := preload("res://betikler/bolumler.gd")
const Siparisler := preload("res://betikler/siparisler.gd")
const Cadde := preload("res://betikler/cadde.gd")

const DUVAR := Color("ead9bd")
const DUVAR_ALTI := Color("d9bf94")
const TEZGAH_Y := 206.0
const TEZGAH_UST := Color("6b3f22")
const TEZGAH := Color("a0703c")
const GELIS_ARASI := 0.3  # saniye: müşteriler birbiri ardına gelir

var _yerler: Array = []  # sira -> MusteriYeri
var _rng := RandomNumberGenerator.new()
var _tezgah: Control
var _gun_sonu: ColorRect
var _dukkan_x := 480.0
var _geri_dugmesi: Button  # kapıdaki sıra bu düğmenin sağında başlar, hiçbir zaman üstüne binmez


func _ready() -> void:
	theme = Tema.olustur()
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_rng.randomize()
	var ilerleme = Genel.ilerleme
	Genel.aktif_siparis = -1
	if Siparisler.tahtayi_doldur(ilerleme, _rng):
		ilerleme.kaydet()
	add_child(Cadde.new())  # pencereden görünen cadde, oyuncunun saatine göre; müşterilerin arkasında

	var geri := Tema.dugme(tr("Geri"), _geri)
	geri.position = Vector2(8, 1 if Tema.dokunmatik() else 3)
	geri.focus_mode = Control.FOCUS_NONE
	geri.add_theme_font_size_override("font_size", 9)
	Tema.parmaga_gore(geri, 11, 31)  # altındaki sipariş kartına (y 33) değmesin
	add_child(geri)
	_geri_dugmesi = geri
	var dukkan := Tema.dugme(tr("Dükkân"), func(): Genel.ekrana_git(Genel.DUKKAN))
	dukkan.focus_mode = Control.FOCUS_NONE
	dukkan.add_theme_font_size_override("font_size", 9)
	dukkan.tooltip_text = tr("Bahşişlerle dükkânı büyüt")
	Tema.parmaga_gore(dukkan, 11, 31)
	add_child(dukkan)
	dukkan.position = Vector2(480 - 8 - dukkan.get_combined_minimum_size().x, 1 if Tema.dokunmatik() else 3)
	_dukkan_x = dukkan.position.x

	# Yeni gelenler soldan sağa, birbiri ardına; önceden bekleyenler yerinde.
	var siralar: Array = range(ilerleme.siparisler.size())
	siralar.sort_custom(func(a, b): return ilerleme.siparisler[a]["yer"] < ilerleme.siparisler[b]["yer"])
	_yerler.resize(siralar.size())
	var gelen := 0
	for sira in siralar:
		var siparis: Dictionary = ilerleme.siparisler[sira]
		if siparis.get("yeni", false):
			_yeri_kur(sira, 0.25 + gelen * GELIS_ARASI)
			gelen += 1
			siparis["yeni"] = false
		else:
			_yeri_kur(sira, -10.0)
	if gelen > 0:
		ilerleme.kaydet()
	_komsulari_kur()
	_tezgah = Tezgah.new()
	_tezgah.z_index = 1  # müşterilerin önünde
	add_child(_tezgah)
	_sabri_bitenleri_soyle()
	if Siparisler.gun_bitti_mi(ilerleme):
		_gun_sonunu_goster()
	elif not siralar.is_empty():
		_yerler[siralar[0]].grab_focus()


## Son siparişte sabrı tükenip gidenler varsa altta kısa bir not.
func _sabri_bitenleri_soyle() -> void:
	var adlar: Array = Genel.sabri_bitenler
	Genel.sabri_bitenler = []
	if adlar.is_empty():
		return
	var metin := tr("%s beklemekten sıkılıp gitti.") % adlar[0] if adlar.size() == 1 \
			else tr("%s ve %s beklemekten sıkılıp gitti.") % [adlar[0], adlar[1]]
	var not_ := Tema.yazi(metin, Tema.UN_BEYAZI, 10, true)
	var kutu := PanelContainer.new()
	var zemin := StyleBoxFlat.new()
	zemin.bg_color = Tema.KIRMIZI
	zemin.border_color = Tema.KONTUR
	zemin.set_border_width_all(2)
	zemin.content_margin_left = 8
	zemin.content_margin_right = 8
	zemin.content_margin_top = 2
	zemin.content_margin_bottom = 2
	kutu.add_theme_stylebox_override("panel", zemin)
	kutu.add_child(not_)
	kutu.z_index = 2
	kutu.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(kutu)
	kutu.position = Vector2((480 - kutu.get_combined_minimum_size().x) / 2, TEZGAH_Y + 41)
	_tezgah.ipucu = false  # not, alttaki ipucunun yerinde
	var tw := kutu.create_tween()
	tw.tween_interval(3.5)
	tw.tween_property(kutu, "modulate:a", 0.0, 0.5)
	tw.tween_callback(func():
		kutu.queue_free()
		_tezgah.ipucu = true
		_tezgah.queue_redraw())


## Günün bütün müşterileri gitti: gün sonu özeti, sonra yeni gün.
func _gun_sonunu_goster() -> void:
	var gun: Dictionary = Genel.ilerleme.gun
	_gun_sonu = Tema.pencere(0.35)
	_gun_sonu.z_index = 3
	add_child(_gun_sonu)
	var icerik: VBoxContainer = _gun_sonu.get_meta("icerik")
	icerik.add_child(Tema.yazi(tr("%d. gün bitti!") % gun["no"], Tema.KIRMIZI, 16, true))
	var satirlar := GridContainer.new()
	satirlar.columns = 2
	satirlar.add_theme_constant_override("h_separation", 16)
	for satir in [[tr("Teslim edilen pizza"), str(gun["teslim"]), Tema.KONTUR],
			[tr("Kaçan müşteri"), str(gun["kacan"]), Tema.KIRMIZI if gun["kacan"] > 0 else Tema.KONTUR],
			[tr("Toplanan bahşiş"), "+%d" % gun["bahsis"], Tema.FESLEGEN_YESILI]]:
		var ad := Tema.yazi(satir[0], Tema.KONTUR)
		ad.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		satirlar.add_child(ad)
		var deger := Tema.yazi(satir[1], satir[2], 11, true)
		deger.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		satirlar.add_child(deger)
	var orta := CenterContainer.new()
	orta.add_child(satirlar)
	icerik.add_child(orta)
	var yorum := tr("Bütün müşteriler mutlu ayrıldı!") if gun["kacan"] == 0 \
			else tr("Yarın sabrı azalanların siparişine önce bak.")
	icerik.add_child(Tema.yazi(yorum, Tema.KONTUR.lightened(0.2), 9))
	var yeni := Tema.dugme(tr("Dükkânı yeni güne aç"), func():
		Siparisler.yeni_gun(Genel.ilerleme, _rng)
		Genel.ilerleme.kaydet()
		Genel.ekrana_git(Genel.SIPARISLER))
	Tema.birincil_yap(yeni)
	icerik.add_child(yeni)
	var alt := HBoxContainer.new()
	alt.add_theme_constant_override("separation", 6)
	for d in [Tema.dugme(tr("Dükkân"), func(): Genel.ekrana_git(Genel.DUKKAN)), Tema.dugme(tr("Geri"), _geri)]:
		d.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		alt.add_child(d)
	icerik.add_child(alt)
	yeni.grab_focus()


## Tezgâhta bir müşterinin yerinin eni.
static func yer_eni() -> float:
	return 480.0 / Siparisler.masa(Genel.ilerleme)


func _yeri_kur(sira: int, bekleme: float) -> void:
	var siparis: Dictionary = Genel.ilerleme.siparisler[sira]
	var yer := MusteriYeri.new(siparis, bekleme)
	var eni := yer_eni()
	var olcek := minf(eni / 160.0, 1.0)  # dört taburede müşteriler biraz küçülür
	var orta: float = eni / 2 + siparis["yer"] * eni
	yer.size = Vector2(144, TEZGAH_Y - 38)
	yer.scale = Vector2(olcek, olcek)
	yer.position = Vector2(orta - 72 * olcek, TEZGAH_Y - yer.size.y * olcek)
	yer.pressed.connect(Genel.siparis_al.bind(sira))
	add_child(yer)
	_yerler[sira] = yer


## Sol/sağ ok tuşları yan yana müşteriler arasında gezer.
func _komsulari_kur() -> void:
	var dizi: Array = _yerler.duplicate()
	dizi.sort_custom(func(a, b): return a.position.x < b.position.x)
	for i in dizi.size():
		dizi[i].focus_neighbor_left = dizi[i].get_path_to(dizi[(i - 1 + dizi.size()) % dizi.size()])
		dizi[i].focus_neighbor_right = dizi[i].get_path_to(dizi[(i + 1) % dizi.size()])


func _geri() -> void:
	Genel.ekrana_git(Genel.tahtadan_donus)


func _unhandled_input(olay: InputEvent) -> void:
	if olay.is_action_pressed("ui_cancel"):
		_geri()
		get_viewport().set_input_as_handled()


func _draw() -> void:
	var ekran := get_viewport_rect().size
	draw_rect(Rect2(Vector2.ZERO, ekran), DUVAR)
	# Tezgâhın arkasındaki lambri
	draw_rect(Rect2(0, TEZGAH_Y - 46, ekran.x, 46), DUVAR_ALTI)
	draw_line(Vector2(0, TEZGAH_Y - 46), Vector2(ekran.x, TEZGAH_Y - 46), Tema.KONTUR.lightened(0.45), 1.0)
	# Başlık ve bahşiş
	draw_string(Tema.baslik_yazisi(), Vector2(0, 21), tr("Siparişler"), HORIZONTAL_ALIGNMENT_CENTER,
			ekran.x, 17, Tema.KIRMIZI)
	# Sağ üstte, Dükkân düğmesinin solunda bahşiş
	var bahsis := str(Genel.ilerleme.bahsis)
	var font := Tema.baslik_yazisi()
	var eni := font.get_string_size(bahsis, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x
	draw_string(font, Vector2(_dukkan_x - 6 - eni, 20), bahsis, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Tema.KONTUR)
	MusteriYeri.bozuk_para(self, Vector2(_dukkan_x - 16 - eni, 16), 6.0)
	# Sol üstte kapıdaki sıra: Geri düğmesinin sağında (telefonda düğme parmak boyunda, daha geniş), ortadaki
	# başlığa da değmeden. Yazı sığmazsa yalnızca sayı kalır.
	var ilerleme = Genel.ilerleme
	var kuyruk: int = ilerleme.gun["kuyruk"]
	if kuyruk > 0:
		var x := 50.0
		if _geri_dugmesi:
			x = maxf(x, _geri_dugmesi.position.x + _geri_dugmesi.size.x + 4)
		var baslik_solu := (ekran.x - font.get_string_size(tr("Siparişler"), HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x) / 2
		var renk := Tema.KONTUR.lightened(0.25)
		for i in mini(kuyruk, 4):  # kapıda sıradakilerin minik başları
			var bas := Vector2(x + 4 + i * 8, 14)
			draw_circle(bas, 3.2, renk)
			draw_rect(Rect2(bas.x - 3.5, bas.y + 3, 7, 4), renk)
		var yazi_x := x + 4 + mini(kuyruk, 4) * 8
		var yazi := tr("Kapıda %d kişi") % kuyruk
		if yazi_x + Tema.metin_yazisi().get_string_size(yazi, HORIZONTAL_ALIGNMENT_LEFT, -1, 9).x > baslik_solu - 6:
			yazi = str(kuyruk)
		draw_string(Tema.metin_yazisi(), Vector2(yazi_x, 19), yazi, HORIZONTAL_ALIGNMENT_LEFT, -1, 9, renk)


## Tezgâh, müşterilerin önünde (alt kısımlarını örter); müşterilerden sonra çizilsin diye ayrı düğüm.
class Tezgah extends Control:
	const Tema := preload("res://betikler/tema.gd")
	const Siparisler := preload("res://betikler/siparisler.gd")
	const Bolumler := preload("res://betikler/bolumler.gd")
	const TEZGAH_Y := 206.0
	const TEZGAH_UST := Color("6b3f22")
	const TEZGAH := Color("a0703c")

	var ipucu := true  # alttaki ipucu yazısı

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		set_anchors_preset(Control.PRESET_FULL_RECT)

	func _draw() -> void:
		var ekran := get_viewport_rect().size
		draw_rect(Rect2(0, TEZGAH_Y, ekran.x, ekran.y - TEZGAH_Y), TEZGAH)
		for x in range(0, int(ekran.x), 40):
			draw_line(Vector2(x, TEZGAH_Y + 8), Vector2(x, ekran.y), TEZGAH.darkened(0.15), 1.0)
		draw_rect(Rect2(0, TEZGAH_Y, ekran.x, 8), TEZGAH_UST)
		var yazi := Tema.metin_yazisi()
		var dolu := {}
		var eni := 480.0 / Siparisler.masa(Genel.ilerleme)
		for siparis in Genel.ilerleme.siparisler:
			dolu[siparis["yer"]] = true
			draw_string(Tema.baslik_yazisi(), Vector2(siparis["yer"] * eni, TEZGAH_Y + 26),
					Siparisler.ad(siparis), HORIZONTAL_ALIGNMENT_CENTER, eni, 10, Tema.UN_BEYAZI)
		var acik := range(1, Bolumler.sayi() + 1).filter(func(no): return Genel.ilerleme.acik_mi(no)).size()
		if dolu.size() < Siparisler.masa(Genel.ilerleme) and acik < Siparisler.masa(Genel.ilerleme) \
				and not dolu.is_empty():
			var bos_x := dolu.size() * eni
			var renk := Tema.KONTUR.lightened(0.2)
			var kart := Rect2(bos_x + (ekran.x - bos_x) / 2 - 70, TEZGAH_Y - 84, 140, 34)
			draw_rect(kart, Color("fffaf0", 0.92))
			draw_rect(kart, Tema.KONTUR, false, 1.0)
			draw_string(yazi, Vector2(bos_x, TEZGAH_Y - 70), tr("Yeni bölümler açtıkça"),
					HORIZONTAL_ALIGNMENT_CENTER, ekran.x - bos_x, 10, renk)
			draw_string(yazi, Vector2(bos_x, TEZGAH_Y - 57), tr("yeni müşteriler gelir."),
					HORIZONTAL_ALIGNMENT_CENTER, ekran.x - bos_x, 10, renk)
		if ipucu:
			draw_string(yazi, Vector2(0, ekran.y - 14),
					tr("Fırın boş durmasın, bekleyen müşteriler acıkıyor!"),
					HORIZONTAL_ALIGNMENT_CENTER, ekran.x, 9, Color("f3dfbf"))


## Bir müşteri ve konuşma balonu. Kendi içini çizer.
## Geliş: tezgâhın arkasından yükselir, gülümseyip el sallar, sonra balonu açılır.
## Fare üstündeyken ya da odaktayken gülümser, balon hafifçe kalkar.
class MusteriYeri extends Button:
	const Tema := preload("res://betikler/tema.gd")
	const Bolumler := preload("res://betikler/bolumler.gd")
	const Siparisler := preload("res://betikler/siparisler.gd")
	const BALON := Rect2(2, 0, 140, 88)
	const PORTRE := Rect2(34, 98, 76, 76)  # alt kısmını tezgâh örter
	const KAGIT := Color("fffaf0")
	const SOLUK := Color("8a7a6a")
	## Gülümserken gözlerin üstüne çizilenler (128'lik çizimdeki yerleri): ten rengi, gözlerin
	## yüksekliği, iki gözün ortadan uzaklığı ve el sallayan kolun kol rengi.
	const YUZLER := {
		"musteri_teyze": [Color("f6c7a1"), 56.0, 13.0, Color("7b4fa0")],
		"musteri_amca": [Color("dfa77c"), 59.0, 13.0, Color("f2ede4")],
		"musteri_ogrenci": [Color("f6c7a1"), 58.0, 12.0, Color("f2b632")],
		"musteri_cocuk": [Color("c98b5e"), 62.0, 12.0, Color("3d7fd1")],
		"musteri_memur": [Color("dfa77c"), 57.0, 13.0, Color("2c3e66")],
		"musteri_ressam": [Color("f6c7a1"), 59.0, 12.0, Color("f5f0e6")],
		"musteri_isci": [Color("dfa77c"), 61.0, 13.0, Color("8f989e")],
		"musteri_zeynep": [Color("f6c7a1"), 59.0, 12.0, Color("e9b949")],
		"musteri_kerem": [Color("8d5a3b"), 61.0, 12.0, Color("3a9d5d")],
		"musteri_doktor": [Color("dfa77c"), 58.0, 12.0, Color("f7f7f2")],
	}
	# Geliş zamanlaması (saniye, bekleme bittikten sonra)
	const YUKSELME := 0.45
	const SALLAMA_BASI := 0.3
	const SALLAMA_SONU := 1.25
	const BALON_BASI := 1.05
	const BALON_SURESI := 0.3

	var siparis: Dictionary
	var _musteri: Texture2D
	var _yuz: Array
	var _hal := "mutlu"
	var _katmanlar: Array[Texture2D] = []
	var _istek: Label
	var _zaman := 0.0  # gelişten bu yana; bekleme süresi kadar eksiden başlar
	var _kalkma := 0.0

	func _init(s: Dictionary, bekleme: float) -> void:
		siparis = s
		_zaman = -bekleme
		focus_mode = Control.FOCUS_ALL
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		# Seçim fareyi ve parmağı izler: önceki müşteri seçili kalıp havada takılmaz.
		mouse_entered.connect(grab_focus)
		mouse_exited.connect(func(): if has_focus(): release_focus())
		var bos := StyleBoxEmpty.new()
		for durum in ["normal", "hover", "pressed", "focus", "hover_pressed", "disabled"]:
			add_theme_stylebox_override(durum, bos)
		var ad: String = Siparisler.musteri(siparis)["cizim"]
		_hal = Siparisler.hal(siparis)
		var yol := "res://varliklar/cizimler/%s.png" % (ad if _hal == "mutlu" else ad + "_" + _hal)
		if not ResourceLoader.exists(yol):
			yol = "res://varliklar/cizimler/%s.png" % ad
		if ResourceLoader.exists(yol):
			_musteri = load(yol)
		_yuz = YUZLER.get(ad, [])
		var bolum: Dictionary = Bolumler.bilgi(siparis["bolum"])
		for katman in ["hamur"] + Bolumler.pizza_katmanlari(bolum["tarif"], bolum["tarif"]):
			var cizim := "res://varliklar/cizimler/%s.png" % katman
			if ResourceLoader.exists(cizim):
				_katmanlar.append(load(cizim))
		tooltip_text = tr("Siparişi al") + "\n" + tr("%d dakika daha bekler") % Siparisler.kalan(siparis)
		if Siparisler.gunluk_mu(siparis):
			tooltip_text += "\n" + tr("Günün Pizzası: bugünün seri günü de sayılır")
		_istek = Tema.yazi(Siparisler.istek(siparis), Tema.KONTUR, 9)
		_istek.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_istek.add_theme_constant_override("line_spacing", -4)
		_istek.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		_istek.size = Vector2(BALON.size.x - 16, 26)
		_istek.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_istek)
		_yerlestir()

	func _process(delta: float) -> void:
		_zaman += delta
		var hedef := 3.0 if is_hovered() or has_focus() else 0.0
		_kalkma = move_toward(_kalkma, hedef, delta * 30.0)
		_yerlestir()
		queue_redraw()

	# --- Animasyonun anları ---

	## Müşterinin tezgâhın arkasında ne kadar aşağıda olduğu (piksel): 0 tam görünür.
	func _inis() -> float:
		var derin := PORTRE.size.y * 0.9
		if _zaman <= 0.0:
			return derin
		var t := clampf(_zaman / YUKSELME, 0.0, 1.0)
		return derin * (1.0 - _geri_tepme(t))

	## Balonun büyüklüğü (0-1).
	func _balon() -> float:
		var t := clampf((_zaman - BALON_BASI) / BALON_SURESI, 0.0, 1.0)
		return _geri_tepme(t)

	## El sallamanın açısı (radyan); sallamıyorsa null.
	func _sallama() -> Variant:
		if _zaman < SALLAMA_BASI or _zaman > SALLAMA_SONU:
			return null
		var t := (_zaman - SALLAMA_BASI) / (SALLAMA_SONU - SALLAMA_BASI)
		var acilis := minf(t * 5.0, 1.0) * minf((1.0 - t) * 5.0, 1.0)  # kol kalkar, sallar, iner
		return -0.35 * acilis + sin(t * TAU * 2.0) * 0.38 * acilis

	func _gulumsuyor() -> bool:
		return _hal == "mutlu" and (_sallama() != null or ((is_hovered() or has_focus()) and _balon() >= 1.0))

	## Hedefini biraz geçip geri gelen yumuşak geçiş (0-1).
	static func _geri_tepme(t: float) -> float:
		var c := 1.70158
		var u := t - 1.0
		return 1.0 + (c + 1.0) * u * u * u + c * u * u

	func _yerlestir() -> void:
		var olcek := _balon()
		var kuyruk := Vector2(70, BALON.end.y)
		var ust := BALON.position.y - _kalkma
		_istek.position = Vector2(BALON.position.x + 8, ust + 37)
		_istek.pivot_offset = kuyruk - _istek.position
		_istek.scale = Vector2(olcek, olcek)
		_istek.modulate.a = clampf(olcek * 1.5 - 0.5, 0.0, 1.0)

	# --- Çizim ---

	func _draw() -> void:
		var inis := _inis()
		_musteriyi_ciz(inis)
		var olcek := _balon()
		if olcek <= 0.01:
			return
		var kuyruk := Vector2(70, BALON.end.y)
		draw_set_transform(kuyruk + Vector2(0, -_kalkma), 0.0, Vector2(olcek, olcek))
		_balonu_ciz(-kuyruk)
		draw_set_transform_matrix(Transform2D.IDENTITY)

	func _musteriyi_ciz(inis: float) -> void:
		if _musteri == null:
			return
		var ust := PORTRE.position.y + inis
		var gorunen := size.y - ust  # tezgâhın üstünde kalan yükseklik
		if gorunen <= 0.0:
			return
		var oran := 128.0 / PORTRE.size.x
		var alan := Rect2(PORTRE.position.x, ust, PORTRE.size.x, gorunen)
		draw_texture_rect_region(_musteri, alan, Rect2(0, 0, 128, minf(gorunen * oran, 128.0)))
		var donus := Transform2D(0.0, Vector2(1.0 / oran, 1.0 / oran), 0.0, Vector2(PORTRE.position.x, ust))
		draw_set_transform_matrix(donus)  # buradan sonra 128'lik çizimin birimleriyle
		if _gulumsuyor() and _yuz.size() == 4 and gorunen > 40:
			_gulen_gozler()
		var aci = _sallama()
		if aci != null and _yuz.size() == 4:
			_el_salla(aci, gorunen * oran)
		draw_set_transform_matrix(Transform2D.IDENTITY)

	## Gözler "^ ^" gibi kısılır.
	func _gulen_gozler() -> void:
		var ten: Color = _yuz[0]
		var y: float = _yuz[1]
		var ara: float = _yuz[2]
		for gx in [64.0 - ara, 64.0 + ara]:
			draw_circle(Vector2(gx, y), 5.6, ten)
			draw_polyline(PackedVector2Array([Vector2(gx - 4.5, y + 2), Vector2(gx, y - 2.5),
					Vector2(gx + 4.5, y + 2)]), Tema.KONTUR, 2.4, true)

	## Sağ omuzdan kalkan bir kol ve el. aci: kolun dikten sapması. gorunen: tezgâhın üstündeki yükseklik.
	func _el_salla(aci: float, gorunen: float) -> void:
		var omuz := Vector2(104, 112)
		var el := omuz + Vector2(0, -34).rotated(aci + 0.25)
		if el.y > gorunen - 6:
			return
		var kol: Color = _yuz[3]
		draw_line(omuz, el, Tema.KONTUR, 15.0)
		draw_line(omuz, el, kol, 10.0)
		draw_circle(el, 9.5, Tema.KONTUR)
		draw_circle(el, 7.5, _yuz[0])
		draw_line(el + Vector2(-3, -5).rotated(aci), el + Vector2(-3, -9).rotated(aci), Tema.KONTUR, 1.6)

	func _balonu_ciz(o: Vector2) -> void:
		var secili := is_hovered() or has_focus()
		var balon := Rect2(BALON.position + o, BALON.size)
		var kenar := Tema.PEYNIR_SARISI.darkened(0.15) if secili else Tema.KONTUR
		var kalinlik := 2.0 if secili else 1.5
		var kuyruk := PackedVector2Array([Vector2(62, BALON.end.y - 1) + o, Vector2(80, BALON.end.y - 1) + o,
				Vector2(70, PORTRE.position.y + 2) + o])
		draw_rect(Rect2(balon.position + Vector2(2, 3), balon.size), Color(0, 0, 0, 0.18))
		draw_colored_polygon(kuyruk, KAGIT)
		draw_polyline(PackedVector2Array([kuyruk[0], kuyruk[2], kuyruk[1]]), kenar, kalinlik)
		draw_rect(balon, KAGIT)
		draw_rect(balon, kenar, false, kalinlik)
		draw_line(kuyruk[0] + Vector2(1.5, 0), kuyruk[1] - Vector2(1.5, 0), KAGIT, 2.0)
		# Pizza, adı ve bölümü
		var pizza := Rect2(balon.position + Vector2(6, 5), Vector2(32, 32))
		for i in _katmanlar.size():
			draw_texture_rect(_katmanlar[i], pizza, false, Color("ffd9a8") if i == 0 else Color.WHITE)
		var kalin := Tema.baslik_yazisi()
		var metin := Tema.metin_yazisi()
		var gunluk := Siparisler.gunluk_mu(siparis)
		draw_string(kalin, balon.position + Vector2(42, 19), tr(Bolumler.bilgi(siparis["bolum"])["ad"]),
				HORIZONTAL_ALIGNMENT_LEFT, balon.size.x - 46, 12, Tema.KIRMIZI)
		_sabri_ciz(Vector2(balon.end.x - 7, balon.position.y + 31))
		draw_string(kalin if gunluk else metin, balon.position + Vector2(42, 31),
				tr("Günün Pizzası") if gunluk else tr("%d. bölüm") % siparis["bolum"],
				HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color("c99a1e") if gunluk else SOLUK)
		# Alt satır: hamle sınırı solda, bahşiş sağda
		var alt := balon.position.y + balon.size.y - 8
		draw_line(Vector2(balon.position.x + 6, alt - 12), Vector2(balon.end.x - 6, alt - 12), Color("eadcc4"), 1.0)
		draw_string(kalin, Vector2(balon.position.x + 8, alt), tr("En çok %d hamle") % Siparisler.sinir(siparis),
				HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Tema.KONTUR)
		var kazanc := "+%d" % Siparisler.bahsis(siparis, Genel.ilerleme)
		var eni := kalin.get_string_size(kazanc, HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x
		draw_string(kalin, Vector2(balon.end.x - 8 - eni, alt), kazanc, HORIZONTAL_ALIGNMENT_LEFT, -1, 10,
				Tema.FESLEGEN_YESILI)
		bozuk_para(self, Vector2(balon.end.x - 16 - eni, alt - 3.5), 4.5)
		if siparis["aceleci"]:
			_acele_etiketi(Vector2(balon.position.x + 30, balon.position.y - 2))

	## Balonun sol üst köşesinde eğik kırmızı etiket: aceleci müşteri.
	func _acele_etiketi(merkez: Vector2) -> void:
		var font := Tema.baslik_yazisi()
		var yazi := tr("Acelesi var!")
		var boy := font.get_string_size(yazi, HORIZONTAL_ALIGNMENT_LEFT, -1, 9)
		var kutu := Rect2(-boy.x / 2 - 5, -8, boy.x + 10, 15)
		draw_set_transform_matrix(_simdiki_donusum() * Transform2D(deg_to_rad(-6.0), merkez))
		draw_rect(kutu, Tema.KIRMIZI)
		draw_string(font, Vector2(-boy.x / 2, 4), yazi, HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Tema.UN_BEYAZI)
		draw_set_transform_matrix(_simdiki_donusum())

	## _draw'da balon için kurulan dönüşüm (balon ölçeği ve kalkma).
	func _simdiki_donusum() -> Transform2D:
		var olcek := _balon()
		return Transform2D(0.0, Vector2(olcek, olcek), 0.0, Vector2(70, BALON.end.y - _kalkma))

	## Sağda müşterinin kalan sabrı: küçük bir kronometre ve kalan dakika. Kadranda kalan süre renkli bir
	## dilim olarak saat yönünde boşalır; ince ibre durmadan döner, saat işliyor. Sıkılınca turuncu,
	## kızınca kırmızı (kızgınken ibre hızlanır).
	func _sabri_ciz(sag: Vector2) -> void:
		var renk: Color = {"mutlu": Tema.KONTUR, "sikkin": Color("d9822b"), "kizgin": Tema.KIRMIZI}[_hal]
		var metin := tr("%d dk") % Siparisler.kalan(siparis)
		var yazi := Tema.baslik_yazisi()
		var eni := yazi.get_string_size(metin, HORIZONTAL_ALIGNMENT_LEFT, -1, 8).x
		draw_string(yazi, sag - Vector2(eni, 0), metin, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, renk)
		var m := sag - Vector2(eni + 7.5, 2.5)
		var r := 4.6
		var oran := clampf(float(Siparisler.kalan(siparis)) / maxf(siparis["sabir"], 1.0), 0.0, 1.0)
		# Tepedeki düğme ve yandaki kulak: kronometre olduğu belli olsun
		draw_rect(Rect2(m + Vector2(-1.2, -r - 3.0), Vector2(2.4, 2.2)), renk)
		draw_line(m + Vector2.from_angle(-PI * 0.25) * (r + 0.4), m + Vector2.from_angle(-PI * 0.25) * (r + 2.2), renk, 1.6)
		draw_circle(m, r + 1.0, renk)
		draw_circle(m, r, Color("fbf4e4"))
		if oran > 0.0:  # kalan süre: saat yönünde boşalan dilim
			var nokta := PackedVector2Array([m])
			for k in 17:
				nokta.append(m + Vector2.UP.rotated(TAU * (1.0 - oran) + TAU * oran * k / 16.0) * r)
			var dolgu := Tema.FESLEGEN_YESILI.lightened(0.35) if _hal == "mutlu" else renk.lightened(0.45)
			draw_colored_polygon(nokta, dolgu)
		for i in 4:  # 12, 3, 6, 9 çentikleri
			var y := Vector2.UP.rotated(TAU * i / 4.0)
			draw_line(m + y * (r - 1.4), m + y * r, renk, 0.8)
		var hiz := 1.6 if _hal == "kizgin" else 0.8  # tur / saniye
		var ibre := Vector2.UP.rotated(TAU * fposmod(maxf(_zaman, 0.0) * hiz, 1.0))
		draw_line(m, m + ibre * (r - 0.8), Tema.KIRMIZI if _hal != "kizgin" else Tema.KONTUR, 0.9)
		draw_circle(m, 0.9, renk)

	## Bahşiş simgesi: sarı bir bozuk para.
	static func bozuk_para(tuval: CanvasItem, merkez: Vector2, r: float) -> void:
		tuval.draw_circle(merkez, r + 1.0, Tema.KONTUR)
		tuval.draw_circle(merkez, r, Tema.PEYNIR_SARISI)
		tuval.draw_arc(merkez, r * 0.6, 0, TAU, 16, Tema.PEYNIR_SARISI.darkened(0.25), 1.0)
