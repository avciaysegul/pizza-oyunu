extends "res://testler/temel_test.gd"
## Dükkân (betikler/dukkan.gd): satın alma ve yükseltmelerin sipariş kurallarına etkisi.

const Dukkan := preload("res://betikler/dukkan.gd")
const Siparisler := preload("res://betikler/siparisler.gd")
const Ilerleme := preload("res://betikler/ilerleme.gd")
const Bolumler := preload("res://betikler/bolumler.gd")


func _ilerleme(bahsis := 1000) -> Ilerleme:
	var i := Ilerleme.new()
	for no in range(1, 7):
		i.bolum_bitti(no, Bolumler.LISTE[no - 1]["en_kisa"])
	i.bahsis = bahsis
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	Siparisler.tahtayi_doldur(i, rng)
	return i


func test_urunler_duzgun() -> void:
	var kimlikler := {}
	for u in Dukkan.URUNLER:
		if u["tur"] == "odul":  # ödüller yıldızla açılır (test_oduller.gd)
			esit(u["fiyat"], 0, "%s bahşişle alınmaz" % u["id"])
			kimlikler[u["id"]] = true
			continue
		dogru(u["fiyat"] > 0, "%s fiyatı" % u["id"])
		if u["tur"] != "yukseltme":
			dogru(u["fiyat"] >= 150, "%s: süsler 150'den başlar" % u["id"])
		dogru(u["tur"] in Dukkan.SAYFALAR, "%s türü" % u["id"])
		kimlikler[u["id"]] = true
	esit(kimlikler.size(), Dukkan.URUNLER.size(), "kimlikler tekrarlanmaz")
	for sayfa in Dukkan.SAYFALAR:
		var sayi := Dukkan.URUNLER.filter(func(u): return u["tur"] == sayfa).size()
		dogru(sayi >= 4 and sayi <= 8, "%s sayfası tahtaya sığar (%d)" % [sayfa, sayi])


func test_depoda_alinan_susler() -> void:
	var i := _ilerleme()
	esit(Dukkan.alinan_susler(i), [], "depo boş")
	Dukkan.satin_al(i, "vespa")
	Dukkan.satin_al(i, "usta")
	Dukkan.satin_al(i, "fular")
	Dukkan.satin_al(i, "yumak")
	esit(Dukkan.alinan_susler(i).map(func(u): return u["id"]), ["vespa", "fular", "yumak"], "yalnızca süsler")
	dogru(Dukkan.yerinde_mi(i, "vespa"), "alınca dükkânın önünde")
	Dukkan.sus_degistir(i, "vespa")
	yanlis(Dukkan.yerinde_mi(i, "vespa"), "depodan kaldırıldı")


func test_satin_alma() -> void:
	var i := _ilerleme(170)
	yanlis(Dukkan.satin_al(i, "dorduncu"), "bahşiş yetmiyor")
	esit(i.bahsis, 170, "para gitmedi")
	dogru(Dukkan.satin_al(i, "saksi"), "saksı alındı")
	esit(i.bahsis, 10, "fiyatı düştü")
	dogru(i.alindi_mi("saksi"), "alındı")
	i.bahsis = 500
	yanlis(Dukkan.satin_al(i, "saksi"), "ikinci kez alınmaz")
	yanlis(Dukkan.satin_al(i, "yok_boyle"), "bilinmeyen ürün")
	var j := Ilerleme.new()
	j.sozlukten(JSON.parse_string(JSON.stringify(i.sozluk())))
	esit(j.alinanlar, ["saksi"], "kaydedilir")


func test_tabure_sabri_arttirir() -> void:
	var i := _ilerleme()
	var once: Array = i.siparisler.map(func(s): return s["sabir"])
	Dukkan.satin_al(i, "tabure")
	for k in i.siparisler.size():
		esit(i.siparisler[k]["sabir"], once[k] + Dukkan.TABURE_SABRI, "bekleyenlere de işler")


func test_usta_hamle_sinirini_arttirir() -> void:
	var i := _ilerleme()
	var once := Siparisler.sinir(i.siparisler[0])
	Dukkan.satin_al(i, "usta")
	esit(Siparisler.sinir(i.siparisler[0]), once + Dukkan.USTA_HAMLESI, "sınır arttı")


