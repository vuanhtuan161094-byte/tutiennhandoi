#!/usr/bin/env python3
"""Static method comparison only; overlay candidate art on one captured game frame."""
from PIL import Image, ImageDraw, ImageFont
from pathlib import Path
import argparse

def fit(path,size):
    return Image.open(path).convert('RGBA').resize(size,Image.Resampling.LANCZOS)

def blit_center(dst,src,center):
    x=round(center[0]-src.width/2); y=round(center[1]-src.height/2)
    dst.alpha_composite(src,(x,y))

def main():
    p=argparse.ArgumentParser(); p.add_argument('--background',required=True); p.add_argument('--candidate',required=True); p.add_argument('--painterly',required=True); p.add_argument('--blender-trial',required=True); p.add_argument('--output',required=True); a=p.parse_args()
    bg=Image.open(a.background).convert('RGBA')
    if bg.size!=(1280,720): raise SystemExit('Expected exact 1280x720 capture')
    root=Path(a.candidate); bar=52
    stages=[('A · Painterly sprite (static preview)','A',a.painterly),('B · Blender pre-render sword (static preview)','B',a.blender_trial),('C · ImageGen jade + ink hybrid (static preview)','C',str(root/'hero_jian.png'))]
    out=Image.new('RGBA',(1280*3,720+bar),(19,31,27,255))
    for i,(title,method,sword_path) in enumerate(stages):
        tile=Image.new('RGBA',(1280,720+bar),(21,35,30,255)); d=ImageDraw.Draw(tile)
        d.text((18,16),title,fill=(232,240,233,255),font=ImageFont.load_default())
        frame=bg.copy()
        # An isometric ground seal under the actual captured actor's feet.
        if method in ('A','C'):
            seal=fit(root/'ground_seal.png',(370,370)).resize((370,185),Image.Resampling.LANCZOS)
            blit_center(frame,seal,(640,360))
            ink=Image.open(root/'ink_frames/ink_08.png').convert('RGBA').resize((355,268),Image.Resampling.LANCZOS)
            ink.putalpha(ink.getchannel('A').point(lambda x:round(x*.62)))
            blit_center(frame,ink,(640,314))
        if method=='C':
            impact_path=sorted((root/'impact_frames').glob('impact_*.png'))[-1]
            impact=Image.open(impact_path).convert('RGBA').resize((338,169),Image.Resampling.LANCZOS)
            blit_center(frame,impact,(640,360))
        sword=fit(sword_path,(104,312))
        if method!='C': sword=sword.rotate(180,resample=Image.Resampling.BICUBIC,expand=True)
        blit_center(frame,sword,(640,204))
        tile.alpha_composite(frame,(0,bar))
        out.alpha_composite(tile,(i*1280,0))
    d=ImageDraw.Draw(out)
    d.rectangle((0,720+bar,3840,720+bar+40),fill=(15,24,21,240))
    d.text((16,730+bar),'STATIC ART-DIRECTION PREVIEW • SAME CAPTURED GAME BACKGROUND AND FIGHTER SCALE • NOT RUNTIME EVIDENCE',fill=(221,232,223,255),font=ImageFont.load_default())
    Path(a.output).parent.mkdir(parents=True,exist_ok=True); out.convert('RGB').save(a.output,optimize=True)
if __name__=='__main__':main()
