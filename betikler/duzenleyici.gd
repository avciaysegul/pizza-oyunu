extends Control
## Bölüm düzenleyici: oyuncu kendi mutfağını çizer, pişirip dener, kodunu (web'de bağlantısını)
## arkadaşına gönderir.
##
## Solda ızgara, sağda malzeme paleti. Sol tık seçili şeyi koyar (sürükleyerek boyanır), sağ tık
## kareyi boş zemine çevirir. Aşçı ve hamur tek olur: yeniden konunca eskisi kalkar. Tarif haritadaki
## malzemelerden çıkar (bütün gelenler işlenmiş hâlleriyle).
##
## Kedi (K) ve yolu (:) da konabilir; yol dallanmamalı, her yolda tek kedi olmalı. Geri al (Ctrl+Z)
## son fırça darbesini, temizlemeyi ya da boyut değişikliğini geri alır. Izgara EN_AZ ile GENISLIK x
## YUKSEKLIK arasında büyütülüp küçültülür; kenarlar hep duvardır.
##
## Telefonda (dokunmatik ekranda) palet kutuları büyür ve sayfalara bölünür (◀ ▶), düğmeler parmak
## boyunda olur; ızgarada parmak bir kareden biraz kaymadıkça yan kareler boyanmaz.
##
## Paylaşmak için önce yapanın kendisi pizzayı pişirmeli: böylece paylaşılan her harita çözülebilir,
## kodda yapanın hamle sayısı da rekor olarak gider.

const Bolum := preload("res://betikler/bolum.gd")
const Bolumler := preload("res://betikler/bolumler.gd")
const Harita := preload("res://betikler/harita.gd")
const Tema := preload("res://betikler/tema.gd")
const Gunluk := preload("res://betikler/gunluk.gd")

const GENISLIK := 12  # en büyük
const YUKSEKLIK := 8
const EN_AZ := Vector2i(5, 4)
const GECMIS_SINIRI := 50
const KARE := 22
const IZGARA_YERI := Vector2(10, 34)
const PALET_YERI := Vector2(290, 34)
const PALET_KARE := 16
const PALET_SUTUN := 11  # 88 kutu: 8 satır
const KOD_ONEKI := "PZ1."
const KONTUR := Color("2b1d16")
const SECILI := Color("ffd23f")

## Paletin ilk satırları: zemin ve araçlar. Arkasından Harita.MALZEMELER'in hepsi gelir.
const ARACLAR := ["#", ".", "@", "D", "F", "~", "R", "B", "S", "V", "I", "0", "C", "K", ":"]
const ARAC_CIZIMLERI := {"#": "duvar", ".": "zemin_beyaz", "@": "asci", "D": "hamur", "F": "firin",
		"~": "yagli", "R": Bolum.RENDE, "B": Bolum.BICAK, "S": Bolum.SOYACAK, "V": Bolum.TAVA, "I": Bolum.IZGARA,
		"0": Bolum.HAVAN, "C": Bolum.COP,
		"K": "kedi"}
const ARAC_ADLARI := {"#": "Duvar", ".": "Zemin", "@": "Aşçı", "D": "Hamur", "F": "Fırın", "~": "Yağlı zemin",
		"R": "Rende", "B": "Bıçak", "S": "Soyacak", "V": "Tava", "I": "Izgara", "0": "Havan", "C": "Çöp", "K": "Kedi",
		":": "Kedi yolu"}
## Zorluk tahmini: yapanın hamle sayısı kitaptaki bölümlerin en kısa çözümleri arasında nereye düşüyor.
const ZORLUKLAR := [[0.25, "Kolay"], [0.5, "Orta"], [0.8, "Zor"], [1.01, "Çok zor"]]

