import { chromium } from "playwright";
import fs from "node:fs";
import path from "node:path";
const out=path.resolve(process.argv[2]??"artifacts/ultimate-vfx-evidence");
const raw=path.join(out,"raw-video"); fs.mkdirSync(raw,{recursive:true});
const errors=[];
const browser=await chromium.launch({headless:true,args:["--use-gl=angle","--use-angle=swiftshader","--enable-unsafe-swiftshader","--disable-dev-shm-usage"]});
const context=await browser.newContext({viewport:{width:1280,height:720},deviceScaleFactor:1,recordVideo:{dir:raw,size:{width:1280,height:720}}});
const videoStart=Date.now();
const page=await context.newPage();
await page.addInitScript(()=>{
  window.__ultimateFrameTimes=[]; window.__ultimateCastSamples=[]; let previous=null;
  const step=now=>{if(previous!==null)window.__ultimateFrameTimes.push({t:now,dt:now-previous});previous=now;if(window.__ultimateFrameTimes.length>12000)window.__ultimateFrameTimes.shift();const s=window.__tndM01;if(s?.castingUltimate){const last=window.__ultimateCastSamples.at(-1);if(!last||last.progress!==Number(s.ultimateProgress))window.__ultimateCastSamples.push({wall:Date.now(),perf:now,progress:Number(s.ultimateProgress),root:Number(s.ultimateRoot),fxValid:Boolean(s.ultimateFxValid),fxRoot:Number(s.ultimateFxRoot),fxResolved:Boolean(s.ultimateFxResolved),cloudAlpha:Number(s.ultimateFxCloudAlpha),sealAlpha:Number(s.ultimateFxSealAlpha),swordAlpha:Number(s.ultimateFxSwordAlpha),swordY:Number(s.ultimateFxSwordY)});}if(window.__ultimateCastSamples.length>200)window.__ultimateCastSamples.shift();requestAnimationFrame(step);};
  requestAnimationFrame(step);
});
page.on("pageerror",e=>errors.push(String(e)));
page.on("console",m=>{if(m.type()==="error")errors.push(m.text());});
const state=()=>page.evaluate(()=>window.__tndM01);
const stats=items=>{const a=items.map(x=>x.dt).filter(x=>x>0&&x<250).sort((x,y)=>x-y);if(!a.length)return {frames:0,meanMs:null,p95Ms:null,meanFps:null};const m=a.reduce((x,y)=>x+y,0)/a.length;return {frames:a.length,meanMs:Number(m.toFixed(2)),p95Ms:Number(a[Math.floor((a.length-1)*.95)].toFixed(2)),meanFps:Number((1000/m).toFixed(1))};};
let captureStatus="NOT_VERIFIED",actualHitStatus="NOT_VERIFIED",gameplayStatus="NOT_VERIFIED",runtimeVideoStatus="NOT_VERIFIED";
let castRoot=-1,castObservedMs=0,castPerf=0,castStartMs=0,castDurationMs=0,castWallDurationMs=0,resolveObservedMs=0,resolvePerf=0,opening=null,resolvedState=null,finalState=null,beforeFrameStats=null,duringFrameStats=null,phaseSamples=[],phasePerfMs={},phaseSnapshots=[];
try {
  await page.goto("http://127.0.0.1:8765/index.html",{waitUntil:"domcontentloaded",timeout:90000});
  await page.waitForFunction(()=>window.__tndM01?.tick>5,{},{timeout:120000});
  await page.screenshot({path:path.join(out,"01-village.png")});
  await page.waitForTimeout(1600);
  beforeFrameStats=stats(await page.evaluate(()=>window.__ultimateFrameTimes.slice(-90)));
  await page.mouse.click(1080,240);
  await page.waitForFunction(()=>window.__tndM01?.auto===true,{},{timeout:15000});
  await page.waitForFunction(()=>window.__tndM01?.safe===false,{},{timeout:90000});
  await page.waitForFunction(()=>window.__tndM01?.impacts>0&&window.__tndM01?.kills>0,{},{timeout:180000});
  gameplayStatus="PASS";
  const before=await state();
  const openingHandle=await page.waitForFunction(()=>window.__tndM01?.castingUltimate?window.__tndM01:null,{},{timeout:300000});
  opening=await openingHandle.jsonValue();
  castRoot=Number(opening.ultimateRoot); castObservedMs=Date.now()-videoStart; castPerf=await page.evaluate(()=>performance.now());
  const ticks=Number(opening.ultimateResolveTick)-Number(opening.ultimateCastStartTick);
  castDurationMs=ticks*Number(opening.tickSeconds)*1000;
  castStartMs=castObservedMs-clampf(Number(opening.ultimateProgress),0,1)*castDurationMs;
  const initialSerial=Number(before?.ultimate??0);
  await page.waitForFunction(root=>{
    const s=window.__tndM01;
    return s&&s.castingUltimate&&Number(s.ultimateRoot)===root&&Number(s.ultimateProgress)>=0.53;
  },castRoot,{timeout:12000});
  const midCast=await state();
  await page.screenshot({path:path.join(out,"05-live-natural-cast-window.png")});
  const midAfterScreenshot=await state();
  phaseSnapshots.push({name:"05-live-natural-cast-window.png",beforeProgress:Number(midCast.ultimateProgress),afterProgress:Number(midAfterScreenshot?.ultimateProgress??-1),beforeTick:Number(midCast.tick),afterTick:Number(midAfterScreenshot?.tick??-1),resolvedAfterScreenshot:Number(midAfterScreenshot?.ultimate??0)>initialSerial,root:Number(midCast.ultimateRoot),note:"The direct browser screenshot can advance the software-rendered game; use telemetry for timing and do not label this image as an exact phase."});
  const resolvedHandle=await page.waitForFunction(({root,serial})=>{
    const s=window.__tndM01;
    return s&&Number(s.ultimate)>serial&&Number(s.ultimateRoot)===root?s:null;
  },{root:castRoot,serial:initialSerial},{timeout:15000});
  const resolved=await resolvedHandle.jsonValue();
  resolvedState=resolved;
  resolveObservedMs=Date.now()-videoStart; resolvePerf=await page.evaluate(()=>performance.now());
  captureStatus=Number(resolved.ultimateRoot)===castRoot?"PASS":"FAIL_ROOT_MISMATCH";
  phaseSnapshots.push({name:"resolve-state",tick:Number(resolved.tick),root:Number(resolved.ultimateRoot),hits:Number(resolved.ultimateHitCount)});
  await page.waitForTimeout(260);
  phaseSnapshots.push({name:"post-resolve-sample",tick:Number((await state())?.tick??-1),root:Number(castRoot)});
  await page.waitForTimeout(740);
  phaseSamples=await page.evaluate(()=>window.__ultimateCastSamples.slice());
  const sampleAt=(p)=>phaseSamples.find(x=>Number(x.root)===castRoot&&Number(x.progress)>=p)??phaseSamples.filter(x=>Number(x.root)===castRoot).at(-1);
  const p04=sampleAt(0.04),p27=sampleAt(0.27),p53=sampleAt(0.53),p70=sampleAt(0.70),p90=sampleAt(0.90);
  const samplePerf=p=>p?.perf?Number(p.perf):null;
  phasePerfMs={khoiY:samplePerf(p04),nguKiem:samplePerf(p27),quyNhat:samplePerf(p53),thienKiem:samplePerf(p70),preResolve:samplePerf(p90)};
  const initialProgress=clampf(Number(opening.ultimateProgress),0,1);
  castWallDurationMs=(resolveObservedMs-castObservedMs)/Math.max(0.05,1.0-initialProgress);
  castStartMs=castObservedMs-initialProgress*castWallDurationMs;
  await page.waitForTimeout(1220);
  finalState=await state();
  duringFrameStats=stats(await page.evaluate(({from,to})=>window.__ultimateFrameTimes.filter(x=>x.t>=from&&x.t<=to),{from:castPerf-300,to:resolvePerf+1250}));
  actualHitStatus=Number(resolved.ultimateHitCount)>0?"PASS":"NO_ACTUAL_HIT_RECORDED";
} catch(e) {
  errors.push(String(e)); finalState=await state().catch(()=>null);
  await page.screenshot({path:path.join(out,"failure.png")}).catch(()=>{});
} finally {
  const video=page.video(); await context.close(); await browser.close();
  if(video){
    const source=await video.path().catch(()=>null);
    if(source&&fs.existsSync(source)){
      const full=path.join(out,"ultimate-gameplay-full.webm"); fs.copyFileSync(source,full);
      if(castStartMs>0&&castWallDurationMs>0){
        runtimeVideoStatus="CAPTURED_UNALIGNED_TO_VFX_EVENTS";
      }
    }
  }
  const result={gameplayStatus,captureStatus,actualHitStatus,runtimeVideoStatus,naturalPlayOnly:true,renderer:"Playwright Chromium 134 with WebGL2 SwiftShader software rendering",castRoot,resolvedRoot:resolvedState?.ultimateRoot??null,rootCorrelated:resolvedState?Number(resolvedState.ultimateRoot)===castRoot:false,castObservedMs,castStartMs:Number(castStartMs.toFixed(1)),castDurationMs:Number(castDurationMs.toFixed(1)),castWallDurationMs:Number(castWallDurationMs.toFixed(1)),resolveObservedMs,castPerf,resolvePerf,phaseSnapshots,phasePerfMs,phaseSamples,phaseSampleClockNote:"Performance API timestamps are action telemetry and are not guaranteed to align with the Chromium screen-recording timeline.",frameTimeBefore:beforeFrameStats,frameTimeDuringAndAfter:duringFrameStats,castOpening:opening,resolvedState,finalState,errors};
  fs.writeFileSync(path.join(out,"result.json"),JSON.stringify(result,null,2)); console.log(JSON.stringify(result,null,2));
}
if(gameplayStatus!=="PASS"||captureStatus!=="PASS"||actualHitStatus!=="PASS"||errors.length)process.exitCode=1;
function clampf(x,a,b){return Math.max(a,Math.min(b,x));}
