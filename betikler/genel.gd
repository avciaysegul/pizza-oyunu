extends Node
## Bütün ekranların paylaştığı durum: oyuncunun ilerlemesi ve oynanacak bölüm.
## Proje ayarlarında "Genel" adıyla otomatik yüklenir (Proje > Proje Ayarları > Globals).

const Ilerleme := preload("res://betikler/ilerleme.gd")

const ANA_MENU := "res://sahneler/menu.tscn"
const BOLUM_SECME := "res://sahneler/bolum_secme.tscn"
const OYUN := "res://sahneler/oyun.tscn"
const AYARLAR := "res://sahneler/ayarlar.tscn"
const JENERIK := "res://sahneler/jenerik.tscn"

var ilerleme := Ilerleme.new()
var secili_bolum := 1


func _ready() -> void:
	ilerleme.yukle()


## Bölüm bitince çağrılır: ilerlemeyi kaydeder. Yeni rekorsa true döner.
func bolum_bitti(no: int, hamle: int) -> bool:
	var rekor := ilerleme.bolum_bitti(no, hamle)
	if rekor:
		ilerleme.kaydet()
	return rekor


func ekrana_git(sahne: String) -> void:
	get_tree().change_scene_to_file(sahne)
