extends RefCounted
## Oyunun bölümleri, sırayla. Haritalar ve en kısa çözümler belgeler/TASARIM.md > Haritalar'dan.
## Harita karakterleri için betikler/harita.gd'ye bakın.
##
##     var bolum := Bolumler.yukle(1)   # 1. bölüm, oynamaya hazır

const Harita := preload("res://betikler/harita.gd")
const Bolum := preload("res://betikler/bolum.gd")

## Mutfakların adları, sırayla (belgeler/TASARIM.md > Oynanış).
const MUTFAKLAR := ["Mahalle Pizzacısı", "Usta Mutfağı", "Kalabalık Akşam", "Gece Vardiyası"]
## Bölüm seçme ekranındaki menü kartında mutfak adının altında yazar.
const MUTFAK_NOTLARI := [
	"Zeytin, mısır, domates, fesleğen: ilk dolu pizzalar.",
	"Malzemeler bütün gelir: önce rendele, önce doğra.",
	"Yağlı zeminde her şey kayar, kedi yolu keser.",
	"Ketçap ve mayonez aynı pizzada, üstüne bolca malzeme.",
]
## Malzemelerin ekranda görünen adları (kodda Türkçe harfsiz yazılıyor).
const MALZEME_ADLARI := {
	"sos": "Sos", "mayonez": "Mayonez", "peynir": "Peynir", "mantar": "Mantar", "sucuk": "Sucuk",
	"zeytin": "Zeytin", "biber": "Biber", "domates": "Domates", "misir": "Mısır", "feslegen": "Fesleğen",
	"pesto": "Pesto", "bbq": "Barbekü sosu", "parmesan": "Parmesan", "gorgonzola": "Gorgonzola",
	"beyaz_peynir": "Beyaz peynir", "salam": "Salam", "jambon": "Jambon", "tavuk": "Tavuk", "ton": "Ton balığı",
	"karides": "Karides", "kavurma": "Kavurma", "pastirma": "Pastırma", "sogan": "Soğan", "ananas": "Ananas",
	"roka": "Roka", "jalapeno": "Jalapeño", "ispanak": "Ispanak", "yumurta": "Yumurta", "patlican": "Patlıcan",
	"enginar": "Enginar",
}
## Menü kartında bölümün altında yazan araçlar ve engeller: haritadaki karakter -> ad.
## Hamurun üstündeki katmanların sırası: önce soslar, sonra peynirler, sebzeler, etler... en üstte
## fırından sonra serpilenler (roka, parmesan). betikler/oyun.gd'deki MALZEME_RENKLERI de bu sırada.
const KATMAN_SIRASI := ["sos", "mayonez", "pesto", "bbq", "peynir", "gorgonzola", "beyaz_peynir", "domates",
		"patlican", "ispanak", "mantar", "enginar", "sucuk", "salam", "jambon", "tavuk", "kavurma", "pastirma",
		"ton", "karides", "biber", "sogan", "ananas", "jalapeno", "zeytin", "misir", "yumurta", "feslegen", "roka",
		"parmesan"]
const ETIKETLER := {"R": "rende", "B": "bıçak", "S": "soyacak", "V": "tava", "C": "çöp", "~": "yağlı zemin",
		"K": "kedi"}

