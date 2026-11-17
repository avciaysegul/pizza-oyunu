extends "res://testler/temel_test.gd"

const Izgara := preload("res://betikler/izgara.gd")


func test_bos_kareye_yurur() -> void:
	var izgara := Izgara.new(5, 5)
	esit(izgara.hareket_et(Vector2i(2, 2), Vector2i.RIGHT), Vector2i(3, 2), "sağa")
	esit(izgara.hareket_et(Vector2i(2, 2), Vector2i.UP), Vector2i(2, 1), "yukarı")


func test_duvardan_gecemez() -> void:
	var izgara := Izgara.new(5, 5)
	izgara.duvar_ekle(Vector2i(3, 2))
	esit(izgara.hareket_et(Vector2i(2, 2), Vector2i.RIGHT), Vector2i(2, 2), "duvar önünde kalır")


func test_izgaradan_cikamaz() -> void:
	var izgara := Izgara.new(5, 5)
	esit(izgara.hareket_et(Vector2i(0, 0), Vector2i.LEFT), Vector2i(0, 0), "sol kenar")
	esit(izgara.hareket_et(Vector2i(4, 4), Vector2i.DOWN), Vector2i(4, 4), "alt kenar")


func test_gecilebilir_mi() -> void:
	var izgara := Izgara.new(3, 3)
	izgara.duvar_ekle(Vector2i(1, 1))
	dogru(izgara.gecilebilir_mi(Vector2i(0, 0)), "boş kare")
	yanlis(izgara.gecilebilir_mi(Vector2i(1, 1)), "duvar")
	yanlis(izgara.gecilebilir_mi(Vector2i(3, 0)), "ızgara dışı")
