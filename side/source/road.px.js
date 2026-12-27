// One metre = 28 sprite pixels. Wall base 166, lane 170, door opening 62.
// A weathered repeater station and a service lane on the edge of the forest.
pal({k:"#0b161b",j:"#101e22",q:"#152527",Q:"#203234",a:"#263b3b",b:"#374b47",
 c:"#526256",d:"#778069",e:"#abb18b",f:"#dfc38a",h:"#ffdf99",i:"#fff5c6",
 m:"#414c4b",n:"#616965",s:"#1d2f33",u:"#324546",v:"#485959",w:"#89928a",
 g:"#506c3c",G:"#2b4c35",l:"#839440",L:"#b0a546",p:"#163328",P:"#395c37",
 r:"#713e2e",R:"#a65b34",o:"#e0964c",O:"#fcaa51",z:"#f85232",B:"#5f7e76",
 W:"#c48348",t:"#59493a",y:"#835b39",Y:"#b17c44",X:"#496665",Z:"#24302c"})
ramps("kjqQabcde","ksuvnw","kpGPglL","ktrRoOhi","ktyYWfh")
const random=seed=>n=>((seed=Math.imul(1664525,seed)+1013904223>>>0)/4294967296*n)|0
const rnd=random(1093)
sprite("_leaf1",`
 ..l...
 lgg..g
 .gggPg
  ..PGG`)
sprite("_leaf2",`
 ....g.g
 .gg.gl.
 .PggP..
 .GP....`)
sprite("_leaf3",`
 ..g.
 lgg.
 .PPg`)
