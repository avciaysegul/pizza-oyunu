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
	"Sos, peynir, mantar ve sucukla ilk pizzalar.",
	"Malzemeler bütün gelir: önce rendele, önce doğra.",
	"Yağlı zeminde her şey kayar, kedi yolu keser.",
	"Ketçap ve mayonez aynı pizzada.",
]
## Menü kartında bölümün altında yazan araçlar ve engeller: haritadaki karakter -> ad.
const ETIKETLER := {"R": "rende", "B": "bıçak", "C": "çöp", "~": "yağlı zemin", "K": "kedi"}

## Her bölüm: mutfak numarası, menü kartındaki pizza adı, tarif, en kısa çözümün hamle sayısı (yıldızlar için) ve harita.
const LISTE := [
	{
		"mutfak": 1,
		"ad": "İlk Pizza",
		"tarif": ["sos"],
		"en_kisa": 6,
		"harita": [
			"#######",
			"#.....#",
			"#@s.D.#",
			"#.....#",
			"#...F.#",
			"#######",
		],
	},
	{
		"mutfak": 1,
		"ad": "Peynirli Klasik",
		"tarif": ["sos", "peynir"],
		"en_kisa": 15,
		"harita": [
			"#######",
			"#@....#",
			"#.p.s.#",
			"#.....#",
			"#..D..#",
			"###F###",
		],
	},
	{
		"mutfak": 1,
		"ad": "Duvarın Ardında",
		"tarif": ["sos", "peynir"],
		"en_kisa": 22,
		"harita": [
			"#########",
			"#@..#...#",
			"#.s.#.p.#",
			"#...D...#",
			"#.......#",
			"###.#####",
			"###F#####",
		],
	},
	{
		"mutfak": 1,
		"ad": "Mantarlı Koridor",
		"tarif": ["sos", "mantar"],
		"en_kisa": 23,
		"harita": [
			"##########",
			"#@...#####",
			"#.s..#####",
			"#....D...F",
			"#..#m.####",
			"#.....####",
			"##########",
		],
	},
	{
		"mutfak": 1,
		"ad": "Sucuklu Üçlü",
		"tarif": ["sos", "peynir", "sucuk"],
		"en_kisa": 36,
		"harita": [
			"#########",
			"#@..#...#",
			"#.s.#.u.#",
			"#...D...#",
			"##.##.###",
			"#..p....#",
			"#####F###",
		],
	},
	{
		"mutfak": 2,
		"ad": "Taze Rende",
		"tarif": ["sos", "peynir"],
		"en_kisa": 18,
		"harita": [
			"#########",
			"#.......#",
			"#@P.RD..#",
			"#.......#",
			"#..s....#",
			"#.......#",
			"#####F###",
		],
	},
	{
		"mutfak": 2,
		"ad": "İnce Dilim Mantar",
		"tarif": ["sos", "mantar"],
		"en_kisa": 29,
		"harita": [
			"#########",
			"#@..#...#",
			"#...BD..#",
			"#...#...#",
			"#.M.#.s.#",
			"#.......#",
			"#####F###",
		],
	},
	{
		"mutfak": 2,
		"ad": "Fazla Sucuk",
		"tarif": ["sos", "peynir"],
		"en_kisa": 26,
		"harita": [
			"#########",
			"#@.u.C###",
			"####.####",
			"#.......#",
			"#.s.P.R.#",
			"#...D...#",
			"####F####",
		],
	},
	{
		"mutfak": 2,
		"ad": "Yanlış Malzeme",
		"tarif": ["sos", "sucuk"],
		"en_kisa": 30,
		"harita": [
			"########",
			"#@.....#",
			"#..MB.##",
			"#..C#s##",
			"#.U.#D##",
			"#....F##",
			"########",
		],
	},
	{
		"mutfak": 2,
		"ad": "Ustanın Üçlüsü",
		"tarif": ["sos", "peynir", "mantar"],
		"en_kisa": 48,
		"harita": [
			"#########",
			"#@..#...#",
			"#..uB.P.#",
			"#..C#.R.#",
			"#.M.#D..#",
			"#.....s.#",
			"#####F###",
		],
	},
	{
		"mutfak": 3,
		"ad": "Kaygan Zemin",
		"tarif": ["sos", "peynir"],
		"en_kisa": 21,
		"harita": [
			"##########",
			"#@.......#",
			"#.s~~~~~D#",
			"#........#",
			"#..p.....#",
			"#........#",
			"########F#",
		],
	},
	{
		"mutfak": 3,
		"ad": "Durmayan Sos",
		"tarif": ["sos", "peynir"],
		"en_kisa": 32,
		"harita": [
			"#########",
			"#@....#.#",
			"#.s~~~~~#",
			"####.D.##",
			"#..p....#",
			"#.......#",
			"#####F###",
		],
	},
	{
		"mutfak": 3,
		"ad": "Kedili Mutfak",
		"tarif": ["sos", "peynir"],
		"en_kisa": 22,
		"harita": [
			"###########",
			"#@..#:#####",
			"#.s.#:#####",
			"#..D.::::KF",
			"#.p.#######",
			"#...#######",
			"###########",
		],
	},
	{
		"mutfak": 3,
		"ad": "Kedi Usulü",
		"tarif": ["sos", "peynir"],
		"en_kisa": 20,
		"harita": [
			"##########",
			"#@.....K##",
			"#.s~~~~:~#",
			"###.p.D:##",
			"#####.####",
			"#####.####",
			"#####F####",
		],
	},
	{
		"mutfak": 3,
		"ad": "Her Şeyden Biraz",
		"tarif": ["sos", "peynir"],
		"en_kisa": 26,
		"harita": [
			"##########",
			"#@.....K##",
			"#.s~~~~:~#",
			"###...D:##",
			"#.P.R#.###",
			"#...UC.###",
			"######F###",
		],
	},
	{
		"mutfak": 4,
		"ad": "Bir Ketçap Bir Mayonez",
		"tarif": ["sos", "mayonez"],
		"en_kisa": 13,
		"harita": [
			"########",
			"#@.....#",
			"#..sy..#",
			"#......#",
			"#..D...#",
			"###F####",
		],
	},
	{
		"mutfak": 4,
		"ad": "Kayan Soslar",
		"tarif": ["sos", "mayonez"],
		"en_kisa": 20,
		"harita": [
			"##########",
			"#@.......#",
			"#.s~~~~~D#",
			"#.y......#",
			"#........#",
			"########F#",
		],
	},
	{
		"mutfak": 4,
		"ad": "Gece Yarısı Pizzası",
		"tarif": ["sos", "mayonez", "peynir"],
		"en_kisa": 31,
		"harita": [
			"##########",
			"#@.....K##",
			"#.s~~~~:~#",
			"#.y...D:##",
			"#.P.R.####",
			"#####.####",
			"#####F####",
		],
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


static func sayi() -> int:
	return LISTE.size()


## no: 1'den başlayan bölüm numarası.
static func harita_metni(no: int) -> String:
	return "\n".join(PackedStringArray(LISTE[no - 1]["harita"]))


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
