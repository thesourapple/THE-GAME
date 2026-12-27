// Rebuild only the high-density study. One output texel = 3/5 world units.
'use strict'
const fs=require('node:fs')
const {readPNG,indexed,reference,palette}=require('./sheet.cjs')
process.chdir(__dirname)
const size=112, ox=42, oy=104, columns=6
const src=['Survivor-HD.png','Equipment.png','Rebar.png'].map(readPNG)
// source, horizontal clip, centre at floor, floor, sampling interval, hair palette region
const poses={
 arrival:[0,40,440,237,985,11.0],
 stride:[0,448,1020,735,985,11.0],
 ladder:[0,1080,1510,1293,985,10.7],
 carry:[1,55,358,222,788,8,[177,169,214,219]],
 aim:[1,1285,1765,1495,788,8,[1441,170,1490,224]],
 draw:[1,449,800,627,788,8,[621,170,669,225]],
 iron:[1,855,1241,1036,788,8,[1013,169,1067,225]],
 windup:[2,30,500,270,788,7.56,[186,239,227,288]],
 smear:[2,535,1237,771,788,7.56,[826,275,880,337]],
 strike:[2,1193,1758,1391,788,7.56,[1494,314,1547,369]]
}
const colors=palette.slice()
colors.push('231b1b','3a2923','684839','e9ad74','bd8159','a8a699','27202a','687039')
const rgb=reference.map(s=>s.match(/../g).map(x=>parseInt(x,16)))
function nearest(c,x,y,hair,sheet){
 const r=c>>16,g=c>>8&255,b=c&255
 if(hair && x>=hair[0] && x<=hair[2] && y>=hair[1] && y<=hair[3] && Math.max(r,g,b)-Math.min(r,g,b)<23)return r>113?33:32
 if(!sheet && y<232 && r>g+4 && r<90 && Math.abs(g-b)<14)return r>53?33:32
 if(y>=(sheet?694:853) && r>g+3 && r>b+17)return r>110?13:r>78?12:11
 if(y<=(sheet?550:542) && r>85 && r>g*1.5 && b>g*.74)return 15
 if(!sheet && y<231 && r>88 && r>g+12 && r<161)return 34
 if(!sheet && r>153 && r>g+28)return r>204?35:36
 if(!sheet && r>=136 && Math.abs(r-g)<10 && Math.abs(g-b)<20)return 37
 let best=Infinity,id=0
 rgb.forEach(([R,G,B],i)=>{
  if(!i)return
  const dist=(R-r)**2+1.3*(G-g)**2+(B-b)**2
  if(dist<best){best=dist;id=i}
 })
 return id
}
function sample(name,x,y){
 const [sheet,left,right,cx,foot,s,hair]=poses[name]
 const u=cx+s*(x+.5-ox),v=foot+s*(y+.5-oy)
 if(u<left-s||u>right+s||v<0||v>foot)return 0
 const pixels=[]
 for(let j=-2;j<=2;j++)for(let i=-2;i<=2;i++){
  const X=Math.floor(u+i*s*.17),Y=Math.floor(v+j*s*.17)
  if(X<left||X>=right||Y<0||Y>=foot)continue
  if(name==='strike'&&Y<580&&X<1252||name==='smear'&&Y>575&&X>=1194)continue
  let [r,g,b,a]=src[sheet].pixel(X,Y)
  if(a<128 || (b>g && b>r+12 && r>113 && g>143))continue
  pixels.push(r<<16|g<<8|b)
 }
 if(pixels.length<13)return 0
 pixels.sort((a,b)=>a-b)
 return nearest(pixels[pixels.length>>1],u,v,hair,sheet)
}
const grid=fn=>Array.from({length:size},(_,y)=>Array.from({length:size},(_,x)=>fn(x,y)))
const pics=Object.fromEntries(Object.keys(poses).map(n=>[n,grid((x,y)=>sample(n,x,y))]))
// Register the cap shadow, hair and narrow jaw on the final grid. Keep the same
// neutral face across both pickups, so collecting an item never changes the head.
const keys=' 123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcd'
function cluster(key,x,y,rows){
 for(const line of rows){
  for(let i=0;i<line.length;i++)if(line[i]!=='.')pics[key][y][x+i]=keys.indexOf(line[i])
  y++
 }
}
cluster('arrival',36,25,[
 '  1111223333333',
 ' XWWWWX11111111',
 ' XWXZaXYYYYY   ',
 'WWXZaXXaaZZ    ',
 ' WWZZaZZZZZ    ',
 ' WXWYaZZZZZZ   ',
 'WWWWaYaZYYY    ',
 '  WXZaYYaaY    ',
 '  .aZZYXXXY    ',
 '...aZZaYXX     '])
cluster('stride',40,28,[
 ' XWWZaXYY1111111',
 'WWXXaaXZaYYY    ',
 'WWWWZZaZZZZZ    ',
 ' WXXWaZZZZZZZ   ',
 ' WWWZaYZZYYY    ',
 '  WXZZaYYaaY    ',
 '....ZZaYXXXY    ',
 '......ZaYXX     '])
for(let y=21;y<=34;y++)for(let x=36;x<=51;x++)pics.carry[y][x]=pics.arrival[y][x]
// Remove the bar from carry for the intermediate pickup. Retain the jacket at its hem.
pics.pack=grid((x,y)=>{
 const a=pics.carry[y]
 if(y<29||y>61||x<29||x>31)return a[x]
 if(y<35)return 0
 if(y>=58)return a[32]
 return a[28]||a[32]
})
const items={pack:[10,15,15,21], rebar:[6,42,34,3]}
pics.items=grid(()=>0)
for(let y=0;y<21;y++)for(let x=0;x<15;x++){
 if((x===0||x===14)&&(y<3||y>=19))continue
 // Mirror the clean fabric at the right seam instead of copying the stored weapon.
 const c=pics.ladder[39+y][x<=7?31+x:45-x]
 pics.items[15+y][10+x]=[20,21,22,23,27].includes(c)?c:20
}
for(let i=0;i<34;i++){
 pics.items[42][6+i]=i<6?26:i%4===2?13:12
 pics.items[43][6+i]=i<6?24:11
 pics.items[44][6+i]=i<6?23:10
}
const frames=['arrival','stride','ladder','pack','carry','aim','draw','iron','windup','smear','strike','items']
const width=size*columns,height=size*2,rows=Buffer.alloc((width+1)*height)
for(const [i,key] of frames.entries()){
 const p=pics[key],flat=p.flat(),top=Math.floor(flat.findIndex(Boolean)/size)
 if(top<=0||p.some(row=>row[0]||row[size-1])||key!=='items'&&(!p[oy-1].some(Boolean)||p.slice(oy).flat().some(Boolean)))throw Error('bounds '+key)
 for(let y=0;y<size;y++)rows.set(p[y],(Math.floor(i/columns)*size+y)*(width+1)+1+(i%columns)*size)
 console.log(key,oy-top)
}
fs.writeFileSync('Survivor-112.png',indexed(width,height,rows,colors))
fs.writeFileSync('Survivor-112.json',JSON.stringify({cell:[size,size],anchor:[ox,oy],columns,frames,items},null,2)+'\n')
