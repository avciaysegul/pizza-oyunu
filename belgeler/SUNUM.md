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
| Videoda anlattığı | Her başlıkta bir kısım: ilham ve GDD, temel mekanikler, ilk bölümün oynanışı ve menüler, bölümlerin fikirleri, `Kok.cs`, `Bolum.cs`, `Bolumler.cs`, `Siparisler.cs` | Her başlıkta bir kısım: Unity'ye geçiş ve oyuncu odaklı tasarım, ileri mekanikler, istasyonlar, sipariş tahtası, ayarlar ve sesler, bölüm verisi ve görevler, `OyunEkrani.cs`, `Efektler.cs`, `Ses.cs`, `Tuval.cs` |

Hocanın videoda istediği **her başlıkta ikiniz de konuşuyorsunuz**: önce biri, sonra öbürü. Böylece her
konuda ikinizin de payı görünür. GDD'yi (Kısa Sınav 1) ikiniz birlikte yazdınız. İkinizin anlattığı süreler
yaklaşık eşit: kişi başı 6-7 dakika.

Öğrenci numaraları bu metinde ve GitHub'da yok. Bilgisayardaki `belgeler/ogrenci-numaralari.md`
dosyasında duruyorlar; o dosya Git'e eklenmez. Videonun açılışında oradan söyleyin ve ilk karede yazılı
gösterin. **itch.io sayfasına yazılmaz**, jam kuralı öğrenci numarası istemiyor.

Ders hocası sunumda kodla ilgili soru sorabilir. Her biriniz kendine yazılan dosyaları açıp birkaç fonksiyonu
anlatabilecek kadar tanıyın; sunumdan önce birlikte bir kez üstünden geçin.

## Metin hakkında

- **Okuma şekli:** metin sunumdaki gibi konuşma dilinde yazıldı. Ezberlemenize gerek yok; birkaç kez okuyup
  kendi sözlerinizle söylemeniz daha doğal olur.
- **Süre:** toplam 12-15 dakika yeterli.

**Kayıt için ipuçları:**

- Ekran kaydı için Windows'ta **Win + Alt + R** (Xbox Game Bar), OBS ya da Teams/Zoom kaydı kullanılabilir.
  Konuşan kişinin kamerası köşede görünürse "ikimiz de videodayız" şartı açıkça karşılanır.
- Oyunu https://avciaysegul.github.io/pizza-oyunu/unity/ adresinden ya da itch.io sayfasından oynayın.
- Kodu Unity'de ya da Visual Studio / VS Code'da açın. Yazı büyük olsun (Ctrl + fare tekeri).
- Bir bölümü baştan sona oynamadan önce kısa bir prova yapın; ilk bölümler 1-2 dakikada biter.

---

# Konuşma metni

Aşağıdaki her şey, videoda sırayla söyleyeceğiniz cümleler. Köşeli ve eğik yazılar *(Ekranda: ...)*
söylenmez; o sırada ekranda ne olacağını gösterir. Her başlıkta ikiniz de konuşuyorsunuz.

## 1. Giriş ve kısa özet (yaklaşık 1 dakika)

*(Ekranda: ilk karede oyunun adı, ikinizin adı ve öğrenci numaranız yazılı. Sonra oyunun ana menüsü,
dükkânın önü.)*

**Ayşegül:** Merhaba hocam, ben Ayşegül Avcı, öğrenci numaram [numaran].

**Aylin:** Ben de Aylin Öztürk, öğrenci numaram [numaran]. Bugün size Oyun Programlama dersi için
yaptığımız oyunu, Taş Fırın Pizzacısı'nı anlatacağız.

**Ayşegül:** Taş Fırın Pizzacısı bir itme bulmacası. Ekranda gördüğünüz küçük aşçıyı mutfakta kare kare
yürütüyoruz. Amacımız malzemeleri hamurun üstüne itmek, tarif tamamlanınca da hamuru taş fırına
götürmek. Ama malzemeleri yalnızca itebiliyoruz, çekemiyoruz. O yüzden her hamleyi düşünerek yapmak
gerekiyor.

**Aylin:** Oyunu Unity 6 ile, C# dilinde yazdık. 2D bir oyun ve tarayıcıda oynanıyor, itch.io'da da
yayında. Klavyeyle, fareyle ve telefonda parmakla oynanabiliyor.

