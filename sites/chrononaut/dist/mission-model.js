import {journey,journeyAt,clamp} from './math.js';
export const destinations=[{name:'Proxima Centauri',host:'Proxima Cen',pc:1.30119,colour:'#ec976d'},{name:"Barnard’s Star",host:"Barnard's star",pc:1.82655,colour:'#e8ad74'},{name:'Epsilon Eridani',host:'eps Eri',pc:3.2026,colour:'#f5cf82'}];
export function mission(distance,beta,stay=0){const leg=journey(distance,beta,'accel');return {leg,stay,total:2*leg.earth+stay,proper:2*leg.ship+stay};}
export function at(m,t){t=clamp(t,0,m.total);if(t<=m.leg.earth)return journeyAt(m.leg,t);if(t<=m.leg.earth+m.stay)return {x:m.leg.distance,tau:m.leg.ship+t-m.leg.earth};const s=journeyAt(m.leg,t-m.leg.earth-m.stay);return {x:m.leg.distance-s.x,tau:m.leg.ship+m.stay+s.tau};}
// Light emitted on Earth at e reaches the ship where t - x(t) = e, with c = 1 ly/year.
export function reception(m,e){if(e<0||e>m.total)return null;let a=e,b=m.total;for(let i=0;i<70;i++){const t=(a+b)/2;if(t-at(m,t).x<e)a=t;else b=t;}return (a+b)/2;}
export const letters=[
 {sent:.5,title:'The basil survived',body:'I kept the little plant from your quarters. Six months and I have only nearly killed it twice. The station feels enormous without you. — Mara'},
 {sent:2,title:'A room with a view',body:'I moved to the coast. Real rain, real windows, no rotation schedule. I keep wondering what you can see from there. Send me something ordinary. — Mara'},
 {sent:5,title:'Your old landing pad',body:'They are rebuilding the terminal. I argued for keeping the old yellow stripe where we said goodbye. They probably think I am sentimental. They are right. — Mara'},
 {sent:10,title:'Ten candles',body:'Ten Earth years today. I have new lines around my eyes. I am teaching navigation now, and I tell the students my sibling is out there testing what the equations feel like. — Mara'},
 {sent:15,title:'A place for you',body:'The coast has become home. There is a spare room, if you want it. You do not have to tell me what the whole journey meant before you unpack. — Mara'},
 {sent:20,title:'The next class',body:'One of my first students is running the station now. Your name is still on the arrivals board. I check it more often than I admit. — Mara'},
 {sent:30,title:'Still listening',body:'I planted the basil outside years ago. It went to seed. There is more of it than I know what to do with. Come home when you can. — Mara'}
];
