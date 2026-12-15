extends "res://testler/temel_test.gd"
## Dokunarak ve kaydırarak yürüme yönü (dokunma.gd).

const Dokunma := preload("res://betikler/dokunma.gd")
const Kaydirma := preload("res://betikler/kaydirma.gd")

const ASCI := Vector2(100, 100)


func test_kaydirilan_yone_yurur() -> void:
	esit(Dokunma.yon(Vector2(300, 50), Vector2(340, 55), ASCI), Vector2i.RIGHT, "sağa kaydırma")
	esit(Dokunma.yon(Vector2(300, 50), Vector2(260, 40), ASCI), Vector2i.LEFT, "sola kaydırma")
	esit(Dokunma.yon(Vector2(300, 50), Vector2(305, 10), ASCI), Vector2i.UP, "yukarı kaydırma")
	esit(Dokunma.yon(Vector2(300, 50), Vector2(290, 90), ASCI), Vector2i.DOWN, "aşağı kaydırma")


func test_kaydirma_asciya_gore_degil() -> void:
	# Aşçının solunda sağa kaydırmak yine sağa yürütür.
	esit(Dokunma.yon(Vector2(20, 100), Vector2(60, 100), ASCI), Vector2i.RIGHT, "yön kaydırmadan")


func test_dokunulan_yone_yurur() -> void:
	esit(Dokunma.yon(Vector2(160, 104), Vector2(161, 104), ASCI), Vector2i.RIGHT, "aşçının sağına dokunma")
	esit(Dokunma.yon(Vector2(98, 30), Vector2(98, 30), ASCI), Vector2i.UP, "aşçının üstüne doğru")
	esit(Dokunma.yon(Vector2(40, 120), Vector2(40, 120), ASCI), Vector2i.LEFT, "sola, biraz aşağıda")


func test_ascinin_ustune_dokunmak_bir_sey_yapmaz() -> void:
	esit(Dokunma.yon(Vector2(103, 97), Vector2(103, 97), ASCI), Vector2i.ZERO, "aşçının üstü")


func test_surukleyerek_art_arda_yurur() -> void:
	var adim := Dokunma.SURUKLEME_ADIMI
	esit(Dokunma.surukleme(Vector2(100, 100), Vector2(100 + adim - 1, 100)), Vector2i.ZERO, "kısa sürükleme")
	esit(Dokunma.surukleme(Vector2(100, 100), Vector2(100 + adim, 104)), Vector2i.RIGHT, "sağa sürükleme")
	esit(Dokunma.surukleme(Vector2(100, 100), Vector2(95, 100 - adim - 2)), Vector2i.UP, "yukarı sürükleme")


func test_sayfa_kaydirma() -> void:
	esit(Kaydirma.yon_bul(Vector2(300, 100), Vector2(240, 110)), 1, "sola kaydırınca sonraki sayfa")
	esit(Kaydirma.yon_bul(Vector2(200, 100), Vector2(260, 95)), -1, "sağa kaydırınca önceki sayfa")
	esit(Kaydirma.yon_bul(Vector2(200, 100), Vector2(220, 100)), 0, "kısa kayma dokunuştur")
	esit(Kaydirma.yon_bul(Vector2(200, 100), Vector2(250, 160)), 0, "çapraz kayma sayfa çevirmez")
