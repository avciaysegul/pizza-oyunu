"""51-100. bölümlerin malzemeleri ve istasyonları (ızgara, havan), ciz.py ile aynı tarzda (128x128).

    python yuz_pizza_malzemeleri.py ../../varliklar/cizimler onizleme.png

Yalnızca bu çizimleri yazar; eski çizimlere dokunmaz.
"""
import sys, os, math, random
from PIL import Image
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from ciz import Cizim, hx, acik, koyu, leke, METAL
from yeni_malzemeler import yumru, nokta_dagit, serp, genis_yaprak

R = random.Random(23)
C = {}

KIYMA = hx('7a4a32'); CIG_ET = hx('d9707a'); KOFTE = hx('6b3b26'); SOSIS = hx('c9714a'); CIG_SOSIS = hx('e89a8f')
HINDI = hx('e8b0a0'); PEPPERONI = hx('b8321f'); KASAR = hx('f7d774'); CHEDDAR = hx('f29b2a'); BUFALA = hx('fdfdf6')
RICOTTA = hx('f6f1e3'); KABAK = hx('4f8a2e'); KABAK_IC = hx('e9efc4'); BROKOLI = hx('3d7a2a'); KURU_DOMATES = hx('8e2618')
KOZ_BIBER = hx('d0402a'); SARIMSAK = hx('f3ecd8'); KIRMIZI_SOGAN = hx('7e2f64'); KIRMIZI_SOGAN_IC = hx('e9c7e0')
SOMON = hx('f49a6c'); KALAMAR = hx('f1e6d2'); MIDYE = hx('f0a05a'); MIDYE_KABUK = hx('2e2a45'); ANCUEZ = hx('8a7464')
TAS = hx('9a9a96')


# ---------- Etler ----------
def kiyma_yigini(c, x, y, r, renk, n, tohum):
    for px, py in nokta_dagit(n, (x, y), r, tohum):
        c.sekil('poly', yumru(px, py, 4.2, int(px * 13 + py), 1.1), renk, golge=0.3, isik=0.25, kay=1)


c = Cizim()  # kıyma: tavada pişmiş, kahverengi taneler
kiyma_yigini(c, 64, 70, 34, KIYMA, 70, 1)
C['kiyma'] = c.kontur()

c = Cizim()  # çiğ kıyma: kâğıdın üstünde pembe yığın
c.sekil('kutu', [10, 54, 118, 114], hx('f4ead6'), r=4, golge=0.15, isik=0.2, kay=4)
c.sekil('poly', yumru(64, 74, 34, 4, 1.25), CIG_ET, golge=0.2, isik=0.25, kay=4)
for _ in range(40):
    x = R.randint(32, 96); y = R.randint(52, 96)
    if ((x - 64) / 36) ** 2 + ((y - 74) / 30) ** 2 < 0.8:
        c.cizgi([x, y, x + R.choice((-3, 3)), y + R.choice((-2, 2))], R.choice([acik(CIG_ET, 0.35), koyu(CIG_ET, 0.15)]), 1.6)
C['cig_kiyma'] = c.kontur()


def kofte_topu(c, x, y, r, renk, izli):
    c.sekil('elips', [x - r, y - r * 0.9, x + r, y + r * 0.9], renk, golge=0.3, isik=0.3, kay=3)
    if izli:  # ızgara izleri
        for d in (-0.4, 0.15):
            c.cizgi([x - r * 0.7, y + r * d - 3, x + r * 0.7, y + r * d + 3], koyu(renk, 0.45), 2.2)
    else:
        for px, py in nokta_dagit(6, (x, y), r * 0.6, int(x + y)):
            c.duz('elips', [px - 1.5, py - 1.5, px + 1.5, py + 1.5], acik(renk, 0.4))


c = Cizim()
for x, y in ((42, 46), (86, 50), (60, 88)): kofte_topu(c, x, y, 21, KOFTE, True)
C['kofte'] = c.kontur()
c = Cizim()
for x, y in ((42, 46), (86, 50), (60, 88)): kofte_topu(c, x, y, 21, CIG_ET, False)
C['cig_kofte'] = c.kontur()


def sosis_dilimi(c, x, y, r):
    c.sekil('elips', [x - r, y - r, x + r, y + r], koyu(SOSIS, 0.15), golge=0.25, isik=0.2, kay=2)
    c.duz('elips', [x - r + 3, y - r + 3, x + r - 3, y + r - 3], acik(SOSIS, 0.25))