**Ayşegül:** Görev dağılımımızdan kısaca bahsedeyim. Ben oyunun kurallarını ve bölümleri yaptım: aşçının
yürümesi ve itmesi, hamur, fırın, istasyonlar, kedi, geri alma, yıldız hesabı, sipariş tahtasının
kuralları ve 100 bölümün haritaları. Oyunun açılışını ve ana döngüsünü de ben yazdım.

**Aylin:** Ben de oyunun ekranlarını ve görünüşünü yaptım: ana menü, bölüm kitabı, oyun ekranı,
duraklatma ve bölüm sonu menüleri, ayarlar, dükkân ve bölüm düzenleyici. Çizimler, sesler, müzik ve
efektler de bendeydi.

## 2. Tasarım süreci (yaklaşık 2 dakika)

*(Ekranda: `belgeler/TASARIM.md`, yani GDD.)*

**Ayşegül:** Tasarım sürecimiz Kısa Sınav 1'de yazdığımız oyun tasarım belgesiyle başladı. Üç oyundan
ilham aldık. Sokoban'dan yalnızca itebilme kuralını aldık. Baba Is You'dan tek ekranlık bölümleri ve her
hamlenin geri alınabilmesini aldık. Overcooked'tan da mutfak temasını ve malzemeyi değiştiren
istasyonları aldık.

**Ayşegül:** Bizim oyunu farklı yapan şey şu: itilen şeyler soyut kutular değil, gerçek malzemeler.
Mesela peyniri rendeye itince rendelenmiş peynire dönüşüyor. Yani bir bölümü çözmek aslında bir pizzayı
adım adım yapmak demek. GDD'de başlangıçta üç mutfakta 15 bölüm planlamıştık.

*(Ekranda: oyunun bölüm kitabı.)*

**Aylin:** İlk sürümü GDD'de yazdığımız gibi Godot ile yaptık. Ödev Unity istediği için oyunun
kurallarını, verilerini ve çizimlerini Unity'ye, C#'a taşıdık. Taşırken GDD'deki temel fikre sadık
kaldık: tarif kartı, itme, rende, bıçak, çöp kutusu, yağlı zemin, kedi ve 1-3 yıldız hepsi duruyor. Sonra
oyunu büyüttük: 14 mutfakta 100 bölüm oldu, sipariş tahtası ve dükkân eklendi.

**Aylin:** Tasarlarken hep oyuncuyu düşündük. Süre baskısı yok, oyuncu istediği kadar düşünebiliyor.
Her hamle geri alınabiliyor, takılan oyuncu ipucu alabiliyor. Telefonda da parmakla rahatça oynanıyor.
Ayarlarda "Az hareket" ve "Sade zemin" gibi erişilebilirlik seçenekleri de koyduk.

## 3. Mekanikler (yaklaşık 2 dakika)

*(Ekranda: ilk mutfaktan bir bölüm.)*

**Ayşegül:** Oyunumuzda tek bir mekanik yok, mutfaklar ilerledikçe yenileri ekleniyor. Önce temel
kurallardan bahsedeyim. Aşçı bir malzemeye doğru yürüyünce onu bir kare ileri itiyor, ama geri
çekemiyor. Tarifteki malzemeler hamura itiliyor. Tarifte olmayan ya da ikinci kez gelen bir malzeme
hamura düşerse pizza bozuluyor. Fırına da yalnızca tarifi tamamlanmış hamur girebiliyor; hamur fırına
girince bölüm bitiyor.

*(Ekranda: mutfak tanıtım kartları ya da istasyonlu bir bölüm.)*

**Aylin:** Sonraki mutfaklarda bunlara yeni mekanikler ekleniyor. Rende, bıçak, soyacak, tava, ızgara ve
havan gibi istasyonlar uygun malzemeyi işliyor; mesela peynir rendeleniyor, mantar dilimleniyor. Çöp
kutusuna yanlış malzemeyi itip yok edebiliyoruz. Yağlı zemine itilen malzeme bir şeye çarpana kadar
kayıyor. Bir de kedimiz var: kendi yolunda gidip geliyor ve aşçının önünü kesiyor.

