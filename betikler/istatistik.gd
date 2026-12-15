extends RefCounted
## Oynanış istatistiklerinin özeti ve CSV'si (ilerleme.istatistik). Sayılar yalnızca oyuncunun kendi
## kaydında durur; CSV'yi oyuncu kendisi kopyalayıp paylaşır (ör. oynatma testinden sonra).

const Bolumler := preload("res://betikler/bolumler.gd")


## Tablo: her satır bir bölüm. Süre saniye, en_iyi bitmemişse boş.
static func csv(ilerleme) -> String:
	var satirlar := ["bolum,ad,deneme,bitis,geri_al,ipucu,sure_sn,en_iyi,en_kisa"]
	for no in range(1, Bolumler.sayi() + 1):
		var i: Dictionary = ilerleme.istatistigi(no)
		var en_iyi: int = ilerleme.en_iyi(no)
		satirlar.append("%d,%s,%d,%d,%d,%d,%d,%s,%d" % [no, Bolumler.LISTE[no - 1]["ad"], i["deneme"], i["bitis"],
				i["geri"], i["ipucu"], roundi(i["sure"]), str(en_iyi) if en_iyi > 0 else "",
				Bolumler.LISTE[no - 1]["en_kisa"]])
	return "\n".join(PackedStringArray(satirlar))


## Bütün bölümlerin toplamları: {"deneme", "bitis", "geri", "ipucu", "sure", "biten"}.
static func toplam(ilerleme) -> Dictionary:
	var t := {"biten": 0}
	for alan in ilerleme.ISTATISTIK:
		t[alan] = 0.0
	for no in range(1, Bolumler.sayi() + 1):
		var i: Dictionary = ilerleme.istatistigi(no)
		for alan in i:
			t[alan] += i[alan]
		if ilerleme.bitti_mi(no):
			t["biten"] += 1
	return t


## En çok süre harcanan n bölüm, çoktan aza: [bölüm no, ...]. Hiç oynanmamışlar yok.
static func en_zorlar(ilerleme, n := 3) -> Array:
	var oynanan := range(1, Bolumler.sayi() + 1).filter(func(no): return ilerleme.istatistigi(no)["sure"] > 0)
	oynanan.sort_custom(func(a, b): return ilerleme.istatistigi(a)["sure"] > ilerleme.istatistigi(b)["sure"])
	return oynanan.slice(0, n)


## "1 sa 12 dk", "7 dk", "40 sn".
static func sure_metni(saniye: float) -> String:
	var s := roundi(saniye)
	if s < 60:
		return TranslationServer.translate("%d sn") % s
	if s < 3600:
		return TranslationServer.translate("%d dk") % (s / 60)
	return TranslationServer.translate("%d sa %d dk") % [s / 3600, (s % 3600) / 60]
