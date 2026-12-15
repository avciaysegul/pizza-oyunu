extends "res://testler/temel_test.gd"
## Sipariş tahtası (betikler/siparisler.gd): iş günü, sabır, teslim, kaçırma ve kayıt.

const Siparisler := preload("res://betikler/siparisler.gd")
const Ilerleme := preload("res://betikler/ilerleme.gd")
const Bolumler := preload("res://betikler/bolumler.gd")


func _rng(tohum := 1) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = tohum
	return rng


## bitenler: 1'den başlayarak bitirilmiş bölüm sayısı (hepsi en kısa çözümle)
func _ilerleme(bitenler: int) -> Ilerleme:
	var i := Ilerleme.new()
	for no in range(1, bitenler + 1):
		i.bolum_bitti(no, Bolumler.LISTE[no - 1]["en_kisa"])
	return i


## Gün açılmış, tezgâhı dolu bir ilerleme.
func _acilmis(bitenler := 6, tohum := 1) -> Ilerleme:
	var i := _ilerleme(bitenler)
	Siparisler.tahtayi_doldur(i, _rng(tohum))
	return i


func test_ilk_gun_acilir() -> void:
	var i := _ilerleme(5)
	dogru(Siparisler.tahtayi_doldur(i, _rng()), "tahta değişti")
	esit(i.gun["no"], 1, "1. gün")
	esit(i.siparisler.size(), Siparisler.MASA, "tezgâh dolu")
	esit(i.gun["kuyruk"], Siparisler.GUNLUK_MUSTERI - Siparisler.MASA, "gerisi kapıda")
	esit(Siparisler.bekleyen(i), Siparisler.GUNLUK_MUSTERI, "bugünün bütün müşterileri bekliyor")
	for s in i.siparisler:
		esit(s["bekledi"], 0, "henüz beklemedi")
		dogru(absi(s["sabir"] - Siparisler.musteri(s)["sabir"]) <= Siparisler.SABIR_SAPMASI, "kendi sabrı")
		esit(Siparisler.hal(s), "mutlu", "mutlu gelir")
		dogru(s["yeni"], "yeni gelen")
	yanlis(Siparisler.tahtayi_doldur(i, _rng(2)), "dolu tahtaya dokunulmaz")


func test_tek_bolum_acikken_tek_musteri() -> void:
	var i := _ilerleme(0)
	Siparisler.tahtayi_doldur(i, _rng())
	esit(i.siparisler.size(), 1, "tek açık bölüm: tezgâhta tek müşteri")
	esit(i.siparisler[0]["bolum"], 1, "1. bölümün siparişi")
	yanlis(i.siparisler[0]["aceleci"], "bitirilmemiş bölümde aceleci müşteri yok")
	esit(i.gun["kuyruk"], Siparisler.GUNLUK_MUSTERI - 1, "gerisi kapıda")


func test_ayni_bolum_musteri_ve_yer_tekrarlanmaz() -> void:
	for tohum in 20:
		var i := _acilmis(4, tohum)
		var bolumler := {}
		var musteriler := {}
		var yerler := {}
		for s in i.siparisler:
			bolumler[s["bolum"]] = true
			musteriler[s["musteri"]] = true
			yerler[s["yer"]] = true
			dogru(Siparisler.gunluk_mu(s) or i.acik_mi(s["bolum"]), "açık bölüm ya da Günün Pizzası")
		esit(bolumler.size(), Siparisler.MASA, "farklı bölümler (tohum %d)" % tohum)
		esit(musteriler.size(), Siparisler.MASA, "farklı müşteriler (tohum %d)" % tohum)
		esit(yerler.size(), Siparisler.MASA, "farklı yerler (tohum %d)" % tohum)


