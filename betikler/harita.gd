extends RefCounted
## Belgedeki ASCII haritaları bölüme çevirir. Her karakter bir kare:
##   # duvar   . boş zemin   @ aşçı   D hamur   F fırın
##   s sos (ketçap)   y mayonez   p rendelenmiş peynir   m dilimlenmiş mantar   u dilimlenmiş sucuk
##   z dilimlenmiş zeytin   b doğranmış biber   t dilimlenmiş domates   i mısır   l fesleğen
##   P blok peynir   M bütün mantar   U bütün sucuk   Z bütün zeytin   G bütün biber
##   T bütün domates   (rende ya da bıçaktan geçmesi gerekenler)
##   v pesto   x barbekü sosu   w rendelenmiş parmesan   g gorgonzola   3 ufalanmış beyaz peynir
##   e dilimlenmiş salam   j jambon   a pişmiş tavuk   o ton balığı   k soyulmuş karides   c kavurma
##   f pastırma   n soyulmuş soğan   h soyulmuş ananas   r roka   q dilimlenmiş jalapeño   d ıspanak
##   4 tavada pişmiş yumurta   1 dilimlenmiş patlıcan   2 dilimlenmiş enginar
##   W blok parmesan   Y blok beyaz peynir (rendeye)   E bütün salam   Q bütün jalapeño
##   L bütün patlıcan   O bütün enginar (bıçağa)   N bütün soğan   H bütün ananas
##   J kabuklu karides (soyacağa)   X çiğ yumurta   A çiğ tavuk (tavaya)
##   5 kıyma   6 köfte   7 sosis   8 hindi füme   9 pepperoni   ! kaşar   $ cheddar   % bufala
##   & ricotta   * kabak   + brokoli   - kurutulmuş domates   / közlenmiş biber   ; ezilmiş sarımsak
##   < kırmızı soğan   > somon   ? kalamar   ^ midye   _ ançüez
##   { blok kaşar   } blok cheddar (rendeye)   | kabuklu midye (soyacağa)   ( çiğ kıyma (tavaya)
##   ) çiğ köfte   ` çiğ sosis (ızgaraya)   = sarımsak başı (havana)
##   R rende   B bıçak   S soyacak   V tava   I ızgara   0 havan   C çöp kutusu   ~ yağlı zemin
##   (Harflerin hepsi ASCII: araclar/cozucu haritayı bayt bayt okur. [ ] ve " kullanılmaz.)
##   K kedi   : kedinin yolu (boş zemin). Kedinin karesi ve ona bağlı : kareleri dallanmayan bir yol
##   olmalı; kedi önce yolun okuma sırasında (yukarıdan aşağı, soldan sağa) ilk gelen ucundan
##   uzaklaşan yöne yürür: düz bir yolda sağa ya da aşağıya.
## Kısa satırların sağında kalan kareler duvar sayılır.
##
##     var hata := Harita.denetle(metin)     # "" ise harita geçerli
##     var bolum := Harita.oku(metin, ["sos"])

const Bolum := preload("res://betikler/bolum.gd")

const MALZEMELER := {
	"s": "sos",
	"y": "mayonez",
	"p": "peynir",
	"m": "mantar",
	"u": "sucuk",
	"P": "blok_peynir",
	"M": "butun_mantar",
	"U": "butun_sucuk",
	"z": "zeytin",
	"b": "biber",
	"t": "domates",
	"i": "misir",
	"l": "feslegen",
	"Z": "butun_zeytin",
	"G": "butun_biber",
	"T": "butun_domates",
	"v": "pesto",
	"x": "bbq",
	"w": "parmesan",
	"g": "gorgonzola",
	"3": "beyaz_peynir",
	"e": "salam",
	"j": "jambon",
	"a": "tavuk",
	"o": "ton",
	"k": "karides",
	"c": "kavurma",
	"f": "pastirma",
	"n": "sogan",
	"h": "ananas",
	"r": "roka",
	"q": "jalapeno",
	"d": "ispanak",
	"4": "yumurta",
	"1": "patlican",
	"2": "enginar",
	"W": "blok_parmesan",
	"Y": "blok_beyaz_peynir",
	"E": "butun_salam",
	"Q": "butun_jalapeno",
	"L": "butun_patlican",
	"O": "butun_enginar",
	"N": "butun_sogan",
	"H": "butun_ananas",
	"J": "butun_karides",
	"X": "butun_yumurta",
	"A": "butun_tavuk",
	"5": "kiyma",
	"6": "kofte",
	"7": "sosis",
	"8": "hindi",
	"9": "pepperoni",
	"!": "kasar",
	"$": "cheddar",
	"%": "bufala",
	"&": "ricotta",
	"*": "kabak",
	"+": "brokoli",
	"-": "kurudomates",
	"/": "kozbiber",
	";": "sarimsak",
	"<": "kirmizisogan",
	">": "somon",
	"?": "kalamar",
	"^": "midye",
	"_": "ancuez",
	"{": "blok_kasar",
	"}": "blok_cheddar",
	"|": "butun_midye",
	"(": "cig_kiyma",
	")": "cig_kofte",
	"`": "cig_sosis",
	"=": "butun_sarimsak",
}

