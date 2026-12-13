extends RefCounted
## Belgedeki ASCII haritaları bölüme çevirir. Her karakter bir kare:
##   # duvar   . boş zemin   @ aşçı   D hamur   F fırın
##   s sos   p rendelenmiş peynir   m dilimlenmiş mantar   u dilimlenmiş sucuk
##   P blok peynir   M bütün mantar   U bütün sucuk   (rende ya da bıçaktan geçmesi gerekenler)
##   R rende   B bıçak   C çöp kutusu
## Kısa satırların sağında kalan kareler duvar sayılır.
##
##     var hata := Harita.denetle(metin)     # "" ise harita geçerli
##     var bolum := Harita.oku(metin, ["sos"])

const Bolum := preload("res://betikler/bolum.gd")

const MALZEMELER := {
	"s": "sos",
	"p": "peynir",
	"m": "mantar",
	"u": "sucuk",
	"P": "blok_peynir",
	"M": "butun_mantar",
	"U": "butun_sucuk",
}

const ISTASYONLAR := {
	"R": Bolum.RENDE,
	"B": Bolum.BICAK,
	"C": Bolum.COP,
}


## Haritada bir sorun varsa açıklamasını, yoksa "" döndürür.
static func denetle(metin: String) -> String:
	var satirlar := _satirlar(metin)
	if satirlar.is_empty():
		return "harita boş"
	var sayilar := {"@": 0, "D": 0, "F": 0}
	for y in satirlar.size():
		var satir: String = satirlar[y]
		for x in satir.length():
			var c: String = satir[x]
			if sayilar.has(c):
				sayilar[c] += 1
			elif c not in "#." and not MALZEMELER.has(c) and not ISTASYONLAR.has(c):
				return "bilinmeyen karakter '%s' (%d. satır, %d. sütun)" % [c, y + 1, x + 1]
	if sayilar["@"] != 1:
		return "tam bir aşçı (@) olmalı, %d tane var" % sayilar["@"]
	if sayilar["D"] != 1:
		return "tam bir hamur (D) olmalı, %d tane var" % sayilar["D"]
	if sayilar["F"] == 0:
		return "fırın (F) yok"
	return ""


## Haritayı bölüme çevirir. Haritanın denetle() ile geçerli olduğu varsayılır.
static func oku(metin: String, tarif: Array) -> Bolum:
	var satirlar := _satirlar(metin)
	var genislik := 0
	for satir in satirlar:
		genislik = maxi(genislik, satir.length())
	var bolum := Bolum.new(genislik, satirlar.size())
	bolum.tarif = tarif.duplicate()
	for y in satirlar.size():
		var satir: String = satirlar[y]
		for x in genislik:
			var kare := Vector2i(x, y)
			var c: String = satir[x] if x < satir.length() else "#"
			match c:
				"#":
					bolum.duvar_ekle(kare)
				"@":
					bolum.asci = kare
				"D":
					bolum.hamur = kare
				"F":
					bolum.firin_ekle(kare)
				_:
					if MALZEMELER.has(c):
						bolum.malzeme_ekle(kare, MALZEMELER[c])
					elif ISTASYONLAR.has(c):
						bolum.istasyon_ekle(kare, ISTASYONLAR[c])
	return bolum


## Baştaki ve sondaki boş satırları atar; satır sonlarındaki boşlukları ve \r'leri kırpar.
static func _satirlar(metin: String) -> Array:
	var sonuc := []
	for satir in metin.replace("\r", "").split("\n"):
		sonuc.append(satir.strip_edges(false, true))
	while not sonuc.is_empty() and sonuc[0] == "":
		sonuc.pop_front()
	while not sonuc.is_empty() and sonuc[-1] == "":
		sonuc.pop_back()
	return sonuc
