import { chromium } from "playwright";
import fs from "node:fs";
import path from "node:path";
import { spawnSync } from "node:child_process";

const out=path.resolve(process.argv[2]??"artifacts/ultimate-vfx-lab");
const raw=path.join(out,"raw-video"); fs.mkdirSync(raw,{recursive:true});
const errors=[];
const browser=await chromium.launch({headless:true,executablePath:process.env.PLAYWRIGHT_CHROMIUM_EXECUTABLE_PATH||undefined,args:["--use-gl=angle","--use-angle=swiftshader","--enable-unsafe-swiftshader","--disable-dev-shm-usage"]});
const context=await browser.newContext({viewport:{width:1280,height:720},deviceScaleFactor:1,recordVideo:{dir:raw,size:{width:1280,height:720}}});
const page=await context.newPage();
let videoPage=page;
let playbackOffset=0;
page.on("pageerror",e=>errors.push(String(e)));
page.on("console",m=>{if(m.type()==="error")errors.push(m.text());});
try {
  await page.goto("http://127.0.0.1:8766/index.html",{waitUntil:"domcontentloaded",timeout:90000});
  await page.waitForTimeout(700);
  await page.screenshot({path:path.join(out,"00-lab-in-game-background.png")});
  const backgroundAt=async(optionY)=>{
    await page.mouse.click(635,569);
    await page.waitForTimeout(80);
    await page.mouse.click(640,optionY);
    await page.waitForTimeout(100);
  };
  const setTimelineTime=async(seconds)=>{
    const x=Math.round(14+Math.min(1,Math.max(0,(seconds+0.04)/1.90))*680);
    await page.mouse.click(x,601);
    await page.waitForTimeout(80);
  };
  await backgroundAt(597);
  await setTimelineTime(0.72);
  await page.screenshot({path:path.join(out,"01-lab-bright-background.png")});
  await backgroundAt(622);
  await setTimelineTime(0.90);
  await page.screenshot({path:path.join(out,"02-lab-dark-background.png")});
  await backgroundAt(649);
  const seek=async(seconds,name)=>{
    await setTimelineTime(seconds);
    await page.screenshot({path:path.join(out,name+".png")});
  };
  await seek(0.08,"03-khoi-y");
  await seek(0.27,"04-ngu-kiem");
  await seek(0.43,"05-quy-nhat");
  await seek(0.59,"06-thien-kiem-giang");
  await seek(0.69,"07-pre-resolve");
  await seek(0.72,"08-resolve");
  await seek(0.90,"09-aftershock");
  await seek(1.50,"10-dissipation");
  await page.close();
  videoPage=await context.newPage();
  videoPage.on("pageerror",e=>errors.push(String(e)));
  videoPage.on("console",m=>{if(m.type()==="error")errors.push(m.text());});
  const videoStart=Date.now();
  await videoPage.goto("http://127.0.0.1:8766/index.html",{waitUntil:"domcontentloaded",timeout:90000});
  await videoPage.waitForTimeout(700);
  await videoPage.keyboard.press("h");
  await videoPage.keyboard.press("r");
  await videoPage.keyboard.press("3");
  playbackOffset=(Date.now()-videoStart)/1000;
  await videoPage.keyboard.press("Space");
  await videoPage.waitForTimeout(2500);
  await videoPage.screenshot({path:path.join(out,"11-lab-playback-complete.png")});
} catch(e) { errors.push(String(e)); await page.screenshot({path:path.join(out,"failure.png")}).catch(()=>{}); }
finally {
  const video=videoPage.video(); await context.close(); await browser.close();
  const source=video?await video.path().catch(()=>null):null;
  if(source&&fs.existsSync(source)){
    const full=path.join(out,"ultimate-vfx-lab-full.webm"); fs.copyFileSync(source,full);
    spawnSync("ffmpeg",["-y","-ss",String(playbackOffset),"-i",full,"-t","2.25","-an","-c:v","libvpx-vp9","-deadline","good","-cpu-used","4","-crf","32","-b:v","0",path.join(out,"ultimate-vfx-lab-normal.webm")],{stdio:"ignore"});
    spawnSync("ffmpeg",["-y","-i",path.join(out,"ultimate-vfx-lab-normal.webm"),"-an","-vf","setpts=2.5*PTS","-c:v","libvpx-vp9","-deadline","good","-cpu-used","4","-crf","32","-b:v","0",path.join(out,"ultimate-vfx-lab-slow-motion.webm")],{stdio:"ignore"});
  }
  fs.writeFileSync(path.join(out,"result.json"),JSON.stringify({status:errors.length?"FAIL":"CAPTURED",mode:"isolated; no combat simulation, rewards or save path",controls:["space play/pause","r restart","1 0.25x","2 0.5x","3 1x","left/right frame-step"],errors},null,2));
  console.log(JSON.stringify({status:errors.length?"FAIL":"CAPTURED",errors}));
}
if(errors.length)process.exitCode=1;
