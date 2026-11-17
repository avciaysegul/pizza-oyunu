# Pizza Oyunu

Küçük bir aşçıyı mutfakta kare kare yürütüp malzemeleri hamura ittiğimiz, tarifi tamamlayıp pizzayı
fırına götürdüğümüz bir bulmaca oyunu. Oyun Programlama dersi projesi: Ayşegül Avcı ve Aylin Öztürk.

**Motor:** Godot 4.7.2 (GDScript) · **Platform:** Windows, Web

**Tasarım belgeleri:** [belgeler/TASARIM.md](belgeler/TASARIM.md) (oyun tasarım belgesi), oradan
mekaniklere, bölümlere, sanat ve sese, plana ve kararlara bağlantı var.

## Başlarken

1. [Godot 4.7.2](https://godotengine.org/download/archive/4.7.2-stable/)'yi indirin (standart sürüm, .NET değil).
   Herkes aynı sürümü kullanmalı; CI de bu sürümle çalışıyor.
2. Depoyu bilgisayarınıza indirin:
   ```bash
   git clone https://github.com/avciaysegul/pizza-oyunu.git
   ```
3. Godot'yu açın, **İçe Aktar** ile klasördeki `project.godot`'u seçin ve F5 ile çalıştırın.

Şimdilik ok tuşları ya da WASD ile yürüyen bir aşçı (sarı daire) ve duvarlar var.

## Kontroller

| Tuş | İş |
| --- | --- |
| Ok tuşları / WASD | Yürüme ve itme |
| Z | Geri al |
| R | Bölümü baştan başlat |
| Esc | Duraklat |

## Klasörler

- `sahneler/`: Godot sahneleri (`.tscn`)
- `betikler/`: oyun kodu (`.gd`). Oyun kuralları (ızgara, itme, tarif) çizimden ayrı tutulur ki test edilebilsin.
- `testler/`: testler. `test_` ile başlayan dosyadaki `test_` ile başlayan her yöntem bir testtir.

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
