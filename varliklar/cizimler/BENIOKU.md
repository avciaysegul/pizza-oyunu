# Çizimler

Oyunun bütün çizimleri bu klasörde: her biri **32×32 piksel**, saydam arka planlı PNG.
Oyun (betikler/oyun.gd) çizimi dosya adıyla bulur. Bir dosya silinirse oyun onun yerine renkli
bir şekil çizer, yani çizimler birer birer değiştirilebilir.

Şimdiki çizimler Claude ile (yapay zekâ) bir Python betiğiyle üretildi. Piskel'de kendi
çizimlerinizi yaparsanız aynı adla kaydedip bunların üzerine yazın.

| Dosya | Ne |
| --- | --- |
| `zemin_kirmizi.png`, `zemin_beyaz.png` | Damalı zemin; kareyi tamamen doldurur |
| `duvar.png` | Duvar (tezgâh); kareyi tamamen doldurur |
| `yagli.png` | Yağlı zemin; kareyi tamamen doldurur |
| `firin.png` | Fırın; kareyi tamamen doldurur |
| `rende.png`, `bicak.png`, `cop.png` | İstasyonlar; zeminin üstüne çizilir, kenarları saydam |
| `asci.png`, `kedi.png` | Aşçı ve kedi |
| `hamur.png` | Hamur; bozulunca oyun onu yeşilimsi boyar ve üstüne çarpı çizer |
| `sos.png`, `peynir.png`, `mantar.png`, `sucuk.png` | İşlenmiş malzemeler. Hamurun üstünde küçültülerek de çizilir |
| `blok_peynir.png`, `butun_mantar.png`, `butun_sucuk.png` | İşlenmemiş malzemeler (rendeye ya da bıçağa gidecek) |

Malzemeler istasyonun üstündeyken %60 büyüklükte çizilir. Kenarlarına koyu bir çizgi
(`#2b1d16`) çekmek, kırmızı zeminde ve yağlı zeminde de seçilmelerini sağlar.
