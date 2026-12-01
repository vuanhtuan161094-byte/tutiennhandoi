"""R5: authored Eclipse Fang weapon masters at actual pixel sizes.
The two forked crystal shoulders and open eclipse guard are intentional.
No resampling of an illustration; separate art for the orbit blade.
"""
from pathlib import Path
from PIL import Image, ImageDraw
out=Path(__file__).parent/'generated'
out.mkdir(exist_ok=True)
C=['#090711','#161323','#29213f','#433364','#674d98','#9666d8','#dcbaff','#f6eaff','#9f299b','#ef58c9']
def master():
    im=Image.new('RGBA',(64,144)); d=ImageDraw.Draw(im)
    def p(pts,c): d.polygon(pts,fill=C[c])
    def l(pts,c,w=1): d.line(pts,fill=C[c],width=w)
    # Long straight spear tip, dark central channel, stepped obsidian shoulders.
    p([(32,3),(39,20),(42,40),(42,68),(46,79),(41,91),(36,97),(37,106),(42,113),(38,119),(36,132),(32,140),(28,132),(26,119),(22,113),(27,106),(28,97),(23,91),(18,79),(22,68),(22,40),(25,20)],0)
    p([(32,5),(39,25),(39,68),(43,79),(37,91),(32,94),(27,91),(21,79),(25,68),(25,25)],3)
    p([(32,5),(32,31),(28,44),(30,68),(26,78),(32,92),(23,79),(26,66),(26,26)],4)
    p([(32,5),(37,27),(37,65),(41,79),(34,89),(34,67),(36,42),(32,31)],2)
    p([(32,15),(35,31),(34,48),(36,61),(32,78),(29,65),(30,47),(28,32)],0)
    # Long bevel strips, stepped facets and a concentrated luminous fracture.
    l([(32,5),(27,22),(26,42),(26,67),(22,79),(27,88)],6)
    l([(34,11),(38,26),(38,46),(38,68),(42,79),(37,88)],5)
    l([(32,7),(32,14)],7)
    p([(27,35),(31,30),(30,46),(27,52)],5)
    p([(37,53),(34,60),(36,72),(39,75)],4)
    l([(32,22),(33,35),(30,43),(33,51),(31,61),(34,70),(32,81)],8,2)
    l([(33,35),(30,43),(33,51)],9)
    l([(31,61),(34,70)],9)
    d.point((30,43),fill=C[7])
    # Crescent guard: detached-looking horns with real open negative space.
    for sign in (-1,1):
        def m(pts): return [(32+sign*x,y) for x,y in pts]
        p(m([(4,92),(13,87),(20,77),(27,73),(25,87),(18,96),(25,103),(28,111),(17,107),(9,100)]),0)
        p(m([(6,93),(14,90),(22,80),(25,76),(22,88),(16,96),(22,103),(24,107),(16,103),(9,99)]),3)
        p(m([(9,94),(16,91),(23,81),(22,87),(17,95),(21,101),(15,98)]),5)
        l(m([(25,76),(22,88),(16,96),(22,103)]),6)
        l(m([(10,99),(17,104),(24,107)]),8)
    # Eclipse ring with a transparent-looking dark core and crescent reflection.
    d.ellipse((22,87,42,107),fill=C[0])
    d.ellipse((24,89,40,105),fill=C[4])
    d.ellipse((26,90,38,104),fill=C[0])
    d.arc((24,89,40,105),10,195,fill=C[6],width=2)
    d.arc((25,90,39,104),210,345,fill=C[9],width=1)
    p([(32,85),(35,88),(32,91),(29,88)],6)
    p([(28,107),(36,107),(37,111),(35,114),(35,130),(29,130),(29,114),(27,111)],2)
    for y in range(115,130,4):
        l([(29,y+2),(35,y)],5)
        l([(29,y),(35,y+2)],0)
    p([(32,128),(38,133),(32,140),(26,133)],3)
    p([(32,130),(35,133),(32,137),(29,133)],8)
    d.point((32,132),fill=C[7])
    return im
def minor():
    im=Image.new('RGBA',(25,65));d=ImageDraw.Draw(im)
    d.polygon([(12,1),(16,10),(16,35),(19,41),(15,48),(15,58),(12,63),(9,58),(9,48),(5,41),(8,35),(8,10)],fill=C[0])
    d.polygon([(12,2),(15,11),(15,36),(17,41),(12,47),(7,41),(9,36),(9,11)],fill=C[3])
    d.line([(12,2),(9,11),(9,36),(7,41),(12,45)],fill=C[6])
    d.line([(13,6),(15,13),(15,35),(17,41)],fill=C[5])
    d.line([(12,12),(11,23),(13,31),(12,39)],fill=C[9])
    d.polygon([(2,39),(8,42),(12,39),(16,42),(22,39),(20,47),(12,50),(4,47)],fill=C[2])
    d.line([(2,39),(8,42),(12,39),(16,42),(22,39)],fill=C[6])
    d.ellipse((9,41,15,47),fill=C[8]);d.ellipse((11,42,14,45),fill=C[0])
    d.rectangle((11,49,13,58),fill=C[3])
    d.polygon([(12,56),(15,59),(12,63),(9,59)],fill=C[5])
    return im
for name,im in [('eclipse-blade',master()),('eclipse-shard',minor())]:
    assert im.getchannel('A').getbbox()[0]>0 and im.getchannel('A').getbbox()[1]>0
    im.save(out/(name+'.png'))
