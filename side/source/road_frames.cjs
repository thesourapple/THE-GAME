// Standalone pixel artwork compiler. Run after layout_frames.gd.
// There are no runtime layers. Every entry in the book is a complete drawing.
// All coordinates are native pixels relative to the standing line, y down.
'use strict'
const fs = require('node:fs'), path = require('node:path'), zlib = require('node:zlib')
const root = path.join(__dirname,'../..'), target = path.join(root,'side/actors/frames')
const data = JSON.parse(fs.readFileSync(path.join(root,'.godot/road_contacts.json')))
fs.mkdirSync(target,{recursive:true})
// A turn from the left is reflected by Godot. Counter-reflect its grips
// here so the last contact before the back view stays on the same rung.
for (let side of [0,1])
  data.hero['pivotLeft'+side]=data.hero['pivot'+side].map(f=>({...f,left:true}))
const {sin,cos,round,min,max,abs,hypot,atan2,PI} = Math
const add=([x,y],a,b)=>[x+a,y+b], mix=(a,b,t)=>a+(b-a)*t
const tween=(a,b,t)=>a.map((x,i)=>mix(x,b[i],t)), snap=p=>p.map(round)
const tint=hex=>parseInt('ff'+hex.slice(4)+hex.slice(2,4)+hex.slice(0,2),16)
const tones=s=>s.split(' ').map(tint)
const [hair,edge,skin,skin2,skin3,hood,deep,coat,lit,zip,jean,dark,blue,boot,sole,flap,hide,pocket,strap]=
  tones('432d2c 693f30 ffcd97 d98d63 a96046 172331 173141 20495e 326477 f8dfb2 2a354c 1b2338 41516a 493334 211f2a bd7533 905126 61372a e09b48')
const palettes=[
  {shirt:coat,rim:lit,side:deep,hem:hood,face:skin,arm:skin2,shade:skin3,jean,dark,blue,boot},
  tones('bb542e e58b42 87372b 5e2c29 b2ae75 87865a 616547 4c3942 302937 74504a 352832'),
  tones('aa906e d2b68b 796350 523e3a b1b894 86876a 62604d 413947 282635 524955 392832'),
  tones('893449 c85754 5b263e 391d32 beab78 9e895e 766045 304055 202c44 49586a 312731')
].map((v,i)=>i?Object.fromEntries(Object.keys(vocab()).map((k,j)=>[k,v[j]])):v)
function vocab(){return {shirt:0,rim:0,side:0,hem:0,face:0,arm:0,shade:0,jean:0,dark:0,blue:0,boot:0}}
for(let aim=1;aim<=27;aim++)
  data.hero['raise'+aim]=[.33,.68].map(draw=>({...data.hero['idle'+aim][0],draw}))
