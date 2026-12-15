extends RefCounted
## Oyunun bölümleri, sırayla. Haritalar ve en kısa çözümler belgeler/TASARIM.md > Haritalar'dan.
## Harita karakterleri için betikler/harita.gd'ye bakın.
##
##     var bolum := Bolumler.yukle(1)   # 1. bölüm, oynamaya hazır

const Harita := preload("res://betikler/harita.gd")
const Bolum := preload("res://betikler/bolum.gd")
const Gunluk := preload("res://betikler/gunluk.gd")

## Günün Pizzası'nın bölüm numarası: LISTE'de değil, Gunluk'tan gelir (bilgi()).
const GUNLUK_NO := 1000
## Düzenleyicide yapılan ya da paylaşılan bir bölümün numarası; bilgileri ozel'de.
const OZEL_NO := 1001
static var ozel := {}

## Mutfakların adları, sırayla (belgeler/TASARIM.md > Oynanış).
const MUTFAKLAR := ["Mahalle Pizzacısı", "Usta Mutfağı", "Kalabalık Akşam", "Gece Vardiyası", "Kasap Tezgâhı",
		"Deniz Kenarı", "Bahçe Mutfağı", "Peynir Mahzeni"]
## Bölüm seçme ekranındaki menü kartında mutfak adının altında yazar.
const MUTFAK_NOTLARI := [
	"Zeytin, mısır, domates, fesleğen: ilk dolu pizzalar.",
	"Malzemeler bütün gelir: önce rendele, önce doğra.",
	"Yağlı zeminde her şey kayar, kedi yolu keser.",
	"Ketçap ve mayonez aynı pizzada, üstüne bolca malzeme.",
	"Soyacak soğanı soyar, tavada tavuk pişer.",
	"Karidesi soy, ton balığını unutma; yer yine kaygan.",
	"Pesto, ıspanak, enginar: tavada yumurta kırılır.",
	"Dört peynir, bir rende: parmesanı ve beyaz peyniri rendele.",
]
## Bir mutfağın ilk bölümü ilk kez açılınca çıkan tanıtım kartı: o mutfakta yeni olanların resimleri
## (varliklar/cizimler'deki adlarla) ve altlarındaki yazılar, sonra kısa bir açıklama.
const MUTFAK_TANITIMLARI := {
	2: {"resimler": [["blok_peynir", "Blok peynir"], ["rende", "Rende"], ["butun_mantar", "Bütün mantar"],
			["bicak", "Bıçak"], ["cop", "Çöp"]],
		"metin": "Peyniri rendeye, mantarı bıçağa it. İşlenen malzeme istasyonda kalır, bir kez daha it."},
	3: {"resimler": [["yagli", "Yağlı zemin"], ["kedi", "Kedi"]],
		"metin": "Yağlı zemine itilen malzeme bir yere çarpana kadar kayar. Kedi her hamlede bir kare yürür."},
	4: {"resimler": [["sos", "Ketçap"], ["mayonez", "Mayonez"]],
		"metin": "Bu pizzalarda ketçap ve mayonez birlikte: iki sosu da hamura it."},
	5: {"resimler": [["butun_sogan", "Bütün soğan"], ["soyacak", "Soyacak"], ["butun_tavuk", "Çiğ tavuk"],
			["tava", "Tava"]],
		"metin": "Soyacak soğanı, ananası ve karidesi soyar; tavada tavuk pişer, yumurta kırılır."},
	6: {"resimler": [["butun_karides", "Kabuklu karides"], ["soyacak", "Soyacak"], ["ton", "Ton balığı"],
			["yagli", "Yağlı zemin"]],
		"metin": "Karidesi önce soyacağa götür. Deniz kenarında yer kaygan: malzemeler kayar."},
	7: {"resimler": [["pesto", "Pesto"], ["butun_yumurta", "Yumurta"], ["tava", "Tava"], ["ispanak", "Ispanak"]],
		"metin": "Pesto kırmızı sosun yerine sürülür. Yumurtayı tavada kır, sonra pizzaya it."},
	8: {"resimler": [["blok_parmesan", "Blok parmesan"], ["blok_beyaz_peynir", "Blok beyaz peynir"],
			["rende", "Rende"], ["gorgonzola", "Gorgonzola"]],
		"metin": "Parmesan da beyaz peynir de rendeye gider. Tek rendeyle iki peyniri sırayla işle."},
}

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
	{
		"mutfak": 5,
		"ad": "Cipolla",
		"tarif": ["sos", "peynir", "sogan"],
		"en_kisa": 26,
		"harita": [
			"#####F##",
			"#..s..@#",
			"#..pD..#",
			"##.SN.##",
			"##...###",
			"########",
		],
		"cozum": "↓←↓←↓←←↑↑→←↓→↓→→↑↑←←↑→→↓→↑",
	},
	{
		"mutfak": 5,
		"ad": "Pollo",
		"tarif": ["sos", "peynir", "tavuk"],
		"en_kisa": 32,
		"harita": [
			"########",
			"#.....F#",
			"#.DAsV##",
			"#..p@.##",
			"#...####",
			"########",
		],
		"cozum": "←↓←↑↑←↑→→←↓↓→→↑↓←←↑→↑→←↓→↓→↑←↑↑→",
	},
	{
		"mutfak": 5,
		"ad": "Prosciutto Cotto",
		"tarif": ["sos", "peynir", "jambon", "mantar"],
		"en_kisa": 35,
		"harita": [
			"########",
			"#F.p.j.#",
			"#......#",
			"#.MBsD.#",
			"#@....##",
			"########",
		],
		"cozum": "↑→↓→→→↑→↑←↓↓←↑↑←←↑→↓←↓→↓→→↑↑→→↑←←←←",
	},
	{
		"mutfak": 5,
		"ad": "Pepperoni",
		"tarif": ["sos", "peynir", "salam"],
		"en_kisa": 32,
		"harita": [
			"########",
			"###....#",
			"#.Dpe..#",
			"#...s..#",
			"#..@...#",
			"#####F##",
		],
		"cozum": "→→↑←←→→↑↑←↓←↓↓←↑←↑→→↓↓→↑←↑→↑→↓↓↓",
	},
	{
		"mutfak": 5,
		"ad": "Barbekü Tavuk",
		"tarif": ["bbq", "peynir", "tavuk", "sogan"],
		"en_kisa": 44,
		"harita": [
			"###F######",
			"#........#",
			"#....pD.##",
			"#.nxA.V.##",
			"###..@####",
			"##########",
		],
		"cozum": "←←↑→→←↑→↑→→↓↓←↑←↑←←←←↓←↓→↑→→↓↓→↑↑→↑←←↓↓↓←↑↑↑",
	},
	{
		"mutfak": 5,
		"ad": "Mexicana",
		"tarif": ["sos", "peynir", "tavuk", "jalapeno", "misir"],
		"en_kisa": 48,
		"harita": [
			"##########",
			"####...###",
			"##@AVi.###",
			"#..Ds....#",
			"#.q....p.#",
			"#.#F#.####",
			"##########",
		],
		"cozum": "→↓←←↓→→→→↑→→→↓←←↑↑↑←↓↓←←↑→←↓←↓→→→↑→→↑↑←↓↓→↓←←↑←↓",
	},
	{
		"mutfak": 5,
		"ad": "Hawaii",
		"tarif": ["sos", "peynir", "jambon", "ananas"],
		"en_kisa": 45,
		"harita": [
			"########",
			"#...####",
			"#.DS##F#",
			"#.H....#",
			"#@.psj.#",
			"#......#",
			"########",
		],
		"cozum": "↑→←↑↑→↓←↓↓↓→→→↑←↑↓→→↑←←↓↓←↑←↑→↑↑→↓←↓↓→→→↓↓→↑↑",
	},
	{
		"mutfak": 5,
		"ad": "Etli Şölen",
		"tarif": ["sos", "peynir", "salam", "jambon", "sucuk"],
		"en_kisa": 45,
		"harita": [
			"#####F##",
			"#@.u..##",
			"#.jB..##",
			"#.D.p.##",
			"##.E.s.#",
			"##.....#",
			"########",
		],
		"cozum": "→↓←↓→↓↓→→→↑↑←↓←↓←↑↑→↓→↑←←←↑→→↓→→↑↓←←↑↑→→↓↓→↑↑",
	},
	{
		"mutfak": 6,
		"ad": "Gamberetti",
		"tarif": ["sos", "peynir", "karides", "feslegen"],
		"en_kisa": 34,
		"harita": [
			"########",
			"##.~.###",
			"##~..p.#",
			"#..SD..#",
			"##FJls.#",
			"#@~..###",
			"########",
		],
		"cozum": "→→↑↓→↑↑→→↑←←↑←←↓→↑→↓↓→→↓←←↑↑←↓→↓↓←",
	},
	{
		"mutfak": 6,
		"ad": "Frutti di Mare",
		"tarif": ["sos", "karides", "ton", "domates"],
		"en_kisa": 40,
		"harita": [
			"########",
			"###~..##",
			"#.sDS@.#",
			"#.t~.o.#",
			"#.~..J##",
			"##F~..##",
			"########",
		],
		"cozum": "→↓←←↓↓→↑←←←←↑↑→↓←↓→→↑→↓→↑→↑←←↑←←↓↓↓→→↓←←",
	},
	{
		"mutfak": 6,
		"ad": "Pugliese",
		"tarif": ["sos", "peynir", "sogan", "zeytin"],
		"en_kisa": 44,
		"harita": [
			"#########",
			"##....~##",
			"#..SDp@~#",
			"#..Ns.z.#",
			"#.~.##F##",
			"#########",
		],
		"cozum": "←↑←←←↓↓↓→↑←↑→↑→→→↓↓←→↑↑←↓→→→↓←←↑↑←←←↓↓→→→↑→↓",
	},
	{
		"mutfak": 6,
		"ad": "Tropikal Karides",
		"tarif": ["sos", "peynir", "karides", "ananas", "jalapeno"],
		"en_kisa": 50,
		"harita": [
			"#########",
			"##...@###",
			"##p~.J..#",
			"#.DS..sq#",
			"#.~.h..~#",
			"#######F#",
			"#########",
		],
		"cozum": "←←←↓↓↑→→↓→↓←←→↑↑←←↓←↓→→→→↑←↑↑→↓→↓←←↑←↓←↓↓→→→→↑↑→↓↓",
	},
	{
		"mutfak": 6,
		"ad": "Tonno Mais",
		"tarif": ["sos", "peynir", "ton", "misir"],
		"en_kisa": 49,
		"harita": [
			"#########",
			"##~#~...#",
			"#.Dis.@~#",
			"#.~p~.###",
			"#...o.###",
			"#F#######",
			"#########",
		],
		"cozum": "↑←←↓←→→↓↓←←↑↓→→↑↑←←↓←←↑→→↓↓→↑→↑↑←↓→↓←←←↑←↓→→↓←↑←↓",
	},
	{
		"mutfak": 6,
		"ad": "Marinara Gamberi",
		"tarif": ["sos", "karides", "domates", "feslegen"],
		"en_kisa": 49,
		"harita": [
			"####F###",
			"#~~l.###",
			"#.s.DJ.#",
			"#..t@S.#",
			"###....#",
			"###.~###",
			"########",
		],
		"cozum": "↓←↑←←↑↑→↓→←←↓→→↓→↑↑↓↓→→↑↑←←↓←←↑↑→↓←↓→→↑→→↓←↓←←↑↑↑",
	},
	{
		"mutfak": 6,
		"ad": "Tonno",
		"tarif": ["sos", "peynir", "ton", "sogan"],
		"en_kisa": 55,
		"harita": [
			"#########",
			"##..s@.F#",
			"##.o.~.##",
			"#~..D~.##",
			"#.pn.####",
			"#..######",
			"#########",
		],
		"cozum": "↓←←↓←←↓↓→↑←↑→→↑→→↓←←↑↑←↓↓→→↓←↑←←↓↓→↑←↑→↓→↑↑→→↑←↓←←↑→→→→",
	},
	{
		"mutfak": 6,
		"ad": "Tonno Piccante",
		"tarif": ["sos", "peynir", "ton", "sogan", "jalapeno"],
		"en_kisa": 55,
		"harita": [
			"#########",
			"###.s..F#",
			"##.@n..##",
			"#.p..Q~##",
			"#.DB.o###",
			"##~.~.###",
			"#########",
		],
		"cozum": "←↓→→↓↓←←↑←↑→→↑↑→↓↓↑→→↑←↓→↓←←↑←↓←↓→↓→→↑↑←↑→↓↓↓→↑↑↑←←↑→→→",
	},
	{
		"mutfak": 7,
		"ad": "Pesto Genovese",
		"tarif": ["pesto", "peynir", "domates"],
		"en_kisa": 25,
		"harita": [
			"######",
			"#....#",
			"#.Dv.#",
			"#.pt@#",
			"#..F##",
			"######",
		],
		"cozum": "↑←↑←←↓↓↓→↑←↑↑→↓→→↓←↑←↓←↓→",
	},
	{
		"mutfak": 7,
		"ad": "Fiorentina",
		"tarif": ["sos", "peynir", "ispanak", "yumurta"],
		"en_kisa": 43,
		"harita": [
			"########",
			"##....##",
			"#.s.X.##",
			"#..pdD@#",
			"##F.V..#",
			"###....#",
			"########",
		],
		"cozum": "↓↓←←←↑↑→←↓↓→→↑→↑←←→↑↑←↓↑←↓→↓←↓↓→↑→↑↑←←↑↑←↓↓",
	},
	{
		"mutfak": 7,
		"ad": "Carciofi",
		"tarif": ["sos", "peynir", "enginar", "zeytin"],
		"en_kisa": 51,
		"harita": [
			"#########",
			"#...#####",
			"##..###F#",
			"#..pB...#",
			"#..sOD@z#",
			"####....#",
			"#########",
		],
		"cozum": "↓←←↑←↑←←↓→→→←↑←↑↑→↓↓←↓→→→↑←↓←←←↑↑→↓←↓→→→↓→↑←↑→↓↓→↑↑",
	},
	{
		"mutfak": 7,
		"ad": "Pesto Vegetariana",
		"tarif": ["pesto", "peynir", "patlican", "biber", "domates"],
		"en_kisa": 47,
		"harita": [
			"#######F##",
			"###....b.#",
			"#..t.Bv..#",
			"##.@..Dp.#",
			"######.L.#",
			"#######..#",
			"##########",
		],
		"cozum": "←↑→↑→→→↓→→↓←→↓↓←↑↑↓←↑↑↓→→↑↑←←→→↓←←↓←↑←↑←↑→→→↓→↑",
	},
	{
		"mutfak": 7,
		"ad": "Rucola",
		"tarif": ["sos", "peynir", "roka", "domates"],
		"en_kisa": 48,
		"harita": [
			"########",
			"##....##",
			"#.T..p##",
			"#.Br.D@#",
			"###.s..F",
			"###....#",
			"########",
		],
		"cozum": "↓↓←←↑←↑→↑↑→↓↑←←←↓←↓→↑→→→↑→↓↓←↓←↑→↑↑←←↓→↑→↓↓←↓→→→",
	},
	{
		"mutfak": 7,
		"ad": "Parmigiana",
		"tarif": ["sos", "peynir", "patlican", "parmesan"],
		"en_kisa": 55,
		"harita": [
			"##F#####",
			"#.@..###",
			"#.p....#",
			"#..sDw.#",
			"#.B.L###",
			"###...##",
			"########",
		],
		"cozum": "←↓↓→→↑→→→↓←←←↓↓→↑↑→↑←↑←↓↓→↓←↑↑↑←↓←↓↓→↑→↑→→↓↓↓←↑↑↑→↑←↓←↑",
	},
	{
		"mutfak": 7,
		"ad": "Primavera",
		"tarif": ["pesto", "peynir", "ispanak", "enginar", "roka"],
		"en_kisa": 52,
		"harita": [
			"##########",
			"####..####",
			"##..r@.v.#",
			"##~d.OpD.#",
			"#F..B....#",
			"##.~######",
			"##########",
		],
		"cozum": "↓→↓←←→→→↑←←←↑↑←↓←←↓→←↓↓→↑←↑→↑→→↓→→→↑←←←↑←↓→↓←←↑←↓→↓←",
	},
	{
		"mutfak": 7,
		"ad": "Quattro Stagioni",
		"tarif": ["sos", "peynir", "jambon", "mantar", "enginar"],
		"en_kisa": 57,
		"harita": [
			"########",
			"##...###",
			"#..B.###",
			"#..psO.#",
			"#@D.m..#",
			"##.j...#",
			"##F#####",
		],
		"cozum": "↑→↓→→↑←↓→↓←→→→↑↑←←→↓→↓←←←↑←←↑↑→↓↓↑↑↑→→↓↓↓→↓←←↑↑→↑←↑←←↓↓↓↓",
	},
	{
		"mutfak": 8,
		"ad": "Pesto Formaggi",
		"tarif": ["pesto", "peynir", "gorgonzola", "parmesan"],
		"en_kisa": 27,
		"harita": [
			"########",
			"##...###",
			"##W..###",
			"#.@p...#",
			"#..RDv.#",
			"###F.g.#",
			"########",
		],
		"cozum": "→↑↑←↓↓←↓→→↑↑→→↓→→↓←↑←↓→→↓←←",
	},
	{
		"mutfak": 8,
		"ad": "Gorgonzola Funghi",
		"tarif": ["sos", "peynir", "gorgonzola", "mantar"],
		"en_kisa": 38,
		"harita": [
			"#########",
			"#.....@##",
			"#..Dpg.F#",
			"#.BsM.###",
			"#.....###",
			"##..#####",
			"#########",
		],
		"cozum": "←↓←↑←←↓←↓↓→→↑↓→→↑←↑↑→→↓←←↓←↓←↑←↑↑→→→→→",
	},
	{
		"mutfak": 8,
		"ad": "Barbekü Ziyafeti",
		"tarif": ["bbq", "peynir", "kavurma", "sogan", "jalapeno"],
		"en_kisa": 39,
		"harita": [
			"#########",
			"##..~####",
			"#.cx.####",
			"#..Dq...#",
			"#.SN..p~#",
			"#F###.@.#",
			"#########",
		],
		"cozum": "↑←↑←↑↑←↓↑←↓←↓→→→↓←→→→→↑←←←←←↑←↓→→↓←↑←←↓",
	},
	{
		"mutfak": 8,
		"ad": "Yunan",
		"tarif": ["sos", "beyaz_peynir", "zeytin", "domates", "sogan"],
		"en_kisa": 46,
		"harita": [
			"##########",
			"##.....###",
			"##...Rt..#",
			"#@z..sDY.#",
			"####F..n.#",
			"#####.####",
			"##########",
		],
		"cozum": "→↑→→↓→←↑←←↓→→→←↑↑→→↓↓↑→→↓↓←↑→↑←←↑←←↓→↑→→↓↓→↓←←",
	},
	{
		"mutfak": 8,
		"ad": "Prosciutto e Rucola",
		"tarif": ["sos", "peynir", "jambon", "roka", "parmesan"],
		"en_kisa": 51,
		"harita": [
			"########",
			"#....###",
			"#.sD.j.#",
			"##pR...#",
			"##.W.r.#",
			"##@....#",
			"######F#",
		],
		"cozum": "→↑↑→↑↑↑←←←↓→↑→→↓↓↓←←↑↓→→→↑→↑←←↑←←←↓→→↑→↓↓↓←↓→→↑↑→↓↓",
	},
	{
		"mutfak": 8,
		"ad": "Kayseri",
		"tarif": ["sos", "peynir", "pastirma", "yumurta"],
		"en_kisa": 56,
		"harita": [
			"#########",
			"#F####..#",
			"#...f.s.#",
			"#..pX...#",
			"###.D.V##",
			"###..@.##",
			"#########",
		],
		"cozum": "↑←→↑↑←↓↑←↓→→→→↑←←↓↓↓←←↑→→↓→↑←↑↑↑→→↓←←←↓←↑←←↑→↓→→→↑←←←↓←↑",
	},
	{
		"mutfak": 8,
		"ad": "Quattro Formaggi",
		"tarif": ["peynir", "gorgonzola", "parmesan", "beyaz_peynir"],
		"en_kisa": 64,
		"harita": [
			"#########",
			"###..####",
			"###.Y####",
			"#..g.R@##",
			"#.W..D..#",
			"#....p.##",
			"####F####",
		],
		"cozum": "↓←←↑←↑↑→↓←↓→↓↓←↑↓←←↑↑→→↓→→→↑←↓↓←←↑←↑←←↓→→→↓→↑→↑←↓←←←↑↑→↓↓←←↓→↑→↓",
	},
	{
		"mutfak": 8,
		"ad": "Ustanın Pizzası",
		"tarif": ["sos", "peynir", "parmesan", "salam", "mantar"],
		"en_kisa": 44,
		"harita": [
			"########",
			"#...####",
			"FP...m.#",
			"#RD~W..#",
			"#~es...#",
			"#...@###",
			"########",
		],
		"cozum": "←←↑↑→↑↑←←↓→↓↓↓→↑→→↑←→→↑←←←←→↓↓←←↑→→↑←↓←↑→↑↑←",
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
	if no == GUNLUK_NO:
		return TranslationServer.translate("Günün Pizzası: %s") % TranslationServer.translate(bilgi(no)["ad"])
	if no == OZEL_NO:
		return ozel["ad"]
	return TranslationServer.translate(bilgi(no)["ad"])


## Bölümün bilgileri (LISTE'deki gibi): no 1..sayi() ya da GUNLUK_NO (bugünün bölümü).
static func bilgi(no: int) -> Dictionary:
	if no == GUNLUK_NO:
		return Gunluk.bolum()
	if no == OZEL_NO:
		return ozel
	return LISTE[no - 1]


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


## Bu bölüm bir mutfağın ilk bölümüyse o mutfağın tanıtımı (MUTFAK_TANITIMLARI); değilse boş.
static func tanitim(no: int) -> Dictionary:
	if no < 1 or no > sayi():
		return {}
	var mutfak: int = LISTE[no - 1]["mutfak"]
	if no > 1 and LISTE[no - 2]["mutfak"] == mutfak:
		return {}
	return MUTFAK_TANITIMLARI.get(mutfak, {})


static func malzeme_adi(ad: String) -> String:
	return TranslationServer.translate(MALZEME_ADLARI.get(ad, ad.capitalize()))


static func sayi() -> int:
	return LISTE.size()


## no: 1'den başlayan bölüm numarası.
static func harita_metni(no: int) -> String:
	return "\n".join(PackedStringArray(bilgi(no)["harita"]))


## Bölümün en kısa çözümü, ok dizisi olarak (↑↓←→).
static func cozum(no: int) -> String:
	return bilgi(no).get("cozum", "")


## no: 1'den başlayan bölüm numarası.
static func yukle(no: int) -> Bolum:
	return Harita.oku(harita_metni(no), bilgi(no)["tarif"])


## Bölüm sonunda verilen yıldız (1-3). En kısa çözüm kadar hamle 3 yıldız; en kısa çözümün
## yarısından (yukarı yuvarlanır) fazla olmayan fazlalık 2 yıldız; daha fazlası 1 yıldız.
static func yildiz(no: int, hamle: int) -> int:
	var en_kisa: int = bilgi(no)["en_kisa"]
	if hamle <= en_kisa:
		return 3
	if hamle <= iki_yildiz_siniri(no):
		return 2
	return 1


## 2 yıldız için en fazla kaç hamle yapılabilir.
static func iki_yildiz_siniri(no: int) -> int:
	var en_kisa: int = bilgi(no)["en_kisa"]
	return en_kisa + ceili(en_kisa / 2.0)
