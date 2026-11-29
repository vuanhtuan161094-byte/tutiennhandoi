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
writeFileSync(new URL('../../godot/native_parity_fixture.json',import.meta.url),JSON.stringify({schema:1,cases},null,2));
console.log('Generated '+cases.length+' legacy oracle cases');
