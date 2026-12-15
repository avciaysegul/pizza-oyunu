extends RefCounted
## Dükkândaki ürünlerin renkli resimleri: rafta, dükkânın önünde göründükleri gibi. Her resim
## yaklaşık 44x44 birimlik bir alana sığar; m: resmin tabanının ortası (rafın üstü). t: geçen
## zaman (yanan ışıklar, dönen kelebek gibi küçük kıpırtılar için).

const Tema := preload("res://betikler/tema.gd")

const K := Color("2b1d16")  # kontur
const KIRMIZI := Color("c8102e")
const KREM := Color("fff8ec")
const ALTIN := Color("e8c45a")
const KOYU_ALTIN := Color("b8902e")
const AHSAP := Color("8a5a32")
const ACIK_AHSAP := Color("c99556")
const YESIL := Color("1f8a4c")
const PEMBE := Color("ff8ac0")
const PEYNIR := Color("ffd23f")
const HAMUR := Color("e0a04a")
const TEN := Color("f6c7a1")


static func ciz(c: CanvasItem, id: String, m: Vector2, t := 0.0) -> void:
	match id:
		# --- Dükkân için ---
		"tabure":
			for dx in [-11.0, 11.0]:
				_tabure(c, m + Vector2(dx, 0), Color("b5523c"))
		"usta":  # küçük taş fırın, içinde ateş
			var f := m + Vector2(0, -2)
			_kubbe(c, f, 20.0, Color("9b5a3c"))
			for i in 5:  # taşlar
				var a := PI + PI * (i + 0.5) / 5.0
				c.draw_arc(f, 16.0, a - 0.25, a + 0.25, 4, Color("7a4430"), 2.0)
			_kubbe(c, f, 10.0, Color("2b120a"))
			var alev := 0.8 + 0.2 * sin(t * 9.0)
			c.draw_colored_polygon(PackedVector2Array([f + Vector2(-7, 0), f + Vector2(-3, -9 * alev), f + Vector2(0, -4),
					f + Vector2(3, -10 * alev), f + Vector2(7, 0)]), Color("ff8c1a"))
			c.draw_colored_polygon(PackedVector2Array([f + Vector2(-4, 0), f + Vector2(0, -6 * alev), f + Vector2(4, 0)]), PEYNIR)
			c.draw_rect(Rect2(m + Vector2(-22, -3), Vector2(44, 3)), Color("7a4430"))
			c.draw_rect(Rect2(m + Vector2(-22, -3), Vector2(44, 3)), K, false, 1.0)
		"dorduncu":
			_tabure(c, m + Vector2(-6, 0), Color("2e6fb5"))
			_rozet_yazi(c, m + Vector2(12, -30), "+1", YESIL)
		"tabela":  # ışıklı küçük tabela
			var r := Rect2(m + Vector2(-21, -30), Vector2(42, 20))
			c.draw_line(m + Vector2(-14, 0), r.position + Vector2(7, 20), K, 1.5)
			c.draw_line(m + Vector2(14, 0), r.position + Vector2(35, 20), K, 1.5)
			c.draw_rect(r.grow(2), ALTIN)
			c.draw_rect(r, Color("1f5a33"))
			c.draw_rect(r.grow(2), K, false, 1.0)
			for i in 7:
				var yanik := (i + int(t * 4.0)) % 2 == 0
				for y in [r.position.y - 1, r.end.y + 1]:
					c.draw_circle(Vector2(r.position.x + 3 + i * 6, y), 1.4, Color("fff3b0") if yanik else Color("8a7a4a"))
			c.draw_string(Tema.LOGO_YAZISI, Vector2(r.position.x, r.position.y + 14), "PIZZA",
					HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 11, Color("f4d46a"))
		"kavanoz":  # cam bahşiş kavanozu, içinde bozuk paralar
			var r := Rect2(m + Vector2(-13, -32), Vector2(26, 32))
			for p in [Vector2(-6, -5), Vector2(3, -4), Vector2(8, -9), Vector2(-3, -11), Vector2(-8, -14), Vector2(4, -15),
					Vector2(0, -19), Vector2(-6, -22)]:
				c.draw_circle(m + p, 4.0, KOYU_ALTIN)
				c.draw_circle(m + p, 3.0, ALTIN)
			c.draw_rect(r, Color(0.78, 0.9, 0.95, 0.3))
			c.draw_rect(Rect2(r.position + Vector2(-2, -5), Vector2(30, 6)), Color("8a5a32"))  # kapak ağzı
			c.draw_rect(Rect2(r.position + Vector2(-2, -5), Vector2(30, 6)), K, false, 1.0)
			c.draw_polyline(PackedVector2Array([r.position, Vector2(r.position.x, r.end.y - 3),
					r.position + Vector2(3, r.size.y), r.end - Vector2(3, 0), Vector2(r.end.x, r.end.y - 3),
					Vector2(r.end.x, r.position.y)]), K, 1.5)
			c.draw_line(r.position + Vector2(4, 4), r.position + Vector2(4, 22), Color(1, 1, 1, 0.7), 2.0)  # parıltı
			var etiket := Rect2(r.position + Vector2(2, 10), Vector2(22, 9))
			c.draw_rect(etiket, KREM)
			c.draw_rect(etiket, K, false, 0.8)
			c.draw_string(Tema.baslik_yazisi(), etiket.position + Vector2(0, 7.5), TranslationServer.translate("BAHŞİŞ"),
					HORIZONTAL_ALIGNMENT_CENTER, etiket.size.x, 6, KIRMIZI)
		"cay":  # ocak üstünde çift demlik, yanında ince belli bardak
			var o := Rect2(m + Vector2(-16, -6), Vector2(24, 6))
			c.draw_rect(o, Color("5a5f66"))
			c.draw_rect(o, K, false, 1.0)
			_demlik(c, m + Vector2(-4, -6), 9.0, Color("d9d4cc"))
			_demlik(c, m + Vector2(-4, -20), 6.0, Color("d9d4cc"))
			for i in 2:  # buhar
				var y := fposmod(t * 10.0 + i * 6.0, 12.0)
				c.draw_arc(m + Vector2(-4 + i * 3, -32 - y), 2.0, PI, TAU, 5, Color(1, 1, 1, 0.7 * (1.0 - y / 12.0)), 1.0)
			_bardak(c, m + Vector2(14, 0))
		"defter":
			var r := Rect2(m + Vector2(-15, -32), Vector2(28, 32))
			c.draw_rect(Rect2(r.position + Vector2(3, 2), r.size), Color("e6dccb"))
			c.draw_rect(r, Color("7a1f2b"))
			c.draw_rect(r, K, false, 1.2)
			c.draw_rect(Rect2(r.position + Vector2(5, 8), Vector2(18, 8)), KREM)
			c.draw_rect(Rect2(r.position + Vector2(5, 8), Vector2(18, 8)), K, false, 0.8)
			for i in 2:
				c.draw_line(r.position + Vector2(8, 11 + i * 3), r.position + Vector2(20, 11 + i * 3), Color("a8916c"), 0.8)
			c.draw_colored_polygon(PackedVector2Array([r.position + Vector2(20, 32), r.position + Vector2(25, 32),
					r.position + Vector2(25, 40), r.position + Vector2(22.5, 37), r.position + Vector2(20, 40)]), PEYNIR)  # ayraç
		"kurek":
			_kurek(c, m, ALTIN, KOYU_ALTIN)
		# --- Vitrin süsleri ---
		"paspas":
			var r := Rect2(m + Vector2(-20, -7), Vector2(40, 7))
			c.draw_rect(r, KIRMIZI.darkened(0.1))
			c.draw_rect(r.grow(-1.5), KIRMIZI.lightened(0.15), false, 1.0)
			c.draw_rect(r, K, false, 1.0)
			for x in range(-17, 18, 4):
				c.draw_line(m + Vector2(x, 0), m + Vector2(x, 2), KIRMIZI.darkened(0.3), 1.0)
		"saksi":
			_saksi(c, m)
		"tente":
			for i in 5:
				var x := m.x - 20 + i * 8
				var renk: Color = [YESIL, KREM, KIRMIZI][i % 3]
				c.draw_rect(Rect2(x, m.y - 30, 8, 16), renk)
				c.draw_circle(Vector2(x + 4, m.y - 14), 4.0, renk)
			c.draw_rect(Rect2(m.x - 22, m.y - 33, 44, 4), YESIL.darkened(0.35))
			c.draw_line(m + Vector2(-20, -29), m + Vector2(-20, 0), K, 1.5)
			c.draw_line(m + Vector2(20, -29), m + Vector2(20, 0), K, 1.5)
		"fener":
			var renkler := [Color("ff6b6b"), PEYNIR, Color("6bd4ff"), Color("8be07a")]
			var onceki := Vector2.ZERO
			for i in 6:
				var x := m.x - 20 + i * 8
				var y := m.y - 30 + sin(i / 5.0 * PI) * 8
				if i > 0:
					c.draw_line(onceki, Vector2(x, y), K, 1.0)
				onceki = Vector2(x, y)
				var parla := 0.6 + 0.4 * sin(t * 3.0 + i)
				c.draw_circle(Vector2(x, y + 4), 4.5, Color(renkler[i % 4], 0.25 * parla))
				c.draw_circle(Vector2(x, y + 3.5), 2.4, renkler[i % 4])
			c.draw_line(m + Vector2(-22, -30), m + Vector2(-22, 0), AHSAP, 2.0)
			c.draw_line(m + Vector2(22, -30), m + Vector2(22, 0), AHSAP, 2.0)
		"pano":
			var sol := m + Vector2(-13, 0)
			var sag := m + Vector2(13, 0)
			var tepe := m + Vector2(0, -36)
			c.draw_colored_polygon(PackedVector2Array([tepe + Vector2(-5, 0), tepe + Vector2(5, 0), sag, sol]), Color("3b2a20"))
			c.draw_colored_polygon(PackedVector2Array([tepe + Vector2(-3, 4), tepe + Vector2(3, 4), sag + Vector2(-3, -5),
					sol + Vector2(3, -5)]), Color("2f3b33"))
			c.draw_string(Tema.baslik_yazisi(), m + Vector2(-12, -14), "PIZZA", HORIZONTAL_ALIGNMENT_CENTER, 24, 6, KREM)
			c.draw_line(m + Vector2(-6, -10), m + Vector2(6, -10), PEYNIR, 1.0)
		"bisiklet":
			_bisiklet(c, m)
		"sarimsak":
			c.draw_line(m + Vector2(0, -38), m + Vector2(0, -4), Color("c9a86a"), 2.0)
			for i in 6:
				var p := m + Vector2(-3.5 if i % 2 == 0 else 3.5, -32 + i * 5.2)
				c.draw_circle(p, 4.4, Color("f5efe0"))
				c.draw_arc(p, 4.4, 0, TAU, 12, K, 0.9)
				c.draw_line(p + Vector2(0, -3.5), p + Vector2(0, 3.5), Color("d9c9a8"), 0.8)
		"can":
			var tepe := m + Vector2(0, -34)
			var sallan := sin(t * 2.0) * 0.12
			c.draw_line(tepe + Vector2(0, -4), tepe, K, 1.5)
			c.draw_set_transform(tepe, sallan, Vector2(1.6, 1.6))
			var can := PackedVector2Array([Vector2(-2.5, 0), Vector2(2.5, 0), Vector2(4, 6), Vector2(6.5, 10), Vector2(-6.5, 10),
					Vector2(-4, 6)])
			c.draw_colored_polygon(can, ALTIN)
			c.draw_polyline(can + PackedVector2Array([can[0]]), K, 0.8)
			c.draw_line(Vector2(-1.5, 2), Vector2(-2.8, 8), Color(1, 1, 1, 0.6), 1.0)
			c.draw_circle(Vector2(0, 11.5), 1.6, K)
			c.draw_set_transform(Vector2.ZERO)
		# --- Kaldırım ---
		"cicek":
			var r := Rect2(m + Vector2(-20, -9), Vector2(40, 9))
			var renkler := [Color("e2384d"), PEYNIR, PEMBE, KREM]
			for i in 8:
				var x := r.position.x + 3 + i * 4.8
				c.draw_circle(Vector2(x, r.position.y - 2), 3.6, Color("2e6b34"))
				c.draw_circle(Vector2(x + 1, r.position.y - 6 - (i % 3) * 1.5), 2.6, renkler[i % 4])
			c.draw_rect(r, AHSAP)
			c.draw_rect(r, K, false, 1.0)
		"neon":
			var yanik := fposmod(t, 3.0) > 0.25
			var r := Rect2(m + Vector2(-18, -36), Vector2(36, 32))
			c.draw_rect(r, Color("2b1d16"))
			var dilim := PackedVector2Array([r.position + Vector2(5, 6), r.position + Vector2(31, 6), r.position + Vector2(18, 28)])
			if yanik:
				c.draw_colored_polygon(dilim, Color(1.0, 0.37, 0.64, 0.2))
			c.draw_polyline(dilim + PackedVector2Array([dilim[0]]), Color("ff5fa2") if yanik else Color("7a3a55"), 2.0)
			c.draw_line(r.position + Vector2(5, 9), r.position + Vector2(31, 9), PEYNIR if yanik else Color("7a6a3a"), 2.0)
			c.draw_line(m + Vector2(-6, -4), m + Vector2(-6, 0), K, 1.5)
			c.draw_line(m + Vector2(6, -4), m + Vector2(6, 0), K, 1.5)
		"masa":
			for yon in [-1.0, 1.0]:
				var s := m + Vector2(15 * yon, 0)
				c.draw_line(s + Vector2(-3, 0), s + Vector2(-3, -8), AHSAP.darkened(0.4), 1.5)
				c.draw_line(s + Vector2(3, 0), s + Vector2(3, -8), AHSAP.darkened(0.4), 1.5)
				c.draw_rect(Rect2(s + Vector2(-4, -9), Vector2(8, 2)), AHSAP.darkened(0.4))
				c.draw_line(s + Vector2(4 * yon, -9), s + Vector2(4 * yon, -16), AHSAP.darkened(0.4), 1.5)
			c.draw_line(m, m + Vector2(0, -40), Color("cfcfcf"), 1.5)
			c.draw_rect(Rect2(m + Vector2(-9, -13), Vector2(18, 2.5)), KREM)
			c.draw_rect(Rect2(m + Vector2(-9, -13), Vector2(18, 2.5)), K, false, 0.8)
			c.draw_line(m + Vector2(0, -11), m, K, 1.5)
			var sem := PackedVector2Array([m + Vector2(-22, -32), m + Vector2(0, -42), m + Vector2(22, -32)])
			for i in 4:
				var a := sem[0].lerp(sem[2], i / 4.0)
				var b := sem[0].lerp(sem[2], (i + 1) / 4.0)
				c.draw_colored_polygon(PackedVector2Array([sem[1], a, b]), KIRMIZI if i % 2 == 0 else KREM)
			c.draw_polyline(sem + PackedVector2Array([sem[0]]), K, 1.0)
		"vespa":
			_vespa(c, m)
		"lamba":
			var tepe := m + Vector2(0, -40)
			c.draw_circle(tepe + Vector2(6, 6), 10.0, Color(1.0, 0.85, 0.45, 0.25 + 0.05 * sin(t * 7.0)))
			c.draw_rect(Rect2(m.x - 1.5, tepe.y, 3, 40), K)
			c.draw_rect(Rect2(m.x - 4, m.y - 4, 8, 4), K)
			c.draw_arc(tepe + Vector2(3, 0), 3.0, PI, TAU, 6, K, 1.5)
			var f := PackedVector2Array([tepe + Vector2(2, 2), tepe + Vector2(10, 2), tepe + Vector2(9, 10), tepe + Vector2(3, 10)])
			c.draw_colored_polygon(f, Color("ffe08a"))
			c.draw_polyline(f + PackedVector2Array([f[0]]), K, 1.2)
			c.draw_rect(Rect2(tepe + Vector2(1, 0), Vector2(10, 2.5)), K)
		"saat":
			var o := m + Vector2(0, -18)
			c.draw_circle(o, 15.0, K)
			c.draw_circle(o, 13.0, KREM)
			for i in 12:
				var a := TAU * i / 12.0
				c.draw_line(o + Vector2.from_angle(a) * 10.5, o + Vector2.from_angle(a) * 12.0, K, 1.0)
			var zaman := Time.get_time_dict_from_system()
			var dk: float = zaman["minute"]
			var sa: float = fmod(zaman["hour"], 12.0) + dk / 60.0
			c.draw_line(o, o + Vector2.from_angle(TAU * sa / 12.0 - PI / 2) * 6.5, K, 2.0)
			c.draw_line(o, o + Vector2.from_angle(TAU * dk / 60.0 - PI / 2) * 10.0, K, 1.3)
			c.draw_circle(o, 1.5, KIRMIZI)
		"bayrak":
			c.draw_line(m + Vector2(-14, 0), m + Vector2(-14, -42), K, 2.0)
			c.draw_circle(m + Vector2(-14, -43), 2.0, ALTIN)
			var renkler := [YESIL, KREM, KIRMIZI]
			for i in 3:
				var x := m.x - 13 + i * 10
				var d := sin(t * 3.0 + i) * 1.5
				c.draw_colored_polygon(PackedVector2Array([Vector2(x, m.y - 40 + d * 0.3 * i), Vector2(x + 10, m.y - 40 + d * 0.3 * (i + 1)),
						Vector2(x + 10, m.y - 22 + d * 0.3 * (i + 1)), Vector2(x, m.y - 22 + d * 0.3 * i)]), renkler[i])
			c.draw_rect(Rect2(m.x - 13, m.y - 40, 30, 18), K, false, 1.0)
		"guvercin":
			var bas_in := fposmod(t * 1.3, 3.0) < 0.35
			var g := PackedVector2Array([m + Vector2(-16, -10), m + Vector2(-4, -20), m + Vector2(10, -16), m + Vector2(9, -5),
					m + Vector2(-6, -3)])
			c.draw_colored_polygon(g, Color("8d95a8"))
			c.draw_polyline(g + PackedVector2Array([g[0]]), K, 1.2)
			c.draw_line(m + Vector2(-4, -12), m + Vector2(5, -10), Color("6b7284"), 2.5)
			var bas := m + Vector2(11, -20 + (6.0 if bas_in else 0.0))
			c.draw_circle(bas, 5.0, Color("7d8598"))
			c.draw_arc(bas, 5.0, 0, TAU, 12, K, 1.0)
			c.draw_circle(bas + Vector2(1.5, -1), 1.0, K)
			c.draw_line(bas + Vector2(4.5, 0.5), bas + Vector2(8, 1.5), Color("e0a04a"), 2.0)
			c.draw_line(bas + Vector2(-3, 3), bas + Vector2(3, 3), Color("6fbf8a"), 1.5)  # boynundaki yeşil
			c.draw_line(m + Vector2(-2, -3), m + Vector2(-2, 0), Color("e07a5f"), 1.5)
			c.draw_line(m + Vector2(3, -4), m + Vector2(3, 0), Color("e07a5f"), 1.5)
		# --- Aşçı ---
		"fular":
			var f := PackedVector2Array([m + Vector2(-16, -28), m + Vector2(16, -28), m + Vector2(0, -4)])
			c.draw_colored_polygon(f, YESIL)
			c.draw_polyline(f + PackedVector2Array([f[0]]), K, 1.2)
			c.draw_circle(m + Vector2(0, -27), 5.0, YESIL.darkened(0.15))
			c.draw_arc(m + Vector2(0, -27), 5.0, 0, TAU, 12, K, 1.2)
			for p in [Vector2(-6, -22), Vector2(5, -20), Vector2(0, -14)]:
				c.draw_circle(m + p, 1.4, KREM)
		"biyik":
			var b := Color("5a3320")
			var biyik := PackedVector2Array([m + Vector2(0, -16), m + Vector2(-8, -20), m + Vector2(-15, -18), m + Vector2(-17, -13),
					m + Vector2(-9, -12), m + Vector2(0, -14), m + Vector2(9, -12), m + Vector2(17, -13), m + Vector2(15, -18),
					m + Vector2(8, -20)])
			c.draw_colored_polygon(biyik, b)
			for yon in [-1.0, 1.0]:
				c.draw_arc(m + Vector2(20 * yon, -18), 4.0, PI * 0.5 if yon > 0 else 0.0, PI * 2.0 if yon > 0 else PI * 1.5,
						10, b, 3.0)
		"onluk":
			var o := PackedVector2Array([m + Vector2(-8, -38), m + Vector2(8, -38), m + Vector2(8, -30), m + Vector2(14, -26),
					m + Vector2(12, 0), m + Vector2(-12, 0), m + Vector2(-14, -26), m + Vector2(-8, -30)])
			c.draw_colored_polygon(o, KIRMIZI)
			c.draw_polyline(o + PackedVector2Array([o[0]]), K, 1.2)
			c.draw_arc(m + Vector2(0, -40), 7.0, PI, TAU, 8, K, 1.2)  # boyun bağı
			c.draw_circle(m + Vector2(0, -15), 7.0, HAMUR)
			c.draw_circle(m + Vector2(0, -15), 5.5, PEYNIR)
			for p in [Vector2(-2, -17), Vector2(2.5, -14), Vector2(-1.5, -12)]:
				c.draw_circle(m + p, 1.4, KIRMIZI)
		"sapka":
			_asci_sapkasi(c, m, Color("f2d36a"), KOYU_ALTIN)
		"gozluk":
			for x in [-9.0, 9.0]:
				c.draw_circle(m + Vector2(x, -16), 7.0, Color(0.8, 0.92, 1.0, 0.5))
				c.draw_arc(m + Vector2(x, -16), 7.0, 0, TAU, 18, K, 2.2)
				c.draw_line(m + Vector2(x - 3, -19), m + Vector2(x - 1, -21), Color(1, 1, 1, 0.8), 1.2)
			c.draw_arc(m + Vector2(0, -15), 3.0, PI * 1.15, PI * 1.85, 6, K, 2.0)
			c.draw_line(m + Vector2(-16, -17), m + Vector2(-21, -20), K, 1.8)
			c.draw_line(m + Vector2(16, -17), m + Vector2(21, -20), K, 1.8)
		"rozet":
			c.draw_colored_polygon(PackedVector2Array([m + Vector2(-8, -10), m + Vector2(-3, -10), m + Vector2(-6, 0),
					m + Vector2(-9, -3)]), KIRMIZI)
			c.draw_colored_polygon(PackedVector2Array([m + Vector2(3, -10), m + Vector2(8, -10), m + Vector2(9, -3),
					m + Vector2(6, 0)]), KIRMIZI)
			var y := PackedVector2Array()
			for i in 10:
				y.append(m + Vector2(0, -22) + Vector2.from_angle(-PI / 2 + PI * i / 5.0) * (14.0 if i % 2 == 0 else 6.0))
			c.draw_colored_polygon(y, ALTIN)
			c.draw_polyline(y + PackedVector2Array([y[0]]), K, 1.2)
			c.draw_circle(m + Vector2(0, -22), 3.0, Color("fff3b0"))
		"elde_kurek":
			_kurek(c, m, ACIK_AHSAP, AHSAP)
		"dilim":
			var d := PackedVector2Array([m + Vector2(-15, -34), m + Vector2(15, -34), m + Vector2(0, -2)])
			c.draw_colored_polygon(d, PEYNIR)
			c.draw_rect(Rect2(m + Vector2(-16, -38), Vector2(32, 6)), HAMUR)
			for p in [Vector2(-6, -27), Vector2(5, -26), Vector2(-1, -17)]:
				c.draw_circle(m + p, 3.2, KIRMIZI)
			c.draw_circle(m + Vector2(4, -19), 1.6, Color("2e8b3a"))
			c.draw_polyline(PackedVector2Array([m + Vector2(-16, -38), m + Vector2(16, -38), m + Vector2(16, -33), m + Vector2(0, -2),
					m + Vector2(-16, -33), m + Vector2(-16, -38)]), K, 1.3)
			c.draw_line(m + Vector2(-2, -6), m + Vector2(-2, 0), PEYNIR, 2.0)  # sarkan peynir
		# --- Ödüller ---
		"kupa_bronz":
			kupa(c, m, Color("c27a3a"))
		"kupa_gumus":
			kupa(c, m, Color("c9d1d8"))
		"kupa_altin":
			kupa(c, m, ALTIN)
		"diploma":
			diploma(c, m + Vector2(0, -20), 1.0)
		# --- Kedi ---
		"tasma":
			c.draw_arc(m + Vector2(0, -20), 13.0, 0, TAU, 24, K, 6.0)
			c.draw_arc(m + Vector2(0, -20), 13.0, 0, TAU, 24, KIRMIZI, 4.0)
			c.draw_circle(m + Vector2(0, -6), 4.5, K)
			c.draw_circle(m + Vector2(0, -6), 3.6, ALTIN)
			c.draw_line(m + Vector2(-3, -5.5), m + Vector2(3, -5.5), K, 1.0)
		"yumak":
			c.draw_polyline(PackedVector2Array([m + Vector2(-6, -3), m + Vector2(-12, -1), m + Vector2(-16, -5), m + Vector2(-21, -1)]),
					PEMBE.darkened(0.15), 1.2)
			c.draw_circle(m + Vector2(4, -12), 12.0, PEMBE)
			for a in [Vector2(-3, -12), Vector2(8, -14), Vector2(3, -6)]:
				c.draw_arc(m + a, 7.0, 0.0, 2.2, 8, PEMBE.darkened(0.25), 1.2)
			c.draw_arc(m + Vector2(4, -12), 12.0, 0, TAU, 24, K, 1.3)
		"mama":
			var kap := PackedVector2Array([m + Vector2(-16, -12), m + Vector2(16, -12), m + Vector2(12, 0), m + Vector2(-12, 0)])
			for p in [Vector2(-9, -14), Vector2(-4, -16), Vector2(2, -15), Vector2(8, -14), Vector2(-1, -13), Vector2(5, -17)]:
				c.draw_circle(m + p, 2.8, Color("b5713a"))
			c.draw_colored_polygon(kap, Color("4a8fd6"))
			c.draw_polyline(kap + PackedVector2Array([kap[0]]), K, 1.2)
			c.draw_line(m + Vector2(-14, -9), m + Vector2(14, -9), Color("8fc8ff"), 1.5)
			_balik_sekli(c, m + Vector2(0, -5), 0.6, KREM)
		"yatak":
			c.draw_colored_polygon(_elips(m + Vector2(0, -10), Vector2(20, 7), 0, TAU), Color("a8743f"))
			c.draw_colored_polygon(_elips(m + Vector2(0, -10), Vector2(17, 5), 0, TAU), KIRMIZI)
			var on := _elips(m + Vector2(0, -10), Vector2(20, 7), 0, PI)
			var govde := PackedVector2Array([m + Vector2(20, -10)])
			for p in on:
				govde.append(p + Vector2(0, 8))
			govde.append(m + Vector2(-20, -10))
			c.draw_colored_polygon(govde, ACIK_AHSAP)
			for x in range(-16, 18, 5):
				c.draw_line(m + Vector2(x, -9), m + Vector2(x - 1, -1 - absf(x) * 0.15), AHSAP, 1.0)
			c.draw_polyline(govde, K, 1.2)
			c.draw_polyline(on, Color("e2b77a"), 1.5)
		"fiyonk":
			var p := Color("ff6fae")
			for yon in [-1.0, 1.0]:
				var kanat := PackedVector2Array([m + Vector2(0, -16), m + Vector2(16 * yon, -26), m + Vector2(16 * yon, -6)])
				c.draw_colored_polygon(kanat, p)
				c.draw_polyline(kanat + PackedVector2Array([kanat[0]]), K, 1.3)
				c.draw_line(m + Vector2(2 * yon, -14), m + Vector2(8 * yon, -2), p.darkened(0.1), 3.0)  # sarkan uçlar
			c.draw_circle(m + Vector2(0, -16), 4.5, p.darkened(0.15))
			c.draw_arc(m + Vector2(0, -16), 4.5, 0, TAU, 12, K, 1.3)
		"balik":
			_balik_sekli(c, m + Vector2(0, -10), 1.6, Color("6bd4ff"))
		"kelebek":
			var o := m + Vector2(sin(t * 1.3) * 4.0, -20 + sin(t * 2.6) * 3.0)
			var cirp := 0.4 + 0.6 * absf(sin(t * 10.0))
			for yon in [-1.0, 1.0]:
				c.draw_set_transform(o, 0.0, Vector2(cirp * yon * 2.0, 2.0))
				c.draw_colored_polygon(PackedVector2Array([Vector2.ZERO, Vector2(5, -6), Vector2(7, -1), Vector2(0, 1)]), Color("ffb347"))
				c.draw_colored_polygon(PackedVector2Array([Vector2.ZERO, Vector2(5, 1), Vector2(3, 5)]), Color("ff7f50"))
			c.draw_set_transform(Vector2.ZERO)
			c.draw_line(o + Vector2(0, -5), o + Vector2(0, 5), K, 1.5)
			c.draw_line(o + Vector2(0, -5), o + Vector2(-2, -9), K, 0.8)
			c.draw_line(o + Vector2(0, -5), o + Vector2(2, -9), K, 0.8)


