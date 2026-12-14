extends RefCounted
## Oyun alanındaki her şeyin ekranda göründüğü yer: aşçı, hamur, kediler ve malzemeler kurallardaki
## yerlerine (bolum.gd) anında atlamaz, sabit hızla kayarak gider. Kurallara dokunmaz; yalnızca
## çizimin nereye yapılacağını tutar.
##
## Kullanım: bölüm yüklenince, geri alınınca ya da baştan başlanınca esitle() (her şey yerine oturur);
## her hamleden sonra hamleden_sonra() (itilen malzeme eski yerinden kaymaya başlar); her karede ilerlet().

const Bolum := preload("res://betikler/bolum.gd")

const KARE := 32.0
const ASCI_HIZI := KARE / 0.075  # piksel/saniye: bir kare 75 ms'de
const NESNE_HIZI := KARE / 0.06  # itilen ve yağda kayan şeyler biraz daha hızlı
const EN_UZUN_GECIKME := 0.12  # saniye: hızlı basılan tuşlarda aşçı bundan fazla geride kalmaz

var asci := Vector2.ZERO
var hamur := Vector2.ZERO
var kediler: Array[Vector2] = []
var malzemeler := {}  # Vector2i (kurallardaki kare) -> Vector2 (ekrandaki yer)
## Hamura giren ya da çöpe atılan malzemeler: kurallarda artık yoklar ama gittikleri yere varana
## kadar çizilirler. {"ad": String, "yer": Vector2, "hedef": Vector2}
var kaybolanlar: Array[Dictionary] = []

var _merkez: Callable  # Vector2i -> Vector2: karenin ekrandaki ortası


func _init(merkez: Callable) -> void:
	_merkez = merkez


## Her şeyi kurallardaki yerine anında koyar.
func esitle(bolum) -> void:
	asci = _merkez.call(bolum.asci)
	hamur = _merkez.call(bolum.hamur)
	kediler.clear()
	for i in bolum.kediler.size():
		kediler.append(_merkez.call(bolum.kedi_konumu(i)))
	malzemeler.clear()
	for kare in bolum.malzemeler:
		malzemeler[kare] = _merkez.call(kare)
	kaybolanlar.clear()


## Bir hamle yapıldıktan sonra: yerini değiştiren malzeme ekrandaki eski yerinden kaymaya devam eder.
## Bir hamlede en çok bir malzeme yer değiştirir (itilen). Hamura giren ya da çöpe atılan malzeme
## yon doğrultusunda hamura ya da çöpe kadar kayar, orada kaybolur.
func hamleden_sonra(bolum, onceki_malzemeler: Dictionary, yon: Vector2i) -> void:
	var giden: Array = []
	var gelen: Array = []
	for kare in onceki_malzemeler:
		if not bolum.malzemeler.has(kare):
			giden.append(kare)
	for kare in bolum.malzemeler:
		if not onceki_malzemeler.has(kare):
			gelen.append(kare)
	if giden.size() == 1 and gelen.size() == 1:
		malzemeler[gelen[0]] = malzemeler.get(giden[0], _merkez.call(giden[0]))
	if gelen.is_empty():
		for kare in giden:
			kaybolanlar.append({"ad": onceki_malzemeler[kare], "hedef": _merkez.call(_varis(bolum, kare, yon)),
					"yer": malzemeler.get(kare, _merkez.call(kare))})
	for kare in giden:
		if not kare in gelen:
			malzemeler.erase(kare)
	for kare in bolum.malzemeler:
		if not malzemeler.has(kare):
			malzemeler[kare] = _merkez.call(kare)
	while kediler.size() < bolum.kediler.size():
		kediler.append(_merkez.call(bolum.kedi_konumu(kediler.size())))


## Kaybolan malzemenin gittiği kare: yon doğrultusundaki ilk hamur ya da çöp; yağda kaymış olabilir.
func _varis(bolum, kare: Vector2i, yon: Vector2i) -> Vector2i:
	var k := kare
	for i in 32:
		k += yon
		if k == bolum.hamur or bolum.istasyon(k) == Bolum.COP or not bolum.izgara.gecilebilir_mi(k):
			return k
	return kare + yon


## Her şeyi hedefine doğru bir kare zamanı kadar yürütür. Hâlâ hareket eden bir şey varsa true.
func ilerlet(bolum, delta: float) -> bool:
	var hareket := false
	var hedef: Vector2 = _merkez.call(bolum.asci)
	var hiz := maxf(ASCI_HIZI, asci.distance_to(hedef) / EN_UZUN_GECIKME)
	asci = asci.move_toward(hedef, hiz * delta)
	hareket = hareket or asci != hedef
	hedef = _merkez.call(bolum.hamur)
	hamur = hamur.move_toward(hedef, NESNE_HIZI * delta)
	hareket = hareket or hamur != hedef
	for i in kediler.size():
		hedef = _merkez.call(bolum.kedi_konumu(i))
		kediler[i] = kediler[i].move_toward(hedef, ASCI_HIZI * delta)
		hareket = hareket or kediler[i] != hedef
	for kare in malzemeler:
		hedef = _merkez.call(kare)
		malzemeler[kare] = (malzemeler[kare] as Vector2).move_toward(hedef, NESNE_HIZI * delta)
		hareket = hareket or malzemeler[kare] != hedef
	for giden in kaybolanlar:
		giden["yer"] = (giden["yer"] as Vector2).move_toward(giden["hedef"], NESNE_HIZI * delta)
	kaybolanlar = kaybolanlar.filter(func(g: Dictionary) -> bool: return g["yer"] != g["hedef"])
	hareket = hareket or not kaybolanlar.is_empty()
	return hareket
