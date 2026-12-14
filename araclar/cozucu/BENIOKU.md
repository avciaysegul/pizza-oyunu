# Bölüm çözücü

Bir bölümün çözülüp çözülemediğini ve en kısa çözümün kaç hamle olduğunu bulur. Bölüm
tasarlarken "bu harita çözülüyor mu, kaç hamle?" sorusunun cevabı buradan gelir; `bolumler.gd`'deki
`en_kisa` değerleri (yıldızlar bunlara göre verilir) bu çözücüyle bulundu.

Çözücü oyunun kurallarının (`betikler/bolum.gd`) Go ile yazılmış bir kopyası ve bütün olası
hamleleri genişlik öncelikli arar (BFS), bu yüzden bulduğu çözüm gerçekten en kısasıdır. Kurallar
değişirse `cozucu.go` da aynı şekilde değiştirilmeli.

## Kurulum

[Go](https://go.dev/dl/) 1.21 ya da yenisi yeterli. Başka bir şey gerekmez.

## Kullanım

Komutlar bu klasörde (`araclar/cozucu`) çalıştırılır.

```
go run .                      # bütün bölümleri çözer, en_kisa ile karşılaştırır (birkaç dakika)
go run . -bolum 5 -cozum      # yalnızca 5. bölüm ve bulunan çözüm (↑↓←→ okları)
go run . -harita yeni.txt -tarif sos,peynir,zeytin,misir   # yeni bir harita dene
go run . -bolum 8 -yasak sucuk  # sucuk hamura hiç girmeden çözülüyor mu?
go test ./...                 # çözücünün kendi hızlı testleri
```

Harita dosyası `bolumler.gd`'deki harflerle yazılır (açıklaması `betikler/harita.gd`'de), her satır bir
satır. Büyük ve açık haritalarda durum sayısı çok artabilir. Çözücü 30 milyon durumda durur; daha
fazlası için `-sinir 60000000` verilebilir, ama bu çok bellek ister.

Bir bölüm çözülemezse ya da en kısa çözüm `en_kisa`'dan farklıysa program hata koduyla biter.
GitHub'da "Bölümleri doğrula" işi bölümler ya da kurallar her değiştiğinde bunu kendiliğinden çalıştırır.

## Yeni bölüm eklerken

1. Haritayı bir dosyaya yazıp `-harita` ile deneyin; çözülene ve hamle sayısı istediğiniz gibi olana
   kadar düzenleyin.
2. Bölümü `bolumler.gd`'deki `LISTE`'ye ekleyin; `en_kisa`'ya çözücünün bulduğu sayıyı yazın.
3. `go run . -bolum <no> -cozum` ile çözümü alın ve bölümün `cozum` alanına yazın. Oyundaki
   "Çözümü izle" bunu oynatır; Godot testleri de bu çözümü oyunun kendi kurallarıyla oynayıp pizzanın
   fırına girdiğini denetler.
