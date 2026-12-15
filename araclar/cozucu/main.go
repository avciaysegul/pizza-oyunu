// Bölüm çözücünün komut satırı.
//
// Bütün bölümleri doğrula (betikler/bolumler.gd'deki en_kisa değerleriyle karşılaştırır):
//
//	go run ./araclar/cozucu          (depo kökünden; go.work yoksa: cd araclar/cozucu && go run .)
//
// Tek bölüm ve çözümü:
//
//	go run . -bolum 5 -cozum
//
// Yeni tasarlanan bir haritayı dene (harita bir metin dosyasında, bolumler.gd'deki harflerle):
//
//	go run . -harita yeni.txt -tarif sos,peynir,zeytin,misir
//
// Bölümlerden biri çözülemezse ya da en kısa çözümü kayıtlı en_kisa değerinden farklıysa
// program 1 koduyla çıkar; CI bunu kullanır.
package main

import (
	"flag"
	"fmt"
	"os"
	"path/filepath"
	"regexp"
	"strconv"
	"strings"
	"time"
)

// Bolum: bolumler.gd'deki bir bölümün çözücüyü ilgilendiren alanları.
type Bolum struct {
	No     int
	Ad     string
	Tarif  []string
	EnKisa int
	Harita string
}

var bolumDeseni = regexp.MustCompile(`(?s)"ad":\s*"([^"]+)",\s*"tarif":\s*\[([^\]]*)\],\s*"en_kisa":\s*(\d+),\s*"harita":\s*\[(.*?)\]`)
var tirnakli = regexp.MustCompile(`"([^"]*)"`)

// BolumleriOku bolumler.gd'deki LISTE'yi okur.
func BolumleriOku(metin string) []Bolum {
	var liste []Bolum
	for i, m := range bolumDeseni.FindAllStringSubmatch(metin, -1) {
		b := Bolum{No: i + 1, Ad: m[1]}
		for _, t := range tirnakli.FindAllStringSubmatch(m[2], -1) {
			b.Tarif = append(b.Tarif, t[1])
		}
		b.EnKisa, _ = strconv.Atoi(m[3])
		var satirlar []string
		for _, t := range tirnakli.FindAllStringSubmatch(m[4], -1) {
			satirlar = append(satirlar, t[1])
		}
		b.Harita = strings.Join(satirlar, "\n")
		liste = append(liste, b)
	}
	return liste
}

func bolumDosyasi(verilen string) string {
	if verilen != "" {
		return verilen
	}
	for _, aday := range []string{"betikler/bolumler.gd", "../../betikler/bolumler.gd"} {
		if _, err := os.Stat(aday); err == nil {
			return aday
		}
	}
	return "betikler/bolumler.gd"
}

func virgulle(s string) []string {
	var o []string
	for _, p := range strings.Split(s, ",") {
		if p = strings.TrimSpace(p); p != "" {
			o = append(o, p)
		}
	}
	return o
}

