import pathlib,urllib.request,zipfile,io,shutil
out=pathlib.Path('art/external_ui')
out.mkdir(parents=True,exist_ok=True)
def get(url):
    with urllib.request.urlopen(urllib.request.Request(url,headers={'User-Agent':'Jigvanta/1.0'}),timeout=60) as f:return f.read()
try:
    z=zipfile.ZipFile(io.BytesIO(get('https://ambientcg.com/get?file=Wood001_1K-JPG.zip')))
    name=next(n for n in z.namelist() if n.lower().endswith('_color.jpg'))
    (out/'wood.jpg').write_bytes(z.read(name))
    print('ambientCG Wood001 CC0 imported')
except Exception as e:
    print('Wood import failed, using bundled wood:',e)
font=pathlib.Path('/usr/share/fonts/truetype/noto/NotoSans-Regular.ttf')
if font.exists():shutil.copyfile(font,out/'interface.ttf')
(out/'FINISH_LICENSES.txt').write_text('Wood001: ambientCG CC0 https://ambientcg.com/view?id=Wood001\nNoto Sans: SIL OFL 1.1 https://github.com/notofonts/noto-fonts\n')
