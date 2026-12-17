# Sunum videosu: konuşma metni

Ödev belgesindeki şartlar:

- Videoda iki grup üyesi de bulunur.
- Her üye projedeki görevini ve ürettiklerini kendisi anlatır.
- Şu konulara mutlaka değinilir: kısa özet, tasarım süreci, mekanikler, kısa oynanış, seviye ve görev
  tasarımı, scriptler.
- **Scriptler gösterilip açıklanmazsa proje notu %50 eksik verilir.** Kodun oyunda nerede ve nasıl
  çalıştığı anlatılmalıdır.

## Ekip ve görev dağılımı

| | Ayşegül Avcı | Aylin Öztürk |
| --- | --- | --- |
| Projedeki görevi | Oyun kuralları ve bölüm tasarımı | Ekranlar, görsel tasarım, ses ve efektler |
| Ürettikleri | `Cekirdek/` klasörü: `Bolum.cs` (itme, hamur, fırın, istasyonlar, kedi, geri alma), `Izgara.cs`, `Bolumler.cs` (yıldız hesabı), `Siparisler.cs` (müşteriler, sabır, bahşiş, dükkân), `Ilerleme.cs`, `Gunluk.cs` (Günün Pizzası); `Oyun/Kok.cs` (açılış ve ana döngü); 100 bölümün haritaları (`bolumler.json`); kuralların testleri (`araclar/unity/CekirdekTest`) | `Ekranlar/` klasörü: `AnaMenu.cs`, `BolumSecme.cs`, `OyunEkrani.cs` (duraklatma ve bölüm sonu menüleri), `AyarlarEkrani.cs`, `SiparisTahtasi.cs`, `DukkanEkrani.cs`, `Duzenleyici.cs`; `Arayuz/` klasörü (`Tuval.cs`, `Dugme.cs`, `Tema.cs`); çizimler; `Oyun/Ses.cs` (sesler ve müzik); `Efektler/` (`Instantiate` ve `Destroy` ile un bulutu, kıvılcım, süzülen yazı) |
| Videoda anlattığı bölümler | 3. Mekanikler, 5. Seviye ve görev tasarımı, 6a-b ve 6f'nin ilk iki maddesi | 2. Tasarım süreci, 4. Kısa oynanış, 6c-e ve 6f'nin son maddesi |

GDD'yi (Kısa Sınav 1) ikiniz birlikte yazdınız; giriş ve kapanışı da birlikte yaparsınız. İkinizin anlattığı
süreler yaklaşık eşit: Ayşegül 6-7 dakika, Aylin 6-7 dakika.

Öğrenci numaraları bu metinde ve GitHub'da yok. Bilgisayardaki `belgeler/ogrenci-numaralari.md`
dosyasında duruyorlar; o dosya Git'e eklenmez. Videonun açılışında oradan söyleyin ve ilk karede yazılı
gösterin. **itch.io sayfasına yazılmaz**, jam kuralı öğrenci numarası istemiyor.

Ders hocası sunumda kodla ilgili soru sorabilir. Her biriniz kendine yazılan dosyaları açıp birkaç fonksiyonu
anlatabilecek kadar tanıyın; sunumdan önce birlikte bir kez üstünden geçin.

## Metin hakkında

- **Okuma şekli:** metni okumak yerine kendi cümlelerinizle söylemeniz daha doğal olur.
- **Süre:** toplam 12-15 dakika yeterli.

**Kayıt için ipuçları:**

- Ekran kaydı için Windows'ta **Win + Alt + R** (Xbox Game Bar), OBS ya da Teams/Zoom kaydı kullanılabilir.
  Konuşan kişinin kamerası köşede görünürse "ikimiz de videodayız" şartı açıkça karşılanır.
- Oyunu https://avciaysegul.github.io/pizza-oyunu/unity/ adresinden ya da itch.io sayfasından oynayın.
- Kodu Unity'de ya da Visual Studio / VS Code'da açın. Yazı büyük olsun (Ctrl + fare tekeri).
- Bir bölümü baştan sona oynamadan önce kısa bir prova yapın; ilk bölümler 1-2 dakikada biter.

---

## 1. Giriş ve kısa özet (yaklaşık 1 dakika) — ikiniz birlikte

**Ekranda:** oyunun ana menüsü (dükkânın önü).

**Ekranın ilk karesinde yazılı:** oyunun adı, ikinizin adı ve öğrenci numaranız (`belgeler/ogrenci-numaralari.md`).

