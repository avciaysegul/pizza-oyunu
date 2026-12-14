extends "res://testler/temel_test.gd"
## Ekrandaki yerler (yumusak_hareket.gd): kurallardaki yere anında atlamaz, kayarak varır.

const Harita := preload("res://betikler/harita.gd")
const Bolum := preload("res://betikler/bolum.gd")
const YumusakHareket := preload("res://betikler/yumusak_hareket.gd")

const SAG := Vector2i.RIGHT


## Karenin ekrandaki ortası: oyundakiyle aynı, 32 piksellik kareler.
func _merkez(kare: Vector2i) -> Vector2:
	return Vector2(kare * 32) + Vector2(16, 16)


func _kur(metin: String, tarif := []) -> Array:
	var b := Harita.oku(metin, tarif)
	var y := YumusakHareket.new(_merkez)
	y.esitle(b)
	return [b, y]


func _hamle(b: Bolum, y, yon: Vector2i) -> void:
	var onceki := b.malzemeler.duplicate()
	b.hamle_yap(yon)
	y.hamleden_sonra(b, onceki, yon)


func test_asci_kayarak_yurur() -> void:
	var k := _kur("#######\n#@....#\n#D...F#\n#######")
	var b: Bolum = k[0]
	var y = k[1]
	_hamle(b, y, SAG)
	esit(y.asci, _merkez(Vector2i(1, 1)), "hamleden hemen sonra eski yerinde")
	y.ilerlet(b, 0.03)
	dogru(y.asci.x > _merkez(Vector2i(1, 1)).x and y.asci.x < _merkez(Vector2i(2, 1)).x, "yolun ortasında")
	for i in 10:
		y.ilerlet(b, 0.03)
	esit(y.asci, _merkez(Vector2i(2, 1)), "sonunda yeni karesinde")


func test_itilen_malzeme_eski_yerinden_kayar() -> void:
	var k := _kur("#######\n#@s...#\n#D...F#\n#######")
	var b: Bolum = k[0]
	var y = k[1]
	_hamle(b, y, SAG)
	esit(y.malzemeler.keys(), [Vector2i(3, 1)], "malzeme yeni karesiyle tutulur")
	esit(y.malzemeler[Vector2i(3, 1)], _merkez(Vector2i(2, 1)), "ama ekranda eski yerinde başlar")
	for i in 20:
		y.ilerlet(b, 0.03)
	esit(y.malzemeler[Vector2i(3, 1)], _merkez(Vector2i(3, 1)), "sonunda yeni karesinde")


func test_hamura_giren_malzeme_hamura_kadar_kayip_kaybolur() -> void:
	var k := _kur("#######\n#@sD..#\n#....F#\n#######", ["sos"])
	var b: Bolum = k[0]
	var y = k[1]
	_hamle(b, y, SAG)
	esit(b.hamurdakiler, ["sos"], "sos hamurda")
	esit(y.kaybolanlar.size(), 1, "giderken hâlâ çiziliyor")
	esit(y.kaybolanlar[0]["hedef"], _merkez(Vector2i(3, 1)), "hamura doğru")
	for i in 20:
		y.ilerlet(b, 0.03)
	esit(y.kaybolanlar.size(), 0, "vardı, kayboldu")


func test_esitle_her_seyi_yerine_koyar() -> void:
	var k := _kur("#######\n#@s...#\n#D...F#\n#######")
	var b: Bolum = k[0]
	var y = k[1]
	_hamle(b, y, SAG)
	b.geri_al()
	y.esitle(b)
	esit(y.asci, _merkez(Vector2i(1, 1)), "aşçı yerinde")
	esit(y.malzemeler, {Vector2i(2, 1): _merkez(Vector2i(2, 1))}, "malzeme yerinde")
	dogru(not y.ilerlet(b, 0.03), "hareket eden bir şey yok")
