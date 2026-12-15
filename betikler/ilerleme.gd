extends RefCounted
## Oyuncunun ilerlemesi: hangi bölümler bitti ve her bölümdeki en iyi (en az) hamle sayısı;
## sipariş tahtasındaki siparişler, toplanan bahşiş ve teslim edilen sipariş sayısı (betikler/siparisler.gd).
## Bölümler sırayla açılır: 1. bölüm hep açık, sonrakiler bir öncekini bitirince açılır.
## Dosyaya JSON olarak kaydedilir; oyunu kapatıp açınca kalınan yerden devam edilir.

const DOSYA := "user://ilerleme.json"
## Haritalar değişince artırılır: eski sürümün kayıtları yeni haritalara uymaz, yok sayılır.
## 2: her pizzada en az 4 malzeme olan yeni haritalar.
const SURUM := 2
## 19. bölümden sonraki haritaların sürümü. Bunlar değişince yalnızca onların rekorları ve siparişleri
## atılır; ilk 18 bölüm, bahşiş ve dükkân olduğu gibi kalır.
## 2: her mutfağın başında tanıtım bölümü, bölümler zorluğa göre sıralı.
const YENI_SURUM := 2
const YENI_ILK := 19

var _en_iyi := {}  # bölüm no (int) -> en az hamle (int)
## Tezgâhtaki siparişler: {"musteri": int, "bolum": int, "aceleci": bool, "yer": int,
## "sabir": int (kaç dakika bekler), "bekledi": int (dakika), "ek_hamle": int (taş fırın ustalığı),
## "yeni": bool (tahtada geliş animasyonu henüz gösterilmedi)}
var siparisler: Array = []
## Dükkânın iş günü: kaçıncı gün (0: hiç açılmadı), kapıda sırada bekleyen, bugün teslim edilen,
## kaçan ve kazanılan bahşiş; "son_gidenler": az önce gidenlerin bölümleri ve müşterileri (hemen
## geri gelmesinler).
var gun := _bos_gun()
## Dükkândan alınanlar (betikler/dukkan.gd'deki kimlikler).
var alinanlar: Array = []
## Alınmış ama oyuncunun kaldırıp depoya koyduğu süsler.
var depodakiler: Array = []
var bahsis := 0
var teslim_sayisi := 0
## En kısa yoldan teslim edilen sipariş sayısı (usta işi).
var usta_isi := 0
## Kazanılan başarımlar: id -> kazanıldığı tarih (betikler/basarimlar.gd).
var basarimlar := {}
## Günün Pizzası rekorları: tarih ("2026-12-15") -> o günün bölümündeki en az hamle.
var gunluk := {}
## Oynanış istatistikleri, yalnızca bu kayıtta (hiçbir yere gönderilmez): bölüm no -> her ISTATISTIK
## alanının toplamı. deneme: bölümün açılması, bitis: bitirilmesi, geri: geri alma, ipucu: alınan
## ipucu, sure: bölümde geçen saniye.
var istatistik := {}
const ISTATISTIK := ["deneme", "bitis", "geri", "ipucu", "sure"]


func bitti_mi(no: int) -> bool:
	return _en_iyi.has(no)


func acik_mi(no: int) -> bool:
	return no == 1 or bitti_mi(no - 1)


## Bölümdeki en az hamle; bölüm hiç bitmediyse -1.
func en_iyi(no: int) -> int:
	return _en_iyi.get(no, -1)


## Bölüm bitince çağrılır. Hamle sayısı öncekinden azsa (ya da ilk kezse) kaydeder ve true döner.
func bolum_bitti(no: int, hamle: int) -> bool:
	if bitti_mi(no) and en_iyi(no) <= hamle:
		return false
	_en_iyi[no] = hamle
	return true


## no bölümünün istatistiğine ekler: say(3, "geri") ya da say(3, "sure", 1.5).
func say(no: int, alan: String, miktar := 1.0) -> void:
	if not istatistik.has(no):
		istatistik[no] = {}
	istatistik[no][alan] = istatistik[no].get(alan, 0.0) + miktar


## no bölümünün istatistiği; olmayan alanlar 0.
func istatistigi(no: int) -> Dictionary:
	var sonuc := {}
	for alan in ISTATISTIK:
		sonuc[alan] = istatistik.get(no, {}).get(alan, 0.0)
	return sonuc


## Günün Pizzası bitince çağrılır; bolum_bitti gibi, ama rekor tarihe göre tutulur.
func gunluk_bitti(tarih: String, hamle: int) -> bool:
	if gunluk.has(tarih) and gunluk[tarih] <= hamle:
		return false
	gunluk[tarih] = hamle
	return true


