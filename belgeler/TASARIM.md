# Pizza Oyunu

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

Son bölümde bütün mekanikler bir arada kullanılıyor. O da çözülünce oyun bitiyor.

Her bölümün menü kartında görünen bir pizza adı var (ör. "Kedi Usulü"). Ad, bölümün neyle
ilgili olduğunu anlatır; haritalarda bölüm numarasının yanında yazıyor.

### Bölümlerin Fikirleri

Her bölüm tek bir fikri öğretiyor ya da sınıyor. Haritalar bu fikirlere göre çizilecek.

| Bölüm | Öğrettiği fikir |
| --- | --- |
| 1 | Tanıtım: yürü, it, hamura ekle, fırına götür |
| 2 | Bir şeyi başka yöne itmek için etrafından dolaşıp öbür tarafına geçmek |
| 3 | Malzemeleri iterken hamurun fırına gideceği yolu kapatmamak |
| 4 | Dar koridor: hamuru erken itersen arkasına geçemezsin; önce malzemeler, sonra hamur |
| 5 | Hamura farklı yönlerden gelen üç malzemeyi birlikte planlamak (1. mutfağın son bölümü) |
| 6 | Rende tanıtımı: işlenen malzeme istasyonda kalır, bir kez daha itmek gerekir |
| 7 | Malzemeyi bıçağa sokabilmek için doğru taraftan yaklaşmak |
| 8 | Tek yolu kapatan, tarifte olmayan malzemeyi çöpe atmak |
| 9 | İki benzer malzemeden hangisini atacağını seçmek; yanlışını atan bölümü çözemez |
| 10 | Rende, bıçak ve çöp kutusu birlikte (2. mutfağın son bölümü) |
| 11-15 | Yağlı zemin ve kedi; 15. bölümde bütün mekanikler bir arada |

### Haritalar

Her karakter bir kare: `#` duvar, `.` boş zemin, `@` aşçı, `D` hamur, `F` fırın, `s` sos,
`p` rendelenmiş peynir, `m` dilimlenmiş mantar, `u` dilimlenmiş sucuk; rendeden ya da bıçaktan
geçmesi gerekenler büyük harfle: `P` blok peynir, `M` bütün mantar, `U` bütün sucuk; istasyonlar:
`R` rende, `B` bıçak, `C` çöp kutusu; `~` yağlı zemin; `K` kedi, `:` kedinin yolu. Her haritanın çözülebildiği ve
en kısa çözümü bir çözücüyle denendi.

#### 1. Mutfak: Mahalle Pizzacısı

**Bölüm 1** · Tarif: sos · En kısa çözüm: 6 hamle

```
#######
#.....#
#@s.D.#
#.....#
#...F.#
#######
```

<details><summary>Çözüm</summary>

`→→↑→↓↓`
</details>

**Bölüm 2** · Tarif: sos, peynir · En kısa çözüm: 15 hamle

```
#######
#@....#
#.p.s.#
#.....#
#..D..#
###F###
```

<details><summary>Çözüm</summary>

`↓→↑→↓↓→→↑←↑←↓↓↓`
</details>

**Bölüm 3** · Tarif: sos, peynir · En kısa çözüm: 22 hamle

```
#########
#@..#...#
#.s.#.p.#
#...D...#
#.......#
###.#####
###F#####
```

<details><summary>Çözüm</summary>

`→↓←↓→→→→↑↑→↓↓→↓←←←↑←↓↓`
</details>

**Bölüm 4** · Tarif: sos, mantar · En kısa çözüm: 23 hamle

```
##########
#@...#####
#.s..#####
#....D...F
#..#m.####
#.....####
##########
```

<details><summary>Çözüm</summary>

`→↓←↓→→→→↓↓←↑↓←←↑↑→→→→→→`
</details>

**Bölüm 5** · Tarif: sos, peynir, sucuk · En kısa çözüm: 36 hamle

```
#########
#@..#...#
#.s.#.u.#
#...D...#
##.##.###
#..p....#
#####F###
```

<details><summary>Çözüm</summary>

`→↓←↓→→→→↑↑→↓→↓←↑←↓↓↑←←←↓↓→→←←↑↑→→→↓↓`
</details>

#### 2. Mutfak: Usta Mutfağı

**Bölüm 6** · Tarif: sos, peynir · En kısa çözüm: 18 hamle

