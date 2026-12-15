package main

// Çözülebilirlik ön denetimi: aşçının konumu yerine ulaşabildiği bölgenin en küçük karesi saklanır,
// yalnızca itişler sayılır. Durum sayısı tam aramanınkinin onda biri kadardır.
func (h *Harita) bolge(d *Durum) (int, []int) {
	n := h.w * h.h
	gor := make([]bool, n)
	yigin := []int{d.asci}
	gor[d.asci] = true
	en := d.asci
	var hepsi []int
	for len(yigin) > 0 {
		p := yigin[len(yigin)-1]
		yigin = yigin[:len(yigin)-1]
		hepsi = append(hepsi, p)
		if p < en {
			en = p
		}
		x, y := p%h.w, p/h.w
		for yon := 0; yon < 4; yon++ {
			q := h.kare(x+DX[yon], y+DY[yon])
			if q >= 0 && !gor[q] && (h.bos(d, q) || q == d.asci) {
				gor[q] = true
				yigin = append(yigin, q)
			}
		}
	}
	return en, hepsi
}

func Cozulur(g Girdi, sinir int) (bool, bool) { // (çözülür, sınır aşıldı)
	h, s := kurHarita(g)
	gorulen := map[[2]uint64]bool{}
	kuyruk := []*Durum{s}
	{
		en, _ := h.bolge(s)
		t := *s
		t.asci = en
		gorulen[h.ozet(&t)] = true
	}
	for qi := 0; qi < len(kuyruk); qi++ {
		u := kuyruk[qi]
		kuyruk[qi] = nil
		_, hepsi := h.bolge(u)
		for _, p := range hepsi {
			x, y := p%h.w, p/h.w
			for yon := 0; yon < 4; yon++ {
				q := h.kare(x+DX[yon], y+DY[yon])
				if q < 0 || (u.mal[q] == BOS && q != u.hamur) {
					continue
				}
				v := *u
				v.asci = p
				n, ok := h.adim(&v, yon)
				if !ok || n.bozuk {
					continue
				}
				if n.hamur < 0 {
					return true, false
				}
				if h.olu(n) {
					continue
				}
				en, _ := h.bolge(n)
				t := *n
				t.asci = en
				k := h.ozet(&t)
				if gorulen[k] {
					continue
				}
				gorulen[k] = true
				kuyruk = append(kuyruk, n)
				if len(gorulen) > sinir {
					return false, true
				}
			}
		}
	}
	return false, false
}
