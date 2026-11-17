# Bölümler

15 bölüm, 3 mutfak. Her bölümün öğrettiği ya da sınadığı **tek bir fikir** var
([tasarım ilkesi 3](TASARIM.md#tasarım-ilkeleri-)). Bir bölümü tasarlarken önce o fikri yazarız,
haritayı sonra çizeriz.

## Harita gösterimi

Bölümler metin olarak yazılır; her karakter bir karedir. Oyun bölümleri bu biçimde okuyacak
(bkz. [KARARLAR.md](KARARLAR.md), K5).

| Karakter | Anlamı | Karakter | Anlamı |
| --- | --- | --- | --- |
| `#` | Duvar / tezgâh | `.` | Boş zemin |
| `@` | Aşçı | `D` | Hamur |
| `F` | Fırın | `C` | Çöp kutusu |
| `R` | Rende | `B` | Bıçak |
| `~` | Yağlı zemin | `k` | Kedi |
| `s` | Domates sosu | `f` | Fesleğen |
| `p` | Rendelenmiş peynir | `P` | Bütün peynir |
| `m` | Dilimlenmiş mantar | `M` | Bütün mantar |
| `u` | Dilimlenmiş sucuk | `U` | Bütün sucuk |

Küçük harf hamura hazır malzeme, büyük harf önce işlenmesi gereken malzemedir.

## Genel bakış

| # | Ad | Mutfak | Tarif | Öğrettiği fikir | Ustanın hamlesi |
| --- | --- | --- | --- | --- | --- |
| 1 | İlk Sipariş | 1 | Sos | Yürü, it, hamura ekle, fırına götür | 7 ✔ |
| 2 | Köşeden Dön | 1 | Sos, peynir | Bir şeyi başka yönden itmek için etrafından dolaş | 19 ✔ |
| 3 | Yolu Açık Tut | 1 | Sos, peynir | Hamuru fırına götürecek yolu kapatma | 22 ✔ |
| 4 | Dar Tezgâh | 1 | Sos, mantar | Hamuru erken itersen geri çekemezsin | 23 ✔ |
| 5 | Akşam Siparişi | 1 | Sos, peynir, sucuk | Üç malzeme, üç farklı yönden ekleme | 36 ✔ |
| 6 | Rende Başında | 2 | Sos, peynir | Rende peyniri dönüştürür; dönüşen malzeme yerinde kalır | - |
| 7 | İnce Dilim | 2 | Sos, mantar | Bıçağa doğru yönden girmek | - |
| 8 | Fazlalık | 2 | Sos, peynir | Yolu kapatan fazla malzemeyi çöpe at | - |
| 9 | İki Peynir | 2 | Peynir, mantar | Hangisini atacağını seç: biri sıkışıyor, biri değil | - |
| 10 | Ustanın Sınavı | 2 | Sos, peynir, mantar, sucuk | Rende + bıçak + çöp birlikte | - |
| 11 | Kaygan Zemin | 3 | Sos, peynir | Yağlı zeminde malzeme kayar | - |
| 12 | Fren Yok | 3 | Sos, mantar, fesleğen | Kaymayı durdurmak için engel kullan | - |
| 13 | Mırnav | 3 | Sos, sucuk | Kedinin yolunu oku ve bekle | - |
| 14 | Zamanlama | 3 | Sos, peynir, mantar | Kedi + yağlı zemin | - |
| 15 | Kapanış Servisi | 3 | Sos, peynir, mantar, sucuk, fesleğen | Her şey bir arada | - |

✔: Harita çizildi ve çözücüyle çözülebildiği, en kısa çözümü doğrulandı. Diğer bölümlerin yalnızca
fikri var; haritaları ilgili haftada çizilecek.

---

## 1. Mutfak: Mahalle Pizzacısı

Malzemeler hazır gelir. Oyuncu yalnızca yürümeyi, itmeyi ve "itilen şey geri çekilemez" fikrini öğrenir.

### 1. İlk Sipariş

**Fikir:** Yürü, it, hamura ekle, fırına götür. Hata yapmak neredeyse imkânsız.
**Tarif:** Sos · **Ustanın hamlesi:** 7

```
##########
#........#
#@.s..D..F
#........#
##########
```

Sipariş fişi: "Bir sade sos, usta!" Ekranda yalnızca ok tuşları hatırlatıcısı var.

<details><summary>Çözüm</summary>

`→→→→→→→`: sosu hamura it, sonra hamuru fırına it.
</details>

### 2. Köşeden Dön

**Fikir:** Bir şeyi başka bir yöne itmek için önce etrafından dolaşıp öbür tarafına geçmek gerekir.
**Tarif:** Sos, peynir · **Ustanın hamlesi:** 19

```
#########
#@......#
#..s....#
#.....p.#
#...D...#
#.......#
####F####
```

<details><summary>Çözüm</summary>

`↓→→↑→↓↓↑→→↓→↓←←↑←↓↓`
</details>

### 3. Yolu Açık Tut

**Fikir:** Fırın dar bir geçidin sonunda. Malzemeleri hamura iterken hamurun fırına gideceği yolu
kapatmamak gerekir. İlk "sıkıştım, geri alayım" anı burada yaşanır; Z tuşu burada tanıtılır.
**Tarif:** Sos, peynir · **Ustanın hamlesi:** 22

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

### 4. Dar Tezgâh

**Fikir:** Fırına giden yol hamurun sağındaki dar koridor. Hamuru malzemeler eklenmeden koridora
itersen arkasına geçemezsin ve bölüm sıkışır. Önce malzemeler, sonra hamur.
**Tarif:** Sos, mantar · **Ustanın hamlesi:** 23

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

### 5. Akşam Siparişi

**Fikir:** 1. mutfağın sınavı. Üç malzeme hamura üç farklı yönden geliyor; hamur da fırına gitmek
için önce sağa, sonra aşağı itilmeli. Hepsini birlikte planlamak gerekir.
**Tarif:** Sos, peynir, sucuk · **Ustanın hamlesi:** 36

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

---

## 2. Mutfak: Usta Mutfağı

Yeni: rende, bıçak, çöp kutusu. Malzemeler artık bütün gelir; önce işlenmeleri gerekir.

| # | Ad | Tasarım notu |
| --- | --- | --- |
| 6 | Rende Başında | Tek bütün peynir, yolun ortasında bir rende. Oyuncu rendelenen peynirin rendede kaldığını ve bir kez daha itmesi gerektiğini görür. Bütün peyniri doğrudan hamura iterse pizza bozulur; bu hatayı yapabileceği bir yol bilerek bırakılır. |
| 7 | İnce Dilim | Bıçak duvar dibinde; mantarı bıçağa sokabilmek için doğru taraftan yaklaşmak gerekir. |
| 8 | Fazlalık | Fırına giden tek yolu tarifte olmayan bir sucuk kapatıyor. Çöp kutusu hemen yanında. |
| 9 | İki Peynir | İki bütün peynir, bir çöp. Tarif tek peynir istiyor. Biri rendeye ulaşabiliyor, diğeri ulaşamıyor; yanlışını atan bölümü çözemez. |
| 10 | Ustanın Sınavı | Dört malzeme; rende, bıçak ve çöp birlikte. 2. mutfağın en zor bölümü. |

## 3. Mutfak: Kalabalık Akşam

Yeni: yağlı zemin, kedi. Son bölümler bulmaca oyunlarına alışkın oyuncular için.

| # | Ad | Tasarım notu |
| --- | --- | --- |
| 11 | Kaygan Zemin | Ortada geniş bir yağ birikintisi. Malzeme itilince karşı duvara kadar kayıyor. Kaymayı kullanınca hamle sayısı düşüyor. |
| 12 | Fren Yok | Malzemeyi tam hamurun önünde durdurmak için başka bir malzemeyi "fren" olarak yerleştirmek gerekir. |
| 13 | Mırnav | Kedi tanıtımı. Kedinin yolu fırının önünden geçiyor; oyuncu kedinin geçmesini bekleyip (başka yerde yürüyerek) zamanlamayı öğrenir. |
| 14 | Zamanlama | Kedi yağlı zeminin ucunda devriye geziyor; kayan malzeme kediye çarpınca erken duruyor. Kedi hem engel hem fren. |
| 15 | Kapanış Servisi | Beş malzemeli tarif, bütün istasyonlar, yağ ve kedi. Bitince usta önlüğünü veriyor. |

---

## Bölüm tasarlarken

1. Önce **fikri** tek cümleyle yaz (tablodaki "Öğrettiği fikir").
2. Haritayı olabildiğince **küçük** çiz. Fikre hizmet etmeyen her kareyi sil.
3. **Çözücüyle dene:** Bölüm çözülebiliyor mu, en kısa çözüm kaç hamle? Bu sayı "ustanın hamlesi" olur.
   1-5. bölümler bir Python çözücüyle denendi; çözücüyü depoya ekleyip CI'da her bölümü otomatik
   denetlemek önerisi [KARARLAR.md](KARARLAR.md)'de (K6).
4. **Arkadaşına oynat**, hiçbir şey söyleme, nerede takıldığını not al.
5. Bölüm bir öncekinden kolay geliyorsa sırasını değiştir.
