import pathlib,json
from PIL import Image,ImageOps
p=pathlib.Path('art/photos')
out=pathlib.Path('art/thumbs');out.mkdir(parents=True,exist_ok=True)
records=json.loads((p/'credits.json').read_text())
for item in records:
    with Image.open(p/(item['id']+'.jpg')) as raw:
        im=ImageOps.exif_transpose(raw).convert('RGB')
        im.thumbnail((960,720),Image.Resampling.LANCZOS)
        im.save(out/(item['id']+'.jpg'),quality=90,optimize=True)
print('Catalog photos:',len(records),'Full image bytes:',sum(x.stat().st_size for x in p.glob('*.jpg')),'Thumbnail bytes:',sum(x.stat().st_size for x in out.glob('*.jpg')))
