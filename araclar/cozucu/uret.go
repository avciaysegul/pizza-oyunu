package main

// Bölüm üretici: rastgele mutfaklar kurar, çözücüyle çözer, en kısa çözümü istenen aralıkta olanları seçer.
//
//	go run . -uret -tas spNS -tarif sos,peynir,sogan -bos 22 -lo 25 -hi 45
//
// tas: haritaya konacak malzeme ve istasyon harfleri (hamur, fırın ve aşçı kendiliğinden konur).
// bos: haritadaki boş kare sayısı; az boş kare hem daha sıkı bir bulmaca hem daha hızlı arama demek.

import (
	"math/rand"
	"sort"
	"strings"
	"sync"
)

// UretGirdi: üreticinin ayarları.
type UretGirdi struct {
	Tas    string   // haritaya konacak harfler
	Tarif  []string // tarif
	W, H   int      // en çok genişlik ve yükseklik (duvarlar dahil)
	Bos    int      // boş kare sayısı
	Yag    int      // yağlı kare sayısı
	Lo, Hi int      // en kısa çözüm bu aralıkta olmalı
	Deneme int      // kaç harita denenecek
	Tohum  int64    // aynı tohum aynı haritaları verir
	Sinir  int      // tam aramada en çok durum
	Isci   int      // aynı anda kaç harita denenecek
}

// Uretilen: bulunan bir harita ve en kısa çözümü.
type Uretilen struct {
	Harita string
	Sonuc  Sonuc
}

// Uret: bulunan haritaları, en kısa çözümü uzundan kısaya sıralı döner; ikinci değer denemelerin
// sonuçlarının sayısı ("cozuldu", "cozumsuz", "itis_siniri", "sinir").
func Uret(g UretGirdi) ([]Uretilen, map[string]int) {
	if g.Isci <= 0 {
		g.Isci = 8
	}
	if g.Sinir <= 0 {
		g.Sinir = 3_000_000
	}
	var mu sync.Mutex
	var bulunan []Uretilen
	durumlar := map[string]int{}
	tam := make(chan struct{}, 4) // tam arama çok bellek ister: aynı anda en çok dört
	is := make(chan int64)
	var wg sync.WaitGroup
	for k := 0; k < g.Isci; k++ {
		wg.Add(1)
		go func() {
			defer wg.Done()
			for t := range is {
				m := kur2(rand.New(rand.NewSource(t)), g.Tas, g.W, g.H, g.Bos, g.Yag)
				if m == "" {
					continue
				}
				gi := Girdi{Harita: m, Tarif: g.Tarif}
				var s Sonuc
				olur, asti := Cozulur(gi, 400_000)
				switch {
				case asti:
					s.Durum = "itis_siniri"
				case !olur:
					s.Durum = "cozumsuz"
				default:
					tam <- struct{}{}
					gi.Sinir = g.Sinir
					s = Coz(gi)
					<-tam
				}
				mu.Lock()
				durumlar[s.Durum]++
				if s.Durum == "cozuldu" && s.Uzunluk >= g.Lo && s.Uzunluk <= g.Hi {
					bulunan = append(bulunan, Uretilen{Kirp(m), s})
				}
				mu.Unlock()
			}
		}()
	}
	for i := 0; i < g.Deneme; i++ {
		is <- g.Tohum*100_000 + int64(i)
	}
	close(is)
	wg.Wait()
	sort.Slice(bulunan, func(i, j int) bool {
		if bulunan[i].Sonuc.Uzunluk != bulunan[j].Sonuc.Uzunluk {
			return bulunan[i].Sonuc.Uzunluk > bulunan[j].Sonuc.Uzunluk
		}
		return bulunan[i].Harita < bulunan[j].Harita
	})
	return bulunan, durumlar
}

// Kirp fazladan duvar satırlarını ve sütunlarını atar: her yanda tek kat duvar kalır.
func Kirp(harita string) string {
	satirlar := strings.Split(harita, "\n")
	tum := func(s string) bool { return strings.Trim(s, "#") == "" }
	for tur := 0; tur < 2; tur++ {
		for len(satirlar) > 2 && tum(satirlar[0]) && tum(satirlar[1]) {
			satirlar = satirlar[1:]
		}
		for len(satirlar) > 2 && tum(satirlar[len(satirlar)-1]) && tum(satirlar[len(satirlar)-2]) {
			satirlar = satirlar[:len(satirlar)-1]
		}
		// çevir: sütunlar satır olur
		yeni := make([]string, len(satirlar[0]))
		for x := range yeni {
			b := make([]byte, len(satirlar))
			for y := range satirlar {
				b[y] = satirlar[y][x]
			}
			yeni[x] = string(b)
		}
		satirlar = yeni
	}
	return strings.Join(satirlar, "\n")
}