func test_hamle_siniri() -> void:
	var en_kisa: int = Bolumler.LISTE[1]["en_kisa"]  # 2. bölüm: 32
	esit(Siparisler.sinir({"bolum": 2, "aceleci": false}), Bolumler.iki_yildiz_siniri(2), "normal: 2 yıldız")
	esit(Siparisler.sinir({"bolum": 2, "aceleci": true}), en_kisa + 4, "aceleci: en kısa + onda bir")
	for no in range(1, Bolumler.sayi() + 1):
		dogru(Siparisler.sinir({"bolum": no, "aceleci": true}) >= Bolumler.LISTE[no - 1]["en_kisa"],
				"%d. bölümün aceleci siparişi yapılabilir" % no)


func test_aceleci_gunler_ilerledikce_artar() -> void:
	dogru(Siparisler.aceleci_olasiligi(1) < Siparisler.aceleci_olasiligi(4), "artar")
	esit(Siparisler.aceleci_olasiligi(100), Siparisler.ACELECI_EN_COK, "bir sınırda durur")


func test_teslim_ve_sabir() -> void:
	var i := _acilmis()
	var teslim: Dictionary = i.siparisler[1]
	var digerleri: Array = [i.siparisler[0], i.siparisler[2]]
	var sinir := Siparisler.sinir(teslim)
	for d in digerleri:
		d["sabir"] = 200  # bu testte kimse gitmesin
	var sonuc := Siparisler.teslim_et(i, 1, sinir + 1, _rng())
	esit(sonuc["bahsis"], 0, "sınır aşıldı: bahşiş yok")
	esit(i.siparisler[1], teslim, "sipariş yerinde")
	sonuc = Siparisler.teslim_et(i, 1, sinir, _rng())
	esit(sonuc["bahsis"], Siparisler.bahsis(teslim), "tam sınırda teslim")
	esit(i.bahsis, Siparisler.bahsis(teslim), "bahşiş eklendi")
	esit(i.gun["teslim"], 1, "bugün teslim edilen")
	esit(i.gun["bahsis"], Siparisler.bahsis(teslim), "bugünün bahşişi")
	yanlis(teslim in i.siparisler, "müşteri çıktı")
	for d in digerleri:
		esit(d["bekledi"], Siparisler.dakika(sinir), "bekleyenler pizzanın hamlesi kadar bekledi")
	esit(i.siparisler.size(), Siparisler.MASA, "kapıdan yeni müşteri girdi")
	esit(i.gun["kuyruk"], Siparisler.GUNLUK_MUSTERI - Siparisler.MASA - 1, "kapıdaki sıra kısaldı")
	var gelen: Dictionary = i.siparisler.filter(func(s): return not s in digerleri)[0]
	esit(gelen["yer"], teslim["yer"], "boşalan yere geçti")
	yanlis(gelen["bolum"] == teslim["bolum"], "az önceki pizzayı istemez")


func test_sabri_biten_gider() -> void:
	var i := _acilmis()
	i.siparisler[0]["bekledi"] = i.siparisler[0]["sabir"] - 1
	i.siparisler[2]["sabir"] = 200
	var sabirsiz: Dictionary = i.siparisler[0]
	var ad: String = Siparisler.ad(sabirsiz)
	var sonuc := Siparisler.teslim_et(i, 1, 1, _rng())
	esit(sonuc["gidenler"], [ad], "sabrı biten gitti")
	for s in i.siparisler:
		yanlis(s["musteri"] == sabirsiz["musteri"] or s["bolum"] == sabirsiz["bolum"], "giden hemen geri gelmez")
	yanlis(sabirsiz in i.siparisler, "tezgâhtan kalktı")
	esit(i.gun["kacan"], 1, "kaçan sayıldı")
	esit(i.siparisler.size(), Siparisler.MASA, "iki yere de kapıdan müşteri girdi")
	esit(i.gun["kuyruk"], 0, "sıra bitti")


