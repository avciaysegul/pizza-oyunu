extends "res://testler/temel_test.gd"
## Başarımlar (betikler/basarimlar.gd).

const Ilerleme := preload("res://betikler/ilerleme.gd")
const Basarimlar := preload("res://betikler/basarimlar.gd")
const Bolumler := preload("res://betikler/bolumler.gd")
const Gunluk := preload("res://betikler/gunluk.gd")


func test_bos_kayitta_basarim_yok() -> void:
	var i := Ilerleme.new()
	esit(Basarimlar.guncelle(i, "2026-12-15"), [], "hiçbiri")


func test_bolum_bitince_kazanilir_ve_bir_kez_duyurulur() -> void:
	var i := Ilerleme.new()
	i.bolum_bitti(1, Bolumler.LISTE[0]["en_kisa"])
	esit(Basarimlar.guncelle(i, "2026-12-15"), ["ilk_pizza"], "ilk pizza")
	esit(Basarimlar.guncelle(i, "2026-12-16"), [], "ikinci kez duyurulmaz")
	esit(i.basarimlar["ilk_pizza"], "2026-12-15", "tarihiyle")
	for no in range(2, 11):
		i.bolum_bitti(no, Bolumler.LISTE[no - 1]["en_kisa"])
	var yeniler := Basarimlar.guncelle(i, "2026-12-16")
	dogru("on_bolum" in yeniler and "uc_yildiz_10" in yeniler and "ipucusuz" in yeniler, "on bölüm: %s" % [yeniler])
	i.say(3, "ipucu")
	var j := Ilerleme.new()
	j.sozlukten(JSON.parse_string(JSON.stringify(i.sozluk())))
	esit(j.basarimlar, i.basarimlar, "kayıttan geri gelir")


func test_kedi_seri_ve_teslim() -> void:
	var i := Ilerleme.new()
	var kedili := range(1, Bolumler.sayi() + 1).filter(func(no): return "K" in Bolumler.harita_metni(no))
	dogru(not kedili.is_empty(), "kitapta kedili bölüm var")
	i.bolum_bitti(kedili[0], 999)
	dogru("kedi" in Basarimlar.guncelle(i, "2026-12-15"), "kedi dostu")
	for g in 7:
		i.gunluk[Gunluk.kaydir("2026-12-15", -g)] = 30
	var yeniler := Basarimlar.guncelle(i, "2026-12-15")
	dogru("gunluk" in yeniler and "seri_7" in yeniler, "seri: %s" % [yeniler])
	i.gunluk.clear()
	i.teslim_sayisi = 10
	i.usta_isi = 1
	yeniler = Basarimlar.guncelle(i, "2026-12-20")
	esit(yeniler, ["teslim_10", "usta_isi"], "teslim; seri bozulunca başarım kalır")
	dogru(i.basarimlar.has("seri_7"), "seri başarımı silinmez")
