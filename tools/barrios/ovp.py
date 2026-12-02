import sys, time, json, urllib.request, urllib.parse
MIRRORS=["https://maps.mail.ru/osm/tools/overpass/api/interpreter","https://overpass-api.de/api/interpreter","https://overpass.kumi.systems/api/interpreter","https://overpass.private.coffee/api/interpreter"]
q=open(sys.argv[1],encoding='utf-8').read(); out=sys.argv[2]
for attempt in range(6):
    for m in MIRRORS:
        try:
            req=urllib.request.Request(m,data=urllib.parse.urlencode({'data':q}).encode(),headers={'User-Agent':'ser-propietario-research/0.1'})
            body=urllib.request.urlopen(req,timeout=200).read()
            d=json.loads(body)
            open(out,'wb').write(body); print('OK',m,len(d.get('elements',[]))); sys.exit(0)
        except Exception as e:
            print('fail',m,str(e)[:80])
    time.sleep(10*(attempt+1))
sys.exit(1)
