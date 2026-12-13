extends "res://testler/temel_test.gd"
## Kedi (K) ve yolu (:). Bölümler haritadan kurulur.

const Harita := preload("res://betikler/harita.gd")
const Bolum := preload("res://betikler/bolum.gd")

const SAG := Vector2i.RIGHT
const SOL := Vector2i.LEFT
const YUKARI := Vector2i.UP
const ASAGI := Vector2i.DOWN

## Aşçı solda, kedi alttaki yolun sol ucunda. Hamur ve fırın sağ altta.
const MUTFAK := """
#######
#@....#
#K:::.#
#....D#
#####F#
"""


func test_kedi_her_hamlede_bir_kare_yurur_ve_ucta_doner() -> void:
	var b := Harita.oku(MUTFAK, [])
	esit(b.kedi_konumu(0), Vector2i(1, 2), "başlangıç")
	var beklenen := [Vector2i(2, 2), Vector2i(3, 2), Vector2i(4, 2), Vector2i(3, 2), Vector2i(2, 2),
			Vector2i(1, 2), Vector2i(2, 2)]
	var yonler := [SAG, SOL, SAG, SOL, SAG, SOL, SAG]  # aşçı üst satırda gidip geliyor
	for i in yonler.size():
		b.hamle_yap(yonler[i])
		esit(b.kedi_konumu(0), beklenen[i], "%d. hamleden sonra" % (i + 1))


func test_gecersiz_hamlede_kedi_yurumez() -> void:
	var b := Harita.oku(MUTFAK, [])
	esit(b.hamle_yap(YUKARI), Bolum.Sonuc.GECERSIZ, "duvar")
	esit(b.kedi_konumu(0), Vector2i(1, 2), "kedi yerinde")


func test_asci_kediye_yuruyemez() -> void:
	var b := Harita.oku(MUTFAK, [])
	esit(b.hamle_yap(SOL), Bolum.Sonuc.GECERSIZ, "solda duvar")
	b.asci = Vector2i(1, 1)
	esit(b.hamle_yap(ASAGI), Bolum.Sonuc.GECERSIZ, "kedinin karesine")
	esit(b.asci, Vector2i(1, 1), "aşçı yerinde")


func test_kedinin_karesine_malzeme_itilemez() -> void:
	var b := Harita.oku("""
######
#@s:K#
#D...#
####F#
""", [])
	b.hamle_yap(SAG)  # sos (3,1)'e; kedi sağ uçta, sola dönüp (3,1)'e gelmek ister ama sos orada: bekler
	esit(b.malzemeler, {Vector2i(3, 1): "sos"}, "sos yolda")
	esit(b.kedi_konumu(0), Vector2i(4, 1), "kedi bekledi")
	esit(b.hamle_yap(SAG), Bolum.Sonuc.GECERSIZ, "sos kedinin karesine itilemez")


func test_onu_dolu_kedi_bekler_sonra_devam_eder() -> void:
	var b := Harita.oku("""
#######
#K::..#
#.....#
#@...D#
#####F#
""", [])
	b.malzeme_ekle(Vector2i(2, 1), "sos")
	b.hamle_yap(SAG)
	esit(b.kedi_konumu(0), Vector2i(1, 1), "önünde sos var: bekler")
	b.malzemeler.clear()
	b.hamle_yap(SAG)
	esit(b.kedi_konumu(0), Vector2i(2, 1), "yol açılınca yürür")


func test_kedi_asci_ve_hamur_icin_de_bekler() -> void:
	var b := Harita.oku("""
######
#K:@.#
#D...#
####F#
""", [])
	b.hamle_yap(ASAGI)  # aşçı yoldan çekilir... ama önce kedi (2,1)'e yürür
	esit(b.kedi_konumu(0), Vector2i(2, 1), "boş kareye yürüdü")
	b.asci = Vector2i(2, 2)
	b.hamle_yap(YUKARI)  # aşçı (2,1)'e gitmek ister: kedi orada, geçersiz
	esit(b.asci, Vector2i(2, 2), "aşçı kediye giremez")


func test_kayan_malzeme_kedinin_onunde_durur() -> void:
	var b := Harita.oku("""
########
#@s~..K#
#D.....#
######F#
""", [])
	b.hamle_yap(SAG)
	esit(b.malzemeler, {Vector2i(5, 1): "sos"}, "kedinin önünde durur")


func test_kedi_geri_alinir() -> void:
	var b := Harita.oku(MUTFAK, [])
	b.hamle_yap(SAG)
	b.hamle_yap(SAG)
	b.hamle_yap(SAG)
	b.hamle_yap(SAG)  # kedi uçtan dönüp (3,2)'de, sola gidiyor
	b.geri_al()
	esit(b.kedi_konumu(0), Vector2i(4, 2), "uçta")
	b.hamle_yap(SOL)
	esit(b.kedi_konumu(0), Vector2i(3, 2), "geri alınınca yönü de geri gelir")
	b.yeniden_basla()
	esit(b.kedi_konumu(0), Vector2i(1, 2), "baştan başlayınca")


# --- Harita ---

func test_yol_okuma_sirasindan_siralanir() -> void:
	var b := Harita.oku("""
######
#@...#
#:K:.#
#..:.#
#D..F#
######
""", [])
	esit(b.kedi_yolu(0), [Vector2i(1, 2), Vector2i(2, 2), Vector2i(3, 2), Vector2i(3, 3)], "köşeli yol")
	esit(b.kedi_konumu(0), Vector2i(2, 2), "kedi")
	b.hamle_yap(SAG)
	esit(b.kedi_konumu(0), Vector2i(3, 2), "ilk adım okuma sırasında ilk uçtan uzağa")


func test_yolun_sonundaki_kedi_geri_yurur() -> void:
	var b := Harita.oku("""
######
#@...#
#::K.#
#D..F#
######
""", [])
	b.hamle_yap(SAG)
	esit(b.kedi_konumu(0), Vector2i(2, 2), "sola")


func test_yolsuz_kedi_yerinde_durur() -> void:
	var b := Harita.oku("#####\n#@K.#\n#D.F#\n#####", [])
	b.hamle_yap(ASAGI)
	esit(b.kedi_konumu(0), Vector2i(2, 1), "yerinde")


func test_hatali_kedi_yollari() -> void:
	esit(Harita.denetle("#@DFK::#"), "", "geçerli")
	dogru(Harita.denetle("#@DF::#") != "", "kedisiz yol")
	dogru(Harita.denetle("#@DFK:K#") != "", "bir yolda iki kedi")
	dogru(Harita.denetle("@DF.\n.K:.\n.::.") != "", "halka")
	dogru(Harita.denetle("@DF.\n:K:.\n.:..") != "", "dallanma")
