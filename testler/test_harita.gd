extends "res://testler/temel_test.gd"

const Harita := preload("res://betikler/harita.gd")
const Bolum := preload("res://betikler/bolum.gd")

const ORNEK := """
#####
#@sD#
#p.F#
#####
"""


func test_haritayi_okur() -> void:
	var b := Harita.oku(ORNEK, ["sos", "peynir"])
	esit(b.izgara.genislik, 5, "genişlik")
	esit(b.izgara.yukseklik, 4, "yükseklik")
	esit(b.asci, Vector2i(1, 1), "aşçı")
	esit(b.hamur, Vector2i(3, 1), "hamur")
	dogru(b.firin_mi(Vector2i(3, 2)), "fırın")
	esit(b.malzemeler, {Vector2i(2, 1): "sos", Vector2i(1, 2): "peynir"}, "malzemeler")
	dogru(b.izgara.duvar_mi(Vector2i(0, 0)), "köşe duvar")
	yanlis(b.izgara.duvar_mi(Vector2i(2, 2)), "boş zemin")
	esit(b.tarif, ["sos", "peynir"], "tarif")
	esit(b.hamle, 0, "hamle")


func test_butun_malzeme_harfleri() -> void:
	var b := Harita.oku("@spmuDF", [])
	esit(b.malzemeler, {
		Vector2i(1, 0): "sos",
		Vector2i(2, 0): "peynir",
		Vector2i(3, 0): "mantar",
		Vector2i(4, 0): "sucuk",
	}, "malzemeler")


func test_islenmemis_malzemeler_ve_istasyonlar() -> void:
	var b := Harita.oku("@PMURBCDF", [])
	esit(b.malzemeler, {
		Vector2i(1, 0): "blok_peynir",
		Vector2i(2, 0): "butun_mantar",
		Vector2i(3, 0): "butun_sucuk",
	}, "işlenmemiş malzemeler")
	esit(b.istasyon(Vector2i(4, 0)), Bolum.RENDE, "rende")
	esit(b.istasyon(Vector2i(5, 0)), Bolum.BICAK, "bıçak")
	esit(b.istasyon(Vector2i(6, 0)), Bolum.COP, "çöp kutusu")
	esit(b.istasyon(Vector2i(1, 0)), "", "istasyon olmayan kare")
	esit(Harita.denetle("@PMURBCDF"), "", "yeni harfler geçerli")


func test_kisa_satirin_sagi_duvardir() -> void:
	var b := Harita.oku("#####\n#@DF\n###", [])
	esit(b.izgara.genislik, 5, "en uzun satır")
	dogru(b.izgara.duvar_mi(Vector2i(4, 1)), "2. satırın sonu")
	dogru(b.izgara.duvar_mi(Vector2i(3, 2)), "3. satırın sonu")


func test_windows_satir_sonlari_ve_bosluklar() -> void:
	var b := Harita.oku("\r\n\r\n###  \r\n#@D\r\n#F#\r\n\r\n", [])
	esit(b.izgara.yukseklik, 3, "baştaki ve sondaki boş satırlar atılır")
	esit(b.izgara.genislik, 3, "satır sonundaki boşluklar sayılmaz")
	esit(b.asci, Vector2i(1, 1), "aşçı")


func test_tarif_kopyalanir() -> void:
	var tarif := ["sos"]
	var b := Harita.oku(ORNEK, tarif)
	tarif.append("mantar")
	esit(b.tarif, ["sos"], "dışarıdaki dizi değişince bölümün tarifi değişmez")


func test_gecerli_harita() -> void:
	esit(Harita.denetle(ORNEK), "", "örnek")


func test_hatali_haritalar() -> void:
	dogru(Harita.denetle("") != "", "boş")
	dogru(Harita.denetle("\n\n") != "", "yalnızca boş satır")
	dogru(Harita.denetle("#@DF?#") != "", "bilinmeyen karakter")
	dogru(Harita.denetle("#DF#") != "", "aşçı yok")
	dogru(Harita.denetle("#@@DF#") != "", "iki aşçı")
	dogru(Harita.denetle("#@F#") != "", "hamur yok")
	dogru(Harita.denetle("#@DDF#") != "", "iki hamur")
	dogru(Harita.denetle("#@D#") != "", "fırın yok")
	dogru(Harita.denetle("#@DFF#") == "", "iki fırın olabilir")
