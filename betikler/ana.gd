extends Node2D
## Oyun ekranı: bölümü yükler, çizer ve tuşları kurallara (betikler/bolum.gd) iletir.
## Kurallar burada değil bolum.gd'de; bu dosya yalnızca girdi ve çizim.
## Çizimler hazır olunca buradaki renkli şekiller sprite'larla değişecek.

const Bolumler := preload("res://betikler/bolumler.gd")
const Bolum := preload("res://betikler/bolum.gd")

const KARE := 32
const EKRAN := Vector2(480, 270)
const YAZI_BOYU := 10

const YONLER := {
	KEY_UP: Vector2i.UP, KEY_W: Vector2i.UP,
	KEY_DOWN: Vector2i.DOWN, KEY_S: Vector2i.DOWN,
	KEY_LEFT: Vector2i.LEFT, KEY_A: Vector2i.LEFT,
	KEY_RIGHT: Vector2i.RIGHT, KEY_D: Vector2i.RIGHT,
}

# Renkler: belgeler/TASARIM.md > Renk Paleti
const ARKA_PLAN := Color("2b1d16")
const DUVAR := Color("4a3428")
const KIRMIZI := Color("c8102e")
const UN_BEYAZI := Color("f5f0e6")
const PEYNIR_SARISI := Color("ffd23f")
const FESLEGEN_YESILI := Color("2e8b3a")
const KONTUR := Color("2b1d16")
const HAMUR := Color("e8c98f")
const BOZUK_HAMUR := Color("8f8a5c")
const FIRIN := Color("3a3a3a")
const FIRIN_AGZI := Color("ff8c1a")
const METAL := Color("b8bcc2")
const TAHTA := Color("a0703c")
const COP_YESILI := Color("3d5a3d")

const MALZEME_RENKLERI := {
	"sos": KIRMIZI,
	"peynir": PEYNIR_SARISI,
	"mantar": Color("c9a27e"),
	"sucuk": Color("7a1f1f"),
}

## İşlenmemiş malzemelerin işlenmiş hâli: rengini ve harfini ondan alır, kare çizilir.
const HAMLAR := {
	"blok_peynir": "peynir",
	"butun_mantar": "mantar",
	"butun_sucuk": "sucuk",
}

var bolum_no := 1
var bolum: Bolum
var _ofset := Vector2.ZERO
var _yazi: Font


func _ready() -> void:
	_yazi = ThemeDB.fallback_font
	_bolumu_yukle(1)


func _bolumu_yukle(no: int) -> void:
	bolum_no = no
	bolum = Bolumler.yukle(no)
	var boyut := Vector2(bolum.izgara.genislik, bolum.izgara.yukseklik) * KARE
	_ofset = ((EKRAN - boyut) / 2).floor()
	queue_redraw()


func _unhandled_input(olay: InputEvent) -> void:
	var tus_olayi := olay as InputEventKey
	if tus_olayi == null or not tus_olayi.pressed:
		return
	var tus := tus_olayi.physical_keycode
	var tekrar := tus_olayi.echo  # tuş basılı tutulunca gelen tekrarlar; yalnızca Z'de kullanılır

	if tus == KEY_Z:
		bolum.geri_al()
	elif tekrar:
		return
	elif bolum.bitti:
		if tus in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]:
			_bolumu_yukle(bolum_no % Bolumler.sayi() + 1)
		return
	elif YONLER.has(tus):
		bolum.hamle_yap(YONLER[tus])
	elif tus == KEY_R:
		bolum.yeniden_basla()
	else:
		return
	get_viewport().set_input_as_handled()
	queue_redraw()


# --- Çizim ---

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, EKRAN), ARKA_PLAN)
	_zemini_ciz()
	for kare in bolum.malzemeler:
		# İstasyondaki malzeme küçük ve tabaksız çizilir ki istasyon görünsün.
		var istasyonda: bool = bolum.istasyon(kare) != ""
		_malzeme_ciz(_merkez(kare), bolum.malzemeler[kare], 6.0 if istasyonda else 9.0, not istasyonda)
	_hamuru_ciz()
	_asciyi_ciz()
	_tarif_kartini_ciz()
	_sag_ustu_ciz()
	_yazi_ciz(Vector2(6, EKRAN.y - 6), "Z geri al   R baştan", UN_BEYAZI.darkened(0.3))
	if bolum.bitti:
		_bolum_sonunu_ciz()


