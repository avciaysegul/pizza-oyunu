extends Node2D
## Oyun ekranı: Genel.secili_bolum'u yükler, çizer ve tuşları kurallara (betikler/bolum.gd) iletir.
## Kurallar burada değil bolum.gd'de; bu dosya yalnızca girdi, çizim ve menüler
## (Esc ile duraklatma, bölüm sonu). Çizimler varliklar/cizimler/ klasöründen gelir; bir çizim
## yoksa onun yerine renkli bir şekil çizilir (klasördeki BENIOKU.md'ye bakın).

const Bolumler := preload("res://betikler/bolumler.gd")
const Gunluk := preload("res://betikler/gunluk.gd")
const Ipucu := preload("res://betikler/ipucu.gd")
const Basarimlar := preload("res://betikler/basarimlar.gd")
const Bolum := preload("res://betikler/bolum.gd")
const Tema := preload("res://betikler/tema.gd")
const Yildizlar := preload("res://betikler/yildizlar.gd")
const Alev := preload("res://betikler/alev.gd")
const YumusakHareket := preload("res://betikler/yumusak_hareket.gd")
const Dokunma := preload("res://betikler/dokunma.gd")
const Sevme := preload("res://betikler/sevme.gd")
const Siparisler := preload("res://betikler/siparisler.gd")

const KARE := 32
## Ayarlarda "Sade zemin" açıkken kareli zeminin iki tonu.
const SADE_ZEMIN := [Color("dcc9a6"), Color("efe3cc")]
const POF_SURESI := 0.4  # saniye: malzeme hamura düşünce çıkan un bulutu
const ISLEME_SURESI := 0.7  # saniye: istasyon malzemeyi işlerken (kabuk dökülür, yumurta kırılır, tava cızırdar)
## Soyacakta dökülen kabukların rengi (işlenmemiş malzemenin dışı).
const KABUK_RENKLERI := {"sogan": Color("b0703c"), "ananas": Color("8a6a2a"), "karides": Color("ff7a52")}
const GERI_SARMA_SURESI := 0.25  # saniye: geri alınca oyun alanından geçen çizgiler
const SARSINTI_SURESI := 0.18  # saniye: aşçı duvara yürüyünce yerinde sarsılır
const PISME_SURESI := 0.9  # saniye: pizza fırına girince ateş parlar, sonra bölüm sonu penceresi açılır
const IZLEME_ADIMI := 0.22  # saniye: "Çözümü izle"de iki hamle arası
const GITME_BEKLEMESI := 0.5  # saniye: sipariş sınırı dolunca son hamle görünsün, sonra pencere açılsın
const AZ_KALDI := 5  # sipariş sayacı bu kadar hamle kalınca kırmızıya döner
const PISMIS_HAMUR := Color("ffd9a8")  # pişmiş pizzanın kabuğu: hamur çiziminin üstüne bu renk
const CIZIMLER := "res://varliklar/cizimler/%s.png"
const EKRAN := Vector2(480, 270)
const YAZI_BOYU := 10

const YONLER_OKLA := {"↑": Vector2i.UP, "↓": Vector2i.DOWN, "←": Vector2i.LEFT, "→": Vector2i.RIGHT}
const YONLER := {
	KEY_UP: Vector2i.UP, KEY_W: Vector2i.UP,
	KEY_DOWN: Vector2i.DOWN, KEY_S: Vector2i.DOWN,
	KEY_LEFT: Vector2i.LEFT, KEY_A: Vector2i.LEFT,
	KEY_RIGHT: Vector2i.RIGHT, KEY_D: Vector2i.RIGHT,
}

# Renkler: paletteki renkler tema.gd'de, burada yalnızca oyun alanına özgü olanlar.
const ARKA_PLAN := Tema.ARKA_PLAN
const DUVAR := Tema.DUVAR
const KIRMIZI := Tema.KIRMIZI
const UN_BEYAZI := Tema.UN_BEYAZI
const PEYNIR_SARISI := Tema.PEYNIR_SARISI
const FESLEGEN_YESILI := Tema.FESLEGEN_YESILI
const KONTUR := Tema.KONTUR
const HAMUR := Color("e8c98f")
const BOZUK_HAMUR := Color("8f8a5c")
const FIRIN := Color("3a3a3a")
const FIRIN_AGZI := Color("ff8c1a")
const METAL := Color("b8bcc2")
const TAHTA := Color("a0703c")
const COP_YESILI := Color("3d5a3d")
const YAG := Color("e9b949")
const KEDI := Color("e08a2e")
const KEDI_YOLU := Color(0.17, 0.11, 0.09, 0.45)

## Hamurun üstündeki katmanların sırası da budur: önce soslar, sonra peynir...
## (Bolumler.KATMAN_SIRASI ile aynı sırada.)
const MALZEME_RENKLERI := {
	"sos": KIRMIZI,
	"mayonez": Color("fbf3d4"),
	"pesto": Color("4f8a2b"),
	"bbq": Color("5a2414"),
	"peynir": PEYNIR_SARISI,
	"gorgonzola": Color("e9e4cf"),
	"beyaz_peynir": Color("fbfaf3"),
	"domates": Color("e0412f"),
	"patlican": Color("5b2a5e"),
	"ispanak": Color("2f6b2a"),
	"mantar": Color("c9a27e"),
	"enginar": Color("8fae5a"),
	"sucuk": Color("7a1f1f"),
	"salam": Color("c0392b"),
	"jambon": Color("f1a7a0"),
	"tavuk": Color("e7c08a"),
	"kavurma": Color("6b3a20"),
	"pastirma": Color("9c2f22"),
	"ton": Color("c9a98a"),
	"karides": Color("ff8f6b"),
	"biber": Color("3f9a3a"),
	"sogan": Color("c98bc4"),
	"ananas": Color("ffd54a"),
	"jalapeno": Color("2e7d32"),
	"zeytin": Color("2f2a2a"),
	"misir": Color("f5c518"),
	"yumurta": Color("fff6e0"),
	"feslegen": Color("2e8b3a"),
	"roka": Color("3c7d26"),
	"parmesan": Color("f3dc8c"),
	"kiyma": Color("7a4a32"),
	"kofte": Color("6b3b26"),
	"sosis": Color("c9714a"),
	"hindi": Color("e8b0a0"),
	"pepperoni": Color("b8321f"),
	"kasar": Color("f7d774"),
	"cheddar": Color("f29b2a"),
	"bufala": Color("fdfdf6"),
	"ricotta": Color("f6f1e3"),
	"kabak": Color("6a9a3a"),
	"brokoli": Color("3d7a2a"),
	"kurudomates": Color("9b2a1e"),
	"kozbiber": Color("d0402a"),
	"sarimsak": Color("f3ecd8"),
	"kirmizisogan": Color("8e3b6e"),
	"somon": Color("f49a6c"),
	"kalamar": Color("f1e6d2"),
	"midye": Color("3a3550"),
	"ancuez": Color("7d6a5c"),
}

## Kendi sesi olmayan istasyonlar: ızgara tava gibi cızırdar, havan bıçak gibi vurur.
const ISTASYON_SESLERI := {Bolum.IZGARA: "tava", Bolum.HAVAN: "bicak"}

## İşlenmemiş malzemelerin işlenmiş hâli: rengini ve harfini ondan alır, kare çizilir.
const HAMLAR := {
	"blok_peynir": "peynir",
	"butun_mantar": "mantar",
	"butun_sucuk": "sucuk",
	"butun_zeytin": "zeytin",
	"butun_biber": "biber",
	"butun_domates": "domates",
	"blok_parmesan": "parmesan",
	"blok_beyaz_peynir": "beyaz_peynir",
	"butun_salam": "salam",
	"butun_jalapeno": "jalapeno",
	"butun_patlican": "patlican",
	"butun_enginar": "enginar",
	"butun_sogan": "sogan",
	"butun_ananas": "ananas",
	"butun_karides": "karides",
	"butun_yumurta": "yumurta",
	"butun_tavuk": "tavuk",
	"blok_kasar": "kasar",
	"blok_cheddar": "cheddar",
	"butun_midye": "midye",
	"cig_kiyma": "kiyma",
	"cig_kofte": "kofte",
	"cig_sosis": "sosis",
	"butun_sarimsak": "sarimsak",
}

