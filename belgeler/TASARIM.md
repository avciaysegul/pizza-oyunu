# Taş Fırın Pizzacısı

Game Design Document

Oyun Programlama – Kısa Sınav 1

Ayşegül Avcı
Aylin Öztürk

## Oyunun Özeti

Küçük bir aşçıyı mutfakta kare kare yürütüp malzemeleri hamurun üstüne ittiğimiz, tarifi tamamlayıp pizzayı fırına götürmeye çalıştığımız bir bulmaca oyunu.

## İlham Aldığımız Oyunlar

- **Sokoban:** kutuları sadece itebilme, çekememe. Yanlış itilen kutu köşede sıkışıyor, o yüzden düşünerek oynamak gerekiyor.
- **Baba Is You:** küçük, tek ekranlık bölümler ve her hamleyi geri alabilme.
- **Overcooked:** mutfak teması ve malzemeyi değiştiren istasyonlar (doğrama, rendeleme).

Bizim oyunda farklı olan şu: itilen şeyler soyut kutular değil, malzemeler. Bir peyniri rendeden geçirince rendelenmiş peynire dönüşüyor. Yani bölümü çözmek aslında bir pizzayı adım adım yapmak oluyor.

## Oyuncu Deneyimi ve Amaç

Her bölüm tek ekranlık bir mutfak. Köşede bir tarif kartı var (mesela "rendelenmiş peynir + dilimlenmiş mantar"). Oyuncunun amacı malzemeleri hazırlayıp hamura itmek, sonra hamuru fırına götürmek. Süre yok, oyuncu istediği kadar düşünebiliyor. Çözümü bulunca o "aha!" hissini yaşatmak istiyoruz.

Toplam 15 bölüm olacak, 3 mutfağa ayrılmış. Her mutfak yeni bir mekanik getiriyor.

## Platform, Tür ve Hedef Kitle

- **Platform:** Windows PC. Godot web çıktısı da verdiği için itch.io'ya da koyabiliriz.
- **Motor:** Godot 4 (GDScript). 2D için kolay ve ücretsiz olduğu için seçtik.
- **Tür:** Tek oyunculu, bulmaca, sıra tabanlı.
- **Hedef kitle:** Kısa ama düşündüren bulmacaları seven, 10 yaş üstü herkes. Son bölümler bulmaca oyunlarına alışık olanlar için daha zor olacak.

Oyun hyper casual değil çünkü her bölümde plan yapmak ve birkaç mekaniği birlikte düşünmek gerekiyor.

## Oynanış

Oyuncu menüden oyuna giriyor ve bölüm seçiyor. Bölümde tarif kartına bakıyor, malzemeleri gerekiyorsa rendeden ya da bıçaktan geçiriyor, hamura itiyor ve hamuru fırına sokuyor. Pizza pişince bölüm bitiyor ve hamle sayısına göre 1-3 yıldız veriliyor. Malzeme sıkışırsa ya da yanlış malzeme hamura girerse oyuncu hamlesini geri alıyor veya bölümü baştan başlatıyor.

| Mutfak | Bölüm | Yeni mekanikler |
| --- | --- | --- |
| 1. Mahalle Pizzacısı | 1–5 | Yürüme, itme, hamur, fırın |
| 2. Usta Mutfağı | 6–10 | Rende, bıçak, çöp kutusu |
| 3. Kalabalık Akşam | 11–15 | Yağlı zemin, kedi |
| 4. Gece Vardiyası | 16–18 | Mayonez: ketçapla aynı pizzada ikinci bir sos |
| 5. Kasap Tezgâhı | 19–26 | Soyacak (soğan, ananas, karides) ve tava (tavuk, yumurta); barbekü sosu |
| 6. Deniz Kenarı | 27–34 | Ton balığı ve karides, yağlı zeminde |
| 7. Bahçe Mutfağı | 35–42 | Pesto tabanı, ıspanak, roka, enginar, patlıcan; tavada yumurta |
| 8. Peynir Mahzeni | 43–50 | Parmesan ve beyaz peynir rendede; dört peynirli pizzalar |
| 9. Izgara Ocağı | 51–59 | Izgara (köfte, sosis); tavada kıyma; pepperoni ve hindi füme |
| 10. Peynirci Dükkânı | 60–67 | Blok kaşar ve blok cheddar rendede; bufala ve ricotta |
| 11. Bostan Mutfağı | 68–75 | Kabak, brokoli, kurutulmuş domates, közlenmiş biber, kırmızı soğan; yağlı zemin |
| 12. Havan Başı | 76–83 | Havan: sarımsak başı ezilir |
| 13. Balıkçı Barınağı | 84–91 | Somon, kalamar, ançüez; kabuklu midye soyacakta |
| 14. Büyük Usta Mutfağı | 92–100 | Bütün araçlar ve malzemeler; zorluk 100. bölüme kadar artar |

5-8. mutfakların pizzaları gerçek pizzacı menülerindeki pizzalardır ve tarifleri o pizzaların gerçek
malzemeleridir (Pepperoni, Hawaii, Tonno, Fiorentina, Quattro Formaggi...). Pesto ve barbekü sosu kırmızı
sosun yerine tabana sürülür. Bu mutfakların her birinde sekiz bölüm var; menü kitabında karşılıklı iki
sayfayı birlikte kaplarlar.

18. bölümde ilk dört mutfağın bütün mekanikleri bir arada kullanılıyor. 100. bölüm (Yüzüncü Pizza) çözülünce oyun bitiyor. 51-100. bölümlerde en kısa çözüm bölümden bölüme yavaş yavaş uzar.

Her bölümün menü kartında görünen, gerçek pizzacı menülerinden alınmış bir pizza adı var (ör.
"Margarita", "Diavola"); ad bölümün tarifine uyar. Adlar `betikler/bolumler.gd`'de.

### Bölümlerin Fikirleri

Her bölüm tek bir fikri öğretiyor ya da sınıyor. Haritalar bu fikirlere göre çizilecek.

| Bölüm | Öğrettiği fikir |
| --- | --- |
| 1 | Tanıtım: dört malzemeyi sırayla hamura itmek, sonra hamuru fırına götürmek |
| 2 | Bir şeyi başka yöne itmek için etrafından dolaşıp öbür tarafına geçmek |
| 3 | Duvarın iki yanındaki malzemeleri toplarken hamurun fırın yolunu kapatmamak |
| 4 | Dar koridor: hamuru erken itersen arkasına geçemezsin; önce malzemeler, sonra hamur |
| 5 | Beş malzemeli ilk pizza: farklı yönlerden gelen malzemeleri birlikte planlamak |
| 6 | Rende tanıtımı: işlenen malzeme istasyonda kalır, bir kez daha itmek gerekir |
| 7 | Malzemeleri bıçağa sokabilmek için doğru taraftan yaklaşmak |
| 8 | Tek yolu kapatan, tarifte olmayan malzemeyi çöpe atmak |
| 9 | İki bütün malzemeden hangisini atacağını seçmek |
| 10 | Rende, bıçak ve çöp kutusu birlikte (2. mutfağın son bölümü) |
| 11-15 | Yağlı zemin ve kedi; 15. bölümde bütün mekanikler bir arada |
| 16-18 | Ketçap ve mayonez aynı pizzada; 18. bölümde beş malzeme, kedi ve yağlı zemin |
| 19-26 | 19: soyacak tanıtımı (Cipolla), 20: tava tanıtımı (Pollo); sonra barbekü sosu ve beş malzemeli et pizzaları |
| 27-34 | 27: yağlı zeminde karides (kısa tanıtım); deniz ürünleri kayar, karides önce soyacağa |
| 35-42 | 35: pesto tabanı (kısa tanıtım); sebzeli pizzalar, bıçağa iki farklı sebze götürmek |
| 43-50 | 43: parmesan rendesi (kısa tanıtım); tek rendede iki peynir; 50. bölümde blok peynir ve blok parmesan aynı rendeden, yağlı zeminde |

