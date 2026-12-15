extends RefCounted
## Dükkân: bahşişle alınan yükseltmeler ve süsler. Her şey bir kez alınır; alınanlar ilerlemeyle
## kaydedilir (betikler/ilerleme.gd, "alinanlar"). Yükseltmeler sipariş kurallarını değiştirir
## (betikler/siparisler.gd); süsler alınınca hemen ana menüdeki dükkânın önüne konur (betikler/menu.gd).
## Süsler dört sayfada: vitrin süsleri, kaldırım, aşçı ve kedi. Oyuncu Depo bölümünde bir süsü kaldırıp depoya
## koyabilir, sonra yine yerine koyabilir ("depodakiler").
## Bahşiş bölüm açmaz: bölümler yalnızca bulmaca çözerek açılır.
## Ödüller ("odul") bahşişle alınmaz: bölümlerde toplanan yıldızlar yetince bedavaya alınır ("yildiz").

const Bolumler := preload("res://betikler/bolumler.gd")

const TABURE_SABRI := 15  # rahat tabureler: müşteriler bu kadar dakika daha bekler
const USTA_HAMLESI := 2  # taş fırın ustalığı: her siparişin hamle sınırı
const TABELA_ACELECI := 0.15  # ışıklı tabela: aceleci müşteri olasılığına eklenir
const KAVANOZ_BAHSISI := 5  # bahşiş kavanozu: her teslimde bu kadar fazla
const CAYLI_DAKIKA := 0.4  # çay ocağı: bekleyenler için bir hamlede geçen dakika (normalde 0,5)
const KUREK_BAHSISI := 10  # altın kürek: aceleci müşterilerin bahşişine eklenir

## Dükkânın sayfaları (sırasıyla); "yukseltme" dışındakiler süstür.
const SAYFALAR := ["yukseltme", "sus", "kaldirim", "asci", "kedi", "odul"]
const SAYFA_ADLARI := {"yukseltme": "Dükkân için", "sus": "Vitrin süsleri", "kaldirim": "Kaldırım", "asci": "Aşçı",
		"kedi": "Kedi", "odul": "Ödüller"}