var _palet: Array = []  # harfler, paletteki sırayla
var _secili := "#"
var _cizimler := {}
var _boyuyor := ""  # sürüklerken konan harf; boyamıyorsa ""
var _durum: Label
var _paylas: Button
var _geri_al: Button
var _boyut_yazilari: Array[Label] = []  # genişlik ve yükseklik sayıları
var _gecmis: Array = []  # [{"harita": satırlar, "rekor": int}, ...], en yenisi sonda
## Paletin yerleşimi: bilgisayarda bütün palet tek parça; telefonda büyük kutular, sayfa sayfa.
var _palet_yeri := PALET_YERI
var _palet_kare := PALET_KARE
var _palet_sutun := PALET_SUTUN
var _sayfa_boyu := 0  # bir sayfadaki kutu sayısı; 0: palet tek sayfa
var _sayfa := 0
var _sayfa_yazisi: Label
var _sayfa_dugmeleri: Array[Button] = []
var _bas_noktasi := Vector2.ZERO  # parmağın ızgaraya indiği yer
const SURUKLEME_ESIGI := 10.0  # telefonda parmak bu kadar kaymadan sürükleyip boyamaz (titreme)


func _ready() -> void:
	theme = Tema.olustur()
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_palet = ARACLAR.duplicate()
	_palet.append_array(Harita.MALZEMELER.keys())
	for c in _palet:
		var ad: String = ARAC_CIZIMLERI.get(c, Harita.MALZEMELER.get(c, ""))
		var yol := "res://varliklar/cizimler/%s.png" % ad
		if ResourceLoader.exists(yol):
			_cizimler[c] = load(yol)
	if ResourceLoader.exists("res://varliklar/cizimler/zemin_kirmizi.png"):
		_cizimler["kirmizi"] = load("res://varliklar/cizimler/zemin_kirmizi.png")
	if Genel.duzenlenen.is_empty():
		Genel.duzenlenen = bos_harita()
	var dokunmatik := Tema.dokunmatik()
	if dokunmatik:  # 7 sütun x 4 satır büyük kutu; altında sayfa düğmeleri
		_palet_yeri = Vector2(284, 28)
		_palet_kare = 26
		_palet_sutun = 7
		_sayfa_boyu = _palet_sutun * 4

	var baslik := Tema.yazi(tr("Mutfağını kur"), Tema.PEYNIR_SARISI, 14, true)
	baslik.position = Vector2(10, 4)
	add_child(baslik)
	_durum = Tema.yazi("", Tema.UN_BEYAZI, 9)
	_durum.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_durum.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_durum.position = Vector2(PALET_YERI.x, 214)
	_durum.size = Vector2(PALET_SUTUN * PALET_KARE, 24)
	if dokunmatik:  # sağ taraf palete ve düğmelere gitti: durum ızgaranın altında
		_durum.position = Vector2(10, 214)
		_durum.size = Vector2(GENISLIK * KARE, 20)
	add_child(_durum)
	if _sayfa_boyu > 0:
		_sayfa = _palet.find(_secili) / _sayfa_boyu
		var sira := HBoxContainer.new()
		sira.add_theme_constant_override("separation", 4)
		sira.position = Vector2(_palet_yeri.x, _palet_yeri.y + 4 * _palet_kare + 4)
		add_child(sira)
		for yon in [-1, 1]:
			var d := Tema.dugme("◀" if yon < 0 else "▶", func(): _sayfayi_cevir(yon))
			d.focus_mode = Control.FOCUS_NONE
			d.custom_minimum_size = Vector2(56, 30)
			d.add_theme_font_size_override("font_size", 12)
			_sayfa_dugmeleri.append(d)
			sira.add_child(d)
			if yon < 0:
				_sayfa_yazisi = Tema.yazi("", Tema.UN_BEYAZI, 10, true)
				_sayfa_yazisi.custom_minimum_size = Vector2(_palet_sutun * _palet_kare - 2 * 56 - 8, 30)
				_sayfa_yazisi.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
				sira.add_child(_sayfa_yazisi)

	# Boyut: paletin altında iki satır, "Genişlik  −  12  +" ve "Yükseklik  −  7  +".
	for satir in [["Genişlik", Vector2i(1, 0)], ["Yükseklik", Vector2i(0, 1)]]:
		var yon: Vector2i = satir[1]
		var kutu := HBoxContainer.new()
		kutu.add_theme_constant_override("separation", 6)
		kutu.position = Vector2(PALET_YERI.x, 166 + yon.y * 25)  # paletin altında; satırlar üst üste binmesin
		if dokunmatik:  # sayfa düğmelerinin altında, parmak boyunda
			kutu.position = Vector2(_palet_yeri.x, 168 + yon.y * 34)
		add_child(kutu)
		var ad := Tema.yazi(tr(satir[0]), Tema.UN_BEYAZI, 9, true)
		ad.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		ad.custom_minimum_size.x = 62
		kutu.add_child(ad)
		var sayi := Tema.yazi("", Tema.PEYNIR_SARISI, 10, true)
		sayi.custom_minimum_size.x = 18
		for fark in [-1, 1]:
			var d := Tema.dugme("−" if fark < 0 else "+", func(): _boyutlandir(yon * fark))
			d.add_theme_font_size_override("font_size", 9)
			d.custom_minimum_size.x = 26  # parmakla rahat basılsın
			if dokunmatik:
				d.custom_minimum_size = Vector2(44, 32)
				d.add_theme_font_size_override("font_size", 14)
			d.focus_mode = Control.FOCUS_NONE
			kutu.add_child(d)
			if fark < 0:
				kutu.add_child(sayi)
		_boyut_yazilari.append(sayi)

	var alt := HBoxContainer.new()
	alt.add_theme_constant_override("separation", 5)
	alt.position = Vector2(10, 240 if not dokunmatik else 235)
	add_child(alt)
	var pisir := Tema.dugme(tr("Pişir ve dene"), _pisir)
	Tema.birincil_yap(pisir)
	for d: Button in [Tema.dugme(tr("Ana menü"), func(): Genel.ekrana_git(Genel.ANA_MENU)), pisir,
			Tema.dugme(tr("Temizle"), _temizle)]:
		d.add_theme_font_size_override("font_size", 9)
		d.focus_mode = Control.FOCUS_NONE
		Tema.parmaga_gore(d, 11, 34)
		alt.add_child(d)
	_geri_al = Tema.dugme(tr("Geri al"), geri_al)
	_geri_al.tooltip_text = "Ctrl+Z"
	_geri_al.add_theme_font_size_override("font_size", 9)
	_geri_al.focus_mode = Control.FOCUS_NONE
	Tema.parmaga_gore(_geri_al, 11, 34)
	alt.add_child(_geri_al)
	_paylas = Tema.dugme(tr("Paylaş"), _paylas_bas)
	_paylas.add_theme_font_size_override("font_size", 9)
	_paylas.focus_mode = Control.FOCUS_NONE
	Tema.parmaga_gore(_paylas, 11, 34)
	alt.add_child(_paylas)
	_guncelle()


