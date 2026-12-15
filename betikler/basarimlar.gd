extends RefCounted
## Başarımlar: oyunun farklı yanlarını deneten küçük hedefler. Koşullar ilerlemeden okunur; kazanılan
## başarım kazanıldığı tarihle ilerleme.basarimlar'a yazılır ve bir daha kaybedilmez (seri bozulsa da).
## Bölüm sonunda yeni kazanılanlar oyunun üstünde bir şeritle duyurulur; hepsi bölüm kitabındaki
## istatistik penceresinden görülür.

const Bolumler := preload("res://betikler/bolumler.gd")
const Gunluk := preload("res://betikler/gunluk.gd")

const LISTE := [
	{"id": "ilk_pizza", "ad": "İlk pizza", "aciklama": "İlk bölümü bitir."},
	{"id": "on_bolum", "ad": "Mahallenin pizzacısı", "aciklama": "10 bölüm bitir."},
	{"id": "yarisi", "ad": "Yarı yol", "aciklama": "25 bölüm bitir."},
	{"id": "hepsi", "ad": "Kitabın sonu", "aciklama": "Bütün bölümleri bitir."},
	{"id": "uc_yildiz_10", "ad": "Yıldız avcısı", "aciklama": "10 bölümde üç yıldız al."},
	{"id": "kusursuz", "ad": "Kusursuz", "aciklama": "Bütün bölümlerde üç yıldız al."},
	{"id": "ipucusuz", "ad": "Kendi başına", "aciklama": "İpucu almadan 10 bölüm bitir."},
	{"id": "kedi", "ad": "Kedi dostu", "aciklama": "Kedili bir mutfakta pizza pişir."},
	{"id": "gunluk", "ad": "Günün ustası", "aciklama": "Bir Günün Pizzası'nı bitir."},
	{"id": "seri_7", "ad": "Bir hafta", "aciklama": "7 gün üst üste Günün Pizzası'nı bitir."},
	{"id": "teslim_10", "ad": "Tezgâhın tozu", "aciklama": "10 sipariş teslim et."},
	{"id": "teslim_50", "ad": "Dükkânın yıldızı", "aciklama": "50 sipariş teslim et."},
	{"id": "usta_isi", "ad": "Usta işi", "aciklama": "Bir siparişi en kısa yoldan teslim et."},
]


static func bilgi(id: String) -> Dictionary:
	for b in LISTE:
		if b["id"] == id:
			return b
	return {}


## Başarımın koşulu bugün sağlanıyor mu?
static func saglandi_mi(id: String, ilerleme, bugun: String) -> bool:
	var biten := range(1, Bolumler.sayi() + 1).filter(func(no): return ilerleme.bitti_mi(no))
	match id:
		"ilk_pizza":
			return biten.size() >= 1
		"on_bolum":
			return biten.size() >= 10
		"yarisi":
			return biten.size() >= 25
		"hepsi":
			return biten.size() == Bolumler.sayi()
		"uc_yildiz_10", "kusursuz":
			var uc := biten.filter(func(no): return Bolumler.yildiz(no, ilerleme.en_iyi(no)) == 3).size()
			return uc >= (10 if id == "uc_yildiz_10" else Bolumler.sayi())
		"ipucusuz":
			return biten.filter(func(no): return ilerleme.istatistigi(no)["ipucu"] == 0).size() >= 10
		"kedi":
			return biten.any(func(no): return "K" in Bolumler.harita_metni(no))
		"gunluk":
			return not ilerleme.gunluk.is_empty()
		"seri_7":
			return Gunluk.seri(ilerleme.gunluk, bugun) >= 7
		"teslim_10":
			return ilerleme.teslim_sayisi >= 10
		"teslim_50":
			return ilerleme.teslim_sayisi >= 50
		"usta_isi":
			return ilerleme.usta_isi > 0
	return false


## Koşulu yeni sağlanan başarımları kazanılmış yazar; onların id'lerini LISTE sırasıyla döndürür.
static func guncelle(ilerleme, bugun: String) -> Array:
	var yeniler := []
	for b in LISTE:
		if not ilerleme.basarimlar.has(b["id"]) and saglandi_mi(b["id"], ilerleme, bugun):
			ilerleme.basarimlar[b["id"]] = bugun
			yeniler.append(b["id"])
	return yeniler
