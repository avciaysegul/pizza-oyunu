# Mekanikler

Bu belge her mekaniğin **kesin kurallarını** yazar. Kod bu kurallara göre yazılır, testler bu
kuralları denetler. Bir kural değişirse önce burası güncellenir.

✨ ile işaretli kurallar Word belgesinde yazmayan, sonradan karar verilmesi gereken özel durumlardır.
Hepsi [KARARLAR.md](KARARLAR.md)'de onay bekliyor.

## Temel kavramlar

- **Izgara:** Mutfak karelerden oluşur. Her şey bir karede durur, yarım kare hareket yoktur.
- **Hamle:** Oyuncunun bir yön tuşuna basması ve bunun sonucunda **bir şeyin değişmesi**. Duvara
  yürümeye çalışmak ya da itilemeyen bir malzemeyi itmeye çalışmak hamle sayılmaz ✨.
- **Tur:** Bir hamle ve ardından olan her şey (kayma, kedinin adımı). Geri alma tur tur çalışır.

## Temel mekanikler (1. mutfak)

### Yürüme

- Aşçı her tuşta bir kare ilerler.
- Duvardan, fırından ve çöp kutusundan geçemez.
- Rende ve bıçak zemindedir; aşçı üstlerinden yürüyebilir ✨.

### İtme

- Aşçı bir malzemeye ya da hamura doğru yürüyünce onu bir kare iter.
- Arkası doluysa (duvar, başka bir malzeme, hamur, kedi) itemez ve aşçı yerinde kalır.
- Aynı anda yalnızca **bir** şey itilebilir. Arka arkaya duran iki malzeme itilemez (Sokoban kuralı).
- Malzeme ya da hamur **çekilemez**.

### Hamur ve tarif

- Her bölümde bir hamur ve bir tarif vardır. Tarif, hamura eklenmesi gereken malzemelerin listesidir.
- Bir malzeme hamurun bulunduğu kareye itilince **hamura eklenir**. Malzeme haritadan kalkar, hamurun
  üstünde görünür ve tarif kartında yanına tik düşer.
- Eklenme sırası önemli değildir ✨.
- **Tarifte olmayan** bir malzeme ya da **aynı malzemenin ikincisi** hamura eklenirse pizza
  **bozulur** ✨. Bozuk pizza fırına girmez. Tarif kartı kırmızıya döner ve
  "Pizza bozuldu! Z ile geri al" yazısı çıkar.
- Hamur da itilebilir ve üstündeki malzemelerle birlikte taşınır.
- Hamur bir malzemeye doğru itilemez; malzeme hamura itilir, tersi değil ✨.

### Fırın

- Tarifi tamamlanmış hamur fırına itilince pizza pişer ve bölüm biter.
- Eksik ya da bozuk pizza fırına girmez; fırın duvar gibi davranır. Fırın kapağı kısa bir
  "olmaz" animasyonu yapar ✨.
- Fırına malzeme itilemez.

## Yan mekanikler

### Rende ve bıçak (2. mutfak)

| İstasyon | Kabul ettiği | Sonuç |
| --- | --- | --- |
| Rende | Bütün peynir | Rendelenmiş peynir |
| Bıçak | Bütün mantar, bütün sucuk | Dilimlenmiş mantar, dilimlenmiş sucuk |

- Kabul ettiği bir malzeme istasyonun karesine itilince dönüşür ve **o karede kalır**. Hamura
  götürmek için oradan bir kez daha itmek gerekir.
- Kabul etmediği malzeme (rendeye mantar, zaten rendelenmiş peynir) istasyona itilemez; istasyon o
  malzeme için duvar gibi davranır ✨.
- Hamur istasyona itilemez ✨.
- Tarifte hep **işlenmiş** malzeme istenir. Bütün peynir hamura eklenirse pizza bozulur.
- 1. mutfakta malzemeler zaten hazır gelir (rendelenmiş peynir, dilimlenmiş mantar...).

### Çöp kutusu (2. mutfak)

- Bir malzeme çöp kutusuna itilince yok olur. Çöp kutusu dolmaz.
- Hamur çöpe atılamaz ✨ (yoksa bölüm tek hamlede çözülemez hâle gelir ve bu hiç öğretici değil).
- Gerekli bir malzemeyi atarsan bölüm çözülemez olur. Oyun bunu fark ederse tarif kartında
  "Bu malzeme artık kalmadı" uyarısı gösterir ✨.

### Yağlı zemin (3. mutfak)

- Yağlı zemine itilen malzeme **bir şeye çarpana kadar** kayar.
- Kayan malzeme önüne duvar, başka bir malzeme, kedi ya da fırın gelince durur.
- Yağlı zemin bitince kayma da biter: malzeme **ilk yağsız karede durur** ✨.
- Kayarken hamura çarparsa hamura eklenir ✨ (normal itmeyle aynı kural).
- Kayarken çöp kutusuna gelirse çöpe düşer; rende ya da bıçağa gelirse işlenir ve orada durur ✨.
- Hamur da kayar. Tarifi tamamsa ve fırına doğru kayıyorsa fırına girer ✨.
- **Aşçı kaymaz** ✨. Yağlı zeminde normal yürür.

### Kedi (3. mutfak)

- Kedi her turda, aşçının hamlesinden **sonra** bir kare yürür.
- Kedinin yolu sabittir ve haritada kesik çizgiyle gösterilir ✨. Yolun sonuna gelince geri döner
  (ileri-geri devriye) ✨. Şans yoktur.
- Kedinin önü doluysa (malzeme, hamur, aşçı) o tur bekler.
- Kedinin olduğu kareye malzeme itilemez; aşçı da kedinin üstüne yürüyemez.
- Kedi itilemez ve yağlı zeminde kaymaz.
- Geri alınca kedi de bir önceki yerine döner.

## Geri al, baştan başla ve yıldızlar

### Geri al

- **Z**, son turu bütünüyle geri alır: aşçı, malzemeler, hamurun üstü, kedi.
- Sınırsız geri alma vardır; bölümün başına kadar gidilebilir.
- Geri alınan hamle hamle sayısından düşülür ✨.

### Baştan başla

- **R** bölümü ilk hâline döndürür.
- Baştan başlamak da geri alınabilir ✨ (yanlışlıkla R'ye basan, Z ile önceki hâline döner).

### Yıldızlar

Her bölüm için **ustanın hamlesi** belirlenir: bölümün çözücüyle bulunan en kısa çözümünün hamle
sayısı ([BOLUMLER.md](BOLUMLER.md)'deki tablolarda).

| Yıldız | Koşul ✨ |
| --- | --- |
| ★★★ | Ustanın hamlesi + %20'ye kadar (yukarı yuvarlanır) |
| ★★☆ | Ustanın hamlesinin 2 katına kadar |
| ★☆☆ | Bölümü bitirmek |

Örnek: Ustanın hamlesi 19 ise 3 yıldız için en fazla 23, 2 yıldız için en fazla 38 hamle.

Ustanın hamlesine tam eşit bitirene usta şapkası verilir ✨.
