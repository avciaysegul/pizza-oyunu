extends "res://testler/temel_test.gd"
## Oyundaki bölümlerin geçerli olduğunu ve belgedeki en kısa çözümle bittiğini denetler.

const Bolumler := preload("res://betikler/bolumler.gd")
const Harita := preload("res://betikler/harita.gd")
const Bolum := preload("res://betikler/bolum.gd")

## belgeler/TASARIM.md > Haritalar'daki çözümler, bölüm sırasıyla.
const COZUMLER := [
	"↓→↑→↓↓←←↓→↑→→→→↓←←↑→→↑←←↑←↓↓↓",
	"↓→↑→↓↓↓↑←↓←↓→↑↑→→↓→↓←↑↑→↑←↑←↓↓↓↓",
	"→↓←↓→→→↓→↑→→↑←↑←↓↓→→↓←←←↑←←←↓→↑→↓↓",
	"↓→↓→→↑↑←↓←↓→→←←↓↓↓→→→↑↑↓←↑↓←←↑↑→→→→→→",
	"→↓←↓→→→←←↓↓→→↓→↑↑↓↓→→↑←↓←↑↑↑→→↑←↑←↓↓↓↓←←←←↓→→→↑→↓",
	"→→→↑→→↓→↓↓↓←↑→↑↑←↓↓←←↓→←←←↑→→→↑→↓→↓←↑←↓",
	"↓↓↓→↑←↑→→→↓←↓↓→↑↑←↑→→↓↓↓→→→→↑←↑↓↓←↑↑→→↑←↑←↓↓↓↓",
	"→→→↓↓→↓↑→→↓↓←←←→↑↑←←↓↑←↓←↓→→↑→→↑→↓→↓↓←←↑←↓",
	"→→→→↓↓↑↑←←↓←↓←↓↓→↑↑←↑→→→↑→→↓↓→→↓←↑→↑←←↑←←↓→↑→→↓↓↓",
	"→→↓←↓←↓↓→→→→↑→→↑↑↑←↓↑←↓→→↓↓←←↓←←←↑↑←↑→→→←↓↓↓→→→↑→→↑←↑↑←←↓↓↓→→↓←↑←↓",
	"↓→↓↓←↓→→→→↑→→↓→↑↑←↑↑→↓↓↓←←←↓→→←←←←←↑→→→→→↑→↓↓",
	"→→↓→↓↓→↑←↑↑←←←↓→↑→→→↓↓↓↑→↓→↓←↑←←←↓→←←←↑→→→↑→↓↓",
	"↓↑↓↑↓→↑→↓↓↓↑←←↓↓→↑↓↓↓→↑↑↑←←↑→→→→→→→→",
	"↓↑↓→→↓→→↑↑→↓→↓←←←↑←←←↓→↑→↓←←↓→→→↑→↓↓",
	"↓→↓→→→←←←←↓↓→→↑↓←←↑→↑→→→←←←↓→↓→↑←↑↑→→↑↑→↓↓↓↓",
	"→→↓↑→↓↓→→→↓←←←↑↑←↓←←↓→→↑→↓↓",
	"↓→←↓↓→↑←↑→↑→→→→→→↓↓←←←↓→→↑←←←←←↓→→→→→↑→↓",
	"↓→←↓→→→→↑↑→↓→↓←↑←↓↓↑←←←←↓→→↓→←↑←←↓→→→←↑→↑→→↓↓",
]

const OKLAR := {
	"↑": Vector2i.UP,
	"↓": Vector2i.DOWN,
	"←": Vector2i.LEFT,
	"→": Vector2i.RIGHT,
}


func test_her_bolumun_cozumu_var() -> void:
	esit(COZUMLER.size(), Bolumler.sayi(), "çözüm sayısı bölüm sayısına eşit")


func test_haritalar_gecerli() -> void:
	for no in range(1, Bolumler.sayi() + 1):
		esit(Harita.denetle(Bolumler.harita_metni(no)), "", "%d. bölüm" % no)


func test_tarifteki_malzemeler_haritada_var() -> void:
	for no in range(1, Bolumler.sayi() + 1):
		var b := Bolumler.yukle(no)
		# İşlenmemiş malzemeler, rendeden ya da bıçaktan çıkacak hâlleriyle sayılır.
		var haritadakiler: Array = []
		for ad in b.malzemeler.values():
			haritadakiler.append(ad)
			for islem in Bolum.ISLEMLER.values():
				if islem.has(ad):
					haritadakiler.append(islem[ad])
		for ad in b.tarif:
			dogru(ad in haritadakiler, "%d. bölüm: %s" % [no, ad])


func test_bolumler_en_kisa_cozumle_biter() -> void:
	for no in range(1, mini(Bolumler.sayi(), COZUMLER.size()) + 1):
		var b := Bolumler.yukle(no)
		var cozum: String = COZUMLER[no - 1]
		for i in cozum.length():
			var sonuc := b.hamle_yap(OKLAR[cozum[i]])
			if sonuc == Bolum.Sonuc.GECERSIZ:
				hatalar.append("%d. bölüm: %d. hamle (%s) yapılamadı" % [no, i + 1, cozum[i]])
				break
		dogru(b.bitti, "%d. bölüm bitti" % no)
		esit(b.hamle, Bolumler.LISTE[no - 1]["en_kisa"], "%d. bölüm hamle sayısı" % no)


func test_bolum_her_yuklemede_bastan_baslar() -> void:
	var b := Bolumler.yukle(1)
	b.hamle_yap(Vector2i.RIGHT)
	var yeni := Bolumler.yukle(1)
	esit(yeni.asci, Vector2i(1, 1), "yeni yüklenen bölüm etkilenmez")
	esit(yeni.malzemeler, {
		Vector2i(2, 2): "sos", Vector2i(5, 2): "misir", Vector2i(2, 4): "zeytin", Vector2i(5, 4): "peynir",
	}, "malzemeler")


func test_yildizlar() -> void:
	# 2. bölümün en kısa çözümü 32 hamle: 2 yıldız için en fazla 32 + 16 = 48 hamle.
	esit(Bolumler.iki_yildiz_siniri(2), 48, "2. bölümde 2 yıldız sınırı")
	esit(Bolumler.yildiz(2, 32), 3, "en kısa çözüm")
	esit(Bolumler.yildiz(2, 33), 2, "bir hamle fazla")
	esit(Bolumler.yildiz(2, 48), 2, "sınırda")
	esit(Bolumler.yildiz(2, 49), 1, "sınırın üstünde")
	esit(Bolumler.yildiz(2, 200), 1, "çok fazla hamle")
	# Tek sayılı en kısa çözümde yarısı yukarı yuvarlanır: 29 + 15 = 44.
	esit(Bolumler.iki_yildiz_siniri(1), 44, "1. bölümde 2 yıldız sınırı")
