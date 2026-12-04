import pathlib, zipfile, io, urllib.request, urllib.parse, re, wave, math, struct, random
root=pathlib.Path(__file__).resolve().parents[1]
out=root/'art/audio'
out.mkdir(parents=True,exist_ok=True)
def fetch(url):
    with urllib.request.urlopen(urllib.request.Request(url,headers={'User-Agent':'Jigvanta asset importer'}),timeout=25) as response:
        return response.read()
try:
    page=fetch('https://kenney.nl/assets/interface-sounds').decode('utf-8')
    links=re.findall(r'href=["\x27]([^"\x27]+\.zip[^"\x27]*)',page,re.I)
    links=[x for x in links if 'interface' in x.lower()]
    if not links: raise ValueError('No official archive link')
    archive=zipfile.ZipFile(io.BytesIO(fetch(urllib.parse.urljoin('https://kenney.nl',links[0]))))
    names=[n for n in archive.namelist() if n.lower().endswith('.ogg')]
    selected=[]
    for kind,pattern in [('snap',r'(click|switch|snap)'),('win',r'(confirmation|confirm|select)')]:
        candidates=sorted(n for n in names if re.search(pattern,pathlib.PurePosixPath(n).name,re.I))
        if not candidates: raise ValueError('Missing '+kind)
        selected.append((kind,archive.read(candidates[0])))
    for kind,data in selected:
        (out/(kind+'.ogg')).write_bytes(data)
    (out/'LICENSE.txt').write_text('Kenney Interface Sounds — CC0 1.0\nhttps://kenney.nl/assets/interface-sounds\n')
    print('Imported Kenney sounds')
except Exception as e:
    print('External audio unavailable; using original non-musical mechanical effects:',e)
    rng=random.Random(42)
    for kind,duration in [('snap',0.09),('win',0.24)]:
        samples=[]
        for i in range(int(22050*duration)):
            t=i/22050
            envelope=math.exp(-t*38) if kind=='snap' else math.exp(-t*18)
            samples.append(struct.pack('<h',int(11000*envelope*(rng.random()*2-1))))
        with wave.open(str(out/(kind+'.wav')),'wb') as w:
            w.setparams((1,2,22050,0,'NONE','not compressed'))
            w.writeframes(b''.join(samples))
    (out/'LICENSE.txt').write_text('Original synthesized mechanical noise effects; no external assets used.\n')