```
#########
#.......#
#@P.RD..#
#.......#
#..s....#
#.......#
#####F###
```

<details><summary>Çözüm</summary>

`→→→↑→→↓↓←←←↓→→↑→↓↓`
</details>

**Bölüm 7** · Tarif: sos, mantar · En kısa çözüm: 29 hamle

```
#########
#@..#...#
#...BD..#
#...#...#
#.M.#.s.#
#.......#
#####F###
```

<details><summary>Çözüm</summary>

`↓↓↓↓→↑↑←↑→→→↓↓↓→→→↑↑→↑←↑←↓↓↓↓`
</details>

**Bölüm 8** · Tarif: sos, peynir · En kısa çözüm: 26 hamle · Sucuk çöpe atılmadan çözülemez.

```
#########
#@.u.C###
####.####
#.......#
#.s.P.R.#
#...D...#
####F####
```

<details><summary>Çözüm</summary>

`→→→↓↓←←↓←↓→→↑→→↑→↓→↓↓←←↑←↓`
</details>

**Bölüm 9** · Tarif: sos, sucuk · En kısa çözüm: 30 hamle · Mantar çöpe atılmadan çözülemez; sucuk çöpe atılırsa da çözülemez.

```
########
#@.....#
#..MB.##
#..C#s##
#.U.#D##
#....F##
########
```

<details><summary>Çözüm</summary>

`→→→→↓↓↑↑←←↓←↓←↓↓→↑↑←↑→→→↑→→↓↓↓`
</details>

**Bölüm 10** · Tarif: sos, peynir, mantar · En kısa çözüm: 48 hamle · Sucuk çöpe atılmadan çözülemez.

```
#########
#@..#...#
#..uB.P.#
#..C#.R.#
#.M.#D..#
#.....s.#
#####F###
```

<details><summary>Çözüm</summary>

`→→↓←↓←↓↓→↑↑←↑→→→←↓↓↓→→→↑→→↑↑↑←↓→↓←↑↑←←↓↓↓→→↓←↑←↓`
</details>

#### 3. Mutfak: Kalabalık Akşam

**Bölüm 11** · Tarif: sos, peynir · En kısa çözüm: 21 hamle

```
##########
#@.......#
#.s~~~~~D#
#........#
#..p.....#
#........#
########F#
```

<details><summary>Çözüm</summary>

`↓→↓↓→→→→→↓→↑↑←↑↑→↓↓↓↓`
</details>

**Bölüm 12** · Tarif: sos, peynir · En kısa çözüm: 32 hamle · Yağlı zemin olmasaydı 20 hamlede çözülürdü: sos durmadan kayar.

```
#########
#@....#.#
#.s~~~~~#
####.D.##
#..p....#
#.......#
#####F###
```

<details><summary>Çözüm</summary>

`→→↓→↓↓↓←←↑→→↓→↑↑←↑↑←←←↓→↑→→→↓↓↓↓`
</details>

**Bölüm 13** · Tarif: sos, peynir · En kısa çözüm: 22 hamle · Kediyi hesaba katmayan en kısa çözüm (20 hamle) yarıda kalır.

```
###########
#@..#:#####
#.s.#:#####
#..D.::::KF
#.p.#######
#...#######
###########
```

<details><summary>Çözüm</summary>

`→↓←↓→→→←↓↓←↑←↑→→→→→→→→`
</details>

**Bölüm 14** · Tarif: sos, peynir · En kısa çözüm: 20 hamle · Kedi olmadan çözülemez: kayan sosu kedi durdurur.

```
##########
#@.....K##
#.s~~~~:~#
###.p.D:##
#####.####
#####.####
#####F####
```

<details><summary>Çözüm</summary>

`↓↑↓→→↓→→↑↑→↓→↓←↑←↓↓↓`
</details>

**Bölüm 15** · Tarif: sos, peynir · En kısa çözüm: 26 hamle · Sucuk çöpe atılmadan çözülemez; kedi olmadan da çözülemez.

```
##########
#@.....K##
#.s~~~~:~#
###...D:##
#.P.R#.###
#...UC.###
######F###
```

<details><summary>Çözüm</summary>

`↓→→↓↓↓←←↑→→↓→↑←↑↑→→↑↑→↓↓↓↓`
</details>

