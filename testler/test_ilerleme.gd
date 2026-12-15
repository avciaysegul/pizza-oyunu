extends "res://testler/temel_test.gd"

const Ilerleme := preload("res://betikler/ilerleme.gd")

const TEST_DOSYASI := "user://test_ilerleme.json"


func test_basta_yalnizca_ilk_bolum_acik() -> void:
	var i := Ilerleme.new()
	dogru(i.acik_mi(1), "1. bölüm")
	yanlis(i.acik_mi(2), "2. bölüm")
	yanlis(i.bitti_mi(1), "bitmedi")
	esit(i.en_iyi(1), -1, "en iyi yok")
	esit(i.son_acik(10), 1, "son açık")


func test_bolum_bitince_sonraki_acilir() -> void:
	var i := Ilerleme.new()
	dogru(i.bolum_bitti(1, 8), "ilk kez bitti")
	dogru(i.acik_mi(2), "2. bölüm açıldı")
	yanlis(i.acik_mi(3), "3. bölüm kapalı")
	esit(i.en_iyi(1), 8, "en iyi")
	esit(i.son_acik(10), 2, "son açık")


func test_son_acik_bolum_sayisini_gecmez() -> void:
	var i := Ilerleme.new()
	for no in range(1, 4):
		i.bolum_bitti(no, 10)
	esit(i.son_acik(3), 3, "son bölüm bitse de bölüm sayısı")


func test_yalnizca_daha_iyi_hamle_kaydedilir() -> void:
	var i := Ilerleme.new()
	i.bolum_bitti(1, 10)
	yanlis(i.bolum_bitti(1, 12), "daha kötü")
	yanlis(i.bolum_bitti(1, 10), "eşit")
	esit(i.en_iyi(1), 10, "değişmedi")
	dogru(i.bolum_bitti(1, 7), "daha iyi")
	esit(i.en_iyi(1), 7, "yeni rekor")


func test_sozluge_ve_geri() -> void:
	var i := Ilerleme.new()
	i.bolum_bitti(1, 6)
	i.bolum_bitti(2, 17)
	var j := Ilerleme.new()
	j.sozlukten(JSON.parse_string(JSON.stringify(i.sozluk())))
	esit(j.en_iyi(1), 6, "1. bölüm")
	esit(j.en_iyi(2), 17, "2. bölüm")
	dogru(j.acik_mi(3), "3. bölüm açık")


func test_bozuk_veri_atlanir() -> void:
	var i := Ilerleme.new()
	i.sozlukten({"surum": Ilerleme.SURUM, "en_iyi": {"1": 6, "iki": 5, "3": "çok", "4": -2, "5": 9.0}})
	esit(i.en_iyi(1), 6, "geçerli")
	esit(i.en_iyi(3), -1, "sayı olmayan hamle")
	esit(i.en_iyi(4), -1, "eksi hamle")
	esit(i.en_iyi(5), 9, "JSON'dan gelen ondalıklı sayı")
	i.sozlukten("bozuk")
	esit(i.en_iyi(1), -1, "sözlük değilse boşalır")
	i.sozlukten(null)
	yanlis(i.bitti_mi(1), "null")


func test_eski_surumun_kayitlari_yok_sayilir() -> void:
	var i := Ilerleme.new()
	i.sozlukten({"surum": 1, "en_iyi": {"1": 6, "2": 19}})
	yanlis(i.bitti_mi(1), "eski haritaların kaydı")
	esit(i.son_acik(18), 1, "yalnızca 1. bölüm açık")
	i.sozlukten({"en_iyi": {"1": 6}})
	yanlis(i.bitti_mi(1), "sürümü yazmayan kayıt")


func test_yeni_haritalar_degisince_yalnizca_onlarin_kaydi_atilir() -> void:
	var i := Ilerleme.new()
	i.sozlukten({"surum": Ilerleme.SURUM, "en_iyi": {"5": 40, "18": 50, "19": 30, "30": 60}, "bahsis": 7,
			"siparisler": [{"musteri": 1, "bolum": 3, "aceleci": false, "yer": 0},
				{"musteri": 2, "bolum": 25, "aceleci": false, "yer": 1}]})
	dogru(i.bitti_mi(5) and i.bitti_mi(18), "ilk 18 bölüm kalır")
	yanlis(i.bitti_mi(19) or i.bitti_mi(30), "19 ve sonrası atılır")
	esit(i.bahsis, 7, "bahşiş kalır")
	esit(i.siparisler.size(), 1, "yeni bölümün siparişi atılır")
	i.sozlukten(i.sozluk())
	i.sozlukten({"surum": Ilerleme.SURUM, "yeni_surum": Ilerleme.YENI_SURUM, "en_iyi": {"19": 30}})
	dogru(i.bitti_mi(19), "aynı sürümde 19 kalır")


