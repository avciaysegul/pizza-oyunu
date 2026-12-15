extends "res://testler/temel_test.gd"
## Rende, bıçak, soyacak, tava ve çöp kutusu. Bölümler haritadan kurulur (harfler için betikler/harita.gd).

const Harita := preload("res://betikler/harita.gd")
const Bolum := preload("res://betikler/bolum.gd")

const SAG := Vector2i.RIGHT
const SOL := Vector2i.LEFT
const YUKARI := Vector2i.UP
const ASAGI := Vector2i.DOWN


func _bolum(satir: String, tarif := []) -> Bolum:
	# Tek satırlık mutfak; hamur ve fırın aşağıda, yolu kapatmasınlar diye.
	var genislik := satir.length() + 2
	var metin := "#".repeat(genislik) + "\n#" + satir + "#\n#D" + ".".repeat(genislik - 4) + "F#\n" \
			+ "#".repeat(genislik)
	return Harita.oku(metin, tarif)


# --- Aşçı ---

func test_asci_istasyonlarin_ustune_yuruyemez() -> void:
	for harf in ["R", "B", "S", "V", "C"]:
		var b := _bolum("@%s." % harf)
		esit(b.hamle_yap(SAG), Bolum.Sonuc.GECERSIZ, harf)
		esit(b.asci, Vector2i(1, 1), "%s: aşçı yerinde" % harf)
		esit(b.hamle, 0, "%s: sayılmaz" % harf)


# --- Rende ve bıçak ---

func test_rende_blok_peyniri_rendeler() -> void:
	var b := _bolum("@PR.")
	esit(b.hamle_yap(SAG), Bolum.Sonuc.ISLENDI, "sonuç")
	esit(b.malzemeler, {Vector2i(3, 1): "peynir"}, "rendelenmiş peynir rendenin üstünde kalır")
	esit(b.asci, Vector2i(2, 1), "aşçı peynirin eski yerine geçer")
	esit(b.istasyon(Vector2i(3, 1)), Bolum.RENDE, "rende yerinde")


func test_bicak_mantari_ve_sucugu_dilimler() -> void:
	var b := _bolum("@MB.")
	esit(b.hamle_yap(SAG), Bolum.Sonuc.ISLENDI, "mantar")
	esit(b.malzemeler, {Vector2i(3, 1): "mantar"}, "dilimlenmiş mantar")
	b = _bolum("@UB.")
	esit(b.hamle_yap(SAG), Bolum.Sonuc.ISLENDI, "sucuk")
	esit(b.malzemeler, {Vector2i(3, 1): "sucuk"}, "dilimlenmiş sucuk")


func test_soyacak_sogani_ananasi_ve_karidesi_soyar() -> void:
	for cift in [["N", "sogan"], ["H", "ananas"], ["J", "karides"]]:
		var b := _bolum("@%sS." % cift[0])
		esit(b.hamle_yap(SAG), Bolum.Sonuc.ISLENDI, cift[1])
		esit(b.malzemeler, {Vector2i(3, 1): cift[1]}, "soyulmuş %s soyacağın üstünde" % cift[1])
		esit(b.istasyon(Vector2i(3, 1)), Bolum.SOYACAK, "soyacak yerinde")


func test_tava_yumurtayi_kirar_tavugu_pisirir() -> void:
	for cift in [["X", "yumurta"], ["A", "tavuk"]]:
		var b := _bolum("@%sV." % cift[0])
		esit(b.hamle_yap(SAG), Bolum.Sonuc.ISLENDI, cift[1])
		esit(b.malzemeler, {Vector2i(3, 1): cift[1]}, "%s tavada" % cift[1])


func test_yeni_bloklar_rendelenir_yeni_butunler_dilimlenir() -> void:
	for cift in [["W", "R", "parmesan"], ["Y", "R", "beyaz_peynir"], ["E", "B", "salam"], ["Q", "B", "jalapeno"],
			["L", "B", "patlican"], ["O", "B", "enginar"]]:
		var b := _bolum("@%s%s." % [cift[0], cift[1]])
		esit(b.hamle_yap(SAG), Bolum.Sonuc.ISLENDI, cift[2])
		esit(b.malzemeler, {Vector2i(3, 1): cift[2]}, cift[2])