const ISTASYONLAR := {
	"R": Bolum.RENDE,
	"B": Bolum.BICAK,
	"S": Bolum.SOYACAK,
	"V": Bolum.TAVA,
	"I": Bolum.IZGARA,
	"0": Bolum.HAVAN,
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
			elif c not in "#.~K:" and not MALZEMELER.has(c) and not ISTASYONLAR.has(c):
				return "bilinmeyen karakter '%s' (%d. satır, %d. sütun)" % [c, y + 1, x + 1]
	if sayilar["@"] != 1:
		return "tam bir aşçı (@) olmalı, %d tane var" % sayilar["@"]
	if sayilar["D"] != 1:
		return "tam bir hamur (D) olmalı, %d tane var" % sayilar["D"]
	if sayilar["F"] == 0:
		return "fırın (F) yok"
	var kediler = _kediler(satirlar)
	if kediler is String:
		return kediler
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
					elif c == "~":
						bolum.yagli_ekle(kare)
	for kedi in _kediler(satirlar):
		var yol: Array = kedi["yol"]
		var sira: int = kedi["sira"]
		bolum.kedi_ekle(yol, sira, -1 if sira == yol.size() - 1 and sira > 0 else 1)
	return bolum


## Kedileri ve yollarını bulur: [{"yol": [...], "sira": kedinin yoldaki yeri}, ...] ya da hata metni.
static func _kediler(satirlar: Array) -> Variant:
	var yol_kareleri := {}  # Vector2i -> true (K ve : kareleri)
	for y in satirlar.size():
		var satir: String = satirlar[y]
		for x in satir.length():
			if satir[x] in "K:":
				yol_kareleri[Vector2i(x, y)] = true
	var sonuc := []
	var gorulen := {}
	# Okuma sırasıyla gezilir; böylece her yol okuma sırasında ilk gelen karesinden bulunur.
	for y in satirlar.size():
		var satir: String = satirlar[y]
		for x in satir.length():
			var bas := Vector2i(x, y)
			if not yol_kareleri.has(bas) or gorulen.has(bas):
				continue
			# Bu yola bağlı bütün kareler
			var parca := [bas]
			gorulen[bas] = true
			var i := 0
			while i < parca.size():
				for k in _komsular(parca[i], yol_kareleri):
					if not gorulen.has(k):
						gorulen[k] = true
						parca.append(k)
				i += 1
			var uclar := []
			for k in parca:
				var n := _komsular(k, yol_kareleri).size()
				if n > 2:
					return "kedi yolu dallanıyor (%d. satır, %d. sütun)" % [k.y + 1, k.x + 1]
				if n <= 1:
					uclar.append(k)
			if uclar.is_empty():
				return "kedi yolu kapalı bir halka (%d. satır)" % [bas.y + 1]
			# Okuma sırasında ilk gelen uçtan başlayıp yolu sırala.
			uclar.sort_custom(func(a, b): return a.y < b.y or (a.y == b.y and a.x < b.x))
			var yol := [uclar[0]]
			while yol.size() < parca.size():
				for k in _komsular(yol[-1], yol_kareleri):
					if k not in yol:
						yol.append(k)
						break
			var kedi_sirasi := -1
			for j in yol.size():
				var kare: Vector2i = yol[j]
				if satirlar[kare.y][kare.x] == "K":
					if kedi_sirasi != -1:
						return "bir kedi yolunda iki kedi var (%d. satır)" % [kare.y + 1]
					kedi_sirasi = j
			if kedi_sirasi == -1:
				return "kedisiz kedi yolu (%d. satır)" % [bas.y + 1]
			sonuc.append({"yol": yol, "sira": kedi_sirasi})
	return sonuc


static func _komsular(kare: Vector2i, kareler: Dictionary) -> Array:
	var sonuc := []
	for yon in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
		if kareler.has(kare + yon):
			sonuc.append(kare + yon)
	return sonuc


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
