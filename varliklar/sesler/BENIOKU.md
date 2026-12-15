# Sesler

Oyun (betikler/ses.gd) sesleri bu klasörde dosya adıyla arar: önce `<ad>.ogg`, sonra `<ad>.wav`.
Dosyası olmayan ses çalmaz, hata da vermez; sesler birer birer eklenebilir.

| Dosya adı | Ne zaman çalar |
| --- | --- |
| `adim` | Aşçı bir kare yürüyünce (perdesi her seferinde biraz değişir) |
| `itme` | Malzeme ya da hamur itilince; ayarlarda efekt sesi değişince de |
| `carpma` | Duvara ya da itilemeyen bir şeye yürüyünce |
| `miyav` | Aşçı kedinin karesine yürümeye çalışınca; bir kediye dokunulunca (sevilince); menüde fare ya da parmak kediye gelince |
| `hamur` | Malzeme hamura düşünce (her yeni malzemede perdesi biraz yükselir) |
| `bozuldu` | Pizza bozulunca |
| `rende`, `bicak` | Malzeme rendelenince, dilimlenince |
| `soyacak`, `tava` | Malzeme soyulunca; tavada pişince (cızırtı) |
| `yumurta` | Yumurta tavada kırılınca (tavanın cızırtısıyla birlikte) |
| `cop` | Malzeme çöpe atılınca |
| `kayma` | Malzeme yağlı zeminde kayınca |
| `firin` | Pizza fırına girince |
| `bitti` | Bölüm sonu penceresi açılınca (kısa melodi) |
| `geri` | Z ile geri alınca (art arda geri aldıkça perdesi iner) ya da R ile baştan başlayınca |
| `tik` | Herhangi bir menü düğmesine basılınca |
| `muzik` | Oyun açılınca başlar ve döngüyle çalar |
| `firin_citirti` | Mutfakta (oyun ekranında) müziğin altında kısık, döngüyle: fırının uğultusu ve çıtırtıları |

Ses düzeyleri ayarlar ekranından değiştirilir (Müzik ve Efektler ayrı).
Her dosyanın nereden geldiği ve lisansı aşağıya yazılmalı.

## Kaynaklar

Bütün sesler **CC0** lisanslı: okulda ve ticari işte serbestçe kullanılabilir, isim vermek
zorunlu değil. Dosyalar yalnızca yeniden adlandırıldı.

Efektler Kenney'nin paketlerinden (www.kenney.nl):

| Dosya | Paket | Asıl adı |
| --- | --- | --- |
| `adim.ogg` | Impact Sounds | `footstep_concrete_000.ogg` |
| `itme.ogg` | Impact Sounds | `impactSoft_medium_000.ogg` |
| `carpma.ogg` | Impact Sounds | `impactWood_light_000.ogg` |
| `hamur.ogg` | Interface Sounds | `drop_002.ogg` |
| `bozuldu.ogg` | Interface Sounds | `error_005.ogg` |
| `rende.ogg` | Interface Sounds | `scratch_004.ogg` |
| `bicak.ogg` | Impact Sounds | `impactMetal_light_004.ogg` |
| `cop.ogg` | Impact Sounds | `impactTin_medium_000.ogg` |
| `kayma.ogg` | Interface Sounds | `minimize_003.ogg` |
| `firin.ogg` | Impact Sounds | `impactBell_heavy_004.ogg` |
| `bitti.ogg` | Music Jingles (Pizzicato) | `jingles_PIZZI07.ogg` |
| `geri.ogg` | Interface Sounds | `back_002.ogg` |
| `tik.ogg` | Interface Sounds | `click_001.ogg` |

`soyacak.wav`, `tava.wav`, `yumurta.wav` ve `firin_citirti.wav` bu projede `araclar/ses/sesler.py` ile gürültü ve
sinüslerden sentezlendi; kayıt kullanılmadı.

Müzik ve kedi sesi OpenGameArt'tan:

| Dosya | Eser | Yapan | Asıl adı |
| --- | --- | --- | --- |
| `muzik.ogg` | [Cozy Puzzle In-Game 1](https://opengameart.org/content/cozy-puzzle-in-game-1) | MintoDog | `cozy_puzzle_in-game_1_bpm118.ogg` |
| `miyav.ogg` | [Meow](https://opengameart.org/content/meow) | IgnasD | `Meow.ogg` |