c = Cizim()  # sosis: ızgarada pişmiş, dilimlenmiş ve bir bütün parça
c.sekil('kutu', [14, 22, 114, 50], SOSIS, r=14, golge=0.3, isik=0.25, kay=4)
for x in (36, 58, 80, 100): c.cizgi([x - 4, 26, x + 4, 46], koyu(SOSIS, 0.4), 2)
for x, y in ((38, 78), (74, 72), (56, 102), (94, 98)): sosis_dilimi(c, x, y, 15)
C['sosis'] = c.kontur()

c = Cizim()  # çiğ sosis: birbirine bağlı üç sosis
for i, (x0, y0, x1, y1) in enumerate(((10, 34, 54, 60), (48, 56, 92, 82), (86, 78, 120, 104))):
    pts = [(x0, y0 - 9), (x1, y1 - 9), (x1, y1 + 9), (x0, y0 + 9)]
    c.sekil('kutu', [min(x0, x1), min(y0, y1) - 6, max(x0, x1), max(y0, y1) + 6], CIG_SOSIS, r=14, golge=0.22, isik=0.3, kay=3)
for x, y in ((52, 58), (90, 81)): c.duz('elips', [x - 3, y - 3, x + 3, y + 3], hx('f4ead6'))
C['cig_sosis'] = c.kontur()


def hindi_dilimi(c, x, y, s, aci):
    pts = []
    for i in range(24):
        a = i / 24 * 6.283
        rr = (22 + 3 * math.sin(2 * a + aci)) * s
        pts.append((x + rr * math.cos(a) * 1.2, y + rr * math.sin(a) * 0.75))
    c.sekil('poly', pts, HINDI, golge=0.2, isik=0.3, kay=3)
    c.cizgi([x - 20 * s, y + 10 * s, x + 20 * s, y + 10 * s], hx('b06a4a'), 3 * s)  # füme kenar
    c.cizgi([x - 10 * s, y - 4 * s, x + 12 * s, y - 2 * s], acik(HINDI, 0.5), 2 * s)


c = Cizim(); hindi_dilimi(c, 50, 46, 1.25, 0); hindi_dilimi(c, 78, 84, 1.25, 2)
C['hindi'] = c.kontur()


def pepperoni_dilimi(c, x, y, r):
    c.sekil('elips', [x - r, y - r, x + r, y + r], PEPPERONI, golge=0.3, isik=0.15, kay=2)
    c.duz('elips', [x - r * 0.55, y - r * 0.55, x + r * 0.55, y + r * 0.55], koyu(PEPPERONI, 0.12))  # kıvrılmış ortası
    for px, py in nokta_dagit(4, (x, y), r * 0.7, int(x * 3 + y)):
        c.duz('elips', [px - 1.4, py - 1.4, px + 1.4, py + 1.4], hx('f0a080'))


c = Cizim()
for x, y in ((40, 42), (82, 38), (62, 68), (36, 94), (88, 92)): pepperoni_dilimi(c, x, y, 18)
C['pepperoni'] = c.kontur()


# ---------- Peynirler ----------
def rende_yigini(c, renk, tohum):
    rr = random.Random(tohum)
    c.sekil('elips', [18, 56, 110, 112], koyu(renk, 0.12), golge=0.2, isik=0)
    c.sekil('elips', [26, 36, 102, 102], renk, golge=0.12, isik=0.35)
    for _ in range(55):
        x = rr.randint(30, 98); y = rr.randint(40, 100)
        if ((x - 64) / 36) ** 2 + ((y - 70) / 30) ** 2 < 1:
            c.cizgi([x, y, x + rr.choice((-5, 5)), y + rr.randint(-2, 2)], rr.choice([acik(renk, 0.45), koyu(renk, 0.18)]), 2.2)


c = Cizim(); rende_yigini(c, KASAR, 3); C['kasar'] = c.kontur()
c = Cizim(); rende_yigini(c, CHEDDAR, 4); C['cheddar'] = c.kontur()

c = Cizim()  # blok kaşar: dikdörtgen kalıp, kırmızı mumlu kabuk
c.sekil('kutu', [14, 34, 114, 108], KASAR, r=6, golge=0.15, isik=0.3, kay=6)
c.sekil('kutu', [14, 96, 114, 112], hx('c8102e'), r=4, golge=0.15, isik=0.2, kay=2)
for x, y in ((40, 58), (78, 54), (60, 78), (94, 80)): c.duz('elips', [x - 3, y - 2, x + 3, y + 2], koyu(KASAR, 0.12))
C['blok_kasar'] = c.kontur()

