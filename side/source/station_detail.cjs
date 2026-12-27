'use strict'
// Native art grid for the highway. Run with Node from any directory.
// Atlas coordinates are in pixels. Godot projects the meshes, not the artwork.
const fs=require('node:fs'),path=require('node:path')
const {indexed}=require('./survivor/sheet.cjs')
let W=256,H=256,data=Buffer.alloc((W+1)*H)
const palette=['000000']
let ox=0,oy=0
function origin(x,y){ox=x;oy=y}
function rect(x,y,w,h,color){
 if(!palette.includes(color))palette.push(color)
 const n=palette.indexOf(color)
 if(x+ox<0||y+oy<0||x+ox+w>W||y+oy+h>H)throw Error([ox,oy,x,y,w,h].join())
 for(let j=y;j<y+h;j++)data.fill(n,(oy+j)*(W+1)+1+ox+x,(oy+j)*(W+1)+1+ox+x+w)
}
function line(x,y,X,Y,c,size=1){
 const steps=Math.max(Math.abs(X-x),Math.abs(Y-y),1)
 for(let i=0;i<=steps;i++)rect(Math.round(x+(X-x)*i/steps),Math.round(y+(Y-y)*i/steps),size,size,c)
}
function stroke(points,c,size=1){
 for(let i=1;i<points.length;i++)line(...points[i-1],...points[i],c,size)
}
function oval(x,y,w,h,c){
 for(let j=-h;j<=h;j++){
  const u=Math.round(w*Math.sqrt(1-j*j/(h*h)))
  rect(x-u,y+j,u*2+1,1,c)
 }
}
const ink='131c27',deep='222937',steel='52616b',lit='9caca6',sun='ffe0a3',rust='813f30',chip='553933',red='b35434',orange='df8245'
function digits(value,x,y,c){
 const font=['111101101101111','010110010010111','111001111100111','111001111001111','101101111001001','111100111001111','111100111101111','111001001001001','111101111101111','111101111001111']
 Object.assign(font,{E:'111100110100111',R:'110101110101101',O:'111101101101111'})
 for(const v of value){
  for(let i=0;i<15;i++)if(font[v][i]==='1')rect(x+i%3,y+Math.floor(i/3),1,1,c)
  x+=4
 }
}
// Two cast enamel units. A long U of rubber, a clipped nozzle and silver spout.
function pump(left){
 const flip=x=>left?79-x:x
 const box=(x,y,w,h,c)=>rect(left?80-x-w:x,y,w,h,c)
 const hose=[[58,13],[66,16],[72,24],[74,35],[74,56],[72,65],[68,69],[64,68],[61,62],[61,40],[64,34]].map(([x,y])=>[flip(x)-2,y-2])
 stroke(hose,'101722',5);stroke(hose.map(([x,y])=>[x+1,y+1]),'293141',2)
 box(59,20,4,19,ink);box(59,21,3,12,'495054')
 stroke([[57,18],[62,19],[67,25]].map(([x,y])=>[flip(x)-1,y]),'a3b1ab',2)
 box(63,24,6,11,ink);box(64,24,4,8,'256060');box(64,24,4,2,'6b9584')
 box(64,33,2,5,steel);box(62,28,2,4,'c2a881')
 rect(15,3,50,73,ink);rect(17,1,46,76,deep);rect(19,0,42,2,'b78357')
 rect(17,3,46,71,rust);rect(18,2,42,71,red)
 rect(18,2,43,4,orange);rect(20,1,38,1,sun);rect(17,4,1,61,'f4b567')
 rect(60,5,2,65,'763c33');rect(18,6,42,1,'98402c')
 rect(20,9,39,31,chip);rect(20,8,39,30,'d3b27c');rect(21,9,37,28,'b7af93')
 rect(20,8,38,1,sun);rect(22,11,34,17,'525d59');rect(23,12,32,15,ink)
 rect(24,13,30,12,'243942');rect(25,14,28,9,'192a33')
 if(!left){digits('0800',34,16,'94b9a3');rect(45,21,1,1,'b2c4ac')}
 rect(25,15,5,1,'668886');rect(26,18,3,1,'608184');rect(28,24,22,1,'546d71')
 line(25,20,31,14,'41565b');line(25,21,32,14,'32454b')
 if(left){
  rect(28,15,21,7,ink);digits('ERROR',29,16,'ff925e')
  stroke([[53,13],[51,16],[52,19],[50,21]],steel)
 }else stroke([[54,13],[51,17],[52,20],[48,24]],'687876')
 for(let i=0;i<3;i++){
  const x=23+i*11
  rect(x,29,10,7,'6a5c50');rect(x,29,9,6,['31555a','3d4148','904432'][i])
  rect(x+2,31,5,1,'d5c098');rect(x+2,32,3,1,'91826d')
 }
 rect(20,39,38,2,'913c29');rect(20,41,38,1,orange)
 rect(21,43,37,27,'773f36');rect(22,44,35,25,'c2653e');rect(23,45,33,23,red)
 rect(23,45,1,19,'d57845');rect(22,44,31,1,'ed9352')
 for(let i=0;i<4;i++){rect(40,48+i*3,13,1,'733b34');rect(40,49+i*3,12,1,'d67845')}
 rect(26,48,10,13,rust);rect(26,47,10,12,'d4b27b');rect(27,48,8,3,'98442d')
 rect(28,53,6,1,'60524b');rect(28,55,4,1,'60524b');rect(31,58,5,1,red)
 rect(49,62,5,2,chip);rect(50,62,3,1,lit)
 for(const [x,y,w] of [[18,7,3],[54,3,4],[20,32,1],[25,41,6],[42,43,3],[55,59,4],[52,60,3],[23,62,4],[21,63,2],[18,68,6],[45,68,8],[39,69,5],[54,70,6]]){
  rect(x,y,w,1,chip);rect(x,y+1,Math.max(1,w-2),1,'d9985a')
 }
 for(const x of [22,55])for(const y of [10,36,46,66])rect(x,y,1,1,chip)
 if(left){
  // Torn-off inspection cover. The two manifolds emerge from shadow.
  rect(22,44,35,25,ink);rect(23,45,33,21,'0e1620')
  rect(22,44,1,21,steel);rect(56,45,1,22,lit);rect(23,68,34,1,steel)
  for(const x of [26,44]){
   rect(x+3,45,5,21,'394850');rect(x+4,45,1,20,lit)
   rect(x,48,11,7,deep);rect(x+1,48,8,5,steel);rect(x+1,48,7,1,lit)
   rect(x+2,49,2,3,'b6a08a');rect(x+6,49,2,3,ink)
   rect(x,54,10,2,'867359');rect(x+1,54,8,1,'d3b27c')
  }
  rect(24,57,31,3,'394850');rect(24,57,31,1,lit)
  rect(26,58,6,8,steel);rect(27,59,4,6,'b7af93');rect(27,59,1,4,sun)
  stroke([[46,51],[42,53],[42,61],[39,63],[38,68]],rust,3)
  stroke([[46,51],[42,53],[42,61],[39,63],[38,67]],orange)
  stroke([[35,45],[36,52],[33,59],[35,66],[34,70]],ink,2)
  stroke([[35,45],[36,52],[33,59],[35,66],[34,70]],red);rect(34,70,1,2,sun)
  // The remaining strip hangs from a single fastener.
  for(let i=0;i<15;i++){
   const x=46+i,y=60+Math.floor(i/3)
   rect(x,y,1,10,chip);rect(x,y,1,8,red);rect(x,y,1,1,'d9985a')
   if(i>2&&i<13)for(let j of [3,5])rect(x,y+j,1,1,chip)
  }
  rect(47,61,2,1,lit)
 }
 rect(17,72,46,3,'633831');rect(15,75,50,2,ink)
 rect(9,77,62,7,deep);rect(10,77,58,4,'685853');rect(11,77,55,1,'b6a08a')
 rect(14,79,6,1,'967660');rect(47,78,17,1,'524442');rect(8,83,65,2,ink)
}
origin(0,0);pump(false);origin(80,0);pump(true)
// Galvanized electrical enclosure. Raised meter bezel, conduit sockets and fuses.
origin(160,0)
rect(0,0,65,49,ink);rect(1,1,63,46,'4e6067');rect(2,2,59,42,'727b78')
rect(2,2,60,1,'c0b6a1');rect(3,3,1,39,'919993')
rect(5,5,34,34,'394850');rect(6,6,32,32,'65777a');rect(8,9,28,16,deep);rect(10,10,24,12,'253844')
rect(11,12,21,7,ink);digits('14083',12,13,'afc1ac')
rect(11,22,20,1,'91a0a0');rect(9,28,19,7,'bdb591');rect(11,29,14,1,chip);rect(11,31,6,1,chip)
rect(42,5,16,35,'475355');rect(43,6,14,33,'586565')
for(let i=0;i<3;i++){rect(45,8+i*8,10,7,deep);rect(47,9+i*8,6,4,[red,'c49347','384a43'][i]);rect(48,9+i*8,4,1,[sun,'ffd883','73806c'][i])}
rect(47,34,6,2,ink)
for(const x of [4,59])for(const y of [4,41])rect(x,y,2,2,deep)
for(const x of [8,22,37,51])rect(x,45,6,4,'343841')
rect(30,41,14,1,'525553');rect(15,40,7,2,'955337');rect(18,42,2,4,'744232')
// Safety post with a dented collar and scraped reflective bands.
origin(228,0)
rect(2,2,14,46,ink);rect(3,1,11,46,rust);rect(4,0,9,1,sun)
rect(4,2,7,42,'ab5a33');rect(4,2,1,39,'e8964e');rect(11,2,2,42,'864831')
for(const y of [7,17]){rect(3,y,11,5,'b59a72');rect(4,y,7,5,'f5d398');rect(4,y,2,4,sun)}
rect(5,20,4,2,rust);rect(5,22,2,2,chip);rect(3,35,4,2,chip);rect(8,38,5,1,chip)
rect(2,42,14,5,'55433a');rect(0,47,18,3,ink);rect(1,46,16,1,steel)
// Bin on its side. Both rolled bands touch the pavement.
origin(0,90)
oval(42,42,41,3,'1a2329');oval(32,42,29,2,ink)
rect(4,11,50,32,ink)
for(const [y,h,c] of [[12,4,'748581'],[13,1,lit],[16,5,steel],[21,9,'455860'],[30,6,'30414d'],[36,4,'293b45']])rect(5,y,48,h,c)
for(let y of [16,21,27,33,38]){
 rect(6,y,45,1,'263742');rect(7,y+1,44,1,y<28?'748581':'455860')
}
for(let x of [5,12,43]){
 rect(x,10,4,33,ink);rect(x+1,11,2,29,steel);rect(x+1,11,2,9,lit);rect(x+1,12,2,2,'d0c3a2')
 rect(x+1,29,2,10,'30414d')
}
rect(22,20,12,9,'ae966a');rect(23,21,9,2,'905338');rect(23,25,6,1,chip);rect(32,27,2,2,steel)
oval(54,26,11,16,ink);oval(54,26,10,16,'81908c');oval(55,26,9,15,'435460');oval(56,26,8,14,ink)
oval(57,26,6,11,'0e1620');stroke([[46,16],[50,12],[55,11],[59,13]],'d0c3a2')
function paper(x,y){
 rect(x,y,10,4,'866d55');rect(x+1,y-1,6,4,'c4ac7c');rect(x+5,y,4,1,'655747')
 rect(x+2,y-2,3,2,'d3b27c');rect(x+7,y+2,4,1,'b7af93')
}
function can(x,y){
 rect(x,y,7,5,chip);rect(x+1,y,6,4,red);rect(x+1,y,4,1,orange)
 rect(x,y,1,4,lit);rect(x+6,y,1,4,steel);rect(x+3,y+1,2,2,'d3b27c')
}
paper(49,27);can(54,29);paper(52,35);paper(63,39)
stroke([[60,37],[67,35],[72,35]],'23433f',4);line(61,37,69,35,'57817a')
rect(65,36,3,4,'c3aa76');rect(75,36,4,2,'2f5749')
can(80,38);rect(91,42,4,1,'ae966a')
origin(0,136)
oval(10,6,7,1,ink);can(7,1);oval(33,6,9,1,ink);paper(27,3);rect(18,6,3,1,'866d55')
// Short ladder module. Ten pixels per rung, fixed at the lift.
origin(110,90)
for(let i=0;i<15;i++){
 const y=i*10
 rect(4,y+6,36,5,'1f222b');rect(6,y+6,32,3,'746966');rect(7,y+6,30,1,'c3b593')
 rect(10,y+6,6+i%4,1,'fde3aa');rect(10,y+7,23,1,'929591');rect(14,y+8,13,1,'575554')
 rect(12+(i*7)%15,y+6,3+i%5,2,'655041');rect(10+(i*3)%18,y+7,2,1,'a08565')
}
for(const x of [1,35]){
 rect(x,0,8,154,ink);rect(x+1,1,6,151,'78412d');rect(x+2,1,4,149,'b46131')
 rect(x+2,2,1,145,'ffbd64');rect(x+3,2,1,145,'e78a46');rect(x+6,2,1,148,'492c29')
 for(let i=0;i<15;i++){
  const y=6+i*10
  rect(x+3,y,3,3,'4a3932');rect(x+3,y,2,1,'c3aaa0');rect(x+1,y+4,2,1,'995031')
  if((i+x)%4===0){rect(x+2,y+3,3,2,'704131');rect(x+3,y+5,2,2,'4c3b35')}
 }
 rect(x,0,8,3,'57443b');rect(x+1,0,5,1,'b39770')
}
// Transparent overlay on the door's paint. Glass, bevels, chipped stile and kick plate.
// The double-sided partition and the two exterior doors share this master.
origin(160,56)
rect(0,0,55,2,lit);rect(0,1,2,97,lit);rect(53,0,2,99,ink);rect(0,97,55,2,ink)
rect(2,2,51,1,'34444c');rect(52,3,1,94,'28373c')
rect(6,8,43,33,'172429');rect(7,9,41,31,'3d4c52');rect(8,10,39,29,'1b2933')
rect(9,11,37,13,'526064');rect(9,12,37,3,'69736d')
rect(9,26,37,12,'293b44');rect(29,11,1,27,'1a2a30')
for(let i=0;i<10;i++){rect(11+i,21-i,4,1,'7c8980');rect(16+i,21-i,1,1,'a5ac97')}
line(11,35,19,27,'41525a');line(12,35,20,27,'41525a')
stroke([[45,17],[41,20],[42,22],[38,26],[39,29],[35,34]],'a4a894')
stroke([[40,24],[36,22],[34,19]],'86918a')
rect(6,41,43,1,'92a195');rect(6,42,43,1,'34454a')
rect(38,45,8,14,'223239');rect(39,45,6,13,'34444a')
rect(41,54,2,2,lit);rect(41,56,1,1,lit)
rect(24,51,20,2,'253335');rect(24,49,20,3,'bd925f');rect(24,49,19,1,sun)
rect(6,61,43,1,'25363a');rect(6,62,1,17,'293b40');rect(7,62,41,1,'526763')
rect(4,82,47,12,'1e2933');rect(5,83,45,10,'374048');rect(5,83,45,1,'687171')
for(const x of [6,47])for(const y of [84,91])rect(x,y,1,1,'b6ab8c')
line(11,91,15,87,steel);line(14,90,16,88,steel);rect(26,86,8,1,steel)
for(const [x,y,w] of [[1,23,2],[2,24,1],[34,41,4],[35,42,2],[45,61,4],[47,62,3],[12,81,6],[15,80,3],[41,92,5],[19,95,4],[2,92,4]]){
 rect(x,y,w,1,'754732');rect(x,y+1,w-1,1,'b6895d')
}
// Low-contrast surface mask. Stains grow from joints and floor contact.
origin(0,144)
let seed=9123
function rand(n){seed=(Math.imul(seed,1664525)+1013904223)>>>0;return Math.floor(seed*n/4294967296)}
for(let i=0;i<104;i++){
 const x=rand(96),y=rand(96)
 rect(x,y,1+rand(4),1,rand(3)?'090e19':'a2a59b')
}
for(let x of [8,61]){
 rect(x,0,1,99,'061322');rect(x+1,0,1,99,'819198')
 for(let y of [8,47,90]){rect(x-4,y,2,2,ink);rect(x-4,y,1,1,lit)}
}
for(let i=0;i<30;i++){
 const x=rand(95)
 rect(x,0,rand(4)+1,rand(5)+1,'0d131d')
 rect(x,0,1,rand(13)+1,'141419')
 rect(x,90+rand(4),rand(5)+1,5,'754b2c')
}
stroke([[60,16],[54,22],[55,27],[47,35],[47,40],[42,45]],'060b14')
stroke([[53,24],[48,24],[45,21]],'0c141a')
line(48,35,54,29,'919494');rect(50,33,4,1,'09121a')
for(let i=0;i<55;i++){
 const x=68+rand(26),y=rand(15)
 if(x+y<99)rect(x,y,1+rand(4),1+rand(3),rand(2)?'838449':'151913')
}
// Corrugated upper wall, two bays per span. Cold seams catch skylight.
origin(160,160)
rect(0,0,96,96,'263440')
for(let x=0;x<96;x+=12){
 rect(x,0,2,96,'182631');rect(x+2,0,1,96,'41505a')
 rect(x+3,0,2,96,'30414d');rect(x+10,0,2,96,'222937')
 for(let y of [36,61,88]){
  rect(x+4,y,2,2,ink);rect(x+4,y,1,1,steel)
 }
}
for(let i=0;i<48;i++)rect(rand(94),46+rand(38),1,1+rand(9),i%3?deep:'394850')
for(let y of [39,90]){
 rect(0,y,96,6,ink);rect(0,y+1,96,3,'394850');rect(0,y+1,96,1,steel)
}
rect(1,0,6,92,ink);rect(2,0,3,91,'394850');rect(2,0,1,91,steel)
stroke([[5,86],[31,45]],ink,5);line(6,86,32,45,'394850',2)
for(let x of [1,28]){
 const y=x===1?84:44
 rect(x,y,8,7,'30414d');rect(x+1,y,5,1,steel);rect(x+3,y+3,2,2,ink)
}
if(palette.length>256)throw Error('palette limit')
fs.writeFileSync(path.join(__dirname,'../station_detail.png'),indexed(W,H,data,palette))