func test_dosyaya_kaydet_ve_yukle() -> void:
	var i := Ilerleme.new()
	i.bolum_bitti(1, 6)
	dogru(i.kaydet(TEST_DOSYASI), "kaydedildi")
	var j := Ilerleme.new()
	j.yukle(TEST_DOSYASI)
	esit(j.en_iyi(1), 6, "yüklendi")
	DirAccess.remove_absolute(TEST_DOSYASI)


func test_dosya_yoksa_ya_da_bozuksa_bos_baslar() -> void:
	var i := Ilerleme.new()
	i.bolum_bitti(1, 6)
	i.yukle("user://olmayan_dosya.json")
	yanlis(i.bitti_mi(1), "dosya yok")
	var dosya := FileAccess.open(TEST_DOSYASI, FileAccess.WRITE)
	dosya.store_string("{bu json değil")
	dosya.close()
	i.yukle(TEST_DOSYASI)
	yanlis(i.bitti_mi(1), "bozuk dosya")
	DirAccess.remove_absolute(TEST_DOSYASI)


func test_gunun_pizzasi_rekoru_tarihe_gore_kaydedilir() -> void:
	var i := Ilerleme.new()
	esit(i.gunluk_en_iyi("2026-12-15"), -1, "bitmemiş gün")
	dogru(i.gunluk_bitti("2026-12-15", 30), "ilk bitiş rekor")
	yanlis(i.gunluk_bitti("2026-12-15", 31), "daha uzunu rekor değil")
	dogru(i.gunluk_bitti("2026-12-15", 25), "daha kısası rekor")
	var j := Ilerleme.new()
	j.sozlukten(JSON.parse_string(JSON.stringify(i.sozluk())))
	esit(j.gunluk_en_iyi("2026-12-15"), 25, "kayıttan geri gelir")
	esit(j.gunluk_en_iyi("2026-12-16"), -1, "başka gün ayrı")
	yanlis(j.bitti_mi(1000), "günlük rekor bölüm listesine karışmaz")


func test_gunun_pizzasinda_seri_bahsisi_gunde_bir_kez() -> void:
	var Genel_ := load("res://betikler/genel.gd")
	var g = Genel_.new()
	g.ilerleme = KaydetmeyenIlerleme.new()  # testler gerçek kayıt dosyasına yazmaz
	var Gunluk = load("res://betikler/gunluk.gd")
	var dun: String = Gunluk.kaydir(Gunluk.bugun(), -1)
	g.ilerleme.gunluk[dun] = 30
	g.bolum_bitti(1000, 35)
	esit(g.son_seri_bahsisi, 10, "iki günlük seri: 10 bahşiş")
	esit(g.ilerleme.bahsis, 10, "bahşişe eklendi")
	g.bolum_bitti(1000, 33)
	esit(g.son_seri_bahsisi, 0, "aynı gün ikinci bitiş bahşiş vermez")
	esit(g.ilerleme.bahsis, 10, "bahşiş değişmedi")
	g.free()


class KaydetmeyenIlerleme extends "res://betikler/ilerleme.gd":
	func kaydet(_yol := DOSYA) -> bool:
		return true


func test_tasima_kodu_gidip_gelir() -> void:
	var i := Ilerleme.new()
	i.bolum_bitti(1, 30)
	i.bolum_bitti(2, 40)
	i.bahsis = 123
	i.alinanlar = ["vespa"]
	i.gunluk_bitti("2026-12-20", 33)
	var kod := i.kod()
	dogru(kod.begins_with(Ilerleme.KOD_ONEKI), "önek")
	for c in ["+", "/", "=", " ", "\n"]:
		yanlis(c in kod, "kodda '%s' yok" % c)
	var j := Ilerleme.new()
	j.bolum_bitti(5, 10)
	dogru(j.koddan_yukle("  " + kod + "\n"), "kod yüklenir")
	esit(j.sozluk(), i.sozluk(), "bütün ilerleme aynı")
	yanlis(j.bitti_mi(5), "eski ilerlemenin yerine geçer")


func test_bozuk_tasima_kodu_bir_sey_degistirmez() -> void:
	var j := Ilerleme.new()
	j.bolum_bitti(5, 10)
	var once := j.sozluk()
	for kod in ["", "PZK1.", "PZK1.!!!", "PZK1.AAAA", "PZK1.12345678.AAAA", "merhaba", "PZ1.eyJoIjoiIyJ9"]:
		yanlis(j.koddan_yukle(kod), "reddedilir: '%s'" % kod)
	esit(j.sozluk(), once, "ilerleme değişmedi")
