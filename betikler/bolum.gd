extends RefCounted
## Bir bölümün oyun kuralları: aşçı, malzemeler, hamur, tarif, fırın, hamle sayısı ve geri alma.
## Çizimden bağımsızdır; sahne yalnızca hamle_yap / geri_al / yeniden_basla çağırıp sonucu çizer.
##
## Kurallar (belgeler/TASARIM.md > Mekanikler):
## - Aşçı duvardan ve fırından geçemez. Malzemeye ya da hamura yürüyünce onu bir kare iter; çekemez.
## - Malzeme yalnızca boş kareye ya da hamura itilebilir. Hamura itilen malzeme hamura eklenir;
##   tarifte yoksa ya da tarifteki bir malzemenin ikincisiyse pizza bozulur.
## - Rende, bıçak, soyacak, tava, ızgara ve havan uygun malzemeyi işler (RENDE / BICAK / SOYACAK / TAVA /
##   IZGARA / HAVAN); işlenen
##   malzeme istasyonun üstünde kalır.
##   Uygun olmayan malzeme ya da istasyonda zaten bir malzeme varsa itilemez.
## - Çöp kutusuna itilen malzeme yok olur.
## - Aşçı istasyonların ve çöp kutusunun üstüne yürüyemez. İstasyondaki malzemeyi iterken
##   aşçı yerinde kalır.
## - Hamur yalnızca boş kareye ya da fırına itilebilir (malzemenin, istasyonun, çöpün üstüne itilemez).
##   Fırına yalnızca tarifi tamamlanmış, bozulmamış hamur girer; girince bölüm biter.
## - Yağlı zemine itilen malzeme bir şeye çarpana kadar kayar; yağlı zemin bitse de kaymaya devam eder.
##   Yolda hamura, çöpe ya da uygun bir istasyona gelirse normal itmedeki gibi olur. Aşçı ve hamur kaymaz.
## - Kedi, yolu üzerinde her hamleden sonra bir kare yürür; yolun ucunda döner. Önü doluysa
##   (malzeme, hamur, aşçı, başka kedi) o tur bekler. Kedinin karesine kimse giremez, hiçbir şey itilemez.
## - Hiçbir şeyin kıpırdamadığı hamle sayılmaz (kedi de yürümez). Geri alınan hamle sayıdan düşer;
##   baştan başlamak da geri alınabilir.
##
## Kullanım: bölümü duvar_ekle / firin_ekle / istasyon_ekle / yagli_ekle / kedi_ekle / malzeme_ekle ile
## kurup asci, hamur ve tarif'i atayın.
## İlk hamle_yap ya da yeniden_basla çağrısında o anki durum bölümün başlangıcı olarak kaydedilir.

const Izgara := preload("res://betikler/izgara.gd")

## hamle_yap'ın sonucu; ses ve efekt seçmek için.
enum Sonuc {
	GECERSIZ, YURUDU, MALZEME_ITTI, HAMURA_EKLEDI, PIZZA_BOZULDU, HAMUR_ITTI, PISTI,
	ISLENDI, COPE_ATILDI, KAYDI,
}

# İstasyon türleri
const RENDE := "rende"
const BICAK := "bicak"
const SOYACAK := "soyacak"
const TAVA := "tava"
const IZGARA := "izgara"
const HAVAN := "havan"
const COP := "cop"

## Her istasyonun hangi malzemeyi neye çevirdiği. Tariflerde yalnızca işlenmiş hâller bulunur.
## (araclar/cozucu/cozucu.go'daki ISLEMLER de aynısı olmalı.)
const ISLEMLER := {
	RENDE: {
		"blok_peynir": "peynir", "blok_parmesan": "parmesan", "blok_beyaz_peynir": "beyaz_peynir",
		"blok_kasar": "kasar", "blok_cheddar": "cheddar",
	},
	BICAK: {
		"butun_mantar": "mantar", "butun_sucuk": "sucuk", "butun_zeytin": "zeytin",
		"butun_biber": "biber", "butun_domates": "domates", "butun_salam": "salam",
		"butun_jalapeno": "jalapeno", "butun_patlican": "patlican", "butun_enginar": "enginar",
	},
	SOYACAK: {
		"butun_sogan": "sogan", "butun_ananas": "ananas", "butun_karides": "karides", "butun_midye": "midye",
	},
	TAVA: {"butun_yumurta": "yumurta", "butun_tavuk": "tavuk", "cig_kiyma": "kiyma"},
	IZGARA: {"cig_kofte": "kofte", "cig_sosis": "sosis"},
	HAVAN: {"butun_sarimsak": "sarimsak"},
}

const YOK := Vector2i(-1, -1)

var izgara: Izgara
var tarif: Array = []  # malzeme adları, ör. ["sos", "peynir"]
var asci := YOK
var hamur := YOK
var malzemeler := {}  # Vector2i -> malzeme adı
var hamurdakiler: Array = []  # hamura eklenen malzemeler, eklenme sırasıyla
var bozuk := false
var bitti := false
var hamle := 0
var kediler: Array = []  # her kedi için {"sira": yolundaki yeri, "yon": 1 ya da -1}

