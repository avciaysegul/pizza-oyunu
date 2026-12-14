extends "res://testler/temel_test.gd"
## Sipariş tahtası (betikler/siparisler.gd) ve siparişlerin kaydı (betikler/ilerleme.gd).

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


func test_yalnizca_acik_bolum_kadar_musteri_gelir() -> void:
	var i := _ilerleme(0)
	dogru(Siparisler.tahtayi_doldur(i, _rng()), "tahta değişti")
	esit(i.siparisler.size(), 1, "yalnızca 1. bölüm açık: tek müşteri")
	esit(i.siparisler[0]["bolum"], 1, "1. bölümün siparişi")
	yanlis(i.siparisler[0]["aceleci"], "bitirilmemiş bölümde aceleci müşteri yok")
	i = _ilerleme(5)
	Siparisler.tahtayi_doldur(i, _rng())
	esit(i.siparisler.size(), Siparisler.MASA, "yeterince açık bölüm varsa tezgâh dolu")


func test_ayni_bolum_musteri_ve_yer_tekrarlanmaz() -> void:
	for tohum in 20:
		var i := _ilerleme(4)
		Siparisler.tahtayi_doldur(i, _rng(tohum))
		var bolumler := {}
		var musteriler := {}
		var yerler := {}
		for s in i.siparisler:
			bolumler[s["bolum"]] = true
			musteriler[s["musteri"]] = true
			yerler[s["yer"]] = true
			dogru(i.acik_mi(s["bolum"]), "açık bölüm")
		esit(bolumler.size(), Siparisler.MASA, "farklı bölümler (tohum %d)" % tohum)
		esit(musteriler.size(), Siparisler.MASA, "farklı müşteriler (tohum %d)" % tohum)
		esit(yerler.size(), Siparisler.MASA, "farklı yerler (tohum %d)" % tohum)
	yanlis(Siparisler.tahtayi_doldur(_doldurulmus(), _rng(99)), "dolu tahtaya dokunulmaz")


func _doldurulmus() -> Ilerleme:
	var i := _ilerleme(6)
	Siparisler.tahtayi_doldur(i, _rng())
	return i


func test_hamle_siniri() -> void:
	var en_kisa: int = Bolumler.LISTE[1]["en_kisa"]  # 2. bölüm: 32
	esit(Siparisler.sinir({"bolum": 2, "aceleci": false}), Bolumler.iki_yildiz_siniri(2), "normal: 2 yıldız")
	esit(Siparisler.sinir({"bolum": 2, "aceleci": true}), en_kisa + 4, "aceleci: en kısa + onda bir")
	for no in range(1, Bolumler.sayi() + 1):
		dogru(Siparisler.sinir({"bolum": no, "aceleci": true}) >= Bolumler.LISTE[no - 1]["en_kisa"],
				"%d. bölümün aceleci siparişi yapılabilir" % no)


func test_teslim() -> void:
	var i := _doldurulmus()
	var siparis: Dictionary = i.siparisler[1]
	var sinir := Siparisler.sinir(siparis)
	esit(Siparisler.teslim_et(i, 1, sinir + 1), 0, "sınır aşıldı: bahşiş yok")
	esit(i.siparisler.size(), Siparisler.MASA, "sipariş tahtada kaldı")
	esit(Siparisler.teslim_et(i, 1, sinir), Siparisler.bahsis(siparis), "tam sınırda teslim")
	esit(i.bahsis, Siparisler.bahsis(siparis), "bahşiş eklendi")
	esit(i.teslim_sayisi, 1, "teslim sayıldı")
	esit(i.siparisler.size(), Siparisler.MASA - 1, "sipariş kalktı")
	Siparisler.tahtayi_doldur(i, _rng(3))
	esit(i.siparisler.back()["yer"], siparis["yer"], "yeni müşteri boşalan yere gelir")
	esit(Siparisler.teslim_et(i, 9, 1), 0, "olmayan sipariş")


func test_kapanan_bolumun_siparisi_atilir() -> void:
	var i := _ilerleme(0)
	i.siparisler = [{"musteri": 0, "bolum": 7, "aceleci": false, "yer": 0},
			{"musteri": 9, "bolum": 1, "aceleci": false, "yer": 1}]
	Siparisler.tahtayi_doldur(i, _rng())
	esit(i.siparisler.size(), 1, "geçersizler atıldı, bir yenisi geldi")
	esit(i.siparisler[0]["bolum"], 1, "açık bölüm")


func test_kayit_ve_bozuk_veri() -> void:
	var i := _doldurulmus()
	i.bahsis = 35
	i.teslim_sayisi = 2
	var j := Ilerleme.new()
	j.sozlukten(JSON.parse_string(JSON.stringify(i.sozluk())))
	esit(j.siparisler, i.siparisler, "siparişler")
	esit(j.bahsis, 35, "bahşiş")
	esit(j.teslim_sayisi, 2, "teslim sayısı")
	var veri: Dictionary = i.sozluk()
	veri["bahsis"] = "çok"
	veri["siparisler"] = [{"musteri": 1}, "bozuk", {"musteri": 0, "bolum": 2, "aceleci": true, "yer": 1}]
	j.sozlukten(JSON.parse_string(JSON.stringify(veri)))
	esit(j.bahsis, 0, "bozuk bahşiş sıfır")
	esit(j.siparisler.size(), 1, "yalnızca düzgün sipariş okunur")
	j.sozlukten({"surum": Ilerleme.SURUM, "en_iyi": {}})
	esit(j.siparisler.size(), 0, "siparişsiz eski kayıt")
