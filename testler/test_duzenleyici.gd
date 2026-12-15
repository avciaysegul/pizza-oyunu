extends "res://testler/temel_test.gd"
## Bölüm düzenleyicinin harita, tarif ve paylaşma kodu işleri (betikler/duzenleyici.gd).

const Duzenleyici := preload("res://betikler/duzenleyici.gd")
const Bolumler := preload("res://betikler/bolumler.gd")

const HARITA := ["#########", "#@.P.R..#", "#..D..s.#", "#.....M.#", "#....B..#", "####F####"]


func test_bos_harita_kenarlari_duvar() -> void:
	var h := Duzenleyici.bos_harita()
	esit(h.size(), Duzenleyici.YUKSEKLIK, "yükseklik")
	esit(h[0], "#".repeat(Duzenleyici.GENISLIK), "üst kenar duvar")
	esit(h[1][0] + h[1][1], "#.", "içi boş")
	esit(Duzenleyici.sorun(h), "Aşçıyı koy.", "boş haritada önce aşçı istenir")


func test_tarif_islenmis_hallerden_katman_sirasiyla() -> void:
	esit(Duzenleyici.tarif_bul(HARITA), ["sos", "peynir", "mantar"], "blok peynir ve bütün mantar işlenmiş hâlleriyle")
	esit(Duzenleyici.sorun(HARITA), "", "harita oynanabilir")
	var bolum := Bolumler.Harita.oku("\n".join(PackedStringArray(HARITA)), Duzenleyici.tarif_bul(HARITA))
	esit(bolum.malzemeler.size(), 3, "malzemeler yerinde")


func test_kod_gidip_gelir() -> void:
	var kod := Duzenleyici.kod(HARITA, 27)
	dogru(kod.begins_with(Duzenleyici.KOD_ONEKI), "önek")
	for c in ["+", "/", "=", " "]:
		yanlis(c in kod, "kodda URL'yi bozan '%s' yok" % c)
	var geri := Duzenleyici.koddan(kod)
	esit(geri["harita"], HARITA, "harita geri gelir")
	esit(geri["rekor"], 27, "rekor geri gelir")
	esit(Duzenleyici.koddan("https://ornek.io/oyun/?harita=" + kod)["rekor"], 27, "bağlantının içinden de okunur")


func test_bozuk_kodlar_reddedilir() -> void:
	for kod in ["", "merhaba", "PZ1.", "PZ1.!!!!", Duzenleyici.kod(["#####", "#@..#", "#####"], 5)]:
		esit(Duzenleyici.koddan(kod), {}, "reddedilir: '%s'" % kod)


func test_ozel_bolum_oynanir() -> void:
	Bolumler.ozel = Duzenleyici.ozel_bolum(HARITA, 0, "Deneme")
	esit(Bolumler.bolum_adi(Bolumler.OZEL_NO), "Deneme", "adı")
	var b := Bolumler.yukle(Bolumler.OZEL_NO)
	esit(b.tarif, ["sos", "peynir", "mantar"], "tarifi")
	esit(Bolumler.cozum(Bolumler.OZEL_NO), "", "kayıtlı çözüm yok")
	Bolumler.ozel = {}