# --- Yardımcılar ---

static func _elips(m: Vector2, r: Vector2, a0: float, a1: float) -> PackedVector2Array:
	var p := PackedVector2Array()
	for i in 17:
		p.append(m + Vector2.from_angle(lerpf(a0, a1, i / 16.0)) * r)
	return p


static func _kubbe(c: CanvasItem, taban: Vector2, r: float, renk: Color) -> void:
	var p := PackedVector2Array([taban + Vector2(-r, 0)])
	for i in 13:
		p.append(taban + Vector2.from_angle(PI + PI * i / 12.0) * r)
	c.draw_colored_polygon(p, renk)
	c.draw_polyline(p + PackedVector2Array([p[0]]), K, 1.2)


static func _tabure(c: CanvasItem, taban: Vector2, minder: Color) -> void:
	for dx in [-6.0, 6.0]:
		c.draw_line(taban + Vector2(dx, 0), taban + Vector2(dx * 0.6, -22), AHSAP, 2.5)
	c.draw_line(taban + Vector2(-5, -8), taban + Vector2(5, -8), AHSAP, 1.5)
	c.draw_colored_polygon(_elips(taban + Vector2(0, -24), Vector2(9, 3.5), 0, TAU), minder)
	c.draw_polyline(_elips(taban + Vector2(0, -24), Vector2(9, 3.5), 0, TAU), K, 1.0)
	c.draw_rect(Rect2(taban + Vector2(-9, -24), Vector2(18, 3)), minder.darkened(0.2))