var bolum_no := 1
var bolum: Bolum
var _ofset := Vector2.ZERO
var _yazi: Font
var _cizimler := {}  # ad -> Texture2D; klasörde olmayan çizimler burada yok
var _poflar: Array[Dictionary] = []  # {"kare": Vector2i, "zaman": float}
var _islemeler: Array[Dictionary] = []  # {"kare": Vector2i, "tur": istasyon, "zaman": float}
var _sarsinti := 0.0  # kalan sarsılma süresi
var _sarsinti_yonu := Vector2.ZERO
var _zaman := 0.0  # fırınların ateşi için
var _yerler := YumusakHareket.new(_merkez)  # her şeyin ekranda göründüğü, kayarak ilerleyen yer
var _pisme := -1.0  # pizza fırına gireli geçen süre; fırında pizza yoksa eksi
var _izlenen := ""  # oynatılan çözüm; oynatılmıyorsa boş
var _izleme_sirasi := 0  # sıradaki hamlenin çözümdeki yeri
var _yolum := ""  # başlangıçtan bu yana geri alınmamış hamleler (oklarla); "Çözümünü izle" bunu oynatır
var _bitis_yolu := ""  # pizza piştiğinde _yolum
var _kendi_izleme := false  # oynatılan, oyuncunun kendi çözümü: bitince yeni sonuç yazılmaz
var _izleme_sayaci := 0.0
var _dokunma_basi = null  # Vector2: parmağın (ya da farenin) indiği yer; basılı değilse null
var _suruklerken_yurudu := false  # parmak kalkmadan sürüklenerek yüründü: bırakınca bir adım daha atılmaz
var _sevmeler := {}  # kedinin sırası -> Sevme: dokunulan kedi keyifle yaylanır, kalpler çıkar
var _cozum_izlendi := false  # bu bölüm yüklendiğinden beri çözüm izlendiyse yıldız ve rekor verilmez
var _duraklatma: ColorRect  # duraklatma penceresi (Esc ya da sağ üstteki düğme)
var _bolum_sonu: ColorRect  # "Pizza pişti!" penceresi
var _tanitim: ColorRect  # yeni mutfağın ilk bölümünde çıkan tanıtım kartı
var _ipucu := {}  # gösterilen ipucu (Ipucu.bul) ve "zaman"; gösterilmiyorsa boş
var _sure := 0.0  # istatistiğe henüz yazılmamış oynama süresi (saniye)
var _geri_sarma := -1.0  # geri alma çizgilerinin yaşı (saniye); -1 ise yok
var _son_geri := -10.0  # son geri almanın _zaman'ı
var _geri_perdesi := 1.0  # art arda geri aldıkça iner: bant geri sarılıyormuş gibi
var _ipucu_dugmesi: Button  # kendi mutfağında (düzenleyiciden) gizli: oradaki haritaların çözümü bilinmez
var _kok: Control  # menülerin katmanı; başarım şeritleri de buraya
var _ipucu_sayisi := 0  # bu denemede alınan ipucu: her biri Ipucu.BEDEL hamle sayılır
var _bedel_zamani := -1.0  # sayacın yanında uçan "+3" yazısının yaşı; görünmüyorsa eksi
var _ipucu_yolu := {}  # bu bölümün çözüm yolu (Ipucu.yol), ilk ipucunda hesaplanır
var _siparis := {}  # oynanan sipariş (Genel.aktif_siparis); sipariş oynanmıyorsa boş
var _siparis_bitti := false  # sipariş teslim edildi ya da müşteri gitti: artık hamle yapılmaz
var _musteri_resmi: Texture2D
## Müşterinin yüzleri: "mutlu", "sikkin", "kizgin", "uzgun" -> resim.
var _musteri_yuzleri := {}


func _ready() -> void:
	_yazi = Tema.metin_yazisi()
	_cizimleri_yukle()
	# Menüler oyun alanının üstünde, ayrı bir katmanda.
	var katman := CanvasLayer.new()
	add_child(katman)
	var kok := Control.new()
	kok.theme = Tema.olustur()
	kok.set_anchors_preset(Control.PRESET_FULL_RECT)
	kok.mouse_filter = Control.MOUSE_FILTER_IGNORE
	katman.add_child(kok)
	kok.add_child(_duraklat_dugmesi())
	# Alt köşelerde, başparmağın yetiştiği yerde: geri al ve baştan başla (Z ve R tuşlarının işi).
	var _g := _kose_dugmesi(kok, tr("Geri al"), tr("Hamleyi geri al (Z)"), KEY_Z, false)
	var _b := _kose_dugmesi(kok, tr("Baştan"), tr("Bölümü baştan başlat (R)"), KEY_R, true)
	_ipucu_dugmesi = _kose_dugmesi(kok, tr("İpucu"), tr("Sıradaki hamleyi göster (H). Her ipucu %d hamle sayılır.") % Ipucu.BEDEL,
			KEY_H, false, 1)
	_duraklatma = Tema.pencere()
	_duraklatma.hide()
	kok.add_child(_duraklatma)
	_bolum_sonu = Tema.pencere()
	kok.add_child(_bolum_sonu)
	_tanitim = Tema.pencere()
	_tanitim.hide()
	kok.add_child(_tanitim)
	_kok = kok
	Ses.ortam(true)
	_bolumu_yukle(Genel.secili_bolum)


func _bolumu_yukle(no: int) -> void:
	_sureyi_yaz()
	bolum_no = no
	_ipucu_dugmesi.visible = Bolumler.cozum(no) != ""
	_say("deneme")
	Genel.secili_bolum = no
	bolum = Bolumler.yukle(no)
	var boyut := Vector2(bolum.izgara.genislik, bolum.izgara.yukseklik) * KARE
	_ofset = ((EKRAN - boyut) / 2).floor()
	_duraklatma.hide()
	_bolum_sonu.hide()
	_efektleri_sil()
	_sevmeler.clear()  # yeni bölümün kedileri başka
	_yerler.esitle(bolum)
	_izlenen = ""
	_cozum_izlendi = false
	_kendi_izleme = false
	_yolum = ""
	_bitis_yolu = ""
	_siparisi_bul()
	get_viewport().gui_release_focus()
	_tanitim.hide()
	_ipucu = {}
	_ipucu_yolu = {}
	_ipucu_sayisi = 0
	_bedel_zamani = -1.0
	var tanitim := Bolumler.tanitim(no)
	if not tanitim.is_empty() and _siparis.is_empty() and not Genel.ilerleme.bitti_mi(no):
		_tanitimi_goster(tanitim)
	queue_redraw()


## Yeni mutfağın ilk bölümü: o mutfakta yeni olanları resimleriyle gösteren kart. "Başla" ile kapanır.
func _tanitimi_goster(tanitim: Dictionary) -> void:
	var icerik: VBoxContainer = _tanitim.get_meta("icerik")
	for eski in icerik.get_children():
		icerik.remove_child(eski)
		eski.queue_free()
	var mutfak: int = Bolumler.LISTE[bolum_no - 1]["mutfak"]
	icerik.add_child(Tema.yazi(tr("Yeni mutfak: %s") % Bolumler.mutfak_adi(mutfak), KIRMIZI, 15, true))
	var sira := HBoxContainer.new()
	sira.alignment = BoxContainer.ALIGNMENT_CENTER
	sira.add_theme_constant_override("separation", 8)
	icerik.add_child(sira)
	var i := 0
	for cift in tanitim["resimler"]:
		var kutu := VBoxContainer.new()
		kutu.add_theme_constant_override("separation", 0)
		var resim := TextureRect.new()
		resim.texture = _cizimler.get(cift[0])
		resim.custom_minimum_size = Vector2(40, 40)
		resim.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		resim.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		resim.pivot_offset = Vector2(20, 20)
		kutu.add_child(resim)
		var ad := Tema.yazi(tr(cift[1]), KONTUR, 8)
		kutu.add_child(ad)
		sira.add_child(kutu)
		# Resimler sırayla zıplayarak gelir.
		if Ses.ayarlar.az_hareket:
			i += 1
			continue
		resim.scale = Vector2.ZERO
		resim.create_tween().tween_property(resim, "scale", Vector2.ONE, 0.3).set_delay(0.12 * i) \
				.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		i += 1
	var metin := Tema.yazi(tr(tanitim["metin"]), KONTUR, 10)
	metin.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	metin.custom_minimum_size = Vector2(300, 0)
	icerik.add_child(metin)
	var basla := Tema.dugme(tr("Başla"), _tanitimi_kapat)
	Tema.birincil_yap(basla)
	icerik.add_child(basla)
	_tanitim.show()
	basla.grab_focus()


func _tanitimi_kapat() -> void:
	_tanitim.hide()
	get_viewport().gui_release_focus()
	queue_redraw()


## Bu bölüm tahtadan alınmış bir siparişse onu _siparis'e koyar; değilse sipariş kapanır.
func _siparisi_bul() -> void:
	_siparis = {}
	_siparis_bitti = false
	var sira := Genel.aktif_siparis
	var liste: Array = Genel.ilerleme.siparisler
	if sira >= 0 and sira < liste.size() and liste[sira]["bolum"] == bolum_no:
		_siparis = liste[sira]
		var ad: String = Siparisler.musteri(_siparis)["cizim"]
		_musteri_yuzleri.clear()
		for hal in ["mutlu", "sikkin", "kizgin", "uzgun"]:
			var yol := CIZIMLER % (ad if hal == "mutlu" else ad + "_" + hal)
			if ResourceLoader.exists(yol):
				_musteri_yuzleri[hal] = load(yol)
		_musteri_resmi = _musteri_yuzleri.get(Siparisler.hal(_siparis))
	else:
		Genel.aktif_siparis = -1


func _unhandled_input(olay: InputEvent) -> void:
	# Çözüm oynatılırken bir tuş ya da tıklama oynatmayı durdurur; oyuncu kaldığı yerden devam eder.
	if _izlenen != "":
		var basildi: bool = (olay is InputEventKey and olay.pressed and not olay.echo) \
				or (olay is InputEventMouseButton and olay.pressed) \
				or (olay is InputEventScreenTouch and olay.pressed)
		if basildi:
			_izlenen = ""
			_kendi_izleme = false  # oyuncu kaldığı yerden kendisi sürer
			get_viewport().set_input_as_handled()
		return
	if _duraklatma.visible:
		if olay.is_action_pressed("ui_cancel"):
			_devam()
			get_viewport().set_input_as_handled()
		return
	if _tanitim.visible:
		if olay.is_action_pressed("ui_cancel"):
			_tanitimi_kapat()
			get_viewport().set_input_as_handled()
		return
	# Dokunmatik ekranda dokunuşlar fare tıklaması olarak da gelir; ikisi aynı yoldan geçer.
	var fare := olay as InputEventMouseButton
	if fare and fare.button_index == MOUSE_BUTTON_LEFT:
		if fare.pressed:
			_dokunma_basi = fare.position
			_suruklerken_yurudu = false
		elif _dokunma_basi != null:
			var yon := Dokunma.yon(_dokunma_basi, fare.position, _yerler.asci)
			var kedi := -1 if _suruklerken_yurudu else _dokunulan_kedi(_dokunma_basi, fare.position)
			_dokunma_basi = null
			if kedi >= 0:  # kediye kısa bir dokunuş: aşçı yürümez, kedi sevilir
				_kediyi_sev(kedi)
			elif yon != Vector2i.ZERO and not _suruklerken_yurudu and not bolum.bitti and not _siparis_bitti:
				_hamle_yap(yon)
				queue_redraw()
		get_viewport().set_input_as_handled()
		return
	# Parmak kaldırılmadan sürüklendikçe aşçı art arda yürür: her SURUKLEME_ADIMI'nda bir kare.
	var surukleme := olay as InputEventMouseMotion
	if surukleme and _dokunma_basi != null and surukleme.button_mask & MOUSE_BUTTON_MASK_LEFT:
		var yon := Dokunma.surukleme(_dokunma_basi, surukleme.position)
		if yon != Vector2i.ZERO:
			_dokunma_basi = surukleme.position
			_suruklerken_yurudu = true
			if not bolum.bitti and not _siparis_bitti:
				_hamle_yap(yon)
				queue_redraw()
		get_viewport().set_input_as_handled()
		return
	var tus_olayi := olay as InputEventKey
	if tus_olayi == null or not tus_olayi.pressed:
		return
	if _komut(tus_olayi.physical_keycode, tus_olayi.echo):
		get_viewport().set_input_as_handled()


