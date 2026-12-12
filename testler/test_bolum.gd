extends "res://testler/temel_test.gd"

const Bolum := preload("res://betikler/bolum.gd")

const SAG := Vector2i.RIGHT
const SOL := Vector2i.LEFT
const YUKARI := Vector2i.UP
const ASAGI := Vector2i.DOWN


## Kenarları duvarlı, içi boş bir mutfak. Aşçı ve hamur yok; her test kendisi yerleştirir.
func _mutfak(genislik: int, yukseklik: int) -> Bolum:
	var b := Bolum.new(genislik, yukseklik)
	for x in genislik:
		b.duvar_ekle(Vector2i(x, 0))
		b.duvar_ekle(Vector2i(x, yukseklik - 1))
	for y in yukseklik:
		b.duvar_ekle(Vector2i(0, y))
		b.duvar_ekle(Vector2i(genislik - 1, y))
	return b


## Bir satır: aşçı (1,1)'de, sağında malzeme, iki sağında hamur. Tarif: sos.
func _sira(malzeme: String) -> Bolum:
	var b := _mutfak(7, 3)
	b.asci = Vector2i(1, 1)
	b.malzeme_ekle(Vector2i(2, 1), malzeme)
	b.hamur = Vector2i(4, 1)
	b.tarif = ["sos"]
	return b


# --- Yürüme ---

func test_yurur_ve_hamle_sayilir() -> void:
	var b := _mutfak(5, 5)
	b.asci = Vector2i(1, 1)
	esit(b.hamle_yap(SAG), Bolum.Sonuc.YURUDU, "sonuç")
	esit(b.asci, Vector2i(2, 1), "konum")
	esit(b.hamle, 1, "hamle sayısı")


func test_duvara_yurumek_sayilmaz() -> void:
	var b := _mutfak(5, 5)
	b.asci = Vector2i(1, 1)
	esit(b.hamle_yap(SOL), Bolum.Sonuc.GECERSIZ, "sonuç")
	esit(b.asci, Vector2i(1, 1), "konum")
	esit(b.hamle, 0, "hamle sayısı")


func test_asci_firina_yuruyemez() -> void:
	var b := _mutfak(5, 5)
	b.asci = Vector2i(1, 1)
	b.firin_ekle(Vector2i(2, 1))
	esit(b.hamle_yap(SAG), Bolum.Sonuc.GECERSIZ, "sonuç")
	esit(b.asci, Vector2i(1, 1), "konum")


# --- Malzeme itme ---

func test_malzemeyi_iter() -> void:
	var b := _mutfak(6, 3)
	b.asci = Vector2i(1, 1)
	b.malzeme_ekle(Vector2i(2, 1), "sos")
	esit(b.hamle_yap(SAG), Bolum.Sonuc.MALZEME_ITTI, "sonuç")
	esit(b.asci, Vector2i(2, 1), "aşçı malzemenin yerine geçer")
	esit(b.malzemeler, {Vector2i(3, 1): "sos"}, "malzeme bir kare ilerler")
	esit(b.hamle, 1, "hamle sayısı")


func test_malzeme_duvara_itilemez() -> void:
	var b := _mutfak(4, 3)
	b.asci = Vector2i(1, 1)
	b.malzeme_ekle(Vector2i(2, 1), "sos")
	esit(b.hamle_yap(SAG), Bolum.Sonuc.GECERSIZ, "sonuç")
	esit(b.asci, Vector2i(1, 1), "aşçı yerinde")
	esit(b.malzemeler, {Vector2i(2, 1): "sos"}, "malzeme yerinde")
	esit(b.hamle, 0, "sayılmaz")


func test_malzeme_malzemeye_itilemez() -> void:
	var b := _mutfak(6, 3)
	b.asci = Vector2i(1, 1)
	b.malzeme_ekle(Vector2i(2, 1), "sos")
	b.malzeme_ekle(Vector2i(3, 1), "peynir")
	esit(b.hamle_yap(SAG), Bolum.Sonuc.GECERSIZ, "iki malzeme birden itilemez")
	esit(b.asci, Vector2i(1, 1), "aşçı yerinde")


func test_malzeme_firina_itilemez() -> void:
	var b := _mutfak(6, 3)
	b.asci = Vector2i(1, 1)
	b.malzeme_ekle(Vector2i(2, 1), "sos")
	b.firin_ekle(Vector2i(3, 1))
	esit(b.hamle_yap(SAG), Bolum.Sonuc.GECERSIZ, "sonuç")


