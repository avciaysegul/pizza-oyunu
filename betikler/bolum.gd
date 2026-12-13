extends RefCounted
## Bir bölümün oyun kuralları: aşçı, malzemeler, hamur, tarif, fırın, hamle sayısı ve geri alma.
## Çizimden bağımsızdır; sahne yalnızca hamle_yap / geri_al / yeniden_basla çağırıp sonucu çizer.
##
## Kurallar (belgeler/TASARIM.md > Mekanikler):
## - Aşçı duvardan ve fırından geçemez. Malzemeye ya da hamura yürüyünce onu bir kare iter; çekemez.
## - Malzeme yalnızca boş kareye ya da hamura itilebilir. Hamura itilen malzeme hamura eklenir;
##   tarifte yoksa ya da tarifteki bir malzemenin ikincisiyse pizza bozulur.
## - Rende ve bıçak uygun malzemeyi işler (RENDE / BICAK); işlenen malzeme istasyonun üstünde kalır.
##   Uygun olmayan malzeme ya da istasyonda zaten bir malzeme varsa itilemez.
## - Çöp kutusuna itilen malzeme yok olur.
## - Aşçı istasyonların ve çöp kutusunun üstüne yürüyemez. İstasyondaki malzemeyi iterken
##   aşçı yerinde kalır.
## - Hamur yalnızca boş kareye ya da fırına itilebilir (malzemenin, istasyonun, çöpün üstüne itilemez).
##   Fırına yalnızca tarifi tamamlanmış, bozulmamış hamur girer; girince bölüm biter.
## - Hiçbir şeyin kıpırdamadığı hamle sayılmaz. Geri alınan hamle sayıdan düşer;
##   baştan başlamak da geri alınabilir.
##
## Kullanım: bölümü duvar_ekle / firin_ekle / istasyon_ekle / malzeme_ekle ile kurup asci, hamur ve tarif'i atayın.
## İlk hamle_yap ya da yeniden_basla çağrısında o anki durum bölümün başlangıcı olarak kaydedilir.

const Izgara := preload("res://betikler/izgara.gd")

## hamle_yap'ın sonucu; ses ve efekt seçmek için.
enum Sonuc {
	GECERSIZ, YURUDU, MALZEME_ITTI, HAMURA_EKLEDI, PIZZA_BOZULDU, HAMUR_ITTI, PISTI,
	ISLENDI, COPE_ATILDI,
}

# İstasyon türleri
const RENDE := "rende"
const BICAK := "bicak"
const COP := "cop"

## Her istasyonun hangi malzemeyi neye çevirdiği. Tariflerde yalnızca işlenmiş hâller bulunur.
const ISLEMLER := {
	RENDE: {"blok_peynir": "peynir"},
	BICAK: {"butun_mantar": "mantar", "butun_sucuk": "sucuk"},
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

var _firinlar := {}  # Vector2i -> true
var _istasyonlar := {}  # Vector2i -> RENDE, BICAK ya da COP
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
		sonuc = _malzeme_it(hedef, oteki)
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
			and not malzemeler.has(kare) and kare != hamur


func _malzeme_it(kare: Vector2i, oteki: Vector2i) -> Sonuc:
	var ad: String = malzemeler[kare]
	if oteki == hamur:
		malzemeler.erase(kare)
		var uygun: bool = ad in tarif and ad not in hamurdakiler
		hamurdakiler.append(ad)
		if not uygun:
			bozuk = true
			return Sonuc.PIZZA_BOZULDU
		return Sonuc.HAMURA_EKLEDI
	var tur := istasyon(oteki)
	if tur == COP:
		malzemeler.erase(kare)
		return Sonuc.COPE_ATILDI
	if tur != "":
		var islem: Dictionary = ISLEMLER[tur]
		if malzemeler.has(oteki) or not islem.has(ad):
			return Sonuc.GECERSIZ
		malzemeler.erase(kare)
		malzemeler[oteki] = islem[ad]
		return Sonuc.ISLENDI
	if _bos_mu(oteki):
		malzemeler.erase(kare)
		malzemeler[oteki] = ad
		return Sonuc.MALZEME_ITTI
	return Sonuc.GECERSIZ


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
	}


func _durumu_yukle(durum: Dictionary) -> void:
	asci = durum["asci"]
	hamur = durum["hamur"]
	malzemeler = durum["malzemeler"].duplicate()
	hamurdakiler = durum["hamurdakiler"].duplicate()
	bozuk = durum["bozuk"]
	bitti = durum["bitti"]
	hamle = durum["hamle"]