// Pickup. 250 x 100 pixels maps exactly to the existing 150 x 60 lift area.
// Wheel hubs stay at (24,46) and (125,46) in world units. The opening bonnet
// and the fuel cover are separate gameplay objects drawn by highway_art.gd.
data.fill(0)
origin(0,0)
function poly(pts,c){
 const ys=pts.map(p=>p[1])
 for(let y=Math.min(...ys);y<=Math.max(...ys);y++){
  const xs=[]
  for(let i=0;i<pts.length;i++){
   const [x0,y0]=pts[i],[x1,y1]=pts[(i+1)%pts.length]
   if((y0>y)!==(y1>y))xs.push(Math.round(x0+(y-y0)*(x1-x0)/(y1-y0)))
  }
  xs.sort((a,b)=>a-b)
  for(let i=0;i<xs.length;i+=2)rect(xs[i],y,xs[i+1]-xs[i]+1,1,c)
 }
}
const wine='612932',oxide='85402d',scarlet='b74e38',light='df7450',blood='923936'
rect(12,56,220,17,ink);rect(34,72,180,6,deep);rect(62,76,52,4,steel)
rect(72,80,29,2,deep);rect(0,35,98,32,'351e26')
poly([[90,39],[98,4],[103,1],[158,1],[166,4],[196,33],[239,35],[247,42],[247,65],[238,71],[5,71],[2,66],[2,40]],'361f2a')
poly([[93,40],[100,5],[104,2],[161,2],[191,33],[238,37],[244,43],[243,63],[4,63],[4,40]],blood)
rect(98,3,65,4,light);rect(104,0,54,2,orange);rect(108,0,31,1,sun)
line(162,4,192,34,orange,2);line(166,5,194,33,sun)
rect(99,7,64,2,wine);rect(99,18,2,12,orange)
poly([[101,36],[105,9],[158,9],[184,34],[184,37]],'121925')
poly([[107,33],[109,11],[156,11],[178,33]],'354652')
poly([[108,19],[109,11],[156,11],[171,25],[146,23]],'455e6a')
poly([[122,11],[143,11],[166,29],[147,28]],'627e87')
line(146,11,164,26,'8fa9a7',2);line(151,11,160,19,'aac1b0')
poly([[109,33],[110,17],[114,14],[121,15],[123,22],[131,25],[132,34]],deep)
rect(111,31,30,2,'2e3640')
line(162,32,170,26,ink,3);line(166,24,174,30,ink,2)
rect(158,10,2,25,ink);rect(160,12,1,20,lit)
rect(166,27,12,8,ink);rect(167,26,11,6,steel);rect(168,26,9,1,lit)
rect(164,32,4,6,ink)
rect(3,35,88,6,wine);rect(4,35,86,1,sun);rect(5,37,86,2,light)
rect(193,34,41,3,orange);rect(191,35,50,1,sun);rect(192,38,45,1,light)
rect(5,40,235,15,scarlet);rect(6,40,84,2,light);rect(102,40,131,2,light)
rect(6,52,226,1,'9d4133');rect(9,53,224,2,'dea061')
rect(8,55,224,1,'ebc57e');rect(9,56,224,2,oxide)
rect(6,61,229,7,wine);rect(63,68,120,2,'4c302c');rect(67,69,113,1,lit)
for(const x of [93,99,173]){
 rect(x,37,2,30,wine);rect(x+2,39,1,21,light);rect(x,61,2,7,'401d25')
}
rect(103,43,15,3,ink);rect(104,42,12,2,lit);rect(105,42,7,1,sun)
rect(188,43,13,2,wine);rect(189,43,9,1,lit)
rect(2,41,7,17,wine);rect(3,43,5,9,orange);rect(3,43,4,3,sun);rect(3,54,5,3,'d1afa1')
rect(235,41,12,19,ink);rect(237,43,8,9,'c7ab83');rect(238,44,6,6,'fff1cd')
rect(237,54,8,4,orange);rect(238,54,5,1,sun)
for(const x of [0,231]){
 rect(x,60,19,10,ink);rect(x+1,61,17,6,steel);rect(x+2,61,15,2,lit)
 rect(x+3,61,7,1,sun);rect(x+6,65,9,1,deep)
}
for(const x of [40,208]){
 poly([[x-29,72],[x-25,57],[x-15,49],[x+14,49],[x+25,58],[x+29,72]],'44272a')
 poly([[x-26,73],[x-23,58],[x-14,51],[x+14,51],[x+23,58],[x+26,73]],'0f131d')
 rect(x-14,48,27,2,orange);line(x-24,57,x-15,49,light)
 for(const d of [-1,1]){
  const a=x+d*14
  for(let i=0;i<14;i++){
   const u=a+d*Math.min(12,i),v=48+i-rand(3)
   rect(u,v,2+rand(3),3,oxide);rect(u,v+2,2,'4d2930');rect(u,v,1,'d28148')
  }
 }
 oval(x,77,22,22,'10141f');oval(x,77,19,19,'1c202b');oval(x,77,17,17,'262c36')
 for(let i=0;i<24;i++){
  const a=i*Math.PI/12
  rect(x-1+Math.round(20*Math.cos(a)),76+Math.round(20*Math.sin(a)),2,2,i<12?'111723':'242934')
 }
 oval(x,77,15,15,ink);oval(x,77,14,14,steel);oval(x,77,13,13,'76828a')
 oval(x,77,11,11,'383f4c');oval(x,77,9,9,steel)
 for(let i=0;i<6;i++){
  const a=i*Math.PI/3
  oval(x+Math.round(Math.cos(a)*7),77+Math.round(Math.sin(a)*7),2,2,ink)
 }
 oval(x,77,4,4,deep);oval(x,77,3,3,'888478');rect(x-2,74,4,1,'dbc8a1')
 rect(x-5,64,10,1,'c4bbaa');rect(x-4,89,8,1,lit);rect(x-7,99,15,1,ink)
}
for(let i=0;i<67;i++){
 const x=69+rand(106),y=65-rand(4)
 rect(x,y,2+rand(4),1+rand(2),i%2?oxide:'522b2b')
 if(i%3===0)rect(x,y-1,2,'c97745')
}
for(const [x,y,w] of [[75,56,6],[81,47,3],[151,58,6],[160,56,3],[145,51,2],[26,44,3],[129,60,4]]){
 rect(x,y,w,2,oxide);rect(x+1,y-1,w-1,1,'c37445')
}
if(palette.length>256)throw Error('palette limit')
fs.writeFileSync(path.join(__dirname,'../station_pickup.png'),indexed(250,100,Buffer.concat(Array.from({length:100},(_,i)=>data.subarray(i*(W+1),i*(W+1)+251))),palette))

