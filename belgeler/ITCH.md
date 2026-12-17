# itch.io sayfası ve jam teslimi (Unity sürümü)

Ders için oyunun **Unity sürümü** teslim edilir. Teslim, **KLU Yazılım Müh. Oyun Programlama 26-27**
jam'ine yapılır: https://itch.io/jam/klu-yazlm-mh-oyun-programlama-26-27

**Son teslim: 20 Aralık 2026, 23:59 (Türkiye saati).** Jam sayfası WebGL yüklemesinde sorun çıkabileceği
için son dakikaya bırakılmamasını söylüyor.

Sayfayı itch.io hesabının sahibi açar. Buradaki metinler kopyalanıp yapıştırılmak içindir. Sayfaya öğrenci
numarası, telefon ya da adres yazılmaz; ad soyad yeter.

## 1. Zip'i hazırlama

1. Unity'de **Taş Fırın → WebGL derle** (ya da README'deki komut satırı derlemesi). Çıktı `Derleme/WebGL`'dedir:
   `index.html`, `Build/` ve `StreamingAssets/`.
2. Klasörün **kendisini değil, içindekileri** zipleyin. `index.html` zip'in kökünde olmalı. Yalnızca
   `.zip` olur; `.rar` ya da `.7z` olmaz.

   ```powershell
   python -c "import shutil; shutil.make_archive('Derleme/tas-firin-pizzacisi-webgl', 'zip', 'Derleme/WebGL')"
   ```

   Windows PowerShell 5.1'in `Compress-Archive` komutu kullanılmasın. Zip'in içindeki yolları ters bölü
   (`Build\WebGL.wasm`) ile yazar ve itch.io bu dosyaları bulamaz.

Derleme ayarları itch.io'ya uygundur. Sıkıştırma kapalıdır (`Assets/Editor/Insa.cs`:
`compressionFormat = Disabled`), bu yüzden jam sayfasında anlatılan "siyah ekran / yükleme takılıyor"
sorunu çıkmaz. Derleme 6 dosya ve yaklaşık 39 MB'tır. itch.io'nun sınırları 1000 dosya, toplam 500 MB ve
dosya başına 200 MB'tır.

## 2. itch.io'da proje açma

**Create new project**:

