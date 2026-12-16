# Taş Fırın Pizzacısı

Küçük bir aşçıyı mutfakta kare kare yürütüp malzemeleri hamura ittiğimiz, tarifi tamamlayıp pizzayı
fırına götürdüğümüz bir bulmaca oyunu. 

**Motor:** Godot 4.7.2 (GDScript) · **Platform:** Windows, Web, Android

> **Unity sürümü de var.** Oyunu Unity ile de yaptık: aynı bölümler, çizimler, sesler ve kurallar,
> C# ile Unity 6'da (WebGL). Tarayıcıda oyna: https://avciaysegul.github.io/pizza-oyunu/unity/
> O sürüm [`unity`](https://github.com/avciaysegul/pizza-oyunu/tree/unity)
> dalında ayrı olarak duruyor; iki sürüm birbirinden bağımsızdır, birleştirilmez. Kurulumu ve
> derlemesi o dalın [README](https://github.com/avciaysegul/pizza-oyunu/blob/unity/README.md)'sinde.
> Bu sayfa **Godot sürümünü** anlatır.

**Tarayıcıda oyna:** https://avciaysegul.github.io/pizza-oyunu/ (telefonda da oynanır; `main`'e her push'ta güncellenir)

**Telefonda:** oyun yatay oynanır. Telefon dik tutulunca "Oynamak için telefonunu yan çevir" ekranı çıkar. Android'de ilk dokunuşta oyun tam ekrana geçer ve yatay kalır. En iyisi oyunu telefona uygulama gibi kurmak: tarayıcının menüsünden **Ana ekrana ekle** (iPhone'da Safari'de Paylaş → Ana Ekrana Ekle) seçilince simgesinden tarayıcı çubukları olmadan, tam ekran açılır (Android'de yatay kilitli). Bu ayarlar `export_presets.cfg`'de; sayfaya eklenen kod `web/telefon.html`'de.

**Tasarım belgesi:** [belgeler/TASARIM.md](belgeler/TASARIM.md)

![15. bölüm, Calzone: aşçı malzemeleri iter, kedi yolunda gidip gelir](belgeler/gorseller/oynanis.gif)

| | |
| --- | --- |
| ![Dükkânın önü: ana menü](belgeler/gorseller/menu.png) | ![Bölüm kitabı](belgeler/gorseller/kitap.png) |
| ![Sipariş tahtası](belgeler/gorseller/siparisler.png) | ![Mutfağını kur: bölüm düzenleyici](belgeler/gorseller/duzenleyici.png) |

## Oyunda neler var

- **50 bölüm, 10 mutfak.** Her yeni mutfak bir tanıtım kartıyla açılır: rende, bıçak, soyacak, tava,
  çöp kutusu, yağlı zemin ve yolunda gidip gelen kedi. Hamle sayısına göre 1-3 yıldız verilir.
- **İpucu ve çözüm izleme.** İpucu sıradaki hamleyi gösterir, her biri 3 hamle sayılır. Bölüm
  sonunda kendi çözümün de baştan oynatılabilir.
- **Günün Pizzası.** Her gün herkese aynı bölüm; seri bahşişi ve sonucu paylaşma.
- **Sipariş tahtası ve dükkân.** Müşteriler, sabır, bahşiş; yükseltmeler, vitrin süsleri ve
  yıldızlarla açılan kupalar.
- **Mutfağını kur.** Bölüm düzenleyici; mutfak bir kodla ya da web'de bağlantıyla paylaşılır.
- **Başarımlar ve istatistikler.** On üç başarım. Oynanış sayıları yalnızca oyuncunun kendi
  kaydında durur, CSV olarak kopyalanabilir.
- **Ayarlar.** Türkçe ve İngilizce, sade zemin, az hareket, müzik ve efekt düzeyleri.

## Başlarken

1. [Godot 4.7.2](https://godotengine.org/download/archive/4.7.2-stable/)'yi indirin (standart sürüm, .NET değil).
   Herkes aynı sürümü kullanmalı; CI de bu sürümle çalışıyor.
2. Depoyu bilgisayarınıza indirin:
   ```bash
   git clone https://github.com/avciaysegul/pizza-oyunu.git
   ```
3. Godot'yu açın, **İçe Aktar** ile klasördeki `project.godot`'u seçin ve F5 ile çalıştırın.

Oyun sırasında Esc ya da sağ üstteki düğme duraklatma penceresini açar; oradan başka bölüme geçilebilir ya da en kısa çözüm izlenebilir (çözüm izlenen denemede yıldız verilmez).
Bölümler sırayla açılır; bölüm sonunda hamle sayısına göre 1-3 yıldız verilir. İlerleme ve her bölümdeki en iyi hamle sayısı kendiliğinden kaydedilir.
Ana menüdeki (ve bölüm seçme ekranındaki) **Siparişler** düğmesi sipariş tahtasını açar; düğmedeki kırmızı yuvarlak bugün bekleyen müşteri sayısını gösterir. Müşterilerin arkasındaki büyük pencereden cadde görünür; gökyüzü, güneş ya da ay, sokak lambaları ve karşıdaki pencereler oyuncunun bilgisayarındaki saate göre kendiliğinden değişir (sabah, öğle, akşam, gece); karşı kaldırımdan da saate uygun biri geçer: sabah simitçi, akşam köpeğini gezdiren, gece bir sokak kedisi. Kapıya on farklı müşteri gelir: Nermin Teyze, Rıza Amca, öğrenci Defne, küçük Emir, Kaan Bey, ressam Selin, baretli Hasan Usta, Zeynep, kapüşonlu Kerem ve nöbete yetişmeye çalışan Doktor Elif. Dükkân gün gün çalışır: her gün 5 müşteri gelir, tezgâhta en çok üçü bekler, gerisi kapıda sırasını bekler. Her müşteri açılmış bölümlerden birinin pizzasını bir hamle sınırıyla ister (normal müşteri 2 yıldızın sınırını, "Acelesi var!" diyen müşteri en kısa çözüme yakın bir sınırı). Pizza sınırı aşmadan fırına girerse müşteri bahşiş bırakır; sınır dolarsa müşteri kaçar. Müşterilerin sabrı dakikayla ölçülür ve kişiden kişiye değişir (öğle arasındaki Kaan Bey yarım saat, Nermin Teyze bir saatten fazla bekler); balonda kalan dakika yazar. Tezgâhta zaman hamleyle geçer: bir pizza bittiğinde, onun için yapılan her hamle bekleyenlere yarım dakika olarak yazılır. Bekleyen müşteri sabrının üçte ikisinde sıkılır, altıda beşinde kızar (yüzünden belli olur); sabrı biten bahşiş bırakmadan gider. Sipariş yapılırken hamle azaldıkça müşteri huzursuzlanır, sınır dolarsa üzülerek gider. Hangi siparişin önce, ne kadar az hamleyle yapılacağına oyuncu karar verir. Günün bütün müşterileri gidince gün sonu özeti gelir ve yeni gün açılır; günler ilerledikçe aceleci müşteri artar. 

Bahşişler tahtadaki **Dükkân** düğmesiyle açılan kara tahtada harcanır. Tahtanın beş sayfası var. **Dükkân için** sayfasında yükseltmeler: rahat tabureler (müşteriler 15 dakika daha bekler), taş fırın ustalığı (her siparişe 2 hamle), dördüncü tabure (tezgâhta dört müşteri), ışıklı tabela (günde bir müşteri fazla, daha çok aceleci), bahşiş kavanozu (her teslimde 5 bahşiş fazla), çay ocağı (bekleyenlere zaman daha yavaş geçer), müşteri defteri (günde bir müşteri daha) ve altın kürek (acelesi olanlar 10 bahşiş fazla bırakır). **Vitrin süsleri** (hoş geldin paspası, sardunya saksıları, fener dizisi, kaldırım panosu, İtalyan tentesi, teslimat bisikleti, sarımsak örgüsü, kapı çanı), **Kaldırım** (pencere çiçekliği, neon dilim, kaldırım masası, Vespa, sokak lambası, gerçek saati gösteren duvar saati, İtalyan bayrağı, güvercinler), **Aşçı** (yeşil fular, kıvrık bıyık, pizzacı önlüğü, altın aşçı şapkası, yuvarlak gözlük, usta rozeti, odun kürek, sıcak dilim) ve **Kedi** (tasma, yün yumağı, mama kabı, kedi sepeti, pembe fiyonk, oyuncak balık, kelebek) sayfalarındaki 31 süs 150 bahşişten başlar ve alınınca hemen ana menüdeki dükkânın önüne konur. Tahtanın sağındaki ayrı **Depo** bölümünde alınan süsler (sayfa sayfa) listelenir; birine basınca dükkânın önünden kaldırılır ya da yerine konur. Bahşiş bölüm açmaz; bölümler yalnızca pizza yaparak açılır. Siparişler, gün, bahşiş ve alınanlar ilerlemeyle birlikte kaydedilir.
Kenney paketlerinden 13 efekt sesi, OpenGameArt'tan müzik ve kedi sesi var (kaynaklar `varliklar/sesler/BENIOKU.md`). Ayarlar ekranından ses düzeyleri, dil (Türkçe ya da İngilizce) ve tam ekran değiştirilebilir. İlk açılışta dil, bilgisayarın diline göre seçilir.

İlerleme dosyası Windows'ta `%APPDATA%\Godot\app_userdata\Taş Fırın Pizzacısı\ilerleme.json`. Baştan başlamak için
bu dosyayı silin. Ayarlar aynı klasörde `ayarlar.json` dosyasında.

## Kontroller

| Tuş | İş |
| --- | --- |
| Ok tuşları / WASD | Yürüme ve itme |
| Z | Geri al |
| R | Bölümü baştan başlat |
| Esc | Duraklat / geri dön |
| Enter, fare | Menülerde seçim |

Telefonda ve fareyle: parmağı kaydırdığın yöne aşçı bir kare yürür; parmağı kaldırmadan sürüklemeye
devam edersen art arda yürür. Kısa bir dokunuşta aşçının dokunulan tarafına doğru bir adım atar.
Alt köşelerdeki düğmeler geri alır ve baştan başlatır, sağ üstteki düğme duraklatır. Tarif kitabında
parmakla sola ya da sağa kaydırınca sayfa, dükkânda sekme değişir. Telefonda düğmeye basınca ve aşçı
duvara çarpınca kısa bir titreşim olur.

## Klasörler

- `sahneler/`: Godot sahneleri (`.tscn`): `menu` (ilk açılan), `bolum_secme`, `ayarlar`, `oyun`
- `betikler/`: oyun kodu (`.gd`). Oyun kuralları (ızgara, itme, tarif) çizimden ayrı tutulur ki test edilebilsin.
  - `bolum.gd`: bir bölümün kuralları (itme, hamur ve tarif, fırın, hamle sayısı, geri alma)
  - `harita.gd`: ASCII haritayı bölüme çevirir
  - `bolumler.gd`: bölümlerin haritaları, tarifleri, en kısa hamle sayıları ve yıldız kuralı. Yeni bölüm buraya eklenir.
  - `ilerleme.gd`: açılan bölümler ve en iyi hamleler; dosyaya kaydeder
  - `genel.gd`: bütün ekranların paylaştığı durum (ilerleme, seçili bölüm). `Genel` adıyla otomatik yüklenir.
  - `ses.gd`: sesler, müzik ve ayarların uygulanması. `Ses` adıyla otomatik yüklenir.
  - `ayarlar.gd`: müzik ve efekt sesi, tam ekran; dosyaya kaydeder
  - `tema.gd`: renk paleti ve menülerin görünümü
  - `menu.gd` (dükkân önü), `bolum_secme.gd` (deri kapaklı, mühürlü, sayfaları çevrilen menü), `ayarlar_ekrani.gd`: menü ekranları
  - `yildizlar.gd`: bölüm seçme ekranında ve bölüm sonunda gösterilen üç yıldız
  - `alev.gd`: menüdeki ve oyundaki fırınlarda kıpırdayan, kıvılcım saçan canlı ateş
  - `ceviri.gd`: oyunun İngilizcesi; kodda Türkçe metinler `tr()` içinden geçer
  - `siparisler.gd`: sipariş tahtasının kuralları (müşteriler, hamle sınırı, bahşiş); `siparis_tahtasi.gd`: tahta ekranı
  - `dokunma.gd`: dokunarak, kaydırarak ve sürükleyerek yürüme yönü; `kaydirma.gd`: kitapta ve dükkânda parmakla sayfa çevirme
  - `yumusak_hareket.gd`: aşçı, hamur, kedi ve malzemelerin yeni karelerine kayarak gitmesi (yalnızca çizim)
  - `oyun.gd`: oyun ekranı; tuşları okur, bölümü çizer, duraklatma ve bölüm sonu pencerelerini gösterir
- `varliklar/cizimler/`: 128×128 piksel çizimler; dosya adları için oradaki `BENIOKU.md`
- `varliklar/yazitipleri/`: Baloo 2 ve Lilita One yazı tipleri (OFL lisanslı, lisans dosyaları yanlarında)
- `varliklar/sesler/`: sesler; hangi dosya adının ne zaman çaldığı için oradaki `BENIOKU.md`
- `testler/`: testler. `test_` ile başlayan dosyadaki `test_` ile başlayan her yöntem bir testtir.
- `araclar/cozucu/`: bölüm çözücü (Go). Bir haritanın çözülüp çözülmediğini ve en kısa çözümünü bulur; kullanımı oradaki `BENIOKU.md`'de.

## Başka platformlar

- **itch.io:** sayfa metni, etiketler, yükleme ayarları ve kapak görseli
  [belgeler/ITCH.md](belgeler/ITCH.md)'de hazır. Sayfayı hesabın sahibi açar.
- **Android:** Godot'nun Android dışa aktarımı için bilgisayarda Android SDK, JDK 17 ve bir imza
  anahtarı gerekir. Adımlar [belgeler/ITCH.md](belgeler/ITCH.md)'nin sonunda. Şimdilik telefonda en kolay yol web sürümünü
  **Ana ekrana ekle** ile kurmak (yukarıda).

## Testler

```bash
godot --headless --path . -s res://testler/calistir.gd
```

Windows'ta `godot` yerine indirdiğiniz `Godot_v4.7.2-stable_win64_console.exe` dosyasının yolunu yazın.

## Çalışma düzeni ve CI/CD

- İkimiz de doğrudan `main` dalına gönderiyoruz. Göndermeden önce `git pull` yapın; aynı sahne dosyasını
  (`.tscn`) ikimiz aynı anda değiştirmeyelim, birleştirmesi zor oluyor.
- **CI:** Her push'ta GitHub Actions testleri çalıştırır. Kırmızı çarpı görürseniz **Actions** sekmesinden
  hangi testin kaldığına bakın ve düzeltin.
- **CD:** `main`'e gelen push testleri geçerse Windows ve Web sürümü derlenir ve depodaki
  **Releases > Son sürüm** sayfasına konur. Oyunun son halini oradan indirebilirsiniz.