## Her bölüm: mutfak numarası, menü kartındaki pizza adı, tarif, en kısa çözümün hamle sayısı (yıldızlar için),
## harita ve en kısa çözümün kendisi (↑↓←→; oyundaki "Çözümü izle" bunu oynatır, testler de bununla bitirir).
## Çözümü ve en_kisa'yı araclar/cozucu bulur.
const LISTE := [
	{
		"mutfak": 1,
		"ad": "Vejetaryen",
		"tarif": ["sos", "peynir", "zeytin", "misir"],
		"en_kisa": 29,
		"harita": [
			"########",
			"#@.....#",
			"#.s..i.#",
			"#..D...#",
			"#.z..p.#",
			"###F####",
		],
		"cozum": "↓→↑→↓↓←←↓→↑→→→→↓←←↑→→↑←←↑←↓↓↓",
	},
	{
		"mutfak": 1,
		"ad": "Margarita",
		"tarif": ["sos", "peynir", "domates", "feslegen"],
		"en_kisa": 32,
		"harita": [
			"#######",
			"#@....#",
			"#.p.s.#",
			"#.....#",
			"#.t.l.#",
			"#..D..#",
			"###F###",
		],
		"cozum": "↓→↑→↓↓↓↑←↓←↓→↑↑→→↓→↓←↑↑→↑←↑←↓↓↓↓",
	},
	{
		"mutfak": 1,
		"ad": "Funghi",
		"tarif": ["sos", "peynir", "mantar", "zeytin"],
		"en_kisa": 34,
		"harita": [
			"#########",
			"#@..#...#",
			"#.s.#.p.#",
			"#...D...#",
			"#.m...z.#",
			"###.#####",
			"###F#####",
		],
		"cozum": "→↓←↓→→→↓→↑→→↑←↑←↓↓→→↓←←←↑←←←↓→↑→↓↓",
	},
	{
		"mutfak": 1,
		"ad": "Ortolana",
		"tarif": ["sos", "mantar", "biber", "misir"],
		"en_kisa": 37,
		"harita": [
			"##########",
			"#@...#####",
			"#.s..#####",
			"#..b.D...F",
			"#..#m.####",
			"#....i####",
			"#.....####",
			"##########",
		],
		"cozum": "↓→↓→→↑↑←↓←↓→→←←↓↓↓→→→↑↑↓←↑↓←←↑↑→→→→→→",
	},
	{
		"mutfak": 1,
		"ad": "Karışık",
		"tarif": ["sos", "peynir", "sucuk", "biber", "zeytin"],
		"en_kisa": 49,
		"harita": [
			"#########",
			"#@..#...#",
			"#.s.#.u.#",
			"#...D...#",
			"##.##.###",
			"#..p..b.#",
			"#.z.....#",
			"#####F###",
		],
		"cozum": "→↓←↓→→→←←↓↓→→↓→↑↑↓↓→→↑←↓←↑↑↑→→↑←↑←↓↓↓↓←←←←↓→→→↑→↓",
	},
	{
		"mutfak": 2,
		"ad": "Akdeniz",
		"tarif": ["sos", "peynir", "domates", "zeytin"],
		"en_kisa": 39,
		"harita": [
			"########",
			"#......#",
			"#@P.RD.#",
			"#......#",
			"#.s..t.#",
			"#...z..#",
			"####F###",
		],
		"cozum": "→→→↑→→↓→↓↓↓←↑→↑↑←↓↓←←↓→←←←↑→→→↑→↓→↓←↑←↓",
	},
	{
		"mutfak": 2,
		"ad": "Vegana",
		"tarif": ["sos", "mantar", "biber", "misir"],
		"en_kisa": 46,
		"harita": [
			"#########",
			"#@..#...#",
			"#...BD..#",
			"#.G.#.i.#",
			"#.M.#.s.#",
			"#.......#",
			"#####F###",
		],
		"cozum": "↓↓↓→↑←↑→→→↓←↓↓→↑↑←↑→→↓↓↓→→→→↑←↑↓↓←↑↑→→↑←↑←↓↓↓↓",
	},
	{
		"mutfak": 2,
		"ad": "Siciliana",
		"tarif": ["sos", "peynir", "zeytin", "feslegen"],
		"en_kisa": 42,
		"harita": [
			"#########",
			"#@.u.C###",
			"####.####",
			"#.......#",
			"#.szPlR.#",
			"#...D...#",
			"####F####",
		],
		"cozum": "→→→↓↓→↓↑→→↓↓←←←→↑↑←←↓↑←↓←↓→→↑→→↑→↓→↓↓←←↑←↓",
	},
	{
		"mutfak": 2,
		"ad": "Diavola",
		"tarif": ["sos", "sucuk", "biber", "domates"],
		"en_kisa": 49,
		"harita": [
			"#########",
			"#@......#",
			"#..MB.G.#",
			"#..C#s..#",
			"#.U.#Dt.#",
			"#....F###",
			"#########",
		],
		"cozum": "→→→→↓↓↑↑←←↓←↓←↓↓→↑↑←↑→→→↑→→↓↓→→↓←↑→↑←←↑←←↓→↑→→↓↓↓",
	},
	{
		"mutfak": 2,
		"ad": "Capricciosa",
		"tarif": ["sos", "peynir", "mantar", "biber"],
		"en_kisa": 66,
		"harita": [
			"#########",
			"#@..#...#",
			"#..uBbP.#",
			"#..C#.R.#",
			"#.M.#D..#",
			"#.....s.#",
			"#####F###",
		],
		"cozum": "→→↓←↓←↓↓→→→→↑→→↑↑↑←↓↑←↓→→↓↓←←↓←←←↑↑←↑→→→←↓↓↓→→→↑→→↑←↑↑←←↓↓↓→→↓←↑←↓",
	},
	{
		"mutfak": 3,
		"ad": "New York",
		"tarif": ["sos", "peynir", "zeytin", "domates"],
		"en_kisa": 45,
		"harita": [
			"##########",
			"#@.......#",
			"#.s~~~~~D#",
			"#........#",
			"#..p..z..#",
			"#.t......#",
			"########F#",
		],
		"cozum": "↓→↓↓←↓→→→→↑→→↓→↑↑←↑↑→↓↓↓←←←↓→→←←←←←↑→→→→→↑→↓↓",
	},
	{
		"mutfak": 3,
		"ad": "Chicago",
		"tarif": ["sos", "peynir", "misir", "feslegen"],
		"en_kisa": 46,
		"harita": [
			"#########",
			"#@....#.#",
			"#.s~~~~~#",
			"####lD.##",
			"#..p..i.#",
			"#.......#",
			"#####F###",
		],
		"cozum": "→→↓→↓↓→↑←↑↑←←←↓→↑→→→↓↓↓↑→↓→↓←↑←←←↓→←←←↑→→→↑→↓↓",
	},
	{
		"mutfak": 3,
		"ad": "Detroit",
		"tarif": ["sos", "peynir", "zeytin", "biber"],
		"en_kisa": 36,
		"harita": [
			"###########",
			"#@..#:#####",
			"#.s.#:#####",
			"#..D.::::KF",
			"#.p.#######",
			"#.z.#######",
			"#..b#######",
			"#...#######",
			"###########",
		],
		"cozum": "↓↑↓↑↓→↑→↓↓↓↑←←↓↓→↑↓↓↓→↑↑↑←←↑→→→→→→→→",
	},
	{
		"mutfak": 3,
		"ad": "Bufala",
		"tarif": ["sos", "peynir", "domates", "zeytin"],
		"en_kisa": 36,
		"harita": [
			"##########",
			"#@.....K##",
			"#.s~~~~:~#",
			"#.t.p.D:##",
			"#.z...####",
			"#####.####",
			"#####F####",
		],
		"cozum": "↓↑↓→→↓→→↑↑→↓→↓←←←↑←←←↓→↑→↓←←↓→→→↑→↓↓",
	},
	{
		"mutfak": 3,
		"ad": "Calzone",
		"tarif": ["sos", "peynir", "zeytin", "biber"],
		"en_kisa": 44,
		"harita": [
			"##########",
			"#@.....K##",
			"#.s~~~~:~#",
			"#..b..D:##",
			"#.PzR#.###",
			"#...UC.###",
			"######F###",
		],
		"cozum": "↓→↓→→→←←←←↓↓→→↑↓←←↑→↑→→→←←←↓→↓→↑←↑↑→→↑↑→↓↓↓↓",
	},
	{
		"mutfak": 4,
		"ad": "Amerikan",
		"tarif": ["sos", "mayonez", "peynir", "misir"],
		"en_kisa": 27,
		"harita": [
			"#########",
			"#@......#",
			"#..sy...#",
			"#.......#",
			"#.p.D.i.#",
			"#.......#",
			"####F####",
		],
		"cozum": "→→↓↑→↓↓→→→↓←←←↑↑←↓←←↓→→↑→↓↓",
	},
	{
		"mutfak": 4,
		"ad": "Ranch",
		"tarif": ["sos", "mayonez", "feslegen", "domates"],
		"en_kisa": 40,
		"harita": [
			"##########",
			"#@.......#",
			"#.s~~~~~D#",
			"#.y......#",
			"#..l..t..#",
			"########F#",
		],
		"cozum": "↓→←↓↓→↑←↑→↑→→→→→→↓↓←←←↓→→↑←←←←←↓→→→→→↑→↓",
	},
	{
		"mutfak": 4,
		"ad": "Gurme",
		"tarif": ["sos", "mayonez", "peynir", "zeytin", "biber"],
		"en_kisa": 45,
		"harita": [
			"##########",
			"#@.....K##",
			"#.s~~~~:~#",
			"#.y...D:##",
			"#.P.R.####",
			"#.z.b.####",
			"#####F####",
		],
		"cozum": "↓→←↓→→→→↑↑→↓→↓←↑←↓↓↑←←←←↓→→↓→←↑←←↓→→→←↑→↑→→↓↓",
	},
]