## Bir tuşun işi; ekrandaki geri al ve baştan düğmeleri de bunu çağırır. İşlendiyse true.
## tekrar: tuş basılı tutulunca gelen tekrarlar; yalnızca Z'de kullanılır.
func _komut(tus: Key, tekrar := false) -> bool:
	if _siparis_bitti:
		return false  # teslim edilen ya da kaçan siparişte geri alınmaz; penceredeki düğmeler seçilir
	if tus in [KEY_Z, KEY_R]:
		_ipucu = {}
	if tus == KEY_Z:
		_efektleri_sil()
		if bolum.geri_al():  # bitmiş bölümde de çalışır: pizza fırından çıkar, pencere kapanır
			_say("geri")
			_yolum = _yolum.left(-1)
			_geri_perdesi = maxf(_geri_perdesi - 0.06, 0.7) if _zaman - _son_geri < 0.7 else 1.0
			_son_geri = _zaman
			Ses.cal("geri", _geri_perdesi)
			if not Ses.ayarlar.az_hareket:
				_geri_sarma = 0.0
			_yerler.esitle(bolum)
	elif tekrar:
		return false
	elif tus == KEY_ESCAPE:
		if not bolum.bitti:
			_duraklat()
	elif bolum.bitti:
		return false  # bölüm sonu penceresindeki düğmeler fareyle ya da Enter'la seçilir
	elif YONLER.has(tus):
		_hamle_yap(YONLER[tus])
	elif tus == KEY_H:
		_ipucu_ver()
	elif tus == KEY_R:
		_efektleri_sil()
		if bolum.yeniden_basla():
			_yolum = ""
			Ses.cal("geri")
			_yerler.esitle(bolum)
	else:
		return false
	if _bolum_sonu.visible and not bolum.bitti:
		_bolum_sonu.hide()
		get_viewport().gui_release_focus()
	queue_redraw()
	return true


## Parmak (ya da fare) bir kedinin üstüne inip orada kalktıysa o kedinin sırası; değilse -1.
## Kaydırma sayılan uzun bir hareket kediyi sevmez, aşçıyı yürütür.
func _dokunulan_kedi(bas: Vector2, son: Vector2) -> int:
	if (son - bas).length() >= Dokunma.KAYDIRMA_ESIGI:
		return -1
	for i in _yerler.kediler.size():
		var yer: Vector2 = _yerler.kediler[i]
		if yer.distance_to(bas) <= KARE * 0.55 and yer.distance_to(son) <= KARE * 0.55:
			return i
	return -1


## Kediyi sever: kedi yaylanır, başından kalpler çıkar ve her zamanki miyavı duyulur.
func _kediyi_sev(i: int) -> void:
	if not _sevmeler.has(i):
		_sevmeler[i] = Sevme.new()
	_sevmeler[i].sev()
	Ses.cal("miyav")
	queue_redraw()


## Hamleyi kurallara iletir, sonucuna göre ses çalar; pizza piştiyse bölüm sonunu gösterir.
func _hamle_yap(yon: Vector2i) -> void:
	_ipucu = {}
	var kedi_onunde := bolum.kedi_mi(bolum.asci + yon)
	var onceki := bolum.malzemeler.duplicate()
	var sonuc := bolum.hamle_yap(yon)
	if sonuc != Bolum.Sonuc.GECERSIZ:
		_yolum += YONLER_OKLA.find_key(yon)
	_yerler.hamleden_sonra(bolum, onceki, yon)
	match sonuc:
		Bolum.Sonuc.GECERSIZ:
			Ses.cal("miyav" if kedi_onunde else "carpma")
			if not Ses.ayarlar.az_hareket:
				_sarsinti = SARSINTI_SURESI
				_sarsinti_yonu = Vector2(yon)
		Bolum.Sonuc.YURUDU:
			Ses.cal("adim")
		Bolum.Sonuc.MALZEME_ITTI, Bolum.Sonuc.HAMUR_ITTI:
			Ses.cal("itme")
		Bolum.Sonuc.HAMURA_EKLEDI:
			# Pizza doldukça her malzeme biraz daha ince öter: tarifin sonuna yaklaşıldığı duyulur.
			Ses.cal("hamur", 1.0 + 0.07 * (bolum.hamurdakiler.size() - 1))
			if not Ses.ayarlar.az_hareket:
				_poflar.append({"kare": bolum.hamur, "zaman": 0.0})
		Bolum.Sonuc.PIZZA_BOZULDU:
			Ses.cal("bozuldu")
			if not Ses.ayarlar.az_hareket:
				_poflar.append({"kare": bolum.hamur, "zaman": 0.0})
		Bolum.Sonuc.ISLENDI:
			var isleyen := _isleyen_istasyon(onceki)
			_islemeler.append({"kare": _islenen_kare(onceki), "tur": isleyen, "zaman": 0.0})
			Ses.cal(ISTASYON_SESLERI.get(isleyen, isleyen))
			if isleyen == Bolum.TAVA and bolum.malzemeler.get(_islemeler[-1]["kare"]) == "yumurta":
				Ses.cal("yumurta")  # önce kabuk çatlar, sonra tava cızırdar
		Bolum.Sonuc.COPE_ATILDI:
			Ses.cal("cop")
		Bolum.Sonuc.KAYDI:
			Ses.cal("kayma")
		Bolum.Sonuc.PISTI:
			Ses.cal("firin")
			_pisme = 0.0  # pencere, ateş parlayıp söndükten sonra _process'te açılır
	# Siparişin hamle sınırı doldu ama pizza fırına girmedi: müşteri gider.
	if not _siparis.is_empty() and not bolum.bitti and _hamle() >= Siparisler.sinir(_siparis):
		_siparis_bitti = true
		get_tree().create_timer(GITME_BEKLEMESI).timeout.connect(_musteri_gitti)