func main() {
	dosya := flag.String("dosya", "", "bolumler.gd'nin yolu (verilmezse kendisi bulur)")
	no := flag.Int("bolum", 0, "yalnızca bu bölümü çöz (1'den başlar); 0 ise hepsi")
	cozumYaz := flag.Bool("cozum", false, "bulunan çözümü de yaz")
	haritaDosyasi := flag.String("harita", "", "bolumler.gd yerine bu dosyadaki haritayı çöz")
	tarif := flag.String("tarif", "", "-harita ile: tarif, virgülle (ör. sos,peynir)")
	yasak := flag.String("yasak", "", "hamura hiç girmemesi gereken malzemeler, virgülle")
	sinir := flag.Int("sinir", 30_000_000, "en çok kaç durum denensin")
	uret := flag.Bool("uret", false, "yeni harita üret (bkz. uret.go): -tas ve -tarif gerekir")
	tas := flag.String("tas", "", "-uret ile: haritaya konacak malzeme ve istasyon harfleri, ör. spNS")
	en := flag.Int("w", 10, "-uret ile: en çok genişlik")
	boy := flag.Int("h", 7, "-uret ile: en çok yükseklik")
	bos := flag.Int("bos", 22, "-uret ile: boş kare sayısı")
	yag := flag.Int("yag", 0, "-uret ile: yağlı kare sayısı")
	lo := flag.Int("lo", 20, "-uret ile: en kısa çözüm en az")
	hi := flag.Int("hi", 60, "-uret ile: en kısa çözüm en çok")
	deneme := flag.Int("deneme", 600, "-uret ile: kaç harita denensin")
	tohum := flag.Int64("tohum", 1, "-uret ile: aynı tohum aynı haritaları verir")
	kac := flag.Int("kac", 3, "-uret ile: en iyi kaç harita yazılsın")
	flag.Parse()

	if *uret {
		if *tas == "" || *tarif == "" {
			fmt.Fprintln(os.Stderr, "-uret ile -tas ve -tarif de verilmeli")
			os.Exit(2)
		}
		bulunan, durumlar := Uret(UretGirdi{Tas: *tas, Tarif: virgulle(*tarif), W: *en, H: *boy, Bos: *bos,
			Yag: *yag, Lo: *lo, Hi: *hi, Deneme: *deneme, Tohum: *tohum, Sinir: 3_000_000, Isci: 16})
		fmt.Printf("%d harita bulundu (denemeler: %v)\n", len(bulunan), durumlar)
		for i := 0; i < len(bulunan) && i < *kac; i++ {
			fmt.Printf("\n%d hamle, %d durum\n%s\n%s\n", bulunan[i].Sonuc.Uzunluk, bulunan[i].Sonuc.Denenen,
				bulunan[i].Harita, bulunan[i].Sonuc.Cozum)
		}
		return
	}

	var bolumler []Bolum
	if *haritaDosyasi != "" {
		icerik, err := os.ReadFile(*haritaDosyasi)
		if err != nil {
			fmt.Fprintln(os.Stderr, "harita okunamadı:", err)
			os.Exit(2)
		}
		if *tarif == "" {
			fmt.Fprintln(os.Stderr, "-harita ile -tarif de verilmeli (ör. -tarif sos,peynir)")
			os.Exit(2)
		}
		bolumler = []Bolum{{No: 0, Ad: filepath.Base(*haritaDosyasi), Tarif: virgulle(*tarif),
			Harita: strings.ReplaceAll(string(icerik), "\r", "")}}
	} else {
		yol := bolumDosyasi(*dosya)
		icerik, err := os.ReadFile(yol)
		if err != nil {
			fmt.Fprintln(os.Stderr, "bolumler.gd okunamadı:", err)
			os.Exit(2)
		}
		bolumler = BolumleriOku(string(icerik))
		if len(bolumler) == 0 {
			fmt.Fprintln(os.Stderr, "bolumler.gd'de bölüm bulunamadı:", yol)
			os.Exit(2)
		}
		if *no > 0 {
			if *no > len(bolumler) {
				fmt.Fprintf(os.Stderr, "%d bölüm var; %d. bölüm yok\n", len(bolumler), *no)
				os.Exit(2)
			}
			bolumler = bolumler[*no-1 : *no]
		}
	}

	hata := 0
	for _, b := range bolumler {
		basla := time.Now()
		s := Coz(Girdi{Harita: b.Harita, Tarif: b.Tarif, Yasak: virgulle(*yasak), Sinir: *sinir})
		sure := time.Since(basla).Seconds()
		ad := b.Ad
		if b.No > 0 {
			ad = fmt.Sprintf("%2d. %s", b.No, b.Ad)
		}
		ek := fmt.Sprintf("%.1f sn, %d durum", sure, s.Denenen)
		switch {
		case s.Durum == "cozumsuz":
			fmt.Printf("%-18s ÇÖZÜLEMİYOR (%s)\n", ad, ek)
			hata++
		case s.Durum == "sinir":
			fmt.Printf("%-18s %d durumda çözüm bulunamadı; -sinir ile artırın (%.1f sn)\n", ad, s.Denenen, sure)
			hata++
		case b.EnKisa > 0 && s.Uzunluk != b.EnKisa:
			fmt.Printf("%-18s en kısa %d hamle, ama bolumler.gd'de en_kisa %d yazıyor (%s)\n", ad, s.Uzunluk, b.EnKisa, ek)
			hata++
		default:
			fmt.Printf("%-18s %d hamle, tamam (%s)\n", ad, s.Uzunluk, ek)
		}
		if *cozumYaz && s.Durum == "cozuldu" {
			fmt.Println("    ", s.Cozum)
		}
	}
	if hata > 0 {
		fmt.Printf("%d bölümde sorun var.\n", hata)
		os.Exit(1)
	}
}
