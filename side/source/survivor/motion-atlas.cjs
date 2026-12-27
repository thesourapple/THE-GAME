'use strict'
// Each frame is a complete painted silhouette. Positions are measured from the floor.
// The neighbouring pairs in each row share a ground line, not a bounding-box centre.
const fs=require('node:fs')
const {readPNG,indexed,palette}=require('./sheet.cjs')
process.chdir(__dirname)
const tiles=[]
function row(file,top,bottom,name,cols){
 const pic=readPNG(file+'.png')
 for(let i=0;i<cols.length;i++){
  const [left,right,center,scale,foot=bottom]=cols[i]
  tiles.push({pic,name:name+i,top,foot,left,right,center,scale})
 }
}
row('Roll',0,392,'roll',[[5,441,212,6.8],[442,892,666,6.7],[920,1330,1120,6.35],[1350,1760,1555,6.2]])
row('Roll',455,818,'rock',[[20,425,208,6.2],[466,887,640,6.35],[936,1330,1090,6.3],[1380,1740,1530,6.55]])
row('Use',0,461,'bend',[[20,359,173,6],[396,730,558,6.35],[770,1125,925,6.15],[1160,1486,1286,6.15]])
row('Use',489,988,'door',[[45,335,170,5.8],[370,708,500,5.8],[717,1130,843,5.85],[1150,1519,1273,5.8]])
row('Lever',0,474,'lever',[[50,490,249,5.86],[508,972,721,5.99],[1000,1480,1218,5.83]])
row('Lever',500,1001,'lift',[[60,493,267,5.9],[533,970,726,5.9],[1010,1490,1218,5.82]])
row('Travel',0,474,'walk',[[35,406,204,5.54],[433,765,566,5.42],[802,1149,943,5.54],[1184,1502,1299,5.42]])
row('Travel',496,984,'run',[[0,435,196,5.6,966],[443,727,569,5.62],[741,1158,936,5.55,953],[1174,1500,1310,5.63]])
row('Ladder',0,544,'rung',[[52,373,222,5.84],[407,740,578,5.85,535],[782,1125,957,5.84],[1160,1500,1328,5.6,518]])
row('Ladder',602,979,'crawl',[[12,390,178,6.54],[420,740,539,6.46],[775,1161,934,6.55],[1187,1502,1314,6.46,980]])
row('Asphalt',352,604,'road',[[0,1536,798,14.7]])
const colors=palette.concat(['211b1c','392923','684935','e9ad74','bd8159','a8a699','111e2c','203043','344456','56636a','758582','dcb984'])
const ink=colors.map(hex=>hex.match(/../g).map(h=>parseInt(h,16)))
function nearest(c,road){
 const r=c>>16,g=c>>8&255,b=c&255
 if(!road){
  if(r>150&&r>g+31&&g>b+24)return r>209?35:36
  if(r>g+5&&b<g+6&&r<74&&r-g<26)return r<44?32:33
  if(g>r+6&&g>b+7&&r<66)return g<39?20:g<63?21:22
  if(r>90&&r>g*1.62&&b>g*.67)return 15
  if(g>b+20&&Math.abs(r-g)<15)return g>95?18:g>73?17:16
 }
 let best=1e9,id=0
 for(let i=road?38:1;i<(road?44:38);i++){
  let [R,G,B]=ink[i],err=(r-R)**2+(g-G)**2+(b-B)**2
  if(err<best){best=err;id=i}
 }
 return id
}
function sample(t,x,y){
 const u=t.center+t.scale*(x-55.5),v=t.foot+t.scale*(y-103.5)
 if(u<t.left||u>=t.right||v<t.top||v>=t.foot)return 0
 let values=[]
 for(let i=-1;i<=1;i++)for(let j=-1;j<=1;j++){
  const [r,g,b,a]=t.pic.pixel(Math.floor(u+i*t.scale*.27),Math.floor(v+j*t.scale*.27))
  if(a>127&&!(b>140&&b>r+40&&g>112))values.push(r*65536+g*256+b)
 }
 if(values.length<5)return 0
 values.sort((a,b)=>a-b)
 return nearest(values[values.length>>1],t.name==='road0')
}
const side=112,width=side*8,height=side*Math.ceil(tiles.length/8)
const buf=Buffer.alloc((width+1)*height)
let log=[]
tiles.forEach((t,n)=>{
 const start=Math.floor(n/8)*side*(width+1)+n%8*side+1
 let top=104,bottom=0,left=112,right=0
 for(let y=0;y<104;y++)for(let x=0;x<112;x++){
  let c=sample(t,x,y)
  buf[start+y*(width+1)+x]=c
  if(c){top=Math.min(y,top);bottom=y;left=Math.min(x,left);right=Math.max(x,right)}
 }
 if(left<=0||right>=111||top<1||bottom<102)throw Error(t.name+' clipped: '+[left,top,right,bottom])
 log.push(t.name+' '+(104-top))
})
console.log(log.join(' / '))
fs.writeFileSync('Motion.png',indexed(width,height,buf,colors))
fs.writeFileSync('Motion.json',JSON.stringify({cell:112,cols:8,origin:[56,104],frames:tiles.map(t=>t.name)},null,2)+'\n')
