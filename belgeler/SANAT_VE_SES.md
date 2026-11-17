# Sanat ve Ses

## Görsel stil

- Kuşbakışı, **32×32 piksel** kareler. Oyun 480×270 çözünürlükte çizilir ve pencereye 3 kat büyütülür
  (piksel sanat bulanıklaşmasın diye "en yakın piksel" süzgeci açık).
- Sıcak renkler: domates kırmızısı, peynir sarısı, fesleğen yeşili.
- Zemin, kırmızı-beyaz damalı pizzacı örtüsü gibi.
- Yiyecekleri, zemini ve menü düğmelerini hazır paketlerden alacağız. Aşçıyı, hamuru, istasyonları
  ve kediyi kendimiz **Piskel** ile çizeceğiz.

### Renk paleti ✨

Bütün çizimlerde ve arayüzde bu renklerden çıkmamaya çalışıyoruz; hazır paketlerden gelen
görsellerin renkleri buna yakınsa dokunmuyoruz.

| Ad | Renk | Nerede |
| --- | --- | --- |
| Domates | `#C8102E` | Sos, damalı zeminin kırmızısı, uyarılar |
| Un beyazı | `#F5F0E6` | Damalı zeminin beyazı, metin arka planı |
| Peynir | `#FFD23F` | Peynir, yıldızlar, aşçının şapka bandı |
| Hamur | `#F2D7A0` | Hamur |
| Kabuk | `#C9893A` | Pişmiş kenar, ahşap |
| Fesleğen | `#2E8B3A` | Fesleğen, "tamam" tikleri |
| Fırın | `#4A3428` | Duvarlar, tezgâh, fırın |
| Kömür | `#2B2523` | Metin, çizgiler |

### Kendi çizeceklerimiz

| Çizim | Kareler (animasyon) | Not |
| --- | --- | --- |
| Aşçı | 4 yön × 2 kare yürüme, 4 yön itme | Beyaz önlük, büyük aşçı şapkası; kuşbakışında bile tanınsın |
| Hamur | Boş, malzemeli (her malzeme ayrı katman), bozuk, pişmiş | Malzemeler hamurun üstüne katman olarak çizilir |
| Fırın | Kapalı, "olmaz" sallanması, açılıp kapanma | Taş fırın, ağzı ateşli |
| Rende, bıçak | Boş, çalışırken (2-3 kare) | |
| Çöp kutusu | Kapalı, kapak açılıp kapanma | |
| Yağlı zemin | Hafif parlayan 2-3 kare | Damalı zeminin üstüne yarı saydam |
| Kedi | 4 yön × 2 kare yürüme, oturma | Turuncu tekir ✨ |

### Hissiyat (küçük ama oyunu canlandıran şeyler) ✨

- İtilen malzeme bir kare kayarken hafifçe ezilip esner (squash and stretch).
- Malzeme hamura düşünce küçük bir "pof" toz bulutu ve tarif kartında tikin belirmesi.
- Duvara yürüyünce aşçı yerinde hafifçe sarsılır.
- Pizza fırına girince fırın ağzı parlar, bölüm sonu ekranında yıldızlar tek tek gelir.
- Bütün hareketler 0,1 saniyelik yumuşak geçişlerle yapılır; hızlı basan oyuncuyu bekletmez
  (yeni tuşa basılınca önceki animasyon hemen biter).

## Ses tasarımı

**Müzik:** Sakin, mandolin ve akordeonlu İtalyan havasında bir şey. Her mutfak için ayrı bir parça
olursa güzel olur ✨ (3. mutfakta biraz daha hareketli).

**Efektler:**

| Olay | Ses | Kaynak |
| --- | --- | --- |
| Adım | Hafif tıkırtı (art arda aynı gelmesin diye perdesi biraz değişir ✨) | jsfxr |
| İtme | Sürtünme | jsfxr / Kenney |
| Duvara çarpma | Boğuk tok ses | Kenney Impact |
| Rendeleme, doğrama | Kısa hışırtı, "çat çat" | freesound / jsfxr |
| Malzeme hamura düşer | Yumuşak "pof" | jsfxr |
| Pizza bozuldu | Kısa inen melodi | jsfxr |
| Çöpe atma | Kapak sesi | freesound |
| Kayma (yağlı zemin) | Kayma "vııız" | jsfxr |
| Kedi | Miyavlama (kedi önünü kapatınca) | freesound |
| Fırın | Kapak + çıtırdama | freesound |
| Bölüm sonu | Kısa melodi | Kenney Music Jingles |
| Geri al | Kısa geri sarma sesi ✨ | jsfxr |
| Menü tıklamaları | Tık | Kenney Interface |

Kısa bip seslerini **jsfxr** (sfxr.me) ile kendimiz yapacağız.

## Kullanacağımız hazır asset'ler ve sesler

| Ne için | Kaynak | Lisans |
| --- | --- | --- |
| Yiyecek simgeleri | ghostpixxells.itch.io/pixelfood | Kontrol edilecek |
| Ek yiyecek simgeleri | henrysoftware.itch.io/godot-pixel-food | Kontrol edilecek |
| Mutfak zemini ve mobilya | limezu.itch.io/moderninteriors | Kontrol edilecek (ücretsiz ve ücretli sürümün koşulları farklı olabilir) |
| Menü düğmeleri | kenney.nl/assets/pixel-ui-pack | CC0 |
| Arayüz ve çarpma sesleri | kenney.nl/assets/interface-sounds, kenney.nl/assets/impact-sounds | CC0 |
| Bölüm sonu melodisi | kenney.nl/assets/music-jingles | CC0 |
| Müzik | incompetech.com | CC BY (adı yazılmalı) |
| Diğer sesler | freesound.org | Her ses için ayrı (CC0 ya da CC BY) |
| Kendi efektlerimiz | sfxr.me | Bizim |

**Lisans kuralı ✨:** Bir asset'i projeye eklerken adını, sahibini, bağlantısını ve lisansını
`ATIFLAR.md` dosyasına yazarız. "Emeği geçenler" ekranı bu dosyadan doldurulur. Lisansı belli olmayan
ya da ticari kullanıma kapalı bir asset'i kullanmayız; oyunu ileride itch.io'ya koyabilmek için bu
önemli. Kenney asset'leri CC0'dır, adlarını yazmak zorunlu değil ama yine de yazarız.

## Klasör düzeni ✨

```
gorseller/
  hazir/        # paketlerden gelen, değiştirmediğimiz dosyalar (paket adıyla alt klasör)
  bizim/        # Piskel'de çizdiklerimiz (.piskel kaynağı + .png)
sesler/
  muzik/
  efektler/
```
