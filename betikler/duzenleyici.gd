extends Control
## Bölüm düzenleyici: oyuncu kendi mutfağını çizer, pişirip dener, kodunu (web'de bağlantısını)
## arkadaşına gönderir.
##
## Solda ızgara, sağda malzeme paleti. Sol tık seçili şeyi koyar (sürükleyerek boyanır), sağ tık
## kareyi boş zemine çevirir. Aşçı ve hamur tek olur: yeniden konunca eskisi kalkar. Tarif haritadaki
## malzemelerden çıkar (bütün gelenler işlenmiş hâlleriyle).
##
## Paylaşmak için önce yapanın kendisi pizzayı pişirmeli: böylece paylaşılan her harita çözülebilir,
## kodda yapanın hamle sayısı da rekor olarak gider.

const Bolum := preload("res://betikler/bolum.gd")
const Bolumler := preload("res://betikler/bolumler.gd")
const Harita := preload("res://betikler/harita.gd")
const Tema := preload("res://betikler/tema.gd")

const GENISLIK := 12
const YUKSEKLIK := 8
const KARE := 22
const IZGARA_YERI := Vector2(10, 34)
const PALET_YERI := Vector2(290, 34)
const PALET_KARE := 20
const PALET_SUTUN := 9
const KOD_ONEKI := "PZ1."
const KONTUR := Color("2b1d16")
const SECILI := Color("ffd23f")

## Paletin ilk satırları: zemin ve araçlar. Arkasından Harita.MALZEMELER'in hepsi gelir.
const ARACLAR := ["#", ".", "@", "D", "F", "~", "R", "B", "S", "V", "C"]
const ARAC_CIZIMLERI := {"#": "duvar", ".": "zemin_beyaz", "@": "asci", "D": "hamur", "F": "firin",
		"~": "yagli", "R": Bolum.RENDE, "B": Bolum.BICAK, "S": Bolum.SOYACAK, "V": Bolum.TAVA, "C": Bolum.COP}
const ARAC_ADLARI := {"#": "Duvar", ".": "Zemin", "@": "Aşçı", "D": "Hamur", "F": "Fırın", "~": "Yağlı zemin",
		"R": "Rende", "B": "Bıçak", "S": "Soyacak", "V": "Tava", "C": "Çöp"}

var _palet: Array = []  # harfler, paletteki sırayla
var _secili := "#"
var _cizimler := {}
var _boyuyor := ""  # sürüklerken konan harf; boyamıyorsa ""
var _durum: Label
var _paylas: Button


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

	var baslik := Tema.yazi(tr("Mutfağını kur"), Tema.PEYNIR_SARISI, 14, true)
	baslik.position = Vector2(10, 4)
	add_child(baslik)
	_durum = Tema.yazi("", Tema.UN_BEYAZI, 9)
	_durum.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_durum.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_durum.position = Vector2(PALET_YERI.x, 180)
	_durum.size = Vector2(180, 54)
	add_child(_durum)

	var alt := HBoxContainer.new()
	alt.add_theme_constant_override("separation", 5)
	alt.position = Vector2(10, 240)
	add_child(alt)
	var pisir := Tema.dugme(tr("Pişir ve dene"), _pisir)
	Tema.birincil_yap(pisir)
	for d: Button in [Tema.dugme(tr("Ana menü"), func(): Genel.ekrana_git(Genel.ANA_MENU)), pisir,
			Tema.dugme(tr("Temizle"), _temizle), Tema.dugme(tr("Kod yapıştır"), _kod_yapistir)]:
		d.add_theme_font_size_override("font_size", 9)
		d.focus_mode = Control.FOCUS_NONE
		alt.add_child(d)
	_paylas = Tema.dugme(tr("Paylaş"), _paylas_bas)
	_paylas.add_theme_font_size_override("font_size", 9)
	_paylas.focus_mode = Control.FOCUS_NONE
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
	if Harita.denetle(metin) != "":
		return "Harita kurallara uymuyor."
	return ""


## Paylaşma kodu: "PZ1." ve haritayla yapanın hamle sayısı, URL'de bozulmayan base64 ile.
static func kod(satirlar: Array, rekor: int) -> String:
	var veri := JSON.stringify({"h": "/".join(PackedStringArray(satirlar)), "r": rekor})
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
	var satirlar := Array(String(veri["h"]).split("/"))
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