func test_malzeme_cekilemez() -> void:
	var b := _mutfak(6, 3)
	b.asci = Vector2i(2, 1)
	b.malzeme_ekle(Vector2i(3, 1), "sos")
	b.hamle_yap(SOL)
	esit(b.malzemeler, {Vector2i(3, 1): "sos"}, "uzaklaşınca malzeme gelmez")


# --- Hamur ve tarif ---

func test_tarifteki_malzeme_hamura_eklenir() -> void:
	var b := _sira("sos")
	b.hamle_yap(SAG)
	esit(b.hamle_yap(SAG), Bolum.Sonuc.HAMURA_EKLEDI, "sonuç")
	esit(b.hamurdakiler, ["sos"], "hamurdakiler")
	dogru(b.malzemeler.is_empty(), "malzeme yerden kalkar")
	esit(b.asci, Vector2i(3, 1), "aşçı malzemenin yerine geçer")
	yanlis(b.bozuk, "bozuk değil")
	dogru(b.tarif_tamam_mi(), "tarif tamam")


func test_tarifte_olmayan_malzeme_pizzayi_bozar() -> void:
	var b := _sira("mantar")
	b.hamle_yap(SAG)
	esit(b.hamle_yap(SAG), Bolum.Sonuc.PIZZA_BOZULDU, "sonuç")
	dogru(b.bozuk, "bozuk")
	yanlis(b.tarif_tamam_mi(), "tarif tamam sayılmaz")


func test_ayni_malzemenin_ikincisi_pizzayi_bozar() -> void:
	var b := _sira("sos")
	b.hamurdakiler = ["sos"]  # hamurda zaten bir sos var
	b.hamle_yap(SAG)
	esit(b.hamle_yap(SAG), Bolum.Sonuc.PIZZA_BOZULDU, "ikinci sos")
	dogru(b.bozuk, "bozuk")
	esit(b.hamurdakiler, ["sos", "sos"], "hamurdakiler")


func test_hamuru_iter() -> void:
	var b := _mutfak(6, 3)
	b.asci = Vector2i(1, 1)
	b.hamur = Vector2i(2, 1)
	esit(b.hamle_yap(SAG), Bolum.Sonuc.HAMUR_ITTI, "sonuç")
	esit(b.hamur, Vector2i(3, 1), "hamur")
	esit(b.asci, Vector2i(2, 1), "aşçı")


func test_hamur_malzemeye_itilemez() -> void:
	var b := _mutfak(6, 3)
	b.asci = Vector2i(1, 1)
	b.hamur = Vector2i(2, 1)
	b.malzeme_ekle(Vector2i(3, 1), "sos")
	b.tarif = ["sos"]
	esit(b.hamle_yap(SAG), Bolum.Sonuc.GECERSIZ, "sonuç")
	esit(b.hamur, Vector2i(2, 1), "hamur yerinde")
	dogru(b.hamurdakiler.is_empty(), "malzeme hamura girmez")


func test_hamur_duvara_itilemez() -> void:
	var b := _mutfak(4, 3)
	b.asci = Vector2i(1, 1)
	b.hamur = Vector2i(2, 1)
	esit(b.hamle_yap(SAG), Bolum.Sonuc.GECERSIZ, "sonuç")


# --- Fırın ---

## Aşçı (1,1), hamur (2,1), fırın (3,1).
func _firin_onu(tarif: Array, hamurdakiler: Array) -> Bolum:
	var b := _mutfak(5, 3)
	b.asci = Vector2i(1, 1)
	b.hamur = Vector2i(2, 1)
	b.firin_ekle(Vector2i(3, 1))
	b.tarif = tarif
	b.hamurdakiler = hamurdakiler
	return b


func test_tamam_pizza_firina_girer() -> void:
	var b := _firin_onu(["sos", "peynir"], ["peynir", "sos"])
	esit(b.hamle_yap(SAG), Bolum.Sonuc.PISTI, "sonuç")
	dogru(b.bitti, "bölüm bitti")
	esit(b.hamle, 1, "son hamle de sayılır")


func test_eksik_pizza_firina_girmez() -> void:
	var b := _firin_onu(["sos", "peynir"], ["sos"])
	esit(b.hamle_yap(SAG), Bolum.Sonuc.GECERSIZ, "sonuç")
	yanlis(b.bitti, "bitmedi")
	esit(b.hamur, Vector2i(2, 1), "hamur yerinde")


func test_bozuk_pizza_firina_girmez() -> void:
	var b := _firin_onu(["sos"], ["sos", "mantar"])
	b.bozuk = true
	esit(b.hamle_yap(SAG), Bolum.Sonuc.GECERSIZ, "sonuç")
	yanlis(b.bitti, "bitmedi")


