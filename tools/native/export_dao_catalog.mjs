import { writeFileSync } from 'node:fs';
import { buildRegistry } from '../../dist/content/registry.js';
import { battleDaoV2Catalog, BATTLE_DAO_V2_REALM_ORDER } from '../../dist/content/battle-dao-v2-catalog.js';
import { CULTIVATION_REALMS_V140 } from '../../dist/core/cultivation-v140.js';
import { realmMapDefinitionForFloor } from '../../dist/content/realm-maps.js';
import { economyBandScale, economyMaterialResourceId } from '../../dist/core/economy-v111.js';
import { skillTrueEssenceCost } from '../../dist/core/combat-rules.js';
import { skillUltimateGaugeCostV117, skillUltimateGaugeGenerateV117 } from '../../dist/core/skill-runtime-v117.js';
import { SPIRIT_BEAST_SPECIES_V147 } from '../../dist/core/spirit-beast-v147.js';
import {skillPracticeProfileFromTierV125} from '../../dist/core/specialization-skill-progression-v125.js';
import {battleDaoSkillGrowthProfileV126} from '../../dist/core/battle-dao-skill-growth-v126.js';
const registry=buildRegistry();
const map=realmMapDefinitionForFloor(1);
const baseline={floor:1,stones:Math.max(1,Math.round((1.8+Math.pow(Math.max(1,map.localFloor),.56)*.42)*map.rewardDepthMultiplier*economyBandScale(map.majorRealmIndex))),coreChance:Math.min(36,9+map.zone*1.35+Math.log10(1+map.localFloor)*1.2),coreId:economyMaterialResourceId('beastCore',map.zone,'beast'),cultivation:CULTIVATION_REALMS_V140.slice(0,10)};

const daos=['sword','fist','body','spell','poison','formation','artifact','mind'];
const rows={}; const skills={}; const effectTypes={};
for(const dao of daos){
 const c=battleDaoV2Catalog(dao);
 const ids=[c.basicSkillId,...c.tree.map(x=>x.activeSkillId),c.ultimateSkillId];
 rows[dao]={...c,skillIds:ids};
 for(const id of ids){
   const s=registry.skill(id); if(!s) throw Error('Missing '+id);
   const nativeMastery={}; for(const tier of [0,100,250,500,750,1000]){const p=skillPracticeProfileFromTierV125(tier),g=battleDaoSkillGrowthProfileV126(s,tier)??{}; nativeMastery[tier]={effect:p.effectBonusPct+(g.effectBonusPct??0),practiceCost:p.spiritCostReductionPct,growthCost:g.spiritCostReductionPct??0,practiceCooldown:p.cooldownReductionPct,growthCooldown:g.cooldownReductionPct??0,castReduction:g.castTimeReductionPct??0,recoveryReduction:g.recoveryReductionPct??0,breakBonus:g.breakBonusPct??0};} skills[id]={...structuredClone(s),nativeMastery,nativeFixtureCost:skillTrueEssenceCost(s,{maxSpirit:100,spiritStandard:100}),nativeGaugeCost:skillUltimateGaugeCostV117(s),nativeGaugeGain:skillUltimateGaugeGenerateV117(s)};
   for(const e of [...(s.effects??[]),...(s.channel?.effects??[])]) effectTypes[e.type]=(effectTypes[e.type]??0)+1;
 }
}
if(Object.keys(skills).length!==80)throw Error('Expected 80 canonical skills');
writeFileSync(new URL('../../godot/data/native_dao_catalog.json',import.meta.url),JSON.stringify({schema:1,realmOrder:BATTLE_DAO_V2_REALM_ORDER,daos:rows,skills,effectTypes,baseline,companionSource:{spiritBeasts:SPIRIT_BEAST_SPECIES_V147,mode:'data-only; no active companion runtime'}},null,2));
console.log('Native catalog:',Object.keys(rows).length,'Dao;',Object.keys(skills).length,'skills; effect inventory',effectTypes);
