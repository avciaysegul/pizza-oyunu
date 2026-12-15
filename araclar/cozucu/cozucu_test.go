package main

import (
	"os"
	"testing"
)

func bolumleriYukle(t *testing.T) []Bolum {
	icerik, err := os.ReadFile("../../betikler/bolumler.gd")
	if err != nil {
		t.Fatal(err)
	}
	return BolumleriOku(string(icerik))
}

// bolumler.gd okunabiliyor: her bölümün adı, tarifi, en_kisa'sı ve haritası var.
func TestBolumlerOkunur(t *testing.T) {
	liste := bolumleriYukle(t)
	if len(liste) < 18 {
		t.Fatalf("%d bölüm okundu, en az 18 bekleniyordu", len(liste))
	}
	for _, b := range liste {
		if b.Ad == "" || len(b.Tarif) == 0 || b.EnKisa == 0 || b.Harita == "" {
			t.Errorf("%d. bölüm eksik okundu: %+v", b.No, b)
		}
	}
}

// Hızlı çözülen birkaç bölümde çözücü kayıtlı en_kisa'yı buluyor.
// Bütün bölümler için: go run . (birkaç dakika sürer; CI'da ayrı iş olarak çalışır).
func TestHizliBolumler(t *testing.T) {
	liste := bolumleriYukle(t)
	for _, no := range []int{3, 9, 10} {
		b := liste[no-1]
		s := Coz(Girdi{Harita: b.Harita, Tarif: b.Tarif})
		if s.Durum != "cozuldu" || s.Uzunluk != b.EnKisa {
			t.Errorf("%d. %s: %s, %d hamle; en_kisa %d", no, b.Ad, s.Durum, s.Uzunluk, b.EnKisa)
		}
	}
}

// Küçük kurallar: tamam pizza fırına girer, eksik pizza girmez.
func TestFirinKurali(t *testing.T) {
	s := Coz(Girdi{Harita: "#####\n#@sDF#\n#####", Tarif: []string{"sos"}})
	// Aşçı sosu hamura iter, sonra hamuru fırına iter: iki hamle.
	if s.Durum != "cozuldu" || s.Cozum != "→→" {
		t.Errorf("sos + fırın: %+v", s)
	}
	s = Coz(Girdi{Harita: "#####\n#@.DF#\n#####", Tarif: []string{"sos"}})
	if s.Durum != "cozumsuz" {
		t.Errorf("sossuz hamur fırına girmemeli: %+v", s)
	}
}

func TestUreticiCozulurHaritaBulur(t *testing.T) {
	bulunan, _ := Uret(UretGirdi{Tas: "spNS", Tarif: []string{"sos", "peynir", "sogan"}, W: 9, H: 6, Bos: 16,
		Lo: 1, Hi: 99, Deneme: 300, Tohum: 3, Isci: 4})
	if len(bulunan) == 0 {
		t.Fatal("üretici hiç harita bulamadı")
	}
	for _, b := range bulunan {
		s := Coz(Girdi{Harita: b.Harita, Tarif: []string{"sos", "peynir", "sogan"}})
		if s.Durum != "cozuldu" || s.Uzunluk != b.Sonuc.Uzunluk {
			t.Errorf("üretilen harita %d hamlede çözülmeli, çözücü: %v %d\n%s", b.Sonuc.Uzunluk, s.Durum, s.Uzunluk, b.Harita)
		}
	}
}

func TestKirp(t *testing.T) {
	if k := Kirp("#####\n#####\n#@DF#\n#####\n#####"); k != "#####\n#@DF#\n#####" {
		t.Errorf("Kirp: %q", k)
	}
}