func _kare(kare: Vector2i) -> Rect2:
	return Rect2(_ofset + Vector2(kare * KARE), Vector2(KARE, KARE))


func _merkez(kare: Vector2i) -> Vector2:
	return _kare(kare).get_center()


func _zemini_ciz() -> void:
	for x in bolum.izgara.genislik:
		for y in bolum.izgara.yukseklik:
			var kare := Vector2i(x, y)
			var alan := _kare(kare)
			if bolum.izgara.duvar_mi(kare):
				draw_rect(alan, DUVAR)
			elif bolum.firin_mi(kare):
				draw_rect(alan, FIRIN)
				draw_rect(alan.grow(-6), FIRIN.darkened(0.4))
				var agiz := Rect2(alan.position + Vector2(9, 16), Vector2(14, 9))
				draw_rect(agiz, FIRIN_AGZI)
			else:
				draw_rect(alan, KIRMIZI if (x + y) % 2 == 0 else UN_BEYAZI)
				_istasyonu_ciz(alan, bolum.istasyon(kare))


func _istasyonu_ciz(alan: Rect2, tur: String) -> void:
	match tur:
		Bolum.RENDE:
			var govde := alan.grow(-4)
			draw_rect(govde, METAL)
			draw_rect(govde, KONTUR, false, 1.5)
			for i in 3:
				for j in 3:
					draw_circle(govde.position + Vector2(6 + i * 6, 6 + j * 6), 1.3, KONTUR)
		Bolum.BICAK:
			var tahta := alan.grow(-3)
			draw_rect(tahta, TAHTA)
			draw_rect(tahta, KONTUR, false, 1.5)
			var orta := alan.get_center()
			draw_line(orta + Vector2(-9, 7), orta + Vector2(4, -6), METAL, 3.0)
			draw_line(orta + Vector2(4, -6), orta + Vector2(9, -11), KONTUR, 3.0)
		Bolum.COP:
			var kova := Rect2(alan.position + Vector2(7, 9), Vector2(18, 19))
			draw_rect(kova, COP_YESILI)
			draw_rect(kova, KONTUR, false, 1.5)
			var kapak := Rect2(alan.position + Vector2(5, 5), Vector2(22, 4))
			draw_rect(kapak, COP_YESILI.lightened(0.2))
			draw_rect(kapak, KONTUR, false, 1.5)


func _yuvarlak(merkez: Vector2, yaricap: float, renk: Color) -> void:
	draw_circle(merkez, yaricap, renk)
	draw_arc(merkez, yaricap, 0.0, TAU, 24, KONTUR, 1.5)


func _malzeme_ciz(merkez: Vector2, ad: String, yaricap: float, tabak: bool) -> void:
	# Beyaz tabak: kırmızı karedeki sos zeminle karışmasın diye.
	if tabak:
		_yuvarlak(merkez, yaricap + 3.0, UN_BEYAZI)
	var islenmis: String = HAMLAR.get(ad, ad)
	var renk: Color = MALZEME_RENKLERI.get(islenmis, Color.MAGENTA)
	if HAMLAR.has(ad):
		# İşlenmemiş malzeme kare: rendeden ya da bıçaktan geçmesi gerektiği görünsün.
		var blok := Rect2(merkez - Vector2(yaricap, yaricap), Vector2(yaricap, yaricap) * 2)
		draw_rect(blok, renk)
		draw_rect(blok, KONTUR, false, 1.5)
	else:
		_yuvarlak(merkez, yaricap, renk)
	ad = islenmis
	# İki harf (So, Pe, Ma, Su): renkleri ayırt etmek zor olursa diye; sos ile sucuk aynı harfle başlıyor.
	var harf_rengi := KONTUR if renk.get_luminance() > 0.5 else UN_BEYAZI
	draw_string(_yazi, merkez + Vector2(-yaricap, 3), ad.left(2).capitalize(),
			HORIZONTAL_ALIGNMENT_CENTER, yaricap * 2, 8, harf_rengi)