// kur2: duvarla dolu haritadan, birbirine değen küçük dikdörtgenler oyarak bos kadar boş kare açar.
func kur2(r *rand.Rand, tas string, w, h, bos, yag int) string {
	g := make([][]byte, h)
	for y := range g {
		g[y] = []byte(strings.Repeat("#", w))
	}
	acik := 0
	oy := func(x0, y0, x1, y1 int) {
		for y := y0; y <= y1; y++ {
			for x := x0; x <= x1; x++ {
				if g[y][x] == '#' {
					g[y][x] = '.'
					acik++
				}
			}
		}
	}
	rw, rh := 2+r.Intn(3), 2+r.Intn(2)
	x0, y0 := 1+r.Intn(w-1-rw), 1+r.Intn(h-1-rh)
	oy(x0, y0, x0+rw-1, y0+rh-1)
	for deneme := 0; acik < bos && deneme < 500; deneme++ {
		rw, rh := 1+r.Intn(4), 1+r.Intn(3)
		if rw == 1 && rh == 1 {
			continue
		}
		x0, y0 := 1+r.Intn(w-1-rw), 1+r.Intn(h-1-rh)
		// mevcut boşluğa değmeli (yan yana ya da üst üste), ama boşluğu tümden kaplamamalı
		deger := false
		for y := y0 - 1; y <= y0+rh && !deger; y++ {
			for x := x0 - 1; x <= x0+rw && !deger; x++ {
				if y >= 0 && y < h && x >= 0 && x < w && g[y][x] == '.' && !((x == x0-1 || x == x0+rw) && (y == y0-1 || y == y0+rh)) {
					deger = true
				}
			}
		}
		if !deger || acik+rw*rh > bos+3 {
			continue
		}
		oy(x0, y0, x0+rw-1, y0+rh-1)
	}
	if acik < bos-2 {
		return ""
	}
	duvarMi := func(x, y int) bool { return x < 0 || y < 0 || x >= w || y >= h || g[y][x] == '#' || g[y][x] == 'F' }
	bosMu := func(x, y int) bool { return !duvarMi(x, y) && g[y][x] == '.' }
	// fırın: boş bir karenin yanındaki duvar; hamur oraya, karşısındaki kareden itilebilmeli
	var adaylar [][2]int
	for y := 0; y < h; y++ {
		for x := 0; x < w; x++ {
			if g[y][x] != '#' {
				continue
			}
			for yon := 0; yon < 4; yon++ {
				ax, ay := x+DX[yon], y+DY[yon]
				bx, by := x+2*DX[yon], y+2*DY[yon]
				if bosMu(ax, ay) && bosMu(bx, by) {
					adaylar = append(adaylar, [2]int{x, y})
				}
			}
		}
	}
	if len(adaylar) == 0 {
		return ""
	}
	f := adaylar[r.Intn(len(adaylar))]
	g[f[1]][f[0]] = 'F'
	itilir := func(x, y int) bool { // en az bir eksende iki yanı açık: itilebilir
		return (!duvarMi(x-1, y) && !duvarMi(x+1, y)) || (!duvarMi(x, y-1) && !duvarMi(x, y+1))
	}
	kosesiz := func(x, y int) bool {
		return !((duvarMi(x-1, y) || duvarMi(x+1, y)) && (duvarMi(x, y-1) || duvarMi(x, y+1)))
	}
	koy := func(c byte, kosul func(x, y int) bool) bool {
		for k := 0; k < 300; k++ {
			x, y := r.Intn(w), r.Intn(h)
			if bosMu(x, y) && kosul(x, y) {
				g[y][x] = c
				return true
			}
		}
		return false
	}
	icte := func(x, y int) bool { return itilir(x, y) && kosesiz(x, y) }
	if !koy('D', func(x, y int) bool {
		return !duvarMi(x-1, y) && !duvarMi(x+1, y) && !duvarMi(x, y-1) && !duvarMi(x, y+1)
	}) {
		return ""
	}
	for i := 0; i < len(tas); i++ {
		c := tas[i]
		kosul := icte
		if c == 'R' || c == 'B' || c == 'S' || c == 'V' || c == 'I' || c == '0' || c == 'C' {
			kosul = func(x, y int) bool { return true }
		}
		if !koy(c, kosul) {
			return ""
		}
	}
	for i := 0; i < yag; i++ {
		koy('~', func(x, y int) bool { return true })
	}
	if !koy('@', func(x, y int) bool { return true }) {
		return ""
	}
	var sb strings.Builder
	for y := range g {
		sb.Write(g[y])
		if y < h-1 {
			sb.WriteByte('\n')
		}
	}
	return sb.String()
}