const names=['hero','walker','limper','runner']
const W=112,H=88,X=52,Y=72
let ink, pixels, person
function begin(id){
  person=id; ink=palettes[id]; pixels=new Uint32Array(W*H)
}
function dot(x,y,c){
  x=round(x)+X; y=round(y)+Y
  if(x<1||y<1||x>=W-1||y>=H-1) throw Error('Out of cell '+x+','+y)
  pixels[y*W+x]=c
}
function box(x,y,w,h,c){
  for(let j=0;j<h;j++)for(let i=0;i<w;i++)dot(x+i,y+j,c)
}
// Scan the silhouette on pixel centres, with a fixed half-open fill rule.
function poly(color,...p){
  const ys=p.map(q=>q[1])
  for(let y=Math.ceil(min(...ys));y<max(...ys);y++){
    let xs=[]
    for(let i=0;i<p.length;i++){
      const [a,b]=p[i],[c,d]=p[(i+1)%p.length]
      if((b<=y&&d>y)||(d<=y&&b>y))xs.push(a+(c-a)*(y-b)/(d-b))
    }
    xs.sort((a,b)=>a-b)
    for(let k=0;k+1<xs.length;k+=2)for(let x=Math.ceil(xs[k]);x<xs[k+1];x++)dot(x,y,color)
  }
}
function line(a,b,w,c,end=w){
  const [x,y]=a, dx=b[0]-x,dy=b[1]-y, l=dx*dx+dy*dy||1
  const m=max(w,end)*0.5
  for(let j=Math.floor(min(y,b[1])-m);j<=max(y,b[1])+m;j++)
    for(let i=Math.floor(min(x,b[0])-m);i<=max(x,b[0])+m;i++){
      const t=max(0,min(1,((i-x)*dx+(j-y)*dy)/l))
      if((i-x-t*dx)**2+(j-y-t*dy)**2<=mix(w,end,t)**2/4)dot(i,j,c)
    }
}
function plane(origin,angle=0){
  const u=cos(angle),v=sin(angle)
  const pt=(x,y)=>[origin[0]+x*u-y*v,origin[1]+x*v+y*u]
  return (color,...xy)=>poly(color,...Array.from({length:xy.length/2},(_,i)=>pt(xy[2*i]-.5,xy[2*i+1]-.5)))
}
// A few chunky areas of color carry all expression at gameplay scale.
// No eyes, lines around the jaw, or isolated highlights on the face.
const front=[
  '..bbbb..',
  '.baabbb.',
  'baaaaabb',
  'aaassssb',
  'aassssss',
  'atssssss',
  '.tssssst',
  '..tssst.',
  '...ttt..'
]
const quarter=[
  '...bbb..',
  '.bbbbbb.',
  'baaaaabb',
  'aaaaassb',
  'aaaassss',
  'atasssss',
  '.atsssss',
  '..ttsss.',
  '...ttss.'
]
const back=[
  '..bbbb..',
  '.bbbbbb.',
  'baaaaaab',
  'aaaaaaaa',
  'aaaaaaaa',
  'taaaaaat',
  '.aaaaaa.',
  '..aaaa..',
  '..tttt..'
]
const away=[
  '..bbbb..',
  '.bbbbbb.',
  'baaaaaab',
  'aaaaaaaa',
  'aaaaaaas',
  'aaaaatss',
  '.aaaats.',
  '..aaatt.',
  '..tttt..'
]
const sickHeads=[null,[
  '.aa..aa..',
  '.aaaaaab.',
  'aaaaaaaab',
  'aaaaasaaa',
  'aabsssss.',
  '.atssttss',
  '..tstssst',
  '...tssaa.',
  '....tsts.'
],[
  '...ssss..',
  '..ssssss.',
  '.tttsssss',
  'attssssss',
  'attssttts',
  '.ttsstss.',
  '..ttstta.',
  '...ttsss.'
],[
  '..aa..aa..',
  '.aaaaaab..',
  'aaaaaaaaa.',
  'aaabaaaas.',
  '.aassssss.',
  '.aassttts.',
  'a.atsssts.',
  '...tttaa..',
  '....tsss..'
]]
// Resting infected look out across the path. A broken jaw and a single
// plane in the shadow under the brow read even without drawn eyes.
const sickRest=[null,[
  '..aa..aa.',
  '.aaaaaaab',
  'aaaaaassa',
  'aaassssss',
  'attssttts',
  '.ttssssss',
  '..tsaaas.',
  '..tsssts.',
  '...tttt..'
],[
  '..sssss..',
  '.tssssss.',
  'atsssssss',
  'attstttts',
  'attsstsss',
  '.ttssaas.',
  '..tssass.',
  '...ttss..'
],[
  '..aa..aa.',
  '.aaaaaab.',
  'aaaaaaaas',
  'aaassssss',
  'aattsttts',
  '.atsstsss',
  'a.tsaaas.',
  '..ttstas.',
  '...ttss..'
]]
function head(p,type=quarter,angle=0){
  let c=person?{a:sole,b:ink.hem,s:ink.face,t:ink.arm}:{a:hair,b:edge,s:skin,t:skin2}
  const [x,y]=snap(p),cx=Math.floor(type[0].length/2),cy=Math.floor(type.length/2)
  const u=cos(angle),v=sin(angle)
  for(let j=-7;j<8;j++)for(let i=-7;i<8;i++){
    let k=type[cy+round(j*u-i*v)]?.[cx+round(i*u+j*v)]
    if(c[k])dot(x+i,y+j,c[k])
  }
}
function leg(segment,shadow=false,rest=false){
  let [a,b,c,turn]=segment
  let base=shadow?ink.dark:ink.jean
  if(rest){
    a=add(a,c[0]>0?2:-2,0)
    b=[mix(a[0],c[0],0.67)+(c[0]>0?0.5:0.2),b[1]]
  }
  line(a,b,5.8,base,4.45)
  line(b,add(c,0,-0.8),4.65,base,3.35)
  if(!shadow){
    const facing=atan2(c[1]-b[1],c[0]-b[0])-PI/2
    const cuff=plane(b,facing)
    cuff(ink.blue, 0,-1, 2,-2, 2,2, 1,4, 0,1)
    line(tween(a,b,.25),tween(a,b,.76),2.5,base,2)
  }
  // Tuck the toe back on the unloaded foot. Plant flat on ground contact.
  if(c[1]>-3.1){turn=0;c=[c[0],-2]}
  if(rest&&shadow){turn=0;c=add(c,-.5,0)}
  const shoe=plane(snap(c),turn)
  const tip=rest&&shadow?3:5, heel=rest&&shadow?-4:-2
  shoe(shadow&&!rest?sole:ink.boot,heel,0,-2,-1,-2,-2,2,-2,2,-1,tip,0,tip,2,heel,2)
  shoe(sole,heel,1,tip,1,tip,2,heel,2)
}
function arm(a,b,c,far=false,armored=false){
  let sleeve=far?ink.side:ink.shirt, skinTone=far?ink.arm:ink.face
  if(person===3)sleeve=far?ink.hem:ink.shirt
  const end=tween(b,c,person===2?0.45:0.12)
  line(b,c,3.7,skinTone,2.65)
  line(a,b,5.45,sleeve,4.2)
  line(tween(a,b,.79),end,5.2,far?ink.hem:ink.side,4.55)
  if(!far&&person!==3)line(a,tween(a,b,.32),3.7,ink.shirt,3.2)
  let [x,y]=snap(c)
  if(!person){
    if(!far)box(x-1,y-2,3,1,skin2)
    box(x-1,y-1,3,armored?3:4,skinTone)
    if(!armored)dot(x+1,y+2,ink.arm)
  }else{
    box(x-1,y-1,3,3,skinTone)
    if(x>b[0]+2){
      box(x+1,y-1,2,1,skinTone);dot(x+3,y,skinTone)
      dot(x+1,y+1,ink.arm)
    }else box(x-1,y+1,2,2,ink.arm)
  }
}
function pack(origin,angle=0){
  const brush=plane(snap(origin),angle)
  brush(pocket,-5,-5,-3,-7,3,-7,5,-5,5,7,3,9,-4,9,-6,7,-6,-3)
  brush(hide,-5,-4,-3,-7,3,-7,5,-4,4,7,1,8,-4,7,-5,5)
  brush(pocket,-6,-5,4,-6,4,-1,1,0,-6,-1)
  brush(flap,-6,-6,-3,-8,3,-8,5,-6,4,-3,1,-2,-6,-3)
  brush(strap,-5,-6,-3,-8,2,-8,0,-7,-3,-7)
  brush(pocket,-6,2,-1,2,-1,7,-5,7,-6,6)
  brush(flap,-6,2,0,2,-1,3,-6,3)
}
function weapon(grip,ang,blade){
  const pen=plane(snap(grip),ang)
  if(blade){
    pen(sole,-2,-1,6,-1,6,1,-2,1)
    pen(blue,4,-2,6,-2,6,3,4,3)
    pen(tint('cae3dc'),6,-1,15,-1,11,1,6,1)
    pen(tint('849c9a'),6,0,12,0,10,1,6,1)
  }else{
    pen(sole,-2,-4,9,-4,9,-2,3,-1,2,0,1,3,-2,3,-1,-1,-2,-1)
    pen(tint('536777'),-1,-4,8,-4,8,-3,-1,-3)
    pen(tint('91a4a7'),4,-4,8,-4,8,-3,4,-3)
  }
}

