// Bölüm çözücü: betikler/bolum.gd kurallarının Go kopyası, en kısa çözümü genişlik öncelikli
// aramayla (BFS) bulur. Oyunun kuralları değişirse bu dosya da aynı şekilde değişmeli;
// cozucu_test.go'daki kayıtlı çözümler ikisinin aynı kaldığını denetler.
package main

import (
	"sort"
	"strings"
)

// Haritadaki harf -> malzeme (betikler/harita.gd MALZEMELER ile aynı).
var ADLAR = map[byte]string{
	's': "sos", 'y': "mayonez", 'v': "pesto", 'x': "bbq",
	'p': "peynir", 'w': "parmesan", 'g': "gorgonzola", '3': "beyaz_peynir",
	'm': "mantar", 'u': "sucuk", 'z': "zeytin", 'b': "biber", 't': "domates", 'i': "misir", 'l': "feslegen",
	'e': "salam", 'j': "jambon", 'a': "tavuk", 'o': "ton", 'k': "karides", 'c': "kavurma", 'f': "pastirma",
	'n': "sogan", 'h': "ananas", 'r': "roka", 'q': "jalapeno", 'd': "ispanak", '4': "yumurta", '1': "patlican", '2': "enginar",
	'P': "blok_peynir", 'W': "blok_parmesan", 'Y': "blok_beyaz_peynir",
	'M': "butun_mantar", 'U': "butun_sucuk", 'Z': "butun_zeytin", 'G': "butun_biber", 'T': "butun_domates",
	'E': "butun_salam", 'Q': "butun_jalapeno", 'L': "butun_patlican", 'O': "butun_enginar",
	'N': "butun_sogan", 'H': "butun_ananas", 'J': "butun_karides",
	'X': "butun_yumurta", 'A': "butun_tavuk",
	'5': "kiyma", '6': "kofte", '7': "sosis", '8': "hindi", '9': "pepperoni", '!': "kasar", '$': "cheddar", '%': "bufala", '&': "ricotta", '*': "kabak", '+': "brokoli", '-': "kurudomates", '/': "kozbiber", ';': "sarimsak", '<': "kirmizisogan", '>': "somon", '?': "kalamar", '^': "midye", '_': "ancuez",
	'{': "blok_kasar", '}': "blok_cheddar", '|': "butun_midye", '(': "cig_kiyma", ')': "cig_kofte", '`': "cig_sosis", '=': "butun_sarimsak",
}

// İstasyonlar (betikler/bolum.gd ISLEMLER ile aynı): harf -> ham -> işlenmiş.
var ISLEMLER = map[byte]map[string]string{
	'R': {"blok_peynir": "peynir", "blok_parmesan": "parmesan", "blok_beyaz_peynir": "beyaz_peynir",
		"blok_kasar": "kasar", "blok_cheddar": "cheddar"},
	'B': {"butun_mantar": "mantar", "butun_sucuk": "sucuk", "butun_zeytin": "zeytin", "butun_biber": "biber",
		"butun_domates": "domates", "butun_salam": "salam", "butun_jalapeno": "jalapeno",
		"butun_patlican": "patlican", "butun_enginar": "enginar"},
	'S': {"butun_sogan": "sogan", "butun_ananas": "ananas", "butun_karides": "karides", "butun_midye": "midye"},
	'V': {"butun_yumurta": "yumurta", "butun_tavuk": "tavuk", "cig_kiyma": "kiyma"},
	'I': {"cig_kofte": "kofte", "cig_sosis": "sosis"},
	'0': {"butun_sarimsak": "sarimsak"},
}

var TURLER = []string{""}
var ham = map[string]string{}
var turNo = map[string]byte{}

// En çok bu kadar malzeme türü. Tarif ve hamurdakiler uint64 bit maskesi: tarife girebilen (işlenmiş)
// türler ilk 64 numarayı alır (init); işlenmemiş bir tür hamura girerse biti 0'dır, pizza bozulur.
const TUR = 128

const BOS = 0

type Harita struct {
	w, h              int
	duvar, firin, yag [128]bool
	ist               [128]byte // 0, 'R', 'B', 'S', 'V', 'I', '0', 'C'
	islem             [128][TUR]byte
	kose              [128]bool
	tarif             uint64
	yasak             [TUR]bool
	yollar            [][]int
	hamKarsilik       [TUR]byte // tür -> işlenmiş tür
}

type Durum struct {
	asci, hamur int // hamur -1: bitti
	mal         [128]byte
	eklenen     uint64
	bozuk       bool
	kedi        []int // sira*2 + (yon==1 ? 1 : 0)
}