## Haritada geçen araçlar ve engeller, ETIKETLER sırasıyla: ör. ["rende", "çöp"].
static func etiketler(no: int) -> Array:
	var metin := harita_metni(no)
	var sonuc := []
	for c in ETIKETLER:
		if c in metin:
			sonuc.append(ETIKETLER[c])
	return sonuc


## Bölümün ekranda görünen adı, seçili dilde.
static func bolum_adi(no: int) -> String:
	return TranslationServer.translate(LISTE[no - 1]["ad"])


## Mutfağın adı ve menü kartındaki notu, seçili dilde. mutfak: 1'den başlar.
static func mutfak_adi(mutfak: int) -> String:
	return TranslationServer.translate(MUTFAKLAR[mutfak - 1])


static func mutfak_notu(mutfak: int) -> String:
	return TranslationServer.translate(MUTFAK_NOTLARI[mutfak - 1])


## Pişmiş pizzanın üstündeki malzeme çizimleri (hamurun üstüne bu sırayla, sos en altta).
## Tarifte mayonez de varsa ketçap zikzak çizilir.
static func pizza_katmanlari(malzemeler: Array, tarif: Array) -> Array:
	var liste := []
	for ad in KATMAN_SIRASI:
		if ad in malzemeler:
			if ad == "sos":
				liste.append("ustu_sos_zikzak" if "mayonez" in tarif else "ustu_sos")
			else:
				liste.append("ustu_" + ad)
	return liste