### Haritalar

Her karakter bir kare: `#` duvar, `.` boş zemin, `@` aşçı, `D` hamur, `F` fırın, `s` sos (ketçap),
`y` mayonez, `p` rendelenmiş peynir, `m` dilimlenmiş mantar, `u` dilimlenmiş sucuk, `z` dilimlenmiş
zeytin, `b` doğranmış biber, `t` dilimlenmiş domates, `i` mısır, `l` fesleğen; rendeden ya da bıçaktan
geçmesi gerekenler büyük harfle: `P` blok peynir, `M` bütün mantar, `U` bütün sucuk, `Z` bütün zeytin,
`G` bütün biber, `T` bütün domates; istasyonlar:
`R` rende, `B` bıçak, `S` soyacak, `V` tava, `C` çöp kutusu; `~` yağlı zemin; `K` kedi, `:` kedinin yolu. Her haritanın çözülebildiği ve
en kısa çözümü bir çözücüyle denendi. Her pizzada en az dört malzeme var (sos dahil).

19-50. bölümlerin harfleri: `v` pesto, `x` barbekü sosu, `w` parmesan, `g` gorgonzola, `3` beyaz peynir,
`e` salam, `j` jambon, `a` tavuk, `o` ton balığı, `k` karides, `c` kavurma, `f` pastırma, `n` soğan,
`h` ananas, `r` roka, `q` jalapeño, `d` ıspanak, `4` yumurta, `1` patlıcan, `2` enginar; işlenmemişler:
`W` blok parmesan, `Y` blok beyaz peynir (rendeye), `E` bütün salam, `Q` bütün jalapeño, `L` bütün patlıcan,
`O` bütün enginar (bıçağa), `N` bütün soğan, `H` bütün ananas, `J` kabuklu karides (soyacağa),
`X` çiğ yumurta, `A` çiğ tavuk (tavaya).

