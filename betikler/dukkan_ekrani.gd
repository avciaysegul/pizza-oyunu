extends Control
## Dükkân ekranı: ahşap raflı küçük bir dükkânın içi. Üstte iplerle asılı tabelalar beş sayfayı
## gösterir (dükkânı büyüten yükseltmeler, vitrin süsleri, kaldırım, aşçı, kedi); sağda Depo yazan
## karton koli. Her sayfanın ürünleri iki rafta, dükkânın önünde görünecekleri gibi renkli durur;
## altlarında iple asılı kâğıt fiyat etiketi. Ürünün üstüne gelince ya da seçince alttaki kâğıt
## şeritte adı, ne işe yaradığı ve fiyatı yazar; basınca (bahşiş yetiyorsa) alınır. Alınan süs hemen
## dükkânın önüne konur. Depo'da alınan süsler raflarda sayfa sayfa durur: birine basınca dükkânın
## önünden kaldırılır ya da yerine konur. Kurallar betikler/dukkan.gd'de; resimler betikler/urun_resmi.gd'de.
## Q/E ya da Tab: sayfalar arasında. Esc ya da Geri: sipariş tahtası.

const Tema := preload("res://betikler/tema.gd")
const Dukkan := preload("res://betikler/dukkan.gd")
const Kaydirma := preload("res://betikler/kaydirma.gd")
const UrunResmi := preload("res://betikler/urun_resmi.gd")

const DUVAR := Color("e9d2a8")
const TAHTA_RENGI := Color("8a5a32")
const KAGIT := Color("fbf4e4")
const RAFLAR := [112.0, 182.0]  # rafların üst yüzü
const RAF_SOL := 12.0
const RAF_SAG := 468.0
const RAFTA := 4  # bir rafta ürün sayısı
const SERIT := Rect2(12, 214, 456, 50)  # alttaki bilgi şeridi
const SEKMELER := ["yukseltme", "sus", "kaldirim", "asci", "kedi", "odul", "depo"]

var _urunler: Array = []  # raftaki Urun düğmeleri
var _kayan_yazilar: Array = []  # [konum, metin, yaş]
var _depo_sayfasi := 0
var _kaydirma := Kaydirma.new()
var _depo_oklari: Array = []
var _sekme := "yukseltme"
var _sekmeler := {}  # tür -> Tabela


func _ready() -> void:
	theme = Tema.olustur()
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var geri := Tema.dugme(tr("Geri"), _geri)
	geri.position = Vector2(8, 3)
	geri.focus_mode = Control.FOCUS_NONE
	geri.add_theme_font_size_override("font_size", 9)
	Tema.parmaga_gore(geri, 11, 24)  # altındaki tabelalara (y 27) değmesin
	add_child(geri)
	var x := 14.0
	for tur in SEKMELER:
		var depo: bool = tur == "depo"
		var tabela := Tabela.new(tr("Depo") if depo else tr(Dukkan.SAYFA_ADLARI[tur]), depo)
		tabela.position = Vector2(RAF_SAG - tabela.size.x if depo else x, 27)
		tabela.pressed.connect(_sekmeyi_ac.bind(tur))
		add_child(tabela)
		_sekmeler[tur] = tabela
		x += tabela.size.x + 8
	for yon in [-1, 1]:  # Depo'nun sayfaları arasında
		var ok := Tabela.new("◀" if yon < 0 else "▶", false)
		ok.position = Vector2(SERIT.end.x - (50 if yon < 0 else 26), SERIT.end.y - 24)
		ok.pressed.connect(func():
			_depo_sayfasi += yon
			Ses.cal("kayma")
			_sekmeyi_ac("depo"))
		add_child(ok)
		_depo_oklari.append(ok)
	_sekmeyi_ac("yukseltme")