function foliage(c,x,y,w,h,seed,dark=0){
 const r=random(seed)
 for(let i=0;i<w*.7;i++){
  const u=x+r(w),v=y-r(h)
  c.line(u,y,u+2,v,dark?"k":"p")
  c.stamp("_leaf"+(1+r(3)),u-2,v-1,{rflip:"x",swap:dark?{l:"G",g:"p",P:"q",G:"k"}:v<y-h*.6?{}:{l:"P",g:"G",P:"p",G:"p"}})
 }
}
function ivy(c,x,y,w,len,seed){
 const r=random(seed)
 for(let i=0;i<w;i+=2+r(5)){
  const h=3+r(len)
  c.vline(x+i,y+1,h,"p")
  for(let j=h;j>0;j-=3+r(5)){
   c.stamp("_leaf"+(1+r(3)),x+i-2,y+j-2,{rflip:"x",swap:j>len*.63?{g:"G",l:"g",P:"p"}:{}})
  }
 }
 foliage(c,x-2,y+2,w+5,5,seed)
}
function pole(c,x,y){
 c.rect(x-3,y,7,165-y,"k");c.rect(x-2,y,4,165-y,"Q");c.vline(x-3,y,156-y,"c")
 for(let i=0;i<2;i++){
   const v=y+8+i*10
   c.rect(x-17,v,35,3,"j");c.hline(x-17,v,34,"b")
   c.line(x-12,v+2,x,v+11,"j");c.line(x+12,v+2,x,v+11,"j")
   for(let k of [-15,-7,8,15]){
     c.vline(x+k,v-5,6,"k");c.rect(x+k-1,v-4,3,3,"Q");c.hline(x+k-1,v-4,2,"n")
   }
 }
 c.rect(x+2,y+23,6,11,"b");c.rect(x+3,y+23,5,10,"a")
 c.rect(x-3,127,7,17,"r")
 for(let i=0;i<3;i++)c.line(x-3,132+i*5,x+3,129+i*5,"W",2)
}
function fence(c,x,y,w){
 c.rect(x,y,w,3,"q");c.hline(x,y,w,"c")
 for(let j=x;j<x+w-4;j+=5)for(let k=y+2;k<160;k+=5){
   c.line(j,k,j+4,k+4,"Q");c.line(j+4,k,j,k+4,"Q")
 }
 for(let j=x;j<x+w;j+=45){
   c.rect(j,y-3,3,164-y,"j");c.vline(j,y-3,161-y,"b")
   c.line(j,y-3,j-3,y-9,"j",2)
 }
 c.hline(x-3,y-9,w+4,"q")
 for(let i=x;i<x+w;i+=9)c.line(i,y-10,i+2,y-8,"q")
 c.rect(x,151,w,14,"q");c.hline(x,151,w,"b")
}
function concrete(c,x,top,w){
 c.rect(x,top,w,166-top,"a")
 c.rect(x+2,top,w-4,127-top,"v")
 c.rect(x+2,127,w-4,3,"Y")
 c.rect(x+2,130,w-4,32,"u")
 for(let a=0;a<w-4;a+=35){
   c.vline(x+a,top,159-top,"b");c.vline(x+a+1,top,159-top,"u")
   for(const v of [top+10,top+42,top+74])c.px(x+a+3,v,"b")
 }
 for(let j=0;j<w;j+=3+rnd(11)){
   let h=5+rnd(24)
   c.vline(x+j,top,h,"u")
   c.rect(x+j+1,top,1+rnd(4),Math.max(2,h-5),"u")
   c.rect(x+j,154-rnd(5),3+rnd(9),7,"a")
 }
 c.rect(x-2,top-3,w+4,8,"a")
 c.rect(x-7,top-8,w+14,8,"q");c.hline(x-7,top-8,w+14,"n")
 c.rect(x-5,top-6,w+9,2,"b");c.hline(x-5,top-1,w+10,"k")
 c.rect(x,159,w,7,"q");c.hline(x,159,w,"b")
 c.vline(x+2,top+4,155-top,"b")
}
function panes(c,x,y,n){
 const width=n*15+2
 c.rect(x-2,y-3,width+4,34,"Q")
 c.rect(x,y,width,29,"j")
 for(let i=0;i<n;i++){
   const u=x+i*15+2
   c.grad(u,y+2,13,24,i%4===2?"Qab":"Wyt","v",0.4)
   c.hline(u,y+2,13,i%4===2?"X":"f")
   c.hline(u,y+8,13,"q")
   c.rect(u,y+18+rnd(6),8,5,"Q")
   c.vline(u+3,y+2,24,"Q")
   if(i===1){c.line(u+12,y+2,u+2,y+14,"y");c.line(u+8,y+7,u+12,y+11,"y")}
 }
 c.rect(x-3,y+28,width+6,3,"j");c.hline(x-3,y+28,width+6,"n")
 for(let i=0;i<7;i++)c.vline(x+rnd(width),y+31,3+rnd(11),"a")
}
function vent(c,x,y,w){
 c.rect(x,y,w,17,"q");c.hline(x,y,w,"n")
 for(let i=0;i<6;i++)c.hline(x+2,y+2+i*2,w-4,"b")
}
function conduit(c,x,y,height){
 c.rect(x+1,y,4,height,"q");c.rect(x,y,3,height,"m");c.vline(x,y,height,"w")
 for(let v=0;v<height-3;v+=24){
   c.rect(x-1,y+v,5,3,"Q");c.hline(x-1,y+v,5,"n");c.vline(x+1,y+v+3,5,"t")
 }
}
function door(c,x,y,w){
 c.rect(x-3,y-3,w+6,169-y,"s")
 c.rect(x-1,y-1,w+2,167-y,"k")
 c.rect(x,y,w,166-y,"Q");c.vline(x,y,166-y,"n")
 c.box(x+3,y+3,w-6,17,"k");c.rect(x+4,y+4,w-8,15,"u")
 for(let i=0;i<3;i++)c.vline(x+7+i*5,y+4,15,"s")
 c.hline(x+w-7,136,5,"e")
 c.rect(x+2,156,w-4,7,"a")
 c.rect(x-2,y-9,w+4,5,"k");c.hline(x,y-8,w,"d");c.hline(x+4,y-6,w-8,"i")
}
function booth(c,x){
 concrete(c,x,77,151)
 c.rect(x+12,51,54,18,"Q");c.hline(x+12,51,54,"n")
 vent(c,x+16,52,31)
 c.box(x+50,55,12,11,"k");c.ring(x+56,60,4,"b")
 c.vline(x+102,33,36,"q");c.vline(x+108,47,22,"q")
 for(let i=0;i<3;i++)c.hline(x+96+i,36+i*4,14,"q")
 c.wire(x+108,47,x+148,69,7,"q")
 panes(c,x+13,92,5)
 door(c,x+100,104,28)
 c.text(x+93,84,"07","d",{scale:2})
 c.text(x+111,84,"//","c")
 conduit(c,x+136,76,88);conduit(c,x+143,76,88)
 c.rect(x+6,132,14,18,"q");c.box(x+6,131,13,17,"c");c.hline(x+8,135,7,"r")
 c.wire(x-4,75,x+69,75,11,"q");c.wire(x+69,75,x+146,75,7,"j")
 ivy(c,x-4,69,33,23,56);ivy(c,x+49,69,22,16,87);ivy(c,x+127,69,23,31,43)
 ivy(c,x+42,119,22,13,22)
}
function bunker(c){
 concrete(c,672,52,226)
 c.rect(696,25,124,19,"Q")
 c.rect(698,22,123,4,"b")
 for(let v=704;v<810;v+=37)vent(c,v,26,32)
 for(let x=682;x<889;x+=13)c.vline(x,34,11,"q")
 c.hline(680,34,214,"Q")
 panes(c,690,74,4)
 door(c,711,104,27)
 conduit(c,680,52,109);conduit(c,765,52,109)
 c.rect(780,80,93,86,"a")
 c.rect(785,84,83,83,"j");c.rect(789,89,75,78,"k")
 for(let x of [781,865])for(let y=93;y<161;y+=10)c.line(x,y+3,x+5,y,"Y",3)
 c.rect(778,76,97,9,"j");c.rect(779,76,95,4,"b");c.hline(779,76,95,"w")
 c.hline(809,82,35,"i")
 c.rect(769,115,8,15,"k");c.rect(770,117,6,9,"m")
 c.text(796,57,"07","e",{scale:3});c.text(830,61,">>>","W",{scale:2})
 ivy(c,673,44,46,28,213);ivy(c,752,44,31,15,573);ivy(c,858,44,34,47,455)
}
sprite("shutter",{w:75,h:78},rect(0,0,75,78,"s"),c=>{
 for(let y=0;y<76;y+=6){c.rect(1,y,72,5,"u");c.hline(1,y,72,"v");c.hline(2,y+4,72,"a")}
 c.rect(1,71,73,6,"j");c.hline(1,71,73,"n")
 for(let i=0;i<7;i++)c.line(5+i*10,75,9+i*10,73,"Y",2)
})
scene("station",{w:888,h:169},c=>{
 fence(c,0,116,280);fence(c,370,116,321)
 for(const [x,y] of [[49,26],[439,27],[643,14]])pole(c,x,y)
 for(const [x1,y1,x2,y2,d] of [[-60,18,49,26,17],[49,26,439,27,43],[439,27,643,14,28],[643,14,953,5,46]]){
   c.wire(x1-14,y1+4,x2-14,y2+4,d,"j")
   c.wire(x1+8,y1+4,x2+8,y2+4,d-7,"Q")
   c.wire(x1+15,y1+14,x2+15,y2+14,d+4,"q")
 }
 for(let x=0;x<820;x+=45+rnd(51))foliage(c,x,161,28+rnd(27),14+rnd(16),132+x)
 booth(c,247)
 c.rect(514,119,3,46,"q");c.rect(546,119,3,46,"q")
 c.rect(505,98,52,26,"q");c.rect(506,97,50,25,"G");c.box(507,98,48,23,"d")
 c.text(513,105,"07 >>","e",{scale:2})
 c.line(521,98,517,112,"G");c.hline(522,117,22,"P")
 ivy(c,507,97,11,11,81)
 bunker(c)
 for(const x of [0,117,164,234,269,379,412,450,519,578,631,669,743,871])foliage(c,x,166,26+rnd(23),9+rnd(10),x+13)
},glow("i",{r:26,color:"#ffa942",bands:6,strength:0.7}))