## Kenarları duvar, içi boş zemin bir harita: satırlar.
static func bos_harita() -> Array:
	var satirlar := []
	for y in YUKSEKLIK:
		var satir := ""
		for x in GENISLIK:
			satir += "#" if x == 0 or y == 0 or x == GENISLIK - 1 or y == YUKSEKLIK - 1 else "."
		satirlar.append(satir)
	return satirlar


## Haritadaki malzemelerin işlenmiş hâlleri, pizzanın katman sırasıyla: tarif.
static func tarif_bul(satirlar: Array) -> Array:
	var islenmis := {}
	for istasyon in Bolum.ISLEMLER:
		islenmis.merge(Bolum.ISLEMLER[istasyon])
	var bulunan := {}
	for satir: String in satirlar:
		for c in satir:
			if Harita.MALZEMELER.has(c):
				var ad: String = Harita.MALZEMELER[c]
				bulunan[islenmis.get(ad, ad)] = true
	var tarif := []
	for ad in Bolumler.KATMAN_SIRASI:
		if bulunan.has(ad):
			tarif.append(ad)
	return tarif


## Haritanın oynanabilir olup olmadığı: "" ya da oyuncuya gösterilecek sorun.
static func sorun(satirlar: Array) -> String:
	var metin := "\n".join(PackedStringArray(satirlar))
	if not "@" in metin:
		return "Aşçıyı koy."
	if not "D" in metin:
		return "Hamuru koy."
	if not "F" in metin:
		return "Fırını koy."
	if tarif_bul(satirlar).is_empty():
		return "En az bir malzeme koy."
	var hata := Harita.denetle(metin)
	if hata.begins_with("kedi yolu dallanıyor"):
		return "Kedi yolu dallanmamalı."
	if hata.begins_with("kedi yolu kapalı"):
		return "Kedi yolu halka olmamalı: iki ucu olsun."
	if hata.begins_with("bir kedi yolunda iki kedi"):
		return "Bir yolda tek kedi olmalı."
	if hata.begins_with("kedisiz kedi yolu"):
		return "Kedi yoluna bir kedi koy."
	if hata != "":
		return "Harita kurallara uymuyor."
	return ""