c = Cizim()  # blok cheddar: turuncu takoz
c.sekil('poly', [(14, 96), (104, 96), (116, 60), (30, 52)], CHEDDAR, golge=0.15, isik=0.3)
c.sekil('poly', [(14, 96), (104, 96), (104, 112), (14, 112)], koyu(CHEDDAR, 0.15), golge=0.1, isik=0.1)
c.sekil('poly', [(104, 96), (116, 60), (116, 76), (104, 112)], koyu(CHEDDAR, 0.25), golge=0, isik=0)
C['blok_cheddar'] = c.kontur()


def bufala_topu(c, x, y, r):
    c.sekil('elips', [x - r, y - r, x + r, y + r], BUFALA, golge=0.12, isik=0.2, kay=4)
    c.parlama(x - r * 0.35, y - r * 0.4, r * 0.3, 160)


c = Cizim()
for x, y, r in ((44, 54, 24), (86, 62, 20), (62, 92, 22)): bufala_topu(c, x, y, r)
C['bufala'] = c.kontur()

c = Cizim()  # ricotta: tahta kâsede kaşıkla alınmış yumuşak peynir
c.sekil('elips', [14, 56, 114, 116], hx('b98552'), golge=0.25, isik=0.2, kay=5)
c.sekil('poly', yumru(64, 64, 34, 7, 1.25), RICOTTA, golge=0.1, isik=0.25, kay=4)
for a in range(0, 360, 45):
    x = 64 + 18 * math.cos(math.radians(a)); y = 62 + 12 * math.sin(math.radians(a))
    c.cizgi([x, y, x + 6, y + 2], koyu(RICOTTA, 0.08), 1.6)
C['ricotta'] = c.kontur()


# ---------- Sebzeler ----------
def kabak_dilimi(c, x, y, r):
    c.sekil('elips', [x - r, y - r, x + r, y + r], KABAK, golge=0.2, isik=0.2, kay=2)
    c.duz('elips', [x - r + 3, y - r + 3, x + r - 3, y + r - 3], KABAK_IC)
    for a in range(0, 360, 60):
        px = x + r * 0.35 * math.cos(math.radians(a)); py = y + r * 0.35 * math.sin(math.radians(a))
        c.duz('elips', [px - 1.4, py - 1, px + 1.4, py + 1], hx('c7c98a'))


c = Cizim()
for x, y in ((42, 44), (84, 48), (60, 76), (38, 98), (90, 92)): kabak_dilimi(c, x, y, 17)
C['kabak'] = c.kontur()


def brokoli_parcasi(c, x, y, s):
    c.sekil('kutu', [x - 4 * s, y, x + 4 * s, y + 20 * s], hx('9cc06a'), r=3, golge=0.15, isik=0.2, kay=2)
    for dx, dy, r in ((-9, -4, 9), (9, -4, 9), (0, -12, 10), (0, 0, 9)):
        c.sekil('elips', [x + (dx - r) * s, y + (dy - r) * s, x + (dx + r) * s, y + (dy + r) * s], BROKOLI,
                golge=0.25, isik=0.3, kay=2)
    for px, py in nokta_dagit(6, (x, y - 6 * s), 12 * s, int(x + y)):
        c.duz('elips', [px - 1.5, py - 1.5, px + 1.5, py + 1.5], acik(BROKOLI, 0.3))


c = Cizim()
for x, y in ((40, 50), (88, 52), (64, 88)): brokoli_parcasi(c, x, y, 1.25)
C['brokoli'] = c.kontur()


def kuru_domates(c, x, y, r):
    c.sekil('poly', leke(x, y, r, int(x * 5 + y)), KURU_DOMATES, golge=0.3, isik=0.2, kay=2)
    c.cizgi([x - r * 0.5, y - r * 0.2, x + r * 0.4, y + r * 0.1], koyu(KURU_DOMATES, 0.35), 1.6)
    c.duz('elips', [x - 2, y + 2, x + 2, y + 5], hx('e9b949', 180))  # yağ


