# Çalışma Planı

6 hafta. Her haftanın sonunda oyun **çalışır** durumda olmalı: `main`'e giden her şey CI'dan geçer ve
"Son sürüm" sayfasından indirilip oynanabilir.

İş bölümü ✨: "Kim" sütununu birlikte dolduralım. Öneri: biri oyun kuralları ve bölümler (kod +
harita), diğeri görseller, arayüz ve sesler; her hafta birbirimizin işini oynayıp deneriz.

| Hafta | Yapılacaklar | Kim | Bitti mi? |
| --- | --- | --- | --- |
| 1 | Godot projesini kurmak, ızgara ve aşçının hareketi, ilk çizimler | | Proje, ızgara, yürüme ve CI/CD ✔ · çizimler ☐ |
| 2 | İtme, geri alma, hamur-tarif-fırın; bölümleri metin dosyasından okuma ✨; 1-5. bölümler | | ☐ |
| 3 | Rende, bıçak, çöp kutusu, menüler; 6-10. bölümler | | ☐ |
| 4 | Yağlı zemin, kedi, son çizimler; 11-15. bölümler | | ☐ |
| 5 | Sesler, yıldız sistemi, kayıt ✨, arkadaşlara oynatıp test etmek | | ☐ |
| 6 | Hata düzeltme, derleme ve teslim | | ☐ |

## Haftalık ayrıntı

### 1. hafta: Temel

- [x] Godot projesi, GitHub deposu, CI/CD
- [x] Izgara ve yürüme (testli)
- [ ] Aşçının ilk çizimi (Piskel), damalı zemin
- [ ] Tasarım belgelerinin üzerinden birlikte geçip [KARARLAR.md](KARARLAR.md)'deki önerileri onaylamak

### 2. hafta: Bir pizza yapabilmek

- [ ] İtme (testli: arkası doluysa itilemez, iki malzeme itilemez)
- [ ] Hamur ve tarif (testli: doğru malzeme eklenir, yanlış malzeme bozar)
- [ ] Fırın (testli: eksik pizza girmez)
- [ ] Geri al ve baştan başla (testli)
- [ ] Bölümleri metin dosyasından okumak, 1-5. bölümleri eklemek
- [ ] Tarif kartı ve hamle sayacı

### 3. hafta: Usta mutfağı

- [ ] Rende, bıçak, çöp kutusu (testli)
- [ ] Ana menü, bölüm seçme, duraklatma menüsü
- [ ] 6-10. bölümlerin haritaları (çözücüyle denenmiş)

### 4. hafta: Kalabalık akşam

- [ ] Yağlı zemin ve kedi (testli)
- [ ] 11-15. bölümlerin haritaları
- [ ] Bütün çizimlerin son hâli

### 5. hafta: Ses ve cila

- [ ] Müzik ve efektler
- [ ] Yıldızlar, kayıt, bölüm sonu ekranı
- [ ] En az 3 arkadaşa oynatmak; nerede takıldıklarını not almak

### 6. hafta: Teslim

- [ ] Oyun testlerinden çıkan hataları düzeltmek
- [ ] Emeği geçenler ekranı ve `ATIFLAR.md`
- [ ] Son derleme, teslim

## Vakit kalırsa

Ekstra bölümler, ipucu sistemi, telefon için dokunmatik kontroller, ✨ bölüm düzenleyici.

## Birlikte çalışma kuralları

- İkimiz de doğrudan `main`'e gönderiyoruz. Göndermeden önce `git pull`.
- Aynı sahne dosyasını (`.tscn`) aynı anda değiştirmiyoruz; birleştirmesi zor. Hangi sahne üzerinde
  çalıştığımızı WhatsApp'tan haber veriyoruz ✨.
- Yeni bir kural kodlanmadan önce [MEKANIKLER.md](MEKANIKLER.md)'ye yazılır ve testi eklenir.
- CI kırmızıysa önce onu düzeltiyoruz.
