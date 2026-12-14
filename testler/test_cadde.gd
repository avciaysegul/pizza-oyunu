extends "res://testler/temel_test.gd"
## Sipariş tahtasının arkasındaki cadde (betikler/cadde.gd): saate göre ışık.

const Cadde := preload("res://betikler/cadde.gd")


func test_gece_karanlik_gunduz_aydinlik() -> void:
	esit(Cadde.isik(13.0)["karanlik"], 0.0, "öğlen aydınlık")
	esit(Cadde.isik(1.0)["karanlik"] > 0.9, true, "gece yarısından sonra karanlık")
	dogru(Cadde.isik(7.0)["karanlik"] < Cadde.isik(5.5)["karanlik"], "sabah aydınlanır")
	dogru(Cadde.isik(20.0)["karanlik"] > Cadde.isik(18.0)["karanlik"], "akşam kararır")


func test_lambalar() -> void:
	yanlis(Cadde.lambalar_yanik(9.0), "sabah lambalar sönük")
	yanlis(Cadde.lambalar_yanik(15.0), "öğleden sonra sönük")
	dogru(Cadde.lambalar_yanik(22.0), "gece yanık")
	dogru(Cadde.lambalar_yanik(3.0), "sabaha karşı yanık")


func test_gun_doner() -> void:
	esit(Cadde.isik(24.0)["karanlik"], Cadde.isik(0.0)["karanlik"], "gece yarısında iki uç birleşir")
	esit(Cadde.isik(25.0)["karanlik"], Cadde.isik(1.0)["karanlik"], "24'ten sonrası yeniden başlar")


func test_saat_bilgisayardan() -> void:
	Cadde.sabit_saat = -1.0
	var s := Cadde.saat()
	dogru(s >= 0.0 and s < 24.0, "bilgisayarın saati (%.2f)" % s)
	Cadde.sabit_saat = 21.5
	esit(Cadde.saat(), 21.5, "sabitlenen saat")
	Cadde.sabit_saat = -1.0


func test_sabah_ve_aksamustu_isigi() -> void:
	dogru(Cadde.ton_rengi(7.5).a > 0.1, "sabah ışığı")
	dogru(Cadde.ton_rengi(18.0).a > 0.1, "akşamüstü ışığı")
	esit(Cadde.ton_rengi(13.0).a, 0.0, "öğlen ton yok")
	esit(Cadde.ton_rengi(23.0).a, 0.0, "gece ton yok")


func test_saate_gore_gecenler() -> void:
	dogru("simitci" in Cadde.gecenler(7.0), "sabah simitçi")
	dogru("kopekli" in Cadde.gecenler(19.0), "akşam köpek gezdiren")
	esit(Cadde.gecenler(2.0), ["kedi"], "gece yalnızca kedi")
