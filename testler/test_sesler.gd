extends "res://testler/temel_test.gd"

const Ses := preload("res://betikler/ses.gd")

const KLASOR := "res://varliklar/sesler"


## Klasördeki her ses dosyasının adı oyunun tanıdığı bir ad olmalı (yanlış yazılan ad hiç çalmaz)
## ve dosya ses olarak yüklenebilmeli.
func test_ses_dosyalari_taninir_ve_yuklenir() -> void:
	var sayi := 0
	for dosya in DirAccess.get_files_at(KLASOR):
		var uzanti := dosya.get_extension()
		if uzanti not in ["ogg", "wav"]:
			continue
		sayi += 1
		var ad := dosya.get_basename()
		dogru(ad in Ses.ADLAR, "%s bilinen bir ses adı" % dosya)
		dogru(load(KLASOR.path_join(dosya)) is AudioStream, "%s yüklendi" % dosya)
	dogru(sayi > 0, "klasörde ses var")