var _firinlar := {}  # Vector2i -> true
var _istasyonlar := {}  # Vector2i -> RENDE, BICAK ya da COP
var _yaglilar := {}  # Vector2i -> true
var _kedi_yollari: Array = []  # her kedinin yolu: bir uçtan öbür uca sıralı kareler
var _gecmis: Array = []  # her geri alınabilir adımdan önceki durum
var _baslangic := {}


func _init(genislik: int, yukseklik: int) -> void:
	izgara = Izgara.new(genislik, yukseklik)


func duvar_ekle(kare: Vector2i) -> void:
	izgara.duvar_ekle(kare)


func firin_ekle(kare: Vector2i) -> void:
	_firinlar[kare] = true


func firin_mi(kare: Vector2i) -> bool:
	return _firinlar.has(kare)


func istasyon_ekle(kare: Vector2i, tur: String) -> void:
	_istasyonlar[kare] = tur


## Karedeki istasyonun türü; istasyon yoksa "".
func istasyon(kare: Vector2i) -> String:
	return _istasyonlar.get(kare, "")


func yagli_ekle(kare: Vector2i) -> void:
	_yaglilar[kare] = true


func yagli_mi(kare: Vector2i) -> bool:
	return _yaglilar.has(kare)


## yol: kedinin ileri-geri yürüdüğü kareler, bir uçtan öbür uca sırayla. sira: kedinin yoldaki yeri.
## yon: ilk adımın yönü (yolda ileri 1, geri -1).
func kedi_ekle(yol: Array, sira: int, yon := 1) -> void:
	_kedi_yollari.append(yol.duplicate())
	kediler.append({"sira": sira, "yon": yon})


func kedi_yolu(i: int) -> Array:
	return _kedi_yollari[i]


func kedi_konumu(i: int) -> Vector2i:
	return _kedi_yollari[i][kediler[i]["sira"]]


func kedi_mi(kare: Vector2i) -> bool:
	for i in kediler.size():
		if kedi_konumu(i) == kare:
			return true
	return false


func malzeme_ekle(kare: Vector2i, ad: String) -> void:
	malzemeler[kare] = ad


func tarif_tamam_mi() -> bool:
	if bozuk:
		return false
	for ad in tarif:
		if ad not in hamurdakiler:
			return false
	return true


## Aşçıyı bir kare yürütür, önünde malzeme ya da hamur varsa iter.
## Hiçbir şey kıpırdamazsa GECERSIZ döner ve hamle sayılmaz.
func hamle_yap(yon: Vector2i) -> Sonuc:
	_baslangici_kaydet()
	if bitti:
		return Sonuc.GECERSIZ
	var hedef := asci + yon
	var oteki := hedef + yon
	var once := _durum()
	var sonuc: Sonuc = Sonuc.GECERSIZ
	if malzemeler.has(hedef):
		sonuc = _malzeme_it(hedef, yon)
	elif hedef == hamur:
		sonuc = _hamur_it(oteki)
	elif _bos_mu(hedef):
		sonuc = Sonuc.YURUDU
	if sonuc == Sonuc.GECERSIZ:
		return sonuc
	_gecmis.append(once)
	if istasyon(hedef) == "":  # istasyondaki malzemeyi iten aşçı yerinde kalır
		asci = hedef
	hamle += 1
	if not bitti:
		_kedileri_yurut()
	return sonuc


## Son hamleyi (ya da baştan başlamayı) geri alır. Geri alınacak bir şey yoksa false döner.
func geri_al() -> bool:
	if _gecmis.is_empty():
		return false
	_durumu_yukle(_gecmis.pop_back())
	return true


## Bölümü başlangıç durumuna döndürür; bu da geri alınabilir. Zaten baştaysa false döner.
func yeniden_basla() -> bool:
	_baslangici_kaydet()
	var simdi := _durum()
	if simdi == _baslangic:
		return false
	_gecmis.append(simdi)
	_durumu_yukle(_baslangic)
	return true


func _bos_mu(kare: Vector2i) -> bool:
	return izgara.gecilebilir_mi(kare) and not firin_mi(kare) and istasyon(kare) == "" \
			and not malzemeler.has(kare) and kare != hamur and kare != asci and not kedi_mi(kare)


## Karedeki malzemeyi yon'e iter; yağlı zemine düşerse kaydırır.
func _malzeme_it(kare: Vector2i, yon: Vector2i) -> Sonuc:
	var ad: String = malzemeler[kare]
	malzemeler.erase(kare)
	var sonuc := _malzemeyi_birak(ad, kare + yon)
	if sonuc == Sonuc.GECERSIZ:
		malzemeler[kare] = ad
		return sonuc
	if sonuc == Sonuc.MALZEME_ITTI and yagli_mi(kare + yon):
		return _kaydir(kare + yon, yon)
	return sonuc


