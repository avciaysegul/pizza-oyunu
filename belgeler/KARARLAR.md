# Kararlar

Tasarım ve teknik kararların kaydı. Durumlar:

- ✅ **Kesin:** Word belgesinde birlikte karar verdik ya da sonradan onayladık.
- ⏳ **Onay bekliyor:** Öneri. İkimiz de bakıp onaylayınca ✅ yaparız, beğenmezsek ❌ yapıp nedenini yazarız.

## Kesin kararlar

| No | Karar | Neden |
| --- | --- | --- |
| K1 | ✅ Godot 4 (GDScript), 2D | Ücretsiz, 2D için kolay; web çıktısı da veriyor |
| K2 | ✅ Platform: Windows, ayrıca web | itch.io'ya koyabilmek için |
| K3 | ✅ 15 bölüm, 3 mutfak; her mutfak yeni mekanik getirir | Word belgesi |
| K4 | ✅ Süre yok, sınırsız geri alma, hamle sayısına göre 1-3 yıldız | Word belgesi |
| K10 | ✅ Godot 4.7.2 sürümü; herkes aynı sürümü kullanır | CI de bu sürümle derliyor; farklı sürüm proje dosyalarını değiştirebilir |
| K11 | ✅ Herkes doğrudan `main`'e gönderir, ayrı dal yok | Ayşegül'ün kararı (17 Kas 2026) |
| K12 | ✅ CI her push'ta testleri çalıştırır; `main` testleri geçerse Windows ve Web derlemesi "Son sürüm" Release'ine konur | Depo özel olduğu için ücretsiz çalışan yayın yolu bu |

## Onay bekleyen öneriler

### Oyun ve içerik

| No | Öneri | Neden | Nerede |
| --- | --- | --- | --- |
| K20 | ⏳ Kısa hikâye: çırak aşçı, usta, son bölümde önlük | Bölümlere bağlam katar, ara sahne gerektirmez | [TASARIM](TASARIM.md#hikâye-) |
| K21 | ⏳ Dört tasarım ilkesi | Bölüm ve mekanik kararlarında ortak ölçüt | [TASARIM](TASARIM.md#tasarım-ilkeleri-) |
| K22 | ⏳ Bölüm adları ve 15 bölümün "öğrettiği fikir" listesi | Her bölümün bir amacı olsun | [BOLUMLER](BOLUMLER.md#genel-bakış) |
| K23 | ⏳ 1-5. bölümlerin haritaları | Çözücüyle doğrulandı; oynayıp beğenmezsek değiştiririz | [BOLUMLER](BOLUMLER.md#1-mutfak-mahalle-pizzacısı) |
| K24 | ⏳ Bölüm bitince sonraki **iki** bölüm açılır | Takılan oyuncu bir bölümü atlayabilsin | [TASARIM](TASARIM.md#yıldızlar-ve-ilerleme) |
| K25 | ⏳ Yıldız sınırları: ★★★ en kısa çözüm +%20, ★★ 2 katı; usta şapkası | Her bölüm için elle sayı seçmek yerine tutarlı bir kural | [MEKANIKLER](MEKANIKLER.md#yıldızlar) |
| K26 | ⏳ Fesleğen malzemesi (hazır gelir) | 3. mutfakta 5 malzemeli tarif için | [BOLUMLER](BOLUMLER.md) |
| K27 | ⏳ Kedinin adı "Mırnav", turuncu tekir | Karaktere sıcaklık katar | [BOLUMLER](BOLUMLER.md#3-mutfak-kalabalık-akşam) |
| K28 | ⏳ Erişilebilirlik: malzemeler biçimle de ayrılır, ayrı ses ayarları | Renk körü oyuncular | [TASARIM](TASARIM.md#erişilebilirlik-) |
| K29 | ⏳ Hissiyat efektleri, renk paleti, her mutfağa ayrı müzik | Oyunun "canlı" hissettirmesi | [SANAT_VE_SES](SANAT_VE_SES.md) |
| K30 | ⏳ Asset lisanslarını `ATIFLAR.md`'de tutmak; LimeZu ve ghostpixxells paketlerinin lisansını kontrol etmek | itch.io'da yayınlarken sorun çıkmasın | [SANAT_VE_SES](SANAT_VE_SES.md#kullanacağımız-hazır-assetler-ve-sesler) |

### Kuralların özel durumları

Word belgesi bu durumları söylemiyordu; kodu yazmadan karar vermemiz gerekiyor. Ayrıntılar
[MEKANIKLER.md](MEKANIKLER.md)'de.

| No | Durum | Öneri |
| --- | --- | --- |
| K40 | ⏳ Duvara yürümek hamle sayılır mı? | Sayılmaz; yalnızca bir şeyi değiştiren tuş hamledir |
| K41 | ⏳ Malzemelerin hamura eklenme sırası önemli mi? | Önemli değil |
| K42 | ⏳ Aynı malzemenin ikincisi eklenirse? | Pizza bozulur (tarifte olmayan malzeme gibi) |
| K43 | ⏳ Hamur bir malzemeye doğru itilirse? | İtilemez; malzeme hamura itilir, tersi değil |
| K44 | ⏳ Aşçı rende ve bıçağın üstünden yürüyebilir mi? | Evet, istasyonlar zemindedir |
| K45 | ⏳ İstasyona yanlış malzeme itilirse (rendeye mantar)? | İtilemez, istasyon o malzeme için duvar gibidir |
| K46 | ⏳ İşlenen malzeme nerede kalır? | İstasyonun karesinde; hamura götürmek için bir kez daha itilir |
| K47 | ⏳ Hamur çöpe ya da istasyona itilebilir mi? | Hayır |
| K48 | ⏳ Yağlı zeminde kayan malzeme hamura, çöpe, istasyona çarparsa? | Normal itmeyle aynı: hamura eklenir, çöpe düşer, istasyonda işlenip durur |
| K49 | ⏳ Aşçı yağlı zeminde kayar mı? | Kaymaz |
| K50 | ⏳ Kedi nasıl yürür? | Sabit yol, ileri-geri devriye, aşçıdan sonra; önü doluysa bekler |
| K51 | ⏳ Geri alınan hamle sayaçtan düşülür mü? R geri alınabilir mi? | Evet ve evet |

### Teknik

| No | Öneri | Neden |
| --- | --- | --- |
| K5 | ⏳ Bölümler metin dosyası olarak tutulur ([BOLUMLER.md](BOLUMLER.md#harita-gösterimi)'deki karakterlerle) ve oyun bunları okur | Bölüm çizmek için Godot'yu açmak gerekmez; metin dosyası git'te kolay birleşir; testler bölümleri okuyabilir |
| K6 | ⏳ Bölüm çözücüsü depoya eklenir ve CI her bölümün çözülebildiğini ve "ustanın hamlesi"ni denetler | Kural değişince bir bölümün fark etmeden çözülemez hâle gelmesini yakalar. 1-5. bölümler şimdilik geçici bir Python çözücüyle denendi; depoda GDScript ya da Python olarak yazılabilir |
| K7 | ⏳ Oyun kuralları (`betikler/`) çizimden ayrı tutulur | Kurallar Godot sahnesi açmadan test edilebilir; `izgara.gd` bu düzende yazıldı |
