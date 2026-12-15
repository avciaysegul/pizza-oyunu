"""Günün Pizzası havuzunu üretir ve betikler/gunluk.gd'nin LISTE'sine yazar.

Kullanım (repo kökünden, önce çözücüyü derleyin: cd araclar/cozucu && go build -o cozucu.exe .):

    python araclar/gunluk/havuz.py araclar/cozucu/cozucu.exe 100

bolumler.gd'deki tariflerden birini rastgele seçer; tarifteki bir malzemeyi bazen bütün hâliyle
(blok peynir, bütün mantar, ...) ve işleyen istasyonuyla koyar, bazen yağlı zemin ekler. Haritayı
çözücünün üreticisi kurar (-uret); yalnızca 18-42 hamlede çözülen haritalar alınır. Her gün i'nin
tohumu sabittir: aynı çözücüyle aynı havuz yeniden üretilir.
"""
import io, json, re, subprocess, sys, random
from concurrent.futures import ThreadPoolExecutor

COZUCU, ADET = sys.argv[1], int(sys.argv[2])
BOLUMLER, GUNLUK = 'betikler/bolumler.gd', 'betikler/gunluk.gd'

kaynak = io.open(BOLUMLER, encoding='utf-8').read()
TARIFLER = [(m.group(1), re.findall(r'"(\w+)"', m.group(2)))
            for m in re.finditer(r'"ad": "([^"]+)",\s*"tarif": \[([^\]]*)\]', kaynak)]
HARF = {ad: c for c, ad in re.findall(r'"(.)": "(\w+)",', io.open('betikler/harita.gd', encoding='utf-8').read())}
# İşlenmiş malzeme -> (bütün hâlinin harfi, işleyen istasyonun harfi)
HAM = {'peynir': ('P', 'R'), 'parmesan': ('W', 'R'), 'beyaz_peynir': ('Y', 'R'), 'mantar': ('M', 'B'),
       'sucuk': ('U', 'B'), 'zeytin': ('Z', 'B'), 'biber': ('G', 'B'), 'domates': ('T', 'B'), 'salam': ('E', 'B'),
       'jalapeno': ('Q', 'B'), 'patlican': ('L', 'B'), 'enginar': ('O', 'B'), 'sogan': ('N', 'S'),
       'ananas': ('H', 'S'), 'karides': ('J', 'S'), 'yumurta': ('X', 'V'), 'tavuk': ('A', 'V')}


def uret(i):
    r = random.Random(1000 + i)
    for deneme in range(6):
        ad, tarif = r.choice(TARIFLER)
        tas, istasyonlar, ham = '', set(), 0
        for t in tarif:
            if t in HAM and ham < 1 and r.random() < 0.5:
                tas += HAM[t][0]
                istasyonlar.add(HAM[t][1])
                ham += 1
            else:
                tas += HARF[t]
        tas += ''.join(sorted(istasyonlar))
        cikti = subprocess.run(
            [COZUCU, '-uret', '-tas', tas, '-tarif', ','.join(tarif), '-w', '10', '-h', '7',
             '-bos', str(16 + len(tas)), '-yag', str(r.choice([0, 0, 0, 2, 3])), '-lo', '18', '-hi', '42',
             '-deneme', '500', '-tohum', str(5000 + i * 10 + deneme), '-kac', '1'],
            capture_output=True, text=True, encoding='utf-8').stdout.strip().split('\n')
        if len(cikti) < 4 or cikti[0].startswith('0 '):
            continue
        hamle, harita, cozum = int(cikti[2].split()[0]), cikti[3:-1], cikti[-1].strip()
        assert len(cozum) == hamle, cikti
        return {'ad': ad, 'tarif': tarif, 'en_kisa': hamle, 'harita': harita, 'cozum': cozum}
    return None


def yaz(havuz):
    govde = ''.join('\t{"ad": "%s", "tarif": [%s], "en_kisa": %d,\n\t\t"harita": [%s],\n\t\t"cozum": "%s"},\n' % (
        b['ad'], ', '.join('"%s"' % t for t in b['tarif']), b['en_kisa'],
        ', '.join('"%s"' % satir for satir in b['harita']), b['cozum']) for b in havuz)
    s = io.open(GUNLUK, encoding='utf-8').read()
    bas = s.index('const LISTE := [\n') + len('const LISTE := [\n')
    son = s.index('\n]\n', bas - 1) + 1
    io.open(GUNLUK, 'w', encoding='utf-8', newline='\n').write(s[:bas] + govde + s[son:])


if __name__ == '__main__':
    with ThreadPoolExecutor(2) as havuz:
        bolumler = [b for b in havuz.map(uret, range(ADET)) if b]
    yaz(bolumler)
    print(len(bolumler), 'bölüm yazıldı:', GUNLUK)
