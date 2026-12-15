extends Control
## Sipariş tahtasının arkasında, dükkânın büyük penceresinden görünen cadde. Gökyüzü, güneş ya da ay,
## karşıdaki binaların pencereleri ve sokak lambaları oyuncunun bilgisayarındaki saate göre kendiliğinden
## değişir: sabah gün doğar, öğlen gök mavidir, akşam gün batar, gece lambalar ve pencereler yanar.
## Karşı kaldırımdan saate uygun biri geçer (sabah simitçi, akşam köpeğini gezdiren...).
## Ayarlanacak bir şey yoktur. Pencere tahtadaki müşterilerin arkasında, PENCERE dikdörtgeninde durur.

const Tema := preload("res://betikler/tema.gd")

const PENCERE := Rect2(10, 36, 460, 168)  # alt kenarı tezgâhın arkasında kalır
## Günün anları: saat, göğün tepesi, ufku ve karanlık (0 gündüz, 1 gece). Aradaki saatler karışır.
const ANLAR := [
	[0.0, Color("0e1630"), Color("1d2a4f"), 1.0],
	[5.0, Color("172040"), Color("343a66"), 0.9],
	[6.5, Color("6f86c9"), Color("f6b98a"), 0.35],
	[8.0, Color("8fc0ec"), Color("ffdcb0"), 0.0],
	[10.5, Color("6fb3e8"), Color("cfe8f5"), 0.0],
	[16.0, Color("6fb3e8"), Color("cfe8f5"), 0.0],
	[17.5, Color("7aa6dc"), Color("ffd59a"), 0.05],
	[19.0, Color("3d5a9e"), Color("f08a5d"), 0.35],
	[20.5, Color("1f2650"), Color("4b3f6e"), 0.8],
	[24.0, Color("0e1630"), Color("1d2a4f"), 1.0],
]
const BINALAR := [  # x, en, üst y, renk
	[0, 70, 92, Color("d98c6a")],
	[70, 58, 78, Color("e8c98f")],
	[128, 84, 100, Color("9fb7a3")],
	[212, 62, 84, Color("c97b84")],
	[274, 76, 96, Color("e0b47a")],
	[350, 56, 74, Color("a3a8c9")],
	[406, 64, 90, Color("d6a07a")],
]
const KALDIRIM_Y := 166.0  # karşı kaldırım; altında yol
const LAMBALAR := [122.0, 282.0, 448.0]  # müşterilerin arasında

## Test ve ekran görüntüsü için saati sabitler (0-24); eksiyse bilgisayarın saati.
static var sabit_saat := -1.0

var _zaman := 0.0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)


## Şimdiki saat, ondalıklı (14.5 = 14:30), oyuncunun kendi saat diliminde.
static func saat() -> float:
	if sabit_saat >= 0.0:
		return sabit_saat
	var t := Time.get_time_dict_from_system()
	return t["hour"] + t["minute"] / 60.0


## Saate göre göğün renkleri ve karanlık: {"ust": Color, "ufuk": Color, "karanlik": float}.
static func isik(s: float) -> Dictionary:
	s = fposmod(s, 24.0)
	for i in ANLAR.size() - 1:
		var a: Array = ANLAR[i]
		var b: Array = ANLAR[i + 1]
		if s >= a[0] and s <= b[0]:
			var t: float = (s - a[0]) / (b[0] - a[0])
			return {"ust": a[1].lerp(b[1], t), "ufuk": a[2].lerp(b[2], t), "karanlik": lerpf(a[3], b[3], t)}
	return {"ust": ANLAR[0][1], "ufuk": ANLAR[0][2], "karanlik": 1.0}


## Sabah (6-9.5) ve akşamüstü (16.5-19.5) caddenin üstüne vuran ışığın rengi; öbür saatlerde saydam.
static func ton_rengi(s: float) -> Color:
	s = fposmod(s, 24.0)
	if s >= 6.0 and s <= 9.5:
		return Color(1.0, 0.72, 0.5, 0.2 * sin(PI * (s - 6.0) / 3.5))
	if s >= 16.5 and s <= 19.5:
		return Color(1.0, 0.55, 0.25, 0.22 * sin(PI * (s - 16.5) / 3.0))
	return Color(1, 1, 1, 0)


## Sokak lambaları yanıyor mu?
static func lambalar_yanik(s: float) -> bool:
	return isik(s)["karanlik"] >= 0.3


func _process(delta: float) -> void:
	_zaman += delta
	queue_redraw()


