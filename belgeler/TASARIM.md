# Pizza Oyunu: Oyun Tasarım Belgesi

Oyun Programlama, Kısa Sınav 1 · Ayşegül Avcı · Aylin Öztürk

Bu belge Word'deki ilk tasarım belgesinin genişletilmiş hâlidir. Ayrıntılar ayrı dosyalarda:

| Belge | İçinde ne var |
| --- | --- |
| [MEKANIKLER.md](MEKANIKLER.md) | Her mekaniğin kesin kuralları ve özel durumlar ("şu olursa ne olur?") |
| [BOLUMLER.md](BOLUMLER.md) | 15 bölümün planı, harita gösterimi, 1-5. bölümlerin haritaları ve çözümleri |
| [SANAT_VE_SES.md](SANAT_VE_SES.md) | Görsel stil, renk paleti, sesler, kullanılacak hazır asset'ler ve lisansları |
| [PLAN.md](PLAN.md) | 6 haftalık çalışma planı ve iş bölümü |
| [KARARLAR.md](KARARLAR.md) | Verilen ve onay bekleyen tasarım kararları |

> ✨ ile işaretli maddeler Word belgesinde olmayan, sonradan eklenen **önerilerdir**. Birlikte bakıp
> beğenmediklerimizi çıkarırız; hepsi [KARARLAR.md](KARARLAR.md)'de "onay bekliyor" olarak duruyor.

## Oyunun özeti

Küçük bir aşçıyı mutfakta kare kare yürütüp malzemeleri hamurun üstüne ittiğimiz, tarifi tamamlayıp
pizzayı fırına götürmeye çalıştığımız bir bulmaca oyunu.

**Tek cümleyle:** Sokoban gibi düşündüren, ama itilen kutuların yerine malzemelerin olduğu ve bölümü
çözmenin aslında bir pizzayı adım adım yapmak anlamına geldiği bir oyun.

## Hikâye ✨

Mahalle pizzacısında ilk gününe başlayan küçük bir çırak aşçıyız. Usta her bölümde bir sipariş fişi
uzatıyor: "Bir sade sos, bir mantarlı!" Her mutfak çırağın bir sonraki ustalık basamağı:

1. **Mahalle Pizzacısı:** İlk gün. Malzemeler hazır, yalnızca hamura taşımak gerekiyor.
2. **Usta Mutfağı:** Usta artık malzemeleri hazırlamayı da öğretiyor: rende, bıçak, çöp.
3. **Kalabalık Akşam:** Cuma akşamı. Zemine yağ dökülmüş, dükkânın kedisi ayak altında dolaşıyor.

Son bölümü bitirince usta önlüğünü çırağa veriyor ve kısa bir kapanış ekranı çıkıyor. Hikâye
yalnızca bölüm başlarındaki sipariş fişleriyle ve mutfak geçişlerindeki birer cümleyle anlatılır;
oyunu yavaşlatan ara sahne yok.

## İlham aldığımız oyunlar

- **Sokoban:** Kutuları yalnızca itebilmek, çekememek. Yanlış itilen kutu köşede sıkışıyor, bu
  yüzden düşünerek oynamak gerekiyor.
- **Baba Is You:** Küçük, tek ekranlık bölümler ve her hamleyi geri alabilmek.
- **Overcooked:** Mutfak teması ve malzemeyi değiştiren istasyonlar (doğrama, rendeleme).

**Bizim farkımız:** İtilen şeyler soyut kutular değil, malzemeler. Bir peyniri rendeden geçirince
rendelenmiş peynire dönüşüyor. Bölümü çözmek bir pizzayı adım adım yapmak oluyor.

## Tasarım ilkeleri ✨

Bir mekanik ya da bölüm hakkında karar verirken bu dört soruya bakıyoruz:

1. **Her şey ekranda görünür.** Gizli kural ya da şans yok. Kedi bile her zaman aynı yolda yürür.
   Oyuncu kaybederse bunun nedenini görebilmeli.
2. **Hata cezalandırılmaz.** Her hamle geri alınabilir, süre yok. Hata yapmak keşfetmenin parçası.
3. **Bir bölüm, bir fikir.** Her bölümün öğrettiği ya da sınadığı tek bir "aha!" anı olmalı.
   Bölümü tasarlarken önce o anı yazarız, haritayı sonra çizeriz.
4. **Mekanik az, birleşimi çok.** Yeni mekanik eklemek yerine var olanları yeni biçimde birleştiririz.

## Oyuncu deneyimi ve amaç

Her bölüm tek ekranlık bir mutfak. Sol üstte bir tarif kartı (sipariş fişi) var, mesela
"rendelenmiş peynir + dilimlenmiş mantar". Oyuncunun amacı malzemeleri hazırlayıp hamura itmek,
sonra hamuru fırına götürmek. Süre yok, oyuncu istediği kadar düşünebilir. Çözümü bulunca o "aha!"
hissini yaşatmak istiyoruz.

Toplam **15 bölüm**, **3 mutfağa** ayrılmış. Her mutfak yeni bir mekanik getiriyor.

