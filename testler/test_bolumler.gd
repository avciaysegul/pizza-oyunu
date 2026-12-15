extends "res://testler/temel_test.gd"
## Oyundaki bölümlerin geçerli olduğunu ve belgedeki en kısa çözümle bittiğini denetler.

const Bolumler := preload("res://betikler/bolumler.gd")
const Harita := preload("res://betikler/harita.gd")
const Bolum := preload("res://betikler/bolum.gd")


const OKLAR := {
	"↑": Vector2i.UP,
	"↓": Vector2i.DOWN,
	"←": Vector2i.LEFT,
	"→": Vector2i.RIGHT,
}


func test_her_bolumun_cozumu_var() -> void:
	for no in range(1, Bolumler.sayi() + 1):
		dogru(Bolumler.cozum(no) != "", "%d. bölümün çözümü var" % no)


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
	for no in range(1, Bolumler.sayi() + 1):
		var b := Bolumler.yukle(no)
		var cozum := Bolumler.cozum(no)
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


func test_her_malzemenin_ve_istasyonun_cizimi_var() -> void:
	var adlar: Array = Bolumler.MALZEME_ADLARI.keys()
	for islem in Bolum.ISLEMLER.values():
		adlar.append_array(islem.keys())
	for ad in Bolumler.MALZEME_ADLARI:
		adlar.append("ustu_" + ad)
	adlar.append_array(Bolum.ISLEMLER.keys())
	for ad in adlar:
		dogru(ResourceLoader.exists("res://varliklar/cizimler/%s.png" % ad), ad + " çizimi")


func test_katman_sirasinda_her_malzeme_var() -> void:
	for ad in Bolumler.MALZEME_ADLARI:
		dogru(ad in Bolumler.KATMAN_SIRASI, ad + " katman sırasında")


func test_menu_kitabinda_sayfalar_tasmaz() -> void:
	var BolumSecme = load("res://betikler/bolum_secme.gd")
	var sayfalar: Array = BolumSecme.sayfalara_bol()
	var hepsi: Array = []
	for sayfa in sayfalar:
		dogru(sayfa.size() <= BolumSecme.SAYFA_BASINA, "sayfaya sığar: %s" % [sayfa])
		var mutfak: int = Bolumler.LISTE[sayfa[0] - 1]["mutfak"]
		for no in sayfa:
			esit(Bolumler.LISTE[no - 1]["mutfak"], mutfak, "bir sayfada tek mutfak")
		hepsi.append_array(sayfa)
	esit(hepsi, range(1, Bolumler.sayi() + 1), "her bölüm sırayla bir kez")


func test_ipucu_cozum_yolunda_siradaki_hamleyi_verir() -> void:
	var Ipucu = load("res://betikler/ipucu.gd")
	for no in [1, 8, 19, 35, 50]:
		var b := Bolumler.yukle(no)
		var yol: Dictionary = Ipucu.yol(no)
		var adim := 0
		while not b.bitti and adim < 200:
			var ipucu: Dictionary = Ipucu.bul(no, b, yol)
			dogru(ipucu.has("yon"), "%d. bölüm: yolda ipucu bir yön" % no)
			if not ipucu.has("yon"):
				break
			b.hamle_yap(ipucu["yon"])
			adim += 1
		dogru(b.bitti, "%d. bölüm ipuçlarıyla biter" % no)
		esit(b.hamle, Bolumler.LISTE[no - 1]["en_kisa"], "%d. bölüm en kısa yoldan" % no)


func test_ipucu_yoldan_cikinca_geri_aldirir() -> void:
	var Ipucu = load("res://betikler/ipucu.gd")
	var b := Bolumler.yukle(1)
	var cozum := Bolumler.cozum(1)
	b.hamle_yap(OKLAR[cozum[0]])
	# Yoldan çıkan iki hamle (geçersiz olmayan): ilk hamlenin tersi yolda olabilir, ona bakılmaz.
	var sapti := 0
	for yon in [Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT, Vector2i.UP]:
		if sapti < 2 and not Ipucu.bul(1, b).has("geri") and b.hamle_yap(yon) != Bolum.Sonuc.GECERSIZ:
			sapti += 1
	var ipucu: Dictionary = Ipucu.bul(1, b)
	if ipucu.has("geri"):
		for i in ipucu["geri"]:
			b.geri_al()
		dogru(Ipucu.bul(1, b).has("yon"), "geri alınca yola dönülür")
	else:
		dogru(ipucu.has("yon"), "ya da hâlâ yolda")


