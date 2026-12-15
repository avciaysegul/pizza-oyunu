extends "res://testler/temel_test.gd"
## Dükkândaki yıldız ödülleri (betikler/dukkan.gd, "odul"): bahşişle değil yıldızla açılır.

const Dukkan := preload("res://betikler/dukkan.gd")
const Ilerleme := preload("res://betikler/ilerleme.gd")
const Bolumler := preload("res://betikler/bolumler.gd")


## İlk n bölüm en kısa çözümle bitmiş (bölüm başına 3 yıldız).
func _ilerleme(n: int) -> Ilerleme:
	var i := Ilerleme.new()
	for no in range(1, n + 1):
		i.bolum_bitti(no, Bolumler.LISTE[no - 1]["en_kisa"])
	return i


func test_yildiz_toplami() -> void:
	esit(Dukkan.toplam_yildiz(Ilerleme.new()), 0, "hiç bölüm yok")
	esit(Dukkan.toplam_yildiz(_ilerleme(5)), 15, "beş bölüm, üçer yıldız")
	var i := _ilerleme(1)
	i.bolum_bitti(2, 1000)
	esit(Dukkan.toplam_yildiz(i), 4, "uzun çözüm bir yıldız")


func test_odul_yildizla_alinir_bahsis_harcanmaz() -> void:
	var i := _ilerleme(8)  # 24 yıldız
	i.bahsis = 999
	yanlis(Dukkan.satin_al(i, "kupa_bronz"), "24 yıldızla 25'lik kupa alınmaz, bahşiş ne olursa olsun")
	i.bolum_bitti(9, Bolumler.LISTE[8]["en_kisa"])
	dogru(Dukkan.satin_al(i, "kupa_bronz"), "27 yıldızla alınır")
	esit(i.bahsis, 999, "bahşiş harcanmaz")
	dogru(Dukkan.yerinde_mi(i, "kupa_bronz"), "hemen vitrinde")
	yanlis(Dukkan.satin_al(i, "kupa_bronz"), "ikinci kez alınmaz")
	yanlis(Dukkan.satin_al(i, "kupa_gumus"), "60'lık kupa daha alınmaz")
	dogru(Dukkan.sus_mu("kupa_bronz"), "ödüller süs gibi depoya kaldırılabilir")


func test_her_odulun_yildizi_ve_resmi_var() -> void:
	var oduller := Dukkan.URUNLER.filter(func(u): return u["tur"] == "odul")
	esit(oduller.size(), 4, "dört ödül")
	for u in oduller:
		dogru(u.has("yildiz") and u["yildiz"] <= Bolumler.sayi() * 3, "%s toplanabilir yıldızla açılır" % u["id"])
		esit(u["fiyat"], 0, "%s bedava" % u["id"])
