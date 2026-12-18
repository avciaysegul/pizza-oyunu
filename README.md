# Taş Fırın Pizzacısı

Küçük bir aşçıyı mutfakta kare kare yürütüp malzemeleri hamura ittiğimiz, tarifi tamamlayıp pizzayı
fırına götürdüğümüz bir bulmaca oyunu.

## İki sürüm

Oyunu iki motorla yaptık. İkisi aynı oyundur (aynı bölümler, çizimler, sesler ve kurallar) ama
birbirinden bağımsız çalışır; ayrı dallarda dururlar ve birleştirilmezler.

| | Unity sürümü | Godot sürümü |
| --- | --- | --- |
| Dal | `unity` (bu dal) | [`main`](https://github.com/avciaysegul/pizza-oyunu/tree/main) |
| Motor ve dil | Unity 6 (6000.6.8f1), C# | Godot 4.7.2, GDScript |
| Platform | Web (WebGL) | Web, Windows, Android |
| Oyna | https://avciaysegul.github.io/pizza-oyunu/unity/ | https://avciaysegul.github.io/pizza-oyunu/ |
| Nasıl yapıldı | Godot sürümündeki kurallar, veriler ve çizimler C#'a taşındı; ekranlar koddan çizilir | İlk sürüm; oyun burada tasarlandı |

Bu sayfanın geri kalanı **Unity sürümünü** anlatır. Godot sürümünün kurulumu, testleri ve klasörleri
`main` dalındaki [README](https://github.com/avciaysegul/pizza-oyunu/blob/main/README.md)'de.

Bilgisayarda ikisini ayrı klasörlerde tutmak için (aynı depo, iki dal):

```powershell
git clone -b unity https://github.com/avciaysegul/pizza-oyunu.git pizza-oyunu
git -C pizza-oyunu worktree add ../pizza-oyunu-godot main
```

`pizza-oyunu` Unity ile, `pizza-oyunu-godot` Godot ile açılır.

![Oynanış: aşçı malzemeleri iter, kedi yolunda gidip gelir](belgeler/gorseller/oynanis.gif)

| | |
| --- | --- |
| ![Dükkânın önü: ana menü](belgeler/gorseller/menu.png) | ![Bölüm kitabı](belgeler/gorseller/kitap.png) |
| ![Sipariş tahtası](belgeler/gorseller/siparisler.png) | ![Mutfağını kur: bölüm düzenleyici](belgeler/gorseller/duzenleyici.png) |

## Oyunda neler var

İki sürümde de aynı:

- **100 bölüm, 14 mutfak.** Her yeni mutfak bir tanıtım kartıyla açılır: rende, bıçak, soyacak, tava,
  ızgara, havan, çöp kutusu, yağlı zemin ve yolunda gidip gelen kedi. Hamle sayısına göre 1-3 yıldız verilir.
- **İpucu ve çözüm izleme.** İpucu sıradaki hamleyi gösterir. Bölüm sonunda en kısa çözüm ya da kendi
  çözümün baştan oynatılabilir.
- **Günün Pizzası.** Her gün herkese aynı bölüm; seri bahşişi.
- **Sipariş tahtası.** Kapıya on farklı müşteri gelir; her biri açılmış bölümlerden birini bir hamle
  sınırıyla ister. Sabırları dakikayla ölçülür, sınırı aşmadan teslim edilen pizzaya bahşiş bırakırlar.
  Pencereden görünen cadde bilgisayarın saatine göre sabah, öğle, akşam ya da gece olur.
- **Dükkân.** Bahşişle yükseltmeler, vitrin süsleri, kaldırım süsleri, aşçıya ve kediye eşyalar;
  yıldızlarla açılan kupalar. Alınan süsler ana menüdeki dükkânın önüne konur, Depo'dan kaldırılabilir.
- **Mutfağını kur.** Bölüm düzenleyici: kendi mutfağını çiz, pişirip dene, bağlantısını arkadaşına gönder.
- **Başarımlar ve istatistikler.** On üç başarım.
- **Ayarlar.** Türkçe ve İngilizce, sade zemin, az hareket, müzik ve efekt düzeyleri.

## Kontroller

| Tuş | İş |
| --- | --- |
| Ok tuşları / WASD | Yürüme ve itme |
| Z | Geri al |
| R | Bölümü baştan başlat |
| H | İpucu |
| Esc | Duraklat / geri dön |
| Enter, fare | Menülerde seçim |

Telefonda ve fareyle: parmağı kaydırdığın yöne aşçı bir kare yürür; parmağı kaldırmadan sürüklemeye
devam edersen art arda yürür. Kısa bir dokunuşta aşçının dokunulan tarafına doğru bir adım atar.
Alt köşelerdeki düğmeler geri alır ve baştan başlatır, sağ üstteki düğme duraklatır. Kitapta ve
dükkânda parmakla sola ya da sağa kaydırınca sayfa değişir.

## Başlarken

1. Unity Hub'dan **Unity 6000.6.8f1**'i kurun; kurarken **Web Build Support** modülünü de seçin.
2. Depoyu indirip `unity` dalına geçin:
   ```bash
   git clone -b unity https://github.com/avciaysegul/pizza-oyunu.git
   ```
3. Unity Hub'da **Add → Add project from disk** ile klasörü seçip açın. Proje açılınca oyunun sahnesi
   `Assets/Sahneler/Ana.unity` kendiliğinden açılır; **Play**'e basınca oyun ana menüden başlar.

Sahnede elle konmuş bir nesne yoktur: oyun `Kok.cs`'teki `RuntimeInitializeOnLoadMethod` ile kendini
kurar, ekranları koddan çizer.

İlerleme ve ayarlar `PlayerPrefs`'te tutulur (web'de tarayıcının kendi deposunda).

## WebGL derlemesi

Editörde menüden **Taş Fırın → WebGL derle**. Çıktı `Derleme/WebGL` klasörüne yazılır. Editör açıkken
projenin `Temp` klasörüne `webgl-derle` adında boş bir dosya koymak da derlemeyi başlatır
(`New-Item Temp/webgl-derle`). Editör kapalıyken komut satırından da derlenebilir:

```powershell
& "C:\Program Files\Unity\Hub\Editor\6000.6.8f1\Editor\Unity.exe" -batchmode -nographics -projectPath . -executeMethod TasFirin.Editor.Insa.WebGL -logFile Logs/derleme.log
```

Derlenen oyunu bilgisayarda denemek için klasörü küçük bir sunucuyla açın:

```powershell
python -m http.server 8765 --directory Derleme/WebGL
```

sonra tarayıcıda `http://localhost:8765/`. Kısa yolu: proje klasöründeki `oyunu-baslat.bat`'a çift tıklamak; sunucuyu
kendisi başlatır ve oyunu tarayıcıda açar. itch.io'ya yüklemek için `Derleme/WebGL` klasörünün
içindekileri zipleyip **HTML** oyunu olarak yükleyin (`index.html` zip'in kökünde olmalı). Ders jam'ine teslimin
bütün adımları ve sayfa metni `belgeler/ITCH.md`'de, sunum videosunun konuşma metni `belgeler/SUNUM.md`'de.

## Web sitesinde yayınlama

`unity` dalına her push'ta GitHub oyunu kendisi derler (`.github/workflows/unity-web.yml`, GameCI'nin
Unity derleyicisiyle). Derlenmiş hâli ayrı bir dala, [`unity-web`](https://github.com/avciaysegul/pizza-oyunu/tree/unity-web)'e
konur (`Derleme/WebGL` içindeki `Build`, `StreamingAssets` ve `index.html`) ve `main`'deki CI/CD iş akışı
başlatılır; o da Godot sürümünü yayınlarken `unity-web`'i sitenin `/unity/` klasörüne ekler:
https://avciaysegul.github.io/pizza-oyunu/unity/

### Otomatik derleme için Unity lisansı

Unity derlemek için lisans ister; GitHub'a bir kez eklenir. Deponun **Settings → Secrets and variables →
Actions → New repository secret** sayfasından üç gizli değer:

| Ad | Değer |
| --- | --- |
| `UNITY_LICENSE` | Unity'nin etkin olduğu bilgisayardaki lisans dosyasının bütün içeriği. Unity Hub'a giriş yapıp ücretsiz (Personal) lisansı etkinleştirince oluşur: Windows'ta `C:\ProgramData\Unity\Unity_lic.ulf`, macOS'ta `/Library/Application Support/Unity/Unity_lic.ulf` |
| `UNITY_EMAIL` | Unity hesabının e-postası |
| `UNITY_PASSWORD` | Unity hesabının şifresi |

Bunlar eklenmeden iş akışı hata vermez; "Unity lisansı eklenmemiş" uyarısını yazıp durur. Ekledikten sonra
Actions sayfasında **Unity web derlemesi**'nin son çalışmasını **Re-run** ile yeniden başlatmak yeter. İlk
derleme yarım saat kadar sürer; sonrakiler önbellek sayesinde daha kısadır.

Bilgisayarda derleyip `unity-web`'e elle koymak da hâlâ olur; o dala her push siteyi yeniden yayınlar.

## Klasörler

- `Assets/Scripts/Cekirdek/`: oyunun kuralları (ızgara, itme, tarif, fırın, kedi, ilerleme, siparişler,
  dükkân, Günün Pizzası). Unity'ye bağlı değildir, ayrı olarak test edilir.
- `Assets/Scripts/Arayuz/`: çizim ve arayüz katmanı (`Tuval`, düğümler, düğmeler, tema, yazı tipleri, atlas)
- `Assets/Scripts/Oyun/`: açılış ve ekran geçişleri (`Kok.cs`), ortak durum (`Genel.cs`), sesler, pano
- `Assets/Scripts/Efektler/`: un bulutu, fırın kıvılcımları ve süzülen yazı. `Resources/Efektler`'deki
  kalıplardan (prefab) `Instantiate` ile yaratılır, işleri bitince kendilerini `Destroy` ile yok eder
- `Assets/Scripts/Ekranlar/`: ekranlar: `AnaMenu`, `BolumSecme` (bölüm kitabı), `OyunEkrani`, `AyarlarEkrani`,
  `SiparisTahtasi` ve arkasındaki `Cadde`, `DukkanEkrani`, `Duzenleyici`
- `Assets/Resources/`: çizimler, sesler, yazı tipleri, efekt kalıpları ve oyun verisi (`Veri/*.json`: bölümler, çeviri, dükkân...)
- `Assets/StreamingAssets/`: tarayıcıda çalan müzik (`muzik.ogg`)
- `Assets/Plugins/WebGL/`: tarayıcıda fare, pano ve müzik için küçük JavaScript eklentileri
- `Assets/Editor/`: WebGL derleme betiği, efekt kalıplarını kuran betik, editör açıkken derleme ve açılış sahnesi
- `Assets/WebGLTemplates/TasFirin/`: oyunun tarayıcıda tam pencere açıldığı sayfa şablonu (telefonda "yan çevir" ekranı da burada)
- `araclar/unity/`: Unity'siz denetim araçları (aşağıda)

## Testler

Oyun kurallarının testleri Unity açmadan çalışır (.NET SDK gerekir):

```powershell
dotnet run --project araclar/unity/CekirdekTest
```

`Assets/Scripts` altındaki C# kodunun Unity olmadan derlenip derlenmediğine bakmak için (editör betikleri ve
yalnızca WebGL'de derlenen kısımlar bu denetime girmez):

```powershell
dotnet build araclar/unity/UnityDerle
```

## Kaynaklar

- **Efekt sesleri:** [Kenney](https://www.kenney.nl) (Impact Sounds, Interface Sounds, Music Jingles), CC0.
  Soyacak, tava, yumurta ve fırın çıtırtısı sesleri gürültü ve sinüslerden sentezlendi.
- **Müzik:** [Cozy Puzzle In-Game 1](https://opengameart.org/content/cozy-puzzle-in-game-1), MintoDog (OpenGameArt), CC0.
- **Kedi sesi:** [Meow](https://opengameart.org/content/meow), IgnasD (OpenGameArt), CC0.
- **Yazı tipleri:** Baloo 2 ve Lilita One, SIL Open Font License (lisans dosyaları `Assets/Resources/Yazitipleri/`'nde).
- **Çizimler:** bu proje için çizildi.
