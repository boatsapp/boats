# Fetch named Wikimedia Commons files with license + author. Usage: python3 -I tools/photos/wikimedia_fetch.py <outdir> "File1.jpg|File2.jpg"
import urllib.request,urllib.parse,json,time,io,os,sys,re
from PIL import Image
UA={'User-Agent':'BOATSFitnessApp/1.0 (https://github.com/boatsapp/boats)'}
OUT=sys.argv[1]; os.makedirs(OUT,exist_ok=True)
FILES=sys.argv[2].split('|')
def get(u,tries=5):
  for t in range(tries):
    try: return urllib.request.urlopen(urllib.request.Request(u,headers=UA),timeout=40).read()
    except Exception as e:
      if '429' in str(e): time.sleep(25*(t+1)); continue
      raise
  raise Exception('429 giving up')
meta={}
if os.path.exists(OUT+'/meta.json'): meta=json.load(open(OUT+'/meta.json'))
for f in FILES:
  if f in meta: continue
  d=json.loads(get('https://commons.wikimedia.org/w/api.php?'+urllib.parse.urlencode({'action':'query','titles':'File:'+f,'prop':'imageinfo','iiprop':'url|extmetadata','iiurlwidth':'640','format':'json'})))
  pg=list(d['query']['pages'].values())[0]; ii=(pg.get('imageinfo') or [{}])[0]; em=ii.get('extmetadata',{})
  lic=(em.get('LicenseShortName',{}) or {}).get('value',''); art=re.sub('<[^>]+>','',(em.get('Artist',{}) or {}).get('value',''))[:80]
  th=ii.get('thumburl')
  meta[f]={'lic':lic,'artist':art.strip(),'url':ii.get('descriptionurl','')}
  if th:
    time.sleep(3); b=get(th); im=Image.open(io.BytesIO(b)).convert('RGB'); im.thumbnail((640,640)); im.save(OUT+'/'+re.sub(r'[^A-Za-z0-9]+','_',f)[:60]+'.jpg',quality=82)
  print(f,'|',lic,'|',art[:40],flush=True); json.dump(meta,open(OUT+'/meta.json','w'),indent=1); time.sleep(4)