## O günün Günün Pizzası rekoru; o gün bitmediyse -1.
func gunluk_en_iyi(tarih: String) -> int:
	return gunluk.get(tarih, -1)


## 1..bolum_sayisi arasında açık olan en büyük bölüm numarası.
func son_acik(bolum_sayisi: int) -> int:
	var no := 1
	while no < bolum_sayisi and acik_mi(no + 1):
		no += 1
	return no


func sozluk() -> Dictionary:
	var en_iyi_metin := {}
	for no in _en_iyi:
		en_iyi_metin[str(no)] = _en_iyi[no]
	return {"surum": SURUM, "yeni_surum": YENI_SURUM, "en_iyi": en_iyi_metin, "siparisler": siparisler.duplicate(true),
			"bahsis": bahsis, "teslim_sayisi": teslim_sayisi, "usta_isi": usta_isi,
			"basarimlar": basarimlar.duplicate(), "gun": gun.duplicate(true),
			"alinanlar": alinanlar.duplicate(), "depodakiler": depodakiler.duplicate(), "gunluk": gunluk.duplicate(),
			"istatistik": _istatistik_metni()}


func _istatistik_metni() -> Dictionary:
	var metin := {}
	for no in istatistik:
		metin[str(no)] = istatistik[no].duplicate()
	return metin


static func _bos_gun() -> Dictionary:
	return {"no": 0, "kuyruk": 0, "teslim": 0, "kacan": 0, "bahsis": 0, "gunluk": 0}  # gunluk: 1 ise bugün
	# bir müşteri Günün Pizzası'nı istedi


## sozluk()'ün tersi. Bozuk ya da eksik değerler atlanır; başka sürümün kayıtları yok sayılır.
func sozlukten(veri: Variant) -> void:
	_en_iyi.clear()
	siparisler.clear()
	bahsis = 0
	teslim_sayisi = 0
	usta_isi = 0
	basarimlar = {}
	gun = _bos_gun()
	alinanlar = []
	depodakiler = []
	gunluk = {}
	istatistik = {}
	if not veri is Dictionary or not veri.get("en_iyi") is Dictionary:
		return
	var surum: Variant = veri.get("surum")
	if not (surum is float or surum is int) or int(surum) != SURUM:
		return
	var en_iyi_metin: Dictionary = veri["en_iyi"]
	for anahtar in en_iyi_metin:
		var deger: Variant = en_iyi_metin[anahtar]
		if String(anahtar).is_valid_int() and (deger is float or deger is int) and deger > 0:
			_en_iyi[String(anahtar).to_int()] = int(deger)
	bahsis = _sayi(veri.get("bahsis"))
	teslim_sayisi = _sayi(veri.get("teslim_sayisi"))
	usta_isi = _sayi(veri.get("usta_isi"))
	if veri.get("basarimlar") is Dictionary:
		for id in veri["basarimlar"]:
			if id is String and veri["basarimlar"][id] is String:
				basarimlar[id] = veri["basarimlar"][id]
	if veri.get("siparisler") is Array:
		for s in veri["siparisler"]:
			if s is Dictionary and s.get("aceleci") is bool and _sayi(s.get("musteri"), -1) >= 0 \
					and _sayi(s.get("bolum"), -1) >= 1 and _sayi(s.get("yer"), -1) >= 0:
				siparisler.append({"musteri": _sayi(s["musteri"]), "bolum": _sayi(s["bolum"]),
						"aceleci": s["aceleci"], "yer": _sayi(s["yer"]), "sabir": _sayi(s.get("sabir"), 60),
						"bekledi": _sayi(s.get("bekledi")), "ek_hamle": _sayi(s.get("ek_hamle")),
						"yeni": s.get("yeni") == true})
				if siparisler[-1]["sabir"] < 10:  # sabrı sipariş sayısıyla tutan eski kayıt
					siparisler[-1]["sabir"] = 60
	if veri.get("alinanlar") is Array:
		for id in veri["alinanlar"]:
			if id is String and not id in alinanlar:
				alinanlar.append(id)
	if veri.get("gunluk") is Dictionary:
		for tarih in veri["gunluk"]:
			var hamle := _sayi(veri["gunluk"][tarih])
			if tarih is String and tarih.length() == 10 and hamle > 0:
				gunluk[tarih] = hamle
	if veri.get("istatistik") is Dictionary:
		for anahtar in veri["istatistik"]:
			var alanlar: Variant = veri["istatistik"][anahtar]
			if not String(anahtar).is_valid_int() or not alanlar is Dictionary:
				continue
			for alan in ISTATISTIK:
				var deger: Variant = alanlar.get(alan)
				if (deger is float or deger is int) and deger > 0:
					say(String(anahtar).to_int(), alan, float(deger))
	if veri.get("depodakiler") is Array:
		for id in veri["depodakiler"]:
			if id is String and id in alinanlar and not id in depodakiler:
				depodakiler.append(id)
	if _sayi(veri.get("yeni_surum"), 1) != YENI_SURUM:
		for no in _en_iyi.keys():
			if no >= YENI_ILK:
				_en_iyi.erase(no)
		for no in istatistik.keys():
			if no >= YENI_ILK:
				istatistik.erase(no)
		siparisler = siparisler.filter(func(s: Dictionary) -> bool: return s["bolum"] < YENI_ILK)
	if veri.get("gun") is Dictionary:
		var g: Dictionary = veri["gun"]
		for ad in gun:
			gun[ad] = _sayi(g.get(ad))
		var son: Variant = g.get("son_gidenler")
		if son is Dictionary and son.get("bolumler") is Array and son.get("musteriler") is Array:
			gun["son_gidenler"] = {"bolumler": son["bolumler"].map(func(x): return _sayi(x)),
					"musteriler": son["musteriler"].map(func(x): return _sayi(x))}