## Yeni kazanılan başarımlar ekranın üstünde, pencerenin önünde birer birer şerit olarak görünür.
func _basarimlari_duyur() -> void:
	var yeniler := Genel.basarimlari_denetle()
	var seritler: Array = yeniler.map(func(id): return Basarimlar.bilgi(id))
	if seritler.size() > 3:  # eski kayıtla bir anda çok başarım gelirse: ikisi ve kalanların sayısı
		seritler = [seritler[0], seritler[1], {"ad": tr("%d başarım daha") % (yeniler.size() - 2),
				"aciklama": tr("Hepsi bölüm kitabında, yıldız toplamının altında.")}]
	for i in seritler.size():
		var b: Dictionary = seritler[i]
		var serit := PanelContainer.new()
		var kutu := StyleBoxFlat.new()
		kutu.bg_color = Tema.PEYNIR_SARISI
		kutu.border_color = KONTUR
		kutu.set_border_width_all(2)
		kutu.set_content_margin_all(4)
		kutu.content_margin_left = 10
		kutu.content_margin_right = 10
		serit.add_theme_stylebox_override("panel", kutu)
		var satirlar := VBoxContainer.new()
		satirlar.add_theme_constant_override("separation", -2)
		satirlar.add_child(Tema.yazi(tr("Başarım: %s") % tr(b["ad"]), KONTUR, 11, true))
		satirlar.add_child(Tema.yazi(tr(b["aciklama"]), KONTUR, 8))
		serit.add_child(satirlar)
		serit.z_index = 50
		serit.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_kok.add_child(serit)
		serit.reset_size()
		var x := (_kok.size.x - serit.size.x) / 2
		serit.position = Vector2(x, -serit.size.y)
		var hareket := create_tween()
		hareket.tween_interval(0.4 + i * 3.0)
		hareket.tween_callback(func(): Ses.cal("tik"))
		hareket.tween_property(serit, "position:y", 4.0, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		hareket.tween_interval(2.2)
		hareket.tween_property(serit, "position:y", -serit.size.y - 4, 0.3)
		hareket.tween_callback(serit.queue_free)


## Bu bölümün oynanış istatistiğine ekler (ilerleme.istatistik); yalnızca kitaptaki bölümlerde.
func _say(alan: String, miktar := 1.0) -> void:
	if bolum_no >= 1 and bolum_no <= Bolumler.sayi():
		Genel.ilerleme.say(bolum_no, alan, miktar)


## Biriken oynama süresini istatistiğe yazar.
func _sureyi_yaz() -> void:
	if _sure > 0.0:
		_say("sure", snappedf(_sure, 0.1))
	_sure = 0.0


func _exit_tree() -> void:
	Ses.ortam(false)
	_sureyi_yaz()
	Genel.ilerleme.kaydet()


## Sayılan hamle: yapılan hamleler ve alınan ipuçlarının bedeli. İpucunun bedeli geri alınınca ya da
## baştan başlanınca silinmez (bölüm yeniden yüklenince sıfırlanır).
func _hamle() -> int:
	return bolum.hamle + _ipucu_sayisi * Ipucu.BEDEL


## Kayıtlı çözüme göre sıradaki hamleyi (ya da kaç hamle geri alınacağını) gösterir; bedeli hamle
## sayısına eklenir.
func _ipucu_ver() -> void:
	if _izlenen != "" or Bolumler.cozum(bolum_no) == "":
		return
	if _ipucu_yolu.is_empty():
		_ipucu_yolu = Ipucu.yol(bolum_no)
	_ipucu = Ipucu.bul(bolum_no, bolum, _ipucu_yolu)
	_ipucu["zaman"] = 0.0
	_ipucu_sayisi += 1
	_bedel_zamani = 0.0
	_say("ipucu")
	Ses.cal("tik")


## İpucu: aşçıdan sıradaki hamlenin yönüne zıplayan sarı ok, ya da üstte bir yazı.
func _ipucunu_ciz() -> void:
	if _ipucu.is_empty():
		return
	var t: float = _ipucu["zaman"]
	if _ipucu.has("yon"):
		var yon := Vector2(_ipucu["yon"])
		var ziplama := 0.0 if Ses.ayarlar.az_hareket else 3.0 * absf(sin(t * 6.0))
		var bas := _yerler.asci + yon * (12.0 + ziplama)
		var uc := bas + yon * 12.0
		var yan := yon.orthogonal() * 6.0
		var ok := PackedVector2Array([bas + yan * 0.45, uc - yon * 6.0 + yan * 0.45, uc - yon * 6.0 + yan, uc,
				uc - yon * 6.0 - yan, uc - yon * 6.0 - yan * 0.45, bas - yan * 0.45])
		draw_colored_polygon(ok, PEYNIR_SARISI)
		draw_polyline(ok + PackedVector2Array([ok[0]]), KONTUR, 1.5)
		return
	var metin := tr("Çözüme dönmek için %d hamle geri al (Z).") % _ipucu["geri"] if _ipucu.has("geri") \
			else tr("Bu yoldan çözüm yok gibi: baştan başla (R).")
	_yazi_ciz(Vector2(0, 46), metin, PEYNIR_SARISI, HORIZONTAL_ALIGNMENT_CENTER, EKRAN.x)


## Az önce malzeme işleyen istasyon (rende ya da bıçak): üstündeki malzeme değişen istasyon.
func _isleyen_istasyon(onceki: Dictionary) -> String:
	for kare in bolum.malzemeler:
		var tur := bolum.istasyon(kare)
		if tur in [Bolum.RENDE, Bolum.BICAK, Bolum.SOYACAK, Bolum.TAVA, Bolum.IZGARA, Bolum.HAVAN] \
				and onceki.get(kare) != bolum.malzemeler[kare]:
			return tur
	return Bolum.RENDE


## Az önce malzemenin işlendiği istasyonun karesi.
func _islenen_kare(onceki: Dictionary) -> Vector2i:
	for kare in bolum.malzemeler:
		if bolum.istasyon(kare) != "" and onceki.get(kare) != bolum.malzemeler[kare]:
			return kare
	return bolum.asci


# --- Menüler ---

## Sağ üst köşedeki duraklat düğmesi (iki dik çizgi). Tıklanınca duraklatma penceresi açılır.
## Odak almaz: ok tuşları aşçıyı yürütmeye devam etsin.
func _duraklat_dugmesi() -> Button:
	var d := Button.new()
	d.focus_mode = Control.FOCUS_NONE
	d.tooltip_text = tr("Duraklat (Esc)")
	var boy := 38.0 if Tema.dokunmatik() else 26.0  # parmakla rahat basılsın; telefonda daha da büyük
	d.position = Vector2(EKRAN.x - boy - 4, 3 if boy < 30 else 2)
	d.size = Vector2(boy, boy)
	d.pressed.connect(func():
		if not bolum.bitti and not _duraklatma.visible:
			_duraklat())
	d.draw.connect(func():
		for x in [d.size.x / 2 - 4, d.size.x / 2 + 1]:
			d.draw_rect(Rect2(x, d.size.y / 2 - 6, 3, 12), KONTUR))
	return d


## Alt köşedeki küçük düğme (geri al, baştan). Odak almaz: ok tuşları aşçıyı yürütmeye devam etsin.
func _kose_dugmesi(kok: Control, metin: String, ipucu: String, tus: Key, sagda: bool, kat := 0) -> Button:
	var d := Tema.dugme(metin, func():
		if _izlenen != "":
			_izlenen = ""
			_kendi_izleme = false
		elif not _duraklatma.visible:
			_komut(tus))
	d.focus_mode = Control.FOCUS_NONE
	d.tooltip_text = ipucu
	d.add_theme_font_size_override("font_size", 10)
	d.custom_minimum_size = Vector2(52, 24)  # parmakla rahat basılsın
	Tema.parmaga_gore(d, 12)  # telefonda daha da büyük
	kok.add_child(d)
	d.size = d.get_combined_minimum_size()
	d.position = Vector2(EKRAN.x - 4 - d.size.x if sagda else 4.0, EKRAN.y - 4 - d.size.y - kat * (d.size.y + 4))
	return d


## Duraklatma penceresini bölüme göre yeniden kurar ve açar: devam, baştan, bölüm seçimi,
## ana menü; altta önceki ve (açıksa) sonraki bölüme tek tuşla geçiş.
func _duraklat() -> void:
	var icerik: VBoxContainer = _duraklatma.get_meta("icerik")
	for eski in icerik.get_children():
		icerik.remove_child(eski)
		eski.queue_free()
	icerik.add_theme_constant_override("separation", 4)  # altı düğme ekrana sığsın
	icerik.add_child(Tema.yazi(_bolum_basligi(), KIRMIZI, 15, true))
	var devam := Tema.dugme(tr("Devam et"), _devam)
	Tema.birincil_yap(devam)
	icerik.add_child(devam)
	icerik.add_child(Tema.dugme(tr("Baştan başla"), _bastan_basla))
	if not _siparis.is_empty():
		# Siparişte çözüm izlenmez, başka bölüme geçilmez; sipariş tahtada bekler.
		icerik.add_child(Tema.dugme(tr("Siparişi bırak"), func(): Genel.ekrana_git(Genel.SIPARISLER)))
		icerik.add_child(Tema.dugme(tr("Ana menü"), func(): Genel.ekrana_git(Genel.ANA_MENU)))
		_duraklatma.show()
		devam.grab_focus()
		return
	if Bolumler.cozum(bolum_no) != "":
		var izle := Tema.dugme(tr("Çözümü izle"), _cozumu_izle)
		izle.tooltip_text = tr("Bölüm baştan başlar ve en kısa çözüm oynatılır. Bu denemede yıldız verilmez.")
		icerik.add_child(izle)
	if bolum_no == Bolumler.OZEL_NO:
		icerik.add_child(Tema.dugme(tr("Düzenleyiciye dön"), func(): Genel.ekrana_git(Genel.DUZENLEYICI)))
	else:
		icerik.add_child(Tema.dugme(tr("Bölüm seç"), func(): Genel.ekrana_git(Genel.BOLUM_SECME)))
	icerik.add_child(Tema.dugme(tr("Ana menü"), func(): Genel.ekrana_git(Genel.ANA_MENU)))
	var onceki_var := bolum_no > 1 and bolum_no <= Bolumler.sayi()
	var sonraki_var := bolum_no < Bolumler.sayi() and Genel.ilerleme.acik_mi(bolum_no + 1)
	if onceki_var or sonraki_var:
		icerik.add_child(HSeparator.new())
		var sira := HBoxContainer.new()
		sira.add_theme_constant_override("separation", 6)
		icerik.add_child(sira)
		for yon in [-1, 1]:
			if (yon == -1 and not onceki_var) or (yon == 1 and not sonraki_var):
				continue
			var no: int = bolum_no + yon
			var d := Tema.dugme(tr("◀ %d. bölüm") % no if yon == -1 else tr("%d. bölüm ▶") % no,
					func(): _bolumu_yukle(no))
			d.add_theme_font_size_override("font_size", 10)
			d.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			sira.add_child(d)
	_duraklatma.show()
	devam.grab_focus()


func _bastan_basla() -> void:
	bolum.yeniden_basla()
	_yerler.esitle(bolum)
	_devam()


## Bölümü baştan başlatıp en kısa çözümü hamle hamle oynatır (_process'te).
func _cozumu_izle() -> void:
	bolum.yeniden_basla()
	_efektleri_sil()
	_yerler.esitle(bolum)
	_bolum_sonu.hide()
	_cozum_izlendi = true
	_izlenen = Bolumler.cozum(bolum_no)
	_izleme_sirasi = 0
	_izleme_sayaci = -0.4  # ilk hamleden önce kısa bir bekleme
	_devam()


## Bölümü baştan başlatıp oyuncunun bitirdiği çözümü (geri alınanlar olmadan) hamle hamle oynatır.
func _kendi_cozumunu_izle() -> void:
	bolum.yeniden_basla()
	_efektleri_sil()
	_yerler.esitle(bolum)
	_bolum_sonu.hide()
	_kendi_izleme = true
	_izlenen = _bitis_yolu
	_yolum = ""
	_izleme_sirasi = 0
	_izleme_sayaci = -0.4
	_devam()


func _devam() -> void:
	_duraklatma.hide()
	get_viewport().gui_release_focus()
	queue_redraw()


func _bolum_sonunu_goster() -> void:
	if _kendi_izleme:  # kendi çözümünü izledi: sonuç zaten yazıldı, aynı pencere yeniden açılır
		_kendi_izleme = false
		_bolum_sonu.show()
		Ses.cal("bitti")
		return
	_bitis_yolu = _yolum
	_basarimlari_duyur.call_deferred()  # pencere kurulup kayıt yapıldıktan sonra
	if not _siparis.is_empty():
		_siparisi_teslim_et()
		return
	if _cozum_izlendi:
		_izlenmis_bolum_sonu()
		return
	if bolum_no == Bolumler.OZEL_NO:
		_ozel_bolum_sonu()
		return
	var onceki := Genel.en_iyi(bolum_no)
	var rekor := Genel.bolum_bitti(bolum_no, _hamle())
	var en_kisa: int = Bolumler.bilgi(bolum_no)["en_kisa"]
	var son_bolum := bolum_no >= Bolumler.sayi()  # Günün Pizzası'ndan sonra da sonraki bölüm yok

	var icerik: VBoxContainer = _bolum_sonu.get_meta("icerik")
	for eski in icerik.get_children():
		eski.queue_free()
	icerik.add_theme_constant_override("separation", 6)
	var baslik := HBoxContainer.new()
	baslik.alignment = BoxContainer.ALIGNMENT_CENTER
	baslik.add_theme_constant_override("separation", 6)
	baslik.add_child(_pismis_pizza())
	baslik.add_child(Tema.yazi(tr("Pizza pişti!"), KIRMIZI, 16, true))
	icerik.add_child(baslik)
	var yildiz := Bolumler.yildiz(bolum_no, _hamle())
	var yildizlar := Yildizlar.new(yildiz, 9.0)
	icerik.add_child(yildizlar)
	yildizlar.tek_tek_goster()
	icerik.add_child(Tema.yazi(tr("%d hamle (en kısa: %d)") % [_hamle(), en_kisa], KONTUR))
	if _ipucu_sayisi > 0:
		icerik.add_child(Tema.yazi(tr("%d ipucu: +%d hamle") % [_ipucu_sayisi, _ipucu_sayisi * Ipucu.BEDEL],
				KIRMIZI))
	if yildiz < 3:
		var hedef := en_kisa if yildiz == 2 else Bolumler.iki_yildiz_siniri(bolum_no)
		icerik.add_child(Tema.yazi(tr("%d yıldız için en fazla %d hamle") % [yildiz + 1, hedef], KONTUR))
	if rekor and onceki != -1:
		icerik.add_child(Tema.yazi(tr("Yeni rekor! (önceki: %d)") % onceki, FESLEGEN_YESILI))
	var paylas: Button
	if bolum_no == Bolumler.GUNLUK_NO:
		var bugun := Gunluk.bugun()
		var seri := Gunluk.seri(Genel.ilerleme.gunluk, bugun)
		icerik.add_theme_constant_override("separation", 3)  # paylaş düğmesiyle de sığsın
		var satir := tr("Seri: %d gün üst üste!") % seri if seri > 1 else tr("Yarın yeni bir Günün Pizzası var.")
		if Genel.son_seri_bahsisi > 0:
			satir += "  " + tr("Seri bahşişi: +%d") % Genel.son_seri_bahsisi
		icerik.add_child(Tema.yazi(satir, FESLEGEN_YESILI))
		var metin := Gunluk.paylasim_metni(bugun, tr(Bolumler.bilgi(bolum_no)["ad"]), _hamle(), en_kisa,
				yildiz, seri)
		paylas = Tema.dugme(tr("Sonucu paylaş"), func():
			DisplayServer.clipboard_set(metin)
			paylas.text = tr("Kopyalandı!")
			Ses.cal("tik"))
		Tema.birincil_yap(paylas)
		icerik.add_child(paylas)
	elif son_bolum:
		icerik.add_child(Tema.yazi(tr("Bütün bölümler bitti!"), FESLEGEN_YESILI))
	var ilk: Button
	if not son_bolum:
		ilk = Tema.dugme(tr("Sonraki bölüm"), func(): _bolumu_yukle(bolum_no + 1))
		Tema.birincil_yap(ilk)
		icerik.add_child(ilk)
	var tekrar := Tema.dugme(tr("Tekrar oyna"), func(): _bolumu_yukle(bolum_no))
	var sira := HBoxContainer.new()
	sira.alignment = BoxContainer.ALIGNMENT_CENTER
	sira.add_theme_constant_override("separation", 6)
	sira.add_child(tekrar)
	var izle := Tema.dugme(tr("Çözümünü izle"), _kendi_cozumunu_izle)
	izle.tooltip_text = tr("Pizzayı nasıl yaptığını baştan oynatır (geri aldıkların olmadan).")
	sira.add_child(izle)
	icerik.add_child(sira)
	icerik.add_child(Tema.dugme(tr("Bölüm seç"), func(): Genel.ekrana_git(Genel.BOLUM_SECME)))
	_bolum_sonu.show()
	Ses.cal("bitti")
	(ilk if ilk else (paylas if paylas else tekrar)).grab_focus()


## Çözüm izlenerek biten bölümün sonu: yıldız ve rekor yok, sonraki bölüm de açılmaz.
func _izlenmis_bolum_sonu() -> void:
	var icerik: VBoxContainer = _bolum_sonu.get_meta("icerik")
	for eski in icerik.get_children():
		eski.queue_free()
	var baslik := HBoxContainer.new()
	baslik.alignment = BoxContainer.ALIGNMENT_CENTER
	baslik.add_theme_constant_override("separation", 6)
	baslik.add_child(_pismis_pizza())
	baslik.add_child(Tema.yazi(tr("Pizza pişti!"), KIRMIZI, 16, true))
	icerik.add_child(baslik)
	icerik.add_child(Tema.yazi(tr("Çözümü izlediğin için bu sefer yıldız yok."), KONTUR))
	icerik.add_child(Tema.yazi(tr("Şimdi sıra sende: %d hamlede yapabilir misin?") % _hamle(), KONTUR))
	var dene := Tema.dugme(tr("Kendim deneyeyim"), func(): _bolumu_yukle(bolum_no))
	Tema.birincil_yap(dene)
	icerik.add_child(dene)
	if bolum_no < Bolumler.sayi() and Genel.ilerleme.acik_mi(bolum_no + 1):
		icerik.add_child(Tema.dugme(tr("Sonraki bölüm"), func(): _bolumu_yukle(bolum_no + 1)))
	icerik.add_child(Tema.dugme(tr("Bölüm seç"), func(): Genel.ekrana_git(Genel.BOLUM_SECME)))
	_bolum_sonu.show()
	Ses.cal("bitti")
	dene.grab_focus()


## Siparişin pizzası sınırı aşmadan fırına girdi: ilerleme kaydedilir, bahşiş eklenir, müşteri teşekkür eder.
func _siparisi_teslim_et() -> void:
	_siparis_bitti = true
	var sinir := Siparisler.sinir(_siparis)
	Genel.bolum_bitti(bolum_no, _hamle())  # bölüm de bitmiş sayılır (rekor ve sonraki bölüm)
	var sonuc := Siparisler.teslim_et(Genel.ilerleme, Genel.aktif_siparis, _hamle(),
			RandomNumberGenerator.new())
	var kazanc: int = sonuc["bahsis"]
	Genel.sabri_bitenler = sonuc["gidenler"]
	Genel.aktif_siparis = -1
	Genel.ilerleme.kaydet()
	var icerik := _pencereyi_bosalt()
	var baslik := HBoxContainer.new()
	baslik.alignment = BoxContainer.ALIGNMENT_CENTER
	baslik.add_theme_constant_override("separation", 6)
	baslik.add_child(_pismis_pizza())
	baslik.add_child(Tema.yazi(tr("Sipariş teslim edildi!"), KIRMIZI, 16, true))
	icerik.add_child(baslik)
	icerik.add_child(_musteri_satiri(tr("Ellerine sağlık, tam istediğim gibi!")))
	icerik.add_child(Tema.yazi(tr("%d hamle (sınır: %d)") % [_hamle(), sinir], KONTUR))
	icerik.add_child(Tema.yazi(tr("+%d bahşiş") % kazanc, FESLEGEN_YESILI, 12, true))
	if sonuc.get("usta_isi", false):
		icerik.add_child(Tema.yazi(tr("Usta işi! En kısa yoldan: +%d") % Siparisler.USTA_ISI_BAHSISI,
				FESLEGEN_YESILI))
	if Genel.son_seri_bahsisi > 0:
		icerik.add_child(Tema.yazi(tr("Seri bahşişi: +%d") % Genel.son_seri_bahsisi, FESLEGEN_YESILI))
	var tahta := Tema.dugme(tr("Sipariş tahtası"), func(): Genel.ekrana_git(Genel.SIPARISLER))
	Tema.birincil_yap(tahta)
	icerik.add_child(tahta)
	icerik.add_child(Tema.dugme(tr("Bölüm seç"), func(): Genel.ekrana_git(Genel.BOLUM_SECME)))
	_bolum_sonu.show()
	Ses.cal("bitti")
	tahta.grab_focus()


## Siparişin hamle sınırı doldu: müşteri gider (gün sonunda kaçan sayılır); kapıda sıra varsa yerine
## sıradaki girer.
## Bölüm, sipariş olmadan baştan oynanabilir.
func _musteri_gitti() -> void:
	if _siparis.is_empty() or bolum.bitti:
		return
	_musteri_resmi = _musteri_yuzleri.get("uzgun", _musteri_resmi)  # müşteri üzgün gider
	Genel.sabri_bitenler = Siparisler.kacir(Genel.ilerleme, Genel.aktif_siparis, RandomNumberGenerator.new())
	Genel.aktif_siparis = -1
	Genel.ilerleme.kaydet()
	var icerik := _pencereyi_bosalt()
	icerik.add_child(Tema.yazi(tr("Müşteri bekleyemedi!"), KIRMIZI, 16, true))
	icerik.add_child(_musteri_satiri(tr("%d hamle oldu, daha fazla bekleyemem.") % Siparisler.sinir(_siparis)))
	var tahta := Tema.dugme(tr("Sipariş tahtası"), func(): Genel.ekrana_git(Genel.SIPARISLER))
	Tema.birincil_yap(tahta)
	icerik.add_child(tahta)
	icerik.add_child(Tema.dugme(tr("Bölümü siparişsiz oyna"), func(): _bolumu_yukle(bolum_no)))
	_bolum_sonu.show()
	Ses.cal("bozuldu")
	tahta.grab_focus()


## Düzenleyicide yapılan ya da paylaşılan bölüm bitti: yıldız yok; hamle sayısı, varsa yapanın rekoru.
func _ozel_bolum_sonu() -> void:
	var yapanin: int = Bolumler.ozel.get("en_kisa", 0)
	Genel.bolum_bitti(bolum_no, _hamle())
	var icerik := _pencereyi_bosalt()
	var baslik := HBoxContainer.new()
	baslik.alignment = BoxContainer.ALIGNMENT_CENTER
	baslik.add_theme_constant_override("separation", 6)
	baslik.add_child(_pismis_pizza())
	baslik.add_child(Tema.yazi(tr("Pizza pişti!"), KIRMIZI, 16, true))
	icerik.add_child(baslik)
	icerik.add_child(Tema.yazi(tr("%d hamle") % _hamle(), KONTUR))
	if Genel.ozel_kendi:
		icerik.add_child(Tema.yazi(tr("Artık bu mutfağı paylaşabilirsin."), FESLEGEN_YESILI))
	elif yapanin > 0:
		var metin := tr("Yapanı geçtin! (onun: %d)") if _hamle() < yapanin \
				else (tr("Yapanla berabere: %d") if _hamle() == yapanin else tr("Yapan %d hamlede yaptı."))
		icerik.add_child(Tema.yazi(metin % yapanin, FESLEGEN_YESILI))
	var don := Tema.dugme(tr("Düzenleyiciye dön"), func(): Genel.ekrana_git(Genel.DUZENLEYICI))
	Tema.birincil_yap(don)
	icerik.add_child(don)
	icerik.add_child(Tema.dugme(tr("Tekrar oyna"), func(): _bolumu_yukle(bolum_no)))
	_bolum_sonu.show()
	Ses.cal("bitti")
	don.grab_focus()


func _pencereyi_bosalt() -> VBoxContainer:
	var icerik: VBoxContainer = _bolum_sonu.get_meta("icerik")
	for eski in icerik.get_children():
		eski.queue_free()
	return icerik


## Pencerede müşterinin resmi, adı ve söylediği.
func _musteri_satiri(soz: String) -> Control:
	var sira := HBoxContainer.new()
	sira.add_theme_constant_override("separation", 6)
	var resim := TextureRect.new()
	resim.texture = _musteri_resmi
	resim.custom_minimum_size = Vector2(44, 44)
	resim.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	resim.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	sira.add_child(resim)
	var yazilar := VBoxContainer.new()
	yazilar.add_theme_constant_override("separation", 0)
	yazilar.alignment = BoxContainer.ALIGNMENT_CENTER
	var ad := Tema.yazi(Siparisler.ad(_siparis), KONTUR, 10, true)
	ad.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	yazilar.add_child(ad)
	var soz_yazisi := Tema.yazi("“%s”" % soz, KONTUR)
	soz_yazisi.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	yazilar.add_child(soz_yazisi)
	sira.add_child(yazilar)
	return sira


## Bölüm sonu penceresindeki pişmiş pizza: altın rengi kabuk, üstünde bu bölümün malzemeleri.
## Fırından çıkar gibi küçükten büyüyerek gelir.
func _pismis_pizza() -> Control:
	var pizza := Control.new()
	pizza.custom_minimum_size = Vector2(40, 40)
	pizza.pivot_offset = Vector2(20, 20)
	pizza.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var katmanlar: Array[Texture2D] = []
	for ad in ["hamur"] + _pizza_katmanlari():
		if _cizimler.has(ad):
			katmanlar.append(_cizimler[ad])
	pizza.draw.connect(func():
		for i in katmanlar.size():
			pizza.draw_texture_rect(katmanlar[i], Rect2(Vector2.ZERO, pizza.size), false,
					PISMIS_HAMUR if i == 0 else Color.WHITE))
	pizza.scale = Vector2(0.3, 0.3)
	pizza.create_tween().tween_property(pizza, "scale", Vector2.ONE, 0.45) \
			.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	return pizza


## Hamurdaki malzemelerin pizza katmanı çizimleri, sos en altta olacak sırayla.
func _pizza_katmanlari() -> Array:
	return Bolumler.pizza_katmanlari(bolum.hamurdakiler, bolum.tarif)


# --- Canlılık efektleri ---

## Fırının ateşi sürekli yandığı için ekran her karede yeniden çizilir.
func _process(delta: float) -> void:
	_zaman += delta
	if not bolum.bitti and _izlenen == "" and not _duraklatma.visible and not _tanitim.visible:
		_sure += delta
	for pof in _poflar:
		pof["zaman"] += delta
	_poflar = _poflar.filter(func(pof: Dictionary) -> bool: return pof["zaman"] < POF_SURESI)
	for isleme in _islemeler:
		isleme["zaman"] += delta
	if not _ipucu.is_empty():
		_ipucu["zaman"] += delta
	if _geri_sarma >= 0.0:
		_geri_sarma += delta
		if _geri_sarma > GERI_SARMA_SURESI:
			_geri_sarma = -1.0
		queue_redraw()
	if _bedel_zamani >= 0.0:
		_bedel_zamani += delta
		if _bedel_zamani > 1.0:
			_bedel_zamani = -1.0
		queue_redraw()
	_islemeler = _islemeler.filter(func(i: Dictionary) -> bool: return i["zaman"] < ISLEME_SURESI)
	_sarsinti = maxf(_sarsinti - delta, 0.0)
	for sevme: Sevme in _sevmeler.values():
		sevme.ilerlet(delta)
	_yerler.ilerlet(bolum, delta)
	if _izlenen != "":
		_izleme_sayaci += delta
		if _izleme_sayaci >= IZLEME_ADIMI:
			_izleme_sayaci -= IZLEME_ADIMI
			_hamle_yap(YONLER_OKLA[_izlenen[_izleme_sirasi]])
			_izleme_sirasi += 1
			if _izleme_sirasi >= _izlenen.length() or bolum.bitti:
				_izlenen = ""
	if _pisme >= 0.0:
		var onceki := _pisme
		_pisme += delta
		if onceki < PISME_SURESI and _pisme >= PISME_SURESI and bolum.bitti:
			_bolum_sonunu_goster()
	queue_redraw()


func _efektleri_sil() -> void:
	_poflar.clear()
	_islemeler.clear()
	_sarsinti = 0.0
	_pisme = -1.0  # pişerken geri alınırsa pencere açılmaz


## Pizza fırına girince ateşin parlaması: 0'dan yükselir, PISME_SURESI sonunda yeniden 0.
func _parlama() -> float:
	if _pisme < 0.0:
		return 0.0
	return sin(clampf(_pisme / PISME_SURESI, 0.0, 1.0) * PI)


## Hamurun çevresinde dışa doğru açılıp sönen küçük un bulutları.
func _poflari_ciz() -> void:
	for pof in _poflar:
		var t: float = pof["zaman"] / POF_SURESI  # 0'dan 1'e
		var merkez := _merkez(pof["kare"])
		var renk := Color(UN_BEYAZI, 1.0 - t)
		var kenar := Color(KONTUR, 0.6 * (1.0 - t))  # beyaz zeminde de seçilsin
		for i in 6:
			var aci := TAU * i / 6.0 + 0.4
			var yer := merkez + Vector2.from_angle(aci) * (8.0 + 10.0 * t)
			var yaricap := 4.0 * (1.0 - t) + 1.5
			draw_circle(yer, yaricap + 1.0, kenar)
			draw_circle(yer, yaricap, renk)


## İstasyonda işlenen malzemenin canlandırması:
## - soyacak: soyacak malzemenin üstünden geçer, kabuk şeritleri kıvrılarak iki yana dökülür;
## - tava: yumurtanın kabuğu ikiye ayrılıp yanlara düşer; tavada yağ cızırdar, buhar yükselir;
## - rende: rendelenen tanecikler aşağı dökülür; bıçak: bıçak inip kalkar, kırıntılar sıçrar.
func _islemeleri_ciz() -> void:
	for isleme in _islemeler:
		var t: float = isleme["zaman"] / ISLEME_SURESI  # 0'dan 1'e
		var m := _merkez(isleme["kare"])
		var ad: String = bolum.malzemeler.get(isleme["kare"], "")
		var renk: Color = MALZEME_RENKLERI.get(ad, UN_BEYAZI)
		match isleme["tur"]:
			Bolum.SOYACAK:
				# Soyacağın ağzı malzemenin üstünden iki kez geçer.
				var gecis := sin(t * TAU * 2.0) * 9.0
				if t < 0.6:
					var ag := m + Vector2(gecis, -2)
					draw_line(ag + Vector2(-5, 0), ag + Vector2(5, 0), METAL, 2.5)
					draw_line(ag, ag + Vector2(3, -9), TAHTA, 2.5)
				var kabuk: Color = KABUK_RENKLERI.get(ad, renk.darkened(0.3))
				for i in 4:
					var yan := -1.0 if i % 2 == 0 else 1.0
					var bas := clampf(t * 1.4 - i * 0.12, 0.0, 1.0)
					if bas <= 0.0:
						continue
					var dus := m + Vector2(yan * (4.0 + 12.0 * bas), -2.0 + 14.0 * bas * bas)
					var a := Color(kabuk, 1.0 - clampf((t - 0.6) / 0.4, 0.0, 1.0))
					draw_arc(dus, 3.0, bas * 5.0 * yan, bas * 5.0 * yan + PI * 1.3, 8, a, 2.0)
			Bolum.TAVA, Bolum.IZGARA:
				var gorunur := 1.0 - clampf((t - 0.7) / 0.3, 0.0, 1.0)
				if ad == "yumurta" and t < 0.75:
					# Kabuğun iki yarısı ayrılıp yanlara düşer.
					var ay := t / 0.75
					for yan in [-1.0, 1.0]:
						var yer := m + Vector2(yan * (2.0 + 10.0 * ay), -8.0 - 6.0 * sin(ay * PI) + 10.0 * ay * ay)
						draw_set_transform(yer, yan * ay * 2.0)
						var yarim := PackedVector2Array()
						for k in 7:
							yarim.append(Vector2.from_angle(PI * (0.0 if yan > 0 else 1.0) + PI * k / 6.0 * yan).rotated(-PI / 2 * yan) * 3.5)
						yarim.append(Vector2(0, 1.5))
						draw_colored_polygon(yarim, Color("f4ead6", gorunur))
						draw_polyline(yarim, Color(KONTUR, gorunur), 1.0)
						draw_set_transform(Vector2.ZERO)
				# Yağ cızırdar: sıçrayan damlalar ve yükselen buhar.
				for i in 6:
					var aci := TAU * i / 6.0 + t * 2.0
					var yer := m + Vector2.from_angle(aci) * (6.0 + 6.0 * fposmod(t * 3.0 + i * 0.37, 1.0))
					draw_circle(yer, 1.1, Color(YAG.lightened(0.4), gorunur))
				for i in 3:
					var y := fposmod(t * 1.5 + i / 3.0, 1.0)
					var yer := m + Vector2(-6 + i * 6 + sin((t + i) * 9.0) * 2.0, -6 - 14.0 * y)
					draw_circle(yer, 2.0 + 2.0 * y, Color(1, 1, 1, 0.45 * (1.0 - y) * gorunur))
			Bolum.RENDE:
				for i in 6:
					var d := clampf(t * 1.5 - i * 0.08, 0.0, 1.0)
					var yer := m + Vector2(-6 + i * 2.4, 4 + 12.0 * d * d)
					draw_line(yer, yer + Vector2(1.5, 2.5), Color(renk, 1.0 - t), 1.5)
			Bolum.BICAK, Bolum.HAVAN:
				var in_ := absf(sin(t * TAU * 1.5)) * (1.0 - t)
				draw_line(m + Vector2(-7, -10 + 6 * in_), m + Vector2(7, -10 + 6 * in_), Color(METAL, 1.0 - t), 2.5)
				for i in 4:
					var aci := -PI / 2 + (i - 1.5) * 0.6
					draw_circle(m + Vector2.from_angle(aci) * (5.0 + 10.0 * t), 1.3, Color(renk, 1.0 - t))


## Aşçının sarsılırken yerinden ne kadar kaydığı: yürümek istediği yöne gidip gelir, giderek söner.
func _sarsinti_kaymasi() -> Vector2:
	if _sarsinti <= 0.0:
		return Vector2.ZERO
	var kalan := _sarsinti / SARSINTI_SURESI  # 1'den 0'a
	return _sarsinti_yonu * 3.0 * sin((1.0 - kalan) * PI * 3.0) * kalan


# --- Çizim ---

func _cizimleri_yukle() -> void:
	var adlar := ["zemin_kirmizi", "zemin_beyaz", "duvar", "yagli", "firin", "asci", "hamur", "kedi",
			Bolum.RENDE, Bolum.BICAK, Bolum.SOYACAK, Bolum.TAVA, Bolum.IZGARA, Bolum.HAVAN, Bolum.COP]
	adlar.append_array(MALZEME_RENKLERI.keys())
	adlar.append_array(HAMLAR.keys())
	for ad in MALZEME_RENKLERI:
		adlar.append("ustu_" + ad)
	adlar.append("ustu_sos_zikzak")
	for ad in adlar:
		var yol: String = CIZIMLER % ad
		if ResourceLoader.exists(yol):
			_cizimler[ad] = load(yol)


## Çizim varsa karenin ortasına (olcek: 1 = bir kare) çizer ve true döner; yoksa false.
func _cizim(ad: String, merkez: Vector2, olcek := 1.0, renk := Color.WHITE) -> bool:
	var doku: Texture2D = _cizimler.get(ad)
	if doku == null:
		return false
	var boy := Vector2(KARE, KARE) * olcek
	draw_texture_rect(doku, Rect2((merkez - boy / 2).round(), boy), false, renk)
	return true


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, EKRAN), ARKA_PLAN)
	_zemini_ciz()
	_kedi_yollarini_ciz()
	for kare in bolum.malzemeler:
		# İstasyondaki malzeme küçük ve tabaksız çizilir ki istasyon görünsün.
		var istasyonda: bool = bolum.istasyon(kare) != ""
		var yer: Vector2 = _yerler.malzemeler.get(kare, _merkez(kare))
		_malzeme_ciz(yer, bolum.malzemeler[kare], 6.0 if istasyonda else 9.0, not istasyonda)
	_hamuru_ciz()
	for giden in _yerler.kaybolanlar:  # hamura ya da çöpe giderken
		_malzeme_ciz(giden["yer"], giden["ad"], 9.0, true)
	_poflari_ciz()
	_islemeleri_ciz()
	_firin_isigini_ciz()
	for i in bolum.kediler.size():
		_kediyi_ciz(_yerler.kediler[i] if i < _yerler.kediler.size() else _merkez(bolum.kedi_konumu(i)), i)
	_asciyi_ciz()
	_ipucunu_ciz()
	_tarif_kartini_ciz()
	_sag_ustu_ciz()
	_geri_sarmayi_ciz()
	if _izlenen != "":
		var yazi := tr("Senin çözümün: %d / %d. Durdurmak için bir tuşa bas ya da dokun.") % [_izleme_sirasi,
				_izlenen.length()] if _kendi_izleme else tr("Çözüm oynatılıyor. Durdurmak için bir tuşa bas ya da dokun.")
		_yazi_ciz(Vector2(0, EKRAN.y - 6), yazi,
				PEYNIR_SARISI, HORIZONTAL_ALIGNMENT_CENTER, EKRAN.x)


