"""19-50. bölümlerin malzemeleri ve istasyonları, ciz.py ile aynı tarzda (128x128, gölge ve dış çizgi).

    python yeni_malzemeler.py ../../varliklar/cizimler onizleme.png

Yalnızca yeni çizimleri yazar; eski çizimlere dokunmaz.
"""
import sys, os, math, random
from PIL import Image, ImageChops
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from ciz import Cizim, hx, acik, koyu, KONTUR, leke, yaprak, FESLEGEN, PEYNIR, DOMATES, TAHTA, METAL

R = random.Random(11)
C = {}

# ---------- Renkler ----------
PESTO = hx('4f8a2b'); BBQ = hx('5a2414'); PARMESAN = hx('f3dc8c'); GORGO = hx('eee8d2'); GORGO_DAMAR = hx('5f7fa8')
BEYAZ = hx('fbfaf3'); SALAM = hx('c0392b'); SALAM_YAG = hx('f4c2b0'); JAMBON = hx('f1a7a0'); TAVUK = hx('e7b877')
CIG_TAVUK = hx('f4b9b0'); TON = hx('c9a98a'); KUTU = hx('c3c8cf'); KARIDES = hx('ff8f6b'); KAVURMA = hx('6b3a20')
PASTIRMA = hx('9c2f22'); COREK = hx('b5542a'); SOGAN = hx('a8559c'); SOGAN_IC = hx('f2dcef'); ANANAS = hx('ffd54a')
ANANAS_KABUK = hx('a7782e'); ROKA = hx('3c7d26'); JALAPENO = hx('2e7d32'); ISPANAK = hx('2f6b2a'); YUMURTA_AK = hx('fffaf0')
YUMURTA_SARI = hx('ffb51f'); PATLICAN = hx('5b2a5e'); PATLICAN_IC = hx('efe3c0'); ENGINAR = hx('8fae5a')
KABUK = hx('f4ead6')


def yumru(x, y, r, tohum, en=1.0):
    """Yuvarlak hatlı, hafif düzensiz parça (tavuk, kavurma): leke'den daha yumuşak."""
    rr = random.Random(tohum); f = [rr.uniform(0, 6.28) for _ in range(3)]
    return [(x + r * en * math.cos(a) * (1 + 0.12 * math.sin(2 * a + f[0]) + 0.08 * math.sin(3 * a + f[1])),
             y + r * math.sin(a) * (1 + 0.1 * math.sin(2 * a + f[2]))) for a in (i / 32 * 6.283 for i in range(32))]


def nokta_dagit(n, merkez, r, tohum):
    rr = random.Random(tohum)
    out = []
    while len(out) < n:
        x = rr.uniform(-r, r); y = rr.uniform(-r, r)
        if x * x + y * y < r * r:
            out.append((merkez[0] + x, merkez[1] + y))
    return out