static func malzeme_adi(ad: String) -> String:
	return TranslationServer.translate(MALZEME_ADLARI.get(ad, ad.capitalize()))


static func sayi() -> int:
	return LISTE.size()


## no: 1'den başlayan bölüm numarası.
static func harita_metni(no: int) -> String:
	return "\n".join(PackedStringArray(LISTE[no - 1]["harita"]))


## Bölümün en kısa çözümü, ok dizisi olarak (↑↓←→).
static func cozum(no: int) -> String:
	return LISTE[no - 1].get("cozum", "")


## no: 1'den başlayan bölüm numarası.
static func yukle(no: int) -> Bolum:
	return Harita.oku(harita_metni(no), LISTE[no - 1]["tarif"])


## Bölüm sonunda verilen yıldız (1-3). En kısa çözüm kadar hamle 3 yıldız; en kısa çözümün
## yarısından (yukarı yuvarlanır) fazla olmayan fazlalık 2 yıldız; daha fazlası 1 yıldız.
static func yildiz(no: int, hamle: int) -> int:
	var en_kisa: int = LISTE[no - 1]["en_kisa"]
	if hamle <= en_kisa:
		return 3
	if hamle <= iki_yildiz_siniri(no):
		return 2
	return 1


## 2 yıldız için en fazla kaç hamle yapılabilir.
static func iki_yildiz_siniri(no: int) -> int:
	var en_kisa: int = LISTE[no - 1]["en_kisa"]
	return en_kisa + ceili(en_kisa / 2.0)
