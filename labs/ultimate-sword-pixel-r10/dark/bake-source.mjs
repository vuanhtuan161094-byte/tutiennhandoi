// Source-engine adaptation, not a downloaded VFX atlas.
// pixelfx 0.3.1 (MIT, Patch); simulation adapted upstream from Hugo Duprez (MIT).
// Original Hac Kiem choreography and axial wake below. Source effects retained as
// source-code dependencies with custom palette, timing and geometry.
import fs from "node:fs";
import path from "node:path";
import {pathToFileURL} from "node:url";
const root=path.resolve(process.argv[2]), out=path.resolve(process.argv[3]);
fs.mkdirSync(out,{recursive:true});
const load=p=>import(pathToFileURL(path.join(root,p)).href);
const {createFrame,clearFrame,createFx,painterFor,fit,clamp,smooth,noise,TAU,WHITE,Particles,Bits,Lights,P,PF,B,Rng,band,sparkle}=await load("src/core/index.js");
const {unlight}=await load("src/fx/shadow/_lib.js");
const flames=await load("src/fx/shadow/shadow-flames.js");
const rune=await load("src/fx/arcane/rune-circle.js");
const charge=await load("src/fx/arcane/spell-charge.js");
const slam=await load("src/fx/impacts/ground-slam.js");
const critical=await load("src/fx/impacts/crit-hit.js");
const palette=["#08050e","#211033","#3b1764","#6924ad","#a03be7","#e052d6","#ffc0f2","#fff2ff"];
// Unique axial shadow cleave: fast travelling tip, layered cross-section,
// dark core removes additive light, thin hot rim, trailing embers.
const wake={meta:{duration:.52,loop:false,options:{palette,seed:41}},create(o){
 const C=fit(o.palette,8),R=new Rng(o.seed),ps=new Particles({rng:R,sparks:[WHITE,C[7],C[5],C[3]],ground:()=>Infinity});
 let t=0;
 return {update(dt){t+=dt;ps.update(dt);if(t<.25&&R.chance(.65)){const x=R.range(-20,20),y=R.range(-92,-9);ps.spawn(P.MOTE,x,y,R.range(-20,20),-R.range(80,210),R.range(.18,.4),C[5],1);}},
 draw(p){const q=clamp(t/.24),fade=1-smooth(.27,.52,t),head=-94+104*q;
   if(fade<=0)return;
   const tail=Math.max(-126,head-112), width=14+5*Math.sin(q*Math.PI);
   const shape=(x,y)=>{const u=clamp((head-y)/(head-tail||1));const center=2*Math.sin(y*.13-t*24);const r=width*Math.pow(Math.sin(Math.PI*Math.min(.99,.06+u*.92)),.55)*(1+.12*noise(y*.3,t*7));return [Math.abs(x-center),r,u];};
   p.shade(-42,tail-2,42,head+2,(x,y,o)=>{const [d,r,u]=shape(x,y);if(y>head||y<tail||d>r)return;const v=d/Math.max(1,r);o.c=v>.90?C[6]:v>.72?C[4]:v>.52?C[2]:C[0];if(v>.94&&u<.72)o.c=WHITE;o.a=fade;o.k=v>.75?.20*fade:0;});
   for(let i=0;i<7;i++){const y=head-6-i*14;if(y<tail)continue;const [_,r]=shape(0,y);p.glow(r*.85,y,9,C[5],.22*fade);p.glow(-r*.85,y,9,C[4],.20*fade);}
   unlight(p,-42,tail-2,42,head+2,(x,y)=>{const [d,r]=shape(x,y);return y>=tail&&y<=head&&d<r*.48;},.04);
   ps.draw(p); }
 };
}};
// Custom impact built using original engine's physics primitives; ground-slam
// adds contact cracks and expanding front separately.
const shatter={meta:{duration:1.55,loop:false,options:{palette,seed:72}},create(o){
 const C=fit(o.palette,8),R=new Rng(o.seed),ps=new Particles({rng:R,ground:()=>0,sparks:[WHITE,C[7],C[5],C[3]]}),bits=new Bits({ground:()=>0}),lights=new Lights();
 let t=0;
 lights.add(0,-10,58,C[5],.6,.6);lights.add(0,-4,29,WHITE,.8,.12);
 for(let i=0;i<44;i++){const a=-Math.PI/2+R.range(-1.32,1.32),v=R.range(100,290);ps.spawn(P.SPARK,R.range(-5,5),-3,Math.cos(a)*v,Math.sin(a)*v,R.range(.2,.65),C[6]);}
 for(let i=0;i<12;i++){const a=-Math.PI/2+R.range(-1.2,1.2),v=R.range(85,175);bits.add({kind:B.SHARD,x:R.range(-5,5),y:-3,vx:Math.cos(a)*v,vy:Math.sin(a)*v,a:R.range(0,TAU),va:R.range(-7,7),s:R.range(2,4),c:C[1],ramp:[C[0],C[2],C[4],C[6]],g:.6,drag:.7,bounce:.25,life:R.range(.6,1.3)});}
 for(let i=0;i<18;i++)ps.spawn(P.SMOKE,R.range(-8,8),-R.range(2,8),R.range(-72,72),-R.range(8,58),R.range(.75,1.35),C[2],R.range(3,7),R.range(0,.10),PF.BACK);
 return {update(dt){t+=dt;ps.update(dt);bits.update(dt);lights.update(dt);},drawBack(p){ps.draw(p,"back");},draw(p){const f=1-smooth(0,.19,t);if(f>0){sparkle(p,0,-4,18*f+2,WHITE,C[5],f);p.glow(0,-5,38,C[5],.55*f);}bits.draw(p);ps.draw(p,"front");lights.draw(p);}};
}};
const W=320,H=288,AX=160,AY=236,COLS=8;
const jobs=[
 {name:"seal",mod:rune,n:40,dt:1/30,opts:{palette,seed:18}},
 {name:"charge",mod:charge,n:32,dt:1/30,opts:{palette,seed:21,x:-15,y:22}},
 {name:"flame",mod:flames,n:48,dt:1/30,opts:{palette,seed:27}},
 {name:"wake",mod:wake,n:32,dt:1/60,opts:{palette,seed:41}},
 {name:"slam",mod:slam,n:68,dt:1/30,opts:{palette,stone:"#352049",reach:88,seed:34}},
 {name:"shatter",mod:shatter,n:48,dt:1/30,opts:{palette,seed:72}},
 {name:"hit",mod:critical,n:24,dt:1/40,opts:{palette,seed:19}},
];
const manifest={};
for(const j of jobs){
 const frame=createFrame(W,H,-AX,-AY), aw=COLS*W,ah=Math.ceil(j.n/COLS)*H;
 const color=Buffer.alloc(aw*ah*4),light=Buffer.alloc(aw*ah*3);
 const fx=createFx(j.mod,j.opts);let nonblank=0,peak=0,best=-1;
 for(let i=0;i<j.n;i++){
   clearFrame(frame);fx.draw(frame);
   let energy=0,visible=0;
   for(let y=0;y<H;y++)for(let x=0;x<W;x++){
      const k=y*W+x,c=frame.color[k],l=frame.light[k],a=c>>>24;
      const cr=c&255,cg=(c>>>8)&255,cb=(c>>>16)&255;
      const lr=l&255,lg=(l>>>8)&255,lb=(l>>>16)&255;
      const ix=(Math.floor(i/COLS)*H+y)*aw+(i%COLS)*W+x;
      color[ix*4]=cr;color[ix*4+1]=cg;color[ix*4+2]=cb;color[ix*4+3]=a;
      light[ix*3]=lr;light[ix*3+1]=lg;light[ix*3+2]=lb;
      energy+=lr+lg+lb+(a/255)*(cr+cg+cb)*.25;
      if(a||lr||lg||lb)visible++;
   }
   if(visible)nonblank++;
   if(energy>best){best=energy;peak=i;}
   fx.update(j.dt);
 }
 if(nonblank<5)throw new Error("Insufficient visible frames "+j.name);
 fs.writeFileSync(path.join(out,j.name+".rgba"),color);
 fs.writeFileSync(path.join(out,j.name+".rgb"),light);
 manifest[j.name]={frames:j.n,cell:[W,H],anchor:[AX,AY],columns:COLS,size:[aw,ah],nonblank,peak_frame:peak};
}
fs.writeFileSync(path.join(out,"source-manifest.json"),JSON.stringify(manifest,null,2));
console.log(JSON.stringify(manifest,null,2));
