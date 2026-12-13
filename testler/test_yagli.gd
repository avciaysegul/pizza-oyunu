extends "res://testler/temel_test.gd"
## Yağlı zemin (~). Bölümler haritadan kurulur.

const Harita := preload("res://betikler/harita.gd")
const Bolum := preload("res://betikler/bolum.gd")

const SAG := Vector2i.RIGHT
const SOL := Vector2i.LEFT


## Tek satırlık mutfak; fırın (ve satırda yoksa hamur) bir alt satırda, yolu kapatmasınlar diye.
func _bolum(satir: String, tarif := []) -> Bolum:
	var genislik := satir.length() + 2
	var ikinci := ("#." if "D" in satir else "#D") + ".".repeat(genislik - 4) + "F#"
	var metin := "#".repeat(genislik) + "\n#" + satir + "#\n" + ikinci + "\n" + "#".repeat(genislik)
	return Harita.oku(metin, tarif)


func test_yagli_zemine_itilen_malzeme_duvara_kadar_kayar() -> void:
	var b := _bolum("@s~...")
	esit(b.hamle_yap(SAG), Bolum.Sonuc.KAYDI, "sonuç")
	esit(b.malzemeler, {Vector2i(6, 1): "sos"}, "duvarın önünde durur")
	esit(b.asci, Vector2i(2, 1), "aşçı tek kare ilerler")
	esit(b.hamle, 1, "tek hamle")


func test_yagli_zemin_bitse_de_kayar() -> void:
	var b := _bolum("@s~..s")
	b.hamle_yap(SAG)
	esit(b.malzemeler, {Vector2i(5, 1): "sos", Vector2i(6, 1): "sos"}, "öteki malzemenin önünde durur")


func test_hemen_carparsa_yagli_karede_kalir() -> void:
	var b := _bolum("@s~#")
	esit(b.hamle_yap(SAG), Bolum.Sonuc.KAYDI, "sonuç")
	esit(b.malzemeler, {Vector2i(3, 1): "sos"}, "yağlı karede durur")


func test_yagli_karedeki_malzeme_normal_kareye_itilince_kaymaz() -> void:
	var b := _bolum(".@~..")
	b.malzeme_ekle(Vector2i(3, 1), "sos")  # sos yağlı karede duruyor
	esit(b.hamle_yap(SAG), Bolum.Sonuc.MALZEME_ITTI, "yağlıdan normale: tek kare")
	esit(b.malzemeler, {Vector2i(4, 1): "sos"}, "bir kare ilerler")


func test_kayan_malzeme_hamura_eklenir() -> void:
	var b := _bolum("@s~..D", ["sos"])
	esit(b.hamle_yap(SAG), Bolum.Sonuc.HAMURA_EKLEDI, "sonuç")
	esit(b.hamurdakiler, ["sos"], "hamurda")
	dogru(b.malzemeler.is_empty(), "yerde kalmaz")


func test_kayan_yanlis_malzeme_pizzayi_bozar() -> void:
	var b := _bolum("@m~..D", ["sos"])
	esit(b.hamle_yap(SAG), Bolum.Sonuc.PIZZA_BOZULDU, "sonuç")
	dogru(b.bozuk, "bozuk")


func test_kayan_malzeme_cope_duser() -> void:
	var b := _bolum("@s~..C")
	esit(b.hamle_yap(SAG), Bolum.Sonuc.COPE_ATILDI, "sonuç")
	dogru(b.malzemeler.is_empty(), "yok olur")


func test_kayan_malzeme_istasyonda_islenip_durur() -> void:
	var b := _bolum("@P~..R.")
	esit(b.hamle_yap(SAG), Bolum.Sonuc.ISLENDI, "sonuç")
	esit(b.malzemeler, {Vector2i(6, 1): "peynir"}, "rendenin üstünde")


func test_kayan_malzeme_uygun_olmayan_istasyonun_onunde_durur() -> void:
	var b := _bolum("@m~..R.")
	esit(b.hamle_yap(SAG), Bolum.Sonuc.KAYDI, "sonuç")
	esit(b.malzemeler, {Vector2i(5, 1): "mantar"}, "rendenin önünde")


func test_kayan_malzeme_firinin_onunde_durur() -> void:
	var b := _bolum("@s~..")
	b.firin_ekle(Vector2i(6, 1))
	b.hamle_yap(SAG)
	esit(b.malzemeler, {Vector2i(5, 1): "sos"}, "fırının önünde")


func test_asci_ve_hamur_kaymaz() -> void:
	var b := _bolum("@~~~.")
	esit(b.hamle_yap(SAG), Bolum.Sonuc.YURUDU, "aşçı")
	esit(b.asci, Vector2i(2, 1), "aşçı tek kare")
	var c := _bolum("@D~~..")
	esit(c.hamle_yap(SAG), Bolum.Sonuc.HAMUR_ITTI, "hamur")
	esit(c.hamur, Vector2i(3, 1), "hamur tek kare")


func test_kayma_geri_alinir() -> void:
	var b := _bolum("@s~...")
	b.hamle_yap(SAG)
	dogru(b.geri_al(), "geri alındı")
	esit(b.malzemeler, {Vector2i(2, 1): "sos"}, "sos eski yerinde")
	esit(b.asci, Vector2i(1, 1), "aşçı")


func test_haritada_yagli_zemin() -> void:
	var b := _bolum("@~.")
	dogru(b.yagli_mi(Vector2i(2, 1)), "yağlı")
	yanlis(b.yagli_mi(Vector2i(3, 1)), "normal")