static func _rozet_yazi(c: CanvasItem, m: Vector2, yazi: String, renk: Color) -> void:
	c.draw_circle(m, 8.0, renk)
	c.draw_arc(m, 8.0, 0, TAU, 16, K, 1.0)
	c.draw_string(Tema.baslik_yazisi(), m + Vector2(-8, 3.5), yazi, HORIZONTAL_ALIGNMENT_CENTER, 16, 9, KREM)


static func _demlik(c: CanvasItem, taban: Vector2, r: float, renk: Color) -> void:
	c.draw_colored_polygon(_elips(taban + Vector2(0, -r * 0.6), Vector2(r, r * 0.65), PI, TAU), renk)
	c.draw_rect(Rect2(taban + Vector2(-r, -r * 0.6), Vector2(r * 2, r * 0.6)), renk)
	c.draw_polyline(PackedVector2Array([taban + Vector2(-r, 0), taban + Vector2(-r, -r * 0.6)]) + _elips(taban + Vector2(0, -r * 0.6),
			Vector2(r, r * 0.65), PI, TAU) + PackedVector2Array([taban + Vector2(r, 0), taban + Vector2(-r, 0)]), K, 1.0)
	c.draw_line(taban + Vector2(r, -r * 0.4), taban + Vector2(r + 4, -r * 0.9), K, 1.5)  # emzik
	c.draw_circle(taban + Vector2(0, -r * 1.3), 1.5, K)


