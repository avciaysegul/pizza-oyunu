extends RefCounted
## Bütün test dosyalarının temeli. Test dosyası şöyle başlar:
##     extends "res://testler/temel_test.gd"
## ve içindeki test_ ile başlayan her yöntem bir test olarak çalışır.

var hatalar: Array[String] = []


func esit(gelen, beklenen, aciklama := "") -> void:
	if gelen != beklenen:
		hatalar.append("%s: beklenen %s, gelen %s" % [aciklama, beklenen, gelen])


func dogru(kosul: bool, aciklama := "") -> void:
	if not kosul:
		hatalar.append("%s: doğru olmalıydı" % aciklama)


func yanlis(kosul: bool, aciklama := "") -> void:
	if kosul:
		hatalar.append("%s: yanlış olmalıydı" % aciklama)
