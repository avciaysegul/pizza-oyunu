extends RefCounted
## Canlı fırın ateşi: her karede yeniden çizilen, kıpırdayan alev dilleri ve yukarı uçuşan kıvılcımlar.
## Durum tutmaz; aynı zaman değeri hep aynı resmi verir. Kullanım: _draw içinde
##   Alev.ciz(self, taban, genislik, yukseklik, zaman)
## taban alevin alt ortası. Çizen düğüm her karede queue_redraw çağırmalı.

## Dıştan içe alev katmanları: renk, genişlik ve boy oranı, dil sayısı.
const KATMANLAR := [
	[Color("d8401a"), 1.0, 1.0, 4],
	[Color("ff8a1c"), 0.78, 0.82, 3],
	[Color("ffd23f"), 0.5, 0.58, 2],
	[Color("fff0b3"), 0.22, 0.3, 1],
]
const KIVILCIM_SAYISI := 7
const KIVILCIM_RENGI := Color("ffc23a")


## Alevi ve kıvılcımlarını çizer. tohum aynı ekrandaki iki alevin aynı kıpırdamasını önler.
static func ciz(tuval: CanvasItem, taban: Vector2, genislik: float, yukseklik: float,
		zaman: float, tohum := 0.0) -> void:
	_kor(tuval, taban, genislik, zaman, tohum)
	for i in KATMANLAR.size():
		var katman: Array = KATMANLAR[i]
		var noktalar := _dil_sekli(taban, genislik * katman[1], yukseklik * katman[2],
				katman[3], zaman, tohum + i * 1.37)
		tuval.draw_colored_polygon(noktalar, katman[0])
	_kivilcimlar(tuval, taban, genislik, yukseklik, zaman, tohum)


## Alevin dibindeki kızgın kor: yavaşça nabız gibi atan, yarı saydam bir parıltı.
static func _kor(tuval: CanvasItem, taban: Vector2, genislik: float, zaman: float, tohum: float) -> void:
	var nabiz := 0.5 + 0.5 * sin(zaman * 2.3 + tohum)
	for i in 3:
		var r := genislik * (0.5 - i * 0.12)
		var renk := Color("ff6a1a", 0.06 + 0.05 * nabiz + i * 0.04)
		tuval.draw_circle(taban + Vector2(0, -r * 0.85), r, renk)


## Bir alev katmanının çokgeni: alt kenarı hafif yuvarlak, üstünde sivri diller.
## Dillerin boyu ve yana savrulması birkaç sinüsün toplamıyla kıpırdar; ortadaki diller daha uzun.
static func _dil_sekli(taban: Vector2, genislik: float, yukseklik: float, dil: int,
		zaman: float, tohum: float) -> PackedVector2Array:
	var yari := genislik / 2.0
	var noktalar := PackedVector2Array()
	# Alt kenar: sağdan sola sığ bir yay
	for i in 7:
		var aci := PI * i / 6.0
		noktalar.append(taban + Vector2(cos(aci) * yari, sin(aci) * yukseklik * 0.1))
	# Üst kenar: soldan sağa, dil uçları ve aralarındaki çukurlar
	for j in dil:
		var orta := (j + 0.5) / dil  # 0..1
		var merkezlik := 1.0 - absf(orta - 0.5) * 2.0  # kenarda 0, ortada 1
		var titreme := 0.8 + 0.13 * sin(zaman * 7.3 + j * 2.1 + tohum) \
				+ 0.07 * sin(zaman * 13.7 + j * 5.3 + tohum * 1.9)
		var boy := yukseklik * (0.62 + 0.38 * merkezlik) * titreme
		var savrulma := genislik * 0.09 * sin(zaman * 4.1 + j * 1.7 + tohum * 0.7)
		var sol := -yari + genislik * j / dil
		var sag := -yari + genislik * (j + 1) / dil
		var x := lerpf(sol, sag, 0.5)
		if j == 0:
			noktalar.append(taban + Vector2(sol, -yukseklik * 0.12))
		noktalar.append(taban + Vector2(lerpf(sol, x, 0.55) + savrulma * 0.3, -boy * 0.45))
		noktalar.append(taban + Vector2(x + savrulma, -boy))
		noktalar.append(taban + Vector2(lerpf(x, sag, 0.45) + savrulma * 0.3, -boy * 0.45))
		if j < dil - 1:
			noktalar.append(taban + Vector2(sag, -yukseklik * (0.28 + 0.06 * sin(zaman * 5.0 + j + tohum))))
		else:
			noktalar.append(taban + Vector2(sag, -yukseklik * 0.12))
	return noktalar


## Alevden kopup yükselen, sağa sola salınarak sönen kıvılcımlar.
static func _kivilcimlar(tuval: CanvasItem, taban: Vector2, genislik: float, yukseklik: float,
		zaman: float, tohum: float) -> void:
	for i in KIVILCIM_SAYISI:
		var hiz := 0.55 + 0.11 * (i % 3)
		var evre := fposmod(zaman * hiz + i * 0.618 + tohum, 1.0)  # 0 doğdu, 1 söndü
		var x := (fposmod(i * 0.377 + tohum * 0.13, 1.0) - 0.5) * genislik * 0.7
		x += sin(zaman * 3.0 + i * 2.4) * genislik * 0.08 * evre
		var y := -yukseklik * (0.35 + 0.6 * evre)
		var renk := KIVILCIM_RENGI
		renk.a = (1.0 - evre) * minf(evre * 6.0, 1.0)
		tuval.draw_circle(taban + Vector2(x, y), maxf(genislik * 0.035 * (1.0 - evre * 0.5), 0.4), renk)
