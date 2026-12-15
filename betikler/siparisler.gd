extends RefCounted
## Sipariş tahtası: dükkânın iş günleri, tezgâhta bekleyen müşteriler ve siparişleri.
##
## Dükkân gün gün çalışır. Her gün GUNLUK_MUSTERI müşteri gelir: tezgâhta en çok MASA kişi bekler,
## gerisi kapıda sırasını bekler; tezgâhta yer açılınca sıradaki içeri girer.
## Her sipariş, oyuncunun açtığı bir bölümün pizzası ve bir hamle sınırıdır. Pizza sınırı aşmadan
## fırına girerse müşteri bahşiş bırakıp çıkar; sınır dolarsa müşteri bekleyemez, kaçar.
## Müşterilerin sabrı dakikayla ölçülür ve kişiden kişiye değişir (öğle arasındaki memur az, teyze çok
## bekler). Tezgâhta zaman hamleyle geçer: bir sipariş bittiğinde (teslim edildi ya da kaçtı), o pizza
## için yapılan her hamle bekleyen öteki müşterilere yarım dakika bekleme olarak yazılır. Bekleyen
## müşteri sabrının üçte ikisinde sıkılır, altıda beşinde kızar; sabrı biten bahşiş bırakmadan gider.
## Oyuncu böylece hangi siparişi önce, ne kadar az hamleyle yapacağına karar verir. Gelen ve kalan müşteri bitince gün biter, gün sonu
## özetinden sonra yeni gün başlar; günler ilerledikçe aceleci müşteri artar.
## Siparişler, gün ve bahşiş ilerlemeyle birlikte kaydedilir (betikler/ilerleme.gd).
## Her iş gününde bir müşteri Günün Pizzası'nı ister (bölüm Bolumler.GUNLUK_NO; bölüm kitabındaki ilk
## birkaç bölüm bitince). Pizza en kısa çözüm kadar hamleyle teslim edilirse "usta işi" bahşişi eklenir.

const Bolumler := preload("res://betikler/bolumler.gd")

const Dukkan := preload("res://betikler/dukkan.gd")

const MASA := 3  # tezgâhta aynı anda en çok kaç müşteri bekler (dördüncü tabureyle 4)
const GUNLUK_MUSTERI := 5  # ışıklı tabelayla bir fazlası
const HAMLE_DAKIKASI := 0.5  # tezgâhta bir hamlede geçen zaman
const SABIR_SAPMASI := 5  # müşterinin sabrı kendi ortalamasından bu kadar dakika eksik ya da fazla olabilir
## Bekleyen müşterinin hâli, bekleme süresinin sabrına oranına göre.
const SIKILMA := 2.0 / 3.0
const KIZMA := 5.0 / 6.0
const NORMAL_BAHSIS := 10
const ACELECI_BAHSIS := 25
## Aceleci müşteri olasılığı: ilk gün bu kadar, her gün biraz artar (yalnızca bitirilmiş bölümlerde).
const ACELECI_ILK := 0.2
const ACELECI_ARTIS := 0.05
const ACELECI_EN_COK := 0.5
## En kısa çözüm kadar hamleyle (üç yıldızlık) teslim edilen siparişe eklenen bahşiş.
const USTA_ISI_BAHSISI := 10
## Günün Pizzası siparişi ancak bu kadar bölüm açıkken gelir; gün içinde her yeni müşteride bu
## olasılıkla, gelmediyse günün son müşterisi ister.
const GUNLUK_SIPARIS_ACIK := 4
const GUNLUK_SIPARIS_OLASILIGI := 0.35

## Yeni siparişin, açık olan en son mutfağın pizzalarından olma olasılığı (geri kalanında bütün açık
## bölümler eşit).
const YENI_PIZZA_OLASILIGI := 0.5

