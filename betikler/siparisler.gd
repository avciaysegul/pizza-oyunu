extends RefCounted
## Sipariş tahtası: dükkânın iş günleri, tezgâhta bekleyen müşteriler ve siparişleri.
##
## Dükkân gün gün çalışır. Her gün GUNLUK_MUSTERI müşteri gelir: tezgâhta en çok MASA kişi bekler,
## gerisi kapıda sırasını bekler; tezgâhta yer açılınca sıradaki içeri girer.
## Her sipariş, oyuncunun açtığı bir bölümün pizzası ve bir hamle sınırıdır. Pizza sınırı aşmadan
## fırına girerse müşteri bahşiş bırakıp çıkar; sınır dolarsa müşteri bekleyemez, kaçar.
## Müşterilerin sabrı vardır: bir sipariş bittikçe (teslim edildi ya da kaçtı) tezgâhta bekleyen
## öteki müşterilerin sabrı birer azalır; sabrı biten müşteri bahşiş bırakmadan gider. Oyuncu böylece
## hangi siparişi önce yapacağına karar verir. Gelen ve kalan müşteri bitince gün biter, gün sonu
## özetinden sonra yeni gün başlar; günler ilerledikçe aceleci müşteri artar.
## Siparişler, gün ve bahşiş ilerlemeyle birlikte kaydedilir (betikler/ilerleme.gd).

const Bolumler := preload("res://betikler/bolumler.gd")

const MASA := 3  # tezgâhta aynı anda en çok kaç müşteri bekler
const GUNLUK_MUSTERI := 5
const SABIR := 3  # bir müşteri, öteki müşterilerin kaç siparişi bitene kadar bekler
const NORMAL_BAHSIS := 10
const ACELECI_BAHSIS := 25
## Aceleci müşteri olasılığı: ilk gün bu kadar, her gün biraz artar (yalnızca bitirilmiş bölümlerde).
const ACELECI_ILK := 0.2
const ACELECI_ARTIS := 0.05
const ACELECI_EN_COK := 0.5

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


static func aceleci_olasiligi(gun: int) -> float:
	return minf(ACELECI_ILK + ACELECI_ARTIS * (gun - 1), ACELECI_EN_COK)


## Bugün gelecek müşterilerin hepsi geldi ve gitti mi? (Gün sonu özeti gösterilir.)
static func gun_bitti_mi(ilerleme) -> bool:
	return ilerleme.gun["no"] > 0 and ilerleme.siparisler.is_empty() and ilerleme.gun["kuyruk"] <= 0


## Tezgâhta ve kapıda bekleyen müşteri sayısı.
static func bekleyen(ilerleme) -> int:
	return ilerleme.siparisler.size() + maxi(ilerleme.gun["kuyruk"], 0)


## Yeni günü açar: kapıda bugünün müşterileri sıraya girer, günün sayaçları sıfırlanır.
static func yeni_gun(ilerleme, rng: RandomNumberGenerator) -> void:
	ilerleme.gun = {"no": ilerleme.gun["no"] + 1, "kuyruk": GUNLUK_MUSTERI, "teslim": 0, "kacan": 0,
			"bahsis": 0}
	ilerleme.siparisler.clear()
	tahtayi_doldur(ilerleme, rng)


## Geçersiz siparişleri atar (bölümü artık açık değilse, bölüm ya da müşteri yoksa) ve tezgâhta yer
## varsa kapıdaki sıradan müşteri alır. Aynı anda iki müşteri aynı bölümü istemez, aynı müşteri iki
## kez gelmez; açık bölüm MASA'dan azsa o kadar müşteri bekler. Her siparişin tezgâhta bir yeri vardır
## ("yer", 0'dan MASA-1'e); yeni gelen, boşalan yere geçer. Hiç gün açılmadıysa ilk gün açılır.
## Tahta değiştiyse true döner.
static func tahtayi_doldur(ilerleme, rng: RandomNumberGenerator) -> bool:
	if ilerleme.gun["no"] <= 0:
		yeni_gun(ilerleme, rng)
		return true
	var degisti := false
	var gecerli: Array = []
	for siparis in ilerleme.siparisler:
		var no: int = siparis["bolum"]
		var ayni_bolum := gecerli.any(func(s): return s["bolum"] == no)
		var ayni_musteri := gecerli.any(func(s): return s["musteri"] == siparis["musteri"])
		var ayni_yer := gecerli.any(func(s): return s["yer"] == siparis["yer"])
		if siparis["yer"] >= 0 and siparis["yer"] < MASA and not ayni_yer and no >= 1 \
				and no <= Bolumler.sayi() and ilerleme.acik_mi(no) and siparis["musteri"] < MUSTERILER.size() \
				and not ayni_bolum and not ayni_musteri:
			gecerli.append(siparis)
		else:
			degisti = true
	ilerleme.siparisler = gecerli
	var acik_bolumler: Array = range(1, Bolumler.sayi() + 1).filter(func(no): return ilerleme.acik_mi(no))
	while ilerleme.gun["kuyruk"] > 0 and ilerleme.siparisler.size() < mini(MASA, acik_bolumler.size()):
		ilerleme.siparisler.append(_yeni_siparis(ilerleme, acik_bolumler, rng))
		ilerleme.gun["kuyruk"] -= 1
		degisti = true
	return degisti