## Adlar ve açıklamalar çevrilir (betikler/ceviri.gd).
const URUNLER := [
	{"id": "tabure", "tur": "yukseltme", "fiyat": 80, "ad": "Rahat tabureler",
			"aciklama": "Müşteriler 15 dakika daha bekler."},
	{"id": "usta", "tur": "yukseltme", "fiyat": 150, "ad": "Taş fırın ustalığı",
			"aciklama": "Her siparişe 2 hamle daha."},
	{"id": "dorduncu", "tur": "yukseltme", "fiyat": 200, "ad": "Dördüncü tabure",
			"aciklama": "Tezgâhta dört müşteri bekleyebilir."},
	{"id": "tabela", "tur": "yukseltme", "fiyat": 250, "ad": "Işıklı tabela",
			"aciklama": "Günde bir müşteri fazla, aceleciler artar."},
	{"id": "kavanoz", "tur": "yukseltme", "fiyat": 120, "ad": "Bahşiş kavanozu",
			"aciklama": "Her teslimde 5 bahşiş fazla."},
	{"id": "cay", "tur": "yukseltme", "fiyat": 180, "ad": "Çay ocağı",
			"aciklama": "Bekleyenlere çay: zaman daha yavaş geçer."},
	{"id": "defter", "tur": "yukseltme", "fiyat": 400, "ad": "Müşteri defteri",
			"aciklama": "Müdavimler gelir: günde bir müşteri daha."},
	{"id": "kurek", "tur": "yukseltme", "fiyat": 450, "ad": "Altın kürek",
			"aciklama": "Acelesi olanlar 10 bahşiş fazla bırakır."},
	{"id": "paspas", "tur": "sus", "fiyat": 150, "ad": "Hoş geldin paspası",
			"aciklama": "Kapının önüne kırmızı bir paspas."},
	{"id": "saksi", "tur": "sus", "fiyat": 160, "ad": "Sardunya saksıları",
			"aciklama": "Kapının iki yanına çiçek."},
	{"id": "tasma", "tur": "kedi", "fiyat": 150, "ad": "Kedi tasması",
			"aciklama": "Dükkânın kedisine çıngıraklı tasma."},
	{"id": "tente", "tur": "sus", "fiyat": 180, "ad": "İtalyan tentesi",
			"aciklama": "Yeşil, beyaz, kırmızı çizgili tente."},
	{"id": "fener", "tur": "sus", "fiyat": 170, "ad": "Fener dizisi",
			"aciklama": "Tentenin altında renkli ampuller."},
	{"id": "pano", "tur": "sus", "fiyat": 190, "ad": "Kaldırım panosu",
			"aciklama": "Kapı önünde günün pizzası yazar."},
	{"id": "bisiklet", "tur": "sus", "fiyat": 220, "ad": "Teslimat bisikleti",
			"aciklama": "Kaldırımda sepetli bir bisiklet."},
	{"id": "sarimsak", "tur": "sus", "fiyat": 210, "ad": "Sarımsak örgüsü",
			"aciklama": "Vitrinin köşesinde asılı sarımsaklar."},
	{"id": "can", "tur": "sus", "fiyat": 230, "ad": "Kapı çanı",
			"aciklama": "Kapı açılınca çınlayan pirinç çan."},
	{"id": "cicek", "tur": "kaldirim", "fiyat": 200, "ad": "Pencere çiçekliği",
			"aciklama": "Vitrinin altında rengârenk çiçekler."},
	{"id": "neon", "tur": "kaldirim", "fiyat": 260, "ad": "Neon dilim",
			"aciklama": "Cephede yanıp sönen bir pizza dilimi."},
	{"id": "masa", "tur": "kaldirim", "fiyat": 350, "ad": "Kaldırım masası",
			"aciklama": "Şemsiyeli bir masa, iki sandalye."},
	{"id": "vespa", "tur": "kaldirim", "fiyat": 500, "ad": "Vespa",
			"aciklama": "Kapının önünde kırmızı bir motor."},
	{"id": "lamba", "tur": "kaldirim", "fiyat": 300, "ad": "Sokak lambası",
			"aciklama": "Dükkânın köşesinde yanan eski bir fener."},
	{"id": "saat", "tur": "kaldirim", "fiyat": 280, "ad": "Duvar saati",
			"aciklama": "Tabelanın yanında, gerçek saati gösterir."},
	{"id": "bayrak", "tur": "kaldirim", "fiyat": 320, "ad": "İtalyan bayrağı",
			"aciklama": "Cepheden dalgalanan bir bayrak."},
	{"id": "guvercin", "tur": "kaldirim", "fiyat": 380, "ad": "Güvercinler",
			"aciklama": "Tentenin üstünde iki meraklı güvercin."},
	{"id": "fular", "tur": "asci", "fiyat": 170, "ad": "Yeşil fular",
			"aciklama": "Aşçının boynuna İtalyan fuları."},
	{"id": "biyik", "tur": "asci", "fiyat": 200, "ad": "Kıvrık bıyık",
			"aciklama": "Uçları kıvrılmış usta bıyığı."},
	{"id": "onluk", "tur": "asci", "fiyat": 260, "ad": "Pizzacı önlüğü",
			"aciklama": "Göğsünde pizza olan kırmızı önlük."},
	{"id": "sapka", "tur": "asci", "fiyat": 320, "ad": "Altın aşçı şapkası",
			"aciklama": "Ustaya yakışır bir şapka."},
	{"id": "gozluk", "tur": "asci", "fiyat": 190, "ad": "Yuvarlak gözlük",
			"aciklama": "Ustanın tarif okuma gözlüğü."},
	{"id": "rozet", "tur": "asci", "fiyat": 240, "ad": "Usta rozeti",
			"aciklama": "Göğsünde parlayan altın bir yıldız."},
	{"id": "elde_kurek", "tur": "asci", "fiyat": 290, "ad": "Odun kürek",
			"aciklama": "Aşçının elinde uzun bir pizza küreği."},
	{"id": "dilim", "tur": "asci", "fiyat": 340, "ad": "Sıcak dilim",
			"aciklama": "Aşçı öbür elinde bir dilim pizza tutar."},
	{"id": "yumak", "tur": "kedi", "fiyat": 150, "ad": "Yün yumağı",
			"aciklama": "Kedinin önünde oynayacağı pembe yumak."},
	{"id": "mama", "tur": "kedi", "fiyat": 170, "ad": "Mama kabı",
			"aciklama": "Her zaman dolu, mavi bir mama kabı."},
	{"id": "yatak", "tur": "kedi", "fiyat": 240, "ad": "Kedi sepeti",
			"aciklama": "Kırmızı minderli hasır bir sepet."},
	{"id": "fiyonk", "tur": "kedi", "fiyat": 180, "ad": "Pembe fiyonk",
			"aciklama": "Kedinin kulağına kocaman bir fiyonk."},
	{"id": "balik", "tur": "kedi", "fiyat": 200, "ad": "Oyuncak balık",
			"aciklama": "Kedinin en sevdiği oyuncak."},
	{"id": "kelebek", "tur": "kedi", "fiyat": 280, "ad": "Kelebek",
			"aciklama": "Kedinin başında dönüp duran bir kelebek."},
	{"id": "kupa_bronz", "tur": "odul", "fiyat": 0, "yildiz": 25, "ad": "Bronz kupa",
			"aciklama": "Vitrindeki rafa: 25 yıldızın ödülü."},
	{"id": "kupa_gumus", "tur": "odul", "fiyat": 0, "yildiz": 60, "ad": "Gümüş kupa",
			"aciklama": "Vitrindeki rafa: 60 yıldızın ödülü."},
	{"id": "kupa_altin", "tur": "odul", "fiyat": 0, "yildiz": 100, "ad": "Altın kupa",
			"aciklama": "Vitrindeki rafa: 100 yıldızın ödülü."},
	{"id": "diploma", "tur": "odul", "fiyat": 0, "yildiz": 150, "ad": "Ustalık diploması",
			"aciklama": "Bütün yıldızları toplayan ustaya, çerçeveli."},
]