var DX = []int{0, 0, -1, 1}
var DY = []int{-1, 1, 0, 0}
var OK = []string{"↑", "↓", "←", "→"}

func (h *Harita) kare(x, y int) int {
	if x < 0 || y < 0 || x >= h.w || y >= h.h {
		return -1
	}
	return y*h.w + x
}

// ozet: anahtar'ın 128 bitlik özeti (üretici için; çakışma olasılığı yok sayılacak kadar az).
func (h *Harita) ozet(d *Durum) [2]uint64 {
	a, b := uint64(14695981039346656037), uint64(0x9E3779B97F4A7C15)
	kat := func(v byte) {
		a = (a ^ uint64(v)) * 1099511628211
		b = (b ^ uint64(v) ^ (b >> 29)) * 0xBF58476D1CE4E5B9
	}
	kat(byte(d.asci))
	kat(byte(d.hamur + 1))
	for i := 0; i < 64; i += 8 {
		kat(byte(d.eklenen >> i))
	}
	for _, k := range d.kedi {
		kat(byte(k))
	}
	for i := 0; i < h.w*h.h; i++ {
		if d.mal[i] != BOS {
			kat(byte(i))
			kat(d.mal[i])
		}
	}
	return [2]uint64{a, b}
}

func (h *Harita) anahtar(d *Durum) string {
	var sb strings.Builder
	sb.WriteByte(byte(d.asci))
	sb.WriteByte(byte(d.hamur + 1))
	for i := 0; i < 64; i += 8 {
		sb.WriteByte(byte(d.eklenen >> i))
	}
	for _, k := range d.kedi {
		sb.WriteByte(byte(k))
	}
	for i := 0; i < h.w*h.h; i++ {
		if d.mal[i] != BOS {
			sb.WriteByte(byte(i))
			sb.WriteByte(d.mal[i])
		}
	}
	return sb.String()
}

func (h *Harita) kediKare(d *Durum, i int) int { return h.yollar[i][d.kedi[i]/2] }

func (h *Harita) bos(d *Durum, p int) bool {
	if p < 0 || h.duvar[p] || h.firin[p] || h.ist[p] != 0 || d.mal[p] != BOS || p == d.hamur || p == d.asci {
		return false
	}
	for i := range d.kedi {
		if h.kediKare(d, i) == p {
			return false
		}
	}
	return true
}

// 0 geçersiz, 1 hamur, 2 çöp, 3 işlendi, 4 yer
func (h *Harita) birak(d *Durum, a byte, hedef int) int {
	if hedef >= 0 && hedef == d.hamur {
		bit := uint64(1) << a
		if h.tarif&bit != 0 && d.eklenen&bit == 0 {
			d.eklenen |= bit
		} else {
			d.bozuk = true
		}
		return 1
	}
	if hedef < 0 {
		return 0
	}
	t := h.ist[hedef]
	if t == 'C' {
		if h.yasak[a] {
			return 0
		}
		return 2
	}
	if t != 0 {
		if d.mal[hedef] != BOS || h.islem[hedef][a] == 0 {
			return 0
		}
		d.mal[hedef] = h.islem[hedef][a]
		return 3
	}
	if h.bos(d, hedef) {
		d.mal[hedef] = a
		return 4
	}
	return 0
}

func (h *Harita) adim(s *Durum, yon int) (*Durum, bool) {
	if s.hamur < 0 {
		return nil, false
	}
	d := &Durum{asci: s.asci, hamur: s.hamur, mal: s.mal, eklenen: s.eklenen, bozuk: s.bozuk, kedi: append([]int(nil), s.kedi...)}
	ax, ay := s.asci%h.w, s.asci/h.w
	t := h.kare(ax+DX[yon], ay+DY[yon])
	t2 := h.kare(ax+2*DX[yon], ay+2*DY[yon])
	if t < 0 {
		return nil, false
	}
	yeniAsci := t
	if d.mal[t] != BOS {
		a := d.mal[t]
		d.mal[t] = BOS
		r := h.birak(d, a, t2)
		if r == 0 {
			return nil, false
		}
		if r == 4 && h.yag[t2] {
			konum := t2
			for {
				d.mal[konum] = BOS
				kx, ky := konum%h.w, konum/h.w
				n := h.kare(kx+DX[yon], ky+DY[yon])
				r = h.birak(d, a, n)
				if r == 0 {
					d.mal[konum] = a
					break
				}
				if r != 4 {
					break
				}
				konum = n
			}
		}
		if h.ist[t] != 0 {
			yeniAsci = s.asci
		}
	} else if t == d.hamur {
		if t2 >= 0 && h.firin[t2] {
			if d.bozuk || d.eklenen != h.tarif {
				return nil, false
			}
			d.asci = t
			d.hamur = -1
			return d, true
		}
		if !h.bos(d, t2) {
			return nil, false
		}
		d.hamur = t2
	} else if !h.bos(d, t) {
		return nil, false
	}
	d.asci = yeniAsci
	for i, yol := range h.yollar {
		if len(yol) < 2 {
			continue
		}
		sira, y := d.kedi[i]/2, -1
		if d.kedi[i]%2 == 1 {
			y = 1
		}
		nx := sira + y
		if nx < 0 || nx >= len(yol) {
			y = -y
			nx = sira + y
		}
		if h.bos(d, yol[nx]) {
			sira = nx
		}
		yb := 0
		if y == 1 {
			yb = 1
		}
		d.kedi[i] = sira*2 + yb
	}
	return d, true
}

