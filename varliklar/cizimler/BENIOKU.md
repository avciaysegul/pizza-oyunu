# Çizimler

Oyunun bütün çizimleri bu klasörde: her biri **128×128 piksel**, saydam arka planlı PNG.
Oyunda bir kare 32 birim; ekranda pencerenin boyuna göre büyür ya da küçülür, çizimler yumuşatılarak gösterilir.
Oyun (betikler/oyun.gd) çizimi dosya adıyla bulur. Bir dosya silinirse oyun onun yerine renkli
bir şekil çizer, yani çizimler birer birer değiştirilebilir.

Şimdiki çizimler Claude ile (yapay zekâ) bir Python betiğiyle üretildi. Piskel'de kendi
çizimlerinizi yaparsanız aynı adla kaydedip bunların üzerine yazın.

| Dosya | Ne |
| --- | --- |
| `zemin_kirmizi.png`, `zemin_beyaz.png` | Damalı zemin; kareyi tamamen doldurur |
| `duvar.png` | Duvar (tezgâh); kareyi tamamen doldurur |
| `yagli.png` | Yağlı zemin; kareyi tamamen doldurur |
| `firin.png` | Fırın; kareyi tamamen doldurur. Ağzına yalnızca kor çizin: alev oyunda canlı çiziliyor (`betikler/alev.gd`) |
| `rende.png`, `bicak.png`, `cop.png` | İstasyonlar; zeminin üstüne çizilir, kenarları saydam |
| `asci.png`, `kedi.png` | Aşçı ve kedi |
| `musteri_teyze.png`, `musteri_amca.png`, `musteri_ogrenci.png`, `musteri_cocuk.png`, `musteri_memur.png`, `musteri_ressam.png`, `musteri_isci.png`, `musteri_zeynep.png`, `musteri_kerem.png`, `musteri_doktor.png` (on müşteri) | Sipariş tahtasındaki müşteriler, göğüsten yukarı; alt kısımlarını tezgâh örter |
| `musteri_*_sikkin.png`, `musteri_*_kizgin.png`, `musteri_*_uzgun.png` | Aynı müşteriler sıkılmış (yarı kapalı gözler), kızgın (çatık kaş, öfke işareti) ve üzgün (gözyaşı) hâlleriyle |
| `hamur.png` | Hamur (pizza tabanı); bozulunca oyun onu yeşilimsi boyar ve üstüne çarpı çizer |
| `ustu_sos.png`, `ustu_mayonez.png`, `ustu_peynir.png`, `ustu_domates.png`, `ustu_mantar.png`, `ustu_sucuk.png`, `ustu_biber.png`, `ustu_zeytin.png`, `ustu_misir.png`, `ustu_feslegen.png` | Hamura eklenen malzemenin pizzadaki görünüşü; hamurla aynı yere, bu sırayla üst üste çizilir. Her malzeme pizzanın başka yerlerine dağıtılmış, böylece beş malzeme birlikteyken de hepsi görünür. Kenarı açıkta bırakın ki hamur görünsün |
| `ustu_sos_zikzak.png` | Tarifte mayonez de olan bölümlerde `ustu_sos.png` yerine çizilen ketçap: şişeden sıkılmış zikzaklar (mayonezin zikzaklarıyla iç içe) |
| `sos.png`, `mayonez.png`, `peynir.png`, `mantar.png`, `sucuk.png`, `zeytin.png`, `biber.png`, `domates.png`, `misir.png`, `feslegen.png` | İşlenmiş malzemeler (sos bir ketçap şişesi, mayonez bir mayonez şişesi, mısır bir kâsede) |
| `blok_peynir.png`, `butun_mantar.png`, `butun_sucuk.png`, `butun_zeytin.png`, `butun_biber.png`, `butun_domates.png` | İşlenmemiş malzemeler (rendeye ya da bıçağa gidecek) |
| `soyacak.png`, `tava.png` | 19. bölümden sonraki istasyonlar: soyacak soğanı, ananası ve karidesi soyar; tavada yumurta kırılır, tavuk pişer |
| `pesto.png`, `bbq.png`, `parmesan.png`, `gorgonzola.png`, `beyaz_peynir.png`, `salam.png`, `jambon.png`, `tavuk.png`, `ton.png`, `karides.png`, `kavurma.png`, `pastirma.png`, `sogan.png`, `ananas.png`, `roka.png`, `jalapeno.png`, `ispanak.png`, `yumurta.png`, `patlican.png`, `enginar.png` | 19-50. bölümlerin işlenmiş malzemeleri; pesto ve barbekü sosu kırmızı sosun yerine tabana sürülür |
| `blok_parmesan.png`, `blok_beyaz_peynir.png` (rendeye), `butun_salam.png`, `butun_jalapeno.png`, `butun_patlican.png`, `butun_enginar.png` (bıçağa), `butun_sogan.png`, `butun_ananas.png`, `butun_karides.png` (soyacağa), `butun_yumurta.png`, `butun_tavuk.png` (tavaya) | 19-50. bölümlerin işlenmemiş malzemeleri |
| `ustu_pesto.png` ... `ustu_enginar.png` | Yeni malzemelerin pizzadaki görünüşü |
| `izgara.png`, `havan.png` | 51-100. bölümlerin istasyonları: ızgarada köfte ve sosis pişer, havanda sarımsak ezilir |
| `kiyma.png`, `kofte.png`, `sosis.png`, `hindi.png`, `pepperoni.png`, `kasar.png`, `cheddar.png`, `bufala.png`, `ricotta.png`, `kabak.png`, `brokoli.png`, `kurudomates.png`, `kozbiber.png`, `sarimsak.png`, `kirmizisogan.png`, `somon.png`, `kalamar.png`, `midye.png`, `ancuez.png` | 51-100. bölümlerin işlenmiş malzemeleri |
| `blok_kasar.png`, `blok_cheddar.png` (rendeye), `butun_midye.png` (soyacağa), `cig_kiyma.png` (tavaya), `cig_kofte.png`, `cig_sosis.png` (ızgaraya), `butun_sarimsak.png` (havana) | 51-100. bölümlerin işlenmemiş malzemeleri |
| `ustu_kiyma.png` ... `ustu_ancuez.png` | Bu malzemelerin pizzadaki görünüşü |

51-100. bölümlerinkiler `araclar/cizim/yuz_pizza_malzemeleri.py` ile (Pillow gerekir).
Yeni malzemelerin çizimleri `araclar/cizim/yeni_malzemeler.py` ile üretildi
(`python yeni_malzemeler.py <klasör> onizleme.png`; çizim yardımcıları `araclar/cizim/ciz.py`'de).

Malzemeler istasyonun üstündeyken %60 büyüklükte çizilir. Kenarlarına koyu bir çizgi
(`#2b1d16`) çekmek, kırmızı zeminde ve yağlı zeminde de seçilmelerini sağlar.
