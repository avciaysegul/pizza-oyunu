extends SceneTree
## Testleri çalıştırır:
##     godot --headless --path . -s res://testler/calistir.gd
## 1. betikler/ altındaki her .gd dosyasının yüklendiğini (yazım hatası olmadığını) denetler.
## 2. testler/test_*.gd dosyalarındaki test_ ile başlayan her yöntemi çalıştırır.
## Bir şey kalırsa 1 koduyla çıkar; GitHub Actions bunu "başarısız" sayar.


func _initialize() -> void:
	var kalan := 0
	var toplam := 0

	for yol in _gd_dosyalari("res://betikler"):
		toplam += 1
		if load(yol) == null:
			kalan += 1
			printerr("  KALDI  %s yüklenemedi (yazım hatası olabilir)" % yol)

	for yol in _gd_dosyalari("res://testler"):
		if not yol.get_file().begins_with("test_"):
			continue
		var betik = load(yol)
		if betik == null or not betik.can_instantiate():
			toplam += 1
			kalan += 1
			printerr("  KALDI  %s yüklenemedi" % yol)
			continue
		var nesne = betik.new()
		for yontem in nesne.get_method_list():
			var ad: String = yontem.name
			if not ad.begins_with("test_"):
				continue
			toplam += 1
			nesne.hatalar.clear()
			nesne.call(ad)
			if nesne.hatalar.is_empty():
				print("  geçti  %s > %s" % [yol.get_file(), ad])
			else:
				kalan += 1
				for hata in nesne.hatalar:
					printerr("  KALDI  %s > %s: %s" % [yol.get_file(), ad, hata])

	print("%d denetimden %d tanesi kaldı." % [toplam, kalan])
	quit(1 if kalan > 0 or toplam == 0 else 0)


func _gd_dosyalari(dizin: String) -> Array[String]:
	var sonuc: Array[String] = []
	var d := DirAccess.open(dizin)
	if d == null:
		return sonuc
	for dosya in d.get_files():
		if dosya.ends_with(".gd"):
			sonuc.append(dizin.path_join(dosya))
	for alt in d.get_directories():
		sonuc.append_array(_gd_dosyalari(dizin.path_join(alt)))
	return sonuc
