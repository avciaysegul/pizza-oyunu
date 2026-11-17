extends Node2D
## İlk deneme sahnesi: damalı mutfak zemini, duvarlar ve ok tuşları / WASD ile yürüyen aşçı.
## Çizimler hazır olunca buradaki renkli kareler sprite'larla değişecek.

const Izgara := preload("res://betikler/izgara.gd")

const KARE := 32
const GENISLIK := 15
const YUKSEKLIK := 8
const YONLER := {
	KEY_UP: Vector2i.UP, KEY_W: Vector2i.UP,
	KEY_DOWN: Vector2i.DOWN, KEY_S: Vector2i.DOWN,
	KEY_LEFT: Vector2i.LEFT, KEY_A: Vector2i.LEFT,
	KEY_RIGHT: Vector2i.RIGHT, KEY_D: Vector2i.RIGHT,
}

var izgara := Izgara.new(GENISLIK, YUKSEKLIK)
var asci := Vector2i(1, 1)


func _ready() -> void:
	position = Vector2(0, 7)
	for x in GENISLIK:
		izgara.duvar_ekle(Vector2i(x, 0))
		izgara.duvar_ekle(Vector2i(x, YUKSEKLIK - 1))
	for y in YUKSEKLIK:
		izgara.duvar_ekle(Vector2i(0, y))
		izgara.duvar_ekle(Vector2i(GENISLIK - 1, y))
	for kare in [Vector2i(5, 2), Vector2i(5, 3), Vector2i(9, 4), Vector2i(9, 5)]:
		izgara.duvar_ekle(kare)


func _unhandled_input(olay: InputEvent) -> void:
	if olay is InputEventKey and olay.pressed and not olay.echo:
		var yon = YONLER.get(olay.physical_keycode)
		if yon != null:
			asci = izgara.hareket_et(asci, yon)
			queue_redraw()


func _draw() -> void:
	for x in GENISLIK:
		for y in YUKSEKLIK:
			var kare := Vector2i(x, y)
			var renk: Color
			if izgara.duvar_mi(kare):
				renk = Color("4a3428")
			elif (x + y) % 2 == 0:
				renk = Color("c8102e")
			else:
				renk = Color("f5f0e6")
			draw_rect(Rect2(Vector2(kare * KARE), Vector2(KARE, KARE)), renk)
	draw_circle(Vector2(asci * KARE) + Vector2(KARE, KARE) / 2, KARE * 0.4, Color("ffd23f"))