func _hamuru_ciz() -> void:
	var merkez := _merkez(bolum.hamur)
	_yuvarlak(merkez, 13.0, BOZUK_HAMUR if bolum.bozuk else HAMUR)
	# Eklenen malzemeler hamurun üstünde küçük toplar olarak.
	var adet := bolum.hamurdakiler.size()
	for i in adet:
		var aci := TAU * i / adet - PI / 2
		var yer := merkez + (Vector2.from_angle(aci) * 6.0 if adet > 1 else Vector2.ZERO)
		var ad: String = HAMLAR.get(bolum.hamurdakiler[i], bolum.hamurdakiler[i])
		var renk: Color = MALZEME_RENKLERI.get(ad, Color.MAGENTA)
		draw_circle(yer, 3.5, renk)
	if bolum.bozuk:
		draw_line(merkez + Vector2(-7, -7), merkez + Vector2(7, 7), KONTUR, 2.0)
		draw_line(merkez + Vector2(7, -7), merkez + Vector2(-7, 7), KONTUR, 2.0)


func _asciyi_ciz() -> void:
	var merkez := _merkez(bolum.asci) + Vector2(0, 3)
	_yuvarlak(merkez, 9.0, Color.WHITE)
	# Aşçı şapkası
	var sapka := Rect2(merkez + Vector2(-6, -17), Vector2(12, 8))
	draw_rect(sapka, Color.WHITE)
	draw_rect(sapka, KONTUR, false, 1.5)
	draw_circle(merkez + Vector2(-3, -1), 1.3, KONTUR)
	draw_circle(merkez + Vector2(3, -1), 1.3, KONTUR)


func _yazi_ciz(konum: Vector2, metin: String, renk := UN_BEYAZI,
		hiza := HORIZONTAL_ALIGNMENT_LEFT, genislik := -1.0) -> void:
	draw_string(_yazi, konum, metin, hiza, genislik, YAZI_BOYU, renk)


func _tarif_kartini_ciz() -> void:
	const SATIR := 13
	var satir_sayisi := bolum.tarif.size() + (2 if bolum.bozuk else 0)
	var kart := Rect2(4, 4, 72, 20 + SATIR * satir_sayisi)
	draw_rect(kart, UN_BEYAZI)
	draw_rect(kart, DUVAR, false, 2.0)
	_yazi_ciz(Vector2(kart.position.x, 16), "TARİF", KIRMIZI, HORIZONTAL_ALIGNMENT_CENTER, kart.size.x)
	var y := 20.0
	for ad in bolum.tarif:
		var kutu := Rect2(9, y + 3, 8, 8)
		if ad in bolum.hamurdakiler:
			draw_rect(kutu, FESLEGEN_YESILI)
		draw_rect(kutu, KONTUR, false, 1.0)
		_yazi_ciz(Vector2(21, y + 11), String(ad).capitalize(), KONTUR)
		y += SATIR
	if bolum.bozuk:
		_yazi_ciz(Vector2(9, y + 11), "Bozuldu!", KIRMIZI)
		_yazi_ciz(Vector2(9, y + 11 + SATIR), "Z: geri al", KONTUR)


func _sag_ustu_ciz() -> void:
	var sag := EKRAN.x - 6
	_yazi_ciz(Vector2(sag - 100, 16), "Bölüm %d" % bolum_no, UN_BEYAZI, HORIZONTAL_ALIGNMENT_RIGHT, 100)
	_yazi_ciz(Vector2(sag - 100, 30), "Hamle: %d" % bolum.hamle, PEYNIR_SARISI,
			HORIZONTAL_ALIGNMENT_RIGHT, 100)


func _bolum_sonunu_ciz() -> void:
	draw_rect(Rect2(Vector2.ZERO, EKRAN), Color(0, 0, 0, 0.55))
	var kutu := Rect2(EKRAN / 2 - Vector2(110, 42), Vector2(220, 84))
	draw_rect(kutu, UN_BEYAZI)
	draw_rect(kutu, DUVAR, false, 2.0)
	var x := kutu.position.x
	var w := kutu.size.x
	var y := kutu.position.y
	var en_kisa: int = Bolumler.LISTE[bolum_no - 1]["en_kisa"]
	var son_bolum := bolum_no == Bolumler.sayi()
	_yazi_ciz(Vector2(x, y + 22), "Pizza pişti!", KIRMIZI, HORIZONTAL_ALIGNMENT_CENTER, w)
	_yazi_ciz(Vector2(x, y + 42), "%d hamle (en kısa: %d)" % [bolum.hamle, en_kisa], KONTUR,
			HORIZONTAL_ALIGNMENT_CENTER, w)
	var devam := "Bütün bölümler bitti! Enter: 1. bölüm" if son_bolum else "Enter: sonraki bölüm"
	_yazi_ciz(Vector2(x, y + 66), devam, FESLEGEN_YESILI, HORIZONTAL_ALIGNMENT_CENTER, w)