static func _yeni_siparis(ilerleme, acik_bolumler: Array, rng: RandomNumberGenerator) -> Dictionary:
	var dolu_bolumler: Array = ilerleme.siparisler.map(func(s): return s["bolum"])
	var dolu_musteriler: Array = ilerleme.siparisler.map(func(s): return s["musteri"])
	var dolu_yerler: Array = ilerleme.siparisler.map(func(s): return s["yer"])
	var bolumler := acik_bolumler.filter(func(no): return not no in dolu_bolumler)
	var musteriler := range(MUSTERILER.size()).filter(func(m): return not m in dolu_musteriler)
	# Az önce gidenler ve pizzaları hemen geri gelmesin (başka seçenek varsa).
	var son: Dictionary = ilerleme.gun.get("son_gidenler", {})
	if not son.is_empty():
		var baska_bolum := bolumler.filter(func(no): return not no in son["bolumler"])
		var baska_musteri := musteriler.filter(func(m): return not m in son["musteriler"])
		if not baska_bolum.is_empty():
			bolumler = baska_bolum
		if not baska_musteri.is_empty():
			musteriler = baska_musteri
	var no: int = bolumler[rng.randi_range(0, bolumler.size() - 1)]
	# Hiç bitirilmemiş bölümde en kısa çözüme yakın oynamak beklenmez.
	var aceleci: bool = ilerleme.bitti_mi(no) and rng.randf() < aceleci_olasiligi(ilerleme.gun["no"])
	return {"musteri": musteriler[rng.randi_range(0, musteriler.size() - 1)], "bolum": no,
			"aceleci": aceleci, "yer": range(MASA).filter(func(y): return not y in dolu_yerler)[0],
			"sabir": SABIR, "yeni": true}


## sira'daki siparişi teslim eder. Hamle sınırı aşılmadıysa bahşiş eklenir, müşteri çıkar, ötekilerin
## sabrı azalır, kapıdan yeni müşteri girer; {"bahsis": int, "gidenler": [ad...]} döner (gidenler:
## sabrı bitip gidenler). Sınır aşıldıysa ya da böyle bir sipariş yoksa hiçbir şey değişmez, bahsis 0.
static func teslim_et(ilerleme, sira: int, hamle: int, rng: RandomNumberGenerator) -> Dictionary:
	if sira < 0 or sira >= ilerleme.siparisler.size() or hamle > sinir(ilerleme.siparisler[sira]):
		return {"bahsis": 0, "gidenler": []}
	var kazanc := bahsis(ilerleme.siparisler[sira])
	ilerleme.bahsis += kazanc
	ilerleme.teslim_sayisi += 1
	ilerleme.gun["teslim"] += 1
	ilerleme.gun["bahsis"] += kazanc
	return {"bahsis": kazanc, "gidenler": _siparis_bitti(ilerleme, sira, rng)}


## sira'daki müşteri hamle sınırı dolduğu için kaçar. Ötekilerin sabrı azalır, kapıdan yeni müşteri
## girer. Sabrı bitip gidenlerin adlarını döndürür.
static func kacir(ilerleme, sira: int, rng: RandomNumberGenerator) -> Array:
	if sira < 0 or sira >= ilerleme.siparisler.size():
		return []
	ilerleme.gun["kacan"] += 1
	return _siparis_bitti(ilerleme, sira, rng)


static func _siparis_bitti(ilerleme, sira: int, rng: RandomNumberGenerator) -> Array:
	var giden: Dictionary = ilerleme.siparisler[sira]
	ilerleme.siparisler.remove_at(sira)
	var sabri_biten: Array = []
	for siparis in ilerleme.siparisler:
		siparis["sabir"] -= 1
		if siparis["sabir"] <= 0:
			sabri_biten.append(siparis)
	for siparis in sabri_biten:
		ilerleme.siparisler.erase(siparis)
		ilerleme.gun["kacan"] += 1
	var gidenler: Array = [giden] + sabri_biten
	ilerleme.gun["son_gidenler"] = {"bolumler": gidenler.map(func(s): return s["bolum"]),
			"musteriler": gidenler.map(func(s): return s["musteri"])}
	tahtayi_doldur(ilerleme, rng)
	return sabri_biten.map(func(s): return musteri(s)["ad"])
