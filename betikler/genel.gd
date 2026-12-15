extends Node
## Bütün ekranların paylaştığı durum: oyuncunun ilerlemesi ve oynanacak bölüm.
## Proje ayarlarında "Genel" adıyla otomatik yüklenir (Proje > Proje Ayarları > Globals).

const Ilerleme := preload("res://betikler/ilerleme.gd")
const Bolumler := preload("res://betikler/bolumler.gd")
const Gunluk := preload("res://betikler/gunluk.gd")

const ANA_MENU := "res://sahneler/menu.tscn"
const BOLUM_SECME := "res://sahneler/bolum_secme.tscn"
const OYUN := "res://sahneler/oyun.tscn"
const AYARLAR := "res://sahneler/ayarlar.tscn"
const SIPARISLER := "res://sahneler/siparis_tahtasi.tscn"
const DUKKAN := "res://sahneler/dukkan.tscn"

var ilerleme := Ilerleme.new()
var secili_bolum := 1
## Oynanan siparişin ilerleme.siparisler'deki sırası; sipariş oynanmıyorsa -1.
var aktif_siparis := -1
## Son sipariş bittiğinde sabrı tükenip tezgâhtan giden müşterilerin adları; tahta bir kez gösterir.
var sabri_bitenler: Array = []
## Sipariş tahtasından Geri ile dönülecek ekran: tahtaya nereden gelindiyse.
var tahtadan_donus := ANA_MENU


func _ready() -> void:
	ilerleme.yukle()


## Bölüm bitince çağrılır: ilerlemeyi kaydeder. Yeni rekorsa true döner.
func bolum_bitti(no: int, hamle: int) -> bool:
	var rekor := ilerleme.gunluk_bitti(Gunluk.bugun(), hamle) if no == Bolumler.GUNLUK_NO \
			else ilerleme.bolum_bitti(no, hamle)
	if rekor:
		ilerleme.kaydet()
	return rekor


## Bölümdeki en az hamle (Günün Pizzası'nda bugünkü); hiç bitmediyse -1.
func en_iyi(no: int) -> int:
	return ilerleme.gunluk_en_iyi(Gunluk.bugun()) if no == Bolumler.GUNLUK_NO else ilerleme.en_iyi(no)


## Bugünün Günün Pizzası'nı oynatır.
func gunun_pizzasi() -> void:
	aktif_siparis = -1
	secili_bolum = Bolumler.GUNLUK_NO
	ekrana_git(OYUN)


## Tahtadaki bir siparişi alır: bölümü onun bölümü yapıp oyuna geçer.
## Sipariş tahtasını açar; Geri ile nereden ise oraya dönülür.
func tahtaya_git(nereden: String) -> void:
	tahtadan_donus = nereden
	ekrana_git(SIPARISLER)


func siparis_al(sira: int) -> void:
	aktif_siparis = sira
	secili_bolum = ilerleme.siparisler[sira]["bolum"]
	ekrana_git(OYUN)


func ekrana_git(sahne: String) -> void:
	get_tree().change_scene_to_file(sahne)
