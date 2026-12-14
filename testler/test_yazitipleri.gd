extends "res://testler/temel_test.gd"
## Yazı tiplerinde oyunda geçen Türkçe harfler var mı? Eksik harf başka bir yazı tipiyle çizilir
## ve yazının içinde sırıtır (Lilita One'da ş, ğ ve İ olmadığı için öyle olmuştu).

const Tema := preload("res://betikler/tema.gd")
const Bolumler := preload("res://betikler/bolumler.gd")
const Menu := preload("res://betikler/menu.gd")

const TURKCE := "çÇğĞıİöÖşŞüÜ"


func test_metin_yazisinda_turkce_harfler_var() -> void:
	var font: FontFile = Tema.baloo(Tema.METIN_KALINLIGI).base_font
	for harf in TURKCE:
		dogru(font.has_char(harf.unicode_at(0)), "Baloo 2'de '%s' var" % harf)


## Lilita One yalnızca tabelada; dükkânın adı ve "Açık" onun harfleriyle yazılabilmeli.
## Lilita One'da ş yok; menü tabelaya s yazıp çengelini kendisi çiziyor.
func test_tabela_yazilari_lilita_onede_var() -> void:
	var font: FontFile = Tema.LOGO_YAZISI
	for metin in [Menu.DUKKAN_ADI.replace("ş", "s"), "Açık"]:
		for harf in metin:
			dogru(font.has_char(harf.unicode_at(0)), "Lilita One'da '%s' var (%s)" % [harf, metin])


## Bölüm ve mutfak adları ekranda Baloo 2 ile yazılır; her harfi bulunmalı.
func test_bolum_adlarinin_harfleri_var() -> void:
	var font: FontFile = Tema.baloo(Tema.METIN_KALINLIGI).base_font
	var metinler: Array = Bolumler.MUTFAKLAR + Bolumler.MUTFAK_NOTLARI
	for bolum in Bolumler.LISTE:
		metinler.append(bolum["ad"])
	for metin in metinler:
		for harf in metin:
			dogru(font.has_char(harf.unicode_at(0)), "'%s' harfi var (%s)" % [harf, metin])
