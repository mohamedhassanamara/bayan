"""Adds interface strings to both ARB files. Reads `key|English|Arabic` lines
from stdin. `{n}` placeholders are integers, any other name is text."""
import json, re, sys
en, ar = 'lib/l10n/app_en.arb', 'lib/l10n/app_ar.arb'
def load(p, loc):
    try: return json.load(open(p))
    except FileNotFoundError: return {'@@locale': loc}
E, A = load(en, 'en'), load(ar, 'ar')
for line in sys.stdin:
    line = line.rstrip('\n')
    if not line.strip() or line.startswith('#'): continue
    k, e, a = line.split('|')
    E[k], A[k] = e.replace('\\n', '\n'), a.replace('\\n', '\n')
    names = list(dict.fromkeys(re.findall(r'(?<!\w)\{(\w+)(?:\}|,\s*plural)', e)))
    if names: E['@' + k] = {'placeholders': {n: {'type': 'int' if n in ('n', 'm') else 'String'} for n in names}}
json.dump(E, open(en, 'w'), ensure_ascii=False, indent=1)
json.dump(A, open(ar, 'w'), ensure_ascii=False, indent=1)
print(len([k for k in E if k[0] != '@']), 'strings; missing Arabic:', [k for k in E if k[0] != '@' and k not in A])
