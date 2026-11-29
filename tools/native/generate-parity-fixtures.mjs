// Generate expected outputs from actual legacy JS, not hand-authored estimates.
import { writeFileSync } from 'node:fs';
import { SeededRng } from '../../dist/core/rng.js';
import * as r from '../../dist/core/combat-rules.js';
const cases=[];
function add(rule,args,expected){cases.push({rule,args,expected});}
for(const seed of [0,1,-1,123456789,4294967295]){
 const rng=new SeededRng(seed); add('rng',[seed],Array.from({length:64},()=>rng.nextUint32()));
}
for(const a of [[0,0,100],[40,30,80],[70,-15,80],[0,100,0],[12,95,50]]) add('combine',a,r.combineBoundedPct(...a));
for(const a of [[100,60,0],[100,60,50],[0,0,0],[1,999,100]]) add('defense',a,r.defenseFactor(...a));
for(const a of [[3,.1],[3,1],[3,5],[-1,1]]) add('time',a,r.adjustedActionTime(...a));
for(const a of [-100,-50,-12,0,30,75,150]) add('resistance',[a],r.elementResistanceMultiplier(a));
for(const a of [[true,2,125,150],[false,0,125,150],[true,3,80,200]]) add('heartcrit',a,r.combinedHeartCritMultiplier(...a));
for(const a of [{physique:10,maxHp:900},{physique:10,maxHp:900,maxHpAuthorityV168:'materialized'},{maxHp:100,combatHpMultiplierV124:1.5},{maxHp:0}]) add('hp',[a],r.combatMaxHp(a));
for(const a of [[{attack:120},null,1],[{attack:80,primaryStatsV5:{power:40,body:20}},{power:1,body:2},2],[{attack:50,physique:20},{power:.5,body:2},1]]) add('fiveStat',a,r.fiveStatSkillPowerV5(...a));
for(const a of [[{cooldown:10},20,0,false],[{cooldown:10,cooldownReductionPct:30,minimumCooldown:2},80,-20,false],[{cooldown:10},100,0,true]]) add('cooldown',a,r.cooldownProfile(...a));
for(const a of [[10,20,0],[0,0,2],[100,10,3]]) add('control',a,r.controlContestDurationMultiplierV5(...a));
for(const a of [[10,90],[4,20],[0,0]]) add('duration',a,r.effectiveControlDuration(...a));
for(const a of [[{critChancePct:250,critPowerPerLayer:.5},0],[{critChancePct:5,critDamagePct:175},10]]) add('crit',a,r.critProfile(...a));
for(const a of [[100,2,{pct:80,evolutionMultiplier:1.5}],[100,1,{pct:0,evolutionMultiplier:1}]]) add('element',a,r.rawElementalDamage(...a));
for(const a of [['Metal','Wood'],['Wood','Metal'],['Water','Fire'],['','']]) add('counter',a,r.fiveElementCounter(...a));
writeFileSync(new URL('../../godot/native_parity_fixture.json',import.meta.url),JSON.stringify({schema:1,cases},null,2));
console.log('Generated '+cases.length+' legacy oracle cases');
