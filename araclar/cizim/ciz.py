"""Pizza Oyunu çizimleri, 128x128: 512'de çizilip küçültülür (yumuşak kenar), gölge ve dış çizgi otomatik."""
import sys, os, math, random
from PIL import Image, ImageDraw, ImageFilter, ImageChops

O = 128; K = 4; B = O * K  # çıktı, büyütme, çizim boyu

def hx(h, a=255):
    h = h.lstrip('#'); return (int(h[0:2],16), int(h[2:4],16), int(h[4:6],16), a)
def acik(c, m): return tuple(min(255, int(v + (255 - v) * m)) for v in c[:3]) + (c[3],)
def koyu(c, m): return tuple(int(v * (1 - m)) for v in c[:3]) + (c[3],)

KONTUR = hx('2b1d16')

class Cizim:
    def __init__(s, zemin=None):
        s.im = Image.new('RGBA', (B, B), zemin or (0, 0, 0, 0))
    @staticmethod
    def k(v): return [x * K for x in v]
    def maske(s, tur, v, **kw):
        m = Image.new('L', (B, B), 0); d = ImageDraw.Draw(m)
        v = s.k(v) if tur != 'poly' else [(x * K, y * K) for x, y in v]
        if tur == 'elips': d.ellipse(v, fill=255)
        elif tur == 'kutu': d.rounded_rectangle(v, radius=kw.get('r', 0) * K, fill=255)
        elif tur == 'poly': d.polygon(v, fill=255)
        elif tur == 'cizgi': d.line(v, fill=255, width=int(kw.get('w', 2) * K), joint='curve')
        return m
    def boya(s, m, renk, golge=0.22, isik=0.25, kay=5):
        """Maskeyi renkle doldurur; sağ alta gölge, sol üste ışık (kay: çizim birimi)."""
        katman = Image.new('RGBA', (B, B), renk)
        s.im.paste(katman, (0, 0), m)
        if golge:
            g = ImageChops.subtract(m, ImageChops.offset(m, -kay * K, -kay * K))
            g = g.filter(ImageFilter.GaussianBlur(kay * K * 0.5))
            g = ImageChops.multiply(g, m)
            s.im.paste(Image.new('RGBA', (B, B), koyu(renk, golge)), (0, 0), g)
        if isik:
            l = ImageChops.subtract(m, ImageChops.offset(m, kay * K, kay * K))
            l = l.filter(ImageFilter.GaussianBlur(kay * K * 0.5))
            l = ImageChops.multiply(l, m)
            s.im.paste(Image.new('RGBA', (B, B), acik(renk, isik)), (0, 0), l)
    def sekil(s, tur, v, renk, **kw):
        g = kw.pop('golge', 0.22); i = kw.pop('isik', 0.25); kay = kw.pop('kay', 5)
        s.boya(s.maske(tur, v, **kw), renk, g, i, kay)
    def duz(s, tur, v, renk, **kw):
        s.boya(s.maske(tur, v, **kw), renk, 0, 0)
    def cizgi(s, v, renk, w=2):
        s.duz('cizgi', v, renk, w=w)
    def parlama(s, x, y, r, alfa=200):
        m = s.maske('elips', [x - r, y - r, x + r, y + r]).filter(ImageFilter.GaussianBlur(r * K * 0.3))
        s.im.paste(Image.new('RGBA', (B, B), (255, 255, 255, alfa)), (0, 0), m)
    def kontur(s, kalinlik=3.5):
        a = s.im.getchannel('A').point(lambda v: 255 if v > 40 else 0)
        n = int(kalinlik * K) | 1
        dis = a.filter(ImageFilter.MaxFilter(n if n <= 25 else 25))
        if n > 25: dis = dis.filter(ImageFilter.MaxFilter(n - 24 | 1))
        alt = Image.new('RGBA', (B, B), (0, 0, 0, 0))
        alt.paste(Image.new('RGBA', (B, B), KONTUR), (0, 0), dis)
        # yere düşen yumuşak gölge
        golge = a.filter(ImageFilter.GaussianBlur(10)).point(lambda v: v * 0.35)
        g = Image.new('RGBA', (B, B), (0, 0, 0, 0))
        g.paste(Image.new('RGBA', (B, B), (40, 20, 10, 255)), (0, 0), ImageChops.offset(golge, 3 * K, 4 * K))
        g.alpha_composite(alt); g.alpha_composite(s.im); s.im = g
        return s
    def bitir(s):
        return s.im.resize((O, O), Image.LANCZOS)

