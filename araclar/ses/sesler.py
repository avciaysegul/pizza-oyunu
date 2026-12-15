"""Soyacak, tava, yumurta seslerini ve fırın çıtırtısını sentezler (gürültü ve sinüslerden; kayıt kullanılmadı).

    python sesler.py ../../varliklar/sesler

Çıktı 44.1 kHz, tek kanallı, 16 bitlik WAV. Oyunun kendi üretimi olduğu için lisansı projeyle aynı.
"""
import sys, os, math, random, struct, wave

HZ = 44100


def yaz(ad, ornekler, klasor):
    tepe = max(1e-9, max(abs(v) for v in ornekler))
    with wave.open(os.path.join(klasor, ad + '.wav'), 'wb') as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(HZ)
        w.writeframes(b''.join(struct.pack('<h', int(v / tepe * 0.85 * 32767)) for v in ornekler))


def alcak(x, k):  # tek kutuplu alçak geçiren süzgeç
    y, o = [], 0.0
    for v in x:
        o += k * (v - o); y.append(o)
    return y


def yuksek(x, k):
    a = alcak(x, k)
    return [v - u for v, u in zip(x, a)]


def soyacak(r):
    """Üç kısa 'şırt': soyacağın ağzı kabuğun üstünden geçer, her geçişte sesi biraz incelir."""
    out = [0.0] * int(HZ * 0.62)
    for i, (bas, boy) in enumerate(((0.0, 0.17), (0.2, 0.17), (0.41, 0.2))):
        n = int(HZ * boy)
        gur = yuksek([r.uniform(-1, 1) for _ in range(n)], 0.08 + 0.03 * i)
        for j in range(n):
            t = j / n
            zarf = math.sin(math.pi * t) ** 0.6 * (1 - 0.3 * t)
            titre = 0.7 + 0.3 * math.sin(2 * math.pi * 90 * j / HZ)  # kabuğun lifleri
            out[int(HZ * bas) + j] += gur[j] * zarf * titre
    return out


def tava(r):
    """Cızırtı: yüksek perdeli hışırtı, üstünde rastgele yağ patlamaları, sonra söner."""
    n = int(HZ * 0.9)
    his = yuksek([r.uniform(-1, 1) for _ in range(n)], 0.35)
    out = []
    for j in range(n):
        t = j / n
        zarf = min(1, t * 25) * (1 - t) ** 1.5
        out.append(his[j] * 0.35 * zarf)
    for _ in range(70):  # patlamalar
        b = r.randint(0, n - 400); g = r.uniform(0.3, 1.0) * (1 - b / n)
        for j in range(300):
            out[b + j] += g * r.uniform(-1, 1) * math.exp(-j / 40)
    return out


def yumurta(r):
    """Kabuk çatlar (iki kısa tık), sonra yumurta tavaya 'şlop' diye düşer."""
    out = [0.0] * int(HZ * 0.45)
    for bas, g in ((0.0, 1.0), (0.05, 0.7)):
        for j in range(int(HZ * 0.03)):
            out[int(HZ * bas) + j] += g * r.uniform(-1, 1) * math.exp(-j / 180)
    b = int(HZ * 0.16)
    for j in range(int(HZ * 0.25)):
        t = j / HZ
        f = 320 - 900 * t  # perdesi düşen damla
        out[b + j] += 0.6 * math.sin(2 * math.pi * f * t) * math.exp(-t / 0.06)
    return out


def firin_citirti(r):
    """Mutfağın arka planı: taş fırının alçak uğultusu ve seyrek odun çıtırtıları. 8 saniyelik,
    uçları birbirine karışarak eklenmiş, kesintisiz döngü."""
    n = int(HZ * 8)
    ek = int(HZ * 0.5)  # döngü eki: sonu başına karışır
    ugul = alcak(alcak([r.uniform(-1, 1) for _ in range(n + ek)], 0.01), 0.02)
    tepe = max(abs(v) for v in ugul)
    out = [v / tepe * 0.25 for v in ugul]
    for _ in range(46):  # çıtırtılar: kısa, boğuk patlamalar
        b = r.randint(0, n + ek - 900); g = r.uniform(0.15, 0.6)
        pat = alcak([r.uniform(-1, 1) for _ in range(800)], r.uniform(0.25, 0.6))
        for j in range(800):
            out[b + j] += g * pat[j] * math.exp(-j / r.uniform(60, 160))
    for j in range(ek):  # ekin sonunu başa karıştır
        k = j / ek
        out[j] = out[j] * k + out[n + j] * (1 - k)
    return out[:n]


if __name__ == '__main__':
    klasor = sys.argv[1]
    for ad, f in (('soyacak', soyacak), ('tava', tava), ('yumurta', yumurta), ('firin_citirti', firin_citirti)):
        yaz(ad, f(random.Random(ad)), klasor)
        print(ad)
