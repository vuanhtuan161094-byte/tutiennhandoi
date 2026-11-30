import { chromium } from "playwright";
import fs from "node:fs";
const dir="artifacts/web-evidence";
fs.mkdirSync(dir,{recursive:true});
const browser=await chromium.launch({headless:true,args:["--use-gl=angle","--use-angle=swiftshader","--enable-unsafe-swiftshader","--disable-dev-shm-usage"]});
const context=await browser.newContext({viewport:{width:1280,height:720},deviceScaleFactor:1,recordVideo:{dir,size:{width:1280,height:720}}});
const page=await context.newPage();
const errors=[];
page.on("pageerror",e=>errors.push(String(e)));
page.on("console",m=>{if(m.type()==="error"||m.type()==="warning")console.log(m.type(),m.text());});
const state=()=>page.evaluate(()=>window.__tndM01);
const shot=async(name)=>{await page.screenshot({path:dir+"/"+name+".png"});console.log(name,await state());};
try {
  await page.goto("http://127.0.0.1:8765/index.html",{waitUntil:"domcontentloaded",timeout:90000});
  await page.waitForFunction(()=>window.__tndM01?.tick>5,{},{timeout:120000});
  await shot("01-village");
  // Exact current HUD button position. Real mouse input, not a debug game action.
  await page.mouse.click(1080,240);
  await page.waitForFunction(()=>window.__tndM01?.auto===true,{},{timeout:15000});
  await page.waitForFunction(()=>window.__tndM01?.safe===false,{},{timeout:90000});
  await shot("02-hunt");
  await page.waitForFunction(()=>window.__tndM01?.impacts>0,{},{timeout:90000});
  await shot("03-impact");
  await page.waitForFunction(()=>window.__tndM01?.kills>0,{},{timeout:120000});
  await shot("04-kill");
  await page.waitForFunction(()=>window.__tndM01?.receipts>0,{},{timeout:90000});
  await shot("05-pickup");
  // Capture a naturally earned ultimate, not injected gauge or fake combat.
  let ultimateCaptured=false;
  try {
    await page.waitForFunction(()=>window.__tndM01?.castingUltimate===true,{},{timeout:60000});
    await shot("06-ultimate-windup");
    await page.waitForFunction(()=>window.__tndM01?.ultimate>0,{},{timeout:12000});
    await shot("07-ultimate-impact");
    ultimateCaptured=true;
    await page.waitForTimeout(300);
    await shot("08-ultimate-residue");
  } catch(e) {
    console.log("Ultimate evidence not reached during natural hunt:",String(e));
    throw e;
  }
  fs.writeFileSync(dir+"/result.json",JSON.stringify({status:"PASS",ultimateCaptured,state:await state(),errors},null,2));
  if(errors.length)throw Error(errors.join("\n"));
} catch(e) {
  fs.writeFileSync(dir+"/result.json",JSON.stringify({status:"FAIL",error:String(e),state:await state().catch(()=>null),errors},null,2));
  await page.screenshot({path:dir+"/failure.png"}).catch(()=>{});
  throw e;
} finally {
  await context.close();
  await browser.close();
}
