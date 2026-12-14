extends RefCounted
## Dükkân: bahşişle alınan yükseltmeler ve süsler. Her şey bir kez alınır; alınanlar ilerlemeyle
## kaydedilir (betikler/ilerleme.gd, "alinanlar"). Yükseltmeler sipariş kurallarını değiştirir
## (betikler/siparisler.gd); süsler alınınca hemen ana menüdeki dükkânın önüne konur (betikler/menu.gd).
## Oyuncu bir süsü istediğinde kaldırıp depoya koyabilir, sonra yine yerine koyabilir ("depodakiler").
## Bahşiş bölüm açmaz: bölümler yalnızca bulmaca çözerek açılır.

const TABURE_SABRI := 15  # rahat tabureler: müşteriler bu kadar dakika daha bekler
const USTA_HAMLESI := 2  # taş fırın ustalığı: her siparişin hamle sınırı
const TABELA_ACELECI := 0.15  # ışıklı tabela: aceleci müşteri olasılığına eklenir
const KAVANOZ_BAHSISI := 5  # bahşiş kavanozu: her teslimde bu kadar fazla
const CAYLI_DAKIKA := 0.4  # çay ocağı: bekleyenler için bir hamlede geçen dakika (normalde 0,5)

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
	{"id": "paspas", "tur": "sus", "fiyat": 40, "ad": "Hoş geldin paspası",
			"aciklama": "Kapının önüne kırmızı bir paspas."},
	{"id": "saksi", "tur": "sus", "fiyat": 50, "ad": "Sardunya saksıları",
			"aciklama": "Kapının iki yanına çiçek."},
	{"id": "tasma", "tur": "sus", "fiyat": 60, "ad": "Kedi tasması",
			"aciklama": "Dükkânın kedisine çıngıraklı tasma."},
	{"id": "tente", "tur": "sus", "fiyat": 90, "ad": "İtalyan tentesi",
			"aciklama": "Yeşil, beyaz, kırmızı çizgili tente."},
	{"id": "fener", "tur": "sus", "fiyat": 70, "ad": "Fener dizisi",
			"aciklama": "Tentenin altında renkli ampuller."},
	{"id": "pano", "tur": "sus", "fiyat": 80, "ad": "Kaldırım panosu",
			"aciklama": "Kapı önünde günün pizzası yazar."},
	{"id": "bisiklet", "tur": "sus", "fiyat": 110, "ad": "Teslimat bisikleti",
			"aciklama": "Kaldırımda sepetli bir bisiklet."},
	{"id": "sapka", "tur": "sus", "fiyat": 120, "ad": "Altın aşçı şapkası",
			"aciklama": "Ustaya yakışır bir şapka."},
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
	if not ilerleme.alindi_mi(id) or urun(id).get("tur") != "sus":
		return false
	if id in ilerleme.depodakiler:
		ilerleme.depodakiler.erase(id)
		return true
	ilerleme.depodakiler.append(id)
	return false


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
