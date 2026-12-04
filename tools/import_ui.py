import pathlib, urllib.request, urllib.parse, zipfile, io, re
root=pathlib.Path(__file__).resolve().parents[1]
out=root/'art/external_ui'
out.mkdir(parents=True,exist_ok=True)
def fetch(url):
    with urllib.request.urlopen(urllib.request.Request(url,headers={'User-Agent':'Jigvanta asset importer'}),timeout=25) as response:
        return response.read()
try:
    page=fetch('https://kenney.nl/assets/ui-pack').decode()
    links=re.findall(r'href=["\x27]([^"\x27]+\.zip[^"\x27]*)',page,re.I)
    archive=None
    for link in links:
        try:
            archive=zipfile.ZipFile(io.BytesIO(fetch(urllib.parse.urljoin('https://kenney.nl',link))))
            break
        except Exception: pass
    if archive is None: raise ValueError('No valid UI archive')
    names=archive.namelist()
    for color in ('green','blue','yellow','red'):
        matches=[n for n in names if n.lower().endswith('.png') and color in n.lower() and 'button' in n.lower() and not any(x in n.lower() for x in ('pressed','square','round','small','check','radio','disabled'))]
        if not matches: continue
        matches.sort(key=lambda n: ('long' not in n.lower() and 'rectangle' not in n.lower(),len(n)))
        (out/(color+'.png')).write_bytes(archive.read(matches[0]))
        print(color,matches[0])
    if not list(out.glob('*.png')): raise ValueError('No matching buttons')
    (out/'LICENSE.txt').write_text('Kenney UI Pack — CC0 1.0\nhttps://kenney.nl/assets/ui-pack\n')
except Exception as e:
    print('External UI unavailable; original theme retained:',e)