## Müşteriler. "soz" pizzanın adıyla doldurulur (%s); çeviriler betikler/ceviri.gd'de.
## "sabir": ortalama kaç dakika bekler.
const MUSTERILER := [
	{"ad": "Nermin Teyze", "cizim": "musteri_teyze", "sabir": 75, "soz": "Evladım, bana bir %s yapıver."},
	{"ad": "Rıza Amca", "cizim": "musteri_amca", "sabir": 60, "soz": "Usta, bir %s! Bol malzemeli olsun."},
	{"ad": "Defne", "cizim": "musteri_ogrenci", "sabir": 45, "soz": "Bir %s alabilir miyim? Sınavım var."},
	{"ad": "Emir", "cizim": "musteri_cocuk", "sabir": 40, "soz": "Bana %s! Karnım zil çalıyor."},
	{"ad": "Kaan Bey", "cizim": "musteri_memur", "sabir": 30, "soz": "Bir %s lütfen, öğle arasındayım."},
	{"ad": "Selin", "cizim": "musteri_ressam", "sabir": 55, "soz": "Bir %s lütfen, boyalarım kurusun o arada."},
	{"ad": "Hasan Usta", "cizim": "musteri_isci", "sabir": 35, "soz": "Ustam, bir %s! İskeleye dönmem lazım."},
	{"ad": "Zeynep", "cizim": "musteri_zeynep", "sabir": 50, "soz": "Bir %s rica edeyim, arkadaşlarım bekliyor."},
	{"ad": "Kerem", "cizim": "musteri_kerem", "sabir": 40, "soz": "Abi bir %s! Maç başlamak üzere."},
	{"ad": "Doktor Elif", "cizim": "musteri_doktor", "sabir": 25, "soz": "Bir %s lütfen, nöbetim birazdan başlıyor."},
]


## Siparişin hamle sınırı. Normal müşteri 2 yıldızın sınırını bekler; aceleci müşteri en kısa
## çözümden en çok onda biri kadar (yukarı yuvarlanır) fazlasını. Taş fırın ustalığı ("ek_hamle") ekler.
static func sinir(siparis: Dictionary) -> int:
	var no: int = siparis["bolum"]
	var ek: int = siparis.get("ek_hamle", 0)
	if siparis["aceleci"]:
		var en_kisa: int = Bolumler.bilgi(no)["en_kisa"]
		return en_kisa + ceili(en_kisa / 10.0) + ek
	return Bolumler.iki_yildiz_siniri(no) + ek


## Bu kadar hamlede tezgâhta geçen dakika. Çay ocağı varsa bekleyenlere zaman daha yavaş geçer.
static func dakika(hamle: int, ilerleme = null) -> int:
	var hiz := Dukkan.CAYLI_DAKIKA if ilerleme != null and ilerleme.alindi_mi("cay") else HAMLE_DAKIKASI
	return ceili(hamle * hiz)


## Bekleyen müşterinin hâli: "mutlu", "sikkin" ya da "kizgin".
static func hal(siparis: Dictionary) -> String:
	var oran := float(siparis.get("bekledi", 0)) / maxf(siparis["sabir"], 1.0)
	if oran >= KIZMA:
		return "kizgin"
	if oran >= SIKILMA:
		return "sikkin"
	return "mutlu"


## Müşterinin kalan sabrı (dakika).
static func kalan(siparis: Dictionary) -> int:
	return maxi(siparis["sabir"] - siparis.get("bekledi", 0), 0)


## Tezgâhta kaç müşteri bekleyebilir.
static func masa(ilerleme) -> int:
	return MASA + (1 if ilerleme.alindi_mi("dorduncu") else 0)


static func gunluk_musteri(ilerleme) -> int:
	return GUNLUK_MUSTERI + (1 if ilerleme.alindi_mi("tabela") else 0) + (1 if ilerleme.alindi_mi("defter") else 0)


## Siparişin bahşişi; bahşiş kavanozu her bahşişe, altın kürek aceleci müşterinin bahşişine ekler.
static func bahsis(siparis: Dictionary, ilerleme = null) -> int:
	var ek := 0
	if ilerleme != null:
		if ilerleme.alindi_mi("kavanoz"):
			ek += Dukkan.KAVANOZ_BAHSISI
		if ilerleme.alindi_mi("kurek") and siparis["aceleci"]:
			ek += Dukkan.KUREK_BAHSISI
	return (ACELECI_BAHSIS if siparis["aceleci"] else NORMAL_BAHSIS) + ek


static func musteri(siparis: Dictionary) -> Dictionary:
	return MUSTERILER[siparis["musteri"]]


## Müşterinin seçili dildeki adı (Nermin Teyze -> Auntie Nermin).
static func ad(siparis: Dictionary) -> String:
	return TranslationServer.translate(musteri(siparis)["ad"])


## Müşterinin isteği, seçili dilde ve pizzanın adıyla.
static func istek(siparis: Dictionary) -> String:
	return TranslationServer.translate(musteri(siparis)["soz"]) \
			% TranslationServer.translate(Bolumler.bilgi(siparis["bolum"])["ad"])


