extends "res://testler/temel_test.gd"
## Web sürümünün telefon ayarları (export_presets.cfg ve web/telefon.html).


func _web_ayarlari() -> Dictionary:
	var cfg := ConfigFile.new()
	esit(cfg.load("res://export_presets.cfg"), OK, "export_presets.cfg okunur")
	for bolum in cfg.get_sections():
		if cfg.get_value(bolum, "platform", "") == "Web":
			var secenekler := {}
			for anahtar in cfg.get_section_keys(bolum + ".options"):
				secenekler[anahtar] = cfg.get_value(bolum + ".options", anahtar)
			return secenekler
	return {}


func test_head_include_telefon_html_ile_ayni() -> void:
	var ayar := _web_ayarlari()
	var kaynak := FileAccess.get_file_as_string("res://web/telefon.html").strip_edges()
	esit(str(ayar.get("html/head_include", "")), kaynak, "html/head_include, web/telefon.html'in aynısı")
	dogru(kaynak.contains("yan-cevir") and kaynak.contains("requestFullscreen"), "yan çevir ekranı ve tam ekran")


func test_ana_ekrana_eklenince_yatay_tam_ekran() -> void:
	var ayar := _web_ayarlari()
	esit(ayar.get("progressive_web_app/enabled"), true, "ana ekrana eklenebilir")
	esit(ayar.get("progressive_web_app/display"), 0, "tam ekran açılır")
	esit(ayar.get("progressive_web_app/orientation"), 1, "yatay açılır")
	for boy in [144, 180, 512]:
		var yol: String = ayar.get("progressive_web_app/icon_%dx%d" % [boy, boy], "")
		dogru(ResourceLoader.exists(yol), "%d simgesi var" % boy)