func test_hal_ve_dakika() -> void:
	esit(Siparisler.dakika(41), 21, "hamle başına yarım dakika, yukarı yuvarlanır")
	var s := {"sabir": 60, "bekledi": 39}
	esit(Siparisler.hal(s), "mutlu", "39. dakika")
	s["bekledi"] = 40
	esit(Siparisler.hal(s), "sikkin", "40. dakikada sıkılır")
	s["bekledi"] = 50
	esit(Siparisler.hal(s), "kizgin", "50. dakikada kızar")
	esit(Siparisler.kalan(s), 10, "kalan sabır")
	dogru(Siparisler.MUSTERILER[4]["sabir"] < Siparisler.MUSTERILER[0]["sabir"], "memur teyzeden az bekler")


func test_kacirilan_musteri_gider_yerine_sira_gelir() -> void:
	var i := _acilmis()
	for s in i.siparisler:
		s["sabir"] = 200
	var kacan: Dictionary = i.siparisler[0]
	var gidenler := Siparisler.kacir(i, 0, _rng())
	esit(gidenler, [], "kimsenin sabrı bitmedi")
	esit(i.gun["kacan"], 1, "kaçan sayıldı")
	esit(i.bahsis, 0, "bahşiş yok")
	yanlis(kacan in i.siparisler, "müşteri gitti")
	esit(i.siparisler.size(), Siparisler.MASA, "kapıdan yeni müşteri girdi")


func test_gun_biter_ve_yeni_gun_baslar() -> void:
	var i := _acilmis()
	for s in i.siparisler:
		s["sabir"] = 500
	var n := 0
	while not i.siparisler.is_empty() and n < 20:
		Siparisler.teslim_et(i, 0, 1, _rng(n))
		n += 1
	dogru(Siparisler.gun_bitti_mi(i), "gün bitti")
	esit(i.gun["teslim"] + i.gun["kacan"], Siparisler.GUNLUK_MUSTERI, "bugünün bütün müşterileri")
	esit(Siparisler.bekleyen(i), 0, "bekleyen yok")
	yanlis(Siparisler.tahtayi_doldur(i, _rng()), "biten günde kendiliğinden müşteri gelmez")
	Siparisler.yeni_gun(i, _rng())
	esit(i.gun["no"], 2, "2. gün")
	esit(i.gun["teslim"], 0, "günün sayaçları sıfırlandı")
	esit(Siparisler.bekleyen(i), Siparisler.GUNLUK_MUSTERI, "yeni müşteriler")
	yanlis(Siparisler.gun_bitti_mi(i), "gün sürüyor")


func test_kapanan_bolumun_siparisi_atilir() -> void:
	var i := _acilmis(0)
	i.siparisler = [{"musteri": 0, "bolum": 7, "aceleci": false, "yer": 0, "sabir": 60, "bekledi": 0, "yeni": false},
			{"musteri": 9, "bolum": 1, "aceleci": false, "yer": 1, "sabir": 60, "bekledi": 0, "yeni": false}]
	Siparisler.tahtayi_doldur(i, _rng())
	esit(i.siparisler.size(), 1, "geçersizler atıldı, sıradan biri geldi")
	esit(i.siparisler[0]["bolum"], 1, "açık bölüm")


func test_kayit_ve_bozuk_veri() -> void:
	var i := _acilmis()
	i.bahsis = 35
	i.teslim_sayisi = 2
	Siparisler.teslim_et(i, 0, 1, _rng())
	var j := Ilerleme.new()
	j.sozlukten(JSON.parse_string(JSON.stringify(i.sozluk())))
	esit(j.siparisler, i.siparisler, "siparişler")
	esit(j.gun, i.gun, "gün")
	esit(j.bahsis, i.bahsis, "bahşiş")
	esit(j.teslim_sayisi, 3, "teslim sayısı")
	var veri: Dictionary = i.sozluk()
	veri["bahsis"] = "çok"
	veri["gun"] = {"no": "bir"}
	veri["siparisler"] = [{"musteri": 1}, "bozuk", {"musteri": 0, "bolum": 2, "aceleci": true, "yer": 1}]
	j.sozlukten(JSON.parse_string(JSON.stringify(veri)))
	esit(j.bahsis, 0, "bozuk bahşiş sıfır")
	esit(j.gun["no"], 0, "bozuk gün: hiç açılmamış")
	esit(j.siparisler.size(), 1, "yalnızca düzgün sipariş okunur")
	esit(j.siparisler[0]["sabir"], 60, "sabrı yazılmamış eski kayıt: bir saat")
	esit(j.siparisler[0]["bekledi"], 0, "beklemesi yazılmamış")
	j.sozlukten({"surum": Ilerleme.SURUM, "en_iyi": {}})
	esit(j.siparisler.size(), 0, "siparişsiz eski kayıt")


