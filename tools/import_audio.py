import pathlib, zipfile, io, urllib.request, re
root=pathlib.Path(__file__).resolve().parents[1]
out=root/'art/audio'
out.mkdir(parents=True,exist_ok=True)
url='https://kenney.nl/media/pages/assets/interface-sounds/fa43c1dd4d-1677589452/kenney_interface-sounds.zip'
req=urllib.request.Request(url,headers={'User-Agent':'Jigvanta asset importer'})
with urllib.request.urlopen(req,timeout=60) as response:
    archive=zipfile.ZipFile(io.BytesIO(response.read()))
names=[n for n in archive.namelist() if n.lower().endswith('.ogg')]
for kind,pattern in [('snap',r'(click|switch|snap)'),('win',r'(confirmation|confirm|select)')]:
    candidates=sorted(n for n in names if re.search(pattern,pathlib.PurePosixPath(n).name,re.I))
    if not candidates: raise RuntimeError('Missing '+kind+' sound')
    (out/(kind+'.ogg')).write_bytes(archive.read(candidates[0]))
    print(kind,candidates[0])
(out/'LICENSE.txt').write_text('Kenney Interface Sounds — CC0 1.0\nhttps://kenney.nl/assets/interface-sounds\nhttps://creativecommons.org/publicdomain/zero/1.0/\n')
