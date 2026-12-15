extends RefCounted
## İpucu: bölümün kayıtlı en kısa çözümüne göre sıradaki hamle.
##
##     var ipucu := Ipucu.bul(bolum_no, bolum)
##     # {"yon": Vector2i.UP}           oyuncu çözüm yolunda: sıradaki hamle
##     # {"geri": 3}                    yoldan çıkmış: 3 hamle geri alınca yola döner
##     # {"bastan": true}               geçmişte de yol yok: baştan başlamalı
##
## Çözüm yolu, kayıtlı çözüm baştan oynanırken geçilen durumlardır. Oyuncu bu durumlardan birindeyse
## sıradaki hamle bellidir; değilse geri al geçmişinde yola dönülen en yakın durum aranır.

const Bolumler := preload("res://betikler/bolumler.gd")

const OKLAR := {"↑": Vector2i.UP, "↓": Vector2i.DOWN, "←": Vector2i.LEFT, "→": Vector2i.RIGHT}
## İpucu almanın bedeli: hamle sayısına eklenir (yıldızlar hamle sayısıyla verilir).
const BEDEL := 3


## Çözüm yolundaki durumların anahtarı -> o durumdan sonraki hamle. Aynı durum yolda iki kez
## geçerse sonraki geçişin hamlesi alınır (oyuncuyu sona daha yakın götürür).
static func yol(no: int) -> Dictionary:
	var cozum := Bolumler.cozum(no)
	var b := Bolumler.yukle(no)
	var sonraki := {}
	for i in cozum.length():
		sonraki[b.anahtar()] = OKLAR[cozum[i]]
		b.hamle_yap(OKLAR[cozum[i]])
	return sonraki


static func bul(no: int, bolum, yol_ := {}) -> Dictionary:
	var sonraki := yol_ if not yol_.is_empty() else yol(no)
	var simdi: String = bolum.anahtar()
	if sonraki.has(simdi):
		return {"yon": sonraki[simdi]}
	var gecmis: Array = bolum.gecmis_anahtarlari()
	for i in gecmis.size():
		if sonraki.has(gecmis[i]):
			return {"geri": i + 1}
	return {"bastan": true}
