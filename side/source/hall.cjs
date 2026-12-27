// Station 07. Node 20+, no external packages. 28 px/m, walk line 170.
const fs = require('node:fs'), path = require('node:path'), zlib = require('node:zlib')
const W=1120,H=216,data=Buffer.alloc(W*H*4)
let seed=708
const rand=n=>((seed=1664525*seed+1013904223>>>0)/4294967296*n)|0
const rgba=h=>parseInt(h+'ff',16)>>>0
const [K,U,S,D,C,Q,A,B,X,T,WARM,LAMP,GOLD,AMBER,SOIL,LEAF,MOSS,GREEN,MIST,RED,PALE]=
 '080f15 0b171d 101f23 142a2d 1c3536 284344 334f4c 546b60 85967c 455a55 cf9654 fff3b9 e4b36c 97552f 513932 395437 273f2f 799745 9bd4b3 f06145 c3c99e'.split(' ').map(rgba)
function pixel(x,y,c){if(x>=0&&x<W&&y>=0&&y<H)data.writeUInt32BE(c,(y*W+x)*4)}
function rect(x,y,w,h,c){for(let j=y;j<y+h;j++)for(let i=x;i<x+w;i++)pixel(i,j,c)}
function line(x,y,u,v,c){
 let len=Math.max(1,Math.abs(x-u),Math.abs(y-v))
 for(let i=0;i<=len;i++)pixel(Math.round(x+(u-x)*i/len),Math.round(y+(v-y)*i/len),c)
}
function circle(x,y,r,c){for(let i=-r;i<=r;i++)for(let j=-r;j<=r;j++)if(i*i+j*j<=r*r)pixel(x+i,y+j,c)}
function wire(x,y,w,dip,c){for(let i=0;i<w;i++){let t=i/w;pixel(x+i,Math.round(y+4*dip*t*(1-t)),c)}}
function blend(x,y,col,f){
 if(x<0||y<0||x>=W||y>=H)return
 const k=(y*W+x)*4
 for(let i=0;i<3;i++)data[k+i]=Math.round((1-f)*data[k+i]+f*(col>>>(24-i*8)&255))
}
function glow(x,y,rx,ry,col,p){
 for(let j=-ry;j<=ry;j++)for(let i=-rx;i<=rx;i++){
  let d=Math.sqrt(i*i/(rx*rx)+j*j/(ry*ry))
  if(d<1)blend(x+i,y+j,col,p*(1-d)**1.75)
 }
}
function shaft(x,y,w,h,c,a,slope){
 for(let j=0;j<h;j++){
  let width=w+Math.floor(j*.41), at=x+Math.floor(j*slope)
  for(let i=-width;i<width;i++)blend(at+i,y+j,c,a*(1-.72*j/h)*Math.min(1,(width-Math.abs(i))/8))
 }
}
function tuft(x,y,h,base,edge){
 for(let i=0;i<7;i++){
  let dx=rand(15)-7,dy=3+rand(h)
  line(x,y,x+dx,y-dy,base)
  rect(x+dx-1,y-dy,3,2,base);pixel(x+dx-1,y-dy,edge)
 }
}
function vines(x,y,w,h){
 for(let i=0;i<w;i+=2+rand(5)){
  let length=4+rand(h)
  rect(x+i,y,1,length,MOSS)
  for(let j=1;j<length;j+=2+rand(4)){
   let side=rand(2)?-1:1,u=x+i+side
   rect(u-1,y+j,3,2,j<h/2?LEAF:MOSS);pixel(u+side,y+j-1,j<h/2?GREEN:LEAF)
   pixel(u+side,y+j+2,MOSS)
  }
 }
}
function rail(x,y,w,h){
 rect(x,y,w,h,U);rect(x+1,y,w-2,h-1,Q);rect(x+1,y,w-2,1,B)
 for(let u=x+6;u<x+w-4;u+=19){pixel(u,y+2,X);pixel(u+1,y+3,S)}
}
function drain(x,y,w,h){
 rect(x,y,w,h,U);rect(x,y,w,1,B)
 for(let i=3;i<h-1;i+=3)rect(x+2,y+i,w-4,1,A)
}
function tube(x,y,h,size=5){
 rect(x+2,y,size+2,h,S);rect(x,y,size,h,T);rect(x+1,y,1,h,X)
 for(let j=y+7;j<y+h-6;j+=23){
  rect(x-1,j,size+3,4,U);rect(x-1,j,size+2,2,B);rect(x+1,j+4,2,3,SOIL)
 }
}
function pillar(x){
 rect(x,25,18,146,U);rect(x+1,26,15,139,Q)
 rect(x+3,28,10,135,D);rect(x+1,30,1,129,T)
 rect(x-2,143,22,24,S);rect(x-2,143,22,3,T)
 for(let j=0;j<3;j++)for(let a=0;a<3;a++)line(x+2,121+j*7+a,x+14,116+j*7+a,j===1?SOIL:AMBER)
}
function panes(x,y,w,h){
 rect(x-4,y-5,w+8,h+10,S);rect(x-2,y-2,w+4,h+5,B)
 rect(x,y,w,h,D)
 const bands=['325d62','517774','7c9683','b0ac84','dab176','eda567'].map(rgba)
 for(let j=0;j<h;j++){
  let f=j/(h-1)*4.8
  for(let i=0;i<w;i++)pixel(x+i,y+j,bands[Math.floor(f)+(((i+j%2*2)%4)/4+0.12<f%1?1:0)])
 }
 for(let j=0;j<13;j++)rect(x+rand(w-27),y+rand(23),7+rand(21),1,B)
 for(let i=0;i<w;i++){
  let l=Math.round(12+Math.sin(i*.043)*5+rand(3))
  rect(x+i,y+h-l,1,l,T)
 }
 for(let i=6;i<w-6;i+=3+rand(7)){
  let k=12+rand(h-20)
  rect(x+i,y+h-k,1,k,Q)
  for(let j=3;j<k;j+=1+rand(3)){
   const size=Math.min(6,Math.ceil(j/4))
   line(x+i-size,y+h-k+j+3,x+i,y+h-k+j,Q);line(x+i+size,y+h-k+j+2,x+i,y+h-k+j,Q)
  }
 }
 for(let i=0;i<w;i+=31){
  rect(x+i,y,3,h,S);rect(x+i+2,y,1,h,C)
  if(i%2===0){
   const k=rand(5)+1
   for(let j=1;j<k;j++)rect(x+i,y+j*4,Math.min(30,w-i),2,Q)
  }
 }
 rect(x,y+24,w,3,D);rect(x,y,w,4,S)
 rect(x-5,y+h,w+10,5,S);rect(x-5,y+h,w+10,1,B)
 for(let i=0;i<10;i++)rect(x+rand(w),y+h+5,1+rand(4),4+rand(15),C)
 vines(x+rand(24),y,15+rand(26),28)
}
function rack(x,y,w,lit){
 const h=164-y
 rect(x-2,y+3,w+6,h,U);rect(x,y,w,h,T);rect(x+1,y+2,w-2,h-3,Q)
 for(let j=6;j<h-6;j+=13){
  rect(x+3,y+j,w-6,11,S);rect(x+4,y+j,w-8,1,A)
  rect(x+7,y+j+3,w-18,2,U)
  for(let i=7;i<w-13;i+=4)rect(x+i,y+j+7,2,1,lit&&rand(4)===0?MIST:T)
  rect(x+w-10,y+j+4,4,3,lit?WARM:C)
 }
 rect(x+2,y+h-7,w-4,7,S)
}
function terminal(x,y){
 rect(x-4,y+2,30,22,S);rect(x,y,26,22,B);rect(x+1,y+1,25,21,A)
 rect(x+3,y+3,19,15,K);rect(x+4,y+4,17,12,D)
 for(let j=0;j<4;j++)rect(x+6,y+6+2*j,3+rand(11),1,LEAF)
 rect(x+6,y+12,5,1,MIST);pixel(x+23,y+15,WARM)
 rect(x+2,y+18,22,3,Q);glow(x+11,y+10,18,17,MIST,.24)
}
function desk(x,w){
 rect(x,132,w,5,S);rect(x,132,w,1,B)
 for(let i of [3,w-9])rect(x+i,135,5,31,S)
 rect(x+8,137,24,24,C)
 for(let i=0;i<3;i++){rect(x+8,137+i*8,24,1,U);rect(x+16,140+i*8,7,2,S)}
 wire(x+41,135,26,21,U);terminal(x+24,110)
 rect(x+w-18,124,7,8,T);rect(x+w-18,124,7,1,X)
}
function lum(x,y,c){
 rect(x-24,y-4,48,7,U);rect(x-22,y-5,43,2,T)
 rect(x-19,y,38,3,c);rect(x-17,y+1,34,1,LAMP)
 shaft(x,y+2,18,170-y,c,.12,0)
 glow(x,y,63,40,c,.49)
 glow(x,169,44,7,c,.21)
}
function shutter(x,w){
 rect(x-12,34,w+24,132,S);rect(x-9,42,w+18,126,U)
 rect(x,42,w,124,K)
 for(const u of [x-7,x+w+2]){
  rect(u,50,5,115,C);rect(u,52,1,110,B)
  for(let j=0;j<6;j++)for(let i=0;i<3;i++)line(u,106+i+j*9,u+4,104+i+j*9,GOLD)
 }
 rail(x-10,39,w+20,12);rect(x-4,53,w+8,4,K)
}
function number(x,y){
 const digits=['111101101101111','111001010010010']
 for(let i=0;i<2;i++)for(let j=0;j<15;j++)if(digits[i][j]==='1')
 rect(x+i*16+j%3*4,y+Math.floor(j/3)*4,4,4,B)
}
rect(0,0,W,H,K);rect(0,28,W,141,C)
for(let i=0;i<W;i+=36){
 rect(i,40,35,122,Q);rect(i+1,40,1,121,A)
 rect(i,113,35,5,SOIL);rect(i,113,34,1,AMBER);rect(i,118,35,42,C)
 for(let j=0;j<5;j++)rect(i+rand(29),47,1+rand(5),13+rand(32),C)
 rect(i,155,35,11,S)
 for(let j=0;j<4;j++)rect(i+rand(26),148+rand(8),2+rand(8),10,D)
}
for(let x=0;x<W;x+=110){
 rail(x,10,110,5);rect(x+2,15,76,9,D)
 wire(x,27,99,14,S);wire(x+30,28,110,20,U)
 rect(x+11,21,10,14,S)
}
rail(0,25,W,10);rail(0,33,W,4)
rect(0,165,W,51,D);rect(0,165,W,2,T);rect(0,177,W,1,U)
for(let x=0;x<W;x+=41){
 rect(x,167,1,10,S);rect(x+2,176,38,1,A);rect(x+3,181,33,2,T)
 if(rand(3))rect(x+4,181,27,1,AMBER)
 for(let i=0;i<5;i++)rect(x+rand(34),168+rand(8),2+rand(5),1,rand(2)?C:S)
}
for(let i=0;i<110;i++)rect(rand(W),184+rand(8),1+rand(13),1,Q)
rect(0,194,W,22,U);rail(0,191,W,4);rect(0,205,W,11,K)
for(let x=5;x<W;x+=65){drain(x,196,49,11);rect(x+52,195,4,10,S)}
for(let i=0;i<35;i++){
 const x=rand(W),y=167+rand(8)
 rect(x,y,rand(19)+8,1,A);rect(x+6,y+2,4+rand(6),1,S)
}
panes(87,51,155,57);panes(463,50,125,58);panes(740,49,220,58)
for(let x of [0,65,253,401,607,715,969,1100])pillar(x)
for(let x of [8,76,283,413,609,701,981,1099])tube(x,36,128)
rack(21,59,38,true);rack(268,72,41,true);rack(424,65,31,false)
rack(627,51,40,true);rack(669,51,29,true);rack(988,72,26,true)
desk(95,106);desk(479,83);desk(784,112)
for(const x of [35,208,597,885]){
 for(let j=0;j<3;j++){const u=x+rand(30);rect(u,143,21,20,SOIL);rect(u,143,21,2,T);rect(u+2,146,17,14,D);line(u+2,147,u+18,158,T)}
}
for(const x of [11,158,232,390,591,716,878,938,981]){
 for(let i=0;i<13;i++)tuft(x+rand(42),164,5+rand(12),MOSS,LEAF)
}
for(let x of [18,55,209,257,406,510,617,730,833,954,1087])vines(x,35,16+rand(14),14+rand(43))
for(let x of [59,296,574,860]){
 wire(x,32,121,30,K);wire(x+5,32,110,28,U)
}
shutter(343,39);shutter(1027,64)
number(292,44);number(986,42)
for(let x of [155,528,823]){
 shaft(x,81,15,94,GOLD,.21,-.67)
 shaft(x+19,81,7,96,GOLD,.16,-.67)
}
for(let x of [150,362,541,688,887,1059])lum(x,44,x===541||x===150||x===887?MIST:GOLD)
rect(944,123,17,20,K);rect(945,124,15,18,B);rect(947,126,11,14,D)
for(let x of [8,226,462,692,786,966,1098])for(let j=0;j<12;j++)tuft(x+rand(38),211,22,K,S)
for(let y=0;y<216;y++){
 const a=Math.min(.61,Math.max(0,Math.max(34-y,y-180)/55))
 if(a>0)for(let x=0;x<W;x++)blend(x,y,K,a)
}
function crc32(b){
 let v=0xffffffff
 for(let x of b){v^=x;for(let i=0;i<8;i++)v=(v>>>1)^((v&1)*0xedb88320)}
 return (v^0xffffffff)>>>0
}
function num(n){let b=Buffer.alloc(4);b.writeUInt32BE(n);return b}
function chunk(tag,b){const v=Buffer.concat([Buffer.from(tag),b]);return Buffer.concat([num(b.length),v,num(crc32(v))])}
const rows=[]
for(let y=0;y<H;y++)rows.push(Buffer.from([0]),data.subarray(y*4*W,(y+1)*4*W))
fs.writeFileSync(path.resolve(__dirname,'../relay_hall.png'),Buffer.concat([
 Buffer.from('89504e470d0a1a0a','hex'),
 chunk('IHDR',Buffer.concat([num(W),num(H),Buffer.from([8,6,0,0,0])])),
 chunk('IDAT',zlib.deflateSync(Buffer.concat(rows))),chunk('IEND',Buffer.alloc(0))]))