## Bir sayfanın ürünlerini raflara dizer: üst rafta ilk dördü, alt rafta kalanlar.
func _sekmeyi_ac(tur: String) -> void:
	_sekme = tur
	for t in _sekmeler:
		_sekmeler[t].secili = t == tur
		_sekmeler[t].queue_redraw()
	for eski in _urunler:
		eski.queue_free()
	_urunler.clear()
	var liste: Array
	var depo := tur == "depo"
	var sayfa_sayisi := 1
	if depo:
		var hepsi := Dukkan.alinan_susler(Genel.ilerleme)
		sayfa_sayisi = maxi(1, ceili(hepsi.size() / float(RAFTA * RAFLAR.size())))
		_depo_sayfasi = clampi(_depo_sayfasi, 0, sayfa_sayisi - 1)
		var bas := _depo_sayfasi * RAFTA * RAFLAR.size()
		liste = hepsi.slice(bas, bas + RAFTA * RAFLAR.size())
	else:
		liste = Dukkan.URUNLER.filter(func(u): return u["tur"] == tur)
	var en := (RAF_SAG - RAF_SOL) / RAFTA
	for i in liste.size():
		var u := Urun.new(liste[i], depo)
		var raf: float = RAFLAR[i / RAFTA]
		u.position = Vector2(RAF_SOL + (i % RAFTA) * en + 4, raf - Urun.YUKSEKLIK)
		u.size = Vector2(en - 8, Urun.YUKSEKLIK + 24)
		u.pressed.connect(_bas.bind(u))
		u.focus_entered.connect(queue_redraw)
		u.focus_exited.connect(queue_redraw)
		add_child(u)
		_urunler.append(u)
	_depo_oklari[0].visible = depo and _depo_sayfasi > 0
	_depo_oklari[1].visible = depo and _depo_sayfasi < sayfa_sayisi - 1
	if not _urunler.is_empty():
		_urunler[0].grab_focus()
	else:
		_sekmeler[tur].grab_focus()
	queue_redraw()


func _bas(u: Urun) -> void:
	var id: String = u.urun["id"]
	if u.depo:  # depodaki süs: dükkânın önünden kaldır ya da yerine koy
		var yerinde: bool = Dukkan.sus_degistir(Genel.ilerleme, id)
		Genel.ilerleme.kaydet()
		Ses.cal("itme" if yerinde else "geri")
		u.yeri_degisti()
		queue_redraw()
		return
	if Genel.ilerleme.alindi_mi(id):
		return
	if not Dukkan.satin_al(Genel.ilerleme, id):
		u.salla()
		Ses.cal("carpma")
		return
	Genel.ilerleme.kaydet()
	Ses.cal("miyav" if u.urun["tur"] == "kedi" else "bitti")
	u.yeni_alindi()
	if u.urun["fiyat"] > 0:
		_kayan_yazilar.append([u.position + Vector2(u.size.x / 2 + 10, 6), "-%d" % u.urun["fiyat"], 0.0])
	for diger in _urunler:  # bahşiş azaldı: öbür etiketlerin rengi değişebilir
		diger.queue_redraw()
	queue_redraw()


func _geri() -> void:
	Genel.ekrana_git(Genel.SIPARISLER)


## Telefonda parmakla sola ya da sağa kaydırınca sonraki ya da önceki sekmeye (Depo'da sayfaya) geçilir.
func _input(olay: InputEvent) -> void:
	var kayma := _kaydirma.olay(olay, get_viewport())
	if kayma != 0:
		_kaydir.call_deferred(kayma)


func _kaydir(yon: int) -> void:
	if _sekme == "depo" and _depo_oklari[0 if yon < 0 else 1].visible:
		_depo_sayfasi += yon
	else:
		var sira := SEKMELER.find(_sekme) + yon
		if sira < 0 or sira >= SEKMELER.size():
			return
		_sekme = SEKMELER[sira]
		_depo_sayfasi = 0
	Ses.cal("kayma")
	_sekmeyi_ac(_sekme)


func _unhandled_input(olay: InputEvent) -> void:
	if olay.is_action_pressed("ui_cancel"):
		_geri()
		get_viewport().set_input_as_handled()
	var tus := olay as InputEventKey
	if tus and tus.pressed and not tus.echo and tus.keycode in [KEY_Q, KEY_E, KEY_TAB]:
		var yon := -1 if tus.keycode == KEY_Q or tus.shift_pressed else 1
		_sekmeyi_ac(SEKMELER[(SEKMELER.find(_sekme) + yon + SEKMELER.size()) % SEKMELER.size()])
		get_viewport().set_input_as_handled()