static func _bardak(c: CanvasItem, taban: Vector2) -> void:
	var b := PackedVector2Array([taban + Vector2(-4, -14), taban + Vector2(4, -14), taban + Vector2(2, -7), taban + Vector2(3.5, 0),
			taban + Vector2(-3.5, 0), taban + Vector2(-2, -7)])
	c.draw_colored_polygon(b, Color("b3261e"))
	c.draw_colored_polygon(PackedVector2Array([taban + Vector2(-4, -14), taban + Vector2(4, -14), taban + Vector2(3.6, -12),
			taban + Vector2(-3.6, -12)]), Color(1, 1, 1, 0.5))
	c.draw_polyline(b + PackedVector2Array([b[0]]), K, 1.0)
	c.draw_colored_polygon(_elips(taban + Vector2(0, 0.5), Vector2(7, 2), 0, TAU), Color("e8c45a"))  # tabak


static func _kurek(c: CanvasItem, m: Vector2, renk: Color, koyu: Color) -> void:
	c.draw_line(m + Vector2(-14, -2), m + Vector2(2, -18), koyu, 4.0)
	c.draw_line(m + Vector2(-14, -2), m + Vector2(2, -18), renk, 2.4)
	var ag := PackedVector2Array([m + Vector2(0, -20), m + Vector2(10, -38), m + Vector2(20, -34), m + Vector2(16, -16)])
	c.draw_colored_polygon(ag, renk)
	c.draw_polyline(ag + PackedVector2Array([ag[0]]), K, 1.3)
	c.draw_line(m + Vector2(8, -32), m + Vector2(14, -22), Color(1, 1, 1, 0.5), 1.5)


