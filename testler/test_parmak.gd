extends "res://testler/temel_test.gd"

const Parmak := preload("res://betikler/parmak.gd")

const DUGME := Rect2(100, 100, 40, 20)


## Ekran gibi bir kök (fareyi tutar) ve ortasında bir düğme; ağaca eklenir ki yerleri hesaplanabilsin.
func _ekran(kok_filtre := Control.MOUSE_FILTER_STOP) -> Control:
	var kok := Control.new()
	kok.size = Vector2(480, 270)
	kok.mouse_filter = kok_filtre
	var d := Button.new()
	d.name = "Dugme"
	kok.add_child(d)
	d.position = DUGME.position
	d.size = DUGME.size
	(Engine.get_main_loop() as SceneTree).root.add_child(kok)
	return kok


func _kaldir(kok: Control) -> void:
	kok.get_parent().remove_child(kok)
	kok.free()


func test_dugmeye_dokunus_degismez() -> void:
	var kok := _ekran()
	var nokta := Vector2(110, 105)
	esit(Parmak.hedef(kok, nokta), nokta, "düğmenin içi")
	_kaldir(kok)


func test_dugmenin_yanindaki_bos_yer_dugmeye_kayar() -> void:
	var kok := _ekran()
	var yer := Parmak.hedef(kok, Vector2(120, 130))  # düğmenin 10 piksel altı
	dogru(DUGME.has_point(yer), "düğmenin içine kaydı: %s" % yer)
	yer = Parmak.hedef(kok, Vector2(90, 110))  # 10 piksel solu
	dogru(DUGME.has_point(yer), "soldan da: %s" % yer)
	_kaldir(kok)


func test_uzaktaki_dokunus_degismez() -> void:
	var kok := _ekran()
	var nokta := Vector2(120, 160)  # 40 piksel aşağıda
	esit(Parmak.hedef(kok, nokta), nokta, "uzak")
	_kaldir(kok)


func test_oyun_alanina_dokunus_degismez() -> void:
	# Kök fareyi tutmuyorsa (oyundaki gibi) dokunuş oyun alanınındır: düğmeye çekilmez.
	var kok := _ekran(Control.MOUSE_FILTER_IGNORE)
	var nokta := Vector2(120, 130)
	esit(Parmak.hedef(kok, nokta), nokta, "oyun alanı")
	_kaldir(kok)


func test_kapali_ya_da_ortulu_dugmeye_kaymaz() -> void:
	var kok := _ekran()
	var d: Button = kok.get_node("Dugme")
	d.disabled = true
	var nokta := Vector2(120, 130)
	esit(Parmak.hedef(kok, nokta), nokta, "kapalı düğme")
	d.disabled = false
	var perde := ColorRect.new()  # düğmenin üstünü örten bir pencere perdesi
	kok.add_child(perde)
	perde.size = Vector2(480, 270)
	esit(Parmak.hedef(kok, nokta), nokta, "perdenin altındaki düğme")
	_kaldir(kok)
