'use strict'
// node side/source/shop_detail.cjs — native 640 x 360 grid, no scaling or baked lighting.
const fs=require('node:fs'),path=require('node:path')
const {indexed}=require('./survivor/sheet.cjs')
const W=524,H=428,data=Buffer.alloc((W+1)*H),palette=['000000']
let ox=0,oy=0,width=W,height=H,seed=827
function tile(x,y,w,h){ox=x;oy=y;width=w;height=h}
function rect(x,y,w,h,c){
 if(x<0||y<0||x+w>width||y+h>height||!Number.isInteger(x+y+w+h))
  throw Error([ox,oy,x,y,w,h].join())
 if(!palette.includes(c))palette.push(c)
 const n=palette.indexOf(c)
 for(let j=y;j<y+h;j++){
  const start=(oy+j)*(W+1)+1+ox+x
  data.fill(n,start,start+w)
 }
}
function rand(n){seed=(seed*16807)%2147483647;return seed%n}
function stroke(points,c){
 for(let i=1;i<points.length;i++){
  const [x,y]=points[i-1],[a,b]=points[i],l=Math.max(Math.abs(x-a),Math.abs(y-b),1)
  for(let j=0;j<=l;j++)rect(x+Math.round((a-x)*j/l),y+Math.round((b-y)*j/l),1,1,c)
 }
}
const ink='131c27',dark='222c39',iron='394754',steel='53636a',ash='7b837b',cream='f4dab0',
      light='b3b09b',yellow='da9950',rust='875340',teal='335457',blue='4b7171'
function wear(x,y,w,n,c){
 for(let i=0;i<n;i++)rect(x+rand(w-4),y,1+rand(4),1,c)
}
// Glazing is transparent. Recessed seals only around the edges of the five panes.
tile(0,0,524,134)
const posts=[0,102,205,303,412,517]
for(let i=0;i<5;i++){
 const a=posts[i]+6,b=posts[i+1],w=b-a
 for(const [top,base] of [[0,36],[43,131]]){
  rect(a,top,w,2,'524a41');rect(a,top,2,base-top,iron)
  rect(a+2,top+2,1,base-top-2,'b8a07b')
  rect(b-2,top,2,base-top,ash);rect(b-1,top,1,base-top,cream)
  rect(a,base-2,w,2,'826951');rect(a+1,base-2,w-2,1,'d6ae78')
  for(let j=0;j<19;j++){
   const x=a+2+rand(w-8),h=rand(4)+1
   rect(x,base-2-h,1+rand(4),h,j%4?'b59367':'937757')
   rect(x,top+2,1+rand(3),rand(5),'987a57')
  }
  for(let j=0;j<4;j++)rect(a+4+rand(w-10),top+4,1,1+rand(12),'e2c390')
 }
 for(let j=0;j<6;j++){
  const x=a+10+rand(w-32),y=50+rand(51)
  rect(x,y,rand(7)+1,1,'edce96')
 }
}
for(const [x,y,l] of [[36,48,21],[42,48,10],[130,92,12],[274,48,36],[278,49,22],[345,12,13],[477,74,33]]){
 stroke([[x,y],[x-l+1,y+l]],'fff1c2')
 stroke([[x+2,y],[x+2-Math.floor(l/2),y+Math.floor(l/2)]],'f4d599')
}
for(const path of [
 [[378,43],[380,51],[377,58],[383,63],[381,77],[389,83],[392,92],[399,99]],
 [[377,58],[366,61],[361,69],[357,68],[349,75]],[[383,63],[388,61],[398,62],[411,55]],
 [[107,80],[112,85],[111,90],[119,95],[121,106],[127,111],[125,117],[135,129]],
 [[119,95],[125,94],[130,98],[136,97]]]){
 stroke(path.map(([x,y])=>[x+1,y]),'967e61');stroke(path,'fff1c2')
}
for(let i=0;i<posts.length;i++){
 const x=posts[i]
 rect(x,0,6,134,iron);rect(x+1,1,1,129,'a89577');rect(x+5,0,1,134,dark)
 for(let j=0;j<13;j++)rect(x+rand(4),rand(125),2,rand(6)+1,j%2?'625748':'536066')
}
rect(0,36,523,7,iron);rect(0,37,523,1,'b3a78b');rect(0,42,523,1,dark)
for(const y of [37,38,41])wear(0,y,523,33,'726555')