func _draw() -> void:
	var s := saat()
	var hal := isik(s)
	var karanlik: float = hal["karanlik"]
	var p := PENCERE
	# Gök: tepeden ufka
	var serit := 6.0
	var y := p.position.y
	while y < KALDIRIM_Y:
		var t := (y - p.position.y) / (KALDIRIM_Y - p.position.y)
		draw_rect(Rect2(p.position.x, y, p.size.x, serit), hal["ust"].lerp(hal["ufuk"], t))
		y += serit
	_yildizlar(karanlik)
	_gunes_ve_ay(s)
	_bulutlar(karanlik)
	_binalar(karanlik)
	# Karşı kaldırım, yol, bu yandaki kaldırım
	var gece := Color("1a1f3a")
	draw_rect(Rect2(p.position.x, KALDIRIM_Y, p.size.x, 5), Color("b9b2a6").lerp(gece, karanlik * 0.7))
	draw_rect(Rect2(p.position.x, KALDIRIM_Y + 5, p.size.x, 14), Color("6c6f75").lerp(gece, karanlik * 0.7))
	for x in range(int(p.position.x) + 8, int(p.end.x), 30):  # yol çizgileri
		draw_rect(Rect2(x, KALDIRIM_Y + 11.5, 14, 1.5), Color("f2efe4").lerp(gece, karanlik * 0.6))
	_yayalar(s, karanlik)
	draw_rect(Rect2(p.position.x, KALDIRIM_Y + 19, p.size.x, p.end.y - KALDIRIM_Y - 19),
			Color("c9c1b3").lerp(gece, karanlik * 0.7))
	_sokak_lambalari(s)
	# Sabahın şeftali, akşamüstünün turuncu ışığı bütün caddeye vurur
	var ton := ton_rengi(s)
	if ton.a > 0.0:
		draw_rect(p, ton)
	# Camdaki yansımalar ve pencere çerçevesi; kayıtlar müşterilerin arasından geçer
	var yansima := Color(1, 1, 1, 0.12 * (1.0 - karanlik * 0.6))
	draw_line(p.position + Vector2(36, 8), p.position + Vector2(8, 52), yansima, 7.0)
	draw_line(p.position + Vector2(196, 6), p.position + Vector2(168, 50), yansima, 5.0)
	draw_line(p.position + Vector2(360, 10), p.position + Vector2(336, 46), yansima, 4.0)
	var ahsap := Color("7a4a2a")
	for x in [160.0, 320.0]:
		draw_rect(Rect2(x - 2.5, p.position.y, 5, p.size.y), ahsap)
	draw_rect(p.grow(3), ahsap, false, 6.0)
	draw_rect(p.grow(6), Tema.KONTUR, false, 1.0)


func _yildizlar(karanlik: float) -> void:
	if karanlik < 0.4:
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	for i in 40:
		var m := Vector2(rng.randf_range(PENCERE.position.x, PENCERE.end.x), rng.randf_range(PENCERE.position.y, 120))
		var parilti := 0.6 + 0.4 * sin(_zaman * rng.randf_range(1.0, 3.0) + i)
		draw_circle(m, rng.randf_range(0.5, 1.0), Color(1, 1, 0.9, (karanlik - 0.4) * 1.6 * parilti))


## Güneş gündüz soldan sağa bir yay çizer; ay gece.
func _gunes_ve_ay(s: float) -> void:
	var p := PENCERE
	if s >= 5.5 and s <= 20.0:
		var t := (s - 5.5) / 14.5
		var m := Vector2(p.position.x + 20 + (p.size.x - 40) * t, KALDIRIM_Y - 30 - sin(PI * t) * 110.0)
		var renk := Color("ffe9a3").lerp(Color("ff9a4d"), clampf(1.0 - sin(PI * t) * 1.6, 0.0, 1.0))
		draw_circle(m, 14.0, Color(renk, 0.25))
		draw_circle(m, 9.0, renk)
	else:
		var gece := fposmod(s - 20.0, 24.0) / 9.5  # 20:00 - 05:30
		var m := Vector2(p.position.x + 30 + (p.size.x - 60) * gece, KALDIRIM_Y - 40 - sin(PI * gece) * 95.0)
		draw_circle(m, 12.0, Color(1, 1, 0.85, 0.12))
		draw_circle(m, 7.5, Color("f3efd6"))
		draw_circle(m + Vector2(3.5, -2.0), 6.5, isik(s)["ust"])  # hilal


func _bulutlar(karanlik: float) -> void:
	var renk := Color(1, 1, 1, 0.85).lerp(Color(0.6, 0.62, 0.75, 0.35), karanlik)
	for b in [[40.0, 46.0, 1.0], [220.0, 60.0, 0.8], [380.0, 40.0, 1.2]]:
		var x := PENCERE.position.x + fposmod(b[0] + _zaman * 3.0 * b[2], PENCERE.size.x + 60.0) - 30.0
		var m := Vector2(x, b[1])
		for parca in [[Vector2(-10, 2), 7.0], [Vector2(0, -2), 9.0], [Vector2(11, 2), 7.0]]:
			var u: Vector2 = m + parca[0]
			if u.x > PENCERE.position.x + 6 and u.x < PENCERE.end.x - 6:
				draw_circle(u, parca[1], renk)


