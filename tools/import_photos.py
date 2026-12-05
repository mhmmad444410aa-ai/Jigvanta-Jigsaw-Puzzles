#!/usr/bin/env python3
"""Download explicitly approved Wikimedia Commons photos for offline packaging.
No automatic publication or unreviewed search results. Add reviewed file titles to catalog.json.
"""
import json, pathlib, urllib.request, urllib.parse, hashlib, re, html
ROOT=pathlib.Path(__file__).resolve().parents[1]
catalog=json.loads((ROOT/'assets/catalog.json').read_text())
out=ROOT/'art/photos'
out.mkdir(parents=True,exist_ok=True)
def get(url):
    req=urllib.request.Request(url,headers={'User-Agent':'JigvantaAssetImporter/1.0 (https://github.com/mhmmad444410aa-ai/Jigvanta-Jigsaw-Puzzles)'})
    with urllib.request.urlopen(req,timeout=60) as response:
        return response.read()
def plain(value):
    return html.unescape(re.sub('<[^>]+>','',value))
records=[]
for item in catalog:
    if not item.get('reviewed'): continue
    if not re.fullmatch(r'[a-z0-9_-]+',item['id']): raise ValueError('Invalid id')
    query=urllib.parse.urlencode({'action':'query','titles':item['file'],'prop':'imageinfo','iiprop':'url|extmetadata|mime','iiurlwidth':item.get('width',1920),'format':'json'})
    pages=json.loads(get('https://commons.wikimedia.org/w/api.php?'+query))['query']['pages']
    info=next(iter(pages.values()))['imageinfo'][0]
    meta=info['extmetadata']
    license_name=meta.get('LicenseShortName',{}).get('value','')
    if license_name not in ('CC0','CC0 1.0','Public domain','CC BY 4.0','CC BY 3.0','PDM','Public domain mark'): raise ValueError('Unsupported license: '+license_name)
    if info['mime']!='image/jpeg': raise ValueError('JPEG required')
    source=info.get('thumburl',info['url'])
    try:
        data=get(source)
    except Exception:
        # Commons may restrict uncommon thumbnail sizes; retry the original proven size.
        query=urllib.parse.urlencode({'action':'query','titles':item['file'],'prop':'imageinfo','iiprop':'url|extmetadata|mime','iiurlwidth':1600,'format':'json'})
        fallback=next(iter(json.loads(get('https://commons.wikimedia.org/w/api.php?'+query))['query']['pages'].values()))['imageinfo'][0]
        data=get(fallback.get('thumburl',fallback['url']))
    if not data.startswith(b'\xff\xd8'): raise ValueError('Invalid JPEG')
    path=out/(item['id']+'.jpg')
    path.write_bytes(data)
    records.append({'id':item['id'],'file':item['file'],'author':plain(meta.get('Artist',{}).get('value','')),'license':license_name,'license_url':meta.get('LicenseUrl',{}).get('value',''),'source':info['descriptionurl'],'sha256':hashlib.sha256(data).hexdigest(),'category':item['category']})
(out/'credits.json').write_text(json.dumps(records,ensure_ascii=False,indent=2))
print('Imported',len(records),'reviewed photos')