## Yapanın hamle sayısına göre zorluk: "Kolay", "Orta", "Zor" ya da "Çok zor" (çevrilmemiş).
static func zorluk(rekor: int) -> String:
	var daha_kisa := Bolumler.LISTE.filter(func(b): return b["en_kisa"] < rekor).size()
	var oran := float(daha_kisa) / Bolumler.LISTE.size()
	for z in ZORLUKLAR:
		if oran < z[0]:
			return z[1]
	return ZORLUKLAR[-1][1]


## Haritayı en x boy yapar: kenarlar duvar, eski iç kareler yerinde kalır, yeni yerler boş zemin.
static func boyutlandir(satirlar: Array, en: int, boy: int) -> Array:
	var eski_en: int = String(satirlar[0]).length()
	var yeni := []
	for y in boy:
		var satir := ""
		for x in en:
			if x == 0 or y == 0 or x == en - 1 or y == boy - 1:
				satir += "#"
			elif x < eski_en - 1 and y < satirlar.size() - 1:
				satir += String(satirlar[y])[x]
			else:
				satir += "."
		yeni.append(satir)
	return yeni


## Paylaşma kodu: "PZ1." ve haritayla yapanın hamle sayısı, URL'de bozulmayan base64 ile.
static func kod(satirlar: Array, rekor: int) -> String:
	# Satırlar "\n" ile birleşir: "/" artık közlenmiş biberin harfi. Eski kodlar "/" ile birleşmişti.
	var veri := JSON.stringify({"h": "\n".join(PackedStringArray(satirlar)), "r": rekor})
	return KOD_ONEKI + Marshalls.utf8_to_base64(veri).replace("+", "-").replace("/", "_").replace("=", "")


## kod()'un tersi: {"harita": satırlar, "rekor": hamle}; kod bozuksa ya da harita oynanamazsa {}.
static func koddan(metin: String) -> Dictionary:
	metin = metin.strip_edges()
	var i := metin.find(KOD_ONEKI)
	if i == -1:
		return {}
	var govde := metin.substr(i + KOD_ONEKI.length()).replace("-", "+").replace("_", "/")
	var son := govde.find("&")
	if son != -1:
		govde = govde.substr(0, son)
	if govde.is_empty() or not RegEx.create_from_string("^[A-Za-z0-9+/]+$").search(govde):
		return {}
	while govde.length() % 4 != 0:
		govde += "="
	var json := JSON.new()  # parse_string bozuk kodda konsola hata yazar; bu yazmaz
	if json.parse(Marshalls.base64_to_utf8(govde)) != OK:
		return {}
	var veri: Variant = json.data
	if not veri is Dictionary or not veri.get("h") is String:
		return {}
	var h := String(veri["h"])
	var satirlar := Array(h.split("\n" if "\n" in h else "/"))
	if satirlar.size() > 12 or satirlar.any(func(s): return String(s).length() > 16) or sorun(satirlar) != "":
		return {}
	var rekor: Variant = veri.get("r")
	return {"harita": satirlar, "rekor": int(rekor) if (rekor is float or rekor is int) and rekor > 0 else 0}