## Yerde olmayan bir malzemeyi hedef kareye koymayı dener: hamura eklenir, çöpe düşer,
## istasyonda işlenir ya da boş kareye konur. Olmuyorsa hiçbir şeyi değiştirmeden GECERSIZ döner.
func _malzemeyi_birak(ad: String, hedef: Vector2i) -> Sonuc:
	if hedef == hamur:
		var uygun: bool = ad in tarif and ad not in hamurdakiler
		hamurdakiler.append(ad)
		if not uygun:
			bozuk = true
			return Sonuc.PIZZA_BOZULDU
		return Sonuc.HAMURA_EKLEDI
	var tur := istasyon(hedef)
	if tur == COP:
		return Sonuc.COPE_ATILDI
	if tur != "":
		var islem: Dictionary = ISLEMLER[tur]
		if malzemeler.has(hedef) or not islem.has(ad):
			return Sonuc.GECERSIZ
		malzemeler[hedef] = islem[ad]
		return Sonuc.ISLENDI
	if _bos_mu(hedef):
		malzemeler[hedef] = ad
		return Sonuc.MALZEME_ITTI
	return Sonuc.GECERSIZ


## Yağlı zemine itilmiş malzemeyi bir şeye çarpana kadar kaydırır.
func _kaydir(konum: Vector2i, yon: Vector2i) -> Sonuc:
	var ad: String = malzemeler[konum]
	while true:
		malzemeler.erase(konum)
		var sonuc := _malzemeyi_birak(ad, konum + yon)
		if sonuc == Sonuc.GECERSIZ:  # önü dolu: burada durur
			malzemeler[konum] = ad
			return Sonuc.KAYDI
		if sonuc != Sonuc.MALZEME_ITTI:  # hamura, çöpe ya da istasyona girdi
			return sonuc
		konum += yon
	return Sonuc.KAYDI


func _kedileri_yurut() -> void:
	for i in kediler.size():
		var yol: Array = _kedi_yollari[i]
		if yol.size() < 2:
			continue
		var kedi: Dictionary = kediler[i]
		var sonraki: int = kedi["sira"] + kedi["yon"]
		if sonraki < 0 or sonraki >= yol.size():  # yolun ucu: döner
			kedi["yon"] = -kedi["yon"]
			sonraki = kedi["sira"] + kedi["yon"]
		if _bos_mu(yol[sonraki]):
			kedi["sira"] = sonraki


func _hamur_it(oteki: Vector2i) -> Sonuc:
	if firin_mi(oteki):
		if not tarif_tamam_mi():
			return Sonuc.GECERSIZ
		hamur = oteki
		bitti = true
		return Sonuc.PISTI
	if _bos_mu(oteki):
		hamur = oteki
		return Sonuc.HAMUR_ITTI
	return Sonuc.GECERSIZ


## Şimdiki durumun anahtarı: hamle sayısı dışında her şey. Aynı yere gelen iki oyun aynı anahtarı verir.
func anahtar() -> String:
	return durum_anahtari(_durum())


## Geri al ile dönülebilecek durumların anahtarları, en yeniden en eskiye.
func gecmis_anahtarlari() -> Array:
	var liste := []
	for i in range(_gecmis.size() - 1, -1, -1):
		liste.append(durum_anahtari(_gecmis[i]))
	return liste


static func durum_anahtari(durum: Dictionary) -> String:
	var mal: Array = []
	for kare in durum["malzemeler"]:
		mal.append("%d,%d=%s" % [kare.x, kare.y, durum["malzemeler"][kare]])
	mal.sort()
	var eklenen: Array = durum["hamurdakiler"].duplicate()
	eklenen.sort()
	return "%s|%s|%s|%s|%s|%s|%s" % [durum["asci"], durum["hamur"], ";".join(mal), ",".join(eklenen),
			durum["bozuk"], durum["bitti"], str(durum["kediler"])]


func _baslangici_kaydet() -> void:
	if _baslangic.is_empty():
		_baslangic = _durum()


func _durum() -> Dictionary:
	return {
		"asci": asci,
		"hamur": hamur,
		"malzemeler": malzemeler.duplicate(),
		"hamurdakiler": hamurdakiler.duplicate(),
		"bozuk": bozuk,
		"bitti": bitti,
		"hamle": hamle,
		"kediler": kediler.duplicate(true),
	}


func _durumu_yukle(durum: Dictionary) -> void:
	asci = durum["asci"]
	hamur = durum["hamur"]
	malzemeler = durum["malzemeler"].duplicate()
	hamurdakiler = durum["hamurdakiler"].duplicate()
	bozuk = durum["bozuk"]
	bitti = durum["bitti"]
	hamle = durum["hamle"]
	kediler = durum["kediler"].duplicate(true)