func test_gunun_pizzalari_kayitli_cozumle_biter() -> void:
	var Gunluk = load("res://betikler/gunluk.gd")
	dogru(Gunluk.LISTE.size() >= 4, "havuzda bölüm var")
	var adlar := {}
	for b in Bolumler.LISTE:
		adlar[b["ad"]] = true
	for i in Gunluk.LISTE.size():
		var g: Dictionary = Gunluk.LISTE[i]
		dogru(adlar.has(g["ad"]), "günlük %d: adı bir bölümün pizzası (%s)" % [i, g["ad"]])
		var bolum := Harita.oku("\n".join(PackedStringArray(g["harita"])), g["tarif"])
		for ok in g["cozum"]:
			bolum.hamle_yap(OKLAR[ok])
		dogru(bolum.bitti and not bolum.bozuk, "günlük %d çözümüyle biter" % i)
		esit(bolum.hamle, g["en_kisa"], "günlük %d en kısa çözüm" % i)


func test_gunun_pizzasi_tarihe_gore_sirayla_gelir() -> void:
	var Gunluk = load("res://betikler/gunluk.gd")
	esit(Gunluk.gun_sirasi(Gunluk.BASLANGIC), 0, "başlangıç günü 0")
	esit(Gunluk.gun_sirasi("2027-01-01"), 17, "17 gün sonra")
	esit(Gunluk.gun_sirasi("2026-12-14"), -1, "önceki gün")
	esit(Gunluk.bolum(Gunluk.BASLANGIC)["harita"], Gunluk.LISTE[0]["harita"], "ilk gün ilk bölüm")
	var n: int = Gunluk.LISTE.size()
	var sonraki: String = Time.get_date_string_from_unix_time(
			Time.get_unix_time_from_datetime_string(Gunluk.BASLANGIC + "T12:00:00") + n * 86400)
	esit(Gunluk.bolum(sonraki)["harita"], Gunluk.LISTE[0]["harita"], "havuz bitince başa döner")
	var bugun := Bolumler.yukle(Bolumler.GUNLUK_NO)
	dogru(bugun != null, "bugünün bölümü yüklenir")
	dogru(Bolumler.bolum_adi(Bolumler.GUNLUK_NO).contains(Gunluk.bolum()["ad"]), "adında pizzanın adı")


func test_gunun_pizzasi_serisi_ve_paylasim() -> void:
	var Gunluk = load("res://betikler/gunluk.gd")
	esit(Gunluk.kaydir("2026-12-31", 1), "2027-01-01", "yıl dönümü")
	esit(Gunluk.numara(Gunluk.BASLANGIC), 1, "ilk gün #1")
	var r := {"2027-01-01": 30, "2027-01-02": 31, "2027-01-03": 29, "2026-12-30": 40}
	esit(Gunluk.seri(r, "2027-01-03"), 3, "üç gün üst üste")
	esit(Gunluk.seri(r, "2027-01-04"), 3, "bugün oynamadı: seri dünden sayılır")
	esit(Gunluk.seri(r, "2027-01-05"), 0, "bir gün atlandı: seri bitti")
	esit(Gunluk.seri_bahsisi(1), 5, "ilk gün 5")
	esit(Gunluk.seri_bahsisi(30), Gunluk.SERI_BAHSISI * Gunluk.SERI_TAVANI, "tavan")
	var metin: String = Gunluk.paylasim_metni("2026-12-26", "Hawaii", 31, 29, 2, 3)
	dogru(metin.contains("#12"), "gün numarası")
	dogru(metin.contains("Hawaii") and metin.contains("31"), "pizza ve hamle")
	dogru(metin.contains("★★☆"), "yıldızlar")
	dogru(metin.contains("3") and metin.ends_with(Gunluk.ADRES), "seri ve adres")
