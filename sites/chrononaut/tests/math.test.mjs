import test from 'node:test';
import assert from 'node:assert/strict';
import fs from 'node:fs';
import {lambert,propagate,norm,sub,state,toJD,transfer,journey,journeyAt,lastSeen,galactic,AU,DAY,assisted} from '../dist/math.js';
const ephem=JSON.parse(fs.readFileSync(new URL('../dist/data/ephemerides.json',import.meta.url))).planets;
const near=(a,b,tol)=>assert.ok(Math.abs(a-b)<tol,`${a} != ${b}`);
test('Vallado published Lambert reference, km and seconds',()=>{
 const r1=[5000,10000,2100],r2=[-14600,2500,7000];
 const s=lambert(r1,r2,3600,398600);
 [-5.9925,1.9254,3.2456].forEach((v,i)=>near(s.v1[i],v,.0001));
 assert.ok(norm(sub(propagate(r1,s.v1,3600,398600),r2))<.01);
});
test('Hermite interpolation reproduces source positions and velocities',()=>{
 const row=ephem.Earth.rows[10],s=state(ephem.Earth,row[0]);
 row.slice(1,4).forEach((x,i)=>near(x,s.r[i],1e-12));
 row.slice(4).forEach((x,i)=>near(x,s.v[i],1e-12));
 assert.throws(()=>state(ephem.Earth,toJD('2050-01-01')));
});
test('Dated Lambert route reaches Mars with plausible launch energy',()=>{
 const r=transfer(ephem,'Mars',toJD('2026-11-10'),260),leg=r.legs[0];
 const end=state(ephem.Mars,r.arrival).r;
 assert.ok(norm(sub(propagate(leg.r,leg.v,260),end))<1e-7);
 assert.ok(r.c3>0&&r.c3<100);
});
test('Long-way Lambert closes its endpoint',()=>{
 const r=[1,0,0],end=[0,-1.4,.1],s=lambert(r,end,400);
 assert.ok(s);
 assert.ok(norm(sub(propagate(r,s.v1,400),end))<1e-7);
});
test('Relativistic cruise clocks and arrival signal differ',()=>{
 const j=journey(4,.8);near(j.earth,5,1e-10);near(j.ship,3,1e-10);near(j.signal,9,1e-10);
 near(lastSeen(j,j.signal).x,4,1e-8);
 assert.ok(lastSeen(j,j.earth).x<4);
});
test('Finite-acceleration voyage closes distance and proper time',()=>{
 for(const d of [1,4.24,100])for(const beta of [.5,.99,.9999]){
  const j=journey(d,beta,'accel');
  near(journeyAt(j,j.earth).x,d,1e-8);near(journeyAt(j,j.earth).tau,j.ship,1e-8);
  near(journeyAt(j,j.earth/2).x,d/2,1e-8);
  assert.ok(j.earth>d&&j.ship<j.earth&&j.beta<=beta+1e-10);
 }
});
test('Galactic coordinates preserve catalogue distance',()=>{
 near(norm(galactic(217.3934657,-62.6761821,4.244)),4.244,1e-9);
});
test('Catalogue has no fabricated coordinates or missing positive distances',()=>{
 const d=JSON.parse(fs.readFileSync(new URL('../dist/data/exoplanets.json',import.meta.url)));
 assert.ok(d.rows.length>1000);
 for(const r of d.rows)assert.ok(r.sy_dist>0&&r.sy_dist<100&&Number.isFinite(r.ra)&&Number.isFinite(r.dec));
});
