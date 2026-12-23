# names.py surah... writes e_names.json with English name changes
import json,re,glob,sys,os
B=os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))+'/'; R=B+'tool/content/'
M=[(r"\bNoah\b",'Nuh'),(r"\bLot\b(?!s| of)",'Lut'),(r"\bMoses\b",'Musa'),(r"\bAaron\b",'Harun'),(r"\bAbraham\b",'Ibrahim'),(r"\bPharaoh\b",'Pharaoh'),(r"\bJesus\b",'Isa'),(r"\bMary\b",'Maryam'),(r"\bJoseph\b",'Yusuf'),(r"\bDavid\b",'Dawud'),(r"\bSolomon\b",'Sulayman'),(r"\bJonah\b",'Yunus'),(r"\bIsaac\b",'Ishaq'),(r"\bJacob\b",'Yaqub'),(r"\bIshmael\b",'Ismail'),(r"\bGabriel\b",'Jibril'),(r"\bdu'a\b|\bdua\b",'duaa'),(r"\bDu'a\b|\bDua\b",'Duaa'),(r"\bMecca\b",'Makkah'),(r"\bMedina\b",'Madinah')]
out=[]
for s in sys.argv[1:]:
    for f in glob.glob(R+f'{int(s):03d}*.json'):
        d=json.load(open(f)); d=d.get('cards',d)
        for a,c in d.items():
            for k,v in c.items():
                for n,x in ([(f"vocab{y['w']}",y) for y in v] if k=='vocab' else [(k,v)]):
                    t=x['en']
                    for p,q in M: t=re.sub(p,q,t)
                    if t!=x['en']: out.append(dict(surah=int(s),ayah=int(a),field=n,do='reword',en=t,ar=x['ar'])); print(s,a,n,'|',t[:110])
json.dump(out,open(B+'tool/cache/whole/names.json','w'),ensure_ascii=False)