func _kare(kare: Vector2i) -> Rect2:
	return Rect2(_ofset + Vector2(kare * KARE), Vector2(KARE, KARE))


func _merkez(kare: Vector2i) -> Vector2:
	return _kare(kare).get_center()


func _zemini_ciz() -> void:
	for x in bolum.izgara.genislik:
		for y in bolum.izgara.yukseklik:
			var kare := Vector2i(x, y)
			var alan := _kare(kare)
			var merkez := alan.get_center()
			if bolum.izgara.duvar_mi(kare):
				if not _cizim("duvar", merkez):
					draw_rect(alan, DUVAR)
			elif bolum.firin_mi(kare):
				if not _cizim("firin", merkez):
					draw_rect(alan, FIRIN)
					draw_rect(alan.grow(-6), FIRIN.darkened(0.4))
					var agiz := Rect2(alan.position + Vector2(9, 16), Vector2(14, 9))
					draw_rect(agiz, FIRIN_AGZI)
				# Fırın çiziminin ağzındaki korun üstünde canlı ateş; her fırın kendi ritminde yanar.
				# Pizza bu fırına girince ateş bir an harlanır.
				var harl := _parlama() if bolum.bitti and kare == bolum.hamur else 0.0
				Alev.ciz(self, alan.position + Vector2(16.25, 28), 15 * (1.0 + 0.3 * harl),
						17 * (1.0 + 0.8 * harl), _zaman * (1.0 + harl), x * 3.1 + y * 1.7)
			else:
				if bolum.yagli_mi(kare):
					if not _cizim("yagli", merkez):
						_yagi_ciz(alan)
				elif Ses.ayarlar.sade_zemin:
					draw_rect(alan, SADE_ZEMIN[(x + y) % 2])
				elif not _cizim("zemin_kirmizi" if (x + y) % 2 == 0 else "zemin_beyaz", merkez):
					draw_rect(alan, KIRMIZI if (x + y) % 2 == 0 else UN_BEYAZI)
				var istasyon := bolum.istasyon(kare)
				if istasyon != "" and not _cizim(istasyon, merkez):
					_istasyonu_ciz(alan, istasyon)