## Oynanacak özel bölümü Bolumler.ozel'e kurar.
static func ozel_bolum(satirlar: Array, rekor: int, ad: String) -> Dictionary:
	return {"ad": ad, "tarif": tarif_bul(satirlar), "harita": satirlar.duplicate(), "en_kisa": rekor,
			"cozum": "", "mutfak": 0}


func _pisir() -> void:
	var s := sorun(Genel.duzenlenen)
	if s != "":
		_durum.text = tr(s)
		Ses.cal("bozuldu")
		return
	Genel.ozel_oyna(ozel_bolum(Genel.duzenlenen, 0, tr("Senin pizzan")), true)


## Değişiklikten önce çağrılır: geri al bu hâle döner.
func _hatirla() -> void:
	_gecmis.append({"harita": Genel.duzenlenen.duplicate(), "rekor": Genel.duzenlenen_rekor})
	if _gecmis.size() > GECMIS_SINIRI:
		_gecmis.pop_front()


func geri_al() -> void:
	if _gecmis.is_empty():
		return
	var son: Dictionary = _gecmis.pop_back()
	Genel.duzenlenen = son["harita"]
	Genel.duzenlenen_rekor = son["rekor"]
	Ses.cal("tik")
	_guncelle()


func _boyutlandir(fark: Vector2i) -> void:
	var en: int = String(Genel.duzenlenen[0]).length() + fark.x
	var boy: int = Genel.duzenlenen.size() + fark.y
	if en < EN_AZ.x or boy < EN_AZ.y or en > GENISLIK or boy > YUKSEKLIK:
		Ses.cal("bozuldu")
		return
	_hatirla()
	Genel.duzenlenen = boyutlandir(Genel.duzenlenen, en, boy)
	Genel.duzenlenen_rekor = 0
	Ses.cal("tik")
	_guncelle()


func _temizle() -> void:
	_hatirla()
	Genel.duzenlenen = bos_harita()
	Genel.duzenlenen_rekor = 0
	_guncelle()


func _paylas_bas() -> void:
	# Bağlantı her zaman web oyununa gider (bilgisayar sürümünde de): açan, mutfağı tarayıcıda oynar.
	var adres := Gunluk.ADRES
	if OS.has_feature("web"):
		var burasi: Variant = JavaScriptBridge.eval("window.location.origin + window.location.pathname")
		if burasi is String:
			adres = burasi
	DisplayServer.clipboard_set("%s?harita=%s" % [adres, kod(Genel.duzenlenen, Genel.duzenlenen_rekor)])
	_durum.text = tr("Bağlantı kopyalandı: arkadaşına gönder.")
	Ses.cal("tik")


func _guncelle() -> void:
	var tarif := tarif_bul(Genel.duzenlenen)
	var s := sorun(Genel.duzenlenen)
	if s != "":
		_durum.text = tr(s)
	elif Genel.duzenlenen_rekor > 0:
		_durum.text = tr("Senin rekorun: %d hamle. Zorluk tahmini: %s. Paylaşabilirsin.") % [
				Genel.duzenlenen_rekor, tr(zorluk(Genel.duzenlenen_rekor))]
	else:
		_durum.text = tr("Tarif: %s. Paylaşmak için önce kendin pişir.") % ", ".join(
				PackedStringArray(tarif.map(func(ad): return Bolumler.malzeme_adi(ad))))
	_paylas.disabled = Genel.duzenlenen_rekor == 0
	_geri_al.disabled = _gecmis.is_empty()
	_boyut_yazilari[0].text = str(String(Genel.duzenlenen[0]).length())
	_boyut_yazilari[1].text = str(Genel.duzenlenen.size())
	if _sayfa_yazisi:
		_sayfa_yazisi.text = "%d / %d" % [_sayfa + 1, _sayfa_sayisi()]
		_sayfa_dugmeleri[0].disabled = _sayfa == 0
		_sayfa_dugmeleri[1].disabled = _sayfa == _sayfa_sayisi() - 1
	queue_redraw()


