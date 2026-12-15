extends Node
## Bütün ekranların paylaştığı durum: oyuncunun ilerlemesi ve oynanacak bölüm.
## Proje ayarlarında "Genel" adıyla otomatik yüklenir (Proje > Proje Ayarları > Globals).

const Ilerleme := preload("res://betikler/ilerleme.gd")
const Bolumler := preload("res://betikler/bolumler.gd")
const Gunluk := preload("res://betikler/gunluk.gd")
const Basarimlar := preload("res://betikler/basarimlar.gd")

const ANA_MENU := "res://sahneler/menu.tscn"
const BOLUM_SECME := "res://sahneler/bolum_secme.tscn"
const OYUN := "res://sahneler/oyun.tscn"
const AYARLAR := "res://sahneler/ayarlar.tscn"
const SIPARISLER := "res://sahneler/siparis_tahtasi.tscn"
const DUKKAN := "res://sahneler/dukkan.tscn"
const DUZENLEYICI := "res://sahneler/duzenleyici.tscn"

var ilerleme := Ilerleme.new()
var secili_bolum := 1
## Oynanan siparişin ilerleme.siparisler'deki sırası; sipariş oynanmıyorsa -1.
var aktif_siparis := -1
## Son sipariş bittiğinde sabrı tükenip tezgâhtan giden müşterilerin adları; tahta bir kez gösterir.
var sabri_bitenler: Array = []
## Sipariş tahtasından Geri ile dönülecek ekran: tahtaya nereden gelindiyse.
var tahtadan_donus := ANA_MENU
## Düzenleyicide çizilen harita (satırlar) ve yapanın onu pişirdiği en az hamle (0: henüz pişmedi).
var duzenlenen: Array = []
var duzenlenen_rekor := 0
## Oynanan özel bölüm düzenleyicinin kendi haritası mı (bitince rekor oraya yazılır)?
var ozel_kendi := false
## Web'de bağlantıyla gelen mutfak kodu; ana menü açılınca oynatılır ve silinir.
var gelen_kod := ""
## Son biten Günün Pizzası'nda seri için verilen bahşiş (günün ilk bitişi değilse 0).
var son_seri_bahsisi := 0


## Yeni kazanılan başarımları yazar ve kaydeder; id'lerini döndürür.
func basarimlari_denetle() -> Array:
	var yeniler := Basarimlar.guncelle(ilerleme, Gunluk.bugun())
	if not yeniler.is_empty():
		ilerleme.kaydet()
	return yeniler


func _ready() -> void:
	ilerleme.yukle()
	# Web'de paylaşılan bağlantı (?harita=PZ1...): oyun açılınca o mutfak oynatılır (bir kez).
	if OS.has_feature("web"):
		var kod: Variant = JavaScriptBridge.eval("new URLSearchParams(window.location.search).get('harita') || ''")
		if kod is String and kod != "":
			gelen_kod = kod
			JavaScriptBridge.eval("history.replaceState(null, '', window.location.pathname)")


## Bölüm bitince çağrılır: ilerlemeyi kaydeder. Yeni rekorsa true döner.
func bolum_bitti(no: int, hamle: int) -> bool:
	if no == Bolumler.OZEL_NO:
		var onceki: int = Bolumler.ozel.get("en_iyi", 0)
		if onceki == 0 or hamle < onceki:
			Bolumler.ozel["en_iyi"] = hamle
			if ozel_kendi:
				duzenlenen_rekor = hamle
			return true
		return false
	son_seri_bahsisi = 0
	if no == Bolumler.GUNLUK_NO:
		var bugun := Gunluk.bugun()
		var ilk_kez := ilerleme.gunluk_en_iyi(bugun) == -1
		var gunluk_rekor := ilerleme.gunluk_bitti(bugun, hamle)
		if ilk_kez:
			son_seri_bahsisi = Gunluk.seri_bahsisi(Gunluk.seri(ilerleme.gunluk, bugun))
			ilerleme.bahsis += son_seri_bahsisi
		ilerleme.kaydet()
		return gunluk_rekor
	ilerleme.say(no, "bitis")
	var rekor := ilerleme.bolum_bitti(no, hamle)
	ilerleme.kaydet()  # rekor olmasa da: istatistik değişti
	return rekor


## Bölümdeki en az hamle (Günün Pizzası'nda bugünkü); hiç bitmediyse -1.
func en_iyi(no: int) -> int:
	if no == Bolumler.OZEL_NO:
		return Bolumler.ozel.get("en_iyi", -1)
	return ilerleme.gunluk_en_iyi(Gunluk.bugun()) if no == Bolumler.GUNLUK_NO else ilerleme.en_iyi(no)


## Düzenleyicide yapılan (kendi: true) ya da paylaşılan bir bölümü oynatır.
func ozel_oyna(bilgi: Dictionary, kendi: bool) -> void:
	Bolumler.ozel = bilgi
	ozel_kendi = kendi
	aktif_siparis = -1
	secili_bolum = Bolumler.OZEL_NO
	ekrana_git(OYUN)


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
