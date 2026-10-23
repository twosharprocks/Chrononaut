import {toJD,transfer,assisted} from './math.js';
let ephem;
const tick=()=>new Promise(r=>setTimeout(r,0));
const score=(r,objective)=>objective==='fastest'?r.duration:r.c3;
self.onmessage=async({data:o})=>{
 try{
  ephem??=(await(await fetch('./data/ephemerides.json')).json()).planets;
  const start=toJD(o.start),stop=start+365.25*o.years,all=[],heat=[];
  const maxC3=Number(o.c3),maxBurn=Number(o.burn),objective=o.objective;
  const accept=r=>{if(r&&r.c3<=maxC3+1e-7&&r.flybyBurn<=maxBurn+1e-4&&r.duration<=o.maxYears*365.25)all.push(r);};
  const step=o.target==='Mars'?7:30;
  const durations=o.target==='Mars'?[120,400,7]:o.target==='Jupiter'?[400,2300,50]:o.target==='Saturn'?[700,5000,100]:[1100,7300,150];
  for(let dep=start;dep<=stop;dep+=step){
   for(let d=durations[0];d<=Math.min(durations[1],o.maxYears*365.25);d+=durations[2]){
    if(dep+d>ephem[o.target].rows.at(-1)[0])continue;
    const r=transfer(ephem,o.target,dep,d);if(r){accept(r);if(o.target==='Mars')heat.push([dep,d,r.c3]);}
   }
   if(!['Mars','Jupiter'].includes(o.target)){
    for(let t1=400;t1<=1600;t1+=75){
     let previous=null;
     for(let t2=250;t2<=Math.min(6500,o.maxYears*365.25-t1);t2+=125){
      if(dep+t1+t2>ephem[o.target].rows.at(-1)[0])break;
      const r=assisted(ephem,o.target,dep,t1,t2);
      if(r){
       if(maxBurn>0)accept(r);
       const residual=r.outgoingSpeed-r.incomingSpeed;
       if(previous&&residual*previous.residual<0){
        let lo=previous.t,hi=t2,left=previous.residual,root;
        for(let n=0;n<32;n++){
         let mid=(lo+hi)/2;root=assisted(ephem,o.target,dep,t1,mid);if(!root)break;
         const f=root.outgoingSpeed-root.incomingSpeed;
         if(f*left>0){lo=mid;left=f;}else hi=mid;
        }
        if(root&&root.flybyBurn<1e-4){root.kind='Jupiter gravity assist';root.flybyBurn=0;accept(root);}
       }
       previous={t:t2,residual};
      }else previous=null;
     }
    }
   }
   if(Math.round((dep-start)/step)%5===0){postMessage({type:'progress',value:(dep-start)/(stop-start)});await tick();}
  }
  // Refine direct-route minima locally so reported dates are not just coarse grid nodes.
  const direct=all.filter(x=>x.kind==='Direct').sort((a,b)=>score(a,objective)-score(b,objective));
  for(const seed of direct.slice(0,5)){
   for(let off=-step;off<=step;off+=1){
    const dep=seed.departure+off;if(dep<start||dep>stop)continue;
    for(let dd=-durations[2];dd<=durations[2];dd+=2){
     const days=seed.duration+dd;
     if(days<durations[0]||days>durations[1]||dep+days>ephem[o.target].rows.at(-1)[0])continue;
     accept(transfer(ephem,o.target,dep,days));
    }
   }
  }
  all.sort((a,b)=>score(a,objective)-score(b,objective));
  const selected=[],buckets={};
  for(const r of all){
   const k=r.kind==='Direct'?'direct':'assist';buckets[k]??=[];
   if(buckets[k].length>=8||buckets[k].some(x=>Math.abs(x.departure-r.departure)<20&&Math.abs(x.duration-r.duration)<50))continue;
   buckets[k].push(r);selected.push(r);
  }
  postMessage({type:'result',routes:selected,heat,found:all.length,options:o});
 }catch(e){postMessage({type:'error',message:e.message});}
};