sprite("_wheel",{w:19,h:19},circ(9,9,9,"k"),ring(9,9,8,"q"),circ(9,9,5,"v"),
 ring(9,9,4,"Q"),circ(9,9,2,"b"),hline(7,5,5,"n"),px(8,8,"n"))
sprite("_wagon",{w:136,h:56},c=>{
 c.ellipse(68,53,65,3,"k")
 c.poly([2,26,10,10,16,9,80,9,102,24,130,27,132,41,124,45,4,44],"j")
 c.poly([5,26,12,11,79,10,101,25,131,28,130,40,4,41],"b")
 // One run of smoked glass with narrow vertical B and C pillars.
 c.poly([8,26,13,11,79,11,99,26],"j")
 c.poly([11,24,15,13,78,13,94,24],"s")
 c.poly([12,21,15,13,78,13,87,19,48,17,31,19],"u")
 c.line(14,14,79,14,"X");c.line(14,15,70,15,"v")
 for(let x of [20,45,50,73]){
   c.line(x,14,x-6,21,"X",2);c.line(x-6,22,x-7,23,"u")
 }
 for(let x of [35,61]){
   c.rect(x,12,3,13,"j");c.vline(x,12,13,"v")
 }
 c.line(80,13,95,24,"u");c.hline(10,25,85,"n")
 c.hline(14,9,65,"e");c.line(78,9,101,24,"c")
 c.rect(6,26,122,3,"c");c.hline(88,26,36,"d")
 c.hline(5,35,125,"a");c.hline(5,36,124,"v");c.rect(4,40,126,4,"Q")
 c.rect(0,38,13,5,"q");c.hline(1,38,10,"n")
 c.rect(120,39,15,4,"q");c.hline(120,39,14,"n")
 c.rect(2,29,5,7,"r");c.hline(2,31,5,"z")
 c.rect(123,29,9,6,"s");c.rect(125,30,7,3,"f");c.hline(126,30,6,"h")
 c.rect(92,22,7,4,"q");c.hline(93,22,5,"w")
 for(let x of [36,62,96])c.vline(x,25,16,"Q")
 for(let x of [40,66]){c.rect(x,29,6,2,"q");c.hline(x,29,4,"n")}
 for(let x of [24,109]){
   c.circ(x,44,11,"j");c.stamp("_wheel",x-9,35)
   c.hline(x-4,33,9,"m")
 }
 c.line(12,10,9,0,"k")
 c.rect(24,6,47,3,"j");c.hline(24,6,47,"u")
 c.rect(26,1,20,5,"a");c.rect(46,0,21,6,"t")
 c.hline(48,0,18,"c");c.hline(28,1,16,"b")
 for(let x of [29,42,50,62])c.vline(x,1,6,"k")
 for(let i=0;i<15;i++)c.hline(39+rnd(52),37+rnd(5),2+rnd(5),"t")
 c.rect(62,40,35,2,"Q");c.hline(64,40,31,"v")
})
scene("lane",{w:888,h:216},c=>{
 c.rect(0,165,888,51,"Q")
 c.rect(0,165,888,4,"a");c.hline(0,165,888,"b")
 c.rect(0,175,888,13,"a")
 c.grad(0,184,888,23,"aQqjk","v",0.6);c.rect(0,207,888,9,"k")
 for(let x=0;x<888;x+=35+rnd(19)){
   c.hline(x,166,13+rnd(16),"u");c.vline(x,165,4,"q")
   c.hline(x,169,17+rnd(15),"j");c.hline(x+2,174,13+rnd(11),"b")
   c.hline(x+4,171,6+rnd(11),"a")
 }
 for(let x=10;x<888;x+=89){
   c.rect(x,182,45,3,"t");c.hline(x,182,41,"c")
   for(let n=0;n<7;n++)c.hline(x+rnd(44),182+rnd(4),1+rnd(7),"a")
 }
 for(let i=0;i<36;i++){
   const x=rnd(888),y=175+rnd(16)
   c.hline(x,y,12+rnd(13),"q");c.hline(x+8,y-1,7+rnd(11),"u")
   c.hline(x+5,y+1,5+rnd(6),"b")
 }
 for(let x of [361,724,826]){
   for(let y=170;y<197;y+=2+rnd(3))c.hline(x-7-rnd(10),y,8+rnd(17),y<183?"y":"t")
   c.hline(x-6,171,11,"W")
 }
 for(let x=30;x<895;x+=90+rnd(92)){
   let u=x
   for(let y=174;y<195;y+=3){
     const v=u+rnd(17)-8
     c.line(u,y,v,y+3,"q");u=v
   }
 }
 for(let x=0;x<910;x+=7+rnd(12)){
   const y=194+rnd(4)
   c.hline(x,y,5+rnd(8),"q");c.hline(x,y+1,4+rnd(7),"j")
 }
 c.stamp("_wagon",-32,113)
 foliage(c,0,168,26,10,901);foliage(c,126,167,11,8,74)
 for(const x of [193,305,455,562,647,841])foliage(c,x,168,9,5,2*x)
},glow("h",{r:9,strength:.72,color:"#ffbf72"}))
sprite("wagon",{w:136,h:56},stamp("_wagon",0,0))
scene("verge",{w:1030,h:216},c=>{
 for(let x=0;x<1050;x+=14+rnd(27)){
   const h=rnd(14)
   foliage(c,x,215,18+rnd(14),h+7,36*x,1)
 }
 for(const x of [4,342,530,774,995]){
   foliage(c,x-15,211,59,20,13+x,1)
   for(let i=0;i<29;i++){
    const u=x+rnd(35)-13, y=175+rnd(30)
    c.line(u,215,u+rnd(23)-11,y,"k",2)
    c.line(u,211,u-9,y+5,"k",2)
   }
 }
 for(let side of [0,1]){
   let x=side?1022:8,d=side?-1:1
   c.line(x,0,x-8*d,214,"k",21)
   c.line(x,105,x+d*14,45,"k",7)
   c.line(x+d*14,45,x+d*64,1,"k",4)
   c.line(x,54,x+d*18,0,"k",7)
   for(let i=0;i<54;i++){
    let u=rnd(90),y=rnd(24)-3+Math.floor((85-u)*.37)
    c.stamp("_leaf"+(1+rnd(3)),x+u*d,y,{swap:{l:"q",g:"k",G:"k",P:"k"}})
   }
   foliage(c,x-20,212,50,53,901+side,1)
 }
})
