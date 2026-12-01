from pathlib import Path
from PIL import Image
import sys, json
src=Path(sys.argv[1]); dst=Path(sys.argv[2]); dst.mkdir(parents=True, exist_ok=True)
img=Image.open(src/'sword'/'000.png').convert('RGBA')
alpha=img.getchannel('A')
bounds=alpha.getbbox()
assert bounds and alpha.getextrema()[0]==0, 'Sword must contain transparent pixels'
assert bounds[3]-bounds[1]>80, 'Sword too small or empty'
img.crop(bounds).save(dst/'sword.png')
manifest={'sword_crop':bounds,'sword_size':list(img.crop(bounds).size),'frames':{}}
for name in ['charge','slash','hit']:
    atlas=Image.new('RGB',(6*256,6*256))
    visible=0
    for i in range(36):
        frame=Image.open(src/name/f'{i:03}.png').convert('RGB')
        frame=frame.resize((256,256),Image.Resampling.LANCZOS)
        if frame.getbbox(): visible+=1
        atlas.paste(frame,((i%6)*256,(i//6)*256))
    assert visible>=2, f'{name}: no visible particle frames'
    atlas.save(dst/f'{name}.png')
    manifest['frames'][name]={'count':36,'nonblack':visible,'tile':256,'columns':6,'fps':24,'blend':'add'}
(dst/'manifest.json').write_text(json.dumps(manifest,indent=2))
