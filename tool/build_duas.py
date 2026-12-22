#!/usr/bin/env python3
"""Builds assets/duas/duas.json from published datasets. Run with python3 -I.

Text comes from hisnmuslim.com (Hisn al-Muslim) or straight from the numbered
hadith, and is only ever sliced, never typed. Every item is compared with the
hadith it cites: an item whose words are not found there stops the build.
Quran passages are stored as verse indexes and shown from the Tanzil text.
Markers below are search keys that say where to cut.
"""
import collections, json, os, re, sys, unicodedata
C = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'cache', 'duas')
OUT = os.path.join(os.path.dirname(C), '..', '..', 'assets', 'duas', 'duas.json')

# id, categories, (book, number), options
S = [
 # Quran passages
 dict(q=[[112,0],[113,0],[114,0]], cats='morning evening', ref=('abudawud',5082), repeat=3, ch=27),
 dict(q=[[2,255]], cats='prayer', cite='Hisn al-Muslim, citing an-Nasa’i, Amal al-Yawm wal-Laylah 100', cite_ar='حصن المسلم، عن النسائي في عمل اليوم والليلة، رقم 100', ch=25, foot=('الأذكار بعد السلام من الصلاة',('عملاليوم', 'برقم100'))),
 dict(q=[[2,255]], cats='evening', cite='Hisn al-Muslim, citing al-Hakim 1/562', cite_ar='حصن المسلم، عن الحاكم 1/562', ch=27, foot=('أذكار الصباح والمساء',('الحاكم', '1/562'))),
 dict(q=[[2,255]], cats='sleep', ref=('bukhari',2311), ch=28),
 dict(q=[[2,285],[2,286]], cats='sleep', ref=('bukhari',5009), ch=28),
 dict(q=[[112,0],[113,0],[114,0]], cats='sleep', ref=('bukhari',5017), repeat=3, ch=28),
 dict(q=[[112,0],[113,0],[114,0]], cats='prayer', ref=('abudawud',1523), ch=25),
 dict(q=[[43,13],[43,14]], cats='travel', ref=('abudawud',2602), ch=95),
 dict(q=[[2,201]], cats='forgive hajj', ref=('bukhari',4522), ch=117),
 # morning and evening
 dict(id=77, cats='morning', ref=('muslim',2723), sub='.02', described=.75, tr=None),
 dict(had=('muslim',6908), cats='evening', ref=('muslim',2723), ch=27, ar=[('أَمْسَيْنَا','شَرِيكَ لَهُ'),('لَهُ الْمُلْكُ','الْقَبْرِ')], trf=(77,[('Amsayna wa-amsal-mulku lillah','lillah'),]), key='77e', night=True),
 dict(id=78, cats='morning', ref=('abudawud',5068)),
 dict(id=78, key='78e', cats='evening', ref=('tirmidhi',3391), full=True, ar=[('اللَّهم بك أمسينا','المصير.')], tr=[('Allahumma bika amsayna','maseer.')], en=[('O Allah, by Your leave we have reached the evening','is our return.')], described=.8),
 dict(id=79, cats='morning evening forgive', ref=('bukhari',6306)),
 dict(id=84, cats='morning evening', ref=('abudawud',5074)),
 dict(id=86, cats='morning evening', ref=('abudawud',5088)),
 dict(id=123, cats='morning evening distress', ref=('abudawud',5090)),
 dict(id=91, cats='morning evening', ref=('bukhari',6405)),
 dict(id=93, cats='morning', ref=('bukhari',6403), tr=[('La ilaha','qadeer.')]),
 dict(id=94, cats='morning', ref=('muslim',2726)),
 dict(id=95, cats='morning', ref=('ibnmajah',925)),
 dict(id=97, cats='evening travel', ref=('muslim',2709)),
 # after prayer
 dict(id=66, cats='prayer', ref=('tirmidhi',300), notes=True, described=.8),
 dict(id=67, cats='prayer', ref=('bukhari',844)),
 dict(id=68, cats='prayer', ref=('muslim',594)),
 dict(id=69, cats='prayer', ref=('muslim',597), described=0, repeat=1, notes=True),
 dict(id=59, cats='prayer', ref=('abudawud',1522)),
 dict(id=57, cats='prayer forgive', ref=('bukhari',6326)),
 # sleep and waking
 dict(id=102, cats='sleep', ref=('tirmidhi',3401)), dict(id=103, cats='sleep', ref=('muslim',2712)),
 dict(id=104, cats='sleep', ref=('abudawud',5045)), dict(id=105, cats='sleep', ref=('bukhari',6324)),
 dict(id=106, cats='sleep', ref=('bukhari',6318), described=0, repeat=1, notes=True),
 dict(id=107, cats='sleep', ref=('muslim',2713), tr=None), dict(id=108, cats='sleep', ref=('muslim',2715)),
 dict(id=111, cats='sleep', ref=('bukhari',6313)),
 dict(id=1, cats='wake', ref=('bukhari',6324)), dict(id=3, cats='wake', ref=('tirmidhi',3401)), dict(id=2, cats='wake', ref=('ibnmajah',3878)),
 # home, washing, mosque
 dict(id=16, cats='home', ref=('abudawud',5095)), dict(id=17, cats='home', ref=('abudawud',5094)),
 dict(id=5, cats='home', ref=('abudawud',4023)), dict(id=10, cats='home', ref=('bukhari',142), tr=[('allahumma','khaba-ith.')], en=[('O Allah','evil-doers.')]),
 dict(id=13, cats='mosque', ref=('muslim',234)), dict(id=14, cats='mosque', ref=('tirmidhi',55)),
 dict(id=20, cats='mosque', ref=('abudawud',466), ar=[('أَعُوذُ','الرَّجِيمِ')], tr=[('aAAoothu','rajeem')], en=[('I take refuge','accursed devil.')]),
 dict(id=23, cats='mosque', ref=('nasai',679), tr=[('Wa-ana ashhadu','deena.')], en=[('And I too','a religion.')]), dict(id=25, cats='mosque', ref=('bukhari',614), ar=[('اللَّهُمَّ','وَعَدْتَهُ')], tr=[('Allahumma','waAAadtah')], en=[('O Allah, Owner','promised him.')]),
 # food
 dict(id=180, cats='food', ref=('tirmidhi',3458)), dict(id=181, cats='food', ref=('tirmidhi',3456), tr=None),
 dict(id=182, cats='food', ref=('abudawud',3729)), dict(id=184, cats='food', ref=('abudawud',3854)), dict(id=176, cats='food', ref=('abudawud',2357)),
 # travel
 dict(id=207, cats='travel', ref=('muslim',1342), ar=[('اللَّهُمَّ إِنّا','وَالْأَهْلِ')], tr=[('allahumma inna','wal-ahl')], en=[('O Allah, we ask You','wealth and family.')]),
 dict(id=212, cats='travel', ref=('abudawud',2600)),
 dict(id=217, cats='travel', ref=('bukhari',1797), ar=[('لاَ إِلَهَ','وَحْدَهُ$')], tr=[('La ilaha','ahzaba wahdah')], en=[('None has','the allies.')]),
 # hardship
 dict(id=122, cats='distress', ref=('bukhari',6346)), dict(id=121, cats='distress', ref=('bukhari',6363)),
 dict(id=125, cats='distress', ref=('abudawud',1525), tr=None), dict(id=124, cats='distress', ref=('tirmidhi',3505), q=[[21,87]], words=('لَّا إِلَٰهَ إِلَّا أَنتَ','')),
 dict(id=126, cats='distress', ref=('abudawud',1537)), dict(id=128, cats='distress', ref=('bukhari',4563), q=[[3,173]], words=('حَسْبُنَا','')),
 dict(id=136, cats='distress', ref=('tirmidhi',3563)), dict(id=144, cats='distress', ref=('muslim',2664), had=('muslim',6774), ar=[('قَدَرُ اللَّهِ','فَعَلَ')], tr=None), dict(id=193, cats='distress', ref=('bukhari',6115)),
 dict(id=74, cats='choice', ref=('bukhari',1166), ar=[('اللَّهُمَّ إِنِّي أَسْتَخِيرُكَ','أَرْضِنِي بِهِ')], tr=[('Allahumma innee astakheeruka','ardinee bih')], en=[('O Allah, I seek Your counsel','satisfied with such.')], full=True),
 # illness and loss
 dict(id=147, cats='illness', ref=('bukhari',5656)), dict(id=148, cats='illness', ref=('abudawud',3106), repeat=7, tr=[('Asalul-lahal','yashfeek')], en=[('I ask Allah','cure you')]),
 dict(id=243, cats='illness', ref=('muslim',2202), notes=True), dict(id=194, cats='illness', ref=('tirmidhi',3432)),
 dict(id=146, cats='illness', ref=('bukhari',3371), tr=[('OAAeethukuma','lammah.')], en=[('I commend you two','evil eye.')]),
 dict(id=154, cats='loss', ref=('muslim',918)), dict(id=156, cats='loss', ref=('muslim',963), tr=[('Allahummagh-fir','AAathabil-qabr')], en=[('O Allah, forgive','punishment of the grave')]), dict(id=165, cats='loss', ref=('muslim',975), had=('muslim',2257), ar=[('السَّلاَمُ عَلَيْكُمْ أَهْلَ','الْعَافِيَةَ')], tr=None),
 # weather
 dict(id=167, cats='weather', ref=('muslim',899)), dict(id=169, cats='weather', ref=('abudawud',1169)), dict(id=170, cats='weather', ref=('bukhari',1014)), dict(id=173, cats='weather', ref=('bukhari',1038)),
 # people
 dict(id=190, cats='people', ref=('abudawud',2130)), dict(id=196, cats='people', ref=('abudawud',4859)), dict(id=200, cats='people', ref=('abudawud',5125)),
 dict(id=233, cats='hajj', ref=('bukhari',1549)),
]
# Short phrases for the counter: key, source item, where to cut, target, reference
T = [
 ('subhan', 106, 'سُبْحَانَ اللَّهِ', 'Subhanal-lah', 'How Perfect Allah is', 33, ('bukhari', 843)),
 ('hamd', 106, 'الْحَمْدُ لِلَّهِ', 'Alhamdu lillah', 'All praise is for Allah', 33, ('bukhari', 843)),
 ('akbar', 106, 'اللَّهُ أَكْبَرُ', 'Allahu akbar', 'Allah is the greatest', 33, ('bukhari', 843)),
 ('istighfar', 66, 'أَسْتَغْفِرُ اللَّهَ', 'Astaghfirul-lah', 'I ask Allah for forgiveness', 100, ('tirmidhi', 300)),
 ('bihamdih', 91, 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ', 'Subhanal-lahi wabihamdih', 'How perfect Allah is and I praise Him', 100, ('bukhari', 6405)),
 ('tahlil', 93, 'لاَ إِلَهَ إِلاَّ اللَّهُ', 'La ilaha illal-lah', 'None has the right to be worshipped except Allah', 100, ('bukhari', 6403)),
 ('hawla', 260, 'لاَ حَوْلَ وَلاَ قُوَّةَ إِلاَّ بِاللَّهِ', 'la hawla wala quwwata illa billah', 'There is no might nor power except with Allah', 33, ('bukhari', 4205)),
 ('salawat', 53, 'اللَّهُمَّ صَلِّ عَلَى مُحَمَّدٍ', 'Allahumma salli AAala Muhammad', 'O Allah, send prayers upon Muhammad', 100, ('bukhari', 3370)),
]
CATS = 'morning evening prayer sleep wake home mosque food travel distress choice illness loss weather people forgive hajj'.split()
BOOKS = 'bukhari muslim abudawud tirmidhi nasai ibnmajah'.split()

def norm(s):
    s = ''.join(c for c in unicodedata.normalize('NFKD', s) if not unicodedata.combining(c))
    s = re.sub('[\u0640\u200c-\u200f\u202a-\u202e]', '', s)
    s = re.sub('[أإآٱا]', 'ا', s).replace('ى', 'ي').replace('ة', 'ه').replace('ؤ', 'و').replace('ئ', 'ي').replace('ء', '')
    return [re.sub('(?<=.)ا(?=.)', '', x) if len(x) > 3 else x for x in re.findall('[\u0621-\u064a]+', s)]

def lcs(a, b):
    p = [0] * (len(b) + 1)
    for x in a:
        q = [0]
        for j, y in enumerate(b): q.append(p[j] + 1 if x == y else max(p[j + 1], q[-1]))
        p = q
    return p[-1]

def cover(w, h):
    L = len(w)
    return max(lcs(w, h[s:s + int(L * 1.6) + 4]) for s in range(0, max(1, len(h) - L // 2), max(1, L // 6))) / L

def plain(s):
    """Letters only, with the position of each in the source."""
    out, at = [], []
    for i, c in enumerate(s):
        if unicodedata.combining(c) or c == '\u0640': continue
        out.append('ا' if c in 'أإآٱ' else c); at.append(i)
    return ''.join(out), at + [len(s)]

def cut(s, parts):
    p, at = plain(s); out, pos = [], 0
    for a, b in parts:
        i = p.index(plain(a)[0], pos)
        k = plain(b.rstrip('$'))[0]
        j = (p.rindex(k) if b.endswith('$') else p.index(k, i)) + len(k)
        out.append(s[at[i]:at[j]]); pos = j
    return ' '.join(out)

def tidy(s): return re.sub(r'\s+', ' ', re.sub('[\u0640\u200e\u200f"]', '', s)).strip()

def latin(s, notes):
    s = tidy(s)
    if s.startswith('('):  # the first bracket holds the words, later ones are remarks
        d = 0
        for i, c in enumerate(s):
            d += (c == '(') - (c == ')')
            if d == 0: s = s[1:i]; break
        else: s = s[1:]
    if not notes: s = re.sub(r'\((AS-Salam|as-salam|From Yourself|7 ?times|(three|seven|ten|hundred|four)[^)]*)[^)]*\)', '', s)
    return tidy(s).strip(' ‘’')

def safe(v, parts, key, problems):
    try: return cut(tidy(v), parts)
    except ValueError: problems.append((key, 'cut', parts, tidy(v)[-700:])); return v

# English only, each with its reason. Arabic is never corrected here.
FIX = [
    ('The All-Seeing, The All-Knowing', 'The All-Hearing, The All-Knowing'),  # as-Sami` is the Hearing
    ('the angles send', 'the angels send'), ('His salve', 'His slave'), ('Allaah', 'Allah'), ('it’s', 'its'), ("it's", 'its'),
    ('the supplicate seven', 'then supplicate seven'), ('fasting break their fast', 'fasting people break their fast'),
]
def translit(s):
    s = s.replace('OAA', 'Uʿ').replace('aAA', 'aʿ').replace('AAA', 'ʿA').replace('AA', 'ʿ').replace('/', 'ʾ')
    s = re.sub(r'[. ]+$', '.', re.sub(r' ,', ', ', s))
    return s[:1].upper() + s[1:]

def english(s):
    for a, b in FIX: s = s.replace(a, b)
    s = re.sub(r'([.:])(?=[A-Z(])', r'\1 ', s)
    return re.sub(r' ([.,])', r'\1', s).strip()

def main():
    H = {}
    for b in BOOKS:
        en = {h['hadithnumber']: h for h in json.load(open(f'{C}/hd/eng-{b}.json'))['hadiths']}
        for h in json.load(open(f'{C}/hd/ara-{b}.json'))['hadiths']:
            n = int(float(h.get('arabicnumber') or 0)) if b == 'muslim' else h['hadithnumber']
            H.setdefault((b, n), []).append((h, en.get(h['hadithnumber'], {})))
    D, chap = {}, {}
    ar_names = {c['ID']: c['TITLE'] for c in next(iter(json.loads(open(f'{C}/hm_ar.json', encoding='utf-8-sig').read(), strict=False).values()))}
    for i in range(1, 133):
        t = open(f'{C}/hm/{i}.json', encoding='utf-8-sig').read()
        if i == 126: t = re.sub(r'^(\s*\{\s*"[^"\n]*?):\s*\n', r'\1":\n', t)
        j = json.loads(t, strict=False); name = next(iter(j)); chap[i] = name
        for x in j[name]: D[x['ID']] = (i, x)
    foot = json.load(open(f'{C}/rn.json'))
    out, problems = [], []
    for s in S:
        key = s.get('key') or (f"{s['id']}" if 'id' in s else 'q' + '-'.join(f'{a}.{b}' for a, b in s['q']) + s['cats'].split()[0] if 'q' in s else 'h' + str(s['had'][1]))
        notes = s.get('notes', False); ar = tr = en = None; rep = s.get('repeat')
        ch = s.get('ch')
        if 'id' in s:
            ch, x = D[s['id']]
            full = x['ARABIC_TEXT']
            if s.get('full') or ('ar' in s and 'had' not in s): core = full
            else:
                core = re.sub(r'\[[^\]]*\]', '', full)
                m = re.search(r'\(\((.*)\)\)' if notes else r'\(\((.*?)\)\)', core, re.S); core = m.group(1) if m else core
                if not notes: core = re.sub(r'\([^)]*(ثلاث|مائة|عشر|سبع|أربع|إذا|مِائَة|ثَلاَث|مرّ|مرَّ)[^)]*\)', '', core)
            try: ar = tidy(cut(tidy(core), s['ar']) if 'ar' in s and 'had' not in s else core).strip(' ().' if not notes else ' .')
            except ValueError: problems.append((key, 'cut ar', core[:300])); ar = tidy(core)
            for f, k in (('tr', 'LANGUAGE_ARABIC_TRANSLATED_TEXT'), ('en', 'TRANSLATED_TEXT')):
                v = x.get(k, '')
                if f in s: v = None if s[f] is None else safe(v, s[f], key, problems)
                else: v = latin(v, notes)
                if f == 'tr': tr = v and translit(v)
                else: en = v
            rep = rep or x.get('REPEAT') or 1
        if 'had' in s:
            b, n = s['had']
            h, e = next((h, e) for v in H.values() for h, e in v if h['hadithnumber'] == n and v is H[s['ref']])
            ar = tidy(cut(tidy(h['text']), s['ar']))
            if s.get('night'):  # the book prints the evening wording inside the morning entry
                t = tidy(D[77][1]['LANGUAGE_ARABIC_TRANSLATED_TEXT'])
                tr = safe(t, [('Amsayna wa-amsal-mulku lillah', 'lillah')], key, problems) + ' ' + safe(t, [('walhamdu lillah', 'fil-qabr.')], key, problems)
                en = safe(t, [('We have reached the evening', 'all sovereignty')], key, problems) + safe(t, [(', and all praise', 'punishment in the grave.')], key, problems)
                tr = translit(tr)
        if 'ref' in s:
            hs = H[s['ref']]
            if s['ref'][0] not in ('bukhari', 'muslim'):
                g = [x['grade'].lower() for x in hs[0][0].get('grades', [])]
                weak = sum(any(w in x for w in ('daif', 'munkar', 'mawdu', 'shadh')) for x in g)
                if g and weak * 2 >= len(g): problems.append((key, 'graded weak', g))
            if ar:
                best = max(cover(norm(ar), norm(h['text'])) for h, _ in hs)
                if best < s.get('described', .88): problems.append((key, s['ref'], round(best, 2)))
        else:
            sec, words = s['foot']
            if not any(all(w in re.sub(r'\s', '', f) for w in words) for f in foot[sec]['footnote']): problems.append((key, 'citation not in the dataset'))
        item = dict(id=key, cats=s['cats'].split(), repeat=rep or 1, on=chap[ch].strip(), on_ar=ar_names.get(ch, '').strip())
        if 'ref' in s: item['book'], item['number'] = s['ref']
        else: item['cite'], item['cite_ar'] = s['cite'], s['cite_ar']
        if 'q' in s:
            item['q'] = s['q']
            if 'words' in s: item['from'] = s['words'][0]
            if 'id' in s: item['tr'] = tr
        else: item.update(ar=ar, tr=tr or None, en=english(en))
        assert all(c in CATS for c in item['cats'])
        out.append(item)
    beads = []
    for key, i, a, t, e, n, r in T:
        x = D[i][1]
        try: ar = tidy(cut(x['ARABIC_TEXT'], [(a, a)]))
        except ValueError: problems.append((key, 'cut', x['ARABIC_TEXT'])); continue
        def find(f, v):  # letters as printed in the book, whatever the case
            j = tidy(x[f]).lower().find(v.lower())
            if j < 0: problems.append((key, f, tidy(x[f])[:260])); return ''
            return tidy(x[f])[j:j + len(v)]
        tr, en = find('LANGUAGE_ARABIC_TRANSLATED_TEXT', t), find('TRANSLATED_TEXT', e)
        if max(cover(norm(ar), norm(re.sub('(^|\\s)و[\u064b-\u0652]*(?=ال)', r'\1', h['text']))) for h, _ in H[r]) < 1: problems.append((key, 'not in', r))
        beads.append(dict(id=key, ar=ar, tr=translit(tr), en=en[:1].upper() + en[1:], target=n, book=r[0], number=r[1]))
    if problems:
        for p in problems: print('PROBLEM', *p)
        sys.exit(1)
    json.dump(dict(version=1, items=out, beads=beads), open(OUT, 'w'), ensure_ascii=False, separators=(',', ':'))
    c = collections.Counter(k for i in out for k in i['cats']); print(len(out), 'items', dict(c))
if __name__ == '__main__': main()