def tirtikli_yaprak(c, x, y, boy, aci, renk, dis=7):
    """Roka gibi kenarları dişli yaprak."""
    nok = []
    for i in range(41):
        t = i / 40; a = -boy / 2 + boy * t
        en = math.sin(math.pi * t) * boy * 0.22 * (1.0 + 0.45 * (1 if (i // 3) % 2 else -0.4))
        nok.append((a, en))
    pts = [(x + a * math.cos(aci) - b * math.sin(aci), y + a * math.sin(aci) + b * math.cos(aci)) for a, b in nok] + \
          [(x + a * math.cos(aci) + b * math.sin(aci), y + a * math.sin(aci) - b * math.cos(aci)) for a, b in reversed(nok)]
    c.sekil('poly', pts, renk, golge=0.2, isik=0.3, kay=2)
    c.cizgi([x - boy * 0.42 * math.cos(aci), y - boy * 0.42 * math.sin(aci), x + boy * 0.42 * math.cos(aci),
             y + boy * 0.42 * math.sin(aci)], acik(renk, 0.35), 1.2)


def genis_yaprak(c, x, y, boy, aci, renk):
    """Ispanak gibi geniş, yuvarlak uçlu yaprak (ciz.yaprak'ın rengi değişebilen hâli)."""
    nok = []
    for i in range(21):
        t = i / 20; a = -boy / 2 + boy * t; en = math.sin(math.pi * t) ** 0.7 * boy * 0.38
        nok.append((a, en))
    pts = [(x + a * math.cos(aci) - b * math.sin(aci), y + a * math.sin(aci) + b * math.cos(aci)) for a, b in nok] + \
          [(x + a * math.cos(aci) + b * math.sin(aci), y + a * math.sin(aci) - b * math.cos(aci)) for a, b in reversed(nok)]
    c.sekil('poly', pts, renk, golge=0.22, isik=0.3, kay=2)
    c.cizgi([x - boy * 0.45 * math.cos(aci), y - boy * 0.45 * math.sin(aci), x + boy * 0.4 * math.cos(aci),
             y + boy * 0.4 * math.sin(aci)], acik(renk, 0.3), 1.4)


def kavanoz(c, icerik, kapak, etiket):
    c.sekil('kutu', [26, 40, 102, 120], icerik, r=14, golge=0.28, isik=0.3, kay=7)
    c.cizgi([36, 52, 36, 108], hx('ffffff', 150), 4)
    c.sekil('kutu', [30, 22, 98, 42], kapak, r=5, golge=0.25, isik=0.3, kay=3)
    for x in range(36, 96, 8): c.cizgi([x, 25, x, 39], koyu(kapak, 0.15), 1.2)
    c.sekil('kutu', [38, 66, 90, 98], hx('fff8ec'), r=4, golge=0.08, isik=0, kay=2)
    etiket(c)


def sise(c, govde, kapak, uc, etiket=None):
    c.sekil('poly', [(58, 4), (70, 4), (74, 24), (54, 24)], uc, golge=0.2, isik=0.3, kay=2)
    c.sekil('kutu', [44, 20, 84, 38], kapak, r=5, golge=0.2, isik=0.25, kay=3)
    c.sekil('poly', [(40, 36), (88, 36), (100, 54), (100, 112), (94, 122), (34, 122), (28, 112), (28, 54)],
            govde, golge=0.25, isik=0.3, kay=8)
    c.cizgi([38, 56, 38, 110], acik(govde, 0.45), 4)
    if etiket: etiket(c)


# ---------- Soslar ----------
c = Cizim()
def pesto_etiketi(c):
    for x, y, a in ((54, 82, -30), (74, 80, 30)): yaprak(c, x, y, 22, math.radians(a))
kavanoz(c, PESTO, hx('e8c45a'), pesto_etiketi)
for x, y in nokta_dagit(10, (64, 108), 10, 1): c.duz('elips', [x - 2, y - 2, x + 2, y + 2], koyu(PESTO, 0.25))
C['pesto'] = c.kontur()

c = Cizim()
def bbq_etiketi(c):
    c.sekil('elips', [44, 62, 92, 104], hx('f2b632'), golge=0.1, isik=0, kay=3)
    for i in range(3):  # alev
        x = 56 + i * 8
        c.duz('poly', [(x, 98), (x + 4, 76 + (i % 2) * 6), (x + 8, 98)], hx('d7192f'))
    c.duz('kutu', [52, 92, 84, 98], hx('3a2418'), r=2)
sise(c, BBQ, hx('2b1d16'), koyu(BBQ, 0.2), bbq_etiketi)
C['bbq'] = c.kontur()

# ---------- Peynirler ----------
c = Cizim()  # parmesan: ince, açık sarı rendelenmiş yığın
c.sekil('elips', [18, 56, 110, 112], koyu(PARMESAN, 0.1), golge=0.2, isik=0)
c.sekil('elips', [26, 36, 102, 102], PARMESAN, golge=0.12, isik=0.35)
for _ in range(60):
    x = R.randint(30, 98); y = R.randint(40, 100)
    if ((x - 64) / 36) ** 2 + ((y - 70) / 30) ** 2 < 1:
        c.cizgi([x, y, x + R.choice((-4, 4)), y + R.randint(-2, 2)], R.choice([acik(PARMESAN, 0.5), koyu(PARMESAN, 0.15)]), 1.6)
C['parmesan'] = c.kontur()

c = Cizim()  # blok parmesan: kabuklu üçgen dilim
c.sekil('poly', [(14, 98), (112, 98), (60, 22)], PARMESAN, golge=0.15, isik=0.3)
c.sekil('poly', [(14, 98), (112, 98), (112, 114), (14, 114)], hx('c99a3e'), golge=0.1, isik=0.1)
for _ in range(16):
    x = R.randint(40, 86); y = R.randint(60, 92)
    c.duz('elips', [x - 1.5, y - 1, x + 1.5, y + 1], koyu(PARMESAN, 0.2))
c.duz('kutu', [36, 100, 90, 110], hx('8a5a20'), r=2)  # kabuktaki yazı
C['blok_parmesan'] = c.kontur()

def gorgonzola_dilimi(c, x, y, s):
    c.sekil('poly', [(x - 30 * s, y + 18 * s), (x + 30 * s, y + 18 * s), (x + 18 * s, y - 22 * s), (x - 22 * s, y - 14 * s)],
            GORGO, golge=0.15, isik=0.3, kay=3)
    rr = random.Random(int(x * 7 + y))
    for _ in range(5):
        x0 = x + rr.uniform(-20, 14) * s; y0 = y + rr.uniform(-10, 12) * s
        c.cizgi([x0, y0, x0 + rr.uniform(4, 12) * s, y0 + rr.uniform(-6, 6) * s], GORGO_DAMAR, 2.4 * s)
        c.duz('elips', [x0 - 2 * s, y0 - 2 * s, x0 + 2 * s, y0 + 2 * s], koyu(GORGO_DAMAR, 0.2))
c = Cizim(); gorgonzola_dilimi(c, 50, 52, 1.0); gorgonzola_dilimi(c, 78, 86, 1.0)
C['gorgonzola'] = c.kontur()

def beyaz_kup(c, x, y, r):
    c.sekil('kutu', [x - r, y - r, x + r, y + r], BEYAZ, r=r * 0.35, golge=0.18, isik=0.2, kay=2)
c = Cizim()
for x, y, r in ((44, 46, 14), (78, 42, 12), (60, 70, 15), (90, 74, 11), (38, 86, 12), (72, 98, 13)): beyaz_kup(c, x, y, r)
C['beyaz_peynir'] = c.kontur()

c = Cizim()  # blok beyaz peynir: salamuralı kalıp
c.sekil('kutu', [14, 40, 114, 112], BEYAZ, r=8, golge=0.18, isik=0.2, kay=6)
for x, y in ((40, 62), (78, 58), (60, 86), (92, 92), (32, 94)): c.duz('elips', [x - 3, y - 2, x + 3, y + 2], koyu(BEYAZ, 0.1))
C['blok_beyaz_peynir'] = c.kontur()

# ---------- Etler ----------
def salam_dilimi(c, x, y, r):
    c.sekil('elips', [x - r, y - r, x + r, y + r], SALAM, golge=0.22, isik=0.2, kay=2)
    c.duz('elips', [x - r + 2, y - r + 2, x + r - 2, y + r - 2], acik(SALAM, 0.08))
    rr = random.Random(int(x + y * 3))
    for _ in range(int(r / 2.2)):
        a = rr.uniform(0, 6.28); d = rr.uniform(0, r * 0.7)
        cx = x + d * math.cos(a); cy = y + d * math.sin(a)
        c.duz('elips', [cx - 1.6, cy - 1.6, cx + 1.6, cy + 1.6], SALAM_YAG)
c = Cizim(); salam_dilimi(c, 44, 46, 22); salam_dilimi(c, 84, 60, 22); salam_dilimi(c, 54, 90, 22)
C['salam'] = c.kontur()

c = Cizim()  # bütün salam: ipli çubuk
c.sekil('kutu', [12, 46, 116, 86], SALAM, r=20, golge=0.25, isik=0.25, kay=5)
c.sekil('elips', [100, 46, 118, 86], acik(SALAM, 0.1), golge=0.1, isik=0)
for x, y in nokta_dagit(8, (108, 66), 7, 3): c.duz('elips', [x - 1.2, y - 1.2, x + 1.2, y + 1.2], SALAM_YAG)
for x in (34, 58, 82): c.cizgi([x, 46, x - 3, 86], hx('f4ead6'), 1.6)
c.cizgi([12, 66, 2, 56], hx('f4ead6'), 2)
C['butun_salam'] = c.kontur()

def jambon_dilimi(c, x, y, s, aci):
    pts = []
    for i in range(24):
        a = i / 24 * 6.283
        rr = (24 + 3 * math.sin(3 * a + aci)) * s
        pts.append((x + rr * math.cos(a) * 1.15, y + rr * math.sin(a) * 0.8))
    c.sekil('poly', pts, JAMBON, golge=0.2, isik=0.3, kay=3)
    c.cizgi([x - 14 * s, y - 4 * s, x + 12 * s, y + 6 * s], hx('fff0ec'), 2.4 * s)
c = Cizim(); jambon_dilimi(c, 52, 50, 1.2, 0); jambon_dilimi(c, 74, 82, 1.2, 1)
C['jambon'] = c.kontur()

def tavuk_parcasi(c, x, y, r, renk=TAVUK):
    c.sekil('poly', yumru(x, y, r, int(x * 3 + y), 1.3), renk, golge=0.25, isik=0.3, kay=2)
    c.cizgi([x - r * 0.6, y - r * 0.15, x + r * 0.5, y + r * 0.2], koyu(renk, 0.2), 1.4)
    c.cizgi([x - r * 0.4, y + r * 0.35, x + r * 0.6, y + r * 0.5], hx('a8662c'), 1.6)  # ızgara izi
c = Cizim()
for x, y in ((42, 44), (82, 42), (60, 72), (92, 82), (38, 92), (70, 100)): tavuk_parcasi(c, x, y, 11)
C['tavuk'] = c.kontur()

c = Cizim()  # çiğ tavuk göğsü
c.sekil('poly', [(16, 70), (30, 36), (70, 24), (108, 40), (114, 72), (90, 102), (44, 106)], CIG_TAVUK, golge=0.2, isik=0.35, kay=6)
c.cizgi([38, 54, 92, 46], acik(CIG_TAVUK, 0.4), 2.5); c.cizgi([36, 78, 96, 74], koyu(CIG_TAVUK, 0.12), 2)
C['butun_tavuk'] = c.kontur()

c = Cizim()  # ton balığı: açılmış konserve
c.sekil('elips', [16, 52, 112, 116], koyu(KUTU, 0.2), golge=0.25, isik=0.2, kay=5)
c.sekil('kutu', [16, 70, 112, 98], koyu(KUTU, 0.1), r=0, golge=0, isik=0)
for y in (78, 88): c.cizgi([18, y, 110, y], koyu(KUTU, 0.3), 1.2)
c.sekil('elips', [16, 40, 112, 84], KUTU, golge=0.15, isik=0.3, kay=3)
c.sekil('elips', [24, 46, 104, 78], TON, golge=0.15, isik=0.2, kay=2)
for x, y in nokta_dagit(14, (64, 62), 26, 4): c.cizgi([x, y, x + 5, y + 2], koyu(TON, 0.2), 1.6)
c.sekil('kutu', [98, 22, 118, 46], KUTU, r=4, golge=0.2, isik=0.2, kay=2)  # kapak halkası
C['ton'] = c.kontur()

def karides_ciz(c, x, y, s, renk, kabuklu):
    for i in range(8):  # kıvrık gövde: üst üste halkalar
        a = math.radians(200 + i * 22)
        cx = x + 20 * s * math.cos(a); cy = y + 20 * s * math.sin(a)
        r = (11 - i * 0.8) * s
        c.sekil('elips', [cx - r, cy - r, cx + r, cy + r], renk if i % 2 == 0 else acik(renk, 0.15), golge=0.15, isik=0.25, kay=2)
    if kabuklu:
        c.sekil('poly', [(x - 26 * s, y - 2 * s), (x - 40 * s, y - 14 * s), (x - 36 * s, y + 4 * s)], koyu(renk, 0.1))  # baş
        c.cizgi([x - 38 * s, y - 10 * s, x - 56 * s, y - 30 * s], koyu(renk, 0.25), 1.4)
        c.cizgi([x - 38 * s, y - 8 * s, x - 58 * s, y - 16 * s], koyu(renk, 0.25), 1.4)
        c.duz('elips', [x - 34 * s, y - 8 * s, x - 30 * s, y - 4 * s], KONTUR)
    tx = x + 20 * s * math.cos(math.radians(200 + 7 * 22)); ty = y + 20 * s * math.sin(math.radians(200 + 7 * 22))
    c.sekil('poly', [(tx, ty), (tx + 10 * s, ty + 8 * s), (tx + 2 * s, ty + 12 * s)], hx('e2552e') if kabuklu else koyu(renk, 0.1))
c = Cizim(); karides_ciz(c, 52, 58, 1.1, KARIDES, False); karides_ciz(c, 80, 84, 0.9, KARIDES, False)
C['karides'] = c.kontur()
c = Cizim(); karides_ciz(c, 72, 70, 1.6, hx('c8806a'), True)
for i in range(4):
    a = math.radians(210 + i * 30)
    c.cizgi([72 + 28 * math.cos(a), 70 + 28 * math.sin(a), 72 + 20 * math.cos(a), 70 + 20 * math.sin(a)], koyu(hx('c8806a'), 0.3), 1.6)
C['butun_karides'] = c.kontur()

c = Cizim()  # kavurma: koyu, kızarmış et parçaları
for x, y in ((42, 44), (74, 40), (58, 66), (90, 68), (40, 88), (72, 94)):
    c.sekil('poly', yumru(x, y, 10, int(x + y), 1.2), KAVURMA, golge=0.3, isik=0.25, kay=2)
    c.parlama(x - 3, y - 4, 2.5, 120)
C['kavurma'] = c.kontur()

def pastirma_dilimi(c, x0, y0, x1, y1, w):
    c.cizgi([x0, y0, x1, y1], COREK, w + 5)
    c.cizgi([x0, y0, x1, y1], PASTIRMA, w)
    c.cizgi([x0 + 3, y0 + 1, x1 - 3, y1 + 1], acik(PASTIRMA, 0.25), 1.6)
c = Cizim()
pastirma_dilimi(c, 20, 40, 100, 30, 18); pastirma_dilimi(c, 24, 72, 108, 64, 18); pastirma_dilimi(c, 20, 102, 96, 96, 16)
C['pastirma'] = c.kontur()

# ---------- Sebzeler ----------
def sogan_halkasi(c, x, y, r):
    m = c.maske('elips', [x - r, y - r, x + r, y + r]); ic = c.maske('elips', [x - r * 0.72, y - r * 0.72, x + r * 0.72, y + r * 0.72])
    c.boya(ImageChops.subtract(m, ic), SOGAN, 0.15, 0.3, 2)
    m2 = c.maske('elips', [x - r * 0.6, y - r * 0.6, x + r * 0.6, y + r * 0.6]); ic2 = c.maske('elips', [x - r * 0.4, y - r * 0.4, x + r * 0.4, y + r * 0.4])
    c.boya(ImageChops.subtract(m2, ic2), SOGAN_IC, 0.1, 0.2, 1)
c = Cizim(); sogan_halkasi(c, 44, 48, 24); sogan_halkasi(c, 84, 60, 22); sogan_halkasi(c, 56, 92, 20)
C['sogan'] = c.kontur()

c = Cizim()  # bütün soğan: kabuklu, uçlu
c.sekil('poly', [(64, 8), (72, 30), (56, 30)], hx('8a5a2a'), golge=0.1, isik=0.2)
c.sekil('elips', [20, 26, 108, 118], hx('b0703c'), golge=0.28, isik=0.3, kay=8)
for x in (40, 64, 88): c.cizgi([x, 32 + abs(x - 64) * 0.4, x + (x - 64) * 0.3, 112 - abs(x - 64) * 0.3], koyu(hx('b0703c'), 0.2), 2)
c.parlama(44, 52, 7, 140)
C['butun_sogan'] = c.kontur()

def ananas_parcasi(c, x, y, r):
    c.sekil('poly', [(x - r, y - r * 0.4), (x + r, y - r), (x + r * 0.8, y + r), (x - r * 0.8, y + r * 0.8)], ANANAS, golge=0.2, isik=0.35, kay=2)
    c.cizgi([x - r * 0.6, y, x + r * 0.6, y - r * 0.3], acik(ANANAS, 0.4), 1.4)
c = Cizim()
for x, y in ((42, 44), (76, 40), (58, 70), (90, 72), (42, 94), (76, 98)): ananas_parcasi(c, x, y, 12)
C['ananas'] = c.kontur()

c = Cizim()  # bütün ananas
for a in (-40, -15, 10, 35): c.sekil('poly', [(64, 44), (64 + 30 * math.sin(math.radians(a)) - 6, 6), (64 + 30 * math.sin(math.radians(a)) + 6, 6)], hx('3c8f3a'), golge=0.15, isik=0.25)
c.sekil('elips', [30, 36, 98, 124], ANANAS_KABUK, golge=0.28, isik=0.3, kay=7)
for sx in range(36, 96, 10):
    for sy in range(44, 120, 12):
        x = sx + (5 if (sy // 12) % 2 else 0); y = sy
        if ((x - 64) / 30) ** 2 + ((y - 80) / 40) ** 2 < 0.8:
            c.duz('poly', [(x, y - 5), (x + 4, y), (x, y + 5), (x - 4, y)], koyu(ANANAS_KABUK, 0.25))
            c.duz('elips', [x - 1, y - 1, x + 1, y + 1], hx('ffd54a'))
C['butun_ananas'] = c.kontur()

c = Cizim()
for x, y, a in ((44, 50, -30), (80, 46, 25), (60, 86, -80), (88, 86, 50)): tirtikli_yaprak(c, x, y, 48, math.radians(a), ROKA)
C['roka'] = c.kontur()

def jalapeno_halkasi(c, x, y, r):
    m = c.maske('elips', [x - r, y - r, x + r, y + r]); ic = c.maske('elips', [x - r * 0.7, y - r * 0.7, x + r * 0.7, y + r * 0.7])
    c.boya(ImageChops.subtract(m, ic), JALAPENO, 0.2, 0.3, 2)
    c.duz('elips', [x - r * 0.68, y - r * 0.68, x + r * 0.68, y + r * 0.68], hx('cfe3a0'))
    for a in range(0, 360, 72):
        cx = x + r * 0.32 * math.cos(math.radians(a)); cy = y + r * 0.32 * math.sin(math.radians(a))
        c.duz('elips', [cx - 1.8, cy - 1.8, cx + 1.8, cy + 1.8], hx('f6f1d0'))
c = Cizim(); jalapeno_halkasi(c, 44, 46, 20); jalapeno_halkasi(c, 84, 56, 20); jalapeno_halkasi(c, 58, 90, 20)
C['jalapeno'] = c.kontur()
c = Cizim()  # bütün jalapeño
ust = [(24 + t * 86, 44 + 50 * t * t - 6 * math.sin(t * 3.14)) for t in (i / 20 for i in range(21))]
kal = [18 * (1 - t ** 3) + 2 for t in (i / 20 for i in range(21))]
c.sekil('poly', [(x, y - k / 2) for (x, y), k in zip(ust, kal)] + [(x, y + k / 2) for (x, y), k in reversed(list(zip(ust, kal)))],
        JALAPENO, golge=0.28, isik=0.35, kay=5)
c.sekil('kutu', [10, 36, 28, 52], hx('7a9a3a'), r=4, golge=0.2, isik=0.2, kay=2)
c.cizgi([12, 44, 4, 30], hx('6b8a32'), 3)
c.parlama(46, 44, 5, 150)
C['butun_jalapeno'] = c.kontur()

c = Cizim()
for x, y, a in ((44, 52, -40), (82, 48, 30), (58, 88, -95), (90, 88, 60)): genis_yaprak(c, x, y, 50, math.radians(a), ISPANAK)
C['ispanak'] = c.kontur()

def sahanda_yumurta(c, x, y, s):
    c.sekil('poly', leke(x, y, 30 * s, int(x)), YUMURTA_AK, golge=0.12, isik=0.2, kay=3)
    c.sekil('elips', [x - 11 * s, y - 11 * s, x + 11 * s, y + 11 * s], YUMURTA_SARI, golge=0.25, isik=0.35, kay=2)
    c.parlama(x - 4 * s, y - 4 * s, 3 * s, 180)
c = Cizim(); sahanda_yumurta(c, 64, 64, 1.45)
C['yumurta'] = c.kontur()
c = Cizim()  # bütün yumurta
c.sekil('elips', [34, 16, 94, 116], KABUK, golge=0.25, isik=0.35, kay=7)
c.parlama(50, 40, 7, 160)
C['butun_yumurta'] = c.kontur()

def patlican_dilimi(c, x, y, r):
    c.sekil('elips', [x - r, y - r, x + r, y + r], PATLICAN, golge=0.2, isik=0.2, kay=2)
    c.duz('elips', [x - r + 3, y - r + 3, x + r - 3, y + r - 3], PATLICAN_IC)
    for a in range(0, 360, 45):
        cx = x + r * 0.45 * math.cos(math.radians(a)); cy = y + r * 0.45 * math.sin(math.radians(a))
        c.duz('elips', [cx - 1.4, cy - 1.4, cx + 1.4, cy + 1.4], hx('c8b27a'))
c = Cizim(); patlican_dilimi(c, 44, 46, 22); patlican_dilimi(c, 84, 58, 22); patlican_dilimi(c, 56, 90, 22)
C['patlican'] = c.kontur()
c = Cizim()  # bütün patlıcan
c.sekil('poly', leke(70, 76, 36, 5), PATLICAN, golge=0.28, isik=0.35, kay=7)
c.sekil('poly', [(20, 30), (44, 26), (54, 44), (36, 52)], hx('4c7a2a'), golge=0.15, isik=0.2)
c.parlama(60, 60, 8, 150)
C['butun_patlican'] = c.kontur()

def enginar_parcasi(c, x, y, r):
    c.sekil('poly', [(x - r, y + r * 0.6), (x, y - r), (x + r, y + r * 0.6)], ENGINAR, golge=0.2, isik=0.3, kay=2)
    c.sekil('poly', [(x - r * 0.6, y + r * 0.6), (x, y - r * 0.3), (x + r * 0.6, y + r * 0.6)], hx('e7e2a8'), golge=0, isik=0.1)
c = Cizim()
for x, y in ((44, 48), (80, 44), (60, 78), (92, 82), (36, 90)): enginar_parcasi(c, x, y, 16)
C['enginar'] = c.kontur()
c = Cizim()  # bütün enginar: üst üste yapraklar
c.sekil('kutu', [57, 104, 71, 124], hx('6d8f3e'), r=3, golge=0.2, isik=0.2, kay=2)
c.sekil('elips', [22, 24, 106, 112], koyu(ENGINAR, 0.15), golge=0.28, isik=0.2, kay=6)
for y, dx, n in ((98, 15, 4), (82, 14, 5), (64, 14, 5), (46, 15, 4), (32, 0, 1)):
    for i in range(n):
        x = 64 + (i - (n - 1) / 2) * dx * (1.2 if n > 1 else 0)
        if ((x - 64) / 40) ** 2 + ((y - 68) / 42) ** 2 > 1: continue
        c.sekil('poly', [(x - 10, y + 6), (x - 9, y - 6), (x, y - 13), (x + 9, y - 6), (x + 10, y + 6)],
                acik(ENGINAR, 0.08 * (98 - y) / 16), golge=0.22, isik=0.25, kay=2)
        c.duz('poly', [(x - 2, y - 10), (x, y - 15), (x + 2, y - 10)], hx('6b3a5e'))
C['butun_enginar'] = c.kontur()

# ---------- İstasyonlar ----------
c = Cizim()  # soyacak: tahta üstünde Y biçimli soyacak ve kabuk kıvrımı
c.sekil('kutu', [10, 30, 118, 110], hx('c99556'), r=10, golge=0.25, isik=0.2, kay=6)
for y in (52, 72, 90): c.cizgi([20, y, 108, y + 2], koyu(hx('c99556'), 0.12), 1.2)
c.sekil('kutu', [56, 66, 72, 112], hx('d7192f'), r=6, golge=0.25, isik=0.3, kay=3)  # sap
c.cizgi([64, 68, 40, 34], METAL, 4); c.cizgi([64, 68, 88, 34], METAL, 4)
c.sekil('kutu', [36, 26, 92, 36], hx('e9edf1'), r=3, golge=0.2, isik=0.4, kay=2)  # ağız
c.cizgi([42, 31, 86, 31], koyu(METAL, 0.4), 1.2)
for i in range(6):  # kabuk kıvrımı
    a = math.radians(i * 60)
    c.duz('elips', [96 + 8 * math.cos(a) - 3, 92 + 6 * math.sin(a) - 3, 96 + 8 * math.cos(a) + 3, 92 + 6 * math.sin(a) + 3], hx('b0703c'))
C['soyacak'] = c.kontur()

c = Cizim()  # tava: dökme demir, kısa saplı
c.sekil('kutu', [92, 56, 126, 72], hx('3a2418'), r=6, golge=0.2, isik=0.2, kay=2)
c.sekil('elips', [8, 22, 104, 118], hx('3c3c3f'), golge=0.3, isik=0.3, kay=6)
c.sekil('elips', [18, 32, 94, 108], hx('2a2a2d'), golge=0, isik=0.15, kay=4)
c.parlama(40, 50, 8, 90)
for x, y in ((48, 82), (70, 62), (64, 90)): c.duz('elips', [x - 4, y - 3, x + 4, y + 3], hx('e9b949', 150))  # yağ
C['tava'] = c.kontur()

# ---------- Pizzanın üstündeki katmanlar ----------
def sos_katmani(renk, tohum):
    c = Cizim(); c.sekil('poly', leke(64, 64, 40, tohum), renk, golge=0.25, isik=0.2, kay=5)
    c.parlama(46, 44, 5, 150)
    return c
c = sos_katmani(PESTO, 5)
for x, y in nokta_dagit(30, (64, 64), 34, 6): c.duz('elips', [x - 1.6, y - 1.6, x + 1.6, y + 1.6], koyu(PESTO, 0.3))
C['ustu_pesto'] = c.kontur(1.5)
c = sos_katmani(hx('7a2e16'), 8)
for a0, r in ((200, 24), (20, 16), (110, 30)):
    yay = [(64 + r * math.cos(math.radians(a)), 64 + r * math.sin(math.radians(a))) for a in range(a0, a0 + 70, 5)]
    for (x1, y1), (x2, y2) in zip(yay, yay[1:]): c.cizgi([x1, y1, x2, y2], koyu(BBQ, 0.2), 2.6)
C['ustu_bbq'] = c.kontur(1.5)

def serp(ciz, yerler):
    c = Cizim()
    for x, y in yerler: ciz(c, x, y)
    return c
C['ustu_parmesan'] = serp(lambda c, x, y: c.cizgi([x, y, x + 4, y + 1], hx('fff3c0'), 1.8), nokta_dagit(40, (64, 64), 38, 9)).kontur(0.8)
C['ustu_gorgonzola'] = serp(lambda c, x, y: (c.sekil('poly', leke(x, y, 6, int(x)), GORGO, golge=0.1, isik=0.2, kay=1),
                                            c.cizgi([x - 3, y, x + 3, y + 1], GORGO_DAMAR, 1.4)),
                            ((44, 40), (84, 46), (36, 70), (70, 76), (52, 98), (92, 88))).kontur(1.2)
C['ustu_beyaz_peynir'] = serp(lambda c, x, y: beyaz_kup(c, x, y, 5), ((50, 34), (78, 38), (28, 58), (100, 62), (60, 66), (40, 92), (86, 96))).kontur(1.2)
C['ustu_salam'] = serp(lambda c, x, y: salam_dilimi(c, x, y, 11), ((46, 40), (84, 44), (64, 70), (40, 92), (88, 90))).kontur(1.5)
C['ustu_jambon'] = serp(lambda c, x, y: jambon_dilimi(c, x, y, 0.45, x), ((52, 46), (82, 62), (48, 82), (78, 94))).kontur(1.3)
C['ustu_tavuk'] = serp(lambda c, x, y: tavuk_parcasi(c, x, y, 5.5), ((40, 52), (68, 42), (92, 54), (56, 78), (84, 82), (40, 90), (66, 100))).kontur(1.2)
C['ustu_kavurma'] = serp(lambda c, x, y: c.sekil('poly', yumru(x, y, 5.5, int(x + y), 1.2), KAVURMA, golge=0.3, isik=0.25, kay=1),
                         ((42, 46), (70, 40), (94, 60), (58, 70), (36, 80), (80, 86), (58, 100))).kontur(1.2)
C['ustu_pastirma'] = serp(lambda c, x, y: pastirma_dilimi(c, x - 12, y, x + 12, y - 4, 6), ((54, 44), (84, 60), (44, 74), (74, 92))).kontur(1.2)
C['ustu_ton'] = serp(lambda c, x, y: [c.cizgi([x + dx, y + dy, x + dx + 4, y + dy + 1], koyu(TON, 0.05), 2.2) for dx, dy in ((-3, -2), (2, 1), (-1, 3), (3, -3))],
                     ((46, 44), (80, 40), (62, 66), (40, 86), (88, 82), (66, 98))).kontur(1.0)
C['ustu_karides'] = serp(lambda c, x, y: karides_ciz(c, x, y, 0.42, KARIDES, False), ((48, 46), (88, 56), (60, 84), (36, 74))).kontur(1.2)
C['ustu_sogan'] = serp(lambda c, x, y: sogan_halkasi(c, x, y, 7), ((40, 40), (64, 30), (96, 44), (30, 76), (98, 78), (54, 100), (80, 102))).kontur(1.0)
C['ustu_ananas'] = serp(lambda c, x, y: ananas_parcasi(c, x, y, 5), ((50, 54), (76, 48), (88, 74), (62, 84), (40, 72), (74, 100), (46, 96))).kontur(1.0)
C['ustu_roka'] = serp(lambda c, x, y: tirtikli_yaprak(c, x, y, 22, math.radians((x * 7) % 180), ROKA), ((48, 52), (76, 46), (62, 70), (86, 80), (44, 86), (68, 96))).kontur(1.0)
C['ustu_jalapeno'] = serp(lambda c, x, y: jalapeno_halkasi(c, x, y, 6), ((56, 34), (84, 70), (34, 60), (68, 52), (44, 100), (96, 92))).kontur(1.0)
C['ustu_ispanak'] = serp(lambda c, x, y: genis_yaprak(c, x, y, 20, math.radians((x * 5) % 180), ISPANAK), ((44, 44), (84, 40), (40, 78), (90, 74), (62, 98))).kontur(1.0)
C['ustu_yumurta'] = serp(lambda c, x, y: sahanda_yumurta(c, x, y, 0.55), ((64, 64),)).kontur(1.2)
C['ustu_patlican'] = serp(lambda c, x, y: patlican_dilimi(c, x, y, 10), ((42, 44), (86, 48), (36, 84), (90, 88))).kontur(1.2)
C['ustu_enginar'] = serp(lambda c, x, y: enginar_parcasi(c, x, y, 7), ((52, 40), (94, 56), (30, 62), (72, 80), (50, 96))).kontur(1.0)

if __name__ == '__main__':
    hedef = sys.argv[1]; os.makedirs(hedef, exist_ok=True)
    son = {ad: c.bitir() for ad, c in C.items()}
    for ad, im in son.items():
        im.save(os.path.join(hedef, ad + '.png'))
    if len(sys.argv) > 2:  # önizleme: kırmızı-beyaz karelerde malzemeler, altta örnek pizzalar
        eski = sys.argv[3] if len(sys.argv) > 3 else hedef
        def al(ad):
            return son[ad] if ad in son else Image.open(os.path.join(eski, ad + '.png')).convert('RGBA')
        adlar = [a for a in son if not a.startswith('ustu_')]
        pizzalar = [['ustu_sos', 'ustu_peynir', 'ustu_salam'], ['ustu_bbq', 'ustu_peynir', 'ustu_tavuk', 'ustu_sogan'],
                    ['ustu_sos', 'ustu_peynir', 'ustu_jambon', 'ustu_ananas'], ['ustu_pesto', 'ustu_peynir', 'ustu_domates'],
                    ['ustu_sos', 'ustu_peynir', 'ustu_ispanak', 'ustu_yumurta'], ['ustu_sos', 'ustu_peynir', 'ustu_jambon', 'ustu_roka', 'ustu_parmesan'],
                    ['ustu_sos', 'ustu_karides', 'ustu_ton', 'ustu_domates'], ['ustu_peynir', 'ustu_gorgonzola', 'ustu_parmesan', 'ustu_beyaz_peynir']]
        kol = 8; P = 96; sat = (len(adlar) + len(pizzalar) + kol - 1) // kol
        on = Image.new('RGBA', (kol * (P + 6), sat * (P + 6)), (43, 29, 22, 255))
        for i, ad in enumerate(adlar + ['P%d' % j for j in range(len(pizzalar))]):
            x = (i % kol) * (P + 6); y = (i // kol) * (P + 6)
            on.alpha_composite(al('zemin_beyaz' if i % 2 else 'zemin_kirmizi').resize((P, P), Image.LANCZOS), (x, y))
            katlar = [ad] if not ad.startswith('P') or ad in son else ['hamur'] + pizzalar[int(ad[1:])]
            for k in katlar: on.alpha_composite(al(k).resize((P, P), Image.LANCZOS), (x, y))
        on.convert('RGB').save(sys.argv[2])
    print(len(son), 'çizim')