## Yağlı zemin damalı değil, tek renk: hangi karelerin kaygan olduğu bir bakışta görünsün.
func _yagi_ciz(alan: Rect2) -> void:
	draw_rect(alan, YAG)
	# Parlama çizgileri: kaygan olduğu anlaşılsın.
	var p := alan.position
	draw_line(p + Vector2(6, 22), p + Vector2(14, 14), Color(1, 1, 1, 0.7), 1.5)
	draw_line(p + Vector2(16, 26), p + Vector2(26, 16), Color(1, 1, 1, 0.7), 1.5)


## Kedinin gidip geldiği yol, kesikli çizgiyle; oyuncu kedinin nereye gideceğini görsün.
func _kedi_yollarini_ciz() -> void:
	for i in bolum.kediler.size():
		var yol: Array = bolum.kedi_yolu(i)
		for j in yol.size():
			var merkez := _merkez(yol[j])
			draw_circle(merkez, 2.0, KEDI_YOLU)
			if j > 0:
				draw_dashed_line(_merkez(yol[j - 1]), merkez, KEDI_YOLU, 1.5, 3.0)


## i: kedinin sırası. Sevilen kedi tabanı yerinde kalarak yaylanır, başından kalpler yükselir.
func _kediyi_ciz(merkez: Vector2, i: int) -> void:
	var sevme: Sevme = _sevmeler.get(i)
	var az: bool = Ses.ayarlar.az_hareket
	var taban := merkez + Vector2(0, KARE * 0.4)
	draw_set_transform(taban, 0.0, sevme.olcek(az) if sevme else Vector2.ONE)
	_kedi_govdesi(merkez - taban)
	draw_set_transform(Vector2.ZERO)
	if sevme:
		sevme.kalpleri_ciz(self, merkez + Vector2(0, -KARE * 0.42), 8.0, az)


