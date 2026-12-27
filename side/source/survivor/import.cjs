// Frame registration for the three original PNG studies. No canvas or npm packages.
// Run 'node import.cjs' here to rebuild the small atlas. Existing game assets aren't used.
'use strict'
const fs=require('node:fs')
process.chdir(__dirname)
const files=['Survivor.png','Equipment.png','Rebar.png']
// pose, sheet, x bounds, support centre, ground line, source pixels per game pixel
const cells=[["arrival",0,42,421,233,938,16.1],
  ["stride",0,490,999,730,936,16.1],
  ["ladder",0,1100,1480,1282,917,15.8],
  ["carry",1,55,358,222,788,13.3],
  ["draw",1,449,800,627,788,13.3],
  ["iron",1,855,1241,1036,788,13.3],
  ["aim",1,1285,1765,1495,788,13.3],
  ["windup",2,30,500,270,788,12.6],
  ["smear",2,535,1237,771,788,12.6],
  ["strike",2,1193,1758,1391,788,12.6]]
const {readPNG,indexed,reference,palette}=require('./sheet.cjs')
// Vote across each source footprint. The steel guide ladder belongs to the environment.
const cut=(pic,meta)=>{
 let [name,idx,left,right,cx,foot,s]=meta;
 return Array.from({length:64},(_,j)=>Array.from({length:64},(_,i)=>{
 const u=cx+s*(i-23.5),v=foot+s*(j-59.5);
 const px=[];
 for(let y=-2;y<=2;y++)for(let x=-2;x<=2;x++){
 const X=(u+x*s*.165)|0,Y=(v+y*s*.165)|0;
 if(X<left||X>=right||Y<0||Y>=foot)continue;
 if((name==='strike'&&Y<580&&X<1252)||(name==='smear'&&Y>575&&X>=1194))continue;
 let [r,g,b,alpha]=pic.pixel(X,Y);if(alpha<128)continue;
 if(b>g && b>r+12 && r>113 && g>143)continue;
 if(name==='ladder'&&((X>=1157&&X<=1171||X>=1380&&X<=1396)||[105,208,318,424,569,704,808,910].some(h=>Math.abs(Y-h)<=8))&&r>=59&&r<=117&&Math.abs(r-g)<11&&b-r>=3)continue;
 px.push((r<<16)+g*256+b)
 }
 if(px.length<12)return 0;
 px.sort((a,b)=>a-b);return px[Math.floor(px.length*.5)]
 }))
};
const refs=reference.map(h=>h.match(/../g).map(x=>parseInt(x,16)))
function quant(c,j) {
 if(!c)return 0
 let d=1e9,id=0,r=c>>16,g=c>>8&255,b=c&255
 if(j>=53 && r>g+3 && r>b+17)return r>110?13:r>78?12:11
 if(j<38 && r>88 && r>g*1.50 && b>g*.74)return 15
 refs.forEach(([R,G,B],i)=>{
  if(!i)return
  const dd=(R-r)**2+(G-g)**2*1.3+(B-b)**2
  if(dd<d){id=i;d=dd}
 })
 return id
}
const src=files.map(readPNG)
const pics=Object.fromEntries(cells.map(meta=>[meta[0],cut(src[meta[1]],meta).map((row,j)=>row.map(c=>quant(c,j))) ]))
// A gear-only exposure. Use neighbouring pack cloth under the bar for the intermediate pickup.
pics.pack=pics.carry.map(row=>row.slice())
for(let y=15;y<=34;y++){
 const r=pics.pack[y]
 if(y<19)r[16]=r[17]=0
 else r[17]=r[16]
}
// In-world pickups use the back view of the bag and the vertical rod from 'carry'.
pics.items=Array.from({length:64},()=>Array(64).fill(0))
for(let j=0;j<13;j++)for(let i=0;i<9;i++){
 if((!i||i===8)&&(j<2||j>10))continue
 pics.items[j+15][i+10]=pics.ladder[j+20][i<7?i+17:32-i]
}
for(let j=0;j<20;j++)pics.items[31][6+j]=pics.carry[j+15][17]
const order=['arrival','stride','ladder','pack','carry','aim','draw','iron','windup','smear','strike','items']
const w=384,h=128,rows=Buffer.alloc((w+1)*h)
for(let [n,k] of order.entries()) {
 let m=pics[k],count=m.flat().filter(Boolean).length
 if(!count || m[0].some(Boolean)||m[63].some(Boolean)||m.some(row=>row[0]||row[63]))throw Error('Bad frame '+k)
 if(n<11 && (!m[59].some(Boolean)||m[60].some(Boolean)))throw Error('Wrong anchor '+k)
 for(let y=0;y<64;y++)rows.set(m[y],(Math.floor(n/6)*64+y)*(w+1)+1+(n%6)*64)
}
fs.writeFileSync('Survivor-64.png',indexed(w,h,rows,palette))
fs.writeFileSync('Survivor-64.json',JSON.stringify({cell:[64,64],anchor:[24,60],columns:6,frames:order,items:{pack:[10,15,9,13],rebar:[6,31,20,1]}},null,2)+'\n')
console.log('OK',order.length,'cells, 64x64, 24:60 registration, 1 bit transparency')
