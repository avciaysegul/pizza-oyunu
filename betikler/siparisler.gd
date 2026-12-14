extends RefCounted
## Sipariş tahtası: dükkânın tezgâhında bekleyen müşteriler ve siparişleri.
## Her sipariş, oyuncunun açtığı bir bölümün pizzası ve bir hamle sınırıdır: pizza sınırı aşmadan
## fırına girerse sipariş teslim edilir, müşteri bahşiş bırakır ve yerine yeni bir müşteri gelir.
## Sınır dolarsa müşteri bekleyemez, gider. Oyuncu istemediği bir siparişi tahtada geçebilir de.
## Her durumda gidenin yerine aynı yere başka bir pizza isteyen yeni bir müşteri gelir.
## Siparişler ve bahşiş, ilerlemeyle birlikte kaydedilir (betikler/ilerleme.gd).

const Bolumler := preload("res://betikler/bolumler.gd")

const MASA := 3  # tezgâhta aynı anda en çok kaç müşteri bekler
const NORMAL_BAHSIS := 10
const ACELECI_BAHSIS := 25
const ACELECI_OLASILIGI := 0.35  # yalnızca daha önce bitirilmiş bölümlerin siparişlerinde

## Müşteriler. "soz" pizzanın adıyla doldurulur (%s); çeviriler betikler/ceviri.gd'de.
const MUSTERILER := [
	{"ad": "Nermin Teyze", "cizim": "musteri_teyze", "soz": "Evladım, bana bir %s yapıver."},
	{"ad": "Rıza Amca", "cizim": "musteri_amca", "soz": "Usta, bir %s! Bol malzemeli olsun."},
	{"ad": "Defne", "cizim": "musteri_ogrenci", "soz": "Bir %s alabilir miyim? Sınavım var."},
	{"ad": "Emir", "cizim": "musteri_cocuk", "soz": "Bana %s! Karnım zil çalıyor."},
	{"ad": "Kaan Bey", "cizim": "musteri_memur", "soz": "Bir %s lütfen, öğle arasındayım."},
]


## Siparişin hamle sınırı. Normal müşteri 2 yıldızın sınırını bekler; aceleci müşteri en kısa
## çözümden en çok onda biri kadar (yukarı yuvarlanır) fazlasını.
static func sinir(siparis: Dictionary) -> int:
	var no: int = siparis["bolum"]
	if siparis["aceleci"]:
		var en_kisa: int = Bolumler.LISTE[no - 1]["en_kisa"]
		return en_kisa + ceili(en_kisa / 10.0)
	return Bolumler.iki_yildiz_siniri(no)


static func bahsis(siparis: Dictionary) -> int:
	return ACELECI_BAHSIS if siparis["aceleci"] else NORMAL_BAHSIS


static func musteri(siparis: Dictionary) -> Dictionary:
	return MUSTERILER[siparis["musteri"]]


## Müşterinin isteği, seçili dilde ve pizzanın adıyla.
static func istek(siparis: Dictionary) -> String:
	return TranslationServer.translate(musteri(siparis)["soz"]) % Bolumler.bolum_adi(siparis["bolum"])


## Geçersiz siparişleri atar (bölümü artık açık değilse, bölüm ya da müşteri yoksa) ve boş yerlere
## yeni müşteriler getirir. Aynı anda iki müşteri aynı bölümü ya da iki aynı müşteri olmaz; açık
## bölüm MASA'dan azsa o kadar müşteri gelir. Her siparişin tezgâhta bir yeri vardır ("yer", 0'dan
## MASA-1'e); giden müşterinin yerine gelen yeni müşteri aynı yerde durur (yenile()).
## Tahta değiştiyse true döner.
static func tahtayi_doldur(ilerleme, rng: RandomNumberGenerator) -> bool:
	var degisti := false
	var gecerli: Array = []
	for siparis in ilerleme.siparisler:
		var no: int = siparis["bolum"]
		var ayni_bolum := gecerli.any(func(s): return s["bolum"] == no)
		var ayni_musteri := gecerli.any(func(s): return s["musteri"] == siparis["musteri"])
		var ayni_yer := gecerli.any(func(s): return s["yer"] == siparis["yer"])
		if siparis["yer"] >= 0 and siparis["yer"] < MASA and not ayni_yer and no >= 1 and no <= Bolumler.sayi() and ilerleme.acik_mi(no) \
				and siparis["musteri"] < MUSTERILER.size() and not ayni_bolum and not ayni_musteri:
			gecerli.append(siparis)
		else:
			degisti = true
	ilerleme.siparisler = gecerli
	var acik_bolumler: Array = range(1, Bolumler.sayi() + 1).filter(func(no): return ilerleme.acik_mi(no))
	while ilerleme.siparisler.size() < mini(MASA, acik_bolumler.size()):
		ilerleme.siparisler.append(_yeni_siparis(ilerleme, acik_bolumler, rng))
		degisti = true
	return degisti


