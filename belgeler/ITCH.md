# itch.io sayfası ve Android

Bu belge oyunu itch.io'ya koymak için gerekenleri bir araya getirir. Sayfayı itch.io hesabının
sahibi açar; buradaki metinler kopyalanıp yapıştırılmak için.

## Yükleme

1. Web sürümünün dosyaları bir zip'e konur, zip'in kökünde `index.html` olmalı. İki yol var:
   - Godot'da **Project → Export → Web → Export Project** ile boş bir klasöre dışa aktarın ve
     klasörün içindekileri zip'leyin.
   - Ya da GitHub'da **Actions → CI/CD**'nin son başarılı çalışmasından `github-pages` yapıtını
     (artifact) indirin. İçindeki `artifact.tar`'ı açın, çıkan dosyaları zip'leyin. Bunlar
     Pages'teki dosyaların aynısıdır.
2. itch.io'da **Create new project**:
   - Kind of project: **HTML**
   - Uploads: zip'i yükleyin, **This file will be played in the browser** işaretli olsun
   - Embed options: **Viewport dimensions 960 × 540**. **Mobile friendly** açık olsun,
     Orientation **Landscape**. **Fullscreen button** açık olsun.
   - **SharedArrayBuffer support**: kapalı kalabilir. Oyun tek iş parçacıklı dışa aktarılıyor
     (`export_presets.cfg`, `variant/thread_support=false`).
3. Cover image: `belgeler/gorseller/kapak_630x500.png`.
4. Screenshots: `belgeler/gorseller/` içindeki `oyun.png`, `siparisler.png`, `kitap.png`,
   `duzenleyici.png`, `menu.png`; ilk sıraya `oynanis.gif`.

Not: itch.io'daki oyun kayıtları kendi alan adında tutulur; GitHub Pages'teki ilerleme oraya geçmez.

## Sayfa metni

**Başlık:** Taş Fırın Pizzacısı

**Kısa açıklama (Short description):**
Bir aşçıyı kare kare yürüt, malzemeleri hamura it, pizzayı fırına götür. 100 bölümlük bir itme bulmacası.

**Açıklama:**

> Küçük bir mahalle pizzacısının mutfağındasın. Aşçı kare kare yürür; malzemeleri iterek hamura
> düşürür, tarif tamamlanınca hamuru taş fırına götürür. Süre yok, istediğin kadar düşün. Ama
> en az hamleyle yapan üç yıldız alır.
>
> - 14 mutfakta 100 bölüm: rende, bıçak, soyacak, tava, ızgara, havan, çöp kutusu, yağlı zemin ve yolunu şaşırmayan bir kedi
> - Her gün herkese aynı **Günün Pizzası**, seri bahşişi, sonucu paylaşma
> - Sipariş tahtası: sabırsız müşteriler, bahşişler, dükkânı süsleme
> - **Mutfağını kur**: kendi bölümünü yap, bağlantıyla arkadaşına gönder
> - İpucu, geri alma, kendi çözümünü izleme, 13 başarım
> - Türkçe ve İngilizce; klavye, fare ve dokunmatik
>
> **Amaç ve puan:** Tarifteki malzemeleri hamura koyup pizzayı fırına götürünce bölüm biter. Tarifte
> olmayan ya da iki kez konan malzeme pizzayı bozar; geri alıp düzeltirsin. En kısa çözüme ne kadar
> yakınsan o kadar yıldız (1-3) alırsın. Yıldızlar dükkândaki ödülleri açar.
>
> **Kontroller:**
> - Ok tuşları / WASD: yürü ve it
> - Z: geri al, R: baştan başla, Esc: duraklat
> - Fare ya da parmak: kaydırdığın yöne yürür; menülerde tıkla ya da dokun
>
> **Grup:** Ayşegül Avcı, Aylin Öztürk
>
> **Kaynaklar / Credits:**
> - Kod, bölümler ve bütün çizimler: grubumuz (çizimler Python ve Pillow ile kodla çizildi)
> - Ses efektleri: Kenney, Impact Sounds, Interface Sounds ve Music Jingles paketleri, www.kenney.nl, CC0
> - Fırın cızırtısı, tava, soyacak ve yumurta sesleri: grubumuz, kodla sentezlendi
> - Müzik: "Cozy Puzzle In-Game 1", MintoDog, https://opengameart.org/content/cozy-puzzle-in-game-1, CC0
> - Kedi sesi: "Meow", IgnasD, https://opengameart.org/content/meow, CC0
> - Yazı tipleri: Baloo 2 (The Baloo 2 Project Authors) ve Lilita One (Juan Montoreano), Google Fonts, SIL Open Font License 1.1
> - Oyun motoru: Godot 4.7, MIT lisansı

**English description:**

> You're in the kitchen of a small neighbourhood pizzeria. The chef moves one tile at a time,
> pushes toppings onto the dough and, once the recipe is complete, takes the dough to the stone
> oven. No timer, so take your time. Fewest moves gets three stars.
>
> - 100 levels across 14 kitchens: grater, knife, peeler, pan, grill, mortar, bin, greasy floor and a cat that walks its path
> - A daily **Pizza of the Day** for everyone, with streak tips and a shareable result
> - An order board with impatient customers, tips and a shop to decorate
> - **Build your kitchen**: make your own level and send it to a friend as a link
> - Hints, undo, watch your own solution, 13 achievements
> - Turkish and English; keyboard, mouse and touch

**Genre:** Puzzle
**Tags:** puzzle, sokoban, cooking, pizza, turn-based, casual, cute, 2d, godot, singleplayer
**Inputs:** Keyboard, Mouse, Touchscreen
**Languages:** Turkish, English
**Accessibility:** Configurable controls yok; "Az hareket" (reduced motion) ve "Sade zemin" (plain
floor) ayarları var. Bunlar sayfada belirtilebilir.

## Android uygulaması

Telefonda bugün en kolay yol web sürümünü **Ana ekrana ekle** ile kurmaktır: simgeden tam ekran ve
yatay açılır. Gerçek bir APK için:

1. **Gerekenler:** JDK 17 (ör. Eclipse Temurin), Android SDK (Android Studio ile ya da yalnızca
   komut satırı araçları: `platform-tools`, `build-tools;34.0.0`, `platforms;android-34`) ve
   Godot 4.7.2'nin dışa aktarma şablonları (Editor → Manage Export Templates).
2. Godot'da **Editor Settings → Export → Android**: Java SDK Path ve Android SDK Path'i gösterin.
   Godot ilk dışa aktarımda bir hata ayıklama anahtarı (debug keystore) kendisi üretir.
3. **Project → Export → Add… → Android**:
   - Package unique name: ör. `io.github.avciaysegul.pizza`
   - Screen orientation: Landscape
   - Architectures: arm64-v8a
   - Name: Taş Fırın Pizzacısı; simge `simge.svg`'den
4. **Export Project** ile `.apk` çıkar. Telefona `adb install pizza.apk` ile ya da dosyayı
   telefona atıp kurulur (bilinmeyen kaynaklara izin verilmeli).
5. Google Play için hata ayıklama anahtarı yetmez. Kalıcı bir yayın anahtarı (release keystore)
   üretilir ve **saklanır**; kaybedilirse uygulama güncellenemez. Bu anahtar depoya konmaz.

CI'a Android eklemek de mümkün: iş akışına JDK ve SDK kurulumu, anahtar için de GitHub sırları
(secrets) gerekir. Şimdilik web ve Windows yeter.