static func _saksi(c: CanvasItem, taban: Vector2) -> void:
	var s := PackedVector2Array([taban + Vector2(-11, -16), taban + Vector2(11, -16), taban + Vector2(8, 0), taban + Vector2(-8, 0)])
	for p in [Vector2(-8, -22), Vector2(8, -22), Vector2(0, -28), Vector2(-4, -20), Vector2(5, -19)]:
		c.draw_circle(taban + p, 5.0, Color("2e6b34"))
	for p in [Vector2(-6, -27), Vector2(4, -31), Vector2(9, -25), Vector2(-1, -23)]:
		c.draw_circle(taban + p, 3.0, Color("e2384d"))
		c.draw_circle(taban + p, 1.0, PEYNIR)
	c.draw_colored_polygon(s, Color("c0623e"))
	c.draw_rect(Rect2(taban + Vector2(-12, -18), Vector2(24, 4)), Color("a9502f"))
	c.draw_polyline(s + PackedVector2Array([s[0]]), K, 1.0)


static func _bisiklet(c: CanvasItem, taban: Vector2) -> void:
	var arka := taban + Vector2(-13, -8)
	var on := taban + Vector2(13, -8)
	for teker in [arka, on]:
		c.draw_arc(teker, 8.0, 0, TAU, 20, K, 2.0)
		c.draw_circle(teker, 1.4, K)
	var sele := taban + Vector2(-6, -22)
	var gidon := taban + Vector2(9, -24)
	var pedal := taban + Vector2(-1, -8)
	c.draw_polyline(PackedVector2Array([arka, sele, pedal, arka]), KIRMIZI, 2.0)
	c.draw_polyline(PackedVector2Array([sele + Vector2(2, 4), gidon + Vector2(-1, 5), on]), KIRMIZI, 2.0)
	c.draw_line(pedal, gidon + Vector2(-1, 5), KIRMIZI, 2.0)
	c.draw_line(gidon, gidon + Vector2(5, -1), K, 2.0)
	c.draw_rect(Rect2(sele + Vector2(-4, -2), Vector2(8, 2.5)), K)
	var sepet := Rect2(on + Vector2(-3, -24), Vector2(12, 8))  # ön sepet, içinde pizza kutusu
	c.draw_rect(Rect2(sepet.position + Vector2(1, -4), Vector2(10, 4)), KREM)
	c.draw_rect(Rect2(sepet.position + Vector2(1, -4), Vector2(10, 4)), K, false, 0.8)
	c.draw_rect(sepet, ACIK_AHSAP)
	c.draw_rect(sepet, K, false, 1.0)