func test_izgara_havan_ve_51_100_bolumlerin_hamlari() -> void:
	for uclu in [[")", "I", "kofte", Bolum.IZGARA], ["`", "I", "sosis", Bolum.IZGARA], ["=", "0", "sarimsak", Bolum.HAVAN],
			["(", "V", "kiyma", Bolum.TAVA], ["{", "R", "kasar", Bolum.RENDE], ["}", "R", "cheddar", Bolum.RENDE],
			["|", "S", "midye", Bolum.SOYACAK]]:
		var b := _bolum("@%s%s." % [uclu[0], uclu[1]])
		esit(b.hamle_yap(SAG), Bolum.Sonuc.ISLENDI, uclu[2])
		esit(b.malzemeler, {Vector2i(3, 1): uclu[2]}, "%s istasyonun üstünde" % uclu[2])
		esit(b.istasyon(Vector2i(3, 1)), uclu[3], "%s yerinde" % uclu[3])
		esit(b.asci, Vector2i(2, 1), "%s: aşçı malzemenin eski yerine geçer" % uclu[2])


func test_izgaraya_ve_havana_uygun_olmayan_itilemez() -> void:
	for satir in ["@MI.", "@(I.", "@)0.", "@=I.", "@6I.", "@;0.", "@PI.", "@X0.", "@)V.", "@=B."]:
		var b := _bolum(satir)
		esit(b.hamle_yap(SAG), Bolum.Sonuc.GECERSIZ, satir)
	for harf in ["I", "0"]:
		var b := _bolum("@%s." % harf)
		esit(b.hamle_yap(SAG), Bolum.Sonuc.GECERSIZ, "%s: aşçı istasyona yürüyemez" % harf)


func test_uygun_olmayan_malzeme_istasyona_itilemez() -> void:
	for satir in ["@MR.", "@UR.", "@pR.", "@sR.", "@PB.", "@mB.", "@uB.", "@sB.", "@NB.", "@XS.", "@AS.",
			"@NV.", "@MV.", "@PS.", "@nS.", "@4V.", "@aV."]:
		var b := _bolum(satir)
		esit(b.hamle_yap(SAG), Bolum.Sonuc.GECERSIZ, satir)
		esit(b.asci, Vector2i(1, 1), "%s: aşçı yerinde" % satir)


func test_dolu_istasyona_malzeme_itilemez() -> void:
	var b := _bolum("@PR.")
	b.malzeme_ekle(Vector2i(3, 1), "peynir")  # rendede zaten rendelenmiş peynir var
	esit(b.hamle_yap(SAG), Bolum.Sonuc.GECERSIZ, "sonuç")
	esit(b.malzemeler[Vector2i(2, 1)], "blok_peynir", "blok peynir yerinde")


func test_istasyondaki_malzemeyi_iten_asci_yerinde_kalir() -> void:
	var b := _bolum("@PR..")
	b.hamle_yap(SAG)  # peynir rendede
	esit(b.hamle_yap(SAG), Bolum.Sonuc.MALZEME_ITTI, "sonuç")
	esit(b.malzemeler, {Vector2i(4, 1): "peynir"}, "peynir rendeden iner")
	esit(b.asci, Vector2i(2, 1), "aşçı rendeye çıkmaz")
	esit(b.hamle, 2, "iki hamle")
	esit(b.hamle_yap(SAG), Bolum.Sonuc.GECERSIZ, "boş rendeye yürünemez")


func test_istasyondan_hamura() -> void:
	var b := _bolum("@PRD", ["peynir"])
	b.hamur = Vector2i(4, 1)
	b.hamle_yap(SAG)
	esit(b.hamle_yap(SAG), Bolum.Sonuc.HAMURA_EKLEDI, "sonuç")
	esit(b.hamurdakiler, ["peynir"], "rendelenmiş peynir hamura girer")
	dogru(b.malzemeler.is_empty(), "rende boşalır")


