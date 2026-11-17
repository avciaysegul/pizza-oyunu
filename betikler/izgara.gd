extends RefCounted
## Mutfak ızgarası: hangi karede duvar var, aşçı bir adımda nereye gidebilir.
## Çizimden bağımsızdır; bu yüzden testlerle denenebilir.

var genislik: int
var yukseklik: int
var _duvarlar := {}  # Vector2i -> true


func _init(g: int, y: int) -> void:
	genislik = g
	yukseklik = y


func duvar_ekle(kare: Vector2i) -> void:
	_duvarlar[kare] = true


func duvar_mi(kare: Vector2i) -> bool:
	return _duvarlar.has(kare)


func icinde_mi(kare: Vector2i) -> bool:
	return kare.x >= 0 and kare.y >= 0 and kare.x < genislik and kare.y < yukseklik


func gecilebilir_mi(kare: Vector2i) -> bool:
	return icinde_mi(kare) and not duvar_mi(kare)


## Bir kare ilerlemeyi dener. Duvara ya da ızgaranın dışına çıkılamaz; o zaman yerinde kalır.
func hareket_et(konum: Vector2i, yon: Vector2i) -> Vector2i:
	var hedef := konum + yon
	return hedef if gecilebilir_mi(hedef) else konum