c = Cizim()
for x, y in ((42, 44), (86, 46), (62, 72), (38, 96), (88, 94)): kuru_domates(c, x, y, 16)
C['kurudomates'] = c.kontur()


def koz_serit(c, x0, y0, x1, y1, w):
    c.sekil('poly', [(x0, y0 - w), (x1, y1 - w), (x1, y1 + w), (x0, y0 + w)], KOZ_BIBER, golge=0.25, isik=0.3, kay=2)
    for t in (0.2, 0.55, 0.8):
        x = x0 + (x1 - x0) * t; y = y0 + (y1 - y0) * t
        c.duz('elips', [x - 3, y - 2, x + 3, y + 2], hx('3a1d12'))  # közün izi


c = Cizim()
for i, y in enumerate((34, 58, 82, 104)): koz_serit(c, 16 + i * 4, y, 112 - i * 4, y + 6, 8)
C['kozbiber'] = c.kontur()


def sarimsak_disi(c, x, y, s, aci):
    pts = []
    for i in range(20):
        t = i / 19 * math.pi
        pts.append((math.cos(t) * 12 * s, -math.sin(t) * 9 * s - 2 * s))
    pts += [(-12 * s, 2 * s), (12 * s, 2 * s)]
    ca, sa = math.cos(aci), math.sin(aci)
    c.sekil('poly', [(x + a * ca - b * sa, y + a * sa + b * ca) for a, b in pts], SARIMSAK, golge=0.15, isik=0.3, kay=2)


c = Cizim()  # ezilmiş sarımsak: küçük kâsede krem macun, yanında iki diş
c.sekil('elips', [20, 48, 108, 112], hx('c3c8cf'), golge=0.25, isik=0.25, kay=5)
c.sekil('elips', [28, 54, 100, 92], acik(SARIMSAK, 0.2), golge=0.15, isik=0.2, kay=3)
for x, y in nokta_dagit(14, (64, 72), 22, 8): c.duz('elips', [x - 1.6, y - 1.2, x + 1.6, y + 1.2], koyu(SARIMSAK, 0.12))
sarimsak_disi(c, 30, 34, 1.0, -0.3); sarimsak_disi(c, 96, 32, 1.0, 0.4)
C['sarimsak'] = c.kontur()

c = Cizim()  # sarımsak başı
c.sekil('poly', [(64, 14), (74, 30), (104, 50), (110, 82), (92, 108), (64, 114), (36, 108), (18, 82), (24, 50), (54, 30)],
        SARIMSAK, golge=0.18, isik=0.3, kay=6)
for x in (44, 64, 84): c.cizgi([x, 34, x + (x - 64) * 0.3, 110], koyu(SARIMSAK, 0.15), 1.8)
c.cizgi([64, 14, 64, 4], hx('b9a888'), 3)
for x in (52, 64, 76): c.cizgi([x, 114, x, 120], hx('b9a888'), 1.4)
C['butun_sarimsak'] = c.kontur()


def mor_halka(c, x, y, r):
    c.sekil('elips', [x - r, y - r, x + r, y + r], KIRMIZI_SOGAN, golge=0.2, isik=0.25, kay=2)
    c.duz('elips', [x - r + 4, y - r + 4, x + r - 4, y + r - 4], KIRMIZI_SOGAN_IC)
    c.duz('elips', [x - r + 7, y - r + 7, x + r - 7, y + r - 7], acik(KIRMIZI_SOGAN, 0.25))
    c.duz('elips', [x - r + 10, y - r + 10, x + r - 10, y + r - 10], (0, 0, 0, 0))


def mor_halka_seffaf(c, x, y, r):
    mor_halka(c, x, y, r)
    from PIL import ImageDraw
    d = ImageDraw.Draw(c.im)
    k = 4
    d.ellipse([(x - r + 10) * k, (y - r + 10) * k, (x + r - 10) * k, (y + r - 10) * k], fill=(0, 0, 0, 0))


c = Cizim()
for x, y, r in ((44, 46, 24), (86, 58, 22), (56, 92, 20)): mor_halka_seffaf(c, x, y, r)
C['kirmizisogan'] = c.kontur()