func test_islenmemis_malzeme_hamuru_bozar() -> void:
	var b := _bolum("@P.", ["peynir"])
	b.hamur = Vector2i(3, 1)
	esit(b.hamle_yap(SAG), Bolum.Sonuc.PIZZA_BOZULDU, "blok peynir tarifte yok")
	dogru(b.bozuk, "bozuk")


func test_istasyondaki_malzeme_baska_istasyona_itilemez() -> void:
	var b := _bolum("@PRR.")
	b.hamle_yap(SAG)
	esit(b.hamle_yap(SAG), Bolum.Sonuc.GECERSIZ, "rendelenmiş peynir bir daha rendelenmez")


# --- Çöp kutusu ---

func test_cope_atilan_malzeme_yok_olur() -> void:
	var b := _bolum("@sC.")
	esit(b.hamle_yap(SAG), Bolum.Sonuc.COPE_ATILDI, "sonuç")
	dogru(b.malzemeler.is_empty(), "malzeme yok olur")
	esit(b.asci, Vector2i(2, 1), "aşçı malzemenin eski yerine geçer")
	esit(b.istasyon(Vector2i(3, 1)), Bolum.COP, "çöp kutusu yerinde")


func test_her_malzeme_cope_atilabilir() -> void:
	for satir in ["@PC", "@MC", "@UC", "@pC", "@mC", "@uC"]:
		var b := _bolum(satir)
		esit(b.hamle_yap(SAG), Bolum.Sonuc.COPE_ATILDI, satir)


func test_cop_dolmaz() -> void:
	var b := _bolum("@sC")
	b.hamle_yap(SAG)
	# Aşçıyı geri alıp önüne yeni bir malzeme koyuyoruz.
	b.asci = Vector2i(1, 1)
	b.malzeme_ekle(Vector2i(2, 1), "peynir")
	esit(b.hamle_yap(SAG), Bolum.Sonuc.COPE_ATILDI, "ikinci malzeme de çöpe")
	dogru(b.malzemeler.is_empty(), "ikisi de yok")


func test_istasyondaki_malzeme_cope_atilabilir() -> void:
	var b := _bolum("@PRC")
	b.hamle_yap(SAG)
	esit(b.hamle_yap(SAG), Bolum.Sonuc.COPE_ATILDI, "rendedeki peynir çöpe")
	dogru(b.malzemeler.is_empty(), "rende boşalır")


# --- Hamur ---

func test_hamur_istasyonlara_itilemez() -> void:
	for harf in ["R", "B", "C"]:
		var b := _bolum("@.%s" % harf)
		b.hamur = Vector2i(2, 1)
		esit(b.hamle_yap(SAG), Bolum.Sonuc.GECERSIZ, harf)
		esit(b.hamur, Vector2i(2, 1), "%s: hamur yerinde" % harf)


# --- Geri alma ---

func test_isleme_ve_istasyondan_itme_geri_alinir() -> void:
	var b := _bolum("@PR..")
	b.hamle_yap(SAG)
	b.hamle_yap(SAG)
	b.geri_al()
	esit(b.malzemeler, {Vector2i(3, 1): "peynir"}, "peynir rendeye döner")
	esit(b.asci, Vector2i(2, 1), "aşçı")
	b.geri_al()
	esit(b.malzemeler, {Vector2i(2, 1): "blok_peynir"}, "peynir yeniden blok")
	esit(b.asci, Vector2i(1, 1), "aşçı başta")


func test_cope_atma_geri_alinir() -> void:
	var b := _bolum("@sC.")
	b.hamle_yap(SAG)
	dogru(b.geri_al(), "geri alındı")
	esit(b.malzemeler, {Vector2i(2, 1): "sos"}, "sos çöpten çıkar")