func _kare(nokta: Vector2) -> Vector2i:
	var k := Vector2i(((nokta - IZGARA_YERI) / KARE).floor())
	if k.x < 0 or k.y < 0 or k.y >= Genel.duzenlenen.size() or k.x >= String(Genel.duzenlenen[0]).length():
		return Vector2i(-1, -1)
	return k


func _palet_sirasi(nokta: Vector2) -> int:
	var k := Vector2i(((nokta - _palet_yeri) / _palet_kare).floor())
	if k.x < 0 or k.y < 0 or k.x >= _palet_sutun:
		return -1
	var i := k.y * _palet_sutun + k.x
	if _sayfa_boyu > 0:
		if i >= _sayfa_boyu:
			return -1
		i += _sayfa * _sayfa_boyu
	return i if i < _palet.size() else -1


## Paletin sayfası (telefonda); yon -1 önceki, 1 sonraki.
func _sayfayi_cevir(yon: int) -> void:
	_sayfa = clampi(_sayfa + yon, 0, _sayfa_sayisi() - 1)
	Ses.cal("kayma")
	_guncelle()


func _sayfa_sayisi() -> int:
	return 1 if _sayfa_boyu == 0 else ceili(_palet.size() / float(_sayfa_boyu))


## Parmak (betikler/parmak.gd) bu ekranın neresine düşerse yakındaki düğmeye kayabilir: ızgara ve palet
## dışındaki her yere.
func dokunma_bos_mu(nokta: Vector2) -> bool:
	var yerel := nokta - global_position
	return _palet_sirasi(yerel) == -1 and _kare(yerel).x == -1


func _koy(kare: Vector2i, c: String) -> void:
	var satirlar: Array = Genel.duzenlenen
	if satirlar[kare.y][kare.x] == c:
		return
	if c in ["@", "D"]:  # tek olanlar: eskisi kalkar
		for y in satirlar.size():
			satirlar[y] = String(satirlar[y]).replace(c, ".")
	var satir: String = satirlar[kare.y]
	satirlar[kare.y] = satir.substr(0, kare.x) + c + satir.substr(kare.x + 1)
	Genel.duzenlenen_rekor = 0  # harita değişti: yeniden pişirilmeli
	_guncelle()


func _gui_input(olay: InputEvent) -> void:
	if olay is InputEventMouseButton and olay.pressed:
		var i := _palet_sirasi(olay.position)
		if i != -1:
			_secili = _palet[i]
			Ses.cal("tik")
			queue_redraw()
			return
		var kare := _kare(olay.position)
		if kare.x == -1:
			return
		_bas_noktasi = olay.position
		_boyuyor = "." if olay.button_index == MOUSE_BUTTON_RIGHT else _secili
		_hatirla()  # bir sürükleme tek adımda geri alınır
		_koy(kare, _boyuyor)
		if Genel.duzenlenen == _gecmis[-1]["harita"]:
			_gecmis.pop_back()  # hiçbir şey değişmediyse geçmişe yazılmaz
			_guncelle()
	elif olay is InputEventMouseButton and not olay.pressed:
		_boyuyor = ""
	elif olay is InputEventMouseMotion and _boyuyor != "" and not _boyuyor in ["@", "D", "K"]:
		if Tema.dokunmatik() and olay.position.distance_to(_bas_noktasi) < SURUKLEME_ESIGI:
			return  # parmağın titremesi: yan kare boyanmasın
		var kare := _kare(olay.position)
		if kare.x != -1:
			_koy(kare, _boyuyor)