## Bütün bölümlerde en iyi hamlelerle kazanılan yıldızların toplamı.
static func toplam_yildiz(ilerleme) -> int:
	var toplam := 0
	for no in range(1, Bolumler.sayi() + 1):
		if ilerleme.bitti_mi(no):
			toplam += Bolumler.yildiz(no, ilerleme.en_iyi(no))
	return toplam


static func urun(id: String) -> Dictionary:
	for u in URUNLER:
		if u["id"] == id:
			return u
	return {}


## Süs dükkânın önünde mi? (Alınmış ve depoya kaldırılmamış.)
static func yerinde_mi(ilerleme, id: String) -> bool:
	return ilerleme.alindi_mi(id) and not id in ilerleme.depodakiler


## Alınmış bir süsü depoya kaldırır ya da yerine koyar; yeni durumunu (yerinde mi) döndürür.
## Alınmamış ya da süs olmayan bir şeyde hiçbir şey değişmez, false döner.
static func sus_degistir(ilerleme, id: String) -> bool:
	if not sus_mu(id) or not ilerleme.alindi_mi(id):
		return false
	if id in ilerleme.depodakiler:
		ilerleme.depodakiler.erase(id)
		return true
	ilerleme.depodakiler.append(id)
	return false


static func sus_mu(id: String) -> bool:
	var u := urun(id)
	return not u.is_empty() and u["tur"] != "yukseltme"


## Oyuncunun aldığı süsler, dükkândaki sırasıyla (Depo bölümünde listelenir).
static func alinan_susler(ilerleme) -> Array:
	return URUNLER.filter(func(u): return u["tur"] != "yukseltme" and ilerleme.alindi_mi(u["id"]))


static func alinabilir_mi(ilerleme, id: String) -> bool:
	var u := urun(id)
	if u.is_empty() or ilerleme.alindi_mi(id):
		return false
	if u.has("yildiz"):
		return toplam_yildiz(ilerleme) >= u["yildiz"]
	return ilerleme.bahsis >= u["fiyat"]


## Ürünü alır: bahşişten düşer. Yükseltmeler tezgâhta bekleyen müşterilere de hemen işler.
## Alınamıyorsa (bilinmiyor, alınmış ya da bahşiş yetmiyor) hiçbir şey değişmez, false döner.
static func satin_al(ilerleme, id: String) -> bool:
	if not alinabilir_mi(ilerleme, id):
		return false
	ilerleme.bahsis -= urun(id)["fiyat"]
	ilerleme.alinanlar.append(id)
	for siparis in ilerleme.siparisler:
		if id == "tabure":
			siparis["sabir"] += TABURE_SABRI
		elif id == "usta":
			siparis["ek_hamle"] = siparis.get("ek_hamle", 0) + USTA_HAMLESI
	if id == "tabela" and ilerleme.gun["no"] > 0 and ilerleme.gun["kuyruk"] + ilerleme.siparisler.size() > 0:
		ilerleme.gun["kuyruk"] += 1  # bugün de bir müşteri fazla gelir
	return true
