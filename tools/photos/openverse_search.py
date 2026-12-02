# Search Openverse for candidate exercise photos. Usage: python3 -I tools/photos/openverse_search.py <outdir>
# Writes thumbnails + meta.json (title, creator, license, source). Check every image by eye before using it.
import urllib.request,urllib.parse,json,time,io,os,sys,re
from PIL import Image
UA={'User-Agent':'BOATSFitnessApp/1.0 (https://github.com/boatsapp/boats)'}
OUT=sys.argv[1]; os.makedirs(OUT,exist_ok=True)
# Optional app credentials (never commit them): a JSON file {client_id, client_secret} at $OPENVERSE_CREDS.
# Without it the script runs anonymously (lower rate limit).
CR=os.environ.get('OPENVERSE_CREDS','/nonexistent')
try:
  tf=CR+'.token'; t=json.load(open(tf)) if os.path.exists(tf) else None
  if not t or time.time()>t.get('_at',0)+t.get('expires_in',0)-300:
    c=json.load(open(CR)); b=urllib.parse.urlencode({'grant_type':'client_credentials','client_id':c['client_id'],'client_secret':c['client_secret']}).encode()
    t=json.load(urllib.request.urlopen(urllib.request.Request('https://api.openverse.org/v1/auth_tokens/token/',data=b,headers={**UA,'Content-Type':'application/x-www-form-urlencoded'}),timeout=40)); t['_at']=time.time(); json.dump(t,open(tf,'w'))
  UA={**UA,'Authorization':'Bearer '+t['access_token']}; print('using app token',flush=True)
except Exception as e: print('no token',str(e)[:60],flush=True)
Q={'pilates.rollup':'pilates roll up','pilates.legcirc':'pilates leg circles','pilates.rollball':'pilates rolling like a ball','pilates.dls':'pilates double leg stretch','pilates.criss':'pilates criss cross','pilates.spine':'pilates spine stretch forward','pilates.saw':'pilates saw exercise','pilates.sidekick':'pilates side kick','pilates.teaser':'pilates teaser','pilates.swim':'pilates swimming','pilates.mermaid':'pilates mermaid stretch','pilates.legpull':'pilates leg pull front',
 'reformer.foot':'reformer footwork','reformer.hundred':'reformer hundred','reformer.longstr':'reformer long stretch','reformer.elephant':'reformer elephant','reformer.knee':'reformer knee stretch','reformer.rowing':'reformer rowing','reformer.lunge':'reformer lunge','reformer.scooter':'reformer scooter','reformer.side':'reformer side splits','reformer.jump':'reformer jumpboard','reformer.plank':'reformer plank','reformer.teaser':'reformer teaser'}
meta=json.load(open(OUT+'/meta.json')) if os.path.exists(OUT+'/meta.json') else {}
for k,q in Q.items():
  if k in meta: continue
  u='https://api.openverse.org/v1/images/?'+urllib.parse.urlencode({'q':q,'license':'cc0,pdm,by,by-sa','page_size':'6','mature':'false'})
  try: d=json.load(urllib.request.urlopen(urllib.request.Request(u,headers=UA),timeout=40))
  except Exception as e:
    print('fail',k,str(e)[:80],flush=True)
    if '429' in str(e): break
    continue
  rs=[r for r in d.get('results',[]) if (r.get('width') or 0)>=400][:4]; meta[k]=[]
  for i,r in enumerate(rs):
    iu=r.get('url') or ''
    if 'staticflickr.com' in iu: iu=re.sub(r'(_[a-z])?\.jpg$','_c.jpg',iu)
    try:
      b=urllib.request.urlopen(urllib.request.Request(iu,headers=UA),timeout=40).read(); im=Image.open(io.BytesIO(b)).convert('RGB'); im.thumbnail((640,640)); fn=f'{k}__{i}.jpg'; im.save(OUT+'/'+fn,quality=82)
      meta[k].append({'file':fn,'title':r.get('title'),'creator':r.get('creator'),'lic':(r.get('license') or '')+' '+(r.get('license_version') or ''),'src':r.get('foreign_landing_url')})
    except Exception as e: print('imgfail',k,str(e)[:60],flush=True)
    time.sleep(1)
  print(k,len(meta[k]),flush=True); json.dump(meta,open(OUT+'/meta.json','w'),indent=1); time.sleep(3)
