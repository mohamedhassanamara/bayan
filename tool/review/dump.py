import json,sys,glob,os
B=os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))+'/'; R=B+'tool/content/'; W=B+'tool/cache/whole/'; os.makedirs(W,exist_ok=True)
for s in sys.argv[1:]:
    o=[]
    for f in sorted(glob.glob(R+f'{int(s):03d}*.json')):
        d=json.load(open(f)); d=d.get('cards',d)
        for a in sorted(d,key=int):
            o.append(f'\n@{s}:{a}')
            for k,v in d[a].items():
                for n,x in ([(f"vocab{y['w']}",y) for y in v] if k=='vocab' else [(k,v)]): o.append(f"{n} | {x['en']} | {x['ar']}")
    open(W+f'{int(s):03d}.txt','w').write('\n'.join(o)); print(s,len(o))
