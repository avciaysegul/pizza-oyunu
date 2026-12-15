extends Node
## Sesler ve müzik. Proje ayarlarında "Ses" adıyla otomatik yüklenir.
##     Ses.cal("itme")
## Sesler varliklar/sesler/<ad>.ogg (ya da .wav) dosyalarından gelir; dosyası olmayan ses çalmaz,
## hata da vermez. Ad listesi ve hangi sesin ne zaman çaldığı için varliklar/sesler/BENIOKU.md.
## Ayarları (ses düzeyleri, tam ekran) de bu dosya uygular.

const Ayarlar := preload("res://betikler/ayarlar.gd")
const Ceviri := preload("res://betikler/ceviri.gd")

const SESLER := "res://varliklar/sesler/%s"
## Oyunun çaldığı bütün sesler (dosya adları, uzantısız).
const ADLAR := ["adim", "itme", "carpma", "miyav", "hamur", "bozuldu", "rende", "bicak", "soyacak", "tava",
		"yumurta", "cop", "kayma", "firin", "bitti", "geri", "tik", "muzik"]
const MUZIK := "muzik"
const MUZIK_KANALI := "Muzik"
const EFEKT_KANALI := "Efekt"
const AYNI_ANDA := 6  # aynı anda çalabilecek efekt sayısı

## Her çalışta perdesi biraz değişen sesler: sık duyulunca tekdüze gelmesinler.
const PERDESI_DEGISEN := ["adim", "itme", "kayma", "tik"]

var ayarlar := Ayarlar.new()
var _akislar := {}  # ad -> AudioStream; dosyası olmayanlar null
var _calarlar: Array[AudioStreamPlayer] = []
var _sira := 0
var _muzik_calar: AudioStreamPlayer


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for kanal in [MUZIK_KANALI, EFEKT_KANALI]:
		if AudioServer.get_bus_index(kanal) == -1:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count - 1, kanal)
	for i in AYNI_ANDA:
		var calar := AudioStreamPlayer.new()
		calar.bus = EFEKT_KANALI
		add_child(calar)
		_calarlar.append(calar)
	_muzik_calar = AudioStreamPlayer.new()
	_muzik_calar.bus = MUZIK_KANALI
	add_child(_muzik_calar)

	Ceviri.yukle()
	ayarlar.yukle()
	uygula()
	# Bütün düğmeler tıklanınca ses çıkarsın; her ekranda ayrı ayrı bağlamaya gerek kalmasın.
	get_tree().node_added.connect(_dugmeye_ses_bagla)
	# Ekransız çalışırken (testler, GitHub Actions) müzik gereksiz; kapanırken uyarı da bırakıyor.
	if DisplayServer.get_name() != "headless":
		muzigi_baslat()


func cal(ad: String) -> void:
	var akis := _akis(ad)
	if akis == null:
		return
	var calar := _calarlar[_sira]
	_sira = (_sira + 1) % _calarlar.size()
	calar.stream = akis
	calar.pitch_scale = randf_range(0.92, 1.08) if ad in PERDESI_DEGISEN else 1.0
	calar.play()


func muzigi_baslat() -> void:
	var akis := _akis(MUZIK)
	if akis == null or _muzik_calar.playing:
		return
	if "loop" in akis:
		akis.loop = true
	_muzik_calar.stream = akis
	_muzik_calar.play()


## Ayarlardaki ses düzeylerini, dili ve tam ekranı uygular. Ayarlar değişince çağrılır.
func uygula() -> void:
	_duzey(MUZIK_KANALI, ayarlar.muzik)
	_duzey(EFEKT_KANALI, ayarlar.efekt)
	TranslationServer.set_locale(ayarlar.dil)
	if DisplayServer.get_name() != "headless":  # pencere (web'de sekme) başlığı da seçili dilde
		DisplayServer.window_set_title(TranslationServer.translate("Taş Fırın Pizzacısı"))
	if OS.has_feature("web") or DisplayServer.get_name() == "headless":
		return
	var istenen := DisplayServer.WINDOW_MODE_FULLSCREEN if ayarlar.tam_ekran else DisplayServer.WINDOW_MODE_WINDOWED
	if DisplayServer.window_get_mode() != istenen:
		DisplayServer.window_set_mode(istenen)


func _duzey(kanal: String, deger: float) -> void:
	var i := AudioServer.get_bus_index(kanal)
	AudioServer.set_bus_volume_db(i, linear_to_db(deger))
	AudioServer.set_bus_mute(i, deger <= 0.0)


func _akis(ad: String) -> AudioStream:
	if not _akislar.has(ad):
		_akislar[ad] = null
		for uzanti in ["ogg", "wav"]:
			var yol: String = SESLER % ("%s.%s" % [ad, uzanti])
			if ResourceLoader.exists(yol):
				_akislar[ad] = load(yol)
				break
	return _akislar[ad]


func _dugmeye_ses_bagla(dugum: Node) -> void:
	if dugum is BaseButton:
		dugum.pressed.connect(cal.bind("tik"))
