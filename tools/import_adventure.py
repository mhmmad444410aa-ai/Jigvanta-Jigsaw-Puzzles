import pathlib,urllib.request,urllib.parse,zipfile,io,re,json
out=pathlib.Path('art/adventure');out.mkdir(parents=True,exist_ok=True)
url='https://kenney.nl/assets/ui-pack-adventure'
def get(u):
    with urllib.request.urlopen(urllib.request.Request(u,headers={'User-Agent':'Mozilla/5.0 Jigvanta'}),timeout=45) as f:return f.read()
archive=None
sources=[
    'https://kenney.nl/media/pages/assets/ui-pack-adventure/9a877376bc-1723597274/kenney_ui-pack-adventure.zip',
    'https://opengameart.org/sites/default/files/kenney_ui-pack-adventure.zip',
]
errors=[]
for source in sources:
    for attempt in range(2):
        try:
            candidate=zipfile.ZipFile(io.BytesIO(get(source)))
            if candidate.testzip() is not None:raise ValueError('Corrupt archive')
            archive=candidate
            print('Downloaded verified ZIP:',source)
            break
        except Exception as e:errors.append(str(e))
    if archive is not None:break
if archive is None:raise RuntimeError('Adventure download failed: '+str(errors))
names=[n for n in archive.namelist() if n.lower().endswith('.png') and not any(x in n.lower() for x in ('spritesheet','preview','sample'))]
print('Available assets:',names)
def choose(key,terms,exclude=()):
    matches=[n for n in names if any(t in pathlib.Path(n).stem.lower() for t in terms) and not any(t in pathlib.Path(n).stem.lower() for t in exclude)]
    if not matches:raise RuntimeError('Missing adventure asset '+key)
    matches.sort(key=lambda n:('2x' not in n.lower(), 'brown' not in n.lower(), len(pathlib.Path(n).stem),n))
    p=matches[0];(out/(key+'.png')).write_bytes(archive.read(p));return p
used={}
used['button']=choose('button',['button'],['pressed','square','round','disabled','small','icon','check'])
used['panel']=choose('panel',['panel'],['small','transparent'])
(out/'credits.json').write_text(json.dumps({'source':url,'license':'CC0 1.0','files':used},indent=2))
print('Adventure assets:',used)