# ---------- Deniz ürünleri ----------
def somon_dilimi(c, x, y, s, aci):
    pts = [(-26, -8), (26, -14), (30, 6), (-22, 14)]
    ca, sa = math.cos(aci), math.sin(aci)
    c.sekil('poly', [(x + (a * ca - b * sa) * s, y + (a * sa + b * ca) * s) for a, b in pts], SOMON, golge=0.22, isik=0.3, kay=2)
    for t in (-14, -2, 10, 22):
        a0, b0, a1, b1 = t, -10, t - 6, 12
        c.cizgi([x + (a0 * ca - b0 * sa) * s, y + (a0 * sa + b0 * ca) * s, x + (a1 * ca - b1 * sa) * s,
                 y + (a1 * sa + b1 * ca) * s], acik(SOMON, 0.55), 1.8 * s)


c = Cizim(); somon_dilimi(c, 60, 44, 1.3, -0.1); somon_dilimi(c, 66, 88, 1.3, 0.15)
C['somon'] = c.kontur()


def kalamar_halkasi(c, x, y, r):
    from PIL import ImageDraw
    c.sekil('elips', [x - r, y - r, x + r, y + r], KALAMAR, golge=0.15, isik=0.3, kay=2)
    c.duz('elips', [x - r + 2, y - r + 2, x + r - 2, y + r - 2], hx('e7c7a0'))
    c.duz('elips', [x - r + 4, y - r + 4, x + r - 4, y + r - 4], KALAMAR)
    k = 4
    ImageDraw.Draw(c.im).ellipse([(x - r * 0.5) * k, (y - r * 0.5) * k, (x + r * 0.5) * k, (y + r * 0.5) * k], fill=(0, 0, 0, 0))


c = Cizim()
for x, y, r in ((42, 44, 20), (86, 48, 18), (60, 80, 20), (94, 92, 16), (34, 96, 16)): kalamar_halkasi(c, x, y, r)
C['kalamar'] = c.kontur()


def midye_ici(c, x, y, s):
    c.sekil('elips', [x - 16 * s, y - 10 * s, x + 16 * s, y + 10 * s], MIDYE, golge=0.25, isik=0.3, kay=2)
    c.cizgi([x - 10 * s, y, x + 10 * s, y - 2 * s], koyu(MIDYE, 0.3), 1.6 * s)


def midye_kabugu(c, x, y, s, aci):
    pts = [(0, -24), (12, -14), (14, 8), (6, 24), (-6, 24), (-14, 8), (-12, -14)]
    ca, sa = math.cos(aci), math.sin(aci)
    c.sekil('poly', [(x + (a * ca - b * sa) * s, y + (a * sa + b * ca) * s) for a, b in pts], MIDYE_KABUK, golge=0.25, isik=0.35, kay=3)
    c.cizgi([x - 4 * s * sa, y - 20 * s * ca, x + 6 * s * sa, y + 20 * s * ca], acik(MIDYE_KABUK, 0.3), 1.6)


c = Cizim()
for x, y in ((42, 48), (86, 50), (64, 88)): midye_ici(c, x, y, 1.2)
C['midye'] = c.kontur()
c = Cizim()
for x, y, a in ((44, 60, -0.5), (82, 56, 0.4), (64, 92, 1.4)): midye_kabugu(c, x, y, 1.15, a)
C['butun_midye'] = c.kontur()


def ancuez_fileto(c, x0, y0, x1, y1):
    c.sekil('poly', [(x0, y0 - 4), (x1, y1 - 6), (x1 + 6, y1), (x1, y1 + 6), (x0, y0 + 4)], ANCUEZ, golge=0.2, isik=0.35, kay=2)
    c.cizgi([x0 + 4, y0, x1 - 2, y1], acik(ANCUEZ, 0.55), 1.4)


c = Cizim()
for y in (36, 60, 84, 106): ancuez_fileto(c, 18, y, 104, y - 8)
C['ancuez'] = c.kontur()


# ---------- İstasyonlar ----------
c = Cizim()  # ızgara: korlar üstünde metal ızgara
c.sekil('kutu', [8, 24, 120, 116], hx('3a3a3a'), r=8, golge=0.3, isik=0.2, kay=6)
c.sekil('kutu', [16, 32, 112, 108], hx('1f1f1f'), r=4, golge=0, isik=0, kay=2)
for x, y in nokta_dagit(18, (64, 70), 40, 2):
    c.duz('elips', [x - 5, y - 4, x + 5, y + 4], R.choice([hx('ff8a1c'), hx('d7452a'), hx('ffb43c')]))
