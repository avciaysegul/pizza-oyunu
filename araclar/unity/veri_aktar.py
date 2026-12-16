"""Godot betiklerindeki veri sabitlerini (const ... := [...] / {...}) Unity için JSON'a çevirir.

    python araclar/unity/veri_aktar.py <godot_betikler_klasoru> <cikti_klasoru>

GDScript sözlük ve dizi yazımı JSON'a çok yakın; burada küçük bir ayrıştırıcı sondaki virgülleri,
Vector2i(x, y), Color("hex"), Rect2(...) ve başka sabitlere başvuruları (Bolum.RENDE) karşılar.
"""
import io, json, os, re, sys

SABIT_ADLARI = {  # başka dosyalardaki sabitlere başvurular -> değerleri
    "Bolum.RENDE": "rende", "Bolum.BICAK": "bicak", "Bolum.SOYACAK": "soyacak", "Bolum.TAVA": "tava",
    "Bolum.IZGARA": "izgara", "Bolum.HAVAN": "havan", "Bolum.COP": "cop",
    "true": True, "false": False, "null": None,
}


class Ayristirici:
    def __init__(s, metin, yerel):
        s.m = metin; s.i = 0; s.yerel = yerel

    def bosluk(s):
        while s.i < len(s.m):
            c = s.m[s.i]
            if c in ' \t\r\n\\':
                s.i += 1
            elif c == '#':
                while s.i < len(s.m) and s.m[s.i] != '\n':
                    s.i += 1
            else:
                break

    def deger(s):
        s.bosluk()
        c = s.m[s.i]
        if c == '[':
            s.i += 1; dizi = []
            while True:
                s.bosluk()
                if s.m[s.i] == ']':
                    s.i += 1; break
                dizi.append(s.ifade())
                s.bosluk()
                if s.m[s.i] == ',':
                    s.i += 1
            return dizi
        if c == '{':
            s.i += 1; sozluk = {}
            while True:
                s.bosluk()
                if s.m[s.i] == '}':
                    s.i += 1; break
                anahtar = s.ifade()
                s.bosluk()
                assert s.m[s.i] in ':=', s.m[s.i - 30:s.i + 30]
                s.i += 1
                sozluk[str(anahtar)] = s.ifade()
                s.bosluk()
                if s.m[s.i] == ',':
                    s.i += 1
            return sozluk
        if c == '"':
            return s.metin()
        m = re.compile(r'-?\d+(\.\d+)?').match(s.m, s.i)
        if m:
            s.i = m.end()
            return float(m.group()) if m.group(1) else int(m.group())
        m = re.compile(r'[A-Za-z_][\w.]*').match(s.m, s.i)
        assert m, s.m[s.i:s.i + 40]
        ad = m.group(); s.i = m.end()
        s.bosluk()
        if s.i < len(s.m) and s.m[s.i] == '(':  # Vector2i(1, 2), Color("..."), Rect2(...)
            s.i += 1; args = []
            while True:
                s.bosluk()
                if s.m[s.i] == ')':
                    s.i += 1; break
                args.append(s.ifade()); s.bosluk()
                if s.m[s.i] == ',':
                    s.i += 1
            if ad == 'Color':
                return '#' + args[0].lstrip('#') if isinstance(args[0], str) else args
            return args
        if ad in SABIT_ADLARI:
            return SABIT_ADLARI[ad]
        if ad in s.yerel:
            return s.yerel[ad]
        raise ValueError('bilinmeyen ad: ' + ad)

    def ifade(s):  # deger, ardından basit "a + b" / "a * b" sayı işlemleri ve "/" bölmesi
        v = s.deger()
        while True:
            s.bosluk()
            if s.i < len(s.m) and s.m[s.i] in '+*/' and s.m[s.i + 1] == ' ':
                op = s.m[s.i]; s.i += 1
                w = s.deger()
                v = v + w if op == '+' else v * w if op == '*' else v / w
            else:
                return v

    def metin(s):
        assert s.m[s.i] == '"'
        s.i += 1; parca = []
        while s.m[s.i] != '"':
            if s.m[s.i] == '\\':
                kac = s.m[s.i + 1]
                parca.append({'n': '\n', 't': '\t', '"': '"', '\\': '\\'}.get(kac, kac)); s.i += 2
            else:
                parca.append(s.m[s.i]); s.i += 1
        s.i += 1
        return ''.join(parca)


def sabitler(yol):
    metin = io.open(yol, encoding='utf-8').read()
    sonuc = {}
    for m in re.finditer(r'^const ([A-Z][A-Z0-9_]*)\s*(?::\s*[\w\[\]]+\s*)?:?=\s*', metin, re.M):
        a = Ayristirici(metin, sonuc)
        a.i = m.end()
        try:
            sonuc[m.group(1)] = a.ifade()
        except (ValueError, AssertionError, IndexError):
            pass  # preload(...) gibi veri olmayan sabitler atlanır
    return sonuc


def main():
    kaynak, hedef = sys.argv[1], sys.argv[2]
    os.makedirs(hedef, exist_ok=True)
    for ad, deger in sabitler(os.path.join(kaynak, 'tema.gd')).items():  # Tema.KIRMIZI gibi başvurular
        SABIT_ADLARI['Tema.' + ad] = deger
    istek = {
        'bolumler': ['MUTFAKLAR', 'MUTFAK_NOTLARI', 'MUTFAK_TANITIMLARI', 'MALZEME_ADLARI', 'KATMAN_SIRASI',
                     'ETIKETLER', 'LISTE', 'GUNLUK_NO', 'OZEL_NO'],
        'ceviri': ['INGILIZCE', 'DILLER'],
        'gunluk': None, 'dukkan': None, 'siparisler': None, 'basarimlar': None,
        'menu': ['SELAMLAR', 'DUKKAN_ADI'],
        'bolum': ['ISLEMLER'], 'harita': ['MALZEMELER', 'ISTASYONLAR'], 'oyun': ['MALZEME_RENKLERI', 'HAMLAR'],
        'duzenleyici': ['ARACLAR', 'ARAC_CIZIMLERI', 'ARAC_ADLARI', 'ZORLUKLAR'],
        'tema': None,
    }
    for dosya, adlar in istek.items():
        hepsi = sabitler(os.path.join(kaynak, dosya + '.gd'))
        veri = {a: hepsi[a] for a in adlar} if adlar else hepsi
        eksik = [a for a in (adlar or []) if a not in hepsi]
        assert not eksik, (dosya, eksik)
        with io.open(os.path.join(hedef, dosya + '.json'), 'w', encoding='utf-8', newline='\n') as f:
            json.dump(veri, f, ensure_ascii=False, indent=1)
        print(dosya, ', '.join('%s(%d)' % (k, len(v) if hasattr(v, '__len__') else 1) for k, v in veri.items()))


if __name__ == '__main__':
    main()
