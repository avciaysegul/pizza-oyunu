extends RefCounted
## Dükkân: bahşişle alınan yükseltmeler ve süsler. Her şey bir kez alınır; alınanlar ilerlemeyle
## kaydedilir (betikler/ilerleme.gd, "alinanlar"). Yükseltmeler sipariş kurallarını değiştirir
## (betikler/siparisler.gd); süsler alınınca hemen ana menüdeki dükkânın önüne konur (betikler/menu.gd).
## Süsler dört sayfada: vitrin süsleri, kaldırım, aşçı ve kedi. Oyuncu Depo bölümünde bir süsü kaldırıp depoya
## koyabilir, sonra yine yerine koyabilir ("depodakiler").
## Bahşiş bölüm açmaz: bölümler yalnızca bulmaca çözerek açılır.

const TABURE_SABRI := 15  # rahat tabureler: müşteriler bu kadar dakika daha bekler
const USTA_HAMLESI := 2  # taş fırın ustalığı: her siparişin hamle sınırı
const TABELA_ACELECI := 0.15  # ışıklı tabela: aceleci müşteri olasılığına eklenir
const KAVANOZ_BAHSISI := 5  # bahşiş kavanozu: her teslimde bu kadar fazla
const CAYLI_DAKIKA := 0.4  # çay ocağı: bekleyenler için bir hamlede geçen dakika (normalde 0,5)
const KUREK_BAHSISI := 10  # altın kürek: aceleci müşterilerin bahşişine eklenir

## Dükkânın sayfaları (sırasıyla); "yukseltme" dışındakiler süstür.
const SAYFALAR := ["yukseltme", "sus", "kaldirim", "asci", "kedi"]
const SAYFA_ADLARI := {"yukseltme": "Dükkân için", "sus": "Vitrin süsleri", "kaldirim": "Kaldırım", "asci": "Aşçı",
		"kedi": "Kedi"}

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
	{"id": "paspas", "tur": "sus", "fiyat": 40, "ad": "Hoş geldin paspası",
			"aciklama": "Kapının önüne kırmızı bir paspas."},
	{"id": "saksi", "tur": "sus", "fiyat": 50, "ad": "Sardunya saksıları",
			"aciklama": "Kapının iki yanına çiçek."},
	{"id": "tasma", "tur": "kedi", "fiyat": 60, "ad": "Kedi tasması",
			"aciklama": "Dükkânın kedisine çıngıraklı tasma."},
	{"id": "tente", "tur": "sus", "fiyat": 90, "ad": "İtalyan tentesi",
			"aciklama": "Yeşil, beyaz, kırmızı çizgili tente."},
	{"id": "fener", "tur": "sus", "fiyat": 70, "ad": "Fener dizisi",
			"aciklama": "Tentenin altında renkli ampuller."},
	{"id": "pano", "tur": "sus", "fiyat": 80, "ad": "Kaldırım panosu",
			"aciklama": "Kapı önünde günün pizzası yazar."},
	{"id": "bisiklet", "tur": "sus", "fiyat": 110, "ad": "Teslimat bisikleti",
			"aciklama": "Kaldırımda sepetli bir bisiklet."},
	{"id": "cicek", "tur": "kaldirim", "fiyat": 180, "ad": "Pencere çiçekliği",
			"aciklama": "Vitrinin altında rengârenk çiçekler."},
	{"id": "neon", "tur": "kaldirim", "fiyat": 250, "ad": "Neon dilim",
			"aciklama": "Cephede yanıp sönen bir pizza dilimi."},
	{"id": "masa", "tur": "kaldirim", "fiyat": 350, "ad": "Kaldırım masası",
			"aciklama": "Şemsiyeli bir masa, iki sandalye."},
	{"id": "vespa", "tur": "kaldirim", "fiyat": 500, "ad": "Vespa",
			"aciklama": "Kapının önünde kırmızı bir motor."},
	{"id": "lamba", "tur": "kaldirim", "fiyat": 300, "ad": "Sokak lambası",
			"aciklama": "Dükkânın köşesinde yanan eski bir fener."},
	{"id": "fular", "tur": "asci", "fiyat": 150, "ad": "Yeşil fular",
			"aciklama": "Aşçının boynuna İtalyan fuları."},
	{"id": "biyik", "tur": "asci", "fiyat": 200, "ad": "Kıvrık bıyık",
			"aciklama": "Uçları kıvrılmış usta bıyığı."},
	{"id": "onluk", "tur": "asci", "fiyat": 260, "ad": "Pizzacı önlüğü",
			"aciklama": "Göğsünde pizza olan kırmızı önlük."},
	{"id": "sapka", "tur": "asci", "fiyat": 320, "ad": "Altın aşçı şapkası",
			"aciklama": "Ustaya yakışır bir şapka."},
	{"id": "yumak", "tur": "kedi", "fiyat": 100, "ad": "Yün yumağı",
			"aciklama": "Kedinin önünde oynayacağı pembe yumak."},
	{"id": "mama", "tur": "kedi", "fiyat": 130, "ad": "Mama kabı",
			"aciklama": "Her zaman dolu, mavi bir mama kabı."},
	{"id": "yatak", "tur": "kedi", "fiyat": 220, "ad": "Kedi sepeti",
			"aciklama": "Kırmızı minderli hasır bir sepet."},
]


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
	return not u.is_empty() and not ilerleme.alindi_mi(id) and ilerleme.bahsis >= u["fiyat"]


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