**Aylin:** Bunların yanında oyunda her gün herkese aynı bölümü veren Günün Pizzası, sipariş tahtası,
dükkân ve kendi mutfağını kurabildiğin bir bölüm düzenleyici de var.

## 4. Kısa oynanış (yaklaşık 3 dakika)

*(Ekranda: canlı oyun. Önce Ayşegül oynar ve anlatır.)*

**Ayşegül:** Şimdi oyunu oynayarak gösterelim. Oyun açılınca ilk bu ekran karşımıza çıkıyor, dükkânın
önü. Bu bizim oyun başlamadan önceki menümüz. Kapıya gelince Oyuna başla, Siparişler ve Ayarlar
düğmeleri çıkıyor.

*(Ekranda: Oyuna başla → bölüm kitabı → bölüm 1.)*

**Ayşegül:** Oyuna başla'ya basınca bölüm kitabı açılıyor. Birinci bölümü açıyorum. Ekrandaki tarif
kartını görüyorsunuz; bu bölümde sos, peynir, zeytin ve mısır gerekiyor. Oyuncunun amacı bu
malzemeleri hamura itip hamuru fırına götürmek.

*(Ekranda: birkaç hamle, Z ile geri alma, H ile ipucu.)*

**Ayşegül:** Ok tuşlarıyla yürüyorum ve malzemeyi itiyorum. Yanlış bir hamle yaparsam Z ile geri
alabiliyorum. Takılırsam H tuşu bana sıradaki hamleyi gösteriyor.

*(Ekranda: Esc ile duraklatma menüsü.)*

**Ayşegül:** Esc'ye basınca oyun duruyor ve duraklatma menüsü açılıyor. Buradan devam edebiliyor, bölümü
baştan başlatabiliyor, en kısa çözümü izleyebiliyor ya da bölüm kitabına dönebiliyoruz.

*(Ekranda: bölüm bitirilir, bölüm sonu menüsü.)*

**Ayşegül:** Bölümü bitirince pizza pişiyor ve bölüm sonu menüsü açılıyor. Burada puanlamayı
görüyorsunuz: hamle sayısına göre 1'den 3'e kadar yıldız veriliyor. En kısa çözüm kadar hamleyle
bitirirsek 3 yıldız, biraz fazlasıyla 2 yıldız, daha fazlasıyla 1 yıldız alıyoruz. Buradan sonraki
bölüme geçebiliyor ya da bölümü tekrar oynayabiliyoruz.

*(Ekranda: rende ya da bıçaklı bir bölüm. Artık Aylin oynar ve anlatır.)*

**Aylin:** Ben de ileriki bölümlerden birini göstereyim. Burada bir rende var. Peyniri rendeye itince
rendelenmiş peynire dönüşüyor, sonra onu hamura itiyorum.

*(Ekranda: sipariş tahtası, sonra Ayarlar.)*

**Aylin:** Bu ekran sipariş tahtası. Kapıya müşteriler geliyor ve her biri bir hamle sınırıyla pizza
istiyor. Sınırı aşmadan teslim edersek bahşiş bırakıyorlar, beklerlerse sabırları azalıyor. Ayarlar
ekranında da müzik ve efekt seslerini ayrı ayrı ayarlayabiliyor, dili Türkçe ya da İngilizce
seçebiliyoruz.

*(Ekranda: hamleler ve kediye tıklama.)*

**Aylin:** Oyunda ses efektleri ve müzik de var. Arkada müzik çalıyor. Her adımda, itmede, malzeme
hamura düştüğünde ve pizza fırına girdiğinde ayrı bir ses duyuyorsunuz. Kediye tıklayınca da miyavlıyor.

**Aylin:** Oyunda 100 bölüm olduğu için ödevdeki en az 10 dakikalık oynanış şartını rahatça
karşılıyoruz. 100. bölüm çözülünce de "Bütün bölümler bitti!" yazısıyla oyun tamamlanıyor.

## 5. Seviye ve görev tasarımı (yaklaşık 2 dakika)