static func _vespa(c: CanvasItem, taban: Vector2) -> void:
	for teker in [taban + Vector2(-14, -6), taban + Vector2(15, -6)]:
		c.draw_circle(teker, 6.0, K)
		c.draw_circle(teker, 2.8, Color("9a9a9a"))
	var govde := PackedVector2Array([taban + Vector2(-21, -9), taban + Vector2(-19, -19), taban + Vector2(-4, -20),
			taban + Vector2(-2, -11), taban + Vector2(8, -11), taban + Vector2(13, -31), taban + Vector2(18, -31),
			taban + Vector2(19, -10)])
	c.draw_colored_polygon(govde, KIRMIZI)
	c.draw_polyline(govde + PackedVector2Array([govde[0]]), K, 1.2)
	c.draw_rect(Rect2(taban + Vector2(-18, -24), Vector2(13, 4)), Color("5a3320"))
	c.draw_line(taban + Vector2(10, -33), taban + Vector2(22, -33), K, 2.0)
	c.draw_circle(taban + Vector2(19, -26), 2.4, Color("fff3b0"))
	c.draw_line(taban + Vector2(-18, -16), taban + Vector2(-8, -16), Color(1, 1, 1, 0.45), 1.5)


static func _asci_sapkasi(c: CanvasItem, taban: Vector2, renk: Color, koyu: Color) -> void:
	for p in [Vector2(-9, -28), Vector2(0, -32), Vector2(9, -28)]:
		c.draw_circle(taban + p, 9.0, renk)
		c.draw_arc(taban + p, 9.0, PI * 0.9, PI * 2.1, 12, K, 1.3)
	c.draw_rect(Rect2(taban + Vector2(-13, -24), Vector2(26, 12)), renk)
	c.draw_rect(Rect2(taban + Vector2(-14, -12), Vector2(28, 9)), koyu)
	c.draw_rect(Rect2(taban + Vector2(-14, -12), Vector2(28, 9)), K, false, 1.2)
	c.draw_line(taban + Vector2(-13, -24), taban + Vector2(-13, -12), K, 1.3)
	c.draw_line(taban + Vector2(13, -24), taban + Vector2(13, -12), K, 1.3)
	c.draw_line(taban + Vector2(-6, -27), taban + Vector2(-4, -17), Color(1, 1, 1, 0.6), 1.5)


