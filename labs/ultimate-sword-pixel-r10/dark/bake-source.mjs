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
// R5: a formation on the ground plane, authored as a time-varying
// set of broken eclipse sectors, not a squashed opaque illustration.
const formation={meta:{duration:2.1,loop:false,options:{palette,seed:83}},draw(p,t,o){
 const C=fit(o.palette,8),grow=smooth(0,.28,t),lock=smooth(.28,.60,t),hit=.90,post=Math.max(0,t-hit);
 const decay=1-smooth(.13,.85,post),collapse=smooth(.02,.40,post),a=grow*decay;
 if(a<=0)return;
 const sy=.43,rot=t*.32;
 const at=(r,g)=>[r*Math.cos(g),r*sy*Math.sin(g)];
 const arc=(r,g0,g1,hot,alpha)=>{
   const n=Math.ceil((g1-g0)*r*1.25);
   let last=null;
   for(let k=0;k<=n;k++){
      const g=g0+(g1-g0)*k/n,pt=at(r,g);
      const front=Math.sin(g)>0,edge=hot?C[6]:front?C[5]:C[3];
      if(last){p.line(last[0],last[1],pt[0],pt[1],edge,alpha);if(hot)p.line(last[0],last[1]+1,pt[0],pt[1]+1,C[4],alpha*.8);}
      if(k%12===0)p.glow(pt[0],pt[1],5,hot?C[5]:C[4],alpha*.20);
      last=pt;
   }
 };
 // Three sequential concentric broken rails, with open negative space.
 for(let j=0;j<6;j++){
   const g=rot+j*TAU/6,open=smooth(j*.045,j*.045+.12,t),dr=collapse*(8+(j%3)*6);
   const span=(.80-.25*collapse)*open;
   if(span<=0)continue;
   arc(92+dr,g+.10,g+.10+span,j%3===0,a);
   if(lock>0)arc(67-dr*.35,-g-.80*lock,-g+.05,j%2===0,a*lock*.86);
   const [x,y]=at(80+dr,g+.51);
   if(open>.7){
     p.line(x-3,y,x,y-3,C[5],a);p.line(x,y-3,x+3,y,C[6],a);p.line(x+3,y,x,y+3,C[4],a);p.line(x,y+3,x-3,y,C[4],a);
     p.glow(x,y,7,C[5],a*.32);
     if(j%2===0&&lock>.3){const [x2,y2]=at(34,g+.51);p.line(x,y,x2,y2,C[3],a*lock*.75);}
   }
 }
 // Four inward crescent seals that close then break outward at contact.
 for(let j=0;j<4;j++){
   const g=-rot*1.6+j*TAU/4,rr=32+collapse*22;
   arc(rr,g+.10,g+.82,C[6]!==0,a*lock*.84);
   const [x,y]=at(rr,g+.43);p.glow(x,y,9,C[4],a*lock*.24);
 }
 // Thin floor light only: no painted purple disk.
 p.glow(0,0,32,C[3],a*.19);
 if(post>0&&post<.6){
   const f=1-smooth(.05,.6,post),r=14+post*130;
   for(let j=0;j<5;j++){const g=j*TAU/5+rot;arc(r,g,g+.42,true,f*.82);}
 }
}};
const relay={meta:{duration:.45,loop:false,options:{palette,seed:11}},draw(p,t,o){
 const C=fit(o.palette,8),a=1-smooth(.30,.45,t);
 if(a<=0)return;
 for(let j=0;j<4;j++){
  const x=-j*10,y=Math.sin(t*30-j*.8)*3;
  p.beam(x-17,y,x,y,3-j*.4,C[3+j%3],a*.75);
  p.glow(x,y,8-j,C[4],a*.24);
 }
 p.circle(0,0,4,C[1],a);p.ring(0,0,5,1,C[6],a);
 p.glow(0,0,10,C[5],a*.40);unlight(p,-4,-4,4,4,(x,y)=>x*x+y*y<9,0);
}};

const W=320,H=288,AX=160,AY=236,COLS=8;
const jobs=[
 {name:"formation",mod:formation,n:64,dt:1/30,opts:{palette,seed:83}},
 {name:"relay",mod:relay,n:28,dt:1/60,opts:{palette,seed:11}},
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