function bottle(x,y){
 rect(x+1,y-11,2,5,'543c34');rect(x,y-7,4,7,'493430')
 rect(x+1,y-10,1,5,'ae6f43');rect(x+1,y-7,2,6,'875337')
 rect(x,y-6,1,3,'c99358');rect(x+1,y-11,2,1,'d3a662')
 rect(x,y-5,3,3,'af935d');rect(x+1,y-4,2,1,rust)
}
function can(x,y,c){
 rect(x,y-7,5,7,dark);rect(x,y-6,4,5,c);rect(x+1,y-6,1,5,'bc9872')
 rect(x,y-7,4,1,light);rect(x,y-1,4,1,ash);rect(x+1,y-5,3,1,'dfcba0')
}
// Slotted uprights, rolled price channels and a recessed toe kick.
function rack(x,y,w,h,style){
 tile(x,y,w,h)
 const rear=style===2,face=w===53
 const stripe=[teal,'824636','475c5b'][style],trim=[blue,'bb6844','7b877b'][style]
 const shelf=rear?[28,51,74,97]:[32,57,83]
 const back=rear?'394245':'202d3b',mid=rear?'454e4e':'293847'
 rect(0,0,w,h,ink);rect(1,1,w-2,h-6,back)
 rect(3,h-6,w-6,3,iron);rect(3,h-3,9,2,dark);rect(w-12,h-3,9,2,dark)
 let start=face?13:7
 for(const end of shelf){
  rect(3,start,w-6,end-start,mid)
  rect(3,start,w-6,6,back);rect(3,start,w-6,2,rear?'293438':'172431')
  for(let j=start+5;j<end-2;j+=4)for(let i=6;i<w-4;i+=4)
   if(rand(5))rect(i,j,1,1,back)
  rect(3,end-3,w-6,3,rear?'63655d':'364453')
  wear(4,end-2,w-8,Math.floor(w/14),rear?'847d6d':'4b5357')
  start=end+4
 }
 const bars=[1,w-4]
 if(w>95)bars.push(Math.floor(w/2))
 if(rear)bars.push(60,182)
 for(const p of bars){
  rect(p,1,3,h-7,rear?'616762':iron);rect(p,2,1,h-9,rear?'958e7e':steel)
  for(let j=10;j<h-9;j+=4)rect(p+1,j,1,2,rear?'2c373a':ink)
 }
 for(const v of shelf){
  rect(1,v,w-2,5,dark);rect(1,v,w-2,3,rear?'817e72':steel)
  rect(1,v,w-2,1,rear?'c2b598':'88948f')
  wear(3,v,w-6,Math.floor(w/9),rear?'98876d':'697273')
  wear(3,v+2,w-6,Math.floor(w/18),'655449')
  for(let j=6+rand(16);j<w-10;j+=21+rand(25)){
   rect(j,v,7,3,rand(4)?'ab9e7c':'bf7241');rect(j+1,v+1,3,1,'655143')
   rect(j+5,v+1,1,1,'826443')
  }
 }
 rect(1,1,w-2,face?12:6,stripe);rect(1,1,w-2,1,trim)
 rect(2,2,w-4,1,rear?'c4b493':'85918b')
 wear(1,2,w-2,Math.floor(w/12),trim)
 if(face){
  rect(5,5,26,1,'c6b996');rect(5,8,16,1,trim);rect(24,8,4,1,trim)
  const digit=style?['11111','00001','00001','11111','10000','10000','11111']:['00100','01100','00100','00100','00100','00100','01110']
  digit.forEach((s,j)=>[...s].forEach((v,i)=>{if(v==='1')rect(41+i,4+j,1,1,cream)}))
  if(style){bottle(37,57);can(11,83,rust);can(17,83,rust)}
  else{can(9,32,teal);can(15,32,teal);can(34,83,rust)}
 }else if(rear){
  rect(5,3,65,2,'bc6c3e');rect(71,3,17,2,'dda45b')
  for(const x of [13,19,25,40])can(x,51,rust)
  for(const x of [208,214,228])bottle(x,28)
  can(169,74,blue);can(174,74,blue);bottle(68,97)
  rect(86,27,14,1,'998269');rect(90,26,12,1,'b19d7b')
 }else{
  rect(4,4,w-8,1,trim);can(85,57,rust);bottle(14,83);can(59,32,teal)
 }
}
rack(0,140,245,106,2)
for(let i=0;i<2;i++){
 rack(i*175,265,53,92,i);rack(i*175+55,265,113,92,i)
 tile(350+i*55,265,53,113)
 rect(0,0,53,113,iron);rect(1,1,51,111,steel)
 for(const x of [2,25,49])rect(x,1,2,111,iron)
 for(const y of [3,55,109])rect(1,y,51,1,ash)
 for(let j=0;j<35;j++)wear(4,rand(108),44,2,'656d6a')
}

