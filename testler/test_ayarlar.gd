extends "res://testler/temel_test.gd"

const Ayarlar := preload("res://betikler/ayarlar.gd")

const TEST_DOSYASI := "user://test_ayarlar.json"


func test_varsayilanlar() -> void:
	var a := Ayarlar.new()
	esit(a.muzik, 0.6, "müzik")
	esit(a.efekt, 0.8, "efekt")
	yanlis(a.tam_ekran, "tam ekran")


func test_sozluge_ve_geri() -> void:
	var a := Ayarlar.new()
	a.muzik = 0.25
	a.efekt = 0.0
	a.tam_ekran = true
	var b := Ayarlar.new()
	b.sozlukten(JSON.parse_string(JSON.stringify(a.sozluk())))
	esit(b.muzik, 0.25, "müzik")
	esit(b.efekt, 0.0, "efekt")
	dogru(b.tam_ekran, "tam ekran")


func test_bozuk_degerler_varsayilanda_kalir() -> void:
	var a := Ayarlar.new()
	a.sozlukten({"muzik": "yüksek", "efekt": 3, "tam_ekran": "evet"})
	esit(a.muzik, 0.6, "sayı olmayan müzik")
	esit(a.efekt, 1.0, "1'den büyük ses 1'e iner")
	yanlis(a.tam_ekran, "doğru/yanlış olmayan tam ekran")
	a.sozlukten({"efekt": -0.5})
	esit(a.efekt, 0.0, "eksi ses 0'a çıkar")
	a.muzik = 0.1
	a.sozlukten("bozuk")
	esit(a.muzik, 0.6, "sözlük değilse varsayılanlar")


func test_dosyaya_kaydet_ve_yukle() -> void:
	var a := Ayarlar.new()
	a.efekt = 0.3
	dogru(a.kaydet(TEST_DOSYASI), "kaydedildi")
	var b := Ayarlar.new()
	b.yukle(TEST_DOSYASI)
	esit(b.efekt, 0.3, "yüklendi")
	DirAccess.remove_absolute(TEST_DOSYASI)
	b.yukle(TEST_DOSYASI)
	esit(b.efekt, 0.8, "dosya yoksa varsayılan")


func test_sade_zemin_ve_az_hareket_saklanir() -> void:
	var a := Ayarlar.new()
	yanlis(a.sade_zemin, "sade zemin kapalı başlar")
	yanlis(a.az_hareket, "az hareket kapalı başlar")
	a.sade_zemin = true
	a.az_hareket = true
	var b := Ayarlar.new()
	b.sozlukten(JSON.parse_string(JSON.stringify(a.sozluk())))
	dogru(b.sade_zemin, "sade zemin geri gelir")
	dogru(b.az_hareket, "az hareket geri gelir")
	b.sozlukten({"sade_zemin": "evet", "az_hareket": 1})
	yanlis(b.sade_zemin or b.az_hareket, "bool olmayan değerler varsayılanda kalır")
	b.sozlukten({"muzik": 0.6, "efekt": 0.8, "tam_ekran": false, "dil": "tr"})
	yanlis(b.sade_zemin or b.az_hareket, "eski ayar dosyası da okunur")
