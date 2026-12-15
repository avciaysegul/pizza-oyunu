extends "res://testler/temel_test.gd"
## Oynanış istatistikleri (ilerleme.istatistik, betikler/istatistik.gd).

const Ilerleme := preload("res://betikler/ilerleme.gd")
const Istatistik := preload("res://betikler/istatistik.gd")
const Bolumler := preload("res://betikler/bolumler.gd")


func _ornek() -> Ilerleme:
	var i := Ilerleme.new()
	i.say(1, "deneme", 2)
	i.say(1, "sure", 95.5)
	i.say(1, "geri", 7)
	i.say(1, "bitis")
	i.bolum_bitti(1, 30)
	i.say(3, "deneme")
	i.say(3, "sure", 400)
	i.say(3, "ipucu", 2)
	return i


func test_sayilir_ve_kaydedilir() -> void:
	var i := _ornek()
	esit(i.istatistigi(1)["deneme"], 2.0, "deneme")
	esit(i.istatistigi(2)["sure"], 0.0, "oynanmayan bölüm 0")
	var j := Ilerleme.new()
	j.sozlukten(JSON.parse_string(JSON.stringify(i.sozluk())))
	esit(j.istatistigi(1), i.istatistigi(1), "kayıttan geri gelir")
	esit(j.istatistigi(3)["ipucu"], 2.0, "ipucu")
	j.sozlukten({"surum": Ilerleme.SURUM, "yeni_surum": Ilerleme.YENI_SURUM, "en_iyi": {},
			"istatistik": {"1": {"deneme": "çok", "sure": -5, "geri": 3}, "x": {}}})
	esit(j.istatistigi(1), {"deneme": 0.0, "bitis": 0.0, "geri": 3.0, "ipucu": 0.0, "sure": 0.0},
			"bozuk değerler atlanır")


func test_toplam_en_zorlar_ve_csv() -> void:
	var i := _ornek()
	var t := Istatistik.toplam(i)
	esit(t["deneme"], 3.0, "toplam deneme")
	esit(t["biten"], 1, "biten bölüm")
	esit(Istatistik.en_zorlar(i), [3, 1], "en çok süre harcanan önce")
	var satirlar := Istatistik.csv(i).split("\n")
	esit(satirlar.size(), Bolumler.sayi() + 1, "başlık ve her bölüm bir satır")
	esit(satirlar[1], "1,%s,2,1,7,0,96,30,%d" % [Bolumler.LISTE[0]["ad"], Bolumler.LISTE[0]["en_kisa"]], "ilk satır")
	dogru(satirlar[2].ends_with(",,%d" % Bolumler.LISTE[1]["en_kisa"]), "bitmeyen bölümün en iyisi boş")
	var dil := TranslationServer.get_locale()
	TranslationServer.set_locale("tr")
	esit(Istatistik.sure_metni(40), "40 sn", "saniye")
	esit(Istatistik.sure_metni(4330), "1 sa 12 dk", "saat")
	TranslationServer.set_locale("en")
	esit(Istatistik.sure_metni(4330), "1 h 12 min", "İngilizce")
	TranslationServer.set_locale(dil)