51-100. bölümlerin harfleri: `5` kıyma, `6` köfte, `7` sosis, `8` hindi füme, `9` pepperoni, `!` kaşar,
`$` cheddar, `%` bufala mozzarella, `&` ricotta, `*` kabak, `+` brokoli, `-` kurutulmuş domates,
`/` közlenmiş biber, `;` sarımsak, `<` kırmızı soğan, `>` somon, `?` kalamar, `^` midye, `_` ançüez;
işlenmemişler: `{` blok kaşar, `}` blok cheddar (rendeye), `|` kabuklu midye (soyacağa), `(` çiğ kıyma
(tavaya), `)` çiğ köfte, `` ` `` çiğ sosis (ızgaraya), `=` sarımsak başı (havana); istasyonlar: `I` ızgara,
`0` havan. Bu haritalar `araclar/cozucu`'nun kurallarıyla rastgele kurulup
çözülen yüzlerce harita arasından, en kısa çözümü mutfağın zorluğuna uyanlar seçilerek yapıldı
(`go run . -uret`, bkz. `araclar/cozucu/BENIOKU.md`). Her mutfağın ilk bölümü yeni şeyi tek başına
gösteren kısa bir tanıtım; kalanlar en kısa çözümün uzunluğuna ve çözücünün taradığı durum sayısına göre
kolaydan zora sıralı.

#### 1. Mutfak: Mahalle Pizzacısı

**Bölüm 1 (Vejetaryen)** · Tarif: sos, peynir, zeytin, mısır · En kısa çözüm: 29 hamle

```
########
#@.....#
#.s..i.#
#..D...#
#.z..p.#
###F####
```

<details><summary>Çözüm</summary>

`↓→↑→↓↓←←↓→↑→→→→↓←←↑→→↑←←↑←↓↓↓`
</details>

**Bölüm 2 (Margarita)** · Tarif: sos, peynir, domates, fesleğen · En kısa çözüm: 32 hamle

```
#######
#@....#
#.p.s.#
#.....#
#.t.l.#
#..D..#
###F###
```

<details><summary>Çözüm</summary>

`↓→↑→↓↓↓↑←↓←↓→↑↑→→↓→↓←↑↑→↑←↑←↓↓↓↓`
</details>

**Bölüm 3 (Funghi)** · Tarif: sos, peynir, mantar, zeytin · En kısa çözüm: 34 hamle

```
#########
#@..#...#
#.s.#.p.#
#...D...#
#.m...z.#
###.#####
###F#####
```

<details><summary>Çözüm</summary>

`→↓←↓→→→↓→↑→→↑←↑←↓↓→→↓←←←↑←←←↓→↑→↓↓`
</details>

**Bölüm 4 (Ortolana)** · Tarif: sos, mantar, biber, mısır · En kısa çözüm: 37 hamle

```
##########
#@...#####
#.s..#####
#..b.D...F
#..#m.####
#....i####
#.....####
##########
```

<details><summary>Çözüm</summary>

`↓→↓→→↑↑←↓←↓→→←←↓↓↓→→→↑↑↓←↑↓←←↑↑→→→→→→`
</details>

**Bölüm 5 (Karışık)** · Tarif: sos, peynir, sucuk, biber, zeytin · En kısa çözüm: 49 hamle

```
#########
#@..#...#
#.s.#.u.#
#...D...#
##.##.###
#..p..b.#
#.z.....#
#####F###
```

<details><summary>Çözüm</summary>

`→↓←↓→→→←←↓↓→→↓→↑↑↓↓→→↑←↓←↑↑↑→→↑←↑←↓↓↓↓←←←←↓→→→↑→↓`
</details>

#### 2. Mutfak: Usta Mutfağı

**Bölüm 6 (Akdeniz)** · Tarif: sos, peynir, domates, zeytin · En kısa çözüm: 39 hamle

```
########
#......#
#@P.RD.#
#......#
#.s..t.#
#...z..#
####F###
```

<details><summary>Çözüm</summary>

`→→→↑→→↓→↓↓↓←↑→↑↑←↓↓←←↓→←←←↑→→→↑→↓→↓←↑←↓`
</details>

**Bölüm 7 (Vegana)** · Tarif: sos, mantar, biber, mısır · En kısa çözüm: 46 hamle

```
#########
#@..#...#
#...BD..#
#.G.#.i.#
#.M.#.s.#
#.......#
#####F###
```

<details><summary>Çözüm</summary>

`↓↓↓→↑←↑→→→↓←↓↓→↑↑←↑→→↓↓↓→→→→↑←↑↓↓←↑↑→→↑←↑←↓↓↓↓`
</details>

**Bölüm 8 (Siciliana)** · Tarif: sos, peynir, zeytin, fesleğen · En kısa çözüm: 42 hamle · Yolu kapatan sucuk çöpe atılmadan çözülemez.

```
#########
#@.u.C###
####.####
#.......#
#.szPlR.#
#...D...#
####F####
```

<details><summary>Çözüm</summary>

`→→→↓↓→↓↑→→↓↓←←←→↑↑←←↓↑←↓←↓→→↑→→↑→↓→↓↓←←↑←↓`
</details>

**Bölüm 9 (Diavola)** · Tarif: sos, sucuk, biber, domates · En kısa çözüm: 49 hamle · Bütün mantar çöpe atılmadan 52 hamlede çözülürdü.

```
#########
#@......#
#..MB.G.#
#..C#s..#
#.U.#Dt.#
#....F###
#########
```

<details><summary>Çözüm</summary>

`→→→→↓↓↑↑←←↓←↓←↓↓→↑↑←↑→→→↑→→↓↓→→↓←↑→↑←←↑←←↓→↑→→↓↓↓`
</details>

**Bölüm 10 (Capricciosa)** · Tarif: sos, peynir, mantar, biber · En kısa çözüm: 66 hamle

```
#########
#@..#...#
#..uBbP.#
#..C#.R.#
#.M.#D..#
#.....s.#
#####F###
```

<details><summary>Çözüm</summary>

`→→↓←↓←↓↓→→→→↑→→↑↑↑←↓↑←↓→→↓↓←←↓←←←↑↑←↑→→→←↓↓↓→→→↑→→↑←↑↑←←↓↓↓→→↓←↑←↓`
</details>

#### 3. Mutfak: Kalabalık Akşam

**Bölüm 11 (New York)** · Tarif: sos, peynir, zeytin, domates · En kısa çözüm: 45 hamle

```
##########
#@.......#
#.s~~~~~D#
#........#
#..p..z..#
#.t......#
########F#
```

<details><summary>Çözüm</summary>

`↓→↓↓←↓→→→→↑→→↓→↑↑←↑↑→↓↓↓←←←↓→→←←←←←↑→→→→→↑→↓↓`
</details>

**Bölüm 12 (Chicago)** · Tarif: sos, peynir, mısır, fesleğen · En kısa çözüm: 46 hamle · Yağlı zemin olmasaydı 34 hamlede çözülürdü: kayan sosu durduracak yeri bulmak gerekiyor.

```
#########
#@....#.#
#.s~~~~~#
####lD.##
#..p..i.#
#.......#
#####F###
```

<details><summary>Çözüm</summary>

`→→↓→↓↓→↑←↑↑←←←↓→↑→→→↓↓↓↑→↓→↓←↑←←←↓→←←←↑→→→↑→↓↓`
</details>

**Bölüm 13 (Detroit)** · Tarif: sos, peynir, zeytin, biber · En kısa çözüm: 36 hamle · Kedi olmasaydı 32 hamlede çözülürdü.

```
###########
#@..#:#####
#.s.#:#####
#..D.::::KF
#.p.#######
#.z.#######
#..b#######
#...#######
###########
```

<details><summary>Çözüm</summary>

`↓↑↓↑↓→↑→↓↓↓↑←←↓↓→↑↓↓↓→↑↑↑←←↑→→→→→→→→`
</details>

**Bölüm 14 (Bufala)** · Tarif: sos, peynir, domates, zeytin · En kısa çözüm: 36 hamle · Kedi olmasaydı 42 hamlede çözülürdü: kayan sos kedide durur.

```
##########
#@.....K##
#.s~~~~:~#
#.t.p.D:##
#.z...####
#####.####
#####F####
```

<details><summary>Çözüm</summary>

`↓↑↓→→↓→→↑↑→↓→↓←←←↑←←←↓→↑→↓←←↓→→→↑→↓↓`
</details>

**Bölüm 15 (Calzone)** · Tarif: sos, peynir, zeytin, biber · En kısa çözüm: 44 hamle · Kedi olmasaydı 50 hamlede çözülürdü: kayan sos kedide durur.

```
##########
#@.....K##
#.s~~~~:~#
#..b..D:##
#.PzR#.###
#...UC.###
######F###
```

<details><summary>Çözüm</summary>

`↓→↓→→→←←←←↓↓→→↑↓←←↑→↑→→→←←←↓→↓→↑←↑↑→→↑↑→↓↓↓↓`
</details>

#### 4. Mutfak: Gece Vardiyası

Ketçap (`s`) ve mayonez (`y`) aynı tarifte. İki sos birlikteyken pizzanın üstünde şişeden sıkılmış
kırmızı ve beyaz zikzaklar görünür; tek sos olan bölümlerde ketçap kaşıkla sürülmüş gibi durur.

**Bölüm 16 (Amerikan)** · Tarif: sos, mayonez, peynir, mısır · En kısa çözüm: 27 hamle

```
#########
#@......#
#..sy...#
#.......#
#.p.D.i.#
#.......#
####F####
```

<details><summary>Çözüm</summary>

`→→↓↑→↓↓→→→↓←←←↑↑←↓←←↓→→↑→↓↓`
</details>

**Bölüm 17 (Ranch)** · Tarif: sos, mayonez, fesleğen, domates · En kısa çözüm: 40 hamle · Yağlı zemin olmasaydı 48 hamlede çözülürdü: ketçap hamura kadar kayar.

```
##########
#@.......#
#.s~~~~~D#
#.y......#
#..l..t..#
########F#
```

<details><summary>Çözüm</summary>

`↓→←↓↓→↑←↑→↑→→→→→→↓↓←←←↓→→↑←←←←←↓→→→→→↑→↓`
</details>

**Bölüm 18 (Gurme)** · Tarif: sos, mayonez, peynir, zeytin, biber · En kısa çözüm: 45 hamle · Kedisiz 53, yağlı zemin olmadan 51 hamlede çözülürdü.

```
##########
#@.....K##
#.s~~~~:~#
#.y...D:##
#.P.R.####
#.z.b.####
#####F####
```

<details><summary>Çözüm</summary>

`↓→←↓→→→→↑↑→↓→↓←↑←↓↓↑←←←←↓→→↓→←↑←←↓→→→←↑→↑→→↓↓`
</details>

#### 5. Mutfak: Kasap Tezgâhı

**Bölüm 19 (Cipolla)** · Tarif: sos, peynir, soğan · En kısa çözüm: 26 hamle

```
#####F##
#..s..@#
#..pD..#
##.SN.##
##...###
########
```

<details><summary>Çözüm</summary>

`↓←↓←↓←←↑↑→←↓→↓→→↑↑←←↑→→↓→↑`
</details>

**Bölüm 20 (Pollo)** · Tarif: sos, peynir, tavuk · En kısa çözüm: 32 hamle

```
########
#.....F#
#.DAsV##
#..p@.##
#...####
########
```

<details><summary>Çözüm</summary>

`←↓←↑↑←↑→→←↓↓→→↑↓←←↑→↑→←↓→↓→↑←↑↑→`
</details>

**Bölüm 21 (Prosciutto Cotto)** · Tarif: sos, peynir, jambon, mantar · En kısa çözüm: 35 hamle

```
########
#F.p.j.#
#......#
#.MBsD.#
#@....##
########
```

<details><summary>Çözüm</summary>

`↑→↓→→→↑→↑←↓↓←↑↑←←↑→↓←↓→↓→→↑↑→→↑←←←←`
</details>

**Bölüm 22 (Pepperoni)** · Tarif: sos, peynir, salam · En kısa çözüm: 32 hamle

```
########
###....#
#.Dpe..#
#...s..#
#..@...#
#####F##
```

<details><summary>Çözüm</summary>

`→→↑←←→→↑↑←↓←↓↓←↑←↑→→↓↓→↑←↑→↑→↓↓↓`
</details>

**Bölüm 23 (Barbekü Tavuk)** · Tarif: barbekü sosu, peynir, tavuk, soğan · En kısa çözüm: 44 hamle

```
###F######
#........#
#....pD.##
#.nxA.V.##
###..@####
##########
```

<details><summary>Çözüm</summary>

`←←↑→→←↑→↑→→↓↓←↑←↑←←←←↓←↓→↑→→↓↓→↑↑→↑←←↓↓↓←↑↑↑`
</details>

**Bölüm 24 (Mexicana)** · Tarif: sos, peynir, tavuk, jalapeño, mısır · En kısa çözüm: 48 hamle

```
##########
####...###
##@AVi.###
#..Ds....#
#.q....p.#
#.#F#.####
##########
```

<details><summary>Çözüm</summary>

`→↓←←↓→→→→↑→→→↓←←↑↑↑←↓↓←←↑→←↓←↓→→→↑→→↑↑←↓↓→↓←←↑←↓`
</details>

**Bölüm 25 (Hawaii)** · Tarif: sos, peynir, jambon, ananas · En kısa çözüm: 45 hamle

```
########
#...####
#.DS##F#
#.H....#
#@.psj.#
#......#
########
```

<details><summary>Çözüm</summary>

`↑→←↑↑→↓←↓↓↓→→→↑←↑↓→→↑←←↓↓←↑←↑→↑↑→↓←↓↓→→→↓↓→↑↑`
</details>

**Bölüm 26 (Etli Şölen)** · Tarif: sos, peynir, salam, jambon, sucuk · En kısa çözüm: 45 hamle

```
#####F##
#@.u..##
#.jB..##
#.D.p.##
##.E.s.#
##.....#
########
```

<details><summary>Çözüm</summary>

`→↓←↓→↓↓→→→↑↑←↓←↓←↑↑→↓→↑←←←↑→→↓→→↑↓←←↑↑→→↓↓→↑↑`
</details>

#### 6. Mutfak: Deniz Kenarı

**Bölüm 27 (Gamberetti)** · Tarif: sos, peynir, karides, fesleğen · En kısa çözüm: 34 hamle

```
########
##.~.###
##~..p.#
#..SD..#
##FJls.#
#@~..###
########
```

<details><summary>Çözüm</summary>

`→→↑↓→↑↑→→↑←←↑←←↓→↑→↓↓→→↓←←↑↑←↓→↓↓←`
</details>

**Bölüm 28 (Frutti di Mare)** · Tarif: sos, karides, ton balığı, domates · En kısa çözüm: 40 hamle

```
########
###~..##
#.sDS@.#
#.t~.o.#
#.~..J##
##F~..##
########
```

<details><summary>Çözüm</summary>

`→↓←←↓↓→↑←←←←↑↑→↓←↓→→↑→↓→↑→↑←←↑←←↓↓↓→→↓←←`
</details>

**Bölüm 29 (Pugliese)** · Tarif: sos, peynir, soğan, zeytin · En kısa çözüm: 44 hamle

```
#########
##....~##
#..SDp@~#
#..Ns.z.#
#.~.##F##
#########
```

<details><summary>Çözüm</summary>

`←↑←←←↓↓↓→↑←↑→↑→→→↓↓←→↑↑←↓→→→↓←←↑↑←←←↓↓→→→↑→↓`
</details>

**Bölüm 30 (Tropikal Karides)** · Tarif: sos, peynir, karides, ananas, jalapeño · En kısa çözüm: 50 hamle

```
#########
##...@###
##p~.J..#
#.DS..sq#
#.~.h..~#
#######F#
#########
```

<details><summary>Çözüm</summary>

`←←←↓↓↑→→↓→↓←←→↑↑←←↓←↓→→→→↑←↑↑→↓→↓←←↑←↓←↓↓→→→→↑↑→↓↓`
</details>

**Bölüm 31 (Tonno Mais)** · Tarif: sos, peynir, ton balığı, mısır · En kısa çözüm: 49 hamle

```
#########
##~#~...#
#.Dis.@~#
#.~p~.###
#...o.###
#F#######
#########
```

<details><summary>Çözüm</summary>

`↑←←↓←→→↓↓←←↑↓→→↑↑←←↓←←↑→→↓↓→↑→↑↑←↓→↓←←←↑←↓→→↓←↑←↓`
</details>

**Bölüm 32 (Marinara Gamberi)** · Tarif: sos, karides, domates, fesleğen · En kısa çözüm: 49 hamle

```
####F###
#~~l.###
#.s.DJ.#
#..t@S.#
###....#
###.~###
########
```

<details><summary>Çözüm</summary>

`↓←↑←←↑↑→↓→←←↓→→↓→↑↑↓↓→→↑↑←←↓←←↑↑→↓←↓→→↑→→↓←↓←←↑↑↑`
</details>

**Bölüm 33 (Tonno)** · Tarif: sos, peynir, ton balığı, soğan · En kısa çözüm: 55 hamle

```
#########
##..s@.F#
##.o.~.##
#~..D~.##
#.pn.####
#..######
#########
```

<details><summary>Çözüm</summary>

`↓←←↓←←↓↓→↑←↑→→↑→→↓←←↑↑←↓↓→→↓←↑←←↓↓→↑←↑→↓→↑↑→→↑←↓←←↑→→→→`
</details>

**Bölüm 34 (Tonno Piccante)** · Tarif: sos, peynir, ton balığı, soğan, jalapeño · En kısa çözüm: 55 hamle

```
#########
###.s..F#
##.@n..##
#.p..Q~##
#.DB.o###
##~.~.###
#########
```

<details><summary>Çözüm</summary>

`←↓→→↓↓←←↑←↑→→↑↑→↓↓↑→→↑←↓→↓←←↑←↓←↓→↓→→↑↑←↑→↓↓↓→↑↑↑←←↑→→→`
</details>

#### 7. Mutfak: Bahçe Mutfağı

**Bölüm 35 (Pesto Genovese)** · Tarif: Pesto, peynir, domates · En kısa çözüm: 25 hamle

```
######
#....#
#.Dv.#
#.pt@#
#..F##
######
```

<details><summary>Çözüm</summary>

`↑←↑←←↓↓↓→↑←↑↑→↓→→↓←↑←↓←↓→`
</details>

**Bölüm 36 (Fiorentina)** · Tarif: sos, peynir, ispanak, yumurta · En kısa çözüm: 43 hamle

```
########
##....##
#.s.X.##
#..pdD@#
##F.V..#
###....#
########
```

<details><summary>Çözüm</summary>

`↓↓←←←↑↑→←↓↓→→↑→↑←←→↑↑←↓↑←↓→↓←↓↓→↑→↑↑←←↑↑←↓↓`
</details>

**Bölüm 37 (Carciofi)** · Tarif: sos, peynir, enginar, zeytin · En kısa çözüm: 51 hamle

```
#########
#...#####
##..###F#
#..pB...#
#..sOD@z#
####....#
#########
```

<details><summary>Çözüm</summary>

`↓←←↑←↑←←↓→→→←↑←↑↑→↓↓←↓→→→↑←↓←←←↑↑→↓←↓→→→↓→↑←↑→↓↓→↑↑`
</details>

**Bölüm 38 (Pesto Vegetariana)** · Tarif: Pesto, peynir, patlıcan, biber, domates · En kısa çözüm: 47 hamle

```
#######F##
###....b.#
#..t.Bv..#
##.@..Dp.#
######.L.#
#######..#
##########
```

<details><summary>Çözüm</summary>

`←↑→↑→→→↓→→↓←→↓↓←↑↑↓←↑↑↓→→↑↑←←→→↓←←↓←↑←↑←↑→→→↓→↑`
</details>

**Bölüm 39 (Rucola)** · Tarif: sos, peynir, roka, domates · En kısa çözüm: 48 hamle

```
########
##....##
#.T..p##
#.Br.D@#
###.s..F
###....#
########
```

<details><summary>Çözüm</summary>

`↓↓←←↑←↑→↑↑→↓↑←←←↓←↓→↑→→→↑→↓↓←↓←↑→↑↑←←↓→↑→↓↓←↓→→→`
</details>

**Bölüm 40 (Parmigiana)** · Tarif: sos, peynir, patlıcan, parmesan · En kısa çözüm: 55 hamle

```
##F#####
#.@..###
#.p....#
#..sDw.#
#.B.L###
###...##
########
```

<details><summary>Çözüm</summary>

`←↓↓→→↑→→→↓←←←↓↓→↑↑→↑←↑←↓↓→↓←↑↑↑←↓←↓↓→↑→↑→→↓↓↓←↑↑↑→↑←↓←↑`
</details>

**Bölüm 41 (Primavera)** · Tarif: Pesto, peynir, ispanak, enginar, roka · En kısa çözüm: 52 hamle

```
##########
####..####
##..r@.v.#
##~d.OpD.#
#F..B....#
##.~######
##########
```

<details><summary>Çözüm</summary>

`↓→↓←←→→→↑←←←↑↑←↓←←↓→←↓↓→↑←↑→↑→→↓→→→↑←←←↑←↓→↓←←↑←↓→↓←`
</details>

**Bölüm 42 (Quattro Stagioni)** · Tarif: sos, peynir, jambon, mantar, enginar · En kısa çözüm: 57 hamle

```
########
##...###
#..B.###
#..psO.#
#@D.m..#
##.j...#
##F#####
```

<details><summary>Çözüm</summary>

`↑→↓→→↑←↓→↓←→→→↑↑←←→↓→↓←←←↑←←↑↑→↓↓↑↑↑→→↓↓↓→↓←←↑↑→↑←↑←←↓↓↓↓`
</details>

#### 8. Mutfak: Peynir Mahzeni

**Bölüm 43 (Pesto Formaggi)** · Tarif: Pesto, peynir, gorgonzola, parmesan · En kısa çözüm: 27 hamle

```
########
##...###
##W..###
#.@p...#
#..RDv.#
###F.g.#
########
```

<details><summary>Çözüm</summary>

`→↑↑←↓↓←↓→→↑↑→→↓→→↓←↑←↓→→↓←←`
</details>

**Bölüm 44 (Gorgonzola Funghi)** · Tarif: sos, peynir, gorgonzola, mantar · En kısa çözüm: 38 hamle

```
#########
#.....@##
#..Dpg.F#
#.BsM.###
#.....###
##..#####
#########
```

<details><summary>Çözüm</summary>

`←↓←↑←←↓←↓↓→→↑↓→→↑←↑↑→→↓←←↓←↓←↑←↑↑→→→→→`
</details>

**Bölüm 45 (Barbekü Ziyafeti)** · Tarif: barbekü sosu, peynir, kavurma, soğan, jalapeño · En kısa çözüm: 39 hamle

```
#########
##..~####
#.cx.####
#..Dq...#
#.SN..p~#
#F###.@.#
#########
```

<details><summary>Çözüm</summary>

`↑←↑←↑↑←↓↑←↓←↓→→→↓←→→→→↑←←←←←↑←↓→→↓←↑←←↓`
</details>

**Bölüm 46 (Yunan)** · Tarif: sos, beyaz peynir, zeytin, domates, soğan · En kısa çözüm: 46 hamle

```
##########
##.....###
##...Rt..#
#@z..sDY.#
####F..n.#
#####.####
##########
```

<details><summary>Çözüm</summary>

`→↑→→↓→←↑←←↓→→→←↑↑→→↓↓↑→→↓↓←↑→↑←←↑←←↓→↑→→↓↓→↓←←`
</details>

**Bölüm 47 (Prosciutto e Rucola)** · Tarif: sos, peynir, jambon, roka, parmesan · En kısa çözüm: 51 hamle

```
########
#....###
#.sD.j.#
##pR...#
##.W.r.#
##@....#
######F#
```

<details><summary>Çözüm</summary>

`→↑↑→↑↑↑←←←↓→↑→→↓↓↓←←↑↓→→→↑→↑←←↑←←←↓→→↑→↓↓↓←↓→→↑↑→↓↓`
</details>

**Bölüm 48 (Kayseri)** · Tarif: sos, peynir, pastırma, yumurta · En kısa çözüm: 56 hamle

```
#########
#F####..#
#...f.s.#
#..pX...#
###.D.V##
###..@.##
#########
```

<details><summary>Çözüm</summary>

`↑←→↑↑←↓↑←↓→→→→↑←←↓↓↓←←↑→→↓→↑←↑↑↑→→↓←←←↓←↑←←↑→↓→→→↑←←←↓←↑`
</details>

**Bölüm 49 (Quattro Formaggi)** · Tarif: peynir, gorgonzola, parmesan, beyaz peynir · En kısa çözüm: 64 hamle

```
#########
###..####
###.Y####
#..g.R@##
#.W..D..#
#....p.##
####F####
```

<details><summary>Çözüm</summary>

`↓←←↑←↑↑→↓←↓→↓↓←↑↓←←↑↑→→↓→→→↑←↓↓←←↑←↑←←↓→→→↓→↑→↑←↓←←←↑↑→↓↓←←↓→↑→↓`
</details>

**Bölüm 50 (Ustanın Pizzası)** · Tarif: sos, peynir, parmesan, salam, mantar · En kısa çözüm: 44 hamle

```
########
#...####
FP...m.#
#RD~W..#
#~es...#
#...@###
########
```

<details><summary>Çözüm</summary>

`←←↑↑→↑↑←←↓→↓↓↓→↑→→↑←→→↑←←←←→↓↓←←↑→→↑←↓←↑→↑↑←`
</details>

### İlerleme

- Bölümler sırayla açılır: bir bölüm bitince sonraki açılır.
- İlerleme otomatik kaydedilir: açılan bölümler, yıldızlar ve her bölümdeki en iyi hamle sayısı.
  Oyunu kapatıp açınca kalınan yerden devam edilir.
- Kayıt dosyasında haritaların sürümü yazar. Haritalar değişince sürüm artırılır ve eski
  kayıtlar yok sayılır, çünkü eski bölümlerin hamle sayıları yeni haritalara uymaz.
  19-50. bölümlerin ayrı bir sürümü var: yalnızca onlar değişince yalnızca onların rekorları ve
  siparişleri atılır; ilk 18 bölüm, bahşiş ve dükkân kalır.

### Günün Pizzası

Bölüm kitabının üstündeki Günün Pizzası düğmesi her gün yeni, kısa bir bölüm açar. Herkes aynı gün
aynı bölümü oynar. Bölümler `betikler/gunluk.gd`'deki havuzdan sırayla gelir, havuz bitince başa
döner. Havuzu `araclar/gunluk/havuz.py` çözücünün üreticisiyle kurar: bölümlerdeki tariflerden biri
seçilir, malzemelerden biri bazen bütün hâliyle ve istasyonuyla gelir, bazen zemin yağlıdır. Her
harita 18-42 hamlede çözülür ve en kısa çözümü kayıtlıdır (ipucu da çalışır). O günün en iyi hamlesi
kayıtta tarihle durur. Bölüm sıralamasına karışmaz, sonraki bölümü açmaz. Üst üste oynanan günler
seriyi oluşturur. Günün ilk bitişinde seri günü başına 5 bahşiş verilir (en çok 7 gün, 35 bahşiş).
Bugün henüz oynanmadıysa seri dünden sayılır, gün içinde kaybolmaz. "Sonucu paylaş" düğmesi panoya
arkadaşlara gönderilecek kısa bir sonuç kopyalar: gün numarası, pizza, hamle, yıldızlar, seri ve
oyunun adresi.

### Bölüm Düzenleyici

Bölüm kitabının üstündeki "Mutfağını kur" düğmesi düzenleyiciyi açar. Oyuncu en çok 12x8, en az 5x4
karelik bir ızgaraya (boyut düğmeleriyle; kenarlar hep duvar) paletten duvar, zemin, aşçı, hamur,
fırın, yağlı zemin, istasyonlar, kedi ve kedi yolu, malzemeler koyar (sol tık koyar, sürükleyince
boyar, sağ tık siler). "Geri al" ya da Ctrl+Z son fırça darbesini, temizlemeyi ya da boyut
değişikliğini geri alır. Kedi yolu kurallara uymazsa sorun açıkça yazar: dallanmamalı, halka
olmamalı, her yolda tek kedi olmalı. Tarif haritadaki malzemelerden çıkar; bütün gelenler
işlenmiş hâlleriyle tarife girer. "Pişir ve dene" haritayı oynatır. Paylaşmak için önce yapanın
kendisi pizzayı pişirmeli: böylece paylaşılan her harita çözülebilir. Paylaşma kodu haritayla
yapanın hamle sayısını taşır (`PZ1.` ile başlar). "Paylaş" bu kodu web oyununun
bağlantısına ekleyip (`?harita=...`) panoya kopyalar; bilgisayar sürümünde de bağlantı web oyununa
gider. Bağlantıyı açan doğrudan o mutfağı oynar. Pişirdikten sonra bir zorluk tahmini görünür: yapanın hamle
sayısı kitaptaki bölümlerin en kısa çözümlerinin ilk çeyreğindeyse Kolay, yarısındaysa Orta,
%80'indeyse Zor, ötesindeyse Çok zor. Bitirince yapanın hamle sayısıyla karşılaştırma görünür; yıldız
verilmez.

### Siparişlerde Günün Pizzası ve Usta İşi

Kitapta en az dört bölüm açıkken her iş gününde bir müşteri Günün Pizzası'nı ister. Gün içinde
gelen her müşteri %35 olasılıkla bu isteği getirir; gelmediyse günün son müşterisi ister. Kartında
bölüm numarası yerine sarı "Günün Pizzası" yazar. Teslim edilirse günün pizzası bitmiş sayılır ve
seri bahşişi de eklenir. Hangi sipariş olursa olsun pizza en kısa çözüm kadar hamleyle teslim
edilirse +10 "usta işi" bahşişi gelir. Böylece üç yıldızlık oyun dükkânda da ödüllendirilir.

### Kendi Çözümünü İzleme

Bölüm sonu penceresinde "Tekrar oyna"nın yanında "Çözümünü izle" var. Oyun, başlangıçtan bu yana
geri alınmamış hamleleri tutar (geri alınca son hamle silinir, baştan başlayınca hepsi). Pizza
pişince bu yol saklanır; düğmeye basınca bölüm baştan kurulur ve oyuncunun çözümü, yanlış denemeler
olmadan, hamle hamle oynatılır ("Senin çözümün: 5 / 32"). İzleme bitince aynı pencere yeniden açılır;
sonuç, rekor ve istatistik ikinci kez yazılmaz. Bir tuşa basmak izlemeyi durdurur, oyuncu kaldığı
yerden kendisi sürer.

### Başarımlar

On üç başarım oyunun farklı yanlarına yönlendirir: bölüm sayısı (1, 10, 25, hepsi), üç yıldız
(10 bölüm, hepsi), ipucusuz 10 bölüm, kedili mutfak, Günün Pizzası (ilk ve 7 gün seri), sipariş
teslimi (10, 50) ve usta işi. Koşullar kayıttan okunur; kazanılan başarım tarihiyle kayda yazılır
ve seri bozulsa da kalır. Bölüm sonunda yeni kazanılanlar ekranın üstünde sarı bir şeritle
duyurulur; üçten fazlası birden gelirse ikisi ve kalanların sayısı gösterilir. Hepsi bölüm
kitabındaki istatistik penceresinden açılan listede durur: kazanılanlar altın, öbürleri soluk kupa.

### Oynanış İstatistikleri

Oyun her bölüm için kaç kez açıldığını, bitirildiğini, geri alındığını, ipucu alındığını ve bölümde
ne kadar süre geçtiğini sayar (duraklatma, tanıtım kartı ve çözüm izleme sayılmaz). Sayılar yalnızca
oyuncunun kendi kayıt dosyasında durur, hiçbir yere gönderilmez. Bölüm kitabında yıldız toplamına
basınca özet açılır: toplam süre, biten bölüm, deneme, geri alma, ipucu ve en çok süre harcanan üç
bölüm. "CSV olarak kopyala" bütün bölümlerin tablosunu panoya koyar
(`bolum,ad,deneme,bitis,geri_al,ipucu,sure_sn,en_iyi,en_kisa`). Oynatma testlerinden sonra bu tablo,
zorluk eğrisini tahminle değil veriyle düzeltmek için kullanılır.

### Yıldızlar

Yıldızlar, bölümün en kısa çözümüne (yukarıdaki haritalarda yazan hamle sayısı) göre verilir:

| Yıldız | Hamle sayısı | Örnek: en kısa çözüm 15 hamle |
| --- | --- | --- |
| 3 | En kısa çözüm kadar | 15 |
| 2 | En kısa çözümün yarısından (yukarı yuvarlanır) fazla değil | 16–23 |
| 1 | Daha fazla | 24 ve üstü |

Yıldızların bir de ödülü var: dükkânın "Ödüller" sayfasında bronz kupa (25 yıldız), gümüş kupa
(60), altın kupa (100) ve ustalık diploması (150, bütün yıldızlar) bahşişle alınmaz, yıldız yetince
bedava alınır. Kupalar ana menüde vitrinin köşesindeki rafa, diploma rafın üstüne asılır.

Bölüm sonu penceresi bir sonraki yıldız için kaç hamle gerektiğini söyler. Bölüm seçme ekranında
her bölümün en iyi hamlesiyle kazanılan yıldızlar ve toplam yıldız görünür.

## Mekanikler

### Temel Mekanikler

- **Yürüme:** Aşçı her tuşta bir kare ilerliyor, duvardan geçemiyor.
- **İtme:** Aşçı bir malzemeye yürüyünce onu bir kare itiyor. Arkası doluysa itemiyor, malzemeyi çekemiyor.
- **Hamur ve tarif:** Tarifteki malzeme hamura itilince ekleniyor. Tarifte olmayan bir şey eklenirse pizza bozuluyor.
- **Fırın:** Tarifi tamamlanan hamur fırına itilince bölüm bitiyor. Eksik pizza fırına girmiyor.

### Yan Mekanikler

- **Rende ve bıçak:** Üstünden geçen peyniri rendeliyor, mantarı veya sucuğu dilimliyor.
- **Soyacak ve tava:** Soyacak soğanı, ananası ve karidesi soyuyor; kabuklar iki yana dökülüyor. Tavada
  yumurta kırılıyor (kabuğu ikiye ayrılıp düşüyor), tavuk cızırdayarak pişiyor. İşlenen malzeme
  istasyonun üstünde kalıyor, sonra pizzaya itiliyor.
- **Çöp kutusu:** Fazla malzemeyi atıp yol açmaya yarıyor. Yanlış şeyi atarsan bölüm çözülemez oluyor.
- **Yağlı zemin:** Buraya itilen malzeme bir yere çarpana kadar kayıyor.
- **Kedi:** Her hamlede bir kare yürüyen engel. Kedinin olduğu kareye malzeme itilemiyor.
- **İpucu:** İpucu düğmesi (ya da H) kayıtlı en kısa çözüme göre sıradaki hamleyi aşçının yanında bir
  okla gösterir. Oyuncu çözüm yolundan çıkmışsa kaç hamle geri alması gerektiğini söyler. Her ipucu
  3 hamle sayılır, böylece ipucuyla üç yıldız almak zorlaşır. Bedel hamle sayacının yanında uçan
  bir "+3" ile görünür, bölüm sonunda kaç ipucu alındığı yazar. Geri almak ya da baştan başlamak
  bedeli silmez; yalnızca bölüm yeniden yüklenince sıfırlanır.
- **Geri al / yeniden başla ve yıldızlar:** Her hamle geri alınabiliyor. Az hamleyle bitirince daha çok yıldız alınıyor.

### Kuralların Ayrıntıları

**Hamur ve tarif**

- Tarifte olan bir malzemenin ikincisi hamura itilirse pizza bozulur (tarifte olmayan malzeme gibi).
- Hamur çöp kutusuna, rendeye ya da bıçağa itilemez; bunlar hamur için duvar gibidir.
- Hamur bir malzemenin üstüne itilemez; malzeme hamura ancak itilerek eklenir.
- Tariflerde malzemelerin işlenmiş hâli bulunur. Rendelenmemiş peynir ya da dilimlenmemiş mantar
  hamura girerse pizza bozulur.

**Rende, bıçak ve çöp kutusu**

- Aşçı rende, bıçak ve çöp kutusunun üzerinden yürüyemez; etraflarından dolaşır.
- Rendeye ya da bıçağa uygun olmayan bir malzeme (ör. rendeye mantar, zaten rendelenmiş peynir) itilemez.
- İşlenen malzeme istasyonun üstünde kalır. Hamura götürmek için oradan bir kez daha itmek gerekir.
  Aşçı istasyonun üstüne çıkamadığı için bu itişte yerinde kalır.
- Üstünde malzeme olan rendeye ya da bıçağa başka malzeme itilemez.
- Çöp kutusu dolmaz; her malzeme atılabilir, istasyondaki malzeme de.

**Yağlı zemin**

- Yağlı zemine itilen malzeme bir şeye çarpana kadar kayar; yağlı zemin bitse de kaymaya devam eder.
- Kayan malzeme yolda hamura, çöp kutusuna ya da istasyona gelirse normal itmedeki gibi olur:
  hamura eklenir, çöpe düşer ya da istasyonda işlenip orada durur.
- Yalnızca malzemeler kayar; aşçı ve hamur yağlı zeminde normal hareket eder.
- Kayma, malzeme yağlı bir kareye itilince başlar. Yağlı karede duran bir malzeme normal kareye
  itilirse kaymaz, bir kare ilerler.
- Kayan malzeme duvarın, fırının, başka bir malzemenin, kedinin ya da onu almayan bir istasyonun
  (ör. rendeye mantar) önünde durur.

**Kedi**

- Kedi haritada belli bir yol üzerinde ileri-geri yürür; yolun sonuna gelince döner.
- Önü doluysa (malzeme, hamur, aşçı) o tur bekler.
- Kedi, aşçının her hamlesinden sonra yürür. Kedinin karesine aşçı giremez; malzeme de hamur da
  itilemez.
- Yol haritada `:` ile işaretlenir ve oyunda kesikli çizgiyle görünür. Düz ya da köşeli olabilir ama
  dallanamaz, halka olamaz; her yolda bir kedi vardır.
- Kedi önce, yolun haritada okuma sırasında (yukarıdan aşağı, soldan sağa) ilk gelen ucundan
  uzaklaşan yöne yürür; düz bir yolda bu sağ ya da aşağıdır.

**Hamle sayımı ve geri alma**

- Duvara yürümek ya da itilemeyen bir şeyi itmeye çalışmak hamle sayılmaz; kedi de o tur yürümez.
- Geri alınan hamle hamle sayısından düşülür.
- R ile baştan başlamak da Z ile geri alınabilir.

## Sanat Tasarımı

Kuşbakışı, 32×32 piksel art. Renkler sıcak olacak: domates kırmızısı, peynir sarısı, fesleğen yeşili. Zemin kırmızı-beyaz damalı pizzacı örtüsü gibi. Yiyecekleri, zemini ve menü düğmelerini hazır paketlerden alacağız. Aşçıyı, hamuru, istasyonları ve kediyi kendimiz Piskel ile çizeceğiz.

Şimdilik oyundaki bütün çizimler (yiyecekler dahil) Claude ile üretilmiş 128×128 çizimler (ilk denemedeki
32×32 piksel çizimler büyütülünce fazla kaba göründüğü için yumuşak kenarlı, gölgeli çizimlere geçtik);
`varliklar/cizimler/` klasöründe, dosya adları ve ölçüleri oradaki BENIOKU.md'de. Bir çizim silinirse
oyun onun yerine renkli bir şekil gösterir, böylece Piskel'de yaptıklarımızı birer birer koyabiliriz.

Sos bir ketçap şişesi, mayonez bir mayonez şişesi olarak çizildi; hamurun üstünde ketçap sürülmüş
bir tabaka, iki sos birlikteyse sıkılmış zikzaklar olarak görünür.

### Yazı Tipleri

`varliklar/yazitipleri/` klasöründe, ikisi de SIL Open Font License (OFL) ile, lisans dosyaları yanlarında:

| Yazı tipi | Nerede |
| --- | --- |
| Baloo 2 | Bütün yazılar; başlık ve düğmelerde en kalın (800), öteki yazılarda yarı kalın (600) hâli |
| Lilita One | Yalnızca dükkânın tabelası ve kapıdaki "Açık" levhası. Bu yazı tipinde ş, ğ ve İ harfleri olmadığı için başka yerde kullanılmaz. |

### Renk Paleti

| Renk | Kod | Nerede |
| --- | --- | --- |
| Domates kırmızısı | `#C8102E` | Sos, damalı zeminin kırmızısı |
| Un beyazı | `#F5F0E6` | Damalı zeminin beyazı |
| Peynir sarısı | `#FFD23F` | Peynir, yıldızlar |
| Fesleğen yeşili | `#2E8B3A` | Fesleğen, tarif kartındaki tikler |