func _unhandled_key_input(olay: InputEvent) -> void:
	if olay.is_action_pressed("ui_undo") or (olay is InputEventKey and olay.pressed and olay.keycode == KEY_Z
			and olay.is_command_or_control_pressed()):
		geri_al()
		get_viewport().set_input_as_handled()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("7a1020"))
	var satirlar: Array = Genel.duzenlenen
	var en: int = String(satirlar[0]).length()
	draw_rect(Rect2(IZGARA_YERI - Vector2(3, 3), Vector2(en, satirlar.size()) * KARE + Vector2(6, 6)), KONTUR)
	for y in satirlar.size():
		for x in en:
			var c: String = satirlar[y][x]
			var yer := Rect2(IZGARA_YERI + Vector2(x, y) * KARE, Vector2(KARE, KARE))
			var zemin: String = "kirmizi" if (x + y) % 2 == 0 else "."
			if c == "#":
				zemin = "#"
			elif c == "~":
				zemin = "~"
			if Ses.ayarlar.sade_zemin and not c in "#~":
				draw_rect(yer, [Color("dcc9a6"), Color("efe3cc")][(x + y) % 2])
			elif _cizimler.has(zemin):
				draw_texture_rect(_cizimler[zemin], yer, false)
			if c in "K:":
				_yolu_ciz(satirlar, Vector2i(x, y), yer)
			if not c in "#.~:" and _cizimler.has(c):
				draw_texture_rect(_cizimler[c], yer, false)
	# Palet
	var ilk := _sayfa * _sayfa_boyu
	var son := _palet.size() if _sayfa_boyu == 0 else mini(ilk + _sayfa_boyu, _palet.size())
	for i in range(ilk, son):
		var c: String = _palet[i]
		var j := i - ilk
		var yer := Rect2(_palet_yeri + Vector2(j % _palet_sutun, j / _palet_sutun) * _palet_kare,
				Vector2(_palet_kare, _palet_kare))
		draw_rect(yer, Tema.UN_BEYAZI if c != _secili else SECILI)
		draw_rect(yer, KONTUR, false, 1.0)
		if _cizimler.has(c):
			draw_texture_rect(_cizimler[c], yer.grow(-2), false)
		elif c == ":":
			_yolu_ciz(["...", ".:.", "..."], Vector2i(1, 1), yer.grow(-2))
	var ad: String = ARAC_ADLARI.get(_secili, "")
	ad = tr(ad) if ad != "" else Bolumler.malzeme_adi(Harita.MALZEMELER[_secili])
	draw_string(Tema.baslik_yazisi(), Vector2(_palet_yeri.x, 24), tr("Seçili: %s") % ad,
			HORIZONTAL_ALIGNMENT_LEFT, 182, 10, Tema.UN_BEYAZI)


## Kedi yolunun karesi: komşu yol karelerine uzanan kesik çizgi ve ortada bir pati izi.
func _yolu_ciz(satirlar: Array, kare: Vector2i, yer: Rect2) -> void:
	var renk := Color(KONTUR, 0.45)
	var orta := yer.get_center()
	for yon in [Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT, Vector2i.UP]:
		var k: Vector2i = kare + yon
		if k.y >= 0 and k.y < satirlar.size() and k.x >= 0 and k.x < String(satirlar[k.y]).length() \
				and String(satirlar[k.y])[k.x] in "K:":
			draw_dashed_line(orta, orta + Vector2(yon) * yer.size.x / 2, renk, 2.0, 3.0)
	draw_circle(orta + Vector2(0, 1.5), yer.size.x * 0.14, renk)
	for i in 3:
		draw_circle(orta + Vector2((i - 1) * yer.size.x * 0.16, -yer.size.x * 0.17), yer.size.x * 0.06, renk)
