// R7: return to the proven source-recipe workflow. Fresh local bake from
// pinned pixelfx, not an illustration or a generated geometry substitute.
// MIT upstream notices retained. Source color and light are composited
// using the engine's own composite() before contrast grading.
import fs from "node:fs";
import path from "node:path";
import {pathToFileURL} from "node:url";
const root=path.resolve(process.argv[2]),out=path.resolve(process.argv[3]);
fs.mkdirSync(out,{recursive:true});
const load=p=>import(pathToFileURL(path.join(root,p)).href);
const {createFrame,clearFrame,createFx,composite}=await load("src/core/index.js");
const palette=["#141029","#31205e","#5424a2","#823af3","#c05cff","#ed83f2","#e2baff","#fff3ff"];
const voidPalette=["#07050d","#171027","#351756","#6628a9","#a03bea","#e55edb","#efc0ff","#fff3ff"];
const jobs=[
 ["charge","arcane/spell-charge",48,{palette,seed:21,x:-15,y:22}],
 ["rune","arcane/rune-circle",120,{palette,seed:18}],
 ["circle","arcane/magic-circle-cast",118,{palette,seed:6}],
 ["slash","melee/sword-slash",24,{palette,sparks:["#fff3ff","#e2baff","#bd60ff","#6934b7"],seed:2}],
 ["burst","arcane/mana-burst",55,{palette,seed:9}],
 ["slam","impacts/ground-slam",97,{palette,stone:"#37274d",reach:88,seed:34}],
 ["hit","impacts/crit-hit",24,{palette,seed:19}],
 ["void","shadow/void-orb",96,{palette:voidPalette,seed:5}],
 ["darkburst","shadow/dark-explosion",114,{palette:voidPalette,seed:6}],
];
const W=320,H=288,AX=160,AY=236,COLS=8,manifest={};
for(const [name,p,n,opts] of jobs){
 const mod=await load("src/fx/"+p+".js"), fx=createFx(mod,opts);
 const f=createFrame(W,H,-AX,-AY), aw=COLS*W,ah=Math.ceil(n/COLS)*H;
 const result=Buffer.alloc(aw*ah*4), buf=new Uint8ClampedArray(W*H*4);
 const energies=[];let nonblank=0;
 for(let i=0;i<n;i++){
  clearFrame(f);fx.draw(f);composite(f,buf,null,1);
  let energy=0,visible=0;
  for(let y=0;y<H;y++)for(let x=0;x<W;x++){
   const k=(y*W+x)*4, c=f.color[y*W+x], ca=c>>>24;
   let r=buf[k],g=buf[k+1],b=buf[k+2],a=buf[k+3];
   const v=Math.max(r,g,b), preserveDark=(name==="void"||name==="darkburst")&&ca>=128&&v<75;
   // Same principle as the approved blue pipeline: discard faint haze,
   // maintain crisp opaque pixels and raise actual bright edges.
   // Do not remove black cores of specifically dark effects.
   if(!preserveDark&&(a<15||v<54)){r=g=b=a=0;}
   else if(!preserveDark){
    const signal=.55*v+.45*(r*54+g*183+b*19)/256;
    const ramp=[[32,20,77],[79,39,150],[128,59,220],[187,83,249],[237,148,255],[253,239,255]];
    const q=[86,120,161,201,247].filter(t=>signal>=t).length;
    [r,g,b]=ramp[q]; a=Math.min(a,v>120?255:190);
   }
   const ix=((Math.floor(i/COLS)*H+y)*aw+(i%COLS)*W+x)*4;
   result[ix]=r;result[ix+1]=g;result[ix+2]=b;result[ix+3]=a;
   if(a)visible++;energy+=a*(.15+.85*Math.max(r,g,b)/255);
  }
  energies.push(energy);if(visible)nonblank++;fx.update(1/30);
 }
 if(nonblank<5)throw Error("insufficient frames "+name);
 fs.writeFileSync(path.join(out,name+".rgba"),result);
 let lo=0,hi=energies.length;
 // Known contact windows of the source recipes; don't pick late decay.
 if(name==="darkburst"){lo=15;hi=34;}else if(name==="burst"){lo=5;hi=20;}else if(name==="slam"){lo=0;hi=18;}
 let peak=lo;for(let i=lo;i<hi;i++)if(energies[i]>energies[peak])peak=i;
 manifest[name]={frames:n,cell:[W,H],anchor:[AX,AY],columns:COLS,size:[aw,ah],nonblank,peak_frame:peak,source:p};
}
fs.writeFileSync(path.join(out,"r7-manifest.json"),JSON.stringify(manifest,null,2));
console.log(JSON.stringify(manifest,null,2));
