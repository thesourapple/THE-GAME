'use strict'
// Convert the actual Godot takes to an indexed replay. One palette per scene keeps
// stationary scenery stable. Carry fractional centiseconds into the following frame.
const fs=require('node:fs'),path=require('node:path')
const {readPNG}=require('./sheet.cjs')
const dir=path.join(__dirname,'../../../.godot/movement')
const frames=JSON.parse(fs.readFileSync(path.join(dir,'sequence.json'),'utf8'))
const width=600,height=340
let chunks=[]
function bytes(...data){chunks.push(Buffer.from(data))}
function word(n){bytes(n&255,n>>8)}
function compress(arr){
 let codes=new Map(),size=9,next=258,bits=0,acc=0,data=[]
 function put(v){
  acc|=v<<bits;bits+=size
  while(bits>=8){data.push(acc&255);acc>>>=8;bits-=8}
 }
 put(256)
 let prefix=arr[0]
 for(let i=1;i<arr.length;i++){
  const k=prefix*256+arr[i],v=codes.get(k)
  if(v!==undefined){prefix=v;continue}
  put(prefix)
  if(next===1<<size&&size<12)size++
  if(next<4096)codes.set(k,next++)
  else{put(256);size=9;next=258;codes.clear()}
  prefix=arr[i]
 }
 put(prefix)
 if(next===1<<size&&size<12)size++
 put(257)
 if(bits)data.push(acc&255)
 bytes(8)
 const buf=Buffer.from(data)
 for(let i=0;i<buf.length;i+=255){const b=buf.subarray(i,i+255);bytes(b.length);chunks.push(b)}
 bytes(0)
}
function box(a){
 let mass=0,mid=[0,0,0],sq=[0,0,0]
 for(let p of a){mass+=p[3];for(let k=0;k<3;k++){mid[k]+=p[k]*p[3];sq[k]+=p[k]**2*p[3]}}
 let d=sq.map((v,k)=>(v-mid[k]*mid[k]/mass)*[.95,1.2,.85][k]),v=Math.max(...d)
 return {a,mass,mean:mid.map(x=>Math.round(x/mass)),v:a.length>1?v:0,k:d.indexOf(v)}
}
function palette(counts){
 const points=Array.from(counts,([c,n])=>[c>>16,(c>>8)&255,c&255,n**0.57,c])
 let boxes=[box(points)]
 while(boxes.length<256){
  let i=0
  for(let k=1;k<boxes.length;k++)if(boxes[k].v>boxes[i].v)i=k
  let {a,mass,v,k}=boxes[i];if(v<0.001)break
  a.sort((a,b)=>a[k]-b[k])
  let m=0,j=0
  while(j<a.length-1&&m<mass*.5)m+=a[j++][3]
  boxes[i]=box(a.slice(0,j));boxes.push(box(a.slice(j)))
 }
 let table=Buffer.alloc(768)
 boxes.forEach(({mean},k)=>table.set(mean,k*3))
 for(let p of points){
  let best=Infinity,idx=0
  for(let i=0;i<boxes.length;i++){
   let c=boxes[i].mean,err=(c[0]-p[0])**2+(c[1]-p[1])**2+(c[2]-p[2])**2
   if(err<best){best=err;idx=i;if(!err)break}
  }
  counts.set(p[4],idx)
 }
 return table
}
chunks.push(Buffer.from('GIF89a'));word(width);word(height);bytes(0x70,0,0,0x21,0xff,11)
chunks.push(Buffer.from('NETSCAPE2.0'));bytes(3,1,0,0,0)
// Omit identical screens, and encode just the changed rectangle on holds.
// Every scene still starts with a full image and uses its own common palette.
function difference(frame,prev){
 if(!prev)return [0,0,width,height,frame]
 let left=width,top=height,right=-1,bottom=-1
 for(let i=0;i<frame.length;i++){
  if(frame[i]===prev[i])continue
  const x=i%width,y=Math.floor(i/width)
  left=Math.min(left,x);right=Math.max(right,x)
  top=Math.min(top,y);bottom=Math.max(bottom,y)
 }
 if(right<0)return null
 const w=right-left+1,h=bottom-top+1,out=Buffer.alloc(w*h)
 for(let j=0;j<h;j++){
  const start=(top+j)*width+left
  frame.copy(out,j*w,start,start+w)
 }
 return [left,top,w,h,out]
}
const header=chunks.slice()
let time=0,written=0
// Keep the original eight clips comparable and export a standalone idle loop.
const idleOnly=process.argv.includes('--idle')
for(let action=idleOnly?8:0;action<9;action++){
 if(action===8&&!idleOnly){
  bytes(0x3b)
  fs.writeFileSync(path.join(__dirname,'Motion.gif'),Buffer.concat(chunks))
  console.log(written,'frames',time/60,'s')
  chunks=header.slice()
  time=0;written=0
 }
 let counts=new Map()
 let scene=frames.filter(f=>parseInt(f[0])===action).map(([file,ticks])=>{
  const img=readPNG(path.join(dir,file))
  if(img.w!==900||img.h!==510)throw Error(file)
  const pixels=new Uint32Array(width*height)
  for(let y=0;y<height;y++)for(let x=0;x<width;x++){
   const [r,g,b]=img.pixel(Math.floor((x+.5)*1.5),Math.floor((y+.5)*1.5)),c=r<<16|g<<8|b
   pixels[y*width+x]=c
   counts.set(c,(counts.get(c)||0)+1)
  }
  return {pixels,ticks}
 })
 const table=palette(counts)
 let prev=null,updates=[]
 for(let {pixels,ticks} of scene){
  const indexed=Buffer.alloc(pixels.length)
  for(let i=0;i<pixels.length;i++)indexed[i]=counts.get(pixels[i])
  const rect=difference(indexed,prev)
  if(rect)updates.push({rect,ticks})
  else updates.at(-1).ticks+=ticks
  prev=indexed
 }
 for(const {rect:[x,y,w,h,pixels],ticks} of updates){
  const delay=Math.round((time+ticks)*100/60)-Math.round(time*100/60)
  time+=ticks
  bytes(0x21,0xf9,4,4);word(delay);bytes(0,0,0x2c);word(x);word(y);word(w);word(h);bytes(0x87)
  chunks.push(table);compress(pixels);written++
 }
}
if(!written)throw Error('Re-export the nine clips in Godot with --reel')
bytes(0x3b)
fs.writeFileSync(path.join(__dirname,'Idle.gif'),Buffer.concat(chunks))
console.log(written,'frames',time/60,'s')