### Canlılık Efektleri

- Malzeme hamura düşünce küçük bir "pof" bulutu çıkar.
- Aşçı duvara yürüyünce yerinde hafifçe sarsılır.
- Bölüm sonu ekranında yıldızlar tek tek gelir.

## Ses Tasarımı

Müzik sakin olacak, mandolin ve akordeonlu İtalyan havasında bir şey. Efektler: adım, itme, duvara çarpma, rendeleme ve doğrama, malzemenin hamura düşmesi, kedi miyavlaması, fırın ve bölüm sonu melodisi, menü tıklamaları. Kısa bip seslerini jsfxr ile kendimiz yapacağız.

Ek efektler: geri alma, çöpe atma, pizzanın bozulması, malzemenin yağlı zeminde kayması.

Küçük his ayrıntıları:
- Hamura giren her yeni malzemede "hamur" sesi biraz daha ince çalar (her malzemede %7); pizza
  doldukça tarifin sonuna yaklaşıldığı kulaktan da anlaşılır.
- Art arda hızlı geri alınca (0,7 saniyeden kısa arayla) "geri" sesi her seferinde biraz daha pes
  çalar, bant geri sarılıyormuş gibi; oyun alanından yukarı akan soluk çizgiler ve köşede ◀◀ görünür
  (az hareket ayarı açıksa çizgiler çıkmaz).