// The shoulders open towards the viewer at rest. In motion the far side
// recedes and the pack becomes visible past the left edge of the coat.
function survivor(k,f){
  const relaxed=/^(idle|turn|stun)/.test(k)&&!f.gun
  const aiming=f.gun||f.blade, resting=relaxed||k.startsWith('idle')||k.startsWith('raise')
  const gait=/^(walk|run)/.test(k), low=/^(low|sneak|collect|duck)/.test(k)
  const folded=/^(roll|dead)/.test(k)
  let [far,near]=f.arm.map(a=>a.map(p=>[...p]))
  let h=f.h, c=f.c, n=f.n
  const facing=f.yaw??1
  if(relaxed){
    c=add(c,-1,0);n=add(n,-1.5,0)
    far=[add(c,4,0),[7,c[1]+8],[8,c[1]+16]]
    near=[add(c,-5,0),[-7,c[1]+8],[-7,c[1]+16]]
  }else{
    far[0]=add(c,2.6,0)
    near[0]=add(c,-2.3,0)
    if(gait&&!aiming){
      const sway=cos(f.u*PI*2)
      far[1][0]+=1;near[1][0]-=1
      if(k.startsWith('walk')){
        far[2][0]-=1;near[2][0]-=1.5
        near[1][0]-=1.3*sway
      }
    }
  }
  const a=atan2(c[0]-h[0],h[1]-c[1])
  const pn=plane(snap(c),a), length=round(hypot(h[0]-c[0],h[1]-c[1]))
  const turn=relaxed?facing:1
  const heft=relaxed?6:5
  leg(f.leg[0],true,resting)
  leg(f.leg[1],false,resting)
  if(k.startsWith('raise')){
    far[1]=tween(add(c,7,8),far[1],f.draw)
    far[2]=tween(add(c,8,16),far[2],f.draw)
  }
  arm(...far,true,aiming)
  let bag=add(tween(c,h,.42),-7.8*cos(a),-7.8*sin(a))
  if(relaxed)bag=[-5.5*turn,c[1]+5]
  if(k.startsWith('raise'))bag=tween([-5.5,c[1]+5],bag,f.draw)
  if(low)bag=add(bag,1,-1)
  pack(bag,a*.92)
  // Extended hem, deep inset on the pack side and a hint of undershirt.
  pn(hood,-heft,-1,-3,-3,4,-3,heft,0,heft,length+2,-heft,length+2)
  pn(zip,0,length+1,4,length+1,4,length+2,0,length+2)
  pn(deep,-heft,-1,-3,-3,4,-2,heft+1,4,heft,length-2,heft+1,length+1,-heft,length+1)
  pn(coat,-heft,0,2,-2,heft,0,heft,9,heft-1,length,0,length+1,-heft+2,length+1,-heft+1,6)
  pn(lit,-4,0,1,-1,heft,1,heft,3,3,3,1,2,-3,2)
  pn(deep,-heft+1,length-4,-1,length-2,heft-1,length-3,2,length-1,-heft+2,length)
  if(relaxed){
    pn(hide,5,-1,6,0,6,7,5,10,4,7)
    pn(flap,4,-1,6,-1,6,4,5,5)
  }
  const neck=add(n,0,2)
  line(c,neck,4.3,skin3)
  pn(hood,-5,-1,-5,-4,-2,-4,1,-3,4,-2,4,1,2,2,-2,1)
  pn(deep,-5,-3,-3,-4,1,-3,3,-1,0,0,-4,-1)
  if(!folded){
    const pull=relaxed?1:3
    pn(zip,pull,1,pull+1,1,pull+1,4,pull,4)
  }
  let tilt=folded?f.tilt:0
  head(add(n,0,folded?0:-1.35),turn<0.55?front:quarter,tilt)
  if(relaxed&&f.carry){
    near[1]=add(c,-6,8)
    near[2]=add(c,1,13)
  }
  if(!relaxed&&f.carry&&gait){
    near[2]=add(near[2],0,-1)
  }
  let weaponAngle=f.angle
  if(k.startsWith('raise')){
    const t=f.draw
    near[0]=tween(add(c,-5,0),near[0],t)
    near[1]=tween(add(c,-6,8),near[1],t)
    near[2]=tween(add(c,1,13),near[2],t)
    weaponAngle=mix(.77,f.angle,t)
  }
  if(aiming)weapon(near[2],weaponAngle,f.blade)
  if(f.carry)weapon(near[2],relaxed ? .77 : 1.16,false)
  arm(...near,false,aiming||f.carry)
  if(folded&&abs(a)>1.8)return
  // Band of the near strap crosses the shoulder even when the arms move.
  if(relaxed){
    pn(pocket,-6,-2,-4,-2,-2,2,-3,10,-4,11,-4,3)
    pn(flap,-6,-2,-4,-2,-3,1,-3,9,-4,8,-4,2,-6,0)
    pn(strap,-6,-2,-4,-2,-3,1,-4,1)
  }else{
    pn(pocket,-6,-1,-3,-2,0,-1,1,3,-1,8,-5,10,-6,9,-2,6,-1,2,-3,0)
    pn(flap,-6,-2,-2,-2,0,0,0,4,-1,7,-5,9,-5,8,-2,6,-1,2,-3,0,-6,0)
    if(aiming)line(near[0],tween(near[0],near[1],.62),4.95,coat,4.2)
  }
}
function infected(k,f){
  const idle=k==='idle'
  const down=/^(fall|fold|prone|dead)/.test(k)
  const lurch=k==='walk' ? .5+.5*cos(f.u*PI*2) : 0
  let [far,near]=f.arm.map(a=>a.map(p=>[...p]))
  let {c,h,n}=f
  if(idle){
    // Show both shoulders, keeping the cranium within the head hit area.
    c=add(c,-1.8,-.4)
    n=add(n,-2.45,0)
  }
  const a=atan2(c[0]-h[0],h[1]-c[1])
  const len=round(hypot(c[0]-h[0],c[1]-h[1]))
  const pt=plane(snap(c),a)
  if(!down){
    far[0]=add(c,3,1)
    near[0]=add(c,-4,-1)
    if(k==='walk'||idle){
      near[1]=add(near[1],-3.8-lurch,-1)
      near[2]=add(near[2],-4-lurch,0)
      far[1]=add(far[1],1,1)
      if(idle){
        near[0]=add(c,-5,-1)
        far[0]=add(c,5,1)
        near[1]=add(c,-7.8,6.4)
        near[2]=add(c,-7.3+(person===3?4:1),person===3?11:15)
        if(person===1){
          far[1]=add(c,9,6.8)
          far[2]=add(far[2],0,2)
        }else if(person===2){
          far[1]=add(c,6,8)
          far[2]=add(far[2],1,1)
        }else{
          far[1]=add(c,6,7.4)
          far[2]=add(far[2],3,-3)
        }
      }
    }
  }
  leg(f.leg[0],true,idle)
  leg(f.leg[1],false,idle)
  arm(...far,true)
  const w=(person===3?4:6)+(idle?1:0)
  pt(ink.side,-w,0,-w+2,-3,2,-3,w,0,w-1,len+1,1,len+3,-2,len+2,-w,len+3)
  pt(ink.shirt,-w,1,-w+1,-2,1,-3,w,0,w-1,6,w-2,len+1,2,len,0,len+2,-w+1,len)
  pt(ink.rim,-w,0,-w+1,-2,1,-3,4,-1,0,-1,-4,1)
  if(person===1){
    pt(ink.rim,-5,6,4,6,4,8,2,8,1,7,-5,8)
    pt(ink.hem,0,9,3,8,4,12,3,len+2,2,11,0,12)
  }else if(person===2){
    pt(ink.rim,-2,-2,4,-1,1,3,-3,0)
    pt(sole,1,0,3,1,2,4,1,5)
    const end=add(c,down?8*sin(-a)+2:3+2*lurch,down?8*cos(a):12)
    line(add(c,1,3),end,1.6,sole,2.7)
  }else{
    pt(ink.hem,-4,9,3,10,3,len+2,2,len,-4,len+3)
  }
  line(add(c,0,0),n,4.5,ink.arm)
  head(n,idle?sickRest[person]:sickHeads[person],down?f.tilt:Math.max(0,f.tilt-.55)*.67)
  arm(...near)
  if(person===1)line(tween(near[0],near[1],.52),tween(near[0],near[1],.68),4.6,ink.rim)
}

