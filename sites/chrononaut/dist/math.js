// All orbital vectors use AU and days; relativistic journeys use ly and Julian years.
export const AU=149597870.7, DAY=86400, MU=1.32712440018e11*DAY**2/AU**3;
export const add=(a,b)=>a.map((x,i)=>x+b[i]);
export const sub=(a,b)=>a.map((x,i)=>x-b[i]);
export const mul=(a,s)=>a.map(x=>x*s);
export const dot=(a,b)=>a.reduce((s,x,i)=>s+x*b[i],0);
export const norm=a=>Math.hypot(...a);
export const cross=(a,b)=>[a[1]*b[2]-a[2]*b[1],a[2]*b[0]-a[0]*b[2],a[0]*b[1]-a[1]*b[0]];
export const clamp=(x,a,b)=>Math.max(a,Math.min(b,x));
export const toJD=s=>Date.parse(s+'T00:00:00Z')/86400000+2440587.5;
export const dateJD=j=>new Date((j-2440587.5)*86400000).toISOString().slice(0,10);

export function state(table,jd){
  const rows=table.rows;
  if(jd<rows[0][0]||jd>rows.at(-1)[0])throw new RangeError('Date outside cached ephemerides');
  let lo=0,hi=rows.length-1;
  while(hi-lo>1){const m=(lo+hi)>>1;if(rows[m][0]>jd)hi=m;else lo=m;}
  const a=rows[lo],b=rows[hi],h=b[0]-a[0],u=(jd-a[0])/h;
  const r=[],v=[];
  for(let i=1;i<=3;i++){
    r.push((2*u**3-3*u*u+1)*a[i]+(u**3-2*u*u+u)*h*a[i+3]+(-2*u**3+3*u*u)*b[i]+(u**3-u*u)*h*b[i+3]);
    v.push((6*u*u-6*u)/h*a[i]+(3*u*u-4*u+1)*a[i+3]+(-6*u*u+6*u)/h*b[i]+(3*u*u-2*u)*b[i+3]);
  }
  return {r,v};
}
export function stumpff(z){
  if(Math.abs(z)<1e-5)return [1/2-z/24+z*z/720-z**3/40320,1/6-z/120+z*z/5040-z**3/362880];
  if(z>0){const s=Math.sqrt(z);return [(1-Math.cos(s))/z,(s-Math.sin(s))/s**3];}
  const s=Math.sqrt(-z);return [(Math.cosh(s)-1)/(-z),(Math.sinh(s)-s)/s**3];
}
// Zero-revolution universal-variable Lambert solution. Prograde about ecliptic north.
export function lambert(r1,r2,dt,mu=MU,prograde=true){
  if(!(dt>0))return null;
  const R1=norm(r1),R2=norm(r2),cos=clamp(dot(r1,r2)/(R1*R2),-1,1);
  if(1-Math.abs(cos)<1e-10)return null;
  let sin=Math.sqrt(1-cos*cos);
  if((cross(r1,r2)[2]<0)===prograde)sin=-sin;
  const A=sin*Math.sqrt(R1*R2/(1-cos));
  function evaluate(z){
    const [C,S]=stumpff(z),y=R1+R2+A*(z*S-1)/Math.sqrt(C);
    if(y<0||C<=0)return null;
    return {y,t:((y/C)**1.5*S+A*Math.sqrt(y))/Math.sqrt(mu)};
  }
  let low=-4*Math.PI**2,high=4*Math.PI**2-1e-7,answer;
  for(let i=0;i<75;i++){
    const z=(low+high)/2, val=evaluate(z);
    if(!val||val.t<dt)low=z;else high=z;
    if(val&&Math.abs(val.t-dt)<1e-8){answer=val;break;}
  }
  answer??=evaluate((low+high)/2);
  if(!answer||Math.abs(answer.t-dt)>1e-4)return null;
  const f=1-answer.y/R1,g=A*Math.sqrt(answer.y/mu),gd=1-answer.y/R2;
  if(Math.abs(g)<1e-12)return null;
  return {v1:mul(sub(r2,mul(r1,f)),1/g),v2:mul(sub(mul(r2,gd),r1),1/g)};
}
export function propagate(r,v,dt,mu=MU){
  if(dt===0)return [...r];
  const R=norm(r),rv=dot(r,v),alpha=2/R-dot(v,v)/mu,sq=Math.sqrt(mu);
  function F(x){const [C,S]=stumpff(alpha*x*x);return rv/sq*x*x*C+(1-alpha*R)*x**3*S+R*x-sq*dt;}
  let low=0,high=Math.max(1,sq*dt/R);
  for(let i=0;i<80&&F(high)<0;i++)high*=2;
  for(let i=0;i<75;i++){let m=(low+high)/2;if(F(m)>0)high=m;else low=m;}
  const x=(low+high)/2,[C,S]=stumpff(alpha*x*x);
  return add(mul(r,1-x*x/R*C),mul(v,dt-x**3/sq*S));
}
export function transfer(ephem,target,departure,duration){
  const start=state(ephem.Earth,departure),end=state(ephem[target],departure+duration);
  const solution=lambert(start.r,end.r,duration);
  if(!solution)return null;
  const vinf=norm(sub(solution.v1,start.v))*AU/DAY;
  return {kind:'Direct',target,departure,arrival:departure+duration,duration,c3:vinf*vinf,
    arrivalSpeed:norm(sub(solution.v2,end.v))*AU/DAY,flybyBurn:0,
    legs:[{r:start.r,v:solution.v1,days:duration,start:departure}]};
}
// Common-periapsis tangential powered flyby. Solves for periapsis from the required turn.
// Equal excess magnitudes reduce to an unpowered flyby. Jupiter clearance 1.1 radii.
export function flybyMatch(vin,vout){
  const a=norm(vin)*AU/DAY,b=norm(vout)*AU/DAY;
  if(a<.001||b<.001)return null;
  const angle=Math.acos(clamp(dot(vin,vout)/norm(vin)/norm(vout),-1,1)),mu=126686534;
  const turn=r=>Math.asin(1/(1+r*a*a/mu))+Math.asin(1/(1+r*b*b/mu));
  let lo=1.1*71492,hi=48e6;
  if(angle>turn(lo)||angle<turn(hi))return null;
  for(let i=0;i<55;i++){const m=(lo+hi)/2;if(turn(m)>angle)lo=m;else hi=m;}
  const rp=(lo+hi)/2;
  return {periapsisKm:rp,altitudeKm:rp-71492,turnDegrees:angle*180/Math.PI,
    incomingSpeed:a,outgoingSpeed:b,flybyBurn:Math.abs(Math.sqrt(b*b+2*mu/rp)-Math.sqrt(a*a+2*mu/rp))};
}
export function assisted(ephem,target,departure,firstDays,secondDays){
  const e=state(ephem.Earth,departure),j=state(ephem.Jupiter,departure+firstDays),d=state(ephem[target],departure+firstDays+secondDays);
  const one=lambert(e.r,j.r,firstDays),two=lambert(j.r,d.r,secondDays);
  if(!one||!two)return null;
  const match=flybyMatch(sub(one.v2,j.v),sub(two.v1,j.v));
  if(!match)return null;
  const vi=norm(sub(one.v1,e.v))*AU/DAY;
  return {kind:'Via Jupiter',target,departure,arrival:departure+firstDays+secondDays,
    duration:firstDays+secondDays,c3:vi*vi,arrivalSpeed:norm(sub(two.v2,d.v))*AU/DAY,...match,
    encounter:departure+firstDays,legs:[{r:e.r,v:one.v1,days:firstDays,start:departure},
    {r:j.r,v:two.v1,days:secondDays,start:departure+firstDays}]};
}
export function journey(distance,beta,mode='cruise',g=1){
  if(!(distance>0&&beta>0&&beta<1&&g>0))throw new RangeError('Invalid journey');
  const gamma=1/Math.sqrt(1-beta*beta);
  if(mode==='cruise')return {distance,beta,gamma,earth:distance/beta,ship:distance/(beta*gamma),signal:distance/beta+distance,mode};
  const a=g*9.80665*31557600/299792458;
  const eta=Math.min(Math.atanh(beta),Math.acosh(1+a*distance/2));
  const peak=Math.tanh(eta),ga=Math.cosh(eta),accDistance=(ga-1)/a;
  const coast=Math.max(0,distance-2*accDistance),accTime=Math.sinh(eta)/a,accProper=eta/a;
  const earth=2*accTime+coast/peak,ship=2*accProper+coast/(peak*ga);
  return {distance,beta:peak,gamma:ga,earth,ship,signal:earth+distance,mode,a,accTime,accProper,accDistance,coast};
}
export function journeyAt(j,time){
  const t=clamp(time,0,j.earth);
  if(j.mode==='cruise')return {x:j.beta*t,tau:t/j.gamma};
  if(t<j.accTime)return {x:(Math.sqrt(1+(j.a*t)**2)-1)/j.a,tau:Math.asinh(j.a*t)/j.a};
  if(t>j.earth-j.accTime){const remain=j.earth-t;return {x:j.distance-(Math.sqrt(1+(j.a*remain)**2)-1)/j.a,tau:j.ship-Math.asinh(j.a*remain)/j.a};}
  return {x:j.accDistance+j.beta*(t-j.accTime),tau:j.accProper+(t-j.accTime)/j.gamma};
}
export function lastSeen(j,earthTime){
  let low=0,high=Math.min(earthTime,j.earth);
  for(let i=0;i<55;i++){const t=(low+high)/2;if(t+journeyAt(j,t).x>earthTime)high=t;else low=t;}
  return journeyAt(j,(low+high)/2);
}
export function galactic(ra,dec,distance){
  const a=ra*Math.PI/180,b=dec*Math.PI/180,v=[Math.cos(b)*Math.cos(a),Math.cos(b)*Math.sin(a),Math.sin(b)];
  return [[-.054875560416,-.873437090235,-.483835015549],[.494109427876,-.444829629960,.746982244497],[-.867666149019,-.198076373431,.455983776175]].map(row=>dot(row,v)*distance);
}
