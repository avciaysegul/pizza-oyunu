extends "res://testler/temel_test.gd"

const Sevme := preload("res://betikler/sevme.gd")

const KEDI := Rect2(100, 50, 32, 32)


func test_sevilmeyen_kedi_yerinde_durur() -> void:
	var s := Sevme.new()
	yanlis(s.suruyor(), "başta sevilmiyor")
	esit(s.olcek(), Vector2.ONE, "ölçek")
	esit(s.alan(KEDI), KEDI, "alan")


func test_sevilen_kedi_yaylanir_tabani_yerinde_kalir() -> void:
	var s := Sevme.new()
	s.sev()
	s.ilerlet(Sevme.YAYLANMA_SURESI * 0.1)
	dogru(s.suruyor(), "sevilirken")
	dogru(s.olcek() != Vector2.ONE, "yaylanıyor")
	var alan := s.alan(KEDI)
	dogru(absf(alan.end.y - KEDI.end.y) < 0.001, "taban yerinde")
	dogru(absf(alan.get_center().x - KEDI.get_center().x) < 0.001, "ortası aynı hizada")


func test_az_harekette_kedi_yaylanmaz() -> void:
	var s := Sevme.new()
	s.sev()
	s.ilerlet(Sevme.YAYLANMA_SURESI * 0.1)
	esit(s.olcek(true), Vector2.ONE, "az hareket")


func test_sevme_biter() -> void:
	var s := Sevme.new()
	s.sev()
	s.ilerlet(Sevme.SURE + 0.01)
	yanlis(s.suruyor(), "süre dolunca")
	esit(s.olcek(), Vector2.ONE, "ölçek yerine döner")