- Mutfakta, müziğin altında kısık bir fırın uğultusu ve odun çıtırtıları döngüyle çalar (efekt
  kanalında; `araclar/ses/sesler.py` ile sentezlendi). Menülerde çalmaz.

## Kullanacağımız Hazır Asset ve Sesler

| Ne için | Kaynak |
| --- | --- |
| Yiyecek simgeleri | ghostpixxells.itch.io/pixelfood |
| Ek yiyecek simgeleri | henrysoftware.itch.io/godot-pixel-food |
| Mutfak zemini ve mobilya | limezu.itch.io/moderninteriors |
| Menü düğmeleri | kenney.nl/assets/pixel-ui-pack |
| Arayüz ve çarpma sesleri | kenney.nl/assets/interface-sounds  kenney.nl/assets/impact-sounds |
| Bölüm sonu melodisi | kenney.nl/assets/music-jingles |
| Müzik | incompetech.com |
| Diğer sesler | freesound.org |
| Kendi efektlerimiz | sfxr.me |

## Arayüz ve Kontroller

Ekranlar:

- **Ana menü:** akşam saatinde pizzacının dükkân önü. Tabelada oyunun adı, vitrinde aşçı ve
  fırında canlı yanan ateş. Aşçı bir konuşma balonuyla karşılar ("Bugün nasıl bir pizza yapalım?").
  Menü her açıldığında kapı kısa bir beklemeden sonra kendiliğinden açılır ve açık kalır; ardında
  Oyuna başla, altında Ayarlar ve Çıkış belirir. Fare kapının üstüne gelince, bir yere tıklanınca ya
  da bir tuşa basılınca kapı beklemeden açılır. Düğmeler yalnızca fareyle bulunabilen bir hareketin
  arkasına saklanmaz: dokunmatik ekranda ve klavyede de kapı kendiliğinden açılır.
