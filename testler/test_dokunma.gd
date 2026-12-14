extends "res://testler/temel_test.gd"
## Dokunarak ve kaydırarak yürüme yönü (dokunma.gd).

const Dokunma := preload("res://betikler/dokunma.gd")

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
