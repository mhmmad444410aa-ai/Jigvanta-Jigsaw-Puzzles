import pathlib,urllib.request,zipfile,io,re,json,hashlib
from PIL import Image
out=pathlib.Path('art/casual');out.mkdir(parents=True,exist_ok=True)
source='https://opengameart.org/content/assets-ui-casual-free-5-buttons-bars-panels'
url='https://opengameart.org/sites/default/files/wenrexaassetsuicasual.zip'
with urllib.request.urlopen(urllib.request.Request(url,headers={'User-Agent':'Mozilla/5.0 Jigvanta'}),timeout=60) as f:data=f.read()
z=zipfile.ZipFile(io.BytesIO(data))
if z.testzip():raise RuntimeError('Corrupted archive')
assets=[]
for n in z.namelist():
    if not n.lower().endswith('.png'):continue
    try:
        im=Image.open(io.BytesIO(z.read(n)))
        w,h=im.size
        if min(w,h)<20:continue
        assets.append((n,w,h))
    except Exception:continue
print('PNG inventory:',assets)
def pick(key,color,role):
    def score(a):
        n,w,h=a;name=n.lower();stem=pathlib.Path(n).stem.lower();ratio=w/h
        if color not in name:return -10000
        if any(x in stem for x in ['icon','check','close','arrow','lock','coin','star','cross','slider','progress']):return -10000
        if role=='button':
            if not 1.8<=ratio<=5.5:return -10000
            return (100 if 'button' in name or 'btn' in name else 0)+(15 if 'normal' in name else 0)-(30 if 'pressed' in name or 'hover' in name else 0)+min(w,512)/32
        if not .65<=ratio<=2.2:return -10000
        return (100 if 'panel' in name or 'window' in name else 0)+min(w*h,512*512)/8192
    a=max(assets,key=score)
    if score(a)<0:raise RuntimeError('No candidate '+key)
    n,w,h=a; im=Image.open(io.BytesIO(z.read(n))).convert('RGBA')
    bbox=im.getbbox()
    if bbox:im=im.crop(bbox)
    im.save(out/(key+'.png'))
    print('Selected',key,n,im.size)
    return n
used={'button':pick('button','blue','button'),'primary':pick('primary','yellow','button'),'panel':pick('panel','blue','panel')}
(out/'credits.json').write_text(json.dumps({'author':'Wenrexa','license':'CC0','source':source,'archive_sha256':hashlib.sha256(data).hexdigest(),'files':used},indent=2))
