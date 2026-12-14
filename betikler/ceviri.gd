extends RefCounted
## Oyunun İngilizcesi. Kodda metinler Türkçe yazılır ve tr() içinden geçer (statik fonksiyonlarda
## TranslationServer.translate()); dil İngilizce seçiliyse buradaki karşılığı görünür.
## Ses.gd oyun açılırken yukle()'yi çağırır, dili de ayarlara göre seçer.
##
## Yeni bir metin eklerken: kodda Türkçe metni tr() içine yazın ve buraya karşılığını ekleyin.
## testler/test_ceviri.gd, betiklerde tr() içinde geçip burada karşılığı olmayan metinleri bulur.
## Pizza adları gibi iki dilde aynı olanlar buraya yazılmaz.

const DILLER := {"tr": "Türkçe", "en": "English"}

const INGILIZCE := {
	# Ana menü
	"Oyuna başla": "Play",
	"Ayarlar": "Settings",
	"Çıkış": "Quit",
	"Açık": "Open",
	"Bugün nasıl bir pizza yapalım?": "What pizza shall we make today?",
	"Fırın hazır, hamur hazır. Ya sen?": "Oven's hot, dough's ready. Are you?",
	"Bugün hangi pizzayı pişiriyoruz?": "Which pizza are we baking today?",
	"Taş fırın kızdı, haydi başlayalım!": "The stone oven is roaring. Let's go!",
	# Bölüm seçme
	"Ana menü": "Main menu",
	"◀ önceki sayfa": "◀ previous page",
	"sonraki sayfa ▶": "next page ▶",
	"sayfa %d / %d": "page %d / %d",
	"En iyi: %d hamle": "Best: %d moves",
	"%d hamle": "%d moves",
	"Şefin önerisi": "Chef's pick",
	"Bugün yok": "Sold out",
	# Mutfaklar ve notları
	"Mahalle Pizzacısı": "Corner Pizzeria",
	"Usta Mutfağı": "Master's Kitchen",
	"Kalabalık Akşam": "Busy Evening",
	"Gece Vardiyası": "Night Shift",
	"Zeytin, mısır, domates, fesleğen: ilk dolu pizzalar.": "Olives, corn, tomato, basil: the first loaded pizzas.",
	"Malzemeler bütün gelir: önce rendele, önce doğra.": "Ingredients arrive whole: grate and chop them first.",
	"Yağlı zeminde her şey kayar, kedi yolu keser.": "Everything slides on oil, and the cat blocks the way.",
	"Ketçap ve mayonez aynı pizzada, üstüne bolca malzeme.": "Ketchup and mayo on one pizza, piled high.",
	# Malzemeler
	"Sos": "Sauce",
	"Mayonez": "Mayo",
	"Peynir": "Cheese",
	"Mantar": "Mushroom",
	"Sucuk": "Sausage",
	"Zeytin": "Olives",
	"Biber": "Pepper",
	"Domates": "Tomato",
	"Mısır": "Corn",
	"Fesleğen": "Basil",
	# Pizza adları (İngilizcede farklı olanlar)
	"Vejetaryen": "Vegetarian",
	"Margarita": "Margherita",
	"Karışık": "Supreme",
	"Akdeniz": "Mediterranean",
	"Amerikan": "American",
	"Gurme": "Gourmet",
	# Ayarlar
	"Müzik": "Music",
	"Efektler": "Effects",
	"Tam ekran": "Fullscreen",
	"Dil": "Language",
	"Geri": "Back",
	# Oyun
	"Geri al": "Undo",
	"Baştan": "Restart",
	"Hamleyi geri al (Z)": "Undo move (Z)",
	"Bölümü baştan başlat (R)": "Restart level (R)",
	"Duraklat (Esc)": "Pause (Esc)",
	"Devam et": "Resume",
	"Baştan başla": "Restart",
	"Çözümü izle": "Watch solution",
	"Bölüm baştan başlar ve en kısa çözüm oynatılır. Bu denemede yıldız verilmez.":
			"The level restarts and the shortest solution plays. No stars for this attempt.",
	"Bölüm seç": "Levels",
	"◀ %d. bölüm": "◀ Level %d",
	"%d. bölüm ▶": "Level %d ▶",
	"Pizza pişti!": "Pizza's ready!",
	"%d hamle (en kısa: %d)": "%d moves (shortest: %d)",
	"%d yıldız için en fazla %d hamle": "%d stars: %d moves or fewer",
	"Yeni rekor! (önceki: %d)": "New record! (was %d)",
	"Bütün bölümler bitti!": "You finished every level!",
	"Sonraki bölüm": "Next level",
	"Tekrar oyna": "Play again",
	"Çözümü izlediğin için bu sefer yıldız yok.": "You watched the solution, so no stars this time.",
	"Şimdi sıra sende: %d hamlede yapabilir misin?": "Your turn: can you do it in %d moves?",
	"Kendim deneyeyim": "Let me try",
	"Çözüm oynatılıyor. Durdurmak için bir tuşa bas ya da dokun.": "Playing the solution. Press any key or tap to stop.",
	"Tarif": "Recipe",
	"Bozuldu!": "Ruined!",
	"Z: geri al": "Z: undo",
	"Hamle: %d": "Moves: %d",
	# Siparişler
	"Siparişler": "Orders",
	"Taş Fırın Pizzacısı": "Stone Oven Pizzeria",
	"Nermin Teyze": "Auntie Nermin",
	"Rıza Amca": "Uncle Rıza",
	"Defne": "Defne",
	"Emir": "Emir",
	"Kaan Bey": "Mr. Kaan",
	"Kapıda %d kişi": "%d at the door",
	"Sen pizza yaptıkça bekleyenlerin sabrı azalır. Kimi önce doyuracaksın?": "Customers lose patience while you cook. Who do you feed first?",
	"%d dakika daha bekler": "Will wait %d more minutes",
	"%d dk": "%d min",
	"Dükkân": "Shop",
	"Bahşişlerle dükkânı büyüt": "Grow the shop with your tips",
	"Dükkân için": "For the shop",
	"Vitrin süsleri": "Decorations",
	"Bahşişini dükkânına yatır. Bölümler yalnızca pizza yaparak açılır.": "Spend tips on the shop. Levels only open by making pizza.",
	"Alındı": "Bought",
	"Vitrinde": "On display",
	"Depoda": "In storage",
	"Depoya kaldır": "Put in storage",
	"Dükkânın önüne koy": "Put in front of the shop",
	"Alınan süs hemen dükkânın önüne konur. Yine basarsan depoya kaldırılır.": "Bought decorations go straight out front. Press again to store them.",
	"Bahşiş kavanozu": "Tip jar",
	"Her teslimde 5 bahşiş fazla.": "5 more tips on every delivery.",
	"Çay ocağı": "Tea stove",
	"Bekleyenlere çay: zaman daha yavaş geçer.": "Tea for those waiting: time passes slower.",
	"Hoş geldin paspası": "Welcome mat",
	"Kapının önüne kırmızı bir paspas.": "A red mat in front of the door.",
	"Fener dizisi": "String lights",
	"Tentenin altında renkli ampuller.": "Colourful bulbs under the awning.",
	"Kaldırım panosu": "Sidewalk sign",
	"Kapı önünde günün pizzası yazar.": "Shows the pizza of the day by the door.",
	"Teslimat bisikleti": "Delivery bike",
	"Kaldırımda sepetli bir bisiklet.": "A bike with a basket on the sidewalk.",
	"Günün pizzası": "Pizza of the day",
	"Bahşiş yetmiyor: %d daha gerek": "Not enough tips: %d more needed",
	"Rahat tabureler": "Comfy stools",
	"Müşteriler 15 dakika daha bekler.": "Customers wait 15 minutes longer.",
	"Taş fırın ustalığı": "Stone oven mastery",
	"Her siparişe 2 hamle daha.": "2 more moves on every order.",
	"Dördüncü tabure": "A fourth stool",
	"Tezgâhta dört müşteri bekleyebilir.": "Four customers can wait at the counter.",
	"Işıklı tabela": "Neon sign",
	"Günde bir müşteri fazla, aceleciler artar.": "One more customer a day, more in a hurry.",
	"Sardunya saksıları": "Geranium pots",
	"Kapının iki yanına çiçek.": "Flowers on both sides of the door.",
	"Kedi tasması": "Cat collar",
	"Dükkânın kedisine çıngıraklı tasma.": "A collar with a bell for the shop cat.",
	"İtalyan tentesi": "Italian awning",
	"Yeşil, beyaz, kırmızı çizgili tente.": "A green, white and red striped awning.",
	"Altın aşçı şapkası": "Golden chef hat",
	"Ustaya yakışır bir şapka.": "A hat fit for a master.",
	"Bugün %d müşteri bekliyor": "%d customers waiting today",
	"%s beklemekten sıkılıp gitti.": "%s got tired of waiting and left.",
	"%s ve %s beklemekten sıkılıp gitti.": "%s and %s got tired of waiting and left.",
	"%d. gün bitti!": "Day %d is over!",
	"Teslim edilen pizza": "Pizzas delivered",
	"Kaçan müşteri": "Customers lost",
	"Toplanan bahşiş": "Tips earned",
	"Bütün müşteriler mutlu ayrıldı!": "Every customer left happy!",
	"Yarın sabrı azalanların siparişine önce bak.": "Tomorrow, serve the least patient first.",
	"Dükkânı yeni güne aç": "Open the shop for a new day",
	"%d. gün": "Day %d",
	"Siparişi al": "Take the order",
	"%d. bölüm": "Level %d",
	"En çok %d hamle": "%d moves max",
	"Acelesi var!": "In a hurry!",
	"Siparişi bırak": "Leave the order",
	"Sipariş teslim edildi!": "Order delivered!",
	"Ellerine sağlık, tam istediğim gibi!": "Perfect, just how I wanted it!",
	"%d hamle (sınır: %d)": "%d moves (limit: %d)",
	"+%d bahşiş": "+%d tip",
	"Sipariş tahtası": "Order board",
	"Müşteri bekleyemedi!": "The customer left!",
	"Bölümü siparişsiz oyna": "Play the level without the order",
	"%d hamle oldu, daha fazla bekleyemem.": "That's %d moves, I can't wait any longer.",
	"kaldı": "left",
	"Yeni bölümler açtıkça": "More customers come in",
	"yeni müşteriler gelir.": "as you unlock levels.",
	"Evladım, bana bir %s yapıver.": "Dear, would you make me a %s?",
	"Usta, bir %s! Bol malzemeli olsun.": "One %s, chef! Load it up.",
	"Bir %s alabilir miyim? Sınavım var.": "Can I get a %s? I have an exam.",
	"Bana %s! Karnım zil çalıyor.": "%s for me! I'm starving.",
	"Bir %s lütfen, öğle arasındayım.": "A %s please, I'm on my lunch break.",
}


## Çevirileri TranslationServer'a ekler (bir kez yeterli). Türkçe için metinler kendilerine
## çevrilir: yoksa Godot Türkçede çeviri bulamayınca yedek dil olan İngilizceye düşerdi.
static func yukle() -> void:
	var ingilizce := Translation.new()
	ingilizce.locale = "en"
	var turkce := Translation.new()
	turkce.locale = "tr"
	for metin in INGILIZCE:
		ingilizce.add_message(metin, INGILIZCE[metin])
		turkce.add_message(metin, metin)
	TranslationServer.add_translation(ingilizce)
	TranslationServer.add_translation(turkce)


## İşletim sisteminin diline göre başlangıç dili: Türkçe sistemde Türkçe, başka her yerde İngilizce.
static func varsayilan_dil() -> String:
	return "tr" if OS.get_locale_language() == "tr" else "en"
