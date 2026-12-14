extends Control
## Emeği geçenler: dükkânın yazar kasasından çıkan bir adisyon. Kâğıt ekrana girince yukarıdaki
## yarıktan aşağı doğru basılır, sonuna "Afiyet olsun!" damgası vurulur. Bir tuş ya da tıklama
## basmayı hemen bitirir; Geri ya da Esc ayarlara döner.
## Ses, müzik ve yazı tiplerinin kaynakları varliklar/ altındaki BENIOKU.md dosyalarında da yazılı.

const Tema := preload("res://betikler/tema.gd")
const Bolumler := preload("res://betikler/bolumler.gd")

const DUKKAN_ADI := "Taş Fırın Pizzacısı"
## Adisyonun kalemleri: sol sütun (çevrilir), sağ sütun satırları (özel adlar, çevrilmez;
## "@" ile başlayan satır çevrilir).
const KALEMLER := [
	["Aşçılar", ["Ayşegül Avcı", "Aylin Öztürk"]],
	["Müzik", ["Cozy Puzzle In-Game 1", "MintoDog · OpenGameArt"]],
	["Kedi sesi", ["Meow · IgnasD · OpenGameArt"]],
	["Efektler", ["Kenney · kenney.nl"]],
	["Yazı tipleri", ["Baloo 2, Lilita One · SIL OFL"]],
	["Çizimler", ["@Claude ile, Python'da çizildi"]],
	["Motor", ["Godot Engine · MIT"]],
]

const GENISLIK := 212.0
const YARIK_Y := 10.0  # yazar kasanın kâğıt çıkan yarığı
const BASMA_SURESI := 1.8
const DAMGA_SURESI := 0.35
const SATIR := 10.0
const BOY := 8
const BASLIK_BOYU := 13
const KAGIT := Color("f8f4ea")
const MUREKKEP := Color("3b2d25")
const SOLUK := Color("8c7c6e")
const DAMGA := Color("b5485a")

var _sure := 0.0  # ekran açılalı kaç saniye
var _bitti := false  # basma bitti mi (tuşla atlandıysa da)
var _damga_sure := -1.0
var _boy := 0.0  # kâğıdın boyu, _ready'de hesaplanır
var _geri: Button


func _ready() -> void:
	theme = Tema.olustur()
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_boy = _ciz_icerik(Vector2.ZERO, false)
	_geri = Tema.dugme(tr("Geri"), _geriye)
	_geri.position = Vector2(8, 270 - 8 - 24)
	_geri.custom_minimum_size = Vector2(52, 24)
	add_child(_geri)
	_geri.grab_focus()


func _process(delta: float) -> void:
	_sure += delta
	if not _bitti and _sure >= BASMA_SURESI:
		_basmayi_bitir()
	if _damga_sure >= 0.0:
		_damga_sure += delta
	queue_redraw()


func _basmayi_bitir() -> void:
	if _bitti:
		return
	_bitti = true
	_sure = BASMA_SURESI
	_damga_sure = 0.0
	Ses.cal("itme")


func _geriye() -> void:
	Genel.ekrana_git(Genel.AYARLAR)


func _unhandled_input(olay: InputEvent) -> void:
	if olay.is_action_pressed("ui_cancel"):
		_geriye()
		get_viewport().set_input_as_handled()
	elif not _bitti and (olay is InputEventKey or olay is InputEventMouseButton) and olay.is_pressed():
		_basmayi_bitir()
		get_viewport().set_input_as_handled()


## Kâğıdın şimdi ne kadarı dışarıda (0-1). Yazıcı kâğıdı kesik kesik iter.
func _cikan() -> float:
	var t := clampf(_sure / BASMA_SURESI, 0.0, 1.0)
	var adim := 1.0 / 28.0
	return minf(1.0, floorf(ease(t, 0.7) / adim) * adim + (adim if t >= 1.0 else 0.0))


func _draw() -> void:
	var ekran := get_viewport_rect().size
	draw_rect(Rect2(Vector2.ZERO, ekran), Tema.ARKA_PLAN)
	var x := (ekran.x - GENISLIK) / 2.0
	var ust := YARIK_Y - _boy * (1.0 - _cikan())
	# Kâğıdın gölgesi, kâğıt, alt kenarı tırtıklı (yırtılmış fiş).
	var kagit := Rect2(x, ust, GENISLIK, _boy)
	draw_rect(Rect2(kagit.position + Vector2(3, 3), kagit.size), Color(0, 0, 0, 0.25))
	draw_rect(kagit, KAGIT)
	var dis := PackedVector2Array()
	var dis_eni := 6.0
	var i := 0.0
	while i <= GENISLIK:
		dis.append(Vector2(x + i, kagit.end.y))
		dis.append(Vector2(x + minf(i + dis_eni / 2, GENISLIK), kagit.end.y + 4))
		i += dis_eni
	dis.append(Vector2(x + GENISLIK, kagit.end.y))
	draw_colored_polygon(dis, KAGIT)
	_ciz_icerik(Vector2(x, ust), true)
	# Yazar kasanın ağzı: kâğıdın yarıktan yukarıda kalan kısmını örter.
	draw_rect(Rect2(0, 0, ekran.x, YARIK_Y), Tema.ARKA_PLAN)
	var yarik := Rect2(x - 10, 0, GENISLIK + 20, YARIK_Y + 2)
	draw_rect(yarik, Tema.DUVAR)
	draw_rect(Rect2(x - 4, YARIK_Y - 1, GENISLIK + 8, 3), Color("1a110c"))
	draw_rect(yarik, Tema.KONTUR, false, 1.0)