static func gunluk_mu(siparis: Dictionary) -> bool:
	return siparis["bolum"] == Bolumler.GUNLUK_NO


## Işıklı tabela aceleci müşterileri de çeker.
static func aceleci_olasiligi(gun: int, tabela := false) -> float:
	return minf(ACELECI_ILK + ACELECI_ARTIS * (gun - 1), ACELECI_EN_COK) + (Dukkan.TABELA_ACELECI if tabela else 0.0)


## Bugün gelecek müşterilerin hepsi geldi ve gitti mi? (Gün sonu özeti gösterilir.)
static func gun_bitti_mi(ilerleme) -> bool:
	return ilerleme.gun["no"] > 0 and ilerleme.siparisler.is_empty() and ilerleme.gun["kuyruk"] <= 0


## Tezgâhta ve kapıda bekleyen müşteri sayısı.
static func bekleyen(ilerleme) -> int:
	return ilerleme.siparisler.size() + maxi(ilerleme.gun["kuyruk"], 0)


## Yeni günü açar: kapıda bugünün müşterileri sıraya girer, günün sayaçları sıfırlanır.
static func yeni_gun(ilerleme, rng: RandomNumberGenerator) -> void:
	ilerleme.gun = {"no": ilerleme.gun["no"] + 1, "kuyruk": gunluk_musteri(ilerleme), "teslim": 0, "kacan": 0,
			"bahsis": 0, "gunluk": 0}
	ilerleme.siparisler.clear()
	tahtayi_doldur(ilerleme, rng)


## Geçersiz siparişleri atar (bölümü artık açık değilse, bölüm ya da müşteri yoksa) ve tezgâhta yer
## varsa kapıdaki sıradan müşteri alır. Aynı anda iki müşteri aynı bölümü istemez, aynı müşteri iki
## kez gelmez; açık bölüm masa sayısından azsa o kadar müşteri bekler. Her siparişin tezgâhta bir yeri vardır
## ("yer", 0'dan masa-1'e); yeni gelen, boşalan yere geçer. Hiç gün açılmadıysa ilk gün açılır.
## Tahta değiştiyse true döner.
static func tahtayi_doldur(ilerleme, rng: RandomNumberGenerator) -> bool:
	if ilerleme.gun["no"] <= 0:
		yeni_gun(ilerleme, rng)
		return true
	var degisti := false
	var masa_sayisi := masa(ilerleme)
	var gecerli: Array = []
	for siparis in ilerleme.siparisler:
		var no: int = siparis["bolum"]
		var ayni_bolum := gecerli.any(func(s): return s["bolum"] == no)
		var ayni_musteri := gecerli.any(func(s): return s["musteri"] == siparis["musteri"])
		var ayni_yer := gecerli.any(func(s): return s["yer"] == siparis["yer"])
		var bolum_var: bool = no == Bolumler.GUNLUK_NO or (no >= 1 and no <= Bolumler.sayi() and ilerleme.acik_mi(no))
		if siparis["yer"] >= 0 and siparis["yer"] < masa_sayisi and not ayni_yer and bolum_var \
				and siparis["musteri"] < MUSTERILER.size() \
				and not ayni_bolum and not ayni_musteri:
			gecerli.append(siparis)
		else:
			degisti = true
	ilerleme.siparisler = gecerli
	var acik_bolumler: Array = range(1, Bolumler.sayi() + 1).filter(func(no): return ilerleme.acik_mi(no))
	while ilerleme.gun["kuyruk"] > 0 and ilerleme.siparisler.size() < mini(masa_sayisi, acik_bolumler.size()):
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
	# Yeni açılan mutfağın pizzaları daha sık istenir: müşteriler menüdeki yeni pizzaları merak eder.
	var son_mutfak: int = bolumler.map(func(n): return Bolumler.LISTE[n - 1]["mutfak"]).max()
	var yeniler := bolumler.filter(func(n): return Bolumler.LISTE[n - 1]["mutfak"] == son_mutfak)
	if yeniler.size() < bolumler.size() and rng.randf() < YENI_PIZZA_OLASILIGI:
		bolumler = yeniler
	var no: int = bolumler[rng.randi_range(0, bolumler.size() - 1)]
	# Günde bir müşteri Günün Pizzası'nı ister: rastgele bir müşteri, olmadıysa günün sonuncusu.
	if ilerleme.gun.get("gunluk", 0) == 0 and acik_bolumler.size() >= GUNLUK_SIPARIS_ACIK \
			and not Bolumler.GUNLUK_NO in dolu_bolumler \
			and (ilerleme.gun["kuyruk"] <= 1 or rng.randf() < GUNLUK_SIPARIS_OLASILIGI):
		no = Bolumler.GUNLUK_NO
		ilerleme.gun["gunluk"] = 1
	# Hiç bitirilmemiş bölümde en kısa çözüme yakın oynamak beklenmez.
	var aceleci: bool = ilerleme.bitti_mi(no) \
			and rng.randf() < aceleci_olasiligi(ilerleme.gun["no"], ilerleme.alindi_mi("tabela"))
	var kim: int = musteriler[rng.randi_range(0, musteriler.size() - 1)]
	var sabir: int = MUSTERILER[kim]["sabir"] + rng.randi_range(-1, 1) * SABIR_SAPMASI
	if ilerleme.alindi_mi("tabure"):
		sabir += Dukkan.TABURE_SABRI
	return {"musteri": kim, "bolum": no, "aceleci": aceleci,
			"yer": range(masa(ilerleme)).filter(func(y): return not y in dolu_yerler)[0],
			"sabir": sabir, "bekledi": 0, "ek_hamle": Dukkan.USTA_HAMLESI if ilerleme.alindi_mi("usta") else 0,
			"yeni": true}