// Twin display doors. Window reflections break at the gasket and handles.
tile(250,140,100,116)
rect(0,0,100,116,ink);rect(1,1,98,113,iron)
rect(1,1,97,1,ash);rect(1,2,1,110,'7e8b89')
rect(3,3,94,14,dark);rect(4,4,92,12,'355254')
rect(5,4,90,1,'658482');rect(7,6,86,1,'446969')
for(let j=0;j<7;j++){
 rect(9+j,13-j,29,1,'71978c');rect(42+j,13-j,7,1,'db9654')
 rect(52+j,13-j,3,1,'f2cc89');rect(58+j,13-j,23,1,'547c76')
}
for(const x of [3,50]){
 rect(x,17,47,82,ink);rect(x+1,18,45,80,steel)
 rect(x+2,19,43,78,dark);rect(x+3,20,41,76,'21323c')
 rect(x+4,21,39,73,'344950')
 for(let j=0;j<4;j++){
  const y=22+j*18
  rect(x+5,y,37,14,['495e5c','405755','374f51','344850'][j])
  rect(x+6,y,35,3,'33464b');rect(x+4,y+13,39,3,'596660')
  rect(x+4,y+14,39,1,'889286');rect(x+4,y+16,39,1,'213037')
  for(let k=6;k<42;k+=3)rect(x+k,y+13,1,1,'838d81')
  wear(x+5,y+14,36,4,'b0a987')
 }
 if(x===3){bottle(13,54);bottle(18,54);can(37,90,teal)}
 else{can(84,36,rust);can(78,36,rust);bottle(65,72)}
 rect(x+4,21,39,1,'b7b598');rect(x+4,22,1,55,'677c72')
 rect(x+42,21,1,72,'25363f')
 for(const [a,b,l] of [[31,23,23],[35,23,16],[38,63,28]]){
  stroke([[x+a,b],[x+a-l,b+l+2]],'697e76')
  stroke([[x+a+1,b],[x+a-l+1,b+l+2]],'566e69')
 }
 rect(x+6,92,33,1,'606c63')
 wear(x+4,94,39,7,'444e4b')
 const hx=x===3?44:53
 rect(hx-1,49,4,19,ink);rect(hx,49,2,17,'707a76')
 rect(hx,49,1,15,light);rect(hx,49,2,2,cream)
 for(const y of [24,85])rect(x===3?2:96,y,2,6,ash)
}
stroke([[94,29],[85,41],[89,50],[84,55],[81,64],[71,67],[68,77],[64,81]],'a6b1a0')
stroke([[81,64],[87,66],[90,71],[93,71]],'91a39b')
stroke([[68,77],[73,82],[73,86]],'748b84')
rect(3,99,94,14,dark);rect(3,99,94,1,ash)
for(let y=102;y<112;y+=3){
 rect(6,y,88,2,ink);rect(6,y,88,1,steel)
 wear(7,y,84,6,'736958')
}
for(const x of [27,73])rect(x,101,2,11,dark)
rect(1,113,97,2,'1c2331');rect(8,101,6,1,rust)
for(const x of [8,88])rect(x,114,6,2,ink)