func _binalar(karanlik: float) -> void:
	var gece := Color("20264a")
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	for b in BINALAR:
		var x: float = PENCERE.position.x + b[0]
		var en: float = minf(b[1], PENCERE.end.x - x)
		var ust: float = b[2]
		var renk: Color = b[3].lerp(gece, karanlik * 0.75)
		draw_rect(Rect2(x, ust, en, KALDIRIM_Y - ust), renk)
		draw_rect(Rect2(x - 1, ust - 3, en + 2, 3), renk.darkened(0.25))  # saçak
		# Pencereler: gündüz gökyüzünü yansıtır, gece bazıları sarı yanar
		var py := ust + 8.0
		while py < KALDIRIM_Y - 24:
			var px := x + 7.0
			while px + 8 < x + en - 4:
				var yanik := rng.randf() < 0.65
				var cam := Color("bcd7e6").lerp(Color("2b3150"), karanlik)
				if yanik and karanlik > 0.3:
					cam = Color("ffd77a").lerp(cam, 0.3)
				draw_rect(Rect2(px, py, 8, 10), cam)
				draw_rect(Rect2(px, py, 8, 10), renk.darkened(0.3), false, 1.0)
				px += 16.0
			py += 18.0
		# Zemin katta dükkân: tente ve vitrin
		var tente: Color = [Color("c8102e"), Color("2e8b3a"), Color("2c5e9e")][rng.randi() % 3].lerp(gece, karanlik * 0.6)
		draw_rect(Rect2(x + 3, KALDIRIM_Y - 21, en - 6, 6), tente)
		var vitrin := Color("9fc4d6").lerp(Color("ffcf73"), clampf(karanlik * 1.4, 0.0, 1.0))
		draw_rect(Rect2(x + 6, KALDIRIM_Y - 14, en - 12, 14), vitrin.lerp(gece, karanlik * 0.2))


## Saate göre caddeden geçenler: sabah simitçi ve okula giden öğrenci, gündüz file çantalı teyze ve
## bisikletli, akşam köpeğini gezdiren, gece yalnızca bir sokak kedisi.
static func gecenler(s: float) -> Array:
	s = fposmod(s, 24.0)
	if s >= 6.0 and s < 10.0:
		return ["simitci", "ogrenci"]
	if s >= 10.0 and s < 17.0:
		return ["teyze", "bisikletli"]
	if s >= 17.0 and s < 21.5:
		return ["kopekli", "teyze"]
	return ["kedi"]


