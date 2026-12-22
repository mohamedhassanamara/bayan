"""Bundled city list for offline search, from GeoNames cities15000 (CC BY 4.0).
Writes assets/geo/cities.tsv: name, Arabic name, country, lat, lon, time zone."""
import re, os, csv
rows=[]
ALIAS={'Makkah al Mukarramah':'Mecca','Makkah':'Mecca','Madinah':'Medina','Al Madinah al Munawwarah':'Medina','Al Madīnah al Munawwarah':'Medina'}
ar=re.compile(r'^[\u0621-\u064A\s\u0640]+$'); foreign=re.compile('[پچژگکیەێۆ]')
for l in open('tool/cache/geonames/cities15000.txt',encoding='utf8'):
    f=l.rstrip('\n').split('\t'); pop=int(f[14] or 0)
    capital=f[7] in('PPLC','PPLA')
    if pop<40000 and not capital: continue
    names=[n for n in f[3].split(',') if ar.match(n) and not foreign.search(n)]
    rows.append((pop,ALIAS.get(f[1],f[1]),min((n.strip() for n in names), key=len) if names else '',f[8],f'{float(f[4]):.3f}',f'{float(f[5]):.3f}',f[17]))
rows.sort(key=lambda r:-r[0]); os.makedirs('assets/geo',exist_ok=True)
open('assets/geo/cities.tsv','w',encoding='utf8').write('\n'.join('\t'.join(r[1:]) for r in rows))
print(len(rows),os.path.getsize('assets/geo/cities.tsv'))