func _process(delta: float) -> void:
	if not _kayan_yazilar.is_empty():
		for k in _kayan_yazilar:
			k[2] += delta
		_kayan_yazilar = _kayan_yazilar.filter(func(k): return k[2] < 1.0)
		queue_redraw()


func _secili() -> Urun:
	for u in _urunler:
		if is_instance_valid(u) and u.has_focus():
			return u
	return null


func _draw() -> void:
	var ekran := get_viewport_rect().size
	# Ahşap kaplama duvar
	draw_rect(Rect2(Vector2.ZERO, ekran), DUVAR)
	for x in range(0, int(ekran.x), 30):
		draw_line(Vector2(x, 0), Vector2(x, ekran.y), DUVAR.darkened(0.08), 1.0)
		draw_circle(Vector2(x + 15, 60 + (x * 7) % 90), 1.2, DUVAR.darkened(0.12))  # budak
	var baslik := Tema.baslik_yazisi()
	var metin := Tema.metin_yazisi()
	draw_string(baslik, Vector2(0, 19), tr("Dükkân"), HORIZONTAL_ALIGNMENT_CENTER, ekran.x, 17, Tema.KIRMIZI)
	var bahsis := str(Genel.ilerleme.bahsis)
	var eni := baslik.get_string_size(bahsis, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x
	draw_string(baslik, Vector2(ekran.x - 10 - eni, 18), bahsis, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Tema.KONTUR)
	bozuk_para(self, Vector2(ekran.x - 20 - eni, 14), 6.0)
	# Tabelaların asıldığı çıta
	draw_rect(Rect2(RAF_SOL - 4, 25, RAF_SAG - RAF_SOL + 8, 3), TAHTA_RENGI.darkened(0.2))
	# Raflar: üstünde ürünler, önünden etiketler sarkar
	for y in RAFLAR:
		draw_rect(Rect2(RAF_SOL, y + 7, RAF_SAG - RAF_SOL, 4), Color(0.2, 0.12, 0.06, 0.18))  # gölge
		draw_rect(Rect2(RAF_SOL, y, RAF_SAG - RAF_SOL, 6), TAHTA_RENGI)
		draw_line(Vector2(RAF_SOL, y + 1), Vector2(RAF_SAG, y + 1), TAHTA_RENGI.lightened(0.25), 1.0)
		draw_rect(Rect2(RAF_SOL, y, RAF_SAG - RAF_SOL, 6), Tema.KONTUR, false, 1.0)
		for x in [RAF_SOL + 18, RAF_SAG - 18]:  # demir raf ayakları
			var yon := 8.0 if x < 240 else -8.0
			draw_polyline(PackedVector2Array([Vector2(x, y + 6), Vector2(x, y + 16), Vector2(x + yon, y + 6)]),
					Color("4a3a30"), 2.0)
	if _sekme == "depo" and _urunler.is_empty():
		draw_string(metin, Vector2(0, RAFLAR[0] - 20), tr("Depo boş. Aldığın süsler burada durur."),
				HORIZONTAL_ALIGNMENT_CENTER, ekran.x, 11, Tema.KONTUR.lightened(0.3))
	_seridi_ciz(baslik, metin)
	for k in _kayan_yazilar:
		var renk := Tema.KIRMIZI
		renk.a = 1.0 - k[2]
		draw_string(baslik, k[0] + Vector2(0, -14 * k[2]), k[1], HORIZONTAL_ALIGNMENT_LEFT, -1, 12, renk)


## Alttaki kâğıt şerit: seçili ürünün adı, açıklaması ve durumu; seçili ürün yoksa sayfanın ipucu.
func _seridi_ciz(baslik: Font, metin: Font) -> void:
	draw_rect(Rect2(SERIT.position + Vector2(2, 3), SERIT.size), Color(0.2, 0.12, 0.06, 0.2))
	draw_rect(SERIT, KAGIT)
	draw_rect(SERIT, Tema.KONTUR, false, 1.2)
	var u := _secili()
	var sol := SERIT.position + Vector2(12, 0)
	var ilerleme = Genel.ilerleme
	if u == null:
		var ipucu := tr("Bahşişini dükkânına yatır. Bölümler yalnızca pizza yaparak açılır.")
		if _sekme == "depo":
			ipucu = tr("Bir süse basınca dükkânın önünden kaldırılır ya da yerine konur.")
		elif _sekme == "odul":
			ipucu = tr("Ödüller bahşişle alınmaz: bölümlerde yıldız topladıkça açılır.")
		elif _sekme != "yukseltme":
			ipucu = tr("Alınan süs hemen dükkânın önüne konur. Depodan istediğin zaman kaldırabilirsin.")
		draw_string(metin, Vector2(SERIT.position.x, SERIT.get_center().y + 3), ipucu, HORIZONTAL_ALIGNMENT_CENTER,
				SERIT.size.x, 9, Tema.KONTUR.lightened(0.3))
	else:
		var id: String = u.urun["id"]
		draw_string(baslik, sol + Vector2(0, 18), tr(u.urun["ad"]), HORIZONTAL_ALIGNMENT_LEFT, 290, 12, Tema.KONTUR)
		draw_string(metin, sol + Vector2(0, 35), tr(u.urun["aciklama"]), HORIZONTAL_ALIGNMENT_LEFT, 300, 9,
				Tema.KONTUR.lightened(0.3))
		var durum := ""
		var renk := Tema.KONTUR
		if u.depo:
			var yerinde: bool = Dukkan.yerinde_mi(ilerleme, id)
			durum = tr("Dükkânın önünde") if yerinde else tr("Depoda")
			renk = Tema.FESLEGEN_YESILI if yerinde else Tema.KIRMIZI
		elif ilerleme.alindi_mi(id):
			durum = tr("Alındı")
			renk = Tema.FESLEGEN_YESILI
		elif u.urun.has("yildiz"):
			var eksik: int = u.urun["yildiz"] - Dukkan.toplam_yildiz(ilerleme)
			durum = tr("Al: ödülün hazır") if eksik <= 0 else tr("%d yıldız daha gerek") % eksik
			renk = Tema.KIRMIZI if eksik <= 0 else Tema.KONTUR.lightened(0.35)
		elif ilerleme.bahsis >= u.urun["fiyat"]:
			durum = tr("Satın al: %d") % u.urun["fiyat"]
			renk = Tema.KIRMIZI
		else:
			durum = tr("Bahşiş yetmiyor: %d daha gerek") % (u.urun["fiyat"] - ilerleme.bahsis)
			renk = Tema.KONTUR.lightened(0.35)
		var w := baslik.get_string_size(durum, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x
		draw_string(baslik, Vector2(SERIT.end.x - 12 - w, SERIT.position.y + 18), durum, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, renk)
		if not u.depo and ilerleme.alindi_mi(id):
			tik(self, Vector2(SERIT.end.x - 20 - w, SERIT.position.y + 14), 4.0, renk)
	if _sekme == "depo":
		var sayfa := ceili(Dukkan.alinan_susler(ilerleme).size() / float(RAFTA * RAFLAR.size()))
		if sayfa > 1:  # sayfalar: yan yana noktalar, bulunulan dolu
			for i in sayfa:
				var m := Vector2(SERIT.end.x - 62 - (sayfa - 1 - i) * 9, SERIT.end.y - 12)
				if i == _depo_sayfasi:
					draw_circle(m, 3.0, Tema.KIRMIZI)
				draw_arc(m, 3.0, 0, TAU, 12, Tema.KONTUR, 1.0)


## Elle çizilmiş tik işareti (yazı tipinde ✓ olmayabilir; olmayınca yerinde "27 13" gibi bir kutu çıkar).
static func tik(c: CanvasItem, m: Vector2, r: float, renk: Color) -> void:
	c.draw_polyline(PackedVector2Array([m + Vector2(-r, 0), m + Vector2(-r * 0.3, r * 0.7), m + Vector2(r, -r * 0.8)]), renk, 1.6)


static func bozuk_para(c: CanvasItem, m: Vector2, r: float) -> void:
	c.draw_circle(m, r, Color("b8902e"))
	c.draw_circle(m, r - 1.2, Tema.PEYNIR_SARISI)
	c.draw_arc(m, r - 3.0, 0, TAU, 12, Color("b8902e"), 1.0)
	c.draw_arc(m, r, 0, TAU, 16, Tema.KONTUR, 1.0)


## İplerle çıtaya asılı ahşap tabela (sayfa adı); seçiliyken kırmızı ve biraz aşağıda. Depo: karton koli.
class Tabela extends Button:
	const Tema := preload("res://betikler/tema.gd")
	var secili := false
	var _metin: String
	var _koli := false

	func _init(metin: String, koli: bool) -> void:
		_metin = metin
		_koli = koli
		focus_mode = Control.FOCUS_ALL
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		var bos := StyleBoxEmpty.new()
		for durum in ["normal", "hover", "pressed", "focus", "hover_pressed"]:
			add_theme_stylebox_override(durum, bos)
		var en := Tema.baslik_yazisi().get_string_size(metin, HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x
		size = Vector2(en + (30.0 if koli else 14.0), 26)
		mouse_entered.connect(queue_redraw)
		mouse_exited.connect(queue_redraw)
		focus_entered.connect(queue_redraw)
		focus_exited.connect(queue_redraw)

	func _draw() -> void:
		var ustunde := is_hovered() or has_focus()
		var in_ := 3.0 if secili else (1.5 if ustunde else 0.0)
		var kontur := Tema.KONTUR
		var font := Tema.baslik_yazisi()
		if _koli:  # karton koli: kapakları ve bandı
			var koli := Color("c99556") if not secili else Color("dcae72")
			var k := Rect2(1, 6 + in_, size.x - 2, 18)
			draw_rect(Rect2(k.position + Vector2(1, 2), k.size), Color(0.2, 0.12, 0.06, 0.25))
			draw_rect(k, koli)
			draw_colored_polygon(PackedVector2Array([k.position, k.position + Vector2(6, -5), Vector2(k.get_center().x, k.position.y - 5),
					Vector2(k.get_center().x, k.position.y)]), koli.lightened(0.12))
			draw_colored_polygon(PackedVector2Array([Vector2(k.get_center().x, k.position.y), Vector2(k.get_center().x, k.position.y - 5),
					Vector2(k.end.x - 6, k.position.y - 5), Vector2(k.end.x, k.position.y)]), koli.lightened(0.12))
			draw_rect(Rect2(k.position + Vector2(5, 0), Vector2(6, k.size.y)), Color("efe4c8"))  # bant
			draw_rect(k, kontur, false, 1.0)
			draw_string(font, Vector2(k.position.x + 14, k.position.y + 13), _metin, HORIZONTAL_ALIGNMENT_LEFT, -1, 10,
					Tema.KIRMIZI if secili else kontur)
			return
		var r := Rect2(1, 7 + in_, size.x - 2, 15)
		draw_line(Vector2(size.x / 2, 0), r.position + Vector2(5, 0), kontur, 1.0)  # iki ip ve çivi
		draw_line(Vector2(size.x / 2, 0), Vector2(r.end.x - 5, r.position.y), kontur, 1.0)
		draw_circle(Vector2(size.x / 2, 0), 1.5, kontur)
		var renk := Tema.KIRMIZI if secili else Color("a8743f").lightened(0.12 if ustunde else 0.0)
		draw_rect(Rect2(r.position + Vector2(1, 2), r.size), Color(0.2, 0.12, 0.06, 0.25))
		draw_rect(r, renk)
		draw_line(r.position + Vector2(2, 2), Vector2(r.end.x - 2, r.position.y + 2), renk.lightened(0.2), 1.0)
		draw_rect(r, kontur, false, 1.0)
		draw_string(font, Vector2(r.position.x, r.position.y + 11.5), _metin, HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 10,
				Tema.PEYNIR_SARISI if secili else Color("fff8ec"))


## Raftaki bir ürün: renkli resmi ve rafın önünden iple sarkan kâğıt etiketi (fiyat, "Alındı" ya da
## Depo'da dükkânın önünde mi depoda mı). Seçiliyken altında sıcak bir ışık, resmi biraz kalkar.
class Urun extends Button:
	const Tema := preload("res://betikler/tema.gd")
	const UrunResmi := preload("res://betikler/urun_resmi.gd")
	const YUKSEKLIK := 50.0  # rafın üstündeki kısım; etiket bunun altında
	## Resmi kıpırdayan ürünler (ateş, ışıklar, kelebek...). Yalnızca bunlar her karede yeniden çizilir;
	## gerisi yalnızca bir şey değişince (seçilince, alınınca, sallanınca).
	const HAREKETLI := ["usta", "tabela", "cay", "fener", "can", "neon", "lamba", "saat", "bayrak", "guvercin", "kelebek"]

	var urun: Dictionary
	var depo := false
	var _salla := -1.0
	var _parilti := -1.0
	var _zaman := 0.0
	var _anahtar := -1.0  # Depo'daki aç/kapa anahtarının topuzu: 0 solda (depoda), 1 sağda (dükkânın önünde)

	func _init(u: Dictionary, depodaki: bool) -> void:
		urun = u
		depo = depodaki
		focus_mode = Control.FOCUS_ALL
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		var bos := StyleBoxEmpty.new()
		for durum in ["normal", "hover", "pressed", "focus", "hover_pressed", "disabled"]:
			add_theme_stylebox_override(durum, bos)
		mouse_entered.connect(grab_focus)  # seçim fareyi ve parmağı izler; fare çıkınca seçim de kalkar
		mouse_exited.connect(func(): if has_focus(): release_focus())
		focus_entered.connect(queue_redraw)
		focus_exited.connect(queue_redraw)
		set_process(u["id"] in HAREKETLI)

	func salla() -> void:
		_salla = 0.0
		set_process(true)

	## Depo'da süsün yeri değişti: anahtarın topuzu öbür yana kayar.
	func yeri_degisti() -> void:
		set_process(true)

	func yeni_alindi() -> void:
		_parilti = 0.0
		set_process(true)

	func _process(delta: float) -> void:
		_zaman += delta
		if _salla >= 0.0:
			_salla += delta
			if _salla > 0.35:
				_salla = -1.0
		if _parilti >= 0.0:
			_parilti += delta
			if _parilti > 0.9:
				_parilti = -1.0
		var hedef := _anahtar_hedefi()
		if _anahtar >= 0.0:
			_anahtar = move_toward(_anahtar, hedef, delta / 0.15)
		queue_redraw()
		if _salla < 0.0 and _parilti < 0.0 and _anahtar == hedef and not urun["id"] in HAREKETLI:
			set_process(false)  # kıpırdayan bir şey kalmadı: bir sonraki değişikliğe kadar çizim dinlenir

	func _draw() -> void:
		var ilerleme = Genel.ilerleme
		var id: String = urun["id"]
		var alindi: bool = ilerleme.alindi_mi(id)
		var secili := has_focus()
		var kay := sin(_salla * 50.0) * 2.5 * (1.0 - _salla / 0.35) if _salla >= 0.0 else 0.0
		var orta := Vector2(size.x / 2 + kay, YUKSEKLIK)
		if secili:  # rafın üstünde sıcak bir ışık halkası
			draw_colored_polygon(UrunResmi._elips(orta + Vector2(0, -1), Vector2(30, 5), 0, TAU), Color(1.0, 0.85, 0.4, 0.5))
		var depoda: bool = depo and id in ilerleme.depodakiler
		UrunResmi.ciz(self, id, orta + Vector2(0, -2.0 if secili else 0.0), _zaman)
		self_modulate.a = 0.55 if depoda else 1.0  # depodaki süs soluk durur
		if _parilti >= 0.0:  # yeni alındı: dağılan yıldızlar
			for i in 6:
				var a := TAU * i / 6.0 + _parilti * 3.0
				var p := orta + Vector2(0, -22) + Vector2.from_angle(a) * (10.0 + _parilti * 22.0)
				draw_circle(p, 2.2 * (1.0 - _parilti / 0.9), Color("fff3b0"))
		_etiket(ilerleme, alindi, depoda)

	func _anahtar_hedefi() -> float:
		if not depo:
			return _anahtar
		return 0.0 if urun["id"] in Genel.ilerleme.depodakiler else 1.0

	## Depo'da etiketin yerine aç/kapa anahtarı: açık (yeşil, topuz sağda) süs dükkânın önünde,
	## kapalı (gri, topuz solda) depoda. Basınca topuz kayar; ne olduğu alttaki şeritte yazar.
	func _anahtar_ciz(depoda: bool) -> void:
		if _anahtar < 0.0:
			_anahtar = 0.0 if depoda else 1.0
		var r := Rect2(size.x / 2 - 13, YUKSEKLIK + 11, 26, 13)
		var yuvarlak := StyleBoxFlat.new()
		yuvarlak.bg_color = Color("b9ad9a").lerp(Tema.FESLEGEN_YESILI, _anahtar)
		yuvarlak.border_color = Tema.KONTUR
		yuvarlak.set_border_width_all(1)
		yuvarlak.set_corner_radius_all(7)
		if has_focus():
			yuvarlak.shadow_color = Color(1.0, 0.85, 0.4, 0.8)
			yuvarlak.shadow_size = 3
		yuvarlak.draw(get_canvas_item(), r)
		var topuz := Vector2(lerpf(r.position.x + 6.5, r.end.x - 6.5, _anahtar), r.get_center().y)
		draw_circle(topuz + Vector2(0, 1), 5.0, Color(0, 0, 0, 0.2))
		draw_circle(topuz, 5.0, Color("fff8ec"))
		draw_arc(topuz, 5.0, 0, TAU, 14, Tema.KONTUR, 1.0)

	## Rafın önünden iple sarkan kraft kâğıt etiket.
	func _etiket(ilerleme, alindi: bool, depoda: bool) -> void:
		if depo:
			_anahtar_ciz(depoda)
			return
		var font := Tema.baslik_yazisi()
		var yazi := ""
		var renk := Tema.KONTUR
		var fiyat := not depo and not alindi
		if alindi:
			yazi = tr("Alındı")
			renk = Tema.FESLEGEN_YESILI
		elif urun.has("yildiz"):
			yazi = str(urun["yildiz"])
			renk = Tema.KONTUR if Dukkan.alinabilir_mi(ilerleme, urun["id"]) else Tema.KIRMIZI.darkened(0.1)
		else:
			yazi = str(urun["fiyat"])
			renk = Tema.KONTUR if ilerleme.bahsis >= urun["fiyat"] else Tema.KIRMIZI.darkened(0.1)
		var boy := 10 if fiyat else 9
		var en := font.get_string_size(yazi, HORIZONTAL_ALIGNMENT_LEFT, -1, boy).x + 20.0
		var r := Rect2(size.x / 2 - en / 2, YUKSEKLIK + 10, en, 13)
		draw_line(Vector2(size.x / 2, YUKSEKLIK + 6), r.position + Vector2(r.size.x / 2, 0), Tema.KONTUR, 0.8)
		var kagit := Color("f6e2b6") if has_focus() else Color("e8cf9f")
		var kose := PackedVector2Array([r.position + Vector2(4, 0), Vector2(r.end.x, r.position.y), r.end,
				Vector2(r.position.x + 4, r.end.y), r.position + Vector2(0, r.size.y / 2)])
		draw_colored_polygon(kose, kagit)
		draw_polyline(kose + PackedVector2Array([kose[0]]), Tema.KONTUR, 0.8)
		draw_circle(r.position + Vector2(4, r.size.y / 2), 1.2, Tema.KONTUR)  # ipin deliği
		var x := r.position.x + 8
		if fiyat and urun.has("yildiz"):  # bahşiş parası yerine yıldız
			var m := Vector2(x + 3, r.get_center().y)
			var yildiz := PackedVector2Array()
			for i in 10:
				var a := -PI / 2 + i * PI / 5
				yildiz.append(m + Vector2(cos(a), sin(a)) * (4.0 if i % 2 == 0 else 1.8))
			draw_colored_polygon(yildiz, Tema.PEYNIR_SARISI)
			draw_polyline(yildiz + PackedVector2Array([yildiz[0]]), Color("b8902e"), 0.8)
			x += 8
		elif fiyat:
			var para := Vector2(x + 3, r.get_center().y)
			draw_circle(para, 3.5, Color("b8902e"))
			draw_circle(para, 2.6, Tema.PEYNIR_SARISI)
			x += 8
		else:  # alındı: elle çizilmiş tik
			var t := Vector2(x + 3, r.get_center().y)
			draw_polyline(PackedVector2Array([t + Vector2(-3, 0), t + Vector2(-0.9, 2.1), t + Vector2(3, -2.4)]), renk, 1.6)
			x += 8
		draw_string(font, Vector2(x, r.position.y + 10), yazi, HORIZONTAL_ALIGNMENT_LEFT, -1, boy, renk)