func _kedi_govdesi(merkez: Vector2) -> void:
	if _cizim("kedi", merkez):
		return
	# Kulaklar
	for yan in [-1, 1]:
		var kulak := PackedVector2Array([
			merkez + Vector2(yan * 8, -3), merkez + Vector2(yan * 7, -12), merkez + Vector2(yan * 2, -7)])
		draw_colored_polygon(kulak, KEDI)
		draw_polyline(kulak + PackedVector2Array([kulak[0]]), KONTUR, 1.0)
	_yuvarlak(merkez, 8.5, KEDI)
	# Gözler ve bıyıklar
	draw_circle(merkez + Vector2(-3, -1), 1.3, KONTUR)
	draw_circle(merkez + Vector2(3, -1), 1.3, KONTUR)
	for yan in [-1, 1]:
		draw_line(merkez + Vector2(yan * 3, 3), merkez + Vector2(yan * 11, 2), KONTUR, 1.0)
		draw_line(merkez + Vector2(yan * 3, 4), merkez + Vector2(yan * 11, 6), KONTUR, 1.0)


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
	# Çizimler kendi kenar çizgileriyle zeminden ayrılır; tabak ve harf gerekmez.
	if _cizim(ad, merkez, 0.95 if tabak else 0.6):
		return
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


## Pizza fırına girince fırının çevresine yayılıp sönen sıcak ışık.
func _firin_isigini_ciz() -> void:
	var harl := _parlama()
	if harl <= 0.0 or not bolum.bitti:
		return
	var merkez := _merkez(bolum.hamur)
	for i in 4:
		draw_circle(merkez, 14.0 + i * 9.0, Color(1.0, 0.62, 0.2, 0.13 * harl))