// Side panels for the fixed cases. Front edge is on the right.
for(const [u,w,h,base,lit] of [[355,60,116,'303e48','455560'],[420,45,106,'434d4f','5c6461']]){
 tile(u,140,w,h)
 rect(0,0,w,h,dark);rect(2,1,w-4,h-5,base)
 rect(3,1,w-4,2,lit);rect(w-5,1,2,h-6,lit)
 for(let j=0;j<14;j++)rect(2+rand(w-8),rand(h-34),1,rand(21),lit)
 for(const y of [4,h-7])for(const x of [4,w-8])rect(x,y,2,1,ash)
 if(u===355){
  for(let y=96;y<110;y+=3)rect(8,y,30,2,ink)
  rect(42,8,9,13,'9a9786');rect(43,10,7,2,rust)
  for(let y=14;y<19;y+=2)rect(43,y,5,1,steel)
 }else for(let y=26;y<99;y+=23)rect(3,y,w-6,2,iron)
}
// Enamel signs. Stroke paths use a 9 x 13 grid with clipped corners.
const lettering={
 М:[[[0,12],[0,0],[4,6],[8,0],[8,12]]],
 А:[[[0,12],[0,2],[2,0],[6,0],[8,2],[8,12]],[[0,7],[8,7]]],
 Г:[[[0,12],[0,0],[8,0]]],
 З:[[[0,0],[6,0],[8,2],[8,4],[6,6],[3,6]],[[6,6],[8,8],[8,10],[6,12],[0,12]]],
 И:[[[0,0],[0,12],[8,0],[8,12]]],
 Н:[[[0,0],[0,12]],[[0,6],[8,6]],[[8,0],[8,12]]],
 С:[[[8,0],[2,0],[0,2],[0,10],[2,12],[8,12]]],
 Е:[[[8,0],[0,0],[0,12],[8,12]],[[0,6],[6,6]]],
 Р:[[[0,12],[0,0],[6,0],[8,2],[8,5],[6,7],[0,7]]],
 В:[[[0,12],[0,0],[6,0],[8,2],[8,4],[6,6],[0,6]],[[6,6],[8,8],[8,10],[6,12],[0,12]]]
}
function title(word,x,y,scale){
 for(const letter of word){
  for(const path of lettering[letter])for(let i=0;i<=scale;i++)for(let j=0;j<=scale;j++)
   stroke(path.map(([a,b])=>[x+Math.round(a*scale/2)+i,y+Math.round(b*scale/2)+j]),'f7dfad')
  x+=7*scale
 }
}
function enamel(x,w,h,base,lit){
 tile(x,382,w,h)
 rect(0,0,w,h,ink);rect(1,1,w-2,h-3,base);rect(2,1,w-4,2,lit)
 rect(2,2,w-4,1,'b9a886');rect(1,3,1,h-6,lit)
 rect(2,h-4,w-4,2,dark)
 for(const u of [4,w-6])for(const v of [5,h-8]){
  rect(u,v,2,2,dark);rect(u,v,2,1,light)
 }
 for(let i=0;i<w/8;i++){
  const u=rand(w-12)+3
  rect(u,h-5,2+rand(6),2,'643f36');rect(u+1,h-6,1+rand(3),1,rust)
  rect(u,rand(2)+1,rand(4)+1,1,lit)
 }
}
enamel(0,112,27,'27414b','63817d')
title('МАГАЗИН',9,6,2)
enamel(116,187,40,'784437','b0764b')
title('СЕРВИС',51,8,3)
rect(44,6,1,26,'ac6d48');rect(51,32,120,1,'c77b4b')
for(let j=-11;j<=11;j++){
 const q=Math.round(Math.sqrt(121-j*j))
 rect(21-q,17+j,2*q+1,1,cream)
}
for(let i=0;i<14;i++)rect(21+i,15+i,7,7,cream)
for(let i=0;i<11;i++)rect(9,6+i,9+i,1,'784437')
for(let i=0;i<9;i++)rect(9+i,14+i,10-i,1,'784437')
rect(35,29,3,3,rust)
enamel(307,135,45,'2c4b52','709496')
for(let j=0;j<11;j++){
 const q=Math.round(Math.sqrt(196-(13-j)*(13-j)))
 rect(32-q,11+j,2*q+1,1,'de8545')
 rect(12+j,20+j,2+j,1,cream);rect(51-2*j,20+j,2+j,1,cream)
}
rect(26,30,13,3,cream);rect(22,23,19,2,'eaa357')
for(const u of [60,81]){
 rect(u,10,16,22,cream);rect(u+5,14,6,14,'2c4b52')
}
rect(85,19,8,4,cream);rect(60,35,55,1,'df8642')
for(const [y,w] of [[12,18],[17,12],[22,15]])rect(106,y,w,2,'85a5a0')
if(palette.length>256)throw Error('palette limit')
fs.writeFileSync(path.join(__dirname,'../shop_detail.png'),indexed(W,H,data,palette))