| Alan | Değer |
| --- | --- |
| Title | Taş Fırın Pizzacısı |
| Kind of project | **HTML** |
| Uploads | Zip'i yükleyin, **This file will be played in the browser** işaretli olsun |
| Viewport dimensions | **960 × 540** (oyun 16:9; 960 × 600 yazılırsa altta ve üstte boş şerit kalır) |
| Fullscreen button | Açık |
| Mobile friendly | Açık, Orientation **Landscape** |
| SharedArrayBuffer support | Kapalı kalabilir |
| Genre | Puzzle |
| Tags | puzzle, sokoban, cooking, pizza, turn-based, 2d, unity, singleplayer |
| Made with | Unity |
| Inputs | Keyboard, Mouse, Touchscreen |
| Languages | Turkish, English |
| Cover image | `belgeler/gorseller/kapak_630x500.png` |
| Screenshots | İlk sıraya `oynanis.gif`, sonra `oyun.png`, `siparisler.png`, `kitap.png`, `duzenleyici.png`, `menu.png` |
| Visibility | **Public** (Draft hâlindeki proje jam'e gönderilemez) |

Kaydettikten sonra sayfayı **gizli (incognito) pencerede** açıp oyunun gerçekten başladığını deneyin.

## 3. Jam'e gönderme

1. Jam sayfasında **Join jam** (bir kez).
2. Proje sayfası Public olduktan sonra jam sayfasında **Submit your project** ile projeyi seçin.
3. Her grup bir kez gönderir. Son teslime kadar oyun güncellenebilir: yeni zip'i aynı projeye yüklemek yeter,
   yeniden göndermek gerekmez.

Ders teslimi için ayrıca **sunum videosu** gerekir; konuşma metni `belgeler/SUNUM.md`'de.

## 4. Sayfa metni

Açıklamaya (Description) aşağıdakinin hepsi yapıştırılır. Jam'in istediği üç şey burada: grup üyelerinin
adları, kısa açıklama ve kontroller. Zorunlu **Kaynaklar / Credits** bölümü de sonda.

**Kısa açıklama (Short description):**
Bir aşçıyı kare kare yürüt, malzemeleri hamura it, pizzayı taş fırına götür. 100 bölümlük bir itme bulmacası.

**Açıklama:**

> # Taş Fırın Pizzacısı
>
> Küçük bir mahalle pizzacısının mutfağındasın. Aşçı kare kare yürür. Malzemeleri iterek hamura
> düşürürsün; tarif tamamlanınca hamuru taş fırına itersin ve pizza pişer. Süre yok, istediğin kadar
> düşün. Ama dikkat: malzemeyi yalnızca itebilirsin, çekemezsin. Tarifte olmayan bir malzeme hamura
> düşerse pizza bozulur. En az hamleyle pişiren üç yıldız alır.
>
> **Oyunda neler var**
>
> - 14 mutfakta 100 bölüm. Her mutfak yeni bir şey getirir: rende, bıçak, soyacak, tava, ızgara, havan,
>   çöp kutusu, kaygan yağlı zemin ve yolunda gidip gelen bir kedi.
> - Hamle sayısına göre 1-3 yıldız, geri alma, ipucu ve kendi çözümünü baştan izleme.
> - **Günün Pizzası:** her gün herkese aynı bölüm, seri bahşişi.
> - **Sipariş tahtası:** kapıya gelen sabırsız müşteriler bir hamle sınırıyla pizza ister. Zamanında
>   teslim edersen bahşiş bırakırlar.
> - **Dükkân:** bahşişle yükseltme ve süs al, dükkânının önünü süsle.
> - **Mutfağını kur:** kendi bölümünü çiz, pişirip dene.
> - 13 başarım; Türkçe ve İngilizce; "Az hareket" ve "Sade zemin" ayarları.
>
> **Kontroller**
>
> | Tuş | İş |
> | --- | --- |
> | Ok tuşları / WASD | Yürü ve it |
> | Z | Geri al |
> | R | Bölümü baştan başlat |
> | H | İpucu |
> | Esc | Duraklat / geri dön |
> | Enter, fare | Menülerde seçim |
>
> Fareyle ya da parmakla: parmağını gitmek istediğin yöne kaydır ya da aşçının o tarafına dokun.
> Köşedeki düğmeler geri alır, baştan başlatır ve duraklatır.
>
> **Ekip**
>
> Ayşegül Avcı ve Aylin Öztürk. Kırklareli Üniversitesi Yazılım Mühendisliği, Oyun Programlama dersi
> projesi; Unity 6 ve C# ile yapıldı.
>
> **Kaynaklar / Credits**
>
> | Kaynak | Yazar | Bağlantı | Lisans |
> | --- | --- | --- | --- |
> | Impact Sounds (efekt sesleri) | Kenney | https://kenney.nl/assets/impact-sounds | CC0 |
> | Interface Sounds (efekt sesleri) | Kenney | https://kenney.nl/assets/interface-sounds | CC0 |
> | Music Jingles (efekt sesleri) | Kenney | https://kenney.nl/assets/music-jingles | CC0 |
> | Cozy Puzzle In-Game 1 (müzik) | MintoDog | https://opengameart.org/content/cozy-puzzle-in-game-1 | CC0 |
> | Meow (kedi sesi) | IgnasD | https://opengameart.org/content/meow | CC0 |
> | Baloo 2 (yazı tipi) | The Baloo 2 Project Authors (Ek Type) | https://github.com/EkType/Baloo2 | SIL Open Font License 1.1 |
> | Lilita One (yazı tipi) | Juan Montoreano | https://fonts.google.com/specimen/Lilita+One | SIL Open Font License 1.1 |
>
> Bütün çizimler, oyun tasarımı, bölümler ve kod bu proje için tarafımızdan yapıldı. Soyacak, tava,
> yumurta ve fırın çıtırtısı sesleri de tarafımızdan sentezlendi.

**English description** (isteğe bağlı, Türkçe metnin altına):

> You're in the kitchen of a small neighbourhood pizzeria. The chef moves one tile at a time. Push the
> toppings onto the dough; once the recipe is complete, push the dough into the stone oven. There's no
> timer, but you can only push, never pull, and a topping that isn't in the recipe ruins the pizza.
> Fewest moves gets three stars.
>
> - 100 levels across 14 kitchens: grater, knife, peeler, pan, grill, mortar, bin, greasy floor and a
>   cat that walks its path
> - Stars, undo, hints and a replay of your own solution
> - A daily Pizza of the Day, an order board with impatient customers and tips, a shop to decorate
> - Build your own kitchen; 13 achievements; Turkish and English
>
> Controls: arrow keys / WASD to move and push, Z undo, R restart, H hint, Esc pause.
> Mouse and touch: swipe the way you want to go, or tap on that side of the chef.
>
> Made by Ayşegül Avcı and Aylin Öztürk with Unity 6 and C# for the Game Programming course.
