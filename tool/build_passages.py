#!/usr/bin/env python3
"""Cuts tafsir passages into numbered sentences for the content engine.

Reads tool/cache/tafsir/quran.db (Tafsir Center for Quranic Studies, CC BY 4.0,
huggingface.co/datasets/tafsircenter/tafsir-mcp-data) and writes
tool/cache/passages/NNN.json. Neither is shipped or committed.
Run: python3 -I tool/build_passages.py [surah ...]
"""
import json, os, re, sqlite3, sys
ROOT = os.path.dirname(os.path.abspath(__file__))
DB = os.path.join(ROOT, 'cache/tafsir/quran.db')
OUT = os.path.join(ROOT, 'cache/passages')
# letter, table, most characters kept (whole sentences)
WORKS = [('N', 'tafsir_moyassar', 700), ('S', 'tafsir_saadi', 900), ('B', 'tafsir_baghawy', 800), ('K', 'tafsir_katheer', 1000), ('T', 'tafsir_tabary', 700)]
MARKS = re.compile('[\u064B-\u065F\u0670\u0640\u06D6-\u06ED]')
CHAIN = re.compile(r'(حدثن|أخبرن|حدثت عن|\bثنا\b|أنبأن|بسنده|\bأبنا\b|بإسناد|أخرجه|وسنده)')

def clean(t):
    t = re.sub(r'¬.*?¥\.?', '', t or '', flags=re.S)
    t = re.sub(r'<br\s*/?>', '\n', t)
    t = re.sub(r'<[^>]+>', '', t)
    t = MARKS.sub('', t).replace('_', '')
    return t

def pieces(s, size=420):
    """A long sentence cut at its own commas, so nothing is lost."""
    out = ['']
    for x in re.split(r'(?<=[؛،;,])\s+', s):
        if out[-1] and len(out[-1]) + len(x) > size: out.append('')
        out[-1] = (out[-1] + ' ' + x).strip()
    return out

def sentences(t, cap, whole=False, chains=True):
    out, size = [], 0
    parts = re.split(r'(?<=[.؟!])\s+|\n+', clean(t))
    if whole: parts = [y for x in parts for y in pieces(re.sub(r'\s+', ' ', x))]
    for s in parts:
        s = re.sub(r'\s+', ' ', s).strip(' ،')
        s = re.sub(r'^\{?\(?\d+\)?\}?\s*', '', s)
        # the verse alone, headings and chains of narration say nothing by themselves
        if len(s) < 12 or (chains and CHAIN.search(s)) or re.fullmatch(r'\{[^}]*\}\.?', s) or re.fullmatch(r'.*\(\d+\)\}\.?', s): continue
        if len(s) > (900 if whole else 420): s = s[:900 if whole else 420].rsplit(' ', 1)[0] + ' …'
        if out and size + len(s) > cap: break
        out.append(s); size += len(s)
    return out

def main():
    c = sqlite3.connect(f'file:{DB}?mode=ro', uri=True)
    os.makedirs(OUT, exist_ok=True)
    want = [int(x) for x in sys.argv[1:]] or range(1, 115)
    for s in want:
        n = c.execute('select count(*) from QuranTafseer where surahNo=?', (s,)).fetchone()[0]
        scale = 2 if s == 1 else 1
        # Cards from surah 57 on cite ids of the first cut, which shortened long sentences.
        whole = 1 < s < 57
        full = 5000 if whole else 900
        doc = {}
        for a in range(1, n + 1):
            p = {}
            ar, en = c.execute('select Mukhtasarar, Mukhtasaren from QuranTafseer where surahNo=? and ayahNo=?', (s, a)).fetchone()
            for i, x in enumerate(sentences(ar, full, whole, not whole), 1): p[f'M{i}'] = x
            for i, x in enumerate(sentences(en, full, whole, not whole), 1): p[f'E{i}'] = x
            for k, t, cap in WORKS:
                row = c.execute(f'select tafsir from {t} where sura=? and aya=?', (s, a)).fetchone()
                for i, x in enumerate(sentences(row[0] if row else '', 5000 if whole and k == 'N' else cap * scale, whole, not (whole and k == 'N')), 1): p[f'{k}{i}'] = x
            doc[a] = p
        json.dump(doc, open(f'{OUT}/{s:03}.json', 'w'), ensure_ascii=False, indent=0)
main()
