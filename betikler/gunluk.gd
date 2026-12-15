extends RefCounted
## Günün Pizzası: her gün herkese aynı, kısa bir bölüm. Bölümler bu havuzdan sırayla gelir
## (araclar/cozucu'nun üreticisiyle, bolumler.gd'deki tariflerden üretildi; hepsi çözücüyle çözüldü).
## Oyunda bölüm numarası Bolumler.GUNLUK_NO'dur; rekorlar ilerleme.gunluk'ta tarihe göre durur.

## Havuzun ilk bölümünün günü; sonraki günler sırayla sonraki bölümleri alır, havuz bitince başa döner.
const BASLANGIC := "2026-12-15"

const LISTE := [
	{"ad": "Mexicana", "tarif": ["sos", "peynir", "tavuk", "jalapeno", "misir"], "en_kisa": 36,
		"harita": ["#########", "###F.q..#", "#.s..pa@#", "#...Di..#", "#....####", "#########"],
		"cozum": "↓←←→→↑↑←↓→↓←←←↓←↑←←↑→→↓→→→↑←↓←↑→→↑←←"},
	{"ad": "Fiorentina", "tarif": ["sos", "peynir", "ispanak", "yumurta"], "en_kisa": 42,
		"harita": ["#########", "#..F#...#", "#@p...D.#", "#.4ds...#", "#~~..####", "#########"],
		"cozum": "→→→→←←←←↓↓→↑↓→→↑←↑→→↑→→↓←←←↓↓←←←↑↑→←↓→↓→↑↑"},
	{"ad": "Fiorentina", "tarif": ["sos", "peynir", "ispanak", "yumurta"], "en_kisa": 42,
		"harita": ["########", "####..##", "###.@4##", "#.#d.p.#", "#...D..#", "#.s...##", "###F####"],
		"cozum": "↓↓→↓←↑↑↑←↓↓←←↓→↑→→→→↑←←↑↑→↓←←↓↓→→→↑←←↑←↓↓↓"},
	{"ad": "Marinara Gamberi", "tarif": ["sos", "karides", "domates", "feslegen"], "en_kisa": 39,
		"harita": ["##########", "#...~....#", "#.ks.DTB.#", "##F@.~l..#", "##########"],
		"cozum": "→↑↑→↓→↑→→↓↓←←↑↑→↓→↓↓←←←←↑↑←↓↑←←↓→↑→↓→↓←"},
]


## Bugünün tarihi, bu bilgisayarın saatine göre: "2026-12-15".
static func bugun() -> String:
	return Time.get_date_string_from_system()


## tarih'in BASLANGIC'tan kaç gün sonra olduğu (önceyse eksi).
static func gun_sirasi(tarih: String) -> int:
	var fark := Time.get_unix_time_from_datetime_string(tarih + "T12:00:00") \
			- Time.get_unix_time_from_datetime_string(BASLANGIC + "T12:00:00")
	return roundi(fark / 86400.0)


## O günün bölümü (bolumler.gd'deki LISTE biçiminde; mutfak 0).
static func bolum(tarih := "") -> Dictionary:
	if tarih == "":
		tarih = bugun()
	var b: Dictionary = LISTE[posmod(gun_sirasi(tarih), LISTE.size())].duplicate()
	b["mutfak"] = 0
	return b
