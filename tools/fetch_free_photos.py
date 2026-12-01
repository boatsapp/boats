import urllib.request,urllib.parse,json,time,os,sys,io,re
from PIL import Image
sys.path.insert(0,'.')
UA={'User-Agent':'BOATSFitnessApp/1.0 (https://github.com/boatsapp/boats)'}
# Optional: path to an Openverse app registration (client_id / client_secret JSON, kept OUT of the repo) for higher limits
if len(sys.argv)>2 and os.path.exists(sys.argv[2]):
  _c=json.load(open(sys.argv[2])); _tf=sys.argv[2]+'.token'; _t=None
  if os.path.exists(_tf):
    _t=json.load(open(_tf))
    if time.time()>_t.get('_at',0)+_t.get('expires_in',0)-300: _t=None
  if not _t:
    _b=urllib.parse.urlencode({'grant_type':'client_credentials','client_id':_c['client_id'],'client_secret':_c['client_secret']}).encode()
    _t=json.load(urllib.request.urlopen(urllib.request.Request('https://api.openverse.org/v1/auth_tokens/token/',data=_b,headers={**UA,'Content-Type':'application/x-www-form-urlencoded'}),timeout=40))
    _t['_at']=time.time(); json.dump(_t,open(_tf,'w'))
  UA={**UA,'Authorization':'Bearer '+_t['access_token']}
  print('using Openverse app token',flush=True)
OUT=sys.argv[1]
src=open(os.path.join(os.path.dirname(__file__),'photo_queries.py')).read(); Q=eval(re.search(r"^Q=(\{.*?\})$",src,re.M).group(1))
Q.update({'pil.hundred':'pilates hundred exercise','pil.rollup':'pilates roll up','pil.legcirc':'pilates leg circles','pil.rollball':'pilates rolling like a ball','pil.sls':'pilates single leg stretch','pil.dls':'pilates double leg stretch','pil.criss':'criss cross crunch','pil.spine':'pilates spine stretch','pil.saw':'pilates saw','pil.swan':'pilates swan','pil.sidekick':'pilates side kick','pil.teaser':'pilates teaser','pil.swim':'pilates swimming exercise','pil.plank':'plank exercise','pil.splank':'side plank','pil.bridge':'glute bridge exercise','pil.mermaid':'pilates mermaid stretch','pil.legpull':'pilates leg pull',
 'ref.foot':'reformer footwork','ref.longstr':'reformer long stretch','ref.knee':'reformer knee stretch','ref.rowing':'reformer rowing','ref.arms':'reformer arms','ref.scooter':'reformer scooter','ref.jump':'reformer jumpboard',
 'hx.ski':'skierg','hx.push':'sled push','hx.pull':'sled pull rope','hx.bbj':'broad jump','hx.wb':'wall ball squat','hx.carry':'farmers walk','hx.lunge':'sandbag lunge','hx.row':'rowing machine','hx.run':'running race'})
done=json.load(open(OUT+'/res.json')) if os.path.exists(OUT+'/res.json') else {}
for k,q in Q.items():
  if k in done: continue
  try:
    u='https://api.openverse.org/v1/images/?'+urllib.parse.urlencode({'q':q,'license':'cc0,pdm','category':'photograph','page_size':'8','mature':'false'})
    d=json.load(urllib.request.urlopen(urllib.request.Request(u,headers=UA),timeout=40))
    rs=[r for r in d.get('results',[]) if (r.get('width') or 0)>=500][:3]
    done[k]=[{'id':r['id'],'title':r['title'],'lic':r['license'],'src':r['source'],'url':r.get('foreign_landing_url'),'img':r.get('url')} for r in rs]
    for i,r in enumerate(rs):
      try:
        iu=r.get('url') or ''
        if 'staticflickr.com' in iu: iu=re.sub(r'(_[a-z])?\.jpg$','_c.jpg',iu)
        b=urllib.request.urlopen(urllib.request.Request(iu,headers=UA),timeout=60).read()
        im=Image.open(io.BytesIO(b)).convert('RGB'); im.thumbnail((800,800)); im.save(f"{OUT}/{k}__{i}.jpg",'JPEG',quality=82)
      except Exception as e: print('imgfail',k,str(e)[:120],flush=True)
      time.sleep(1)
    print(k,len(rs),flush=True)
  except Exception as e:
    print('fail',k,e,flush=True)
    if '429' in str(e): print('rate-limited; stopping, rerun later',flush=True); json.dump(done,open(OUT+'/res.json','w')); sys.exit(0)
  json.dump(done,open(OUT+'/res.json','w'))
  time.sleep(4)
