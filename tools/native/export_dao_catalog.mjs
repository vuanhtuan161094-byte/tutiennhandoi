import { writeFileSync } from 'node:fs';
import { buildRegistry } from '../../dist/content/registry.js';
import { battleDaoV2Catalog, BATTLE_DAO_V2_REALM_ORDER } from '../../dist/content/battle-dao-v2-catalog.js';
const registry=buildRegistry();
const daos=['sword','fist','body','spell','poison','formation','artifact','mind'];
const rows={}; const skills={}; const effectTypes={};
for(const dao of daos){
 const c=battleDaoV2Catalog(dao);
 const ids=[c.basicSkillId,...c.tree.map(x=>x.activeSkillId),c.ultimateSkillId];
 rows[dao]={...c,skillIds:ids};
 for(const id of ids){
   const s=registry.skill(id); if(!s) throw Error('Missing '+id);
   skills[id]=structuredClone(s);
   for(const e of [...(s.effects??[]),...(s.channel?.effects??[])]) effectTypes[e.type]=(effectTypes[e.type]??0)+1;
 }
}
if(Object.keys(skills).length!==80)throw Error('Expected 80 canonical skills');
writeFileSync(new URL('../../godot/data/native_dao_catalog.json',import.meta.url),JSON.stringify({schema:1,realmOrder:BATTLE_DAO_V2_REALM_ORDER,daos:rows,skills,effectTypes},null,2));
console.log('Native catalog:',Object.keys(rows).length,'Dao;',Object.keys(skills).length,'skills; effect inventory',effectTypes);