// Hand-keyed rear view. All landings use a 51px figure, 25px hips,
// shoulder-height grip, and the same high collar as the front view.
function climb(k,f){
  const turning=f.turn!==undefined,t=turning?f.turn:1
  if(t===0)return survivor('idle-1',data.hero['idle-1'][0])
  const rise=f.rise
  let [left,right]=f.contacts||data.hero.climb[rise].contacts
  if(f.left){
    const reflect=pair=>pair.map(([x,y])=>[-x,y])
    const mirrored=reflect(right)
    right=reflect(left)
    left=mirrored
  }
  const sway=turning?0:round(.94*sin(rise*PI/6))
  const shift=round((1-t)*2)
  const hip=[sway,-25], chest=[sway,-39]
  const point=(a,b,start,end)=>tween(a,b,min(1,max(0,(t-start)/(end-start))))
  const kLeft=point([-5,0],left[1],.48,1), kRight=point([4,0],right[1],.2,.7)
  const grips=[point([-7,-22],left[0],.44,1),point([8,-22],right[0],.15,.77)]
  for(let i=0;i<2;i++){
    let s=2*i-1
    let [x,y]=snap(i?kRight:kLeft)
    let high=max(0,-y)
    let knee=[x+s*min(3,high*.5),-13-high*.62]
    let shin=[x,y-3]
    let shade=i===0&&t<.5?dark:jean
    line(add(hip,s*2,0),knee,5.7,shade,4.6)
    line(knee,shin,4.5,shade,3.6)
    if(high>2)line(knee,tween(knee,shin,.42),3.7,dark,3.4)
    box(x-2,y-4,4,4,boot)
    box(x-2,y-1,4+(t<.46?2:0),1,sole)
    if(high>3)box(x-2,y-3,4,2,sole)
    let shoulder=add(chest,5*s+shift,0), hand=snap(grips[i])
    const reach=max(0,min(1,(-hand[1]-21)/21))
    let elbow=tween(shoulder,hand,.49)
    const lift=max(0,-hand[1]-40)
    elbow=add(elbow,s*(1.5+3.5*reach-min(3,lift*.22)),3*reach)
    arm(shoulder,elbow,hand,i===1&&t<.7,true)
  }
  const x=chest[0]
  const body=plane([x,-39])
  body(hood,-6,0,-4,-2,4,-2,6,0,6,16,-6,16)
  body(coat,-6,0,5,-1,6,2,5,10,6,15,-6,15,-5,7)
  body(deep,-5,6,4,3,4,12,0,14,-5,12)
  if(t<.4)body(zip,4,0,5,0,5,3,4,3)
  head([x+shift,-46],t<.37?quarter:t<.7?away:back)
  body(hood,-5,-2,-3,-4,4,-3,6,-1,4,2,-3,2)
  body(deep,-4,-3,1,-3,4,-1,-1,0)
  if(t<.49){
    pack([-7,-33],0)
    body(flap,-5,-1,-2,-2,0,0,0,5,-3,9,-2,4,-2,0,-5,1)
  }else{
    const packX=x-round((1-t)*8)
    for(let sign of [-1,1]){
      line([x+sign*4,-40],[packX+sign*4,-35],2.85,hide)
      line([x+sign*4,-40],[packX+sign*4,-36],1.7,strap)
    }
    const p=plane([packX,-32])
    p(pocket,-6,-4,-4,-7,4,-7,6,-5,6,6,4,8,-4,8,-6,6)
    p(hide,-5,-5,5,-5,5,6,3,7,-3,7,-5,6)
    p(flap,-5,-4,4,-4,4,5,-2,6,-5,5)
    p(pocket,-6,-4,6,-4,6,-1,4,0,-4,0,-6,-1)
    p(flap,-6,-5,-4,-7,4,-7,6,-5,6,-2,3,-1,-4,-1,-6,-2)
    p(strap,-5,-6,-4,-7,3,-7,1,-6)
    p(pocket,-3,1,4,1,4,5,2,6,-3,6)
    p(hide,-3,1,3,1,3,2,-3,2)
    box(packX,-34,1,3,pocket)
  }
}
function render(id,key,f){
  begin(id)
  if(f.rise!==undefined)climb(key,f)
  else if(id)infected(key,f)
  else survivor(key,f)
  // Never let a sole, rolling pack or a fallen wrist leak into the floor.
  if(f.rise===undefined)pixels.fill(0,Y*W)
  let x=W,y=H,w=0,h=0
  for(let i=0;i<pixels.length;i++)if(pixels[i]){
    const a=i%W,b=Math.floor(i/W)
    x=min(a,x);y=min(b,y);w=max(w,a+1);h=max(h,b+1)
  }
  if(w<=x||h<=y)throw Error('empty drawing '+key)
  let buf=new Uint32Array((w-x)*(h-y))
  for(let j=y;j<h;j++)buf.set(pixels.slice(j*W+x,j*W+w),(j-y)*(w-x))
  return {buf,x:x-X,y:y-Y,w:w-x,h:h-y}
}
// Encode exact RGBA pixels. Keep the color of the transparent gutter out
// of each region and the entry points independent of the shelf packing.
function u32(i){let bytes=Buffer.alloc(4);bytes.writeUInt32BE(i);return bytes}
function chunk(tag,bytes){
  const data=Buffer.concat([Buffer.from(tag),bytes])
  return Buffer.concat([u32(bytes.length),data,u32(zlib.crc32(data))])
}
function png(file,buf,w,h){
  const row=w*4, data=Buffer.alloc((row+1)*h), rgba=Buffer.from(buf.buffer)
  for(let i=0;i<h;i++)rgba.copy(data,i*(row+1)+1,i*row,(i+1)*row)
  fs.writeFileSync(file,Buffer.concat([Buffer.from('89504e470d0a1a0a','hex'),
    chunk('IHDR',Buffer.concat([u32(w),u32(h),Buffer.from([8,6,0,0,0])])),
    chunk('IDAT',zlib.deflateSync(data,{level:9})),chunk('IEND',Buffer.alloc(0))]))
}
function atlas(name,id){
  const frames=[],clips={},width=id?1024:2048
  let x=1,y=1,rowH=0
  for(const [key,seq] of Object.entries(data[name])){
    clips[key]=[]
    for(let f of seq){
      const pic=render(id,key,f)
      if(x+pic.w+1>width){x=1;y+=rowH+2;rowH=0}
      frames.push({...pic,ax:x,ay:y})
      clips[key].push([x,y,pic.w,pic.h,pic.x,pic.y])
      rowH=max(pic.h,rowH)
      x+=pic.w+2
    }
  }
  const height=y+rowH+1
  if(height>4096)throw Error('atlas too tall')
  const buf=new Uint32Array(width*height)
  for(const p of frames)for(let j=0;j<p.h;j++)
    buf.set(p.buf.subarray(j*p.w,(j+1)*p.w),(p.ay+j)*width+p.ax)
  png(path.join(target,name+'.png'),buf,width,height)
  console.log(name,frames.length,width,height)
  return clips
}
function contact(rows,file,scale=4){
  const width=Math.max(...rows.map(r=>r.length))*60*scale,height=rows.length*64*scale
  const pixels=new Uint32Array(width*height).fill(tint('89969a'))
  for(const [j,slots] of rows.entries())for(const [i,[id,k,index=0]] of slots.entries()){
    let pic=render(id,k,data[names[id]][k][index])
    for(let y=0;y<pic.h*scale;y++)for(let x=0;x<pic.w*scale;x++){
      const c=pic.buf[Math.floor(y/scale)*pic.w+Math.floor(x/scale)]
      if(c)pixels[(y+(60+64*j+pic.y)*scale)*width+(60*i+24+pic.x)*scale+x]=c
    }
  }
  png(file,pixels,width,height)
}
// A cropped seated pose through the glass, plus one complete rider.
function driving(){
  function panel(name,x,y,w,h){
    const crop=new Uint32Array(w*h)
    for(let j=0;j<h;j++){
      let first=(Y+j+y)*W+X+x
      crop.set(pixels.subarray(first,first+w),j*w)
    }
    png(path.join(target,name+'.png'),crop,w,h)
  }
  begin(0)
  poly(deep,[-7,12],[-7,7],[-4,4],[2,5],[5,10],[2,12])
  poly(coat,[-4,5],[2,5],[4,11],[-4,11])
  line([-2,6],[6,9],4,lit,3.5)
  line([6,9],[14,6],3,skin2,2.3)
  line([-6,4],[-2,5],3,hood)
  head([0,0])
  panel('driver',-7,-4,23,15)
  begin(0)
  // The seat, footrest and throttle match the motorcycle in district_road.
  line([-9,-17],[1,-11],6,dark)
  line([1,-11],[-6,-2],5,dark,4)
  line([-8,-17],[2,-12],6,jean,5)
  line([2,-12],[-6,-3],5,blue,4)
  box(-9,-4,5,4,boot)
  box(-9,-2,8,2,sole)
  arm([3,-31],[8,-24],[12,-26],true,true)
  pack([-11,-30],0.37)
  poly(deep,[-14,-18],[-5,-34],[3,-35],[6,-31],[-3,-15],[-10,-14])
  poly(coat,[-13,-20],[-4,-34],[3,-34],[4,-31],[-4,-16],[-10,-16])
  poly(hood,[-6,-33],[-6,-37],[2,-35],[4,-31],[-3,-30])
  line([1,-33],[4,-36],4,skin3)
  head([4,-39])
  arm([0,-32],[3,-24],[12,-26],false,true)
  poly(flap,[-7,-33],[-3,-34],[0,-32],[-2,-23],[-9,-22],[-4,-25],[-2,-32])
  panel('rider',-22,-46,40,48)
}
if(process.argv.includes('--proof')){
  const hero=(k,i=0)=>[0,k,i]
  contact([[hero('idle-1'),hero('idle0'),hero('walk-1',1),hero('run-1',9),hero('low-1'),hero('idle14')],
     [hero('pivot0',2),hero('pivot0',4),hero('climb'),hero('climb',3),hero('climb',7),hero('climb',58)],
     ...[1,2,3].map(id=>[[id,'idle'],[id,'walk',1],[id,'walk',15],[id,'strike',6],[id,'strike',12],[id,'fall-1_0',19]])],
     path.join(root,'.godot/road_proof.png'))
}else{
  const index={}
  names.forEach((name,id)=>index[name]=atlas(name,id))
  driving()
  fs.writeFileSync(path.join(target,'clips.json'),JSON.stringify(index).replaceAll(']],"',']],\n"')+'\n')
}