## sira'daki müşteri gider (teslim edildi, bekleyemedi ya da oyuncu geçti); yerine, mümkünse başka
## bir pizza isteyen başka bir müşteri gelir.
static func yenile(ilerleme, sira: int, rng: RandomNumberGenerator) -> void:
	if sira < 0 or sira >= ilerleme.siparisler.size():
		return
	var giden: Dictionary = ilerleme.siparisler[sira]
	ilerleme.siparisler.remove_at(sira)
	var acik_bolumler: Array = range(1, Bolumler.sayi() + 1).filter(func(no): return ilerleme.acik_mi(no))
	var yeni := _yeni_siparis(ilerleme, acik_bolumler, rng, giden)
	yeni["yer"] = giden["yer"]
	ilerleme.siparisler.insert(sira, yeni)


static func _yeni_siparis(ilerleme, acik_bolumler: Array, rng: RandomNumberGenerator,
		giden := {}) -> Dictionary:
	var dolu_bolumler: Array = ilerleme.siparisler.map(func(s): return s["bolum"])
	var dolu_musteriler: Array = ilerleme.siparisler.map(func(s): return s["musteri"])
	var bolumler := acik_bolumler.filter(func(no): return not no in dolu_bolumler)
	var musteriler := range(MUSTERILER.size()).filter(func(m): return not m in dolu_musteriler)
	# Giden müşteri ve pizzası hemen geri gelmesin (başka seçenek varsa).
	if not giden.is_empty():
		var baska_bolum := bolumler.filter(func(no): return no != giden["bolum"])
		var baska_musteri := musteriler.filter(func(m): return m != giden["musteri"])
		if not baska_bolum.is_empty():
			bolumler = baska_bolum
		if not baska_musteri.is_empty():
			musteriler = baska_musteri
	var dolu_yerler: Array = ilerleme.siparisler.map(func(s): return s["yer"])
	var yer: int = range(MASA).filter(func(y): return not y in dolu_yerler)[0]
	var no: int = bolumler[rng.randi_range(0, bolumler.size() - 1)]
	# Hiç bitirilmemiş bölümde en kısa çözüme yakın oynamak beklenmez.
	var aceleci: bool = ilerleme.bitti_mi(no) and rng.randf() < ACELECI_OLASILIGI
	return {"musteri": musteriler[rng.randi_range(0, musteriler.size() - 1)], "bolum": no,
			"aceleci": aceleci, "yer": yer}


## sira'daki siparişi teslim eder: hamle sınırı aşılmadıysa bahşiş eklenir, yerine yeni müşteri gelir
## ve bahşiş döner. Sınır aşıldıysa (ya da böyle bir sipariş yoksa) hiçbir şey değişmez, 0 döner.
static func teslim_et(ilerleme, sira: int, hamle: int, rng: RandomNumberGenerator) -> int:
	if sira < 0 or sira >= ilerleme.siparisler.size():
		return 0
	var siparis: Dictionary = ilerleme.siparisler[sira]
	if hamle > sinir(siparis):
		return 0
	var kazanc := bahsis(siparis)
	yenile(ilerleme, sira, rng)
	ilerleme.bahsis += kazanc
	ilerleme.teslim_sayisi += 1
	return kazanc
