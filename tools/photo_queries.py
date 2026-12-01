import urllib.request,urllib.parse,re,time,json,os,sys,io
from PIL import Image
UA={'User-Agent':'BOATSFitnessApp/1.0 (https://github.com/boatsapp/boats)'}
OUT=sys.argv[1]; os.makedirs(OUT,exist_ok=True)
Q={'basketball':'basketball game','soccer':'soccer match','tennis':'tennis player','pickleball':'pickleball','volleyball':'volleyball','beach-volleyball':'beach volleyball','golf':'golfer swing','disc-golf':'disc golf','football':'flag football','baseball':'baseball batter','hockey':'ice hockey','roller-hockey':'roller hockey','racquetball':'racquetball','squash':'squash sport','badminton':'badminton','table-tennis':'table tennis','ultimate':'ultimate frisbee','lacrosse':'lacrosse','rugby':'rugby','spikeball':'roundnet','wrestling':'wrestling match','bowling':'bowling','dodgeball':'dodgeball','handball':'handball','skateboard':'skateboarding','dance':'dancing','padel':'padel','platform-tennis':'platform tennis','fencing':'fencing','water-polo':'water polo','kickball':'kickball','climbing-gym':'climbing gym','swim':'swimming freestyle','hike':'hiking trail','rucking':'rucking backpack','walk':'walking','trail-run':'trail running','cycling-outdoor':'road cycling','mtb':'mountain biking','rock-climb':'rock climbing','bouldering':'bouldering','sparring':'boxing sparring','bjj':'brazilian jiu-jitsu','muay-thai':'muay thai','boxing-class':'boxing training','kickboxing':'kickboxing','ski':'skiing','snowboard':'snowboarding','xc-ski':'cross-country skiing','skate':'ice skating','rollerblade':'inline skating','surf':'surfing','kayak':'kayaking','sup':'stand up paddleboarding','heavy-bag':'punching bag','hiit':'burpees exercise','yoga':'yoga pose','pilates':'pilates','reformer':'pilates reformer','spin':'indoor cycling class','skierg':'ski erg','air-bike':'air bike exercise','battle-ropes':'battle ropes','rowing':'rowing machine','hyrox':'hyrox','wall-ball':'wall ball exercise','sled-push':'sled push','burpee':'burpee','barre':'barre exercise','hot-yoga':'yoga class','stretching':'stretching exercise','tai-chi':'tai chi','jumping-jacks':'jumping jacks','dance-fitness':'zumba','water-aerobics':'water aerobics','crossfit-wod':'crossfit','bootcamp':'outdoor fitness bootcamp','kb-circuit':'kettlebell swing','circuit':'circuit training'}
LIC='haswbstatement:P275=Q6938433|P6216=Q19652'
res={}
for k,q in Q.items():
  try:
    u='https://commons.wikimedia.org/w/index.php?'+urllib.parse.urlencode({'search':q+' '+LIC,'title':'Special:Search','ns6':'1','fulltext':'1','limit':'12'})
    h=urllib.request.urlopen(urllib.request.Request(u,headers=UA),timeout=30).read().decode()
    files=[]; [files.append(f) for f in re.findall(r'href="/wiki/(File:[^"]+\.(?:jpe?g|JPG|JPEG|png|webp))"',h) if f not in files]
    res[k]=files[:4]; got=0
    for i,f in enumerate(files[:4]):
      time.sleep(1.5)
      t='https://commons.wikimedia.org/wiki/Special:FilePath/'+urllib.parse.quote(f[5:])+'?width=360'
      try:
        b=urllib.request.urlopen(urllib.request.Request(t,headers=UA),timeout=30).read(); im=Image.open(io.BytesIO(b)).convert('RGB'); im.thumbnail((360,360)); im.save(f'{OUT}/{k}__{i}.jpg','JPEG',quality=70); got+=1
      except Exception as e: print('thumbfail',k,f,e,flush=True)
    print(k,len(files),got,flush=True)
  except Exception as e: print('fail',k,e,flush=True)
  time.sleep(1.5)
  json.dump(res,open(OUT+'/res.json','w'),indent=0)