func (h *Harita) olu(d *Durum) bool {
	if d.hamur < 0 {
		return false
	}
	kalan := h.tarif &^ d.eklenen
	var var_ uint64
	for p := 0; p < h.w*h.h; p++ {
		a := d.mal[p]
		if a == BOS {
			continue
		}
		k := h.hamKarsilik[a]
		bit := uint64(1) << k
		if kalan&bit != 0 && (!h.kose[p] || h.ist[p] != 0) {
			var_ |= bit
		}
	}
	return kalan&^var_ != 0
}

// Girdi: harita (bolumler.gd'deki gibi ASCII), tarif, hamura hiç girmemesi gereken malzemeler
// (yasak; boş olabilir) ve en çok kaç durum denenecek (sinir; 0 ise 30 milyon).
type Girdi struct {
	Harita string
	Tarif  []string
	Yasak  []string
	Sinir  int
}

// Sonuc: Durum "cozuldu", "cozumsuz" (hiç çözüm yok) ya da "sinir" (sınır aşıldı).
// Cozum ok dizisi (↑↓←→), Uzunluk hamle sayısı, Denenen bakılan durum sayısı.
type Sonuc struct {
	Durum   string
	Cozum   string
	Uzunluk int
	Denenen int
}

func init() {
	for _, is := range ISLEMLER {
		for k, v := range is {
			ham[k] = v
		}
	}
	var islenmis, hamlar []string
	for _, a := range ADLAR {
		if _, ok := ham[a]; ok {
			hamlar = append(hamlar, a)
		} else {
			islenmis = append(islenmis, a)
		}
	}
	sort.Strings(islenmis)
	sort.Strings(hamlar)
	TURLER = append(TURLER, islenmis...)
	if len(TURLER) > 64 {
		panic("tarife girebilen malzeme türü 63'ten fazla: bit maskesi yetmez")
	}
	TURLER = append(TURLER, hamlar...)
	if len(TURLER) > TUR {
		panic("çok fazla malzeme türü")
	}
	for i, t := range TURLER {
		turNo[t] = byte(i)
	}
}