> **Ayşegül:** Merhaba, ben Ayşegül Avcı, öğrenci numaram [numaran].
>
> **Aylin:** Ben de Aylin Öztürk, öğrenci numaram [numaran]. Oyun Programlama dersi için
> **Taş Fırın Pizzacısı**'nı yaptık.
>
> **Ayşegül:**
>
> Taş Fırın Pizzacısı bir itme bulmacası. Küçük bir aşçıyı mutfakta kare kare yürütüyoruz. Malzemeleri
> hamura itiyoruz, tarif tamamlanınca hamuru taş fırına götürüyoruz. Malzemeleri yalnızca itebiliyoruz,
> çekemiyoruz. Bu yüzden her hamleyi düşünerek yapmak gerekiyor. Oyun Unity 6 ile, C# dilinde yazıldı,
> 2D ve tarayıcıda oynanıyor.

> **Ayşegül:** Projede ben oyunun kurallarını ve bölümleri yaptım: aşçının yürümesi ve itmesi, hamur,
> fırın, istasyonlar, kedi, geri alma, yıldız hesabı, sipariş tahtasının kuralları ve 100 bölümün
> haritaları. Oyunun açılışını ve ana döngüsünü de ben yazdım.
>
> **Aylin:** Ben de oyunun ekranlarını ve görünüşünü yaptım: ana menü, bölüm kitabı, oyun ekranı,
> duraklatma ve bölüm sonu menüleri, ayarlar, dükkân ve düzenleyici. Çizimler, sesler, müzik ve
> efektler de bendeydi.

## 2. Tasarım süreci (yaklaşık 2 dakika) — Aylin

**Ekranda:** `belgeler/TASARIM.md` (GDD), sonra bölüm kitabı.

> Kısa Sınav 1'de bir oyun tasarım belgesi yazdık. Üç oyundan ilham aldık:
>
> - **Sokoban:** yalnızca itebilme kuralı.
> - **Baba Is You:** tek ekranlık bölümler ve geri alma.
> - **Overcooked:** mutfak teması ve malzemeyi değiştiren istasyonlar.
>
> Bizim farkımız şu: itilen şeyler soyut kutular değil, malzemeler. Peyniri rendeye itince rendelenmiş
> peynire dönüşüyor. Yani bir bölümü çözmek pizzayı adım adım yapmak demek.
>
> GDD'de 3 mutfakta 15 bölüm planlamıştık. İlk sürümü GDD'de yazdığımız gibi Godot ile yaptık. Ödev Unity
> istediği için oyunun kurallarını, verilerini ve çizimlerini Unity'ye, C#'a taşıdık. GDD'deki temel fikre
> sadık kaldık: tarif kartı, itme, rende, bıçak, çöp kutusu, yağlı zemin, kedi ve 1-3 yıldız. Sonra oyunu
> büyüttük: 14 mutfakta 100 bölüm oldu, sipariş tahtası ve dükkân eklendi.
>
> Tasarlarken oyuncuyu düşündük:
>
> - Süre baskısı yok.
> - Her hamle geri alınabiliyor.
> - Takılan oyuncu ipucu alabiliyor.
> - Telefonda da parmakla oynanıyor.
> - "Az hareket" ve "Sade zemin" gibi erişilebilirlik ayarları var.

## 3. Mekanikler (yaklaşık 2 dakika) — Ayşegül

**Ekranda:** her mekaniği gösteren birer bölüm ya da mutfak tanıtım kartları.

> Oyunda tek bir mekanik yok; mutfaklar ilerledikçe yenileri ekleniyor:
>
> - **Yürüme ve itme:** aşçı malzemeye yürüyünce onu bir kare iter, çekemez.
> - **Hamur ve tarif:** tarifteki malzemeler hamura itilir. Tarifte olmayan ya da ikinci kez gelen malzeme
>   pizzayı bozar.
> - **Fırın:** yalnızca tarifi tamamlanmış hamur fırına girer; girince bölüm biter.
> - **İstasyonlar:** rende, bıçak, soyacak, tava, ızgara ve havan uygun malzemeyi işler. Örneğin peynir
>   rendelenir, mantar dilimlenir.
> - **Çöp kutusu:** yanlış malzeme buraya itilip yok edilir.
> - **Yağlı zemin:** üstüne itilen malzeme bir şeye çarpana kadar kayar.
> - **Kedi:** yolunda gidip gelir, aşçının ve malzemelerin önünü keser.
>
> Bunların yanında Günün Pizzası, sipariş tahtası, dükkân ve kendi mutfağını kurma bölümü var.

## 4. Kısa oynanış (yaklaşık 2-3 dakika) — Aylin

**Ekranda:** canlı oyun. Ödevin istediği menüleri ve sesleri sırayla gösterin.

1. **Oyun başlamadan önceki menü:** ana menü (dükkânın önü). Kapıya gelince **Oyuna başla**, **Siparişler**
   ve **Ayarlar** düğmeleri çıkar.
