// Shared VFX Studio source baker. R7 grading preserved; data, not code, defines a new recipe.
import fs from "node:fs";
import path from "node:path";
import {pathToFileURL} from "node:url";
const [source,output,preset]=process.argv.slice(2);
const root=path.resolve(source),out=path.resolve(output),cfg=JSON.parse(fs.readFileSync(preset,"utf8"));
fs.mkdirSync(out,{recursive:true});
const load=p=>import(pathToFileURL(path.join(root,p)).href);
const {createFrame,clearFrame,createFx,composite}=await load("src/core/index.js");
const [W,H]=cfg.cell,[AX,AY]=cfg.anchor,COLS=cfg.columns,manifest={};
for(const e of cfg.effects){
 const {name,recipe:p,frames:n,options:opts}=e;
 const mod=await load("src/fx/"+p+".js"),fx=createFx(mod,opts);
 const f=createFrame(W,H,-AX,-AY),aw=COLS*W,ah=Math.ceil(n/COLS)*H;
 const result=Buffer.alloc(aw*ah*4),buf=new Uint8ClampedArray(W*H*4),energies=[];
 let nonblank=0,edgeFrames=0;
 for(let i=0;i<n;i++){
  clearFrame(f);fx.draw(f);composite(f,buf,null,1);
  let energy=0,visible=0,edge=false;
  for(let y=0;y<H;y++)for(let x=0;x<W;x++){
   const k=(y*W+x)*4,c=f.color[y*W+x],ca=c>>>24;
   let r=buf[k],g=buf[k+1],b=buf[k+2],a=buf[k+3];
   const v=Math.max(r,g,b),preserveDark=e.preserve_dark&&ca>=128&&v<75;
   if(!preserveDark&&(a<cfg.grade.min_alpha||v<cfg.grade.min_value)){r=g=b=a=0;}
   else if(!preserveDark){
    const signal=.55*v+.45*(r*54+g*183+b*19)/256;
    const q=cfg.grade.cuts.filter(t=>signal>=t).length;
    [r,g,b]=cfg.grade.ramp[q];a=Math.min(a,v>120?255:190);
   }
   const ix=((Math.floor(i/COLS)*H+y)*aw+(i%COLS)*W+x)*4;
   result[ix]=r;result[ix+1]=g;result[ix+2]=b;result[ix+3]=a;
   if(a){visible++;if(x===0||x===W-1||y===0||y===H-1)edge=true;}
   energy+=a*(.15+.85*Math.max(r,g,b)/255);
  }
  energies.push(energy);if(visible)nonblank++;if(edge)edgeFrames++;fx.update(1/cfg.fps);
 }
 if(nonblank<5)throw Error("insufficient visible frames "+name);
 fs.writeFileSync(path.join(out,name+".rgba"),result);
 const [lo,hi]=e.peak_window||[0,n];let peak=lo;
 for(let i=lo;i<hi;i++)if(energies[i]>energies[peak])peak=i;
 manifest[name]={frames:n,cell:[W,H],anchor:[AX,AY],columns:COLS,size:[aw,ah],nonblank,peak_frame:peak,source:p,edge_frames:edgeFrames};
}
fs.writeFileSync(path.join(out,cfg.manifest),JSON.stringify(manifest,null,2));