## JSON'dan gelen sayı (JSON'da sayılar float olur); sayı değilse ya da eksiyse yedek.
static func _sayi(deger: Variant, yedek := 0) -> int:
	if (deger is float or deger is int) and deger >= 0:
		return int(deger)
	return yedek


func alindi_mi(id: String) -> bool:
	return id in alinanlar


## Taşıma kodu: bütün ilerleme, sıkıştırılıp URL'de bozulmayan base64 ile ("PZK1." ile başlar).
## Önünde sıkıştırılmış verinin SHA-256'sının ilk 8 hanesi durur: bozuk kod açılmaya çalışılmadan
## anlaşılır.
## Başka bir tarayıcıya ya da bilgisayara taşımak için; koddan_yukle ile geri okunur.
const KOD_ONEKI := "PZK1."


func kod() -> String:
	var veri := JSON.stringify(sozluk()).to_utf8_buffer().compress(FileAccess.COMPRESSION_DEFLATE)
	return KOD_ONEKI + _saglama(veri) + "." \
			+ Marshalls.raw_to_base64(veri).replace("+", "-").replace("/", "_").replace("=", "")


static func _saglama(veri: PackedByteArray) -> String:
	var h := HashingContext.new()
	h.start(HashingContext.HASH_SHA256)
	h.update(veri)
	return h.finish().hex_encode().substr(0, 8)


## Koddaki ilerlemeyi bunun yerine koyar. Kod bozuksa ya da başka sürümünse hiçbir şey değişmez,
## false döner.
func koddan_yukle(metin: String) -> bool:
	metin = metin.strip_edges()
	var i := metin.find(KOD_ONEKI)
	if i == -1:
		return false
	var parcalar := metin.substr(i + KOD_ONEKI.length()).split(".")
	if parcalar.size() != 2:
		return false
	var govde := parcalar[1].replace("-", "+").replace("_", "/")
	if govde.is_empty() or not RegEx.create_from_string("^[A-Za-z0-9+/]+$").search(govde):
		return false
	while govde.length() % 4 != 0:
		govde += "="
	var sikisik := Marshalls.base64_to_raw(govde)
	if _saglama(sikisik) != parcalar[0]:
		return false
	var acik := sikisik.decompress_dynamic(4 * 1024 * 1024, FileAccess.COMPRESSION_DEFLATE)
	var json := JSON.new()
	if acik.is_empty() or json.parse(acik.get_string_from_utf8()) != OK:
		return false
	var veri: Variant = json.data
	if not veri is Dictionary or _sayi(veri.get("surum"), -1) != SURUM:
		return false
	sozlukten(veri)
	return true


func kaydet(yol := DOSYA) -> bool:
	var dosya := FileAccess.open(yol, FileAccess.WRITE)
	if dosya == null:
		push_warning("İlerleme kaydedilemedi: %s" % error_string(FileAccess.get_open_error()))
		return false
	dosya.store_string(JSON.stringify(sozluk(), "\t"))
	return true


## Dosyadan okur. Dosya yoksa ya da bozuksa ilerleme boş kalır (oyun baştan başlar).
func yukle(yol := DOSYA) -> void:
	sozlukten(null)
	if not FileAccess.file_exists(yol):
		return
	var json := JSON.new()
	if json.parse(FileAccess.get_file_as_string(yol)) != OK:
		push_warning("İlerleme dosyası bozuk, baştan başlanıyor: %s" % json.get_error_message())
		return
	sozlukten(json.data)