- **Bölüm seçme:** masada açık duran bir menü kartı. Her sayfa bir mutfak, her satır bir pizza
  (bölüm): adı, tarifteki malzemelerin ve bölümdeki araçların resimleri, yıldızlar ve en iyi hamle.
  Sıradaki bölümde "Şefin önerisi" etiketi, kilitli bölümlerde "Bugün yok" damgası var. Sayfalar
  oklarla çevrilir.
- **Oyun ekranı:** sol üstte tarif kartı; sağ üstte bölümün adı, hamle sayısı ve duraklat düğmesi.
- **Duraklatma penceresi** (Esc ya da duraklat düğmesi): devam et, baştan başla, bölüm seç, ana menü;
  altta önceki ve (açıksa) sonraki bölüme tek tuşla geçiş.
- **Bölüm sonu penceresi:** yıldızlar, hamle sayısı, sonraki bölüm.

Ayarlar ekranı: müzik ve efekt sesi ayrı ayrı ayarlanır, tam ekran açılıp kapanır.
İki erişilebilirlik ayarı var. "Sade zemin" kırmızı-beyaz kareli zemini iki açık bej tonuna çevirir,
böylece kırmızı malzemeler (ketçap, domates, sucuk, salam) zeminden kolay ayrılır. "Az hareket"
duvara çarpınca sarsılmayı, ipucu okunun zıplamasını, un bulutunu ve tanıtım kartındaki resimlerin
büyüyerek gelmesini kapatır.

- **Ok tuşları / WASD:** yürüme ve itme
- **Z:** geri al
- **R:** bölümü baştan başlat
- **Esc:** duraklat
- **Fare:** menüler

## Çalışma Planı

| Hafta | Yapılacaklar |
| --- | --- |
| 1 | Godot projesini kurmak, ızgara ve aşçının hareketi, ilk çizimler |
| 2 | İtme, geri alma, hamur-tarif-fırın; 1-5. bölümler |
| 3 | Rende, bıçak, çöp kutusu, menüler; 6-10. bölümler |
| 4 | Yağlı zemin, kedi, son çizimler; 11-15. bölümler |
| 5 | Sesler, yıldız sistemi, arkadaşlara oynatıp test etmek |
| 6 | Hata düzeltme, derleme ve teslim |

Vakit kalırsa: ekstra bölümler, ipucu sistemi, telefon için dokunmatik kontroller.