// kurHarita haritayı okur: değişmeyen kareler Harita'ya, başlangıç durumu Durum'a.
func kurHarita(g Girdi) (*Harita, *Durum) {
	satirlar := strings.Split(strings.Trim(g.Harita, "\n"), "\n")
	h := &Harita{h: len(satirlar)}
	for _, r := range satirlar {
		r = strings.TrimRight(r, " \r")
		if len(r) > h.w {
			h.w = len(r)
		}
	}
	if h.w*h.h > 128 {
		panic("harita çok büyük: en çok 128 kare olabilir")
	}
	for i := range TURLER {
		h.hamKarsilik[i] = byte(i)
	}
	for k, v := range ham {
		h.hamKarsilik[turNo[k]] = turNo[v]
	}
	s := &Durum{}
	yolk := map[int]byte{}
	for y, r := range satirlar {
		r = strings.TrimRight(r, " \r")
		for x := 0; x < h.w; x++ {
			c := byte('#')
			if x < len(r) {
				c = r[x]
			}
			p := y*h.w + x
			switch {
			case c == '#':
				h.duvar[p] = true
			case c == '@':
				s.asci = p
			case c == 'D':
				s.hamur = p
			case c == 'F':
				h.firin[p] = true
			case c == 'R' || c == 'B' || c == 'S' || c == 'V' || c == 'I' || c == '0' || c == 'C':
				h.ist[p] = c
			case c == '~':
				h.yag[p] = true
			case c == 'K' || c == ':':
				yolk[p] = c
			case ADLAR[c] != "":
				s.mal[p] = turNo[ADLAR[c]]
			}
		}
	}
	for p := 0; p < h.w*h.h; p++ {
		for k, v := range ISLEMLER[h.ist[p]] {
			h.islem[p][turNo[k]] = turNo[v]
		}
	}
	for _, t := range g.Tarif {
		h.tarif |= uint64(1) << turNo[t]
	}
	for _, t := range g.Yasak {
		h.yasak[turNo[t]] = true
	}
	engel := func(x, y int) bool {
		p := h.kare(x, y)
		return p < 0 || h.duvar[p] || h.firin[p]
	}
	for y := 0; y < h.h; y++ {
		for x := 0; x < h.w; x++ {
			h.kose[y*h.w+x] = (engel(x, y-1) || engel(x, y+1)) && (engel(x-1, y) || engel(x+1, y))
		}
	}
	// Kedi yolları (okuma sırasıyla, uçtan uca)
	komsu := func(p int) []int {
		var o []int
		x, y := p%h.w, p/h.w
		for _, q := range []int{h.kare(x, y-1), h.kare(x, y+1), h.kare(x-1, y), h.kare(x+1, y)} {
			if _, ok := yolk[q]; ok && q >= 0 {
				o = append(o, q)
			}
		}
		return o
	}
	gor := map[int]bool{}
	for p := 0; p < h.w*h.h; p++ {
		if _, ok := yolk[p]; !ok || gor[p] {
			continue
		}
		parca := []int{p}
		gor[p] = true
		for i := 0; i < len(parca); i++ {
			for _, k := range komsu(parca[i]) {
				if !gor[k] {
					gor[k] = true
					parca = append(parca, k)
				}
			}
		}
		var uclar []int
		for _, k := range parca {
			if len(komsu(k)) <= 1 {
				uclar = append(uclar, k)
			}
		}
		sort.Ints(uclar)
		yol := []int{uclar[0]}
		icinde := map[int]bool{uclar[0]: true}
		for len(yol) < len(parca) {
			for _, k := range komsu(yol[len(yol)-1]) {
				if !icinde[k] {
					yol = append(yol, k)
					icinde[k] = true
					break
				}
			}
		}
		sira := -1
		for j, k := range yol {
			if yolk[k] == 'K' {
				sira = j
			}
		}
		yb := 1
		if sira == len(yol)-1 && sira > 0 {
			yb = 0
		}
		h.yollar = append(h.yollar, yol)
		s.kedi = append(s.kedi, sira*2+yb)
	}
	return h, s
}

// Coz haritanın en kısa çözümünü bulur.
func Coz(g Girdi) Sonuc {
	h, s := kurHarita(g)
	if g.Sinir == 0 {
		g.Sinir = 30_000_000
	}
	// BFS
	indeks := map[string]int32{}
	var ebeveyn []int32
	var hamle []byte
	kuyruk := []*Durum{s}
	kuyrukNo := []int32{0}
	indeks[h.anahtar(s)] = 0
	ebeveyn = append(ebeveyn, -1)
	hamle = append(hamle, 0)
	for qi := 0; qi < len(kuyruk); qi++ {
		u := kuyruk[qi]
		kuyruk[qi] = nil
		un := kuyrukNo[qi]
		for yon := 0; yon < 4; yon++ {
			n, ok := h.adim(u, yon)
			if !ok || n.bozuk {
				continue
			}
			if n.hamur < 0 {
				yol := []string{OK[yon]}
				for x := un; ebeveyn[x] >= 0; x = ebeveyn[x] {
					yol = append(yol, OK[hamle[x]])
				}
				for i, j := 0, len(yol)-1; i < j; i, j = i+1, j-1 {
					yol[i], yol[j] = yol[j], yol[i]
				}
				return Sonuc{"cozuldu", strings.Join(yol, ""), len(yol), len(ebeveyn)}
			}
			k := h.anahtar(n)
			if _, var_ := indeks[k]; var_ || h.olu(n) {
				continue
			}
			no := int32(len(ebeveyn))
			indeks[k] = no
			ebeveyn = append(ebeveyn, un)
			hamle = append(hamle, byte(yon))
			kuyruk = append(kuyruk, n)
			kuyrukNo = append(kuyrukNo, no)
			if len(ebeveyn) > g.Sinir {
				return Sonuc{Durum: "sinir", Denenen: len(ebeveyn)}
			}
		}
	}
	return Sonuc{Durum: "cozumsuz", Denenen: len(ebeveyn)}
}
