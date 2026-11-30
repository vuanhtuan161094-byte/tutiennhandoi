import { writeFileSync } from 'node:fs';
import { buildRegistry } from '../../dist/content/registry.js';
import { CombatEngine } from '../../dist/core/combat.js';
const registry=buildRegistry();
const skill=registry.skill('skill.basic_strike');
if(skill.effects[0].coefficient!==1.05 || skill.castTime!==.38 || skill.cooldown!==1.35) throw Error('Basic skill authority changed');
const hero={attack:95,defense:45,maxHp:900,mobility:50,accuracy:55,critChancePct:10,critPowerPerLayer:.5,heartChancePct:0};
const foe={attack:40,defense:32,maxHp:230,mobility:35,accuracy:35,critChancePct:3,critPowerPerLayer:.5,heartChancePct:0};
function entity(id,stats){return {id,name:id,tags:[],combatModel:'locked-v1',stats:{maxSpirit:100,actionSpeed:1,controlPower:0,resolve:0,...stats},skillIds:[skill.id],aiProfile:{name:id,rules:[]}};}
const cases=[];
for(const seed of [1,2,100,1293001,4294967295]){
 const engine=new CombatEngine(registry,seed,[entity('a',hero),entity('b',foe)]);
 const a=engine.entities.get('a'),b=engine.entities.get('b');
 const outcomes=[];
 for(let i=0;i<3&&b.hp>0;i++){
  const ctx=engine.damageContextFromEffect(a,skill.effects[0],'BasicHit',skill,skill.id,0);
  const hit=engine.applyDamage(a,b,ctx,1+i*2);
  outcomes.push({hit:hit.hit,damage:hit.hpDamage,hp:b.hp,pressure:b.dodgePressure});
 }
 cases.push({seed,outcomes});
}
writeFileSync(new URL('../../godot/native_basic_hit_fixture.json',import.meta.url),JSON.stringify({schema:1,cases},null,2));
console.log('Generated '+cases.length+' actual legacy engine basic-hit cases; not full Dao parity');