2. **Oyuna başla** → bölüm kitabı → bölüm 1. Tarif kartını gösterip oyunun amacını söyleyin: "Tariftekileri
   hamura it, hamuru fırına götür."
3. Birkaç hamle yapın. **Z** ile geri alın; **H** ile ipucu alın.
4. **Esc** ile **duraklatma menüsünü** açın ve kapatın (oyun durdurulduğunda açılan menü).
5. Bölümü bitirin. **Bölüm sonu menüsünde** pişen pizza, yıldızlar ve hamle sayısı görünür (oyun bitince
   açılan menü). Puanlamayı anlatın: "En kısa çözüm kadar hamle 3 yıldız; biraz fazlası 2, daha fazlası
   1 yıldız."
6. Kısaca: rende ya da bıçaklı bir bölüm, sipariş tahtası (müşterilerin sabrı ve bahşiş), Ayarlar
   (müzik ve efekt düzeyi).
7. Sesleri gösterin: adım, itme, hamura düşme, fırın sesi, arka plandaki müzik, kediye tıklayınca miyav.

> Oyun 100 bölüm sürdüğü için ödevdeki en az 10 dakikalık oynanış şartını rahatça karşılıyor. 100. bölüm
> çözülünce "Bütün bölümler bitti!" yazısıyla oyun tamamlanıyor.

## 5. Seviye ve görev tasarımı (yaklaşık 2 dakika) — Ayşegül

**Ekranda:** `belgeler/TASARIM.md`'deki mutfak tablosu ve "Bölümlerin Fikirleri" tablosu, sonra
`Assets/Resources/Veri/bolumler.json`.

> Her bölüm tek bir fikri öğretiyor ya da sınıyor. Örnekler:
>
> - **Bölüm 1:** sırayla dört malzemeyi itmeyi öğretir.
> - **Bölüm 2:** bir şeyi başka yöne itmek için etrafından dolaşmayı öğretir.
> - **Bölüm 4:** dar koridorda hamuru erken itersen arkasına geçemeyeceğini öğretir.
>
> Her yeni mutfak bir tanıtım kartıyla yeni mekaniği gösteriyor. Sonraki bölümler o mekaniği öncekilerle
> birleştiriyor. 100. bölüme kadar en kısa çözüm yavaş yavaş uzuyor, yani zorluk artıyor.
>
> Bölümler kodun içinde değil, `bolumler.json` dosyasında. Her bölüm harfli bir harita olarak yazılı: duvar,
> aşçı, hamur, fırın, malzemeler ve istasyonlar. Bölümün adı, tarifi ve en kısa çözümü de orada.
>
> Görevler:
>
> - **Yıldız:** bölümü en az hamleyle bitirmek.
> - **Sipariş tahtası:** müşterinin istediği pizzayı hamle sınırını aşmadan teslim etmek.
> - **Günün Pizzası:** her gün herkese aynı bölüm.
> - **Başarımlar:** 13 başarım.

## 6. Scriptler (yaklaşık 4 dakika) — a, b: Ayşegül; c, d, e: Aylin

**Bu bölüm notun yarısını etkiliyor.** Her dosyayı açıp ilgili satırı gösterin ve oyunda nerede çalıştığını
söyleyin. Oyunda 39 C# dosyası var. Ödev en az 3 farklı script istiyor; aşağıdakiler en önemlileri.

### a) `Assets/Scripts/Oyun/Kok.cs`: oyunun açılışı ve ana döngüsü — Ayşegül

- **`Baslat()`:** sahnede elle konmuş nesne yok. Bu fonksiyon `RuntimeInitializeOnLoadMethod` ile oyun
  açılınca kendiliğinden çalışır ve kamerayı, tuvali ve sesi kurar.
- **`Update()`:** her karede girdiyi (klavye, fare, dokunma) o anki ekrana dağıtır, ekranı ilerletir ve
  çizer.
- **`EkranaGit()`:** ana menü, bölüm kitabı, oyun ve ayarlar arasında geçişi yapar.

> "Oyun açılınca ilk çalışan kod bu. Ekranlar arası bütün geçişler buradan geçiyor."

### b) `Assets/Scripts/Cekirdek/Bolum.cs`: oyunun kuralları — Ayşegül

- Dosyanın başındaki yorumda bütün kurallar yazılı; bunu gösterin.
- **`HamleYap(yon)`:** bir hamleyi işler ve sonucu döndürür: yürüdü, malzeme itti, hamura ekledi, pizza
  bozuldu, işlendi, çöpe atıldı, kaydı ya da pişti.
- **`GeriAl()`:** son hamleyi geri alır.
- Bu dosya Unity'ye bağlı değil. Bu yüzden kuralları Unity açmadan test edebiliyoruz:
  `dotnet run --project araclar/unity/CekirdekTest`.