// Forecourt trim on the same 0.6-unit grid as the pumps. Fourteen sections
// share a fold profile. Rain tracks cluster around joints and failed seals.
W=500;H=100;data=Buffer.alloc((W+1)*H);palette.splice(1);origin(0,0);seed=4148
rect(0,8,500,34,ink);rect(1,7,498,31,rust)
rect(1,8,498,1,'f3b375');rect(1,9,498,2,'d9773e')
for(let i=0;i<14;i++){
 const x=5+35*i
 const enamel=['a95134','ac5433','b15432','ab5131'][rand(4)]
 rect(x,11,34,23,enamel);rect(x,11,1,22,'d17647');rect(x,11,33,1,'bc6036')
 rect(x,30,34,3,'97452d');rect(x,33,34,1,'6e382e');rect(x,34,34,1,'d77842')
 rect(x-1,11,1,25,'673832')
 for(let y of [13,31]){rect(x+2,y,2,2,chip);rect(x+2,y,1,1,'e9ab62')}
 for(let n=0;n<6;n++){
  const s=x+rand(32),y=14+rand(16)
  rect(s,y,1+rand(4),1,rand(2)?'904432':'c2653e')
 }
 for(let j=0;j<3;j++){
  const s=x+rand(4),h=rand(10)+1
  rect(s,10,1,h,rust);rect(s,10,1,rand(h),'6e382e')
 }
}
rect(0,37,500,2,'653830');rect(0,39,500,2,'313a46')
for(let i=0;i<12;i++){
 const x=6+rand(475),y=rand(2)?9:32
 for(let k=0;k<9;k++){
  const xx=x+rand(13)
  rect(xx,y+rand(2),1+rand(3),1+rand(4),rand(2)?'743932':chip)
  if(y===9)rect(xx,11,1,1+rand(10),rust)
 }
 rect(x+1,y+1,4,1,'ad9681')
}
for(let [x,n] of [[32,41],[57,17],[354,14],[392,33],[428,7]]){
 stroke([[x-15,8],[x-6,6],[x+5,11],[x+13,8]],'2a302b',2)
 for(let j=0;j<5;j++){
  let u=x+rand(32)-16
  const end=7+rand(n)
  for(let v=5;v<end;v+=3){
   u+=rand(3)-1
   rect(u,v,1,4,'30382a')
   if(rand(4)){
    const k=u+(rand(2)?0:-3)
    rect(k,v+1,4,3,'353a2d');rect(k,v,3,3,rand(2)?'696836':'515335')
    rect(k,v,2,1,rand(2)?'989251':'76733a')
   }
  }
 }
}
// The high contrast number sits on a recessed backing with metal fasteners.
for(let i=0;i<2;i++){
 origin(332+i*34,54)
 rect(0,0,32,32,ink);rect(1,1,30,28,'314c52');rect(1,1,30,1,'9caca6')
 rect(1,27,30,2,'294045');rect(28,22,3,2,chip)
 for(let x of [3,27])for(let y of [4,24])rect(x,y,1,1,steel)
 const glyph=['010110010010111','111001111100111'][i]
 for(let k=0;k<15;k++)if(glyph[k]==='1')rect(10+k%3*4,6+Math.floor(k/3)*4,4,4,'f3dfae')
}
// Pitted concrete apron, a broken edge and remnants of the hazard stripe.
origin(0,54)
rect(0,0,326,7,'584e49');rect(0,0,326,1,'ab9781');rect(0,5,326,2,'302f36')
for(let i=0;i<326;i+=37){
 rect(i,1,16,4,'3a3940');rect(i+16,1,17,4,'8f6641')
 rect(i+33,1,1,6,'262733')
}
for(let i=0;i<160;i++){
 const x=rand(322),y=rand(6)
 rect(x,y,1+rand(4),1,['7d7064','423e3e','615754','514847'][rand(4)])
}
for(let i=0;i<3;i++){
 origin(401+i*27,54)
 rect(0,0,23,44,'314050');rect(0,0,2,44,'53606b');rect(21,0,2,44,deep)
 rect(1,0,22,1,'17212d');rect(1,1,19,1,'465667')
 for(let j=0;j<12;j++)rect(rand(20),rand(41),1+rand(3),1,rand(2)?'3d4c58':'253644')
 for(let x of [3,19]){rect(x,3,2,2,ink);rect(x,3,1,1,steel)}
 if(i===2)for(let j=0;j<12;j++)rect(rand(19),36+rand(6),1+rand(3),2,rand(2)?chip:'704131')
}
// Cartons share their outside dimensions with the small boxes on the loft.
for(let i=0;i<2;i++){
 origin(48*i,64)
 rect(0,0,46,33,'563c32');rect(1,1,44,30,i?'8d654a':'ab7d57')
 rect(1,1,44,1,'ca9b6b');rect(1,2,1,27,'b58b64')
 rect(2,29,42,2,'76513e');rect(3,28,5,1,'7b503b')
 const seam=i?28:19
 rect(seam,0,7,8,'c29a6c');rect(seam+3,1,1,6,'8a6342')
 rect(seam,26,7,6,'c29a6c');rect(seam,30,7,2,'97724e')
 const label=i?6:28
 rect(label,10,13,10,'d8c7a1');rect(label+2,12,8,1,'886352')
 for(let u of [1,2,4,6,7,8,10])rect(label+u,15,1,3,'514644')
 line(43,30,40,26,'674735');line(41,25,42,23,'835542')
 rect(2,8,1,9,'896347');rect(12,27,4,1,'86593e')
}
// A pull-tab lid with a rolled rim and a faded wraparound label.
origin(100,64)
rect(1,1,12,16,ink);rect(2,0,10,18,ink)
rect(2,2,10,14,'b59a72');rect(3,2,7,14,'dfc994')
rect(2,4,10,7,rust);rect(3,4,7,7,red);rect(4,4,1,7,orange)
rect(5,6,4,1,sun);rect(6,7,2,2,'dfc994');rect(4,12,5,1,'916749')
for(let y of [2,15]){rect(2,y,10,2,steel);rect(3,y,7,1,lit);rect(3,y,3,1,'e2d3ad')}
rect(3,1,8,1,steel);rect(7,1,3,1,lit)
if(palette.length>256)throw Error('palette limit')
fs.writeFileSync(path.join(__dirname,'../station_apron.png'),indexed(W,H,data,palette))