for x in range(22, 112, 12): c.cizgi([x, 34, x, 106], METAL, 3)
c.cizgi([16, 34, 112, 34], METAL, 3); c.cizgi([16, 106, 112, 106], METAL, 3)
C['izgara'] = c.kontur()

c = Cizim()  # havan: taş kâse ve tokmak
c.sekil('poly', [(14, 58), (114, 58), (104, 98), (84, 114), (44, 114), (24, 98)], TAS, golge=0.3, isik=0.25, kay=6)
c.sekil('elips', [14, 48, 114, 70], acik(TAS, 0.15), golge=0.1, isik=0.2, kay=3)
c.sekil('elips', [24, 52, 104, 66], koyu(TAS, 0.35), golge=0, isik=0, kay=2)
c.sekil('kutu', [66, 10, 84, 64], hx('b8743a'), r=8, golge=0.25, isik=0.3, kay=3)
C['havan'] = c.kontur()


# ---------- Pizzanın üstündeki katmanlar ----------
C['ustu_kiyma'] = serp(lambda c, x, y: c.sekil('poly', yumru(x, y, 3.6, int(x * 7 + y), 1.1), KIYMA, golge=0.3, isik=0.2, kay=1),
                       nokta_dagit(34, (64, 64), 40, 21)).kontur(1.0)
C['ustu_kofte'] = serp(lambda c, x, y: kofte_topu(c, x, y, 8, KOFTE, True), ((46, 42), (86, 52), (40, 80), (78, 88), (62, 64))).kontur(1.2)
C['ustu_sosis'] = serp(lambda c, x, y: sosis_dilimi(c, x, y, 7), ((38, 50), (66, 36), (96, 56), (54, 76), (86, 92), (40, 100))).kontur(1.2)
C['ustu_hindi'] = serp(lambda c, x, y: hindi_dilimi(c, x, y, 0.45, x), ((54, 40), (88, 70), (44, 86))).kontur(1.2)
C['ustu_pepperoni'] = serp(lambda c, x, y: pepperoni_dilimi(c, x, y, 9), ((44, 38), (80, 36), (100, 64), (62, 62), (32, 70), (52, 96), (86, 94))).kontur(1.3)
C['ustu_kasar'] = serp(lambda c, x, y: c.cizgi([x, y, x + 5, y + 1], acik(KASAR, 0.1), 2.2), nokta_dagit(50, (64, 64), 40, 31)).kontur(0.8)
C['ustu_cheddar'] = serp(lambda c, x, y: c.cizgi([x, y, x + 5, y + 1], CHEDDAR, 2.2), nokta_dagit(40, (64, 64), 38, 32)).kontur(0.8)
C['ustu_bufala'] = serp(lambda c, x, y: bufala_topu(c, x, y, 9), ((48, 44), (88, 46), (64, 72), (40, 92), (90, 90))).kontur(1.2)
C['ustu_ricotta'] = serp(lambda c, x, y: c.sekil('poly', yumru(x, y, 7, int(x + y), 1.2), RICOTTA, golge=0.1, isik=0.2, kay=1),
                         ((58, 36), (34, 58), (98, 46), (76, 76), (46, 100), (94, 96))).kontur(1.0)
C['ustu_kabak'] = serp(lambda c, x, y: kabak_dilimi(c, x, y, 8), ((36, 44), (70, 34), (100, 60), (58, 84), (30, 84), (84, 100))).kontur(1.1)
C['ustu_brokoli'] = serp(lambda c, x, y: brokoli_parcasi(c, x, y, 0.5), ((46, 48), (86, 42), (36, 86), (96, 84), (66, 100))).kontur(1.0)
C['ustu_kurudomates'] = serp(lambda c, x, y: kuru_domates(c, x, y, 7), ((50, 32), (94, 40), (30, 66), (72, 60), (56, 92), (96, 96))).kontur(1.0)
C['ustu_kozbiber'] = serp(lambda c, x, y: koz_serit(c, x - 11, y, x + 11, y + 3, 3.5), ((50, 46), (86, 64), (44, 82), (78, 98))).kontur(1.0)
C['ustu_sarimsak'] = serp(lambda c, x, y: c.duz('elips', [x - 2.5, y - 2, x + 2.5, y + 2], acik(SARIMSAK, 0.1)), nokta_dagit(26, (64, 64), 40, 33)).kontur(0.8)
C['ustu_kirmizisogan'] = serp(lambda c, x, y: mor_halka_seffaf(c, x, y, 7.5) if False else c.sekil('elips', [x - 7, y - 7, x + 7, y + 7], KIRMIZI_SOGAN, golge=0.2, isik=0.25, kay=1),
                              ((44, 34), (98, 52), (28, 70), (62, 56), (82, 92), (46, 98))).kontur(1.0)
