extends Control
## Üç yıldızlık sıra: dolu yıldızlar peynir sarısı, boşlar koyu. Bölüm seçme ekranında ve bölüm
## sonu penceresinde kullanılır. tek_tek_goster() yıldızları birer birer "pıt" diye getirir.

const Tema := preload("res://betikler/tema.gd")

const TOPLAM := 3
const BOS := Color(0.17, 0.11, 0.09, 0.35)

var sayi := 0:  # dolu yıldız sayısı
	set(deger):
		sayi = deger
		queue_redraw()
var yaricap := 5.0:
	set(deger):
		yaricap = deger
		custom_minimum_size = Vector2(TOPLAM * yaricap * 2.4, yaricap * 2.2)
		queue_redraw()

var _gelen := float(TOPLAM)  # kaç yıldızın göründüğü; tek_tek_goster() 0'dan yukarı sayar


func _init(dolu := 0, boy := 5.0) -> void:
	sayi = dolu
	yaricap = boy
	mouse_filter = Control.MOUSE_FILTER_IGNORE


## Yıldızlar sırayla, her biri büyüyüp yerine oturarak gelir.
func tek_tek_goster(sure := 0.3) -> void:
	_gelen = 0.0
	var t := create_tween()
	t.tween_interval(0.15)
	t.tween_method(_gelen_ayarla, 0.0, float(TOPLAM), sure * TOPLAM)


func _gelen_ayarla(deger: float) -> void:
	_gelen = deger
	queue_redraw()


func _draw() -> void:
	var aralik := yaricap * 2.4
	var bas := Vector2((size.x - aralik * TOPLAM) / 2 + aralik / 2, size.y / 2)
	for i in TOPLAM:
		var ilerleme := clampf(_gelen - i, 0.0, 1.0)
		if ilerleme < 0.1:  # çok küçük çokgen çizilemez
			continue
		# Gelirken biraz büyür, sonra normale döner.
		var olcek := ilerleme * (1.0 + 0.4 * sin(ilerleme * PI))
		var merkez := bas + Vector2(aralik * i, 0)
		_yildiz_ciz(merkez, yaricap * olcek, Tema.PEYNIR_SARISI if i < sayi else BOS)


func _yildiz_ciz(merkez: Vector2, r: float, renk: Color) -> void:
	var noktalar := PackedVector2Array()
	for k in 10:
		var aci := -PI / 2 + k * PI / 5
		noktalar.append(merkez + Vector2.from_angle(aci) * (r if k % 2 == 0 else r * 0.45))
	draw_colored_polygon(noktalar, renk)
	var cizgi := noktalar.duplicate()
	cizgi.append(noktalar[0])
	draw_polyline(cizgi, Tema.KONTUR, 1.0)