## Biri karşı kaldırımdan geçer (bisikletli yoldan); TUR saniyede bir, yönü sırayla değişir.
func _yayalar(s: float, karanlik: float) -> void:
	const TUR := 9.0
	const SURE := 7.0
	var sira := int(_zaman / TUR)
	var t := fposmod(_zaman, TUR) / SURE
	if t > 1.0:
		return
	var liste := gecenler(s)
	var kim: String = liste[sira % liste.size()]
	var yon := 1.0 if sira % 2 == 0 else -1.0
	if kim == "bisikletli":
		t = minf(t * 1.8, 1.01)  # bisiklet daha hızlı
		if t > 1.0:
			return
	var x := PENCERE.position.x - 20 + t * (PENCERE.size.x + 40)
	if yon < 0:
		x = PENCERE.end.x + 20 - t * (PENCERE.size.x + 40)
	var ayak := KALDIRIM_Y + 4.0
	var golge := Color(0, 0, 0, 0.18)
	var karart := func(c: Color) -> Color: return c.lerp(Color("20264a"), karanlik * 0.55)
	var adim := sin(_zaman * 9.0)
	var ten: Color = karart.call(Color("e8b48a"))
	match kim:
		"kedi":
			var m := Vector2(x, ayak - 4)
			draw_rect(Rect2(m.x - 6, m.y - 3, 12, 5), karart.call(Color("6b6b70")))
			draw_circle(m + Vector2(7 * yon, -3), 3.0, karart.call(Color("6b6b70")))
			draw_line(m + Vector2(-6 * yon, -1), m + Vector2(-10 * yon, -7), karart.call(Color("6b6b70")), 1.5)
			for dx in [-4.0, 4.0]:
				draw_line(m + Vector2(dx, 2), m + Vector2(dx + adim, 5), karart.call(Color("55555a")), 1.2)
			if karanlik > 0.3:  # gece gözleri parlar
				draw_circle(m + Vector2(8 * yon, -3.5), 0.7, Color("e8f27a"))
		"bisikletli":
			var y := KALDIRIM_Y + 12.0
			for dx in [-6.0, 6.0]:
				draw_arc(Vector2(x + dx, y), 4.0, 0, TAU, 12, karart.call(Color("2a2a2a")), 1.4)
			draw_line(Vector2(x - 6, y), Vector2(x + 6, y), karart.call(Color("2e8b3a")), 1.5)
			draw_line(Vector2(x, y), Vector2(x - 1, y - 9), karart.call(Color("2e8b3a")), 1.5)
			_kisi(Vector2(x - 1, y - 4), karart.call(Color("2e8b3a")), ten, 0.0, 0.8)
		_:
			var govde: Color = karart.call({"simitci": Color("f2ede4"), "ogrenci": Color("3d7fd1"),
					"teyze": Color("8a4f9e"), "kopekli": Color("7a5a3c")}[kim])
			draw_rect(Rect2(x - 4, ayak - 1, 8, 2), golge)
			_kisi(Vector2(x, ayak), govde, ten, adim, 1.0)
			var bas := Vector2(x, ayak - 21)
			if kim == "simitci":  # başında simit tablası
				draw_rect(Rect2(bas.x - 8, bas.y - 6, 16, 2), karart.call(Color("8a5a32")))
				for dx in [-5.0, 0.0, 5.0]:
					draw_arc(Vector2(bas.x + dx, bas.y - 7.5), 2.2, 0, TAU, 8, karart.call(Color("c98a3a")), 1.4)
			elif kim == "ogrenci":  # sırt çantası
				draw_rect(Rect2(x - 4 * yon - (3 if yon > 0 else 0), ayak - 16, 3, 7), karart.call(Color("d7192f")))
			elif kim == "teyze":  # file çanta
				draw_rect(Rect2(x + 4 * yon - 2, ayak - 9, 4, 5), karart.call(Color("2e8b3a")))
			elif kim == "kopekli":  # önünde tasmalı köpek
				var kopek := Vector2(x + 13 * yon, ayak - 4)
				draw_line(Vector2(x + 3 * yon, ayak - 11), kopek + Vector2(3 * yon, -3), karart.call(Color("d7192f")), 0.8)
				draw_rect(Rect2(kopek.x - 5, kopek.y - 2, 10, 4), karart.call(Color("c98a4a")))
				draw_circle(kopek + Vector2(6 * yon, -3), 2.6, karart.call(Color("c98a4a")))
				for dx in [-4.0, 3.0]:
					draw_line(kopek + Vector2(dx, 2), kopek + Vector2(dx - adim, 4), karart.call(Color("a06a30")), 1.2)


## Küçük bir yaya: ayak noktası, giysi rengi, ten, adım (-1..1) ve ölçek.
func _kisi(ayak: Vector2, govde: Color, ten: Color, adim: float, olcek: float) -> void:
	var b := olcek
	var kalca := ayak + Vector2(0, -8 * b)
	draw_line(kalca, ayak + Vector2(3 * adim * b, 0), Color("3a3f4a"), 1.8 * b)
	draw_line(kalca, ayak + Vector2(-3 * adim * b, 0), Color("3a3f4a"), 1.8 * b)
	draw_rect(Rect2(kalca.x - 3.5 * b, kalca.y - 9 * b, 7 * b, 10 * b), govde)
	draw_line(kalca + Vector2(0, -8 * b), kalca + Vector2(-2.5 * adim * b, -2 * b), govde.darkened(0.2), 1.6 * b)
	draw_circle(kalca + Vector2(0, -12.5 * b), 3.2 * b, ten)


func _sokak_lambalari(s: float) -> void:
	var yanik := lambalar_yanik(s)
	var direk := Color("3a3f4a")
	for x in LAMBALAR:
		var tepe := Vector2(PENCERE.position.x + x, KALDIRIM_Y - 30)
		if yanik:
			draw_circle(tepe + Vector2(0, 2), 16.0, Color(1, 0.85, 0.45, 0.18))
			draw_colored_polygon(PackedVector2Array([tepe + Vector2(-3, 3), tepe + Vector2(3, 3),
					tepe + Vector2(14, 44), tepe + Vector2(-14, 44)]), Color(1, 0.88, 0.5, 0.12))
		draw_rect(Rect2(tepe.x - 1, tepe.y, 2, PENCERE.end.y - tepe.y), direk)
		draw_rect(Rect2(tepe.x - 4, tepe.y - 4, 8, 6), direk)
		draw_rect(Rect2(tepe.x - 3, tepe.y + 1, 6, 3), Color("fff0b0") if yanik else Color("c9ccd2"))