func _temizle() -> void:
	Genel.duzenlenen = bos_harita()
	Genel.duzenlenen_rekor = 0
	_guncelle()


func _kod_yapistir() -> void:
	var bulunan := koddan(Tema.kod_iste(tr("Mutfak kodunu buraya yapıştır:")))
	if bulunan.is_empty():
		_durum.text = tr("Panoda geçerli bir mutfak kodu yok.")
		return
	Genel.ozel_oyna(ozel_bolum(bulunan["harita"], bulunan["rekor"], tr("Arkadaşının pizzası")), false)


func _paylas_bas() -> void:
	var metin := kod(Genel.duzenlenen, Genel.duzenlenen_rekor)
	if OS.has_feature("web"):
		var adres: Variant = JavaScriptBridge.eval("window.location.origin + window.location.pathname")
		if adres is String:
			metin = "%s?harita=%s" % [adres, metin]
	DisplayServer.clipboard_set(metin)
	_durum.text = tr("Bağlantı kopyalandı: arkadaşına gönder.") if OS.has_feature("web") \
			else tr("Kod kopyalandı: arkadaşın Kod yapıştır ile açar.")
	Ses.cal("tik")


func _guncelle() -> void:
	var tarif := tarif_bul(Genel.duzenlenen)
	var s := sorun(Genel.duzenlenen)
	if s != "":
		_durum.text = tr(s)
	elif Genel.duzenlenen_rekor > 0:
		_durum.text = tr("Senin rekorun: %d hamle. Paylaşabilirsin.") % Genel.duzenlenen_rekor
	else:
		_durum.text = tr("Tarif: %s. Paylaşmak için önce kendin pişir.") % ", ".join(
				PackedStringArray(tarif.map(func(ad): return Bolumler.malzeme_adi(ad))))
	_paylas.disabled = Genel.duzenlenen_rekor == 0
	queue_redraw()


func _kare(nokta: Vector2) -> Vector2i:
	var k := Vector2i(((nokta - IZGARA_YERI) / KARE).floor())
	if k.x < 0 or k.y < 0 or k.x >= GENISLIK or k.y >= YUKSEKLIK:
		return Vector2i(-1, -1)
	return k


func _palet_sirasi(nokta: Vector2) -> int:
	var k := Vector2i(((nokta - PALET_YERI) / PALET_KARE).floor())
	if k.x < 0 or k.y < 0 or k.x >= PALET_SUTUN:
		return -1
	var i := k.y * PALET_SUTUN + k.x
	return i if i < _palet.size() else -1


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
		_boyuyor = "." if olay.button_index == MOUSE_BUTTON_RIGHT else _secili
		_koy(kare, _boyuyor)
	elif olay is InputEventMouseButton and not olay.pressed:
		_boyuyor = ""
	elif olay is InputEventMouseMotion and _boyuyor != "" and not _boyuyor in ["@", "D"]:
		var kare := _kare(olay.position)
		if kare.x != -1:
			_koy(kare, _boyuyor)


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("7a1020"))
	var satirlar: Array = Genel.duzenlenen
	draw_rect(Rect2(IZGARA_YERI - Vector2(3, 3), Vector2(GENISLIK, YUKSEKLIK) * KARE + Vector2(6, 6)), KONTUR)
	for y in YUKSEKLIK:
		for x in GENISLIK:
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
			if not c in "#.~" and _cizimler.has(c):
				draw_texture_rect(_cizimler[c], yer, false)
	# Palet
	for i in _palet.size():
		var c: String = _palet[i]
		var yer := Rect2(PALET_YERI + Vector2(i % PALET_SUTUN, i / PALET_SUTUN) * PALET_KARE,
				Vector2(PALET_KARE, PALET_KARE))
		draw_rect(yer, Tema.UN_BEYAZI if c != _secili else SECILI)
		draw_rect(yer, KONTUR, false, 1.0)
		if _cizimler.has(c):
			draw_texture_rect(_cizimler[c], yer.grow(-2), false)
	var ad: String = ARAC_ADLARI.get(_secili, "")
	ad = tr(ad) if ad != "" else Bolumler.malzeme_adi(Harita.MALZEMELER[_secili])
	draw_string(Tema.baslik_yazisi(), Vector2(PALET_YERI.x, 24), tr("Seçili: %s") % ad,
			HORIZONTAL_ALIGNMENT_LEFT, 182, 10, Tema.UN_BEYAZI)