func test_on_farkli_musteri_cizimleriyle() -> void:
	dogru(Siparisler.MUSTERILER.size() >= 10, "en az on müşteri")
	var cizimler := {}
	for m in Siparisler.MUSTERILER:
		cizimler[m["cizim"]] = true
		for hal in ["", "_sikkin", "_kizgin", "_uzgun"]:
			dogru(ResourceLoader.exists("res://varliklar/cizimler/%s%s.png" % [m["cizim"], hal]), m["cizim"] + hal + " çizimi")
	esit(cizimler.size(), Siparisler.MUSTERILER.size(), "her müşteri başka görünür")


func test_yeni_mutfagin_pizzalari_daha_sik_istenir() -> void:
	# 1-20 bitti: 21. bölüm de açık; 5. mutfaktan (19-21) açık üç bölüm var, öncekilerden on sekiz.
	var yeni := 0
	var toplam := 0
	for tohum in 60:
		var i := _acilmis(20, tohum)
		for s in i.siparisler:
			if Siparisler.gunluk_mu(s):
				continue
			toplam += 1
			if Bolumler.LISTE[s["bolum"] - 1]["mutfak"] == 5:
				yeni += 1
	# Eşit seçilseydi siparişlerin yedide biri kadarı 5. mutfaktan olurdu; artık çok daha fazlası.
	dogru(yeni > toplam / 4, "yeni mutfaktan %d / %d sipariş" % [yeni, toplam])


func test_her_gun_bir_musteri_gunun_pizzasini_ister() -> void:
	for tohum in 15:
		var i := _ilerleme(10)
		var rng := _rng(tohum)
		Siparisler.tahtayi_doldur(i, rng)
		var gunlukler := 0
		while not Siparisler.gun_bitti_mi(i):
			var sira := 0
			for k in i.siparisler.size():
				if Siparisler.gunluk_mu(i.siparisler[k]):
					gunlukler += 1
					sira = k  # sayılan Günün Pizzası siparişi gönderilir, bir daha sayılmaz
			Siparisler.kacir(i, sira, rng)
		esit(gunlukler, 1, "tohum %d: günde tam bir Günün Pizzası siparişi" % tohum)


func test_az_bolum_acikken_gunun_pizzasi_istenmez() -> void:
	var i := _ilerleme(1)
	var rng := _rng(3)
	Siparisler.tahtayi_doldur(i, rng)
	while not Siparisler.gun_bitti_mi(i):
		yanlis(i.siparisler.any(func(s): return Siparisler.gunluk_mu(s)), "iki bölüm açıkken yok")
		Siparisler.kacir(i, 0, rng)


func test_en_kisa_yoldan_teslim_usta_isi() -> void:
	var i := _acilmis(6)
	var s: Dictionary = i.siparisler[0]
	var en_kisa: int = Bolumler.bilgi(s["bolum"])["en_kisa"]
	var normal := Siparisler.bahsis(s, i)
	var sonuc := Siparisler.teslim_et(i, 0, en_kisa, _rng())
	dogru(sonuc["usta_isi"], "en kısa yoldan usta işi")
	esit(sonuc["bahsis"], normal + Siparisler.USTA_ISI_BAHSISI, "usta işi bahşişi eklenir")
	var s2: Dictionary = i.siparisler[0]
	var sonuc2 := Siparisler.teslim_et(i, 0, Bolumler.bilgi(s2["bolum"])["en_kisa"] + 1, _rng())
	yanlis(sonuc2["usta_isi"], "bir hamle fazlası usta işi değil")
