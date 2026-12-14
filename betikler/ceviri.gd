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
	"Emeği geçenler": "Credits",
	# Emeği geçenler (adisyon)
	"Oyun Programlama dersi projesi": "A Game Programming course project",
	"Aşçılar": "Cooks",
	"Kedi sesi": "Cat sound",
	"Yazı tipleri": "Fonts",
	"Çizimler": "Art",
	"Claude ile, Python'da çizildi": "Drawn in Python with Claude",
	"Motor": "Engine",
	"TOPLAM": "TOTAL",
	"%d pizza": "%d pizzas",
	"Afiyet olsun!": "Enjoy your meal!",
	"Yine bekleriz!": "Come again!",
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