> "Ok tuşuna basınca kuralları bu fonksiyon işliyor."

### c) `Assets/Scripts/Ekranlar/OyunEkrani.cs`: oyun ekranı ve menüleri — Aylin

- **`HamleYap(Kare yon)`** (yaklaşık 270. satır): `Bolum.HamleYap`'ın sonucuna göre ses çalar ve efekt
  çıkarır. `switch (sonuc)` bloğunu gösterin: `Sonuc.HamuraEkledi`'de `Ses.Cal("hamur")` ve
  `Efektler.UnBulutu(...)`, `Sonuc.Pisti`'de fırın sesi ve kıvılcım.
- **`Duraklat()` ve `Devam()`:** Esc'ye basınca açılan duraklatma menüsü.
- **Bölüm sonu penceresi** (yaklaşık 536. satır): yıldızlar, hamle sayısı, "Sonraki bölüm" ve "Tekrar oyna";
  son bölümde "Bütün bölümler bitti!".

### d) `Assets/Scripts/Efektler/Efektler.cs` ve `UnBulutu.cs`: obje yaratma ve yok etme — Aylin

Ödevin istediği obje yaratma ve yok etme burada.

- **`Efektler.Yarat()`:** `Resources/Efektler`'deki kalıptan (prefab) **`Object.Instantiate`** ile yeni bir
  nesne yaratır.
- **`UnBulutu.Update()`:** süre dolunca nesne kendini **`Destroy(gameObject)`** ile yok eder. Kıvılcım
  (`Kivilcim.cs`) ve süzülen yazı (`YuzenYazi.cs`) da aynı şekilde çalışır.
- **`Efektler.HepsiniYokEt()`:** ekran değişince kalan efektleri yok eder.

> "Malzeme hamura düşünce un bulutu yaratılıyor, yarım saniyeden kısa bir süre sonra yok ediliyor."

Bunu oyunda bir malzemeyi hamura iterek gösterin. Oyunun kurallarında da yok etme var: çöp kutusuna itilen
malzeme bölümden silinir.

### e) `Assets/Scripts/Oyun/Ses.cs`: ses efektleri ve müzik — Aylin

- **`Cal(ad)`:** `Resources/Sesler`'deki efekt sesini çalar.
- **`MuzigiBaslat()`:** arka plan müziğini başlatır. Tarayıcıda müzik küçük bir JavaScript eklentisiyle
  (`Assets/Plugins/WebGL`) çalınır.
- **`Ortam()`:** mutfaktaki fırın çıtırtısını açar ya da kapatır.
- Ses düzeyleri Ayarlar ekranındaki kaydırıcılardan gelir.

### f) İsteğe bağlı, zaman kalırsa

- **`Assets/Scripts/Cekirdek/Siparisler.cs`** (Ayşegül): müşterilerin sabrı ve bahşiş hesabı.
- **`Assets/Scripts/Cekirdek/Bolumler.cs`** (Ayşegül): **`Yildiz()`** puanlamayı hesaplar.
- **`Assets/Scripts/Arayuz/Tuval.cs`** (Aylin): ekranlar koddan çiziliyor. Daire, dikdörtgen ve kenarı
  yumuşatılmış şekiller burada.

## 7. Kapanış (yaklaşık 30 saniye) — ikiniz

> **Aylin:** Oyun itch.io'da ve tarayıcıda oynanabiliyor. Hazır kaynak olarak yalnızca CC0 lisanslı sesler ve müzik ile
> açık lisanslı iki yazı tipi kullandık. Kaynakları itch.io sayfasında yazdık.
>
> **Ayşegül:** Çizimler, bölümler ve kodların hepsi bizim. İzlediğiniz için teşekkürler.

---

## Teslimden önce son kontrol

- [ ] itch.io sayfası **Public**, oyun gizli pencerede açılıyor (`belgeler/ITCH.md`).
- [ ] Sayfa açıklamasında iki üyenin adı, kısa açıklama, kontroller ve **Kaynaklar / Credits** var.
- [ ] Sayfada öğrenci numarası yok.
- [ ] Proje jam sayfasından **Submit your project** ile gönderildi.
- [ ] Videoda ikiniz de görünüyor ve konuşuyorsunuz. Her biriniz kendi payını anlatıyor.
- [ ] Videonun başında adlarınız ve öğrenci numaralarınız var.
- [ ] Videoda özet, tasarım süreci, mekanikler, oynanış, seviye tasarımı ve **scriptler** var.
- [ ] Videoda duraklatma menüsü, bölüm sonu menüsü, `Instantiate`/`Destroy` ve sesler gösterildi.
- [ ] Video ve itch.io bağlantısı ders sistemine **20 Aralık 2026, 23:59**'dan önce yüklendi.
