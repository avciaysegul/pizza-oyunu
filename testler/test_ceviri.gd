extends "res://testler/temel_test.gd"
## İngilizce çeviri (betikler/ceviri.gd): ekranda görünen her Türkçe metnin karşılığı var mı?

const Ceviri := preload("res://betikler/ceviri.gd")
const Bolumler := preload("res://betikler/bolumler.gd")
const Ayarlar := preload("res://betikler/ayarlar.gd")

const BETIKLER := "res://betikler/"


## Betiklerde tr("...") içinde geçen her metnin İngilizcesi yazılmış olmalı.
func test_tr_ile_gecen_metinlerin_ingilizcesi_var() -> void:
	var desen := RegEx.create_from_string('tr\\("((?:[^"\\\\]|\\\\.)*)"\\)')
	var sayi := 0
	for ad in DirAccess.get_files_at(BETIKLER):
		if not ad.ends_with(".gd"):
			continue
		var metin := FileAccess.get_file_as_string(BETIKLER + ad)
		for eslesme in desen.search_all(metin):
			sayi += 1
			var tr_metni := eslesme.get_string(1)
			dogru(Ceviri.INGILIZCE.has(tr_metni), "%s: \"%s\" için İngilizce yok" % [ad, tr_metni])
	dogru(sayi > 40, "betiklerde tr() bulundu (%d)" % sayi)


## Kodda listelerde duran metinler (mutfaklar, notlar, malzemeler, selamlar) da çevrilmeli.
func test_listelerdeki_metinlerin_ingilizcesi_var() -> void:
	var metinler: Array = Bolumler.MUTFAKLAR + Bolumler.MUTFAK_NOTLARI + Bolumler.MALZEME_ADLARI.values()
	metinler.append_array(load("res://betikler/menu.gd").SELAMLAR)
	metinler.append_array(load("res://betikler/duzenleyici.gd").ARAC_ADLARI.values())
	for tanitim in Bolumler.MUTFAK_TANITIMLARI.values():
		metinler.append(tanitim["metin"])
		for cift in tanitim["resimler"]:
			metinler.append(cift[1])
	for musteri in load("res://betikler/siparisler.gd").MUSTERILER:
		metinler.append_array([musteri["soz"], musteri["ad"]])
	metinler.append(load("res://betikler/menu.gd").DUKKAN_ADI)
	metinler.append_array(load("res://betikler/dukkan.gd").SAYFA_ADLARI.values())
	for urun in load("res://betikler/dukkan.gd").URUNLER:
		metinler.append_array([urun["ad"], urun["aciklama"]])
	for metin in metinler:
		dogru(Ceviri.INGILIZCE.has(metin), "\"%s\" için İngilizce yok" % metin)


## Yer tutucular (%d, %s) iki dilde aynı sayıda olmalı; yoksa oyun biçimlendirirken hata verir.
func test_yer_tutucular_esit() -> void:
	for metin in Ceviri.INGILIZCE:
		esit(Ceviri.INGILIZCE[metin].count("%"), metin.count("%"), "\"%s\"" % metin)


func test_ceviri_yuklenince_ingilizce_gorunur() -> void:
	Ceviri.yukle()
	var onceki := TranslationServer.get_locale()
	TranslationServer.set_locale("en")
	esit(TranslationServer.translate("Oyuna başla"), "Play", "İngilizce")
	esit(Bolumler.malzeme_adi("misir"), "Corn", "malzeme adı")
	TranslationServer.set_locale("tr")
	esit(TranslationServer.translate("Oyuna başla"), "Oyuna başla", "Türkçe")
	TranslationServer.set_locale(onceki)


func test_ayarlarda_dil_saklanir() -> void:
	var a := Ayarlar.new()
	a.dil = "en"
	var b := Ayarlar.new()
	b.sozlukten(JSON.parse_string(JSON.stringify(a.sozluk())))
	esit(b.dil, "en", "dil")
	b.sozlukten({"dil": "fr"})
	esit(b.dil, Ceviri.varsayilan_dil(), "bilinmeyen dil varsayılana döner")