func _hamuru_ciz() -> void:
	var merkez := _yerler.hamur
	# Pişerken pizza fırının ağzında küçülüp kaybolur.
	var olcek := 1.0
	var gorunur := 1.0
	if bolum.bitti and _pisme >= 0.0:
		var t := clampf((_pisme - 0.08) / 0.3, 0.0, 1.0)
		if t >= 1.0:
			return
		olcek = 1.0 - 0.45 * t
		gorunur = 1.0 - t
	var bozuk_renk := Color("a8a070")  # bozuk hamur küflü, yeşilimsi görünür
	var boya := Color(bozuk_renk if bolum.bozuk else Color.WHITE, gorunur)
	if not _cizim("hamur", merkez, olcek, boya):
		_yuvarlak(merkez, 13.0, BOZUK_HAMUR if bolum.bozuk else HAMUR)
	# Tarif malzemeleri pizzanın katmanları olarak, hep aynı sırayla: önce sos, sonra peynir...
	# Ketçapla mayonezin birlikte olduğu bölümlerde ketçap da şişeden zikzak sıkılır.
	var sos_katmani := "ustu_sos_zikzak" if "mayonez" in bolum.tarif else "ustu_sos"
	var digerleri: Array = []
	for ad in MALZEME_RENKLERI:
		var katman: String = sos_katmani if ad == "sos" else "ustu_" + ad
		if ad in bolum.hamurdakiler and not _cizim(katman, merkez, olcek, boya):
			digerleri.append(ad)  # katman çizimi yoksa küçük hâliyle
	# İşlenmemiş malzemeler (pizzayı bozanlar) küçük hâlleriyle, katmanların üstünde.
	for ad in bolum.hamurdakiler:
		if not MALZEME_RENKLERI.has(ad):
			digerleri.append(ad)
	var adet := digerleri.size()
	for i in adet:
		var aci := TAU * i / adet - PI / 2
		var yer := merkez + (Vector2.from_angle(aci) * 6.0 if adet > 1 else Vector2.ZERO)
		var ad: String = digerleri[i]
		if not _cizim(ad, yer, 0.45):
			var renk: Color = MALZEME_RENKLERI.get(HAMLAR.get(ad, ad), Color.MAGENTA)
			draw_circle(yer, 3.5, renk)
	if bolum.bozuk:
		draw_line(merkez + Vector2(-7, -7), merkez + Vector2(7, 7), KONTUR, 2.0)
		draw_line(merkez + Vector2(7, -7), merkez + Vector2(-7, 7), KONTUR, 2.0)


func _asciyi_ciz() -> void:
	var yer := _yerler.asci + _sarsinti_kaymasi()
	if _cizim("asci", yer):
		return
	var merkez := yer + Vector2(0, 3)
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
	draw_string(Tema.baslik_yazisi(), Vector2(kart.position.x, 16), tr("Tarif"), HORIZONTAL_ALIGNMENT_CENTER,
			kart.size.x, 11, KIRMIZI)
	var y := 20.0
	for ad in bolum.tarif:
		var kutu := Rect2(9, y + 3, 8, 8)
		if ad in bolum.hamurdakiler:
			draw_rect(kutu, FESLEGEN_YESILI)
		draw_rect(kutu, KONTUR, false, 1.0)
		# Uzun adlar ("Barbekü sosu", "Beyaz peynir") karta sığsın diye küçülür.
		var metin := Bolumler.malzeme_adi(ad)
		var boy := YAZI_BOYU
		while boy > 7 and _yazi.get_string_size(metin, HORIZONTAL_ALIGNMENT_LEFT, -1, boy).x > kart.end.x - 23:
			boy -= 1
		draw_string(_yazi, Vector2(21, y + 11), metin, HORIZONTAL_ALIGNMENT_LEFT, -1, boy, KONTUR)
		y += SATIR
	if bolum.bozuk:
		_yazi_ciz(Vector2(9, y + 11), tr("Bozuldu!"), KIRMIZI)
		_yazi_ciz(Vector2(9, y + 11 + SATIR), tr("Z: geri al"), KONTUR)


## "12. Margherita"; Günün Pizzası'nda ve düzenleyicinin bölümünde numarasız.
func _bolum_basligi() -> String:
	if bolum_no > Bolumler.sayi():  # Günün Pizzası ya da düzenleyicinin bölümü
		return Bolumler.bolum_adi(bolum_no)
	return "%d. %s" % [bolum_no, Bolumler.bolum_adi(bolum_no)]


## Sağ üstte, duraklat düğmesinin solunda: bölümün numarası ve adı, altında hamle sayısı.
## Geri alınınca oyun alanının üstünden yukarı akan soluk çizgiler ve köşede ◀◀: bant geri sarılıyor.
func _geri_sarmayi_ciz() -> void:
	if _geri_sarma < 0.0:
		return
	var t := _geri_sarma / GERI_SARMA_SURESI
	var alan := _kare(Vector2i.ZERO).merge(_kare(Vector2i(bolum.izgara.genislik - 1, bolum.izgara.yukseklik - 1)))
	var renk := Color(1, 1, 1, 0.16 * (1.0 - t))
	var y := alan.position.y + 8.0 - fmod(t * 40.0, 8.0)
	while y < alan.end.y:
		draw_line(Vector2(alan.position.x, y), Vector2(alan.end.x, y), renk, 1.0)
		y += 8.0
	var ok := Color(1, 1, 1, 0.7 * (1.0 - t))
	var k := alan.position + Vector2(6, 6)
	for i in 2:
		var x := k.x + i * 7
		draw_colored_polygon(PackedVector2Array([Vector2(x, k.y + 4), Vector2(x + 7, k.y), Vector2(x + 7, k.y + 8)]), ok)


func _sag_ustu_ciz() -> void:
	var sag := EKRAN.x - (44 if Tema.dokunmatik() else 32)  # duraklat düğmesinin solunda
	draw_string(Tema.baslik_yazisi(), Vector2(sag - 160, 16),
			_bolum_basligi(), HORIZONTAL_ALIGNMENT_RIGHT, 160, 11, UN_BEYAZI)
	_yazi_ciz(Vector2(sag - 100, 29), tr("Hamle: %d") % _hamle(), PEYNIR_SARISI,
			HORIZONTAL_ALIGNMENT_RIGHT, 100)
	if _bedel_zamani >= 0.0:  # ipucunun bedeli: sayacın solundan yukarı uçup söner
		var renk := KIRMIZI.lightened(0.45)
		renk.a = 1.0 - _bedel_zamani * _bedel_zamani
		_yazi_ciz(Vector2(sag - 150, 29 - 10 * _bedel_zamani), "+%d" % Ipucu.BEDEL, renk,
				HORIZONTAL_ALIGNMENT_RIGHT, 40)
	if not _siparis.is_empty():
		# Siparişte: duraklat düğmesinin altında müşteri ve kalan hamle (haritaların hiç girmediği şeritte).
		var kalan := maxi(Siparisler.sinir(_siparis) - _hamle(), 0)
		var renk := KIRMIZI.lightened(0.25) if kalan <= AZ_KALDI else UN_BEYAZI
		var serit := Rect2(EKRAN.x - 30, 30, 26, 60)
		var yuz: Texture2D = _musteri_resmi
		if kalan <= AZ_KALDI and not _siparis_bitti:  # hamle azaldıkça müşteri huzursuzlanır
			yuz = _musteri_yuzleri.get("kizgin" if kalan <= 2 else "sikkin", yuz)
		if yuz:
			draw_texture_rect(yuz, Rect2(serit.position, Vector2(26, 26)), false)
		draw_string(Tema.baslik_yazisi(), Vector2(serit.position.x - 4, 72), str(kalan),
				HORIZONTAL_ALIGNMENT_CENTER, serit.size.x + 8, 16, renk)
		draw_string(_yazi, Vector2(serit.position.x - 4, 82), tr("kaldı"),
				HORIZONTAL_ALIGNMENT_CENTER, serit.size.x + 8, 8, renk)