#### 4. Mutfak: Gece Vardiyası

Ketçap (`s`) ve mayonez (`y`) aynı tarifte. İki sos birlikteyken pizzanın üstünde şişeden sıkılmış
kırmızı ve beyaz zikzaklar görünür; tek sos olan bölümlerde ketçap kaşıkla sürülmüş gibi durur.

**Bölüm 16 (Bir Ketçap Bir Mayonez)** · Tarif: sos, mayonez · En kısa çözüm: 13 hamle · İki şişe yan yana; biri ötekinin yolunu kesiyor.

```
########
#@.....#
#..sy..#
#......#
#..D...#
###F####
```

<details><summary>Çözüm</summary>

`→→↓↓→→↑←↑←↓↓↓`
</details>

**Bölüm 17 (Kayan Soslar)** · Tarif: sos, mayonez · En kısa çözüm: 20 hamle · Yağlı zemin olmasaydı 28 hamlede çözülürdü: ketçap hamura kadar kayar.

```
##########
#@.......#
#.s~~~~~D#
#.y......#
#........#
########F#
```

<details><summary>Çözüm</summary>

`↓→←↓↓→↑←↑→↑→→→→→→↓↓↓`
</details>

**Bölüm 18 (Gece Yarısı Pizzası)** · Tarif: sos, mayonez, peynir · En kısa çözüm: 31 hamle · Kedisiz 37, yağlı zemin olmadan 35 hamlede çözülürdü.

```
##########
#@.....K##
#.s~~~~:~#
#.y...D:##
#.P.R.####
#####.####
#####F####
```

<details><summary>Çözüm</summary>

`↓→←↓→→→→↑↑→↓→↓←↑←↓←←←←↓→→→↑→→↓↓`
</details>

### İlerleme

- Bölümler sırayla açılır: bir bölüm bitince sonraki açılır.
- İlerleme otomatik kaydedilir: açılan bölümler, yıldızlar ve her bölümdeki en iyi hamle sayısı.
  Oyunu kapatıp açınca kalınan yerden devam edilir.

### Yıldızlar

Yıldızlar, bölümün en kısa çözümüne (yukarıdaki haritalarda yazan hamle sayısı) göre verilir:

| Yıldız | Hamle sayısı | Örnek: en kısa çözüm 15 hamle |
| --- | --- | --- |
| 3 | En kısa çözüm kadar | 15 |
| 2 | En kısa çözümün yarısından (yukarı yuvarlanır) fazla değil | 16–23 |
| 1 | Daha fazla | 24 ve üstü |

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
- **Çöp kutusu:** Fazla malzemeyi atıp yol açmaya yarıyor. Yanlış şeyi atarsan bölüm çözülemez oluyor.
- **Yağlı zemin:** Buraya itilen malzeme bir yere çarpana kadar kayıyor.
- **Kedi:** Her hamlede bir kare yürüyen engel. Kedinin olduğu kareye malzeme itilemiyor.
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

- **Ana menü:** akşam saatinde pizzacının dükkân önü. Tabelada oyunun adı, vitrinde aşçı ve fırın.
  Ekran açılınca kapı içeri doğru açılır, ardında Oyna, Ayarlar ve Çıkış belirir (bir tuş ya da
  tıklama kapıyı hemen açar).
- **Bölüm seçme:** masada açık duran bir menü kartı. Her sayfa bir mutfak, her satır bir pizza
  (bölüm): adı, tarifteki malzemelerin ve bölümdeki araçların resimleri, yıldızlar ve en iyi hamle.
  Sıradaki bölümde "Şefin önerisi" etiketi, kilitli bölümlerde "Bugün yok" damgası var. Sayfalar
  oklarla çevrilir.
- **Oyun ekranı:** sol üstte tarif kartı; sağ üstte bölümün adı, hamle sayısı ve duraklat düğmesi.
- **Duraklatma penceresi** (Esc ya da duraklat düğmesi): devam et, baştan başla, bölüm seç, ana menü;
  altta önceki ve (açıksa) sonraki bölüme tek tuşla geçiş.
- **Bölüm sonu penceresi:** yıldızlar, hamle sayısı, sonraki bölüm.

Ayarlar ekranı: müzik ve efekt sesi ayrı ayrı ayarlanır, tam ekran açılıp kapanır.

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
