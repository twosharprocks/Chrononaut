import fs from 'node:fs/promises';
import {norm,sub,propagate,state} from '../dist/math.js';
const target=process.argv[2]||'Saturn';
const ephem=JSON.parse(await fs.readFile(new URL('../dist/data/ephemerides.json',import.meta.url),'utf8')).planets;
globalThis.self={};
globalThis.fetch=async path=>({json:async()=>JSON.parse(await fs.readFile(new URL('../dist/'+path.replace('./',''),import.meta.url),'utf8'))});
globalThis.postMessage=result=>{if(result.type==='result'){
 console.log(JSON.stringify({target,found:result.found,routes:result.routes.map(({legs,...r})=>r)},null,2));
 if(!result.routes.length)throw Error('No routes found');
 if(!['Mars','Jupiter'].includes(target)&&!result.routes.some(r=>r.encounter))throw Error('No unpowered assist found');
 for(const route of result.routes){
  if(route.c3>180.000001)throw Error('Launch budget exceeded');
  if(route.encounter&&Math.abs(route.incomingSpeed-route.outgoingSpeed)>1e-5)throw Error('Unpowered flyby does not conserve excess speed');
  for(const [i,leg] of route.legs.entries()){
   const end=propagate(leg.r,leg.v,leg.days),body=route.encounter&&i===0?'Jupiter':target;
   if(!end.every(Number.isFinite)||norm(sub(end,state(ephem[body],leg.start+leg.days).r))>1e-6)throw Error('Trajectory misses encounter');
  }
 }
}else if(result.type==='error')throw Error(result.message);};
await import('../dist/search-worker.js');
await self.onmessage({data:{target,start:'2026-10-19',years:3,c3:180,maxYears:target==='Mars'?1.1:target==='Saturn'?12:20,burn:0,objective:'efficient'}});