| Mutfak | Bölüm | Yeni mekanikler |
| --- | --- | --- |
| 1. Mahalle Pizzacısı | 1-5 | Yürüme, itme, hamur, fırın |
| 2. Usta Mutfağı | 6-10 | Rende, bıçak, çöp kutusu |
| 3. Kalabalık Akşam | 11-15 | Yağlı zemin, kedi |

Son bölümde bütün mekanikler bir arada kullanılıyor. O da çözülünce oyun bitiyor.

## Platform, tür ve hedef kitle

- **Platform:** Windows PC. Godot web çıktısı da verdiği için itch.io'ya da koyabiliriz.
  CI/CD her `main` push'unda ikisini de derliyor.
- **Motor:** Godot 4.7.2 (GDScript). 2D için kolay ve ücretsiz olduğu için seçtik.
- **Tür:** Tek oyunculu, bulmaca, sıra tabanlı.
- **Hedef kitle:** Kısa ama düşündüren bulmacaları seven, 10 yaş üstü herkes. Son bölümler bulmaca
  oyunlarına alışık olanlar için daha zor olacak.
- **Oynama süresi ✨:** Bir bölüm 1-5 dakika, oyunun tamamı yaklaşık 1-1,5 saat.

Oyun hyper casual değil, çünkü her bölümde plan yapmak ve birkaç mekaniği birlikte düşünmek gerekiyor.

## Oyun döngüsü

```
Ana menü → Bölüm seçme → Bölüm
                            │
            ┌───────────────┴──────────────┐
            │ Tarif kartına bak            │
            │ Malzemeyi hazırla (rende,    │◄── Z: geri al
            │   bıçak) ve hamura it        │◄── R: baştan başla
            │ Hamuru fırına it             │
            └───────────────┬──────────────┘
                            ▼
            Pizza pişti → 1-3 yıldız → Sonraki bölüm
```

Malzeme sıkışırsa ya da yanlış malzeme hamura girerse oyuncu hamlesini geri alıyor ya da bölümü
baştan başlatıyor.

## Yıldızlar ve ilerleme

- **Yıldızlar:** Hamle sayısına göre 1-3 yıldız. Sınırlar her bölüm için ayrı belirlenir.
  Ayrıntılar [MEKANIKLER.md](MEKANIKLER.md#yıldızlar)'de.
- **Bölüm kilidi ✨:** Bir bölümü bitirince sonraki iki bölüm açılır. Böylece takılan oyuncu bir
  bölümü atlayıp sonra dönebilir, ama mutfaklar sırayla açılır.
- **Kayıt ✨:** Açılan bölümler, en iyi hamle sayıları ve yıldızlar otomatik kaydedilir
  (Godot'nun `user://` klasörüne). Ayarlarda "ilerlemeyi sıfırla" düğmesi bulunur.
- **Usta yıldızı ✨:** Bir bölümü olabilecek en az hamleyle bitirene, yıldızların yanında küçük bir
  usta şapkası gösterilir. Ek ödül değildir, yalnızca meraklılar için.

## Arayüz ve kontroller

**Ekranlar:** ana menü, bölüm seçme (yıldızlarla), oyun ekranı, duraklatma menüsü, bölüm sonu
ekranı, ✨ ayarlar (ses düzeyleri, tam ekran) ve ✨ emeği geçenler (hazır asset'lerin sahipleri).

**Oyun ekranı:**

```
┌──────────────────────────────────────────────┐
│ [Sipariş fişi]                  Hamle: 12     │
│  ✔ Sos  ☐ Peynir               ★★★ ≤ 19      │
│                                              │
│              (mutfak ızgarası)               │
│                                              │
│ Z geri al · R baştan · Esc duraklat          │
└──────────────────────────────────────────────┘
```

- Sol üstte tarif kartı. Hamura eklenen malzemenin yanına tik düşer ✨.
- Sağ üstte hamle sayısı ve ✨ üç yıldız için gereken hamle sınırı.
- ✨ Altta kısa tuş hatırlatıcısı (ilk mutfakta görünür, sonra ayarlardan açılır).

| Tuş | İş |
| --- | --- |
| Ok tuşları / WASD | Yürüme ve itme |
| Z | Geri al (basılı tutunca art arda geri alır ✨) |
| R | Bölümü baştan başlat (bu da geri alınabilir ✨) |
| Esc | Duraklat |
| Fare | Menüler |

## Erişilebilirlik ✨

- Malzemeler yalnızca renkle değil **biçimle de** ayrılır (domates yuvarlak, peynir üçgen dilim,
  mantar şapkalı...). Renk körü bir oyuncu da tarif kartını okuyabilmeli.
- Müzik ve efekt sesi ayrı ayrı kısılabilir.
- Ekran sarsıntısı gibi efektler ayarlardan kapatılabilir.
- Süre baskısı yok; oyun tek tuşla oynanabilir, hızlı refleks gerekmez.

## Vakit kalırsa

- Ekstra bölümler
- İpucu sistemi: bir bölümde çok uzun süre takılan oyuncuya bir sonraki doğru itişi gösterme
- Telefon için dokunmatik kontroller (kaydırarak yürüme)
- ✨ Bölüm düzenleyici: oyuncunun kendi mutfağını çizip arkadaşına göndermesi
