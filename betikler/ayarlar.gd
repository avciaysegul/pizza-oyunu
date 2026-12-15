extends RefCounted
## Oyuncunun ayarları: müzik ve efekt sesi (0-1), tam ekran, dil, sade zemin ve az hareket. Dosyaya JSON olarak kaydedilir.
## Ayarları uygulayan (sesi kısan, pencereyi büyüten) betikler/ses.gd'dir; bu dosya yalnızca değerler.

const Ceviri := preload("res://betikler/ceviri.gd")

const DOSYA := "user://ayarlar.json"
const MUZIK := 0.6
const EFEKT := 0.8

var muzik := MUZIK
var efekt := EFEKT
var tam_ekran := false
var dil := Ceviri.varsayilan_dil()  # "tr" ya da "en"
## Zemin kırmızı-beyaz kareli yerine iki açık bej tonunda: kırmızı malzemeler (ketçap, domates, salam)
## zeminden ayrılsın, renkleri ayırt etmekte zorlananlar için.
var sade_zemin := false
## Ekran sarsıntısı, zıplayan ipucu oku, un bulutu ve açılan kartların büyümesi olmaz.
var az_hareket := false


func sozluk() -> Dictionary:
	return {"muzik": muzik, "efekt": efekt, "tam_ekran": tam_ekran, "dil": dil, "sade_zemin": sade_zemin,
			"az_hareket": az_hareket}


## sozluk()'ün tersi. Bozuk ya da eksik değerler varsayılanda kalır; ses 0-1 arasına sıkıştırılır.
func sozlukten(veri: Variant) -> void:
	muzik = MUZIK
	efekt = EFEKT
	tam_ekran = false
	dil = Ceviri.varsayilan_dil()
	sade_zemin = false
	az_hareket = false
	if not veri is Dictionary:
		return
	if veri.get("muzik") is float or veri.get("muzik") is int:
		muzik = clampf(veri["muzik"], 0.0, 1.0)
	if veri.get("efekt") is float or veri.get("efekt") is int:
		efekt = clampf(veri["efekt"], 0.0, 1.0)
	if veri.get("tam_ekran") is bool:
		tam_ekran = veri["tam_ekran"]
	if veri.get("dil") in Ceviri.DILLER:
		dil = veri["dil"]
	if veri.get("sade_zemin") is bool:
		sade_zemin = veri["sade_zemin"]
	if veri.get("az_hareket") is bool:
		az_hareket = veri["az_hareket"]


func kaydet(yol := DOSYA) -> bool:
	var dosya := FileAccess.open(yol, FileAccess.WRITE)
	if dosya == null:
		push_warning("Ayarlar kaydedilemedi: %s" % error_string(FileAccess.get_open_error()))
		return false
	dosya.store_string(JSON.stringify(sozluk(), "\t"))
	return true


## Dosyadan okur. Dosya yoksa ya da bozuksa varsayılan ayarlar kalır.
func yukle(yol := DOSYA) -> void:
	sozlukten(null)
	if not FileAccess.file_exists(yol):
		return
	var json := JSON.new()
	if json.parse(FileAccess.get_file_as_string(yol)) != OK:
		push_warning("Ayarlar dosyası bozuk, varsayılanlar kullanılıyor: %s" % json.get_error_message())
		return
	sozlukten(json.data)
