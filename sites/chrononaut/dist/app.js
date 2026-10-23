import {AU,DAY,MU,state,toJD,dateJD,transfer,propagate,norm,galactic,journey,journeyAt,lastSeen,clamp} from './math.js';
import {distanceCorrections} from './catalogue-corrections.js';
const $=id=>document.getElementById(id), fmt=(x,n=2)=>Number(x).toLocaleString('en',{maximumFractionDigits:n,minimumFractionDigits:n});
const safe=s=>String(s).replace(/[&<>"']/g,c=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]));
let ephem,archive,systems=[],selectedSystem,selectedRoute,routes=[],heat=[],worker,currentOptions,flight,flightTime=0,playing=false,lastFrame=0,frameRequest=0;
let mapMode='local',yaw=.4,pitch=.55,radius=60,hitStars=[],drag=null;
const palette={ink:'#dbe6f5',muted:'#839ab6',line:'#293b53',cyan:'#78e5db',orange:'#f4b885',purple:'#b4a2f8'};

document.querySelectorAll('[data-tab]').forEach(b=>b.addEventListener('click',()=>{
 document.querySelectorAll('.workspace').forEach(s=>s.hidden=s.id!==b.dataset.tab);
 document.querySelectorAll('[data-tab]').forEach(x=>x.classList.toggle('active',x===b));
 requestAnimationFrame(()=>{drawOrbit();drawHeat();drawStars();});
}));
function canvas(id){const c=$(id),r=c.getBoundingClientRect(),dpr=Math.min(devicePixelRatio||1,2);if(r.width<1)return null;if(c.width!==Math.round(r.width*dpr)||c.height!==Math.round(r.height*dpr)){c.width=Math.round(r.width*dpr);c.height=Math.round(r.height*dpr);}const ctx=c.getContext('2d');ctx.setTransform(dpr,0,0,dpr,0,0);ctx.clearRect(0,0,r.width,r.height);return {c,ctx,w:r.width,h:r.height};}
function line(ctx,points,colour,width=1,dash=[]){if(!points.length)return;ctx.beginPath();points.forEach((p,i)=>i?ctx.lineTo(...p):ctx.moveTo(...p));ctx.strokeStyle=colour;ctx.lineWidth=width;ctx.setLineDash(dash);ctx.stroke();ctx.setLineDash([]);}
function dot(ctx,x,y,r,colour,label){ctx.fillStyle=colour;ctx.beginPath();ctx.arc(x,y,r,0,Math.PI*2);ctx.fill();if(label){ctx.font='11px system-ui';ctx.fillStyle=palette.ink;ctx.fillText(label,x+9,y-8);}}

function drawOrbit(){
 const view=canvas('orbit');if(!view||!ephem)return;
 const {ctx,w,h}=view,r=selectedRoute,dep=r?.departure??toJD('2026-11-01'),target=r?.target??$('target').value;
 const paths=r?r.legs.map(l=>Array.from({length:121},(_,i)=>propagate(l.r,l.v,l.days*i/120))):[];
 const names=['Earth',...(target==='Mars'?['Mars']:['Jupiter',...(target==='Jupiter'?[]:[target])])];
 let extent=Math.max(2,...names.map(n=>norm(state(ephem[n],dep).r)),...paths.flat().map(norm))*1.18;
 const scale=Math.min(w,h)/(2*extent),project=p=>[w/2+p[0]*scale,h/2-p[1]*scale];
 for(let i=1;i<5;i++){ctx.strokeStyle='#1b2b40';ctx.lineWidth=1;ctx.beginPath();ctx.arc(w/2,h/2,i*Math.min(w,h)/10,0,Math.PI*2);ctx.stroke();}
 line(ctx,[[0,h/2],[w,h/2]],'#19273a');line(ctx,[[w/2,0],[w/2,h]],'#19273a');
 names.forEach(n=>{const pts=[];for(let t=Math.max(ephem[n].rows[0][0],dep-365);t<=Math.min(ephem[n].rows.at(-1)[0],dep+Math.max(730,r?.duration??0));t+=7)pts.push(project(state(ephem[n],t).r));line(ctx,pts,palette.line);const p=project(state(ephem[n],dep).r);dot(ctx,...p,3.5,palette.muted,r&&n==='Earth'?null:n+' at launch');});
 dot(ctx,w/2,h/2,6,palette.orange,'Sun');
 paths.forEach((path,i)=>line(ctx,path.map(project),i?palette.orange:palette.cyan,2));
 if(r){dot(ctx,...project(state(ephem.Earth,r.departure).r),5,palette.cyan,'Departure');dot(ctx,...project(state(ephem[r.target],r.arrival).r),5,palette.orange,'Arrival');if(r.encounter)dot(ctx,...project(state(ephem.Jupiter,r.encounter).r),5,palette.purple,'Jupiter encounter');}
 $('orbit-scale').textContent=`View spans ${fmt(extent*2,1)} AU`;
}
function chooseRoute(r,index=-1){
 selectedRoute=r;$('orbit-title').textContent=`Earth ${r.encounter?'→ Jupiter ':''}→ ${r.target}`;
 const metrics=[['DEPARTURE',dateJD(r.departure),'calendar date'],['FLIGHT TIME',fmt(r.duration,0),'days'],['LAUNCH C3',fmt(r.c3,1),'km²/s²'],['ARRIVAL SPEED',fmt(r.arrivalSpeed,2),'km/s relative to target']];
 $('route-metrics').innerHTML=metrics.map(([a,b,c])=>`<div class="metric"><span>${a}</span><b>${b}</b><small>${c}</small></div>`).join('');
 document.querySelectorAll('#routes tr').forEach((x,i)=>x.classList.toggle('selected',i===index));
 if(r.encounter)$('route-summary').textContent=`Jupiter encounter ${dateJD(r.encounter)} · periapsis ${fmt(r.periapsisKm/71492,2)} Jupiter radii · required turn ${fmt(r.turnDegrees,1)}° · ${r.flybyBurn<1e-4?'unpowered excess-speed match':'powered periapsis manoeuvre: '+fmt(r.flybyBurn,3)+' km/s'}. Destination arrival is a flyby.`;
 else $('route-summary').textContent=`Direct transfer, ${dateJD(r.departure)} → ${dateJD(r.arrival)}. Arrival speed excludes any braking needed for orbit or landing.`;
 drawOrbit();
}
function renderRoutes(result){
 routes=result.routes;heat=result.heat;currentOptions=result.options;
 $('result-count').textContent=`${result.found.toLocaleString()} candidates within limits`;
 $('results-title').textContent=result.options.target==='Mars'?'Earth–Mars launch dates':'Direct versus Jupiter assist';
 $('routes').innerHTML=routes.map((r,i)=>`<tr><td>${safe(r.kind)}${r.encounter?'<small>'+ (r.flybyBurn<1e-4?'Unpowered':'Powered flyby')+'</small>':''}</td><td>${dateJD(r.departure)}</td><td>${dateJD(r.arrival)}</td><td>${fmt(r.duration/365.25,2)} yr</td><td>${fmt(r.c3,1)} km²/s²</td><td>${fmt(r.arrivalSpeed,2)} km/s</td><td>${fmt(r.flybyBurn,3)} km/s</td><td><button data-route="${i}" aria-label="Inspect route departing ${dateJD(r.departure)}">Inspect ↗</button></td></tr>`).join('');
 $('routes').querySelectorAll('button').forEach(b=>b.onclick=()=>chooseRoute(routes[+b.dataset.route],+b.dataset.route));
 if(routes.length)chooseRoute(routes[0],0);
 else{$('route-summary').textContent='No candidates met these limits in the sampled search. Increase the C3 ceiling or flight limit, or choose a wider departure interval.';$('route-metrics').innerHTML='';selectedRoute=null;drawOrbit();}
 const hasAssist=routes.some(r=>r.encounter);
 $('search-status').textContent=routes.length?`Search complete. ${!['Mars','Jupiter'].includes(result.options.target)&&!hasAssist?'No Jupiter assist matched the selected limits. ':''}Inspect a row to compare geometry.`:'No route found within the selected limits.';
 $('heat-panel').hidden=result.options.target!=='Mars';drawHeat();
}
function runSearch(){
 if(!ephem)return;
 const o={target:$('target').value,start:$('start').value,years:+$('years').value,c3:+$('c3').value,maxYears:+$('max-years').value,burn:+$('burn').value,objective:$('objective').value};
 if(!o.start||o.start<'2026-01-01'||o.start>'2035-12-31'||!(o.c3>0&&o.c3<=1000&&o.maxYears>=.4&&o.maxYears<=20)){$('search-status').textContent='Use a departure date in 2026–2035, positive C3 up to 1000, and a flight limit of 0.4–20 years.';return;}
 worker?.terminate();worker=new Worker('./search-worker.js',{type:'module'});
 $('search').disabled=true;$('search-progress').hidden=false;$('search-progress').value=0;$('search-status').textContent='Searching dated trajectories…';$('search-status').classList.remove('error');
 worker.onmessage=({data})=>{if(data.type==='progress'){$('search-progress').value=data.value;return;}$('search').disabled=false;$('search-progress').hidden=true;if(data.type==='error'){$('search-status').textContent=data.message;$('search-status').classList.add('error');}else renderRoutes(data);};
 worker.onerror=e=>{$('search').disabled=false;$('search-progress').hidden=true;$('search-status').textContent='Search could not finish: '+e.message;};worker.postMessage(o);
}
$('search').onclick=runSearch;
$('target').onchange=()=>{const t=$('target').value;$('burn-field').hidden=['Mars','Jupiter'].includes(t);$('max-years').value=({Mars:1.1,Jupiter:7,Saturn:12,Uranus:18,Neptune:20})[t];$('c3').value=t==='Mars'?120:180;$('assist-note').textContent=['Mars','Jupiter'].includes(t)?`Direct Earth → ${t} transfers. Search departure date and flight duration together.`:'Compare direct and Jupiter-assisted routes under the same limits. A zero allowance requires an unpowered flyby match.';};
let heatLayout;
function drawHeat(){
 const view=canvas('heat');if(!view||!heat.length)return;
 const {ctx,w,h}=view,left=65,right=25,top=18,bottom=48;
 const minX=Math.min(...heat.map(r=>r[0])),maxX=Math.max(...heat.map(r=>r[0])),minY=Math.min(...heat.map(r=>r[1])),maxY=Math.max(...heat.map(r=>r[1]));
 const x=t=>left+(t-minX)/(maxX-minX)*(w-left-right),y=t=>h-bottom-(t-minY)/(maxY-minY)*(h-top-bottom);
 heatLayout={x,y,minX,maxX,minY,maxY,left,right,top,bottom,w,h};
 const cellW=Math.max(1,7/(maxX-minX)*(w-left-right)),cellH=Math.max(1,7/(maxY-minY)*(h-top-bottom));
 heat.forEach(([a,b,c])=>{const s=clamp(Math.log10(Math.max(c,3)/3)/2.2,0,1);ctx.fillStyle=`rgb(${Math.round(91-70*s)},${Math.round(222-193*s)},${Math.round(205-153*s)})`;ctx.fillRect(x(a),y(b)-cellH,cellW+1,cellH+1);});
 ctx.fillStyle=palette.muted;ctx.font='11px system-ui';ctx.textAlign='center';
 for(let i=0;i<=4;i++){const t=minX+(maxX-minX)*i/4;ctx.fillText(dateJD(t),clamp(x(t),60,w-50),h-22);}
 ctx.textAlign='right';for(let i=0;i<=4;i++){const t=minY+(maxY-minY)*i/4;ctx.fillText(fmt(t,0)+' d',left-10,y(t));}
 ctx.textAlign='left';ctx.fillText('Flight duration',left,12);
}
$('heat').onclick=e=>{if(!heatLayout||!currentOptions)return;const r=$('heat').getBoundingClientRect(),p=heatLayout,x=e.clientX-r.left,y=e.clientY-r.top;if(x<p.left||x>p.w-p.right||y<p.top||y>p.h-p.bottom)return;const jd=p.minX+(x-p.left)/(p.w-p.left-p.right)*(p.maxX-p.minX),d=p.maxY-(y-p.top)/(p.h-p.top-p.bottom)*(p.maxY-p.minY);let best=heat.reduce((a,b)=>Math.abs(b[0]-jd)/7+Math.abs(b[1]-d)/7<Math.abs(a[0]-jd)/7+Math.abs(a[1]-d)/7?b:a);chooseRoute(transfer(ephem,'Mars',best[0],best[1]));};

function populateStars(){
 const q=$('star-search').value.toLowerCase();
 const filtered=systems.filter(s=>s.name.toLowerCase().includes(q)||s.planets.some(p=>p.pl_name.toLowerCase().includes(q)));
 $('star-select').innerHTML=filtered.map(s=>`<option value="${safe(s.name)}">${safe(s.name)} · ${fmt(s.distance,1)} ly</option>`).join('');
 if(selectedSystem&&filtered.includes(selectedSystem))$('star-select').value=selectedSystem.name;
}
$('star-search').oninput=populateStars;
$('star-select').onchange=()=>selectSystem(systems.find(x=>x.name===$('star-select').value));
function selectSystem(s){
 if(!s)return;selectedSystem=s;$('star-select').value=s.name;
 if(s.distance>radius){radius=Math.min(327,Math.ceil(s.distance*1.15));$('radius').value=radius;$('radius-value').textContent=radius+' ly';}
 $('star-detail').innerHTML=`<h3>${safe(s.name)}</h3><div class="star-stats"><span><b>${fmt(s.distance,2)}</b>light-years</span><span><b>${s.planets.length}</b>catalogued planets</span></div><p class="subtle">${s.correction?'Approximate literature distance':'Distance uncertainty '+(s.error?('about ±'+fmt(s.error,3)+' ly'):'not provided')} · ${s.temp?fmt(s.temp,0)+' K stellar temperature':'stellar temperature unknown'}</p>${s.correction?`<p class="subtle">${safe(s.correction.note)} <a href="${s.correction.url}" target="_blank" rel="noreferrer">Source ↗</a></p>`:''}`;
 $('planets').innerHTML=s.planets.map(p=>`<div class="planet"><strong>${safe(p.pl_name)}</strong><p>${p.pl_orbper?fmt(p.pl_orbper,2)+' day orbit':'Period unknown'} · ${p.pl_orbsmax?fmt(p.pl_orbsmax,3)+' AU':'Orbit size unknown'}</p><p>${safe(p.discoverymethod)} · ${p.disc_year??'unknown year'}</p><a target="_blank" rel="noreferrer" href="https://exoplanetarchive.ipac.caltech.edu/overview/${encodeURIComponent(p.pl_name)}">Archive record ↗</a></div>`).join('');
 $('flight-title').textContent='Earth → '+s.name;resetFlight();drawStars();
}
function resetFlight(){playing=false;cancelAnimationFrame(frameRequest);flightTime=0;$('pause-flight').disabled=true;$('pause-flight').textContent='Pause';$('flight-progress').value=0;if(!selectedSystem)return;flight=journey(selectedSystem.distance,+$('speed').value,$('flight-mode').value);renderClocks();drawStars();}
['speed','flight-mode'].forEach(id=>$(id).onchange=resetFlight);
$('launch').onclick=()=>{if(!flight||playing)return;cancelAnimationFrame(frameRequest);if(flightTime>=flight.earth)flightTime=0;playing=true;lastFrame=performance.now();$('pause-flight').disabled=false;$('pause-flight').textContent='Pause';frameRequest=requestAnimationFrame(animateFlight);};
$('pause-flight').onclick=()=>{playing=!playing;cancelAnimationFrame(frameRequest);$('pause-flight').textContent=playing?'Pause':'Resume';if(playing){lastFrame=performance.now();frameRequest=requestAnimationFrame(animateFlight);}};
$('reset-flight').onclick=resetFlight;
$('flight-progress').oninput=()=>{if(!flight)return;playing=false;cancelAnimationFrame(frameRequest);flightTime=+$('flight-progress').value/1000*flight.earth;$('pause-flight').textContent='Resume';$('pause-flight').disabled=false;renderClocks();drawStars();};
function animateFlight(now){if(!playing)return;flightTime=Math.min(flight.earth,flightTime+(now-lastFrame)/1000*flight.earth/25);lastFrame=now;$('flight-progress').value=1000*flightTime/flight.earth;renderClocks();drawStars();if(flightTime>=flight.earth){playing=false;$('pause-flight').disabled=true;}else frameRequest=requestAnimationFrame(animateFlight);}
function renderClocks(){
 if(!flight)return;const j=flight,p=journeyAt(j,flightTime),seen=lastSeen(j,flightTime),preview=flightTime===0;
 $('clocks').innerHTML=`<div class="clock"><span class="micro">EARTH-FRAME FLIGHT TIME</span><b>${fmt(preview?j.earth:flightTime,2)} <small>yr</small></b><p>${preview?'Predicted departure → arrival':'Elapsed now · total '+fmt(j.earth,2)+' years'}</p></div><div class="clock"><span class="micro">TRAVELLER'S PROPER TIME</span><b>${fmt(preview?j.ship:p.tau,2)} <small>yr</small></b><p>${preview?'Experienced aboard during the journey':'Elapsed aboard · total '+fmt(j.ship,2)+' years'}</p></div><div class="clock"><span class="micro">EARTH RECEIVES ARRIVAL NEWS</span><b>${fmt(j.signal,2)} <small>yr</small></b><p>After departure · light adds ${fmt(j.distance,2)} years</p></div>`;
 $('flight-status').textContent=preview?'Ready to depart · totals shown above':flightTime>=j.earth?`Arrived. Earth has only seen the ship reach ${fmt(seen.x,2)} ly so far.`:`${fmt(p.x,2)} / ${fmt(j.distance,2)} ly travelled · Earth has received ship updates only through ${fmt(seen.tau,2)} ship-years.`;
 $('flight-explanation').textContent=j.mode==='cruise'?`Ideal cruise at ${fmt(j.beta,4)} c. Instantaneous departure and braking are omitted. The ship experiences ${fmt(j.ship/j.earth*100,1)}% of the Earth-frame journey duration. Playback compresses the journey into 25 seconds.`:`Accelerate at 1 g, coast if needed, then brake at 1 g to arrive at rest. Peak speed: ${fmt(j.beta,4)} c ${j.beta<+$('speed').value-1e-6?'(destination reached before the speed cap)':''}. Total Earth-frame time includes both powered phases. Playback takes 25 seconds.`;
}

let galaxyPoints=[];
function makeGalaxy(){let seed=73;const rand=()=>{seed=(seed*1664525+1013904223)>>>0;return seed/4294967296;};for(let i=0;i<2800;i++){const r=1000+Math.sqrt(rand())*15000,arm=i%4,theta=arm*Math.PI/2+Math.log(r/1000)*1.8+(rand()-.5)*.5;galaxyPoints.push([r*Math.cos(theta),r*Math.sin(theta),(rand()-.5)*600]);}for(let i=0;i<600;i++){const r=rand()*2500,t=rand()*Math.PI*2;galaxyPoints.push([r*Math.cos(t),r*Math.sin(t),(rand()-.5)*1600]);}}
function drawStars(){
 const view=canvas('star-canvas');if(!view||!systems.length)return;const {ctx,w,h}=view;
 const extent=mapMode==='local'?radius:19000,scale=Math.min(w,h)/(extent*2.2),camera=extent*4;
 function project(p){const x=p[0]*Math.cos(yaw)-p[1]*Math.sin(yaw),y=p[0]*Math.sin(yaw)+p[1]*Math.cos(yaw),yy=y*Math.cos(pitch)-p[2]*Math.sin(pitch),z=y*Math.sin(pitch)+p[2]*Math.cos(pitch);const k=camera/(camera-z);return [w/2+x*scale*k,h/2-yy*scale*k,z,k];}
 hitStars=[];
 if(mapMode==='galaxy'){
  galaxyPoints.forEach(p=>{const [x,y,z,k]=project(p);ctx.fillStyle=`rgba(167,184,221,${.15+.35*k})`;ctx.fillRect(x,y,1.4*k,1.4*k);});
  const sun=project([8200,0,0]);dot(ctx,...sun.slice(0,2),5,palette.cyan,'Sun / nearby catalogue');hitStars.push({x:sun[0],y:sun[1],sun:true});dot(ctx,...project([0,0,0]).slice(0,2),4,palette.orange,'Galactic centre');
  ctx.fillStyle=palette.muted;ctx.font='11px system-ui';ctx.fillText('ILLUSTRATIVE GALAXY · BACKGROUND POINTS ARE SYNTHETIC',18,h-16);return;
 }
 for(const f of [.25,.5,.75,1]){const pts=Array.from({length:97},(_,i)=>project([Math.cos(i/96*2*Math.PI)*radius*f,Math.sin(i/96*2*Math.PI)*radius*f,0]).slice(0,2));line(ctx,pts,'#223147');}
 [[radius,0,0],[0,radius,0],[0,0,radius]].forEach((p,i)=>{const a=project([0,0,0]),b=project(p);line(ctx,[a.slice(0,2),b.slice(0,2)],'#263951',1,[3,5]);ctx.fillStyle=palette.muted;ctx.font='10px system-ui';ctx.fillText(['Galactic X','Galactic Y','Galactic Z'][i],b[0],b[1]);});
 const visible=systems.filter(s=>s.distance<=radius).map(s=>({s,p:project(s.xyz)})).sort((a,b)=>a.p[2]-b.p[2]);
 for(const {s,p} of visible){const selected=s===selectedSystem;dot(ctx,p[0],p[1],selected?5:Math.max(1.8,2.2*p[3]),selected?palette.cyan:'#849bb9',selected?s.name:null);hitStars.push({x:p[0],y:p[1],s});}
 const sun=project([0,0,0]);dot(ctx,sun[0],sun[1],5,palette.orange,'Sun');
 if(selectedSystem&&selectedSystem.distance<=radius){const target=project(selectedSystem.xyz);line(ctx,[sun.slice(0,2),target.slice(0,2)],'#477b82',1,[4,5]);if(flightTime>0){const f=journeyAt(flight,flightTime).x/flight.distance,p=project(selectedSystem.xyz.map(x=>x*f));dot(ctx,p[0],p[1],5,palette.cyan,'Ship');}}
 ctx.fillStyle=palette.muted;ctx.font='11px system-ui';ctx.fillText(`${visible.length} host systems within ${radius} ly`,18,h-16);
}
function setMap(mode){mapMode=mode;$('local-mode').classList.toggle('selected',mode==='local');$('galaxy-mode').classList.toggle('selected',mode==='galaxy');$('map-title').textContent=mode==='local'?'Destinations around the Sun':'Our place in the Milky Way';$('map-eyebrow').textContent=mode==='local'?'LOCAL NEIGHBOURHOOD':'SCHEMATIC GALACTIC CONTEXT';$('radius').disabled=mode==='galaxy';$('map-caption').textContent=mode==='local'?'Catalogue positions in Galactic coordinates. Markers enlarged; selected planet hosts, not a complete star census.':'Illustrative spiral structure and synthetic background stars. Sun at approximately 8.2 kpc. Select the Sun to return to real nearby destinations.';drawStars();}
$('local-mode').onclick=()=>setMap('local');$('galaxy-mode').onclick=()=>setMap('galaxy');
$('radius').oninput=()=>{radius=+$('radius').value;$('radius-value').textContent=radius+' ly';drawStars();};
$('rotate-left').onclick=()=>{yaw-=.2;drawStars();};$('rotate-right').onclick=()=>{yaw+=.2;drawStars();};$('tilt').onclick=()=>{pitch=pitch>.9?.25:pitch+.25;drawStars();};$('reset-view').onclick=()=>{yaw=.4;pitch=.55;radius=Math.max(60,Math.ceil((selectedSystem?.distance??0)*1.1));radius=Math.min(327,radius);$('radius').value=radius;$('radius-value').textContent=radius+' ly';drawStars();};
$('star-canvas').onpointerdown=e=>{drag={x:e.clientX,y:e.clientY,startX:e.clientX,startY:e.clientY};e.currentTarget.setPointerCapture(e.pointerId);};
$('star-canvas').onpointermove=e=>{if(!drag)return;yaw+=(e.clientX-drag.x)*.006;pitch=clamp(pitch+(e.clientY-drag.y)*.006,-1.45,1.45);drag.x=e.clientX;drag.y=e.clientY;drawStars();};
$('star-canvas').onpointerup=e=>{if(!drag)return;const moved=Math.hypot(e.clientX-drag.startX,e.clientY-drag.startY);drag=null;if(moved>5)return;const r=e.currentTarget.getBoundingClientRect(),x=e.clientX-r.left,y=e.clientY-r.top;let near=hitStars.map(p=>({...p,d:Math.hypot(x-p.x,y-p.y)})).sort((a,b)=>a.d-b.d)[0];if(near?.d<18){if(near.sun)setMap('local');else{$('star-search').value='';populateStars();selectSystem(near.s);}}};
$('star-canvas').onpointercancel=()=>drag=null;
$('star-canvas').addEventListener('wheel',e=>{if(mapMode!=='local')return;e.preventDefault();radius=Math.round(clamp(radius*Math.exp(e.deltaY*.001),5,327));$('radius').value=radius;$('radius-value').textContent=radius+' ly';drawStars();},{passive:false});
new ResizeObserver(()=>{drawOrbit();drawHeat();drawStars();}).observe(document.body);

try{
 const [e,a]=await Promise.all([fetch('./data/ephemerides.json').then(r=>{if(!r.ok)throw Error('Ephemeris download failed');return r.json();}),fetch('./data/exoplanets.json').then(r=>{if(!r.ok)throw Error('Catalogue download failed');return r.json();})]);
 ephem=e.planets;archive=a;const grouped=new Map();
 a.rows.forEach(p=>{if(!grouped.has(p.hostname)){const correction=distanceCorrections[p.hostname],distance=(correction?.pc??p.sy_dist)*3.261563777;grouped.set(p.hostname,{name:p.hostname,distance,correction,xyz:galactic(p.ra,p.dec,distance),error:correction?null:Math.max(Math.abs(p.sy_disterr1??0),Math.abs(p.sy_disterr2??0))*3.261563777,temp:p.st_teff,planets:[]});}grouped.get(p.hostname).planets.push(p);});
 systems=[...grouped.values()].sort((a,b)=>a.distance-b.distance);populateStars();selectSystem(systems[0]);makeGalaxy();
 $('catalog-count').textContent=systems.length.toLocaleString()+' nearby host systems';$('catalog-date').textContent=a.rows.length.toLocaleString()+' planet records · within 100 pc · '+a.retrieved_utc.slice(0,10);
 $('data-stamp').textContent='JPL Horizons snapshot: '+e.retrieved_utc+'. NASA Exoplanet Archive snapshot: '+a.retrieved_utc+'. Raw query URLs and units are retained with each data file.';
 runSearch();
}catch(e){$('search-status').textContent='Unable to load the scientific data: '+e.message;$('search-status').classList.add('error');$('catalog-date').textContent='Data unavailable. Reload to retry.';}
