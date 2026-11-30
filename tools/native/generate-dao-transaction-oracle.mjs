import {writeFileSync} from 'node:fs';
import {buildRegistry} from '../../dist/content/registry.js';
import {prepareFormation,commitFormation,prepareArtifact,commitArtifact} from '../../dist/core/battle-dao-v2-contract.js';
const registry=buildRegistry(), cases=[];
for(const dao of ['formation','artifact']){
 const core=dao==='formation'?{deployed:false,nurture:0,integrity:0}:{artifactSources:1,artifactSourceCap:3,mergedFrom:0,mergeUntil:0,mergeQuality:0};
 const e={alive:true,spirit:50,baseStats:{maxSpirit:100,spiritStandard:100},combatBuildV117:{battleDaoV2Enabled:true,mainDaoId:dao},battleDaoStateV2:{[dao]:{core}}};
 const target={id:'target',alive:true};
 const sequence=dao==='formation'?['deploy','basic','basic','basic','basic','small_activate','convert','basic','break']:['deploy','split','recall','deploy','merge','basic','deploy','basic'];
 let root=0;
 const rows=[];
 for(const suffix of sequence){
  const skill=registry.skill('skill.dao.'+dao+'.'+suffix);
  if(!skill)throw Error('Missing '+dao+'.'+suffix);
  const now=root*.25;
  const action={effectBonusPct:0,battleDaoV2:{rootActionId:++root,daoData:{},directDamagingHitCount:1}};
  const prepare=dao==='formation'?prepareFormation:prepareArtifact, commit=dao==='formation'?commitFormation:commitArtifact;
  prepare(e,target,skill,action,now);
  const tx=action.battleDaoV2.daoData[dao+'Transaction'];
  const before=e.spirit;
  if(tx.valid&&!skill.channel)commit(e,target,skill,action,now);
  const state=dao==='formation'?{deployed:core.deployed,nurture:core.nurture,integrity:core.integrity}:{sources:core.artifactSources,mergedFrom:core.mergedFrom,mergeUntil:core.mergeUntil};
  rows.push({id:skill.id,tick:Math.round(now*20),valid:tx.valid,bonus:action.effectBonusPct,refund:e.spirit-before,state,channel:!!skill.channel});
 }
 cases.push({dao,rows});
}
writeFileSync(new URL('../../godot/native_dao_transaction_fixture.json',import.meta.url),JSON.stringify({cases},null,2));
