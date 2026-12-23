# show|apply unit...   reviewer replacements ("why") ; edits file.json  whole-surah edits
import json,re,subprocess,sys,os
R=os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))+'/'
def key(u): s,r=(u.split('/')+[''])[:2]; return f'{int(s):03d}'+('_'+r if r else '')
def cards(u): d=json.load(open(R+f'tool/content/{key(u)}.json')); return d.get('cards',d)
def get(c,f): return next((x for x in c.get('vocab',[]) if x['w']==int(f[5:])),None) if f.startswith('vocab') else c.get(f)
def line(c,f,en,ar,src=None):
    v=get(c,f); h='<'+v['from'] if 'from' in v else ','.join(src or v['src'])
    return f"{'vocab '+f[5:] if f.startswith('vocab') else f} {h} | {en} | {ar}"
def write(u,d):
    t=''.join(f'@{a}\n'+'\n'.join(l)+'\n' for a,l in d.items())
    r=subprocess.run(['dart','run','tool/content.dart','write',u,'/dev/stdin'],input=t,capture_output=True,text=True,cwd=R); print(u,sum(map(len,d.values())),(r.stdout+r.stderr).strip()[-900:])
if sys.argv[1]=='edits':
    out={}
    for x in json.load(open(sys.argv[2])):
        for r in ['rub_%02d'%i for i in range(1,30)]:
            u=f"{x['surah']}/{r}"
            if os.path.exists(R+f'tool/content/{key(u)}.json') and str(x['ayah']) in cards(u): break
        else: print('no card',x); continue
        c=cards(u)[str(x['ayah'])]
        if get(c,x['field']) is None: print('missing',x['surah'],x['ayah'],x['field']); continue
        out.setdefault(u,{}).setdefault(x['ayah'],[]).append('drop '+x['field'] if x['do']=='drop' else line(c,x['field'],x['en'],x['ar'],x.get('src')))
    for u,d in out.items(): write(u,d)
else:
    for u in sys.argv[2:]:
        out={}; cs=cards(u); n=0
        for x in json.load(open(R+f'tool/cache/review/{key(u)}.json')):
            if x['verdict'] in('supported','follows'): continue
            n+=1; w=x['why']; f=x['field']; a=x['ayah']; c=cs[str(a)]; v=get(c,f)
            if v is None: print('gone',u,a,f); continue
            en=re.search(r'EN: ?["“](.*?)["”]\.? *AR:',w,re.S); ar=re.search(r'AR: ?["“](.*?)["”]\.?(?: *\(?SRC|\s*$)',w,re.S); src=re.search(r'SRC: ?([A-Z0-9, ]+)',w)
            if sys.argv[1]=='show': print(f"\n{u}@{a} {f} [{v.get('from') or ','.join(v['src'])}] {x['verdict']}\n  was: {v['en']} | {v['ar']}\n  why: {w}")
            if en and ar: out.setdefault(a,[]).append(line(c,f,en[1],ar[1],[s.strip(' .') for s in src[1].split(',') if s.strip(' .')] if src else None))
            elif 'DROP' in w: out.setdefault(a,[]).append('drop '+f)
            else: print('  !! NO FIX PARSED',u,a,f)
        print(u,'turned down',n)
        if sys.argv[1]=='apply' and out: write(u,out)