func test_bitince_hamle_yapilamaz() -> void:
	var b := _firin_onu(["sos"], ["sos"])
	b.hamle_yap(SAG)
	esit(b.hamle_yap(YUKARI), Bolum.Sonuc.GECERSIZ, "bitmiş bölümde")
	esit(b.hamle, 1, "sayı artmaz")


# --- Geri alma ve baştan başlama ---

func test_geri_al_hamleyi_ve_sayiyi_geri_getirir() -> void:
	var b := _sira("sos")
	b.hamle_yap(SAG)
	b.hamle_yap(SAG)
	dogru(b.geri_al(), "geri alındı")
	esit(b.hamle, 1, "sayı düşer")
	esit(b.asci, Vector2i(2, 1), "aşçı")
	esit(b.malzemeler, {Vector2i(3, 1): "sos"}, "malzeme hamurdan çıkar")
	dogru(b.hamurdakiler.is_empty(), "hamur boş")
	dogru(b.geri_al(), "ikinci geri alma")
	esit(b.asci, Vector2i(1, 1), "başa döndü")
	esit(b.hamle, 0, "sıfır")


func test_basta_geri_alinacak_sey_yok() -> void:
	var b := _sira("sos")
	yanlis(b.geri_al(), "başta")
	b.hamle_yap(SOL)  # duvar: sayılmaz, geri alınacak bir şey de oluşmaz
	yanlis(b.geri_al(), "geçersiz hamleden sonra")


func test_bozulan_pizza_geri_alinir() -> void:
	var b := _sira("mantar")
	b.hamle_yap(SAG)
	b.hamle_yap(SAG)
	b.geri_al()
	yanlis(b.bozuk, "bozukluk geri alınır")
	dogru(b.hamurdakiler.is_empty(), "mantar hamurdan çıkar")


func test_bitmis_bolum_geri_alinir() -> void:
	var b := _firin_onu(["sos"], ["sos"])
	b.hamle_yap(SAG)
	dogru(b.geri_al(), "geri alındı")
	yanlis(b.bitti, "yeniden oynanabilir")
	esit(b.hamur, Vector2i(2, 1), "hamur fırından çıkar")


func test_yeniden_basla() -> void:
	var b := _sira("sos")
	b.hamle_yap(SAG)
	b.hamle_yap(SAG)
	dogru(b.yeniden_basla(), "baştan başladı")
	esit(b.asci, Vector2i(1, 1), "aşçı")
	esit(b.malzemeler, {Vector2i(2, 1): "sos"}, "malzeme")
	dogru(b.hamurdakiler.is_empty(), "hamur boş")
	esit(b.hamle, 0, "sayı sıfırlanır")


func test_yeniden_baslamak_geri_alinir() -> void:
	var b := _sira("sos")
	b.hamle_yap(SAG)
	b.hamle_yap(SAG)
	b.yeniden_basla()
	dogru(b.geri_al(), "geri alındı")
	esit(b.asci, Vector2i(3, 1), "aşçı baştan başlamadan önceki yerinde")
	esit(b.hamurdakiler, ["sos"], "hamur")
	esit(b.hamle, 2, "sayı geri gelir")
	dogru(b.geri_al(), "ondan önceki hamle de geri alınır")
	esit(b.hamle, 1, "sayı")


func test_bastayken_yeniden_baslamak_bir_sey_yapmaz() -> void:
	var b := _sira("sos")
	yanlis(b.yeniden_basla(), "zaten başta")
	yanlis(b.geri_al(), "geri alınacak bir şey oluşmaz")


# --- Bütün bir bölüm ---

## Belgedeki 1. bölüm, en kısa çözümüyle (→→↑→↓↓):
##   #######
##   #.....#
##   #@s.D.#
##   #.....#
##   #...F.#
##   #######
func test_bolum_1_cozulur() -> void:
	var b := _mutfak(7, 6)
	b.asci = Vector2i(1, 2)
	b.malzeme_ekle(Vector2i(2, 2), "sos")
	b.hamur = Vector2i(4, 2)
	b.firin_ekle(Vector2i(4, 4))
	b.tarif = ["sos"]
	var beklenen := [Bolum.Sonuc.MALZEME_ITTI, Bolum.Sonuc.HAMURA_EKLEDI, Bolum.Sonuc.YURUDU, Bolum.Sonuc.YURUDU, Bolum.Sonuc.HAMUR_ITTI, Bolum.Sonuc.PISTI]
	var yonler := [SAG, SAG, YUKARI, SAG, ASAGI, ASAGI]
	for i in yonler.size():
		esit(b.hamle_yap(yonler[i]), beklenen[i], "%d. hamle" % (i + 1))
	dogru(b.bitti, "bölüm bitti")
	esit(b.hamle, 6, "hamle sayısı")