static func _balik_sekli(c: CanvasItem, m: Vector2, o: float, renk: Color) -> void:
	var g := PackedVector2Array([m + Vector2(-8, 0) * o, m + Vector2(-1, -5) * o, m + Vector2(6, -1.5) * o, m + Vector2(10, -5) * o,
			m + Vector2(10, 5) * o, m + Vector2(6, 1.5) * o, m + Vector2(-1, 5) * o])
	c.draw_colored_polygon(g, renk)
	c.draw_polyline(g + PackedVector2Array([g[0]]), K, 1.0)
	c.draw_circle(m + Vector2(-4.5, -0.8) * o, 0.9 * o, K)


## Kulplu kupa, tahta kaidesinde; m: kaidenin altının ortası. Menüdeki rafta küçültülerek de çizilir.
static func kupa(c: CanvasItem, m: Vector2, renk: Color) -> void:
	var koyu := renk.darkened(0.3)
	c.draw_rect(Rect2(m + Vector2(-11, -7), Vector2(22, 7)), AHSAP)
	c.draw_rect(Rect2(m + Vector2(-11, -7), Vector2(22, 7)), K, false, 1.0)
	c.draw_rect(Rect2(m + Vector2(-3, -14), Vector2(6, 7)), koyu)
	var govde := PackedVector2Array([m + Vector2(-13, -38), m + Vector2(13, -38), m + Vector2(10, -24),
			m + Vector2(4, -15), m + Vector2(-4, -15), m + Vector2(-10, -24)])
	for yan in [-1.0, 1.0]:  # kulplar
		c.draw_arc(m + Vector2(13.0 * yan, -31), 5.5, -PI / 2 if yan > 0 else PI / 2, PI / 2 if yan > 0 else PI * 1.5,
				8, K, 3.6)
		c.draw_arc(m + Vector2(13.0 * yan, -31), 5.5, -PI / 2 if yan > 0 else PI / 2, PI / 2 if yan > 0 else PI * 1.5,
				8, renk, 2.0)
	c.draw_colored_polygon(govde, renk)
	c.draw_line(m + Vector2(-7, -34), m + Vector2(-5, -22), renk.lightened(0.45), 2.0)  # parıltı
	c.draw_polyline(govde + PackedVector2Array([govde[0]]), K, 1.2)
	c.draw_line(m + Vector2(-13, -38), m + Vector2(13, -38), koyu, 1.5)


## Çerçeveli diploma; m: çerçevenin ortası, o: ölçek.
static func diploma(c: CanvasItem, m: Vector2, o: float) -> void:
	var cerceve := Rect2(m - Vector2(18, 14) * o, Vector2(36, 28) * o)
	c.draw_rect(cerceve, ACIK_AHSAP)
	c.draw_rect(cerceve.grow(-3 * o), KREM)
	c.draw_rect(cerceve, K, false, 1.0)
	for i in 3:  # yazı satırları
		var y := m.y + (-7 + i * 4) * o
		c.draw_line(Vector2(m.x - (11 - i * 2) * o, y), Vector2(m.x + (11 - i * 2) * o, y), K.lightened(0.5), 1.0)
	c.draw_circle(m + Vector2(9, 7) * o, 4.0 * o, KIRMIZI)  # mühür
	c.draw_line(m + Vector2(7, 10) * o, m + Vector2(6, 14) * o, KIRMIZI, 1.5 * o)
	c.draw_line(m + Vector2(11, 10) * o, m + Vector2(12, 14) * o, KIRMIZI, 1.5 * o)