C['ustu_somon'] = serp(lambda c, x, y: somon_dilimi(c, x, y, 0.42, x / 30), ((52, 40), (88, 58), (44, 78), (76, 96))).kontur(1.1)
C['ustu_kalamar'] = serp(lambda c, x, y: kalamar_halkasi(c, x, y, 7.5), ((42, 46), (76, 38), (100, 70), (58, 72), (34, 92), (80, 100))).kontur(1.1)
C['ustu_midye'] = serp(lambda c, x, y: midye_ici(c, x, y, 0.45), ((50, 44), (90, 48), (40, 76), (74, 72), (60, 100), (96, 92))).kontur(1.1)
C['ustu_ancuez'] = serp(lambda c, x, y: ancuez_fileto(c, x - 12, y, x + 10, y - 3), ((54, 38), (90, 66), (40, 70), (68, 96))).kontur(1.0)

# Pizzanın üstündeki kırmızı soğan da halka olsun: ortası boş elipsler.
for ad, r in (('ustu_kirmizisogan', 7),):
    c = Cizim()
    for x, y in ((44, 34), (98, 52), (28, 70), (62, 56), (82, 92), (46, 98)):
        c.sekil('elips', [x - r, y - r, x + r, y + r], KIRMIZI_SOGAN, golge=0.2, isik=0.25, kay=1)
        from PIL import ImageDraw
        ImageDraw.Draw(c.im).ellipse([(x - r + 2.6) * 4, (y - r + 2.6) * 4, (x + r - 2.6) * 4, (y + r - 2.6) * 4], fill=(0, 0, 0, 0))
    C[ad] = c.kontur(1.0)

if __name__ == '__main__':
    hedef = sys.argv[1]; os.makedirs(hedef, exist_ok=True)
    son = {ad: c.bitir() for ad, c in C.items()}
    for ad, im in son.items():
        im.save(os.path.join(hedef, ad + '.png'))
    if len(sys.argv) > 2:  # önizleme: kırmızı-beyaz karelerde malzemeler, altta örnek pizzalar
        def al(ad):
            return son[ad] if ad in son else Image.open(os.path.join(hedef, ad + '.png')).convert('RGBA')
        adlar = [a for a in son if not a.startswith('ustu_')]
        pizzalar = [['ustu_sos', 'ustu_kasar', 'ustu_kofte', 'ustu_kozbiber', 'ustu_sarimsak'],
                    ['ustu_sos', 'ustu_bufala', 'ustu_pepperoni', 'ustu_mantar'],
                    ['ustu_pesto', 'ustu_ricotta', 'ustu_kabak', 'ustu_brokoli'],
                    ['ustu_sos', 'ustu_kalamar', 'ustu_midye', 'ustu_karides'],
                    ['ustu_bbq', 'ustu_cheddar', 'ustu_sosis', 'ustu_kirmizisogan'],
                    ['ustu_sos', 'ustu_peynir', 'ustu_hindi', 'ustu_kiyma'],
                    ['ustu_pesto', 'ustu_bufala', 'ustu_kurudomates', 'ustu_roka'],
                    ['ustu_sos', 'ustu_beyaz_peynir', 'ustu_ancuez', 'ustu_somon']]
        kol = 8; P = 96; sat = (len(adlar) + len(pizzalar) + kol - 1) // kol
        on = Image.new('RGBA', (kol * (P + 6), sat * (P + 6)), (43, 29, 22, 255))
        for i, ad in enumerate(adlar + ['P%d' % j for j in range(len(pizzalar))]):
            x = (i % kol) * (P + 6); y = (i // kol) * (P + 6)
            on.alpha_composite(al('zemin_beyaz' if i % 2 else 'zemin_kirmizi').resize((P, P), Image.LANCZOS), (x, y))
            katlar = [ad] if not ad.startswith('P') else ['hamur'] + pizzalar[int(ad[1:])]
            for k in katlar: on.alpha_composite(al(k).resize((P, P), Image.LANCZOS), (x, y))
        on.convert('RGB').save(sys.argv[2])
    print(len(son), 'çizim')