## Adisyonun yazılarını sol üst köşesi kose olacak şekilde çizer (cizilsin false ise yalnızca ölçer)
## ve kâğıdın boyunu döndürür.
func _ciz_icerik(kose: Vector2, cizilsin: bool) -> float:
	var kalin := Tema.baslik_yazisi()
	var ince := Tema.metin_yazisi()
	var sol := kose.x + 12
	var en := GENISLIK - 24
	var y := kose.y + 22
	if cizilsin:
		draw_string(kalin, Vector2(sol, y), DUKKAN_ADI, HORIZONTAL_ALIGNMENT_CENTER, en, BASLIK_BOYU, MUREKKEP)
	y += 12
	if cizilsin:
		draw_string(ince, Vector2(sol, y), tr("Oyun Programlama dersi projesi"), HORIZONTAL_ALIGNMENT_CENTER,
				en, BOY, SOLUK)
	y += 9
	y = _kesik_cizgi(sol, en, y, cizilsin)
	for kalem in KALEMLER:
		if cizilsin:
			draw_string(kalin, Vector2(sol, y + 8), tr(kalem[0]), HORIZONTAL_ALIGNMENT_LEFT, -1, BOY, MUREKKEP)
		for satir: String in kalem[1]:
			var metin := tr(satir.substr(1)) if satir.begins_with("@") else satir
			if cizilsin:
				draw_string(ince, Vector2(sol, y + 8), metin, HORIZONTAL_ALIGNMENT_RIGHT, en, BOY, MUREKKEP)
			y += SATIR
		y += 3
	y = _kesik_cizgi(sol, en, y, cizilsin)
	if cizilsin:
		draw_string(kalin, Vector2(sol, y + 10), tr("TOPLAM"), HORIZONTAL_ALIGNMENT_LEFT, -1, 10, MUREKKEP)
		draw_string(kalin, Vector2(sol, y + 10), tr("%d pizza") % Bolumler.sayi(), HORIZONTAL_ALIGNMENT_RIGHT,
				en, 10, MUREKKEP)
	y += 22
	# Damga, toplamın altında; basma bitince vurulur.
	var damga_merkezi := Vector2(kose.x + GENISLIK / 2, y + 10)
	y += 28
	# Barkod: hep aynı çizgiler.
	if cizilsin:
		var rng := RandomNumberGenerator.new()
		rng.seed = 18
		var bx := kose.x + GENISLIK / 2 - 50
		while bx < kose.x + GENISLIK / 2 + 50:
			var kalinlik := float(rng.randi_range(1, 3))
			draw_rect(Rect2(bx, y, kalinlik, 16), MUREKKEP)
			bx += kalinlik + rng.randi_range(1, 2)
	y += 22
	if cizilsin:
		draw_string(ince, Vector2(sol, y + 6), tr("Yine bekleriz!"), HORIZONTAL_ALIGNMENT_CENTER, en, BOY, SOLUK)
		_damga(damga_merkezi)
	y += 14
	return y - kose.y


func _kesik_cizgi(sol: float, en: float, y: float, cizilsin: bool) -> float:
	if cizilsin:
		draw_dashed_line(Vector2(sol, y + 2), Vector2(sol + en, y + 2), SOLUK, 1.0, 3.0)
	return y + 7


## "Afiyet olsun!" lastik damgası: büyükçe başlayıp kâğıda iner.
func _damga(merkez: Vector2) -> void:
	if _damga_sure < 0.0:
		return
	var t := clampf(_damga_sure / DAMGA_SURESI, 0.0, 1.0)
	var olcek := lerpf(1.6, 1.0, ease(t, 0.4))
	var renk := Color(DAMGA, minf(1.0, t * 2.0) * 0.9)
	var font := Tema.baslik_yazisi()
	var yazi := tr("Afiyet olsun!")
	var boy := font.get_string_size(yazi, HORIZONTAL_ALIGNMENT_LEFT, -1, 13)
	var kutu := Rect2(-boy.x / 2 - 7, -11, boy.x + 14, 20)
	draw_set_transform(merkez, deg_to_rad(-7.0), Vector2(olcek, olcek))
	draw_rect(kutu, renk, false, 2.0)
	draw_rect(kutu.grow(-3), renk, false, 1.0)
	draw_string(font, Vector2(-boy.x / 2, 4.5), yazi, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, renk)
	draw_set_transform_matrix(Transform2D.IDENTITY)
