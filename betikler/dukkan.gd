extends RefCounted
## Dükkân: bahşişle alınan yükseltmeler ve süsler. Her şey bir kez alınır; alınanlar ilerlemeyle
## kaydedilir (betikler/ilerleme.gd, "alinanlar"). Yükseltmeler sipariş kurallarını değiştirir
## (betikler/siparisler.gd); süsler ana menüdeki dükkânın önünde görünür (betikler/menu.gd).
## Bahşiş bölüm açmaz: bölümler yalnızca bulmaca çözerek açılır.

const TABURE_SABRI := 15  # rahat tabureler: müşteriler bu kadar dakika daha bekler
const USTA_HAMLESI := 2  # taş fırın ustalığı: her siparişin hamle sınırı
const TABELA_ACELECI := 0.15  # ışıklı tabela: aceleci müşteri olasılığına eklenir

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
	{"id": "saksi", "tur": "sus", "fiyat": 50, "ad": "Sardunya saksıları",
			"aciklama": "Kapının iki yanına çiçek."},
	{"id": "tasma", "tur": "sus", "fiyat": 60, "ad": "Kedi tasması",
			"aciklama": "Dükkânın kedisine çıngıraklı tasma."},
	{"id": "tente", "tur": "sus", "fiyat": 90, "ad": "İtalyan tentesi",
			"aciklama": "Yeşil, beyaz, kırmızı çizgili tente."},
	{"id": "sapka", "tur": "sus", "fiyat": 120, "ad": "Altın aşçı şapkası",
			"aciklama": "Ustaya yakışır bir şapka."},
]


static func urun(id: String) -> Dictionary:
	for u in URUNLER:
		if u["id"] == id:
			return u
	return {}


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