*(Ekranda: `belgeler/TASARIM.md`'deki mutfak tablosu ve "Bölümlerin Fikirleri" tablosu.)*

**Ayşegül:** Seviye tasarımında her bölümün tek bir fikri öğretmesini ya da sınamasını istedik. Mesela
birinci bölüm sırayla dört malzemeyi itmeyi öğretiyor. İkinci bölüm bir şeyi başka yöne itmek için
etrafından dolaşmayı öğretiyor. Dördüncü bölümde dar bir koridor var: hamuru erken itersen arkasına
geçemiyorsun, yani önce malzemeleri, sonra hamuru düşünmek gerekiyor.

**Ayşegül:** Her yeni mutfak bir tanıtım kartıyla yeni mekaniği gösteriyor, sonraki bölümler o mekaniği
öncekilerle birleştiriyor. 100. bölüme kadar en kısa çözüm yavaş yavaş uzuyor; böylece zorluk adım adım
artıyor.

*(Ekranda: `Assets/Resources/Veri/bolumler.json`, birinci bölümün kaydı.)*

**Aylin:** Bölümleri kodun içine yazmadık, `bolumler.json` adlı bir veri dosyasında tutuyoruz. Ekranda
birinci bölümü görüyorsunuz. Her bölüm harflerden oluşan bir harita olarak yazılı: diyez işareti duvar,
@ işareti aşçı, D hamur, F fırın, diğer harfler de malzemeler. Bölümün adı, tarifi ve en kısa çözümü de
burada duruyor.

**Aylin:** Oyunda oyuncuya verdiğimiz görevler de şunlar: bölümü en az hamleyle bitirip üç yıldız almak,
sipariş tahtasında müşterinin istediği pizzayı hamle sınırını aşmadan teslim etmek, her gün Günün
Pizzası'nı çözmek ve 13 başarımı toplamak.

## 6. Scriptler (yaklaşık 4 dakika)

*(Ekranda: kod düzenleyicisi. Dosyalar sırayla açılır, yazı büyük.)*

**Ayşegül:** Şimdi scriptlerimize geçelim. Projede 39 C# dosyası var; en önemlilerini göstereceğiz.

*(Ekranda: `Assets/Scripts/Oyun/Kok.cs`, `Baslat()` fonksiyonu.)*

**Ayşegül:** İlk dosyamız `Kok.cs`. Oyun açılınca ilk çalışan kod bu. Sahneye elle hiçbir nesne
koymadık; bu `Baslat` fonksiyonu, üstündeki `RuntimeInitializeOnLoadMethod` sayesinde oyun açılınca
kendiliğinden çalışıyor ve kamerayı, ekranı ve sesi kuruyor.

*(Ekranda: aynı dosyada `Update()`.)*

**Ayşegül:** `Update` fonksiyonu her karede çalışıyor. Klavyeden, fareden ya da dokunmadan gelen girdiyi
o anki ekrana iletiyor, ekranı ilerletiyor ve çiziyor. `EkranaGit` fonksiyonu da ana menü, bölüm
kitabı, oyun ve ayarlar arasında geçişi yapıyor.

*(Ekranda: `Assets/Scripts/Cekirdek/Bolum.cs`, dosyanın başındaki kurallar yorumu, sonra `HamleYap`.)*

**Ayşegül:** İkinci dosyamız `Bolum.cs`, oyunun bütün kuralları burada. Dosyanın başında kuralları
yorum olarak yazdık. Ok tuşuna basınca `HamleYap` fonksiyonu çalışıyor: aşçının gideceği kareye bakıyor;
orada duvar varsa hamle geçersiz, malzeme varsa onu itiyor, hamura düşüyorsa tarife bakıyor. Sonuç
olarak "yürüdü", "malzeme itti", "hamura ekledi", "pizza bozuldu" ya da "pişti" gibi bir değer
döndürüyor. `GeriAl` fonksiyonu da son hamleyi geri alıyor. Bu dosya Unity'den bağımsız olduğu için
kuralları Unity açmadan test edebiliyoruz.

*(Ekranda: `Assets/Scripts/Cekirdek/Bolumler.cs`, `Yildiz()`.)*

**Ayşegül:** Puanlamayı da `Bolumler.cs` içindeki `Yildiz` fonksiyonu yapıyor. Oyuncunun hamle sayısını
bölümün en kısa çözümüyle karşılaştırıp 1, 2 ya da 3 yıldız veriyor.

*(Ekranda: `Assets/Scripts/Cekirdek/Siparisler.cs`.)*

**Ayşegül:** `Siparisler.cs` de sipariş tahtasını yönetiyor: hangi müşterinin geleceğini, sabrının ne
kadar süreceğini ve ne kadar bahşiş bırakacağını hesaplıyor.

*(Ekranda: `Assets/Scripts/Ekranlar/OyunEkrani.cs`, yaklaşık 270. satırdaki `HamleYap` ve
`switch (sonuc)` bloğu.)*

**Aylin:** Ben de ekran tarafındaki kodları anlatayım. `OyunEkrani.cs` oyunu oynadığımız ekran. Buradaki
`HamleYap` fonksiyonu, Ayşegül'ün anlattığı kurallardan gelen sonuca göre ne olacağına karar veriyor.
Mesela sonuç "hamura ekledi" ise hamur sesini çalıyor ve un bulutu efekti çıkarıyor; "pişti" ise fırın
sesini çalıyor ve kıvılcım çıkarıyor.

*(Ekranda: aynı dosyada `Duraklat()` ve bölüm sonu penceresi, yaklaşık 536. satır.)*

**Aylin:** Ödevde istenen menüler de bu dosyada. `Duraklat` fonksiyonu Esc'ye basınca duraklatma
menüsünü açıyor, `Devam` onu kapatıyor. Bölüm bitince açılan pencerede de yıldızları, hamle sayısını,
"Sonraki bölüm" ve "Tekrar oyna" düğmelerini gösteriyoruz; son bölümde "Bütün bölümler bitti!" yazıyor.

*(Ekranda: `Assets/Scripts/Efektler/Efektler.cs`, `Yarat()` fonksiyonu.)*

**Aylin:** Ödevde istenen obje yaratma ve yok etmeyi efektlerde kullandık. `Efektler.cs` içindeki
`Yarat` fonksiyonu, hazırladığımız kalıplardan yani prefab'lardan `Instantiate` ile yeni bir nesne
yaratıyor.

*(Ekranda: `Assets/Scripts/Efektler/UnBulutu.cs`, `Destroy(gameObject)` satırı. Sonra oyunda bir
malzemeyi hamura iterek un bulutunu göstermek.)*

**Aylin:** Yaratılan un bulutu, `UnBulutu.cs` içinde her karede biraz büyüyüp soluyor; süresi dolunca
da kendini `Destroy` ile yok ediyor. Oyunda görüyorsunuz: malzeme hamura düşünce un bulutu çıkıyor ve
kısa bir süre sonra kayboluyor. Fırın kıvılcımı ve dükkânda harcanan bahşişin süzülen yazısı da aynı
şekilde çalışıyor. Oyunun kurallarında da yok etme var: çöp kutusuna itilen malzeme bölümden siliniyor.

*(Ekranda: `Assets/Scripts/Oyun/Ses.cs`, `Cal()` ve `MuzigiBaslat()`.)*

**Aylin:** Sesleri `Ses.cs` yönetiyor. `Cal` fonksiyonu adı verilen efekt sesini çalıyor; az önce
gördüğümüz hamur ve fırın sesleri buradan geliyor. `MuzigiBaslat` arka plan müziğini başlatıyor.
`Ortam` fonksiyonu da mutfaktaki fırın çıtırtısını açıp kapatıyor. Ses düzeylerini Ayarlar'daki
kaydırıcılardan alıyor.

*(Ekranda: `Assets/Scripts/Arayuz/Tuval.cs`.)*

**Aylin:** Son olarak `Tuval.cs`. Oyunun ekranlarını koddan çiziyoruz; daireler, dikdörtgenler ve
düğmeler bu dosyadaki fonksiyonlarla çiziliyor.

## 7. Kapanış (yaklaşık 30 saniye)

*(Ekranda: oyunun ana menüsü ya da itch.io sayfası.)*

**Aylin:** Oyunumuz itch.io'da yayında ve tarayıcıdan oynanabiliyor. Hazır kaynak olarak yalnızca CC0
lisanslı sesler, müzik ve açık lisanslı iki yazı tipi kullandık; hepsini itch.io sayfamızdaki
Kaynaklar bölümüne yazdık.

**Ayşegül:** Oyunun tasarımını, bölümlerini ve mekaniklerini biz tasarladık. Bizi dinlediğiniz için
teşekkür ederiz.

**Aylin:** Teşekkürler.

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