C = {}
R = random.Random(7)
# ---------- Renkler ----------
DOMATES = hx('d7192f'); KREM = hx('f7f1e3'); PEYNIR = hx('ffcf33'); FESLEGEN = hx('2f9a3f')
HAMUR = hx('f1d39a'); KABUK = hx('d99a4e')
TAHTA = hx('a8743f'); METAL = hx('c3c8cf'); YESIL = hx('35a04a')
TUGLA = hx('b2523a'); ATES = hx('ff8a1c')
KEDI = hx('f08c2a'); TEN = hx('f6c7a1')
MANTAR = hx('c79b72'); MANTAR_IC = hx('f3e6cf')
SUCUK = hx('a3262a'); SUCUK_IC = hx('c8453f')

# ---------- Zemin (kareyi doldurur, döşemeli) ----------
def ortu(renk, cizgi_renk):
    c = Cizim(renk)
    d = ImageDraw.Draw(c.im)
    for i in range(0, B, 16 * K // 2):  # ince dokuma
        d.line([(i, 0), (i, B)], fill=cizgi_renk, width=K)
        d.line([(0, i), (B, i)], fill=cizgi_renk, width=K)
    return c
C['zemin_kirmizi'] = ortu(DOMATES, koyu(DOMATES, 0.08))
C['zemin_beyaz'] = ortu(KREM, koyu(KREM, 0.05))

# Duvar: sıcak ahşap tezgâh
c = Cizim(koyu(TAHTA, 0.35))
for i, y in enumerate(range(0, 128, 32)):
    ton = koyu(TAHTA, 0.25 + 0.06 * (i % 2))
    c.duz('kutu', [0, y + 1, 127, y + 30], ton)
    c.duz('kutu', [0, y + 1, 127, y + 4], acik(ton, 0.15))
    for _ in range(3):
        yy = y + R.randint(9, 25); x0 = R.randint(0, 60)
        c.cizgi([x0, yy, x0 + R.randint(30, 60), yy + R.choice((-1, 1))], koyu(ton, 0.18), 1.2)
C['duvar'] = c

# Yağlı zemin: kehribar renkli, ıslak ve parlak bir yüzey; çapraz parlama çizgileri (peynirle karışmasın diye leke yok)
c = Cizim(hx('d99a2b'))
g = Image.new('L', (B, B), 0); gd = ImageDraw.Draw(g)
for x0 in range(-128, 128, 44):  # geniş, yumuşak parlama şeritleri
    gd.polygon([((x0) * K, 128 * K), ((x0 + 128) * K, 0), ((x0 + 146) * K, 0), ((x0 + 18) * K, 128 * K)], fill=110)
g = g.filter(ImageFilter.GaussianBlur(6 * K))
c.im.paste(Image.new('RGBA', (B, B), hx('f6c75a')), (0, 0), g)
for x0 in range(-112, 128, 44):  # ince, keskin parlamalar
    c.cizgi([x0 + 14, 112, x0 + 102, 24], hx('fff2c4', 210), 1.6)
for x, y in ((26, 30), (88, 20), (104, 92), (40, 98), (66, 62)):  # yağ damlaları
    c.duz('elips', [x - 4, y - 3, x + 4, y + 3], hx('b9781a'))
    c.duz('elips', [x - 2, y - 2, x, y - 1], hx('fff2c4'))
C['yagli'] = c

# Fırın
c = Cizim(TUGLA)
for j, y in enumerate(range(0, 128, 21)):
    off = 0 if j % 2 == 0 else 16
    for x in range(-32 + off, 128, 32):
        c.sekil('kutu', [x + 2, y + 2, x + 30, y + 19], acik(TUGLA, 0.05 * (x % 3)), r=2, golge=0.2, isik=0.15, kay=2)
c.duz('elips', [22, 28, 106, 128], koyu(TUGLA, 0.55))
c.duz('kutu', [22, 78, 106, 128], koyu(TUGLA, 0.55))
c.duz('elips', [30, 36, 98, 124], hx('1c0f0a')); c.duz('kutu', [30, 80, 98, 124], hx('1c0f0a'))
c.sekil('elips', [36, 88, 92, 124], hx('c8400f'), golge=0, isik=0)
# Alevin kendisi oyunda canlı çiziliyor (betikler/alev.gd); burada yalnızca kor kalıyor.
c.duz('kutu', [16, 118, 112, 128], koyu(TUGLA, 0.4))
C['firin'] = c

# Rende
c = Cizim()
c.sekil('poly', [(38, 20), (90, 20), (104, 112), (24, 112)], METAL, golge=0.3, isik=0.35, kay=8)
c.sekil('kutu', [50, 6, 78, 22], koyu(METAL, 0.2), r=6)
for y in range(34, 106, 13):
    for x in range(40, 92, 12):
        c.duz('elips', [x, y, x + 6, y + 4], koyu(METAL, 0.55))
        c.duz('elips', [x + 1, y + 4, x + 6, y + 6], acik(METAL, 0.5))
c.parlama(42, 40, 4, 160)
C['rende'] = c.kontur()

# Bıçak ve tahta
c = Cizim()
c.sekil('kutu', [10, 28, 118, 108], TAHTA, r=10, golge=0.25, isik=0.2, kay=6)
c.duz('elips', [96, 36, 108, 48], koyu(TAHTA, 0.35))
for y in (52, 70, 88): c.cizgi([20, y, 104, y + 2], koyu(TAHTA, 0.15), 1.2)
c.sekil('poly', [(24, 92), (84, 44), (92, 52), (34, 100)], hx('e9edf1'), golge=0.25, isik=0.4, kay=3)
c.sekil('kutu', [84, 28, 118, 46], hx('3a2418'), r=5)  # sap (aşağıda döndürülür gibi)
c.duz('poly', [(84, 44), (106, 24), (114, 32), (92, 52)], hx('3a2418'))
c.duz('elips', [98, 30, 102, 34], hx('c3c8cf'))
C['bicak'] = c.kontur()

# Çöp kutusu
c = Cizim()
c.sekil('poly', [(28, 40), (100, 40), (92, 120), (36, 120)], YESIL, golge=0.3, isik=0.3, kay=8)
for x in (48, 64, 80): c.cizgi([x, 50, x - (x - 64) * 0.1, 110], koyu(YESIL, 0.3), 3)
c.sekil('kutu', [20, 28, 108, 42], acik(YESIL, 0.15), r=5)
c.sekil('kutu', [52, 16, 76, 30], koyu(YESIL, 0.1), r=5)
C['cop'] = c.kontur()

# Hamur (pizza tabanı): kabarık kenar, açık iç
c = Cizim()
c.sekil('elips', [8, 8, 120, 120], KABUK, golge=0.25, isik=0.3, kay=6)
c.sekil('elips', [20, 20, 108, 108], HAMUR, golge=0, isik=0.15, kay=4)
for x, y in ((44, 50), (78, 44), (60, 74), (86, 80), (40, 86)): c.duz('elips', [x, y, x + 3, y + 3], koyu(HAMUR, 0.15))
C['hamur'] = c.kontur(3)

# Hamurun üstündeki katmanlar (hamurla aynı yerde, kenarı açıkta bırakır)
# Sos: kaşıkla sürülmüş gibi düzensiz kenarlı, parlak ketçap tabakası
def leke(cx, cy, r, tohum):
    rr = random.Random(tohum); f = [rr.uniform(0, 6.3) for _ in range(3)]
    return [(cx + (r + 3.2 * math.sin(3 * a + f[0]) + 2.2 * math.sin(7 * a + f[1]) + 1.2 * math.sin(11 * a + f[2])) * math.cos(a),
             cy + (r + 3.2 * math.sin(3 * a + f[0]) + 2.2 * math.sin(7 * a + f[1]) + 1.2 * math.sin(11 * a + f[2])) * math.sin(a))
            for a in [i * math.pi / 60 for i in range(120)]]
c = Cizim()
c.sekil('poly', leke(64, 64, 40, 3), hx('c4142c'), golge=0.25, isik=0.2, kay=5)
for a0, r in ((200, 24), (20, 16), (110, 30)):  # kaşık izleri
    yay = [(64 + r * math.cos(math.radians(a)), 64 + r * math.sin(math.radians(a))) for a in range(a0, a0 + 70, 5)]
    for (x1, y1), (x2, y2) in zip(yay, yay[1:]): c.cizgi([x1, y1, x2, y2], koyu(DOMATES, 0.35), 2.6)
for a0, r in ((215, 27), (40, 19)):
    yay = [(64 + r * math.cos(math.radians(a)), 64 + r * math.sin(math.radians(a))) for a in range(a0, a0 + 45, 5)]
    for (x1, y1), (x2, y2) in zip(yay, yay[1:]): c.cizgi([x1, y1, x2, y2], hx('ff8a8a', 200), 1.6)
c.parlama(46, 44, 5, 170); c.parlama(80, 80, 3, 120)
C['ustu_sos'] = c

# Ketçapla mayonez birlikteyken: şişeden sıkılmış zikzaklar (hamurun içinde kalır)
def zikzak(c, renk, kayma, w):
    for sira in range(-1, 2):
        y0 = 64 + sira * 20 + kayma
        yari = math.sqrt(max(0, 44 ** 2 - (y0 - 64) ** 2)) - 6
        if yari < 8: continue
        nok = []; x = 64 - yari; i = 0
        while x <= 64 + yari:
            nok.append((x, y0 + (-6 if i % 2 else 6))); x += 10; i += 1
        for (x1, y1), (x2, y2) in zip(nok, nok[1:]): c.cizgi([x1, y1, x2, y2], renk, w)
        for x1, y1 in nok: c.duz('elips', [x1 - w / 2, y1 - w / 2, x1 + w / 2, y1 + w / 2], renk)
c = Cizim(); zikzak(c, DOMATES, -5, 5.6)
C['ustu_sos_zikzak'] = c.kontur(1.2)
c = Cizim(); zikzak(c, hx('fbf3d4'), 5, 5.0)
C['ustu_mayonez'] = c.kontur(1.2)
c = Cizim()
for x, y, r in ((48, 46, 15), (78, 44, 13), (42, 76, 13), (70, 72, 17), (86, 92, 11), (56, 96, 11)):
    c.sekil('elips', [x - r, y - r * 0.85, x + r, y + r * 0.85], PEYNIR, golge=0.12, isik=0.35, kay=3)
C['ustu_peynir'] = c.kontur(1.5)
def mantar_dilimi(c, x, y, s=1.0, aci=0):
    c.sekil('elips', [x - 11 * s, y - 9 * s, x + 11 * s, y + 3 * s], MANTAR_IC, golge=0.1, isik=0.2, kay=2)
    c.sekil('kutu', [x - 4 * s, y - 1 * s, x + 4 * s, y + 11 * s], MANTAR_IC, r=2 * s, golge=0.1, isik=0.2, kay=2)
    c.cizgi([x - 10 * s, y - 6 * s, x, y - 9.5 * s], MANTAR, 2.5 * s); c.cizgi([x, y - 9.5 * s, x + 10 * s, y - 6 * s], MANTAR, 2.5 * s)
c = Cizim()
for x, y in ((46, 46), (84, 54), (50, 86), (86, 88)): mantar_dilimi(c, x, y, 1.45)
C['ustu_mantar'] = c.kontur(1.5)
def sucuk_dilimi(c, x, y, r):
    c.sekil('elips', [x - r, y - r, x + r, y + r], SUCUK, golge=0.2, isik=0.2, kay=2)
    c.duz('elips', [x - r + 2, y - r + 2, x + r - 2, y + r - 2], SUCUK_IC)
    for dx, dy in ((-3, -2), (3, 2), (1, -4), (-2, 4)): c.duz('elips', [x + dx - 1.2, y + dy - 1.2, x + dx + 1.2, y + dy + 1.2], hx('f0c6a8'))
c = Cizim()
for x, y in ((44, 52), (76, 40), (88, 74), (58, 86), (40, 82)): sucuk_dilimi(c, x, y, 11)
C['ustu_sucuk'] = c.kontur(1.5)

# Aşçı
c = Cizim()
c.sekil('kutu', [26, 74, 102, 124], hx('ffffff'), r=16, golge=0.12, isik=0, kay=6)  # gövde
c.sekil('kutu', [42, 86, 86, 124], hx('eae4d8'), r=6, golge=0.1, isik=0)  # önlük
c.duz('poly', [(56, 76), (72, 76), (64, 88)], DOMATES)  # fular
c.sekil('elips', [14, 92, 32, 112], TEN); c.sekil('elips', [96, 92, 114, 112], TEN)  # eller
c.sekil('elips', [34, 34, 94, 84], TEN, golge=0.15, isik=0.2)  # yüz
c.sekil('elips', [30, 4, 62, 34], hx('ffffff'), golge=0.12, isik=0); c.sekil('elips', [66, 4, 98, 34], hx('ffffff'), golge=0.12, isik=0)
c.sekil('elips', [46, 0, 82, 28], hx('ffffff'), golge=0.1, isik=0)
c.sekil('kutu', [36, 24, 92, 42], hx('ffffff'), r=4, golge=0.15, isik=0)  # şapka bandı
c.duz('elips', [48, 52, 56, 62], KONTUR); c.duz('elips', [72, 52, 80, 62], KONTUR)
c.duz('elips', [50, 53, 53, 56], hx('ffffff')); c.duz('elips', [74, 53, 77, 56], hx('ffffff'))
c.duz('elips', [38, 62, 50, 70], hx('f49a8a', 200)); c.duz('elips', [78, 62, 90, 70], hx('f49a8a', 200))
c.duz('poly', [(46, 72), (56, 66), (64, 70), (72, 66), (82, 72), (72, 76), (64, 73), (56, 76)], hx('5a3423'))  # bıyık
C['asci'] = c.kontur()

# Kedi
c = Cizim()
c.sekil('poly', [(24, 14), (52, 34), (26, 48)], KEDI); c.sekil('poly', [(104, 14), (76, 34), (102, 48)], KEDI)
c.duz('poly', [(29, 22), (45, 34), (30, 42)], hx('f6a0b0')); c.duz('poly', [(99, 22), (83, 34), (98, 42)], hx('f6a0b0'))
c.sekil('poly', [(92, 104), (118, 76), (124, 84), (100, 116)], KEDI)  # kuyruk
c.sekil('elips', [30, 74, 98, 126], KEDI, golge=0.2)  # gövde
c.sekil('elips', [44, 86, 84, 126], acik(KEDI, 0.45), golge=0, isik=0)
c.sekil('elips', [20, 24, 108, 88], KEDI, golge=0.2)  # baş
for x in (54, 64, 74): c.cizgi([x, 28, x, 38], koyu(KEDI, 0.3), 3)
c.sekil('elips', [42, 66, 86, 88], acik(KEDI, 0.5), golge=0, isik=0)
c.sekil('elips', [38, 44, 56, 62], hx('6cc04a'), golge=0, isik=0); c.sekil('elips', [72, 44, 90, 62], hx('6cc04a'), golge=0, isik=0)
c.duz('elips', [44, 46, 50, 60], KONTUR); c.duz('elips', [78, 46, 84, 60], KONTUR)
c.duz('elips', [41, 47, 45, 51], hx('ffffff')); c.duz('elips', [75, 47, 79, 51], hx('ffffff'))
c.duz('poly', [(59, 68), (69, 68), (64, 74)], hx('e86a80'))
c.cizgi([64, 74, 58, 80], KONTUR, 1.6); c.cizgi([64, 74, 70, 80], KONTUR, 1.6)
for y, e in ((72, -2), (78, 2)):
    c.cizgi([40, y, 10, y + e], KONTUR, 1.4); c.cizgi([88, y, 118, y + e], KONTUR, 1.4)
C['kedi'] = c.kontur()

# ---------- Malzemeler ----------
def sise(c, govde, kapak, uc, ox=0, etiket=None):
    """Sıkma şişe: sivri uç, vidalı kapak, yuvarlak omuzlu gövde."""
    c.sekil('poly', [(ox + 58, 4), (ox + 70, 4), (ox + 74, 24), (ox + 54, 24)], uc, golge=0.2, isik=0.3, kay=2)
    c.sekil('kutu', [ox + 44, 20, ox + 84, 38], kapak, r=5, golge=0.2, isik=0.25, kay=3)
    for x in range(ox + 50, ox + 82, 7): c.cizgi([x, 23, x, 35], koyu(kapak, 0.15), 1.2)
    c.sekil('poly', [(ox + 40, 36), (ox + 88, 36), (ox + 100, 54), (ox + 100, 112), (ox + 94, 122), (ox + 34, 122), (ox + 28, 112), (ox + 28, 54)],
            govde, golge=0.25, isik=0.3, kay=8)
    c.cizgi([ox + 38, 56, ox + 38, 110], acik(govde, 0.55), 4)
    if etiket: etiket(c, ox)
def ketcap_etiketi(c, ox):
    c.sekil('elips', [ox + 44, 62, ox + 92, 104], hx('fff8ec'), golge=0.1, isik=0, kay=3)
    c.sekil('elips', [ox + 54, 72, ox + 82, 98], DOMATES, golge=0.2, isik=0.35, kay=3)
    c.sekil('poly', [(ox + 60, 72), (ox + 68, 66), (ox + 76, 72), (ox + 68, 76)], FESLEGEN, golge=0, isik=0.2)
def mayonez_etiketi(c, ox):
    c.sekil('elips', [ox + 44, 62, ox + 92, 104], hx('2e8b3a'), golge=0.1, isik=0.1, kay=3)
    c.sekil('elips', [ox + 56, 72, ox + 80, 96], hx('ffd86a'), golge=0.15, isik=0.35, kay=3)  # yumurta sarısı
    c.sekil('elips', [ox + 62, 78, ox + 74, 90], hx('f5a623'), golge=0, isik=0.3)
c = Cizim(); sise(c, DOMATES, hx('f4f0e6'), koyu(DOMATES, 0.1), etiket=ketcap_etiketi)
C['sos'] = c.kontur()
c = Cizim(); sise(c, hx('fbf3d4'), hx('ffcf33'), hx('f2e6b0'), etiket=mayonez_etiketi)
C['mayonez'] = c.kontur()

c = Cizim()  # peynir: rendelenmiş yığın
c.sekil('elips', [16, 50, 112, 112], koyu(PEYNIR, 0.12), golge=0.2, isik=0)
c.sekil('elips', [26, 30, 102, 100], PEYNIR, golge=0.15, isik=0.3)
for _ in range(34):
    x = R.randint(30, 96); y = R.randint(36, 104)
    if ((x - 64) / 38) ** 2 + ((y - 72) / 34) ** 2 < 1:
        dx = R.choice((-7, 7)); c.cizgi([x, y, x + dx, y + R.randint(-3, 3)], R.choice([acik(PEYNIR, 0.45), koyu(PEYNIR, 0.18)]), 2.6)
C['peynir'] = c.kontur()

c = Cizim()  # blok peynir: delikli dilim
c.sekil('poly', [(12, 96), (116, 96), (116, 50), (38, 26)], PEYNIR, golge=0.15, isik=0.3)
c.sekil('poly', [(12, 96), (116, 96), (116, 112), (12, 112)], koyu(PEYNIR, 0.15), golge=0, isik=0)
for x, y, r in ((56, 66, 9), (90, 74, 6), (34, 84, 5), (94, 56, 4), (70, 88, 4)):
    c.duz('elips', [x - r, y - r, x + r, y + r], koyu(PEYNIR, 0.22)); c.duz('elips', [x - r + 1, y - r, x + r - 1, y + r - 2], koyu(PEYNIR, 0.3))
C['blok_peynir'] = c.kontur()

c = Cizim()  # mantar dilimleri
mantar_dilimi(c, 40, 48, 2.3); mantar_dilimi(c, 86, 78, 2.3)
C['mantar'] = c.kontur()

c = Cizim()  # bütün mantar
c.sekil('kutu', [48, 64, 80, 118], MANTAR_IC, r=10, golge=0.15, isik=0.1)
c.sekil('elips', [14, 18, 114, 84], MANTAR, golge=0.25, isik=0.3, kay=6)
c.sekil('kutu', [16, 60, 112, 72], koyu(MANTAR, 0.15), r=6, golge=0, isik=0)
for x, y, r in ((42, 36, 5), (70, 30, 4), (88, 46, 5), (56, 52, 3)): c.duz('elips', [x - r, y - r, x + r, y + r], acik(MANTAR, 0.4))
C['butun_mantar'] = c.kontur()

c = Cizim()  # sucuk dilimleri
sucuk_dilimi(c, 44, 46, 20); sucuk_dilimi(c, 84, 58, 20); sucuk_dilimi(c, 56, 88, 20)
C['sucuk'] = c.kontur()

c = Cizim()  # bütün sucuk: at nalı
for a in range(195, 346, 3):
    x = 64 + 44 * math.cos(math.radians(a)); y = 100 + 64 * math.sin(math.radians(a))
    c.duz('elips', [x - 13, y - 13, x + 13, y + 13], SUCUK)
for a in range(205, 336, 3):
    x = 64 + 44 * math.cos(math.radians(a)); y = 94 + 64 * math.sin(math.radians(a))
    c.duz('elips', [x - 3, y - 3, x + 3, y + 3], acik(SUCUK, 0.3))
for a in (225, 255, 285, 315):
    x = 64 + 44 * math.cos(math.radians(a)); y = 104 + 64 * math.sin(math.radians(a))
    c.duz('elips', [x - 2, y - 2, x + 2, y + 2], hx('f0c6a8'))
for x in (18, 110): c.duz('kutu', [x - 6, 90, x + 6, 104], koyu(SUCUK, 0.35), r=3)
C['butun_sucuk'] = c.kontur()

# ---------- Yeni malzemeler: zeytin, biber, domates, mısır, fesleğen ----------
ZEYTIN = hx('2d2626'); BIBER = hx('3fa34a'); DOMATES_IC = hx('f26b55'); MISIR = hx('ffc928')
def zeytin_halkasi(c, x, y, r):
    c.sekil('elips', [x - r, y - r, x + r, y + r], ZEYTIN, golge=0.2, isik=0.35, kay=2)
    c.duz('elips', [x - r * 0.42, y - r * 0.42, x + r * 0.42, y + r * 0.42], hx('7a5a46'))
    c.parlama(x - r * 0.45, y - r * 0.5, r * 0.22, 170)
def biber_halkasi(c, x, y, r):
    m = c.maske('elips', [x - r, y - r * 0.85, x + r, y + r * 0.85])
    ic = c.maske('elips', [x - r * 0.62, y - r * 0.5, x + r * 0.62, y + r * 0.5])
    c.boya(ImageChops.subtract(m, ic), BIBER, 0.2, 0.3, 2)
    c.duz('elips', [x - 1.6, y - r * 0.5 - 1.4, x + 1.6, y - r * 0.5 + 1.4], hx('e8f0c8'))
def domates_dilimi(c, x, y, r):
    c.sekil('elips', [x - r, y - r, x + r, y + r], DOMATES, golge=0.2, isik=0.25, kay=2)
    c.duz('elips', [x - r * 0.78, y - r * 0.78, x + r * 0.78, y + r * 0.78], DOMATES_IC)
    for a in range(0, 360, 120):
        cx = x + r * 0.42 * math.cos(math.radians(a + 30)); cy = y + r * 0.42 * math.sin(math.radians(a + 30))
        c.duz('elips', [cx - r * 0.22, cy - r * 0.3, cx + r * 0.22, cy + r * 0.3], hx('f9b8a0'))
        c.duz('elips', [cx - 1, cy - 1, cx + 1, cy + 1], hx('fff3c0'))
    c.duz('elips', [x - r * 0.16, y - r * 0.16, x + r * 0.16, y + r * 0.16], hx('f9b8a0'))
def misir_tanesi(c, x, y, r):
    c.sekil('kutu', [x - r, y - r * 0.85, x + r, y + r * 0.85], MISIR, r=r * 0.6, golge=0.2, isik=0.35, kay=1)
def yaprak(c, x, y, boy, aci):
    nok = []
    for i in range(21):
        t = i / 20; yy = -boy / 2 + boy * t; en = math.sin(math.pi * t) * boy * 0.32
        nok.append((yy, en))
    pts = [(x + a * math.cos(aci) - b * math.sin(aci), y + a * math.sin(aci) + b * math.cos(aci)) for a, b in nok] + \
          [(x + a * math.cos(aci) + b * math.sin(aci), y + a * math.sin(aci) - b * math.cos(aci)) for a, b in reversed(nok)]
    c.sekil('poly', pts, FESLEGEN, golge=0.2, isik=0.3, kay=2)
    c.cizgi([x - boy * 0.4 * math.cos(aci), y - boy * 0.4 * math.sin(aci), x + boy * 0.4 * math.cos(aci), y + boy * 0.4 * math.sin(aci)], koyu(FESLEGEN, 0.3), 1.2)

c = Cizim(); [zeytin_halkasi(c, x, y, 17) for x, y in ((42, 44), (86, 52), (60, 88))]
C['zeytin'] = c.kontur()
c = Cizim()
for x, y in ((40, 70), (64, 52), (88, 74)):
    c.sekil('elips', [x - 18, y - 24, x + 18, y + 24], ZEYTIN, golge=0.25, isik=0.35, kay=4); c.parlama(x - 7, y - 10, 5, 170)
C['butun_zeytin'] = c.kontur()
c = Cizim(); [biber_halkasi(c, x, y, 21) for x, y in ((42, 46), (84, 56), (58, 92))]
C['biber'] = c.kontur()
c = Cizim()
c.sekil('elips', [22, 36, 106, 116], BIBER, golge=0.28, isik=0.32, kay=8)
for x in (46, 64, 82): c.cizgi([x, 44, x + (x - 64) * 0.2, 108], koyu(BIBER, 0.2), 2.5)
c.sekil('kutu', [56, 14, 72, 40], hx('2f6b2a'), r=5); c.parlama(44, 56, 7, 150)
C['butun_biber'] = c.kontur()
c = Cizim(); domates_dilimi(c, 44, 48, 26); domates_dilimi(c, 82, 82, 26)
C['domates'] = c.kontur()
c = Cizim()
c.sekil('elips', [16, 26, 112, 116], DOMATES, golge=0.28, isik=0.3, kay=8)
for a in range(0, 360, 72):
    c.sekil('poly', [(64, 30), (64 + 18 * math.cos(math.radians(a)), 26 + 10 * math.sin(math.radians(a))), (64 + 8 * math.cos(math.radians(a + 36)), 30 + 5 * math.sin(math.radians(a + 36)))], FESLEGEN, golge=0, isik=0.2)
c.parlama(42, 50, 8, 170)
C['butun_domates'] = c.kontur()
c = Cizim()  # mısır: küçük kasede taneler
c.sekil('elips', [14, 58, 114, 118], hx('ffffff'), golge=0.2, isik=0)
c.sekil('elips', [14, 50, 114, 80], hx('f2ede2'), golge=0, isik=0)
for i in range(40):
    x = R.randint(26, 102); y = R.randint(34, 70)
    if ((x - 64) / 40) ** 2 + ((y - 62) / 24) ** 2 < 1: misir_tanesi(c, x, y, 5.5)
C['misir'] = c.kontur()
c = Cizim(); yaprak(c, 48, 56, 56, math.radians(-40)); yaprak(c, 82, 70, 52, math.radians(30)); yaprak(c, 60, 92, 44, math.radians(-100))
C['feslegen'] = c.kontur()

# Pizzanın üstündeki katmanlar (öteki katmanlarla çakışmasın diye kendi yerlerinde)
c = Cizim(); [domates_dilimi(c, x, y, 12) for x, y in ((64, 36), (34, 66), (94, 66), (64, 94))]
C['ustu_domates'] = c.kontur(1.5)
c = Cizim(); [zeytin_halkasi(c, x, y, 7) for x, y in ((40, 40), (90, 42), (66, 62), (40, 90), (88, 90), (28, 64), (100, 66))]
C['ustu_zeytin'] = c.kontur(1.2)
c = Cizim(); [biber_halkasi(c, x, y, 10) for x, y in ((52, 28), (78, 34), (30, 52), (98, 50), (54, 100), (80, 96))]
C['ustu_biber'] = c.kontur(1.2)
c = Cizim()
for x, y in ((50, 56), (74, 50), (58, 74), (80, 72), (44, 82), (70, 88), (92, 60), (36, 46), (62, 42), (86, 84)): misir_tanesi(c, x, y, 3.6)
C['ustu_misir'] = c.kontur(1.0)
c = Cizim(); yaprak(c, 52, 60, 22, math.radians(-30)); yaprak(c, 76, 68, 22, math.radians(40)); yaprak(c, 62, 78, 20, math.radians(-80)); yaprak(c, 70, 50, 18, math.radians(100))
C['ustu_feslegen'] = c.kontur(1.2)

if __name__ == '__main__':
    hedef = sys.argv[1]; os.makedirs(hedef, exist_ok=True)
    son = {ad: c.bitir() for ad, c in C.items()}
    for ad, im in son.items(): im.save(os.path.join(hedef, ad + '.png'))
    # önizleme: oyundaki gibi 96 piksellik karelerde
    adlar = [a for a in son if not a.startswith('ustu_')]
    kol = 7; P = 96; sat = (len(adlar) + 4 + kol - 1) // kol
    on = Image.new('RGBA', (kol * (P + 6), sat * (P + 6)), (43, 29, 22, 255))
    for i, ad in enumerate(adlar + ['PIZZA1', 'PIZZA2', 'PIZZA3', 'PIZZA4']):
        x = (i % kol) * (P + 6); y = (i // kol) * (P + 6)
        on.alpha_composite(son['zemin_beyaz' if i % 2 else 'zemin_kirmizi'].resize((P, P), Image.LANCZOS), (x, y))
        if ad == 'PIZZA1': katlar = ['hamur', 'ustu_sos', 'ustu_peynir']
        elif ad == 'PIZZA2': katlar = ['hamur', 'ustu_sos', 'ustu_peynir', 'ustu_mantar', 'ustu_sucuk']
        elif ad == 'PIZZA3': katlar = ['hamur', 'ustu_sos_zikzak', 'ustu_mayonez']
        elif ad == 'PIZZA4': katlar = ['hamur', 'ustu_sos', 'ustu_peynir', 'ustu_domates', 'ustu_mantar', 'ustu_biber', 'ustu_zeytin', 'ustu_misir', 'ustu_feslegen']
        else: katlar = [ad]
        for k in katlar: on.alpha_composite(son[k].resize((P, P), Image.LANCZOS), (x, y))
    on.convert('RGB').save(sys.argv[2])
    print(len(son), 'çizim')