## sira'daki siparişi teslim eder. Hamle sınırı aşılmadıysa bahşiş eklenir, müşteri çıkar, ötekiler
## hamle kadar bekler, kapıdan yeni müşteri girer; {"bahsis": int, "gidenler": [ad...]} döner (gidenler:
## sabrı bitip gidenler). Sınır aşıldıysa ya da böyle bir sipariş yoksa hiçbir şey değişmez, bahsis 0.
static func teslim_et(ilerleme, sira: int, hamle: int, rng: RandomNumberGenerator) -> Dictionary:
	if sira < 0 or sira >= ilerleme.siparisler.size() or hamle > sinir(ilerleme.siparisler[sira]):
		return {"bahsis": 0, "usta_isi": false, "gidenler": []}
	var kazanc := bahsis(ilerleme.siparisler[sira], ilerleme)
	var usta_isi: bool = hamle <= Bolumler.bilgi(ilerleme.siparisler[sira]["bolum"])["en_kisa"]
	if usta_isi:
		kazanc += USTA_ISI_BAHSISI
		ilerleme.usta_isi += 1
	ilerleme.bahsis += kazanc
	ilerleme.teslim_sayisi += 1
	ilerleme.gun["teslim"] += 1
	ilerleme.gun["bahsis"] += kazanc
	return {"bahsis": kazanc, "usta_isi": usta_isi,
			"gidenler": _siparis_bitti(ilerleme, sira, dakika(hamle, ilerleme), rng)}


## sira'daki müşteri hamle sınırı dolduğu için kaçar. Ötekiler sınır kadar hamle bekler, kapıdan yeni müşteri
## girer. Sabrı bitip gidenlerin adlarını döndürür.
static func kacir(ilerleme, sira: int, rng: RandomNumberGenerator) -> Array:
	if sira < 0 or sira >= ilerleme.siparisler.size():
		return []
	ilerleme.gun["kacan"] += 1
	return _siparis_bitti(ilerleme, sira, dakika(sinir(ilerleme.siparisler[sira]), ilerleme), rng)


static func _siparis_bitti(ilerleme, sira: int, gecen: int, rng: RandomNumberGenerator) -> Array:
	var giden: Dictionary = ilerleme.siparisler[sira]
	ilerleme.siparisler.remove_at(sira)
	var sabri_biten: Array = []
	for siparis in ilerleme.siparisler:
		siparis["bekledi"] = siparis.get("bekledi", 0) + gecen
		if siparis["bekledi"] >= siparis["sabir"]:
			sabri_biten.append(siparis)
	for siparis in sabri_biten:
		ilerleme.siparisler.erase(siparis)
		ilerleme.gun["kacan"] += 1
	var gidenler: Array = [giden] + sabri_biten
	ilerleme.gun["son_gidenler"] = {"bolumler": gidenler.map(func(s): return s["bolum"]),
			"musteriler": gidenler.map(func(s): return s["musteri"])}
	tahtayi_doldur(ilerleme, rng)
	return sabri_biten.map(func(s): return ad(s))