func test_dorduncu_tabure() -> void:
	var i := _ilerleme()
	esit(i.siparisler.size(), 3, "üç tabure")
	Dukkan.satin_al(i, "dorduncu")
	Siparisler.tahtayi_doldur(i, RandomNumberGenerator.new())
	esit(i.siparisler.size(), 4, "kapıdan dördüncü müşteri girdi")
	var yerler := {}
	for s in i.siparisler:
		yerler[s["yer"]] = true
	esit(yerler.size(), 4, "dört ayrı yer")


func test_sus_kaldirilir_ve_yerine_konur() -> void:
	var i := _ilerleme()
	yanlis(Dukkan.yerinde_mi(i, "saksi"), "alınmadan yok")
	yanlis(Dukkan.sus_degistir(i, "saksi"), "alınmamış süs kaldırılamaz")
	esit(i.depodakiler, [], "depo boş")
	Dukkan.satin_al(i, "saksi")
	dogru(Dukkan.yerinde_mi(i, "saksi"), "alınınca hemen yerine konur")
	yanlis(Dukkan.sus_degistir(i, "saksi"), "kaldırıldı")
	yanlis(Dukkan.yerinde_mi(i, "saksi"), "depoda")
	dogru(i.alindi_mi("saksi"), "hâlâ oyuncunun")
	var j := Ilerleme.new()
	j.sozlukten(JSON.parse_string(JSON.stringify(i.sozluk())))
	yanlis(Dukkan.yerinde_mi(j, "saksi"), "depoda olduğu kaydedilir")
	dogru(Dukkan.sus_degistir(i, "saksi"), "yine yerine kondu")
	dogru(Dukkan.yerinde_mi(i, "saksi"), "yerinde")
	Dukkan.satin_al(i, "usta")
	yanlis(Dukkan.sus_degistir(i, "usta"), "yükseltme kaldırılmaz")
	yanlis("usta" in i.depodakiler, "yükseltme depoya girmez")


func test_kavanoz_ve_cay() -> void:
	var i := _ilerleme()
	var s: Dictionary = i.siparisler[0]
	var once := Siparisler.bahsis(s, i)
	Dukkan.satin_al(i, "kavanoz")
	esit(Siparisler.bahsis(s, i), once + Dukkan.KAVANOZ_BAHSISI, "kavanoz bahşişi")
	esit(Siparisler.dakika(40, i), 20, "çaysız: hamle başına yarım dakika")
	Dukkan.satin_al(i, "cay")
	esit(Siparisler.dakika(40, i), 16, "çayla zaman yavaş geçer")


func test_defter_ve_kurek() -> void:
	var i := _ilerleme()
	Dukkan.satin_al(i, "defter")
	Siparisler.yeni_gun(i, RandomNumberGenerator.new())
	esit(Siparisler.bekleyen(i), Siparisler.GUNLUK_MUSTERI + 1, "defter: günde bir müşteri fazla")
	var aceleci := {"aceleci": true}
	var normal := {"aceleci": false}
	var once := Siparisler.bahsis(aceleci, i)
	Dukkan.satin_al(i, "kurek")
	esit(Siparisler.bahsis(aceleci, i), once + Dukkan.KUREK_BAHSISI, "kürek acelecinin bahşişine ekler")
	esit(Siparisler.bahsis(normal, i), Siparisler.NORMAL_BAHSIS, "normal müşteriye eklemez")


func test_tabela() -> void:
	var i := _ilerleme()
	var kuyruk: int = i.gun["kuyruk"]
	Dukkan.satin_al(i, "tabela")
	esit(i.gun["kuyruk"], kuyruk + 1, "bugün bir müşteri fazla")
	dogru(Siparisler.aceleci_olasiligi(1, true) > Siparisler.aceleci_olasiligi(1), "aceleci artar")
	Siparisler.yeni_gun(i, RandomNumberGenerator.new())
	esit(Siparisler.bekleyen(i), Siparisler.GUNLUK_MUSTERI + 1, "her gün bir müşteri fazla")
