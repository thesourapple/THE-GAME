// Old Highway / checkpoint 08. All terrain uses the 170 px shoe line.
// Small, sunlit clusters and long shadow shapes keep the walking plane legible.
pal({k:"#081218",j:"#101d20",q:"#172b2a",a:"#253b36",b:"#3a5445",c:"#567256",d:"#83925a",e:"#b4b467",H:"#302629",
 p:"#183026",P:"#2c492f",G:"#46602f",g:"#738536",l:"#acaa44",L:"#d0bb57",m:"#25393d",n:"#42565a",u:"#55706b",v:"#7e8e7c",w:"#b8bd98",
 V:"#97b79d",h:"#ffefa8",f:"#eac380",o:"#e29542",r:"#773f2b",R:"#b95631",z:"#ed7339",t:"#4c372a",y:"#81502d",Y:"#b4773d",
 X:"#3e7573",x:"#285654",A:"#131c21",B:"#8b3930",C:"#63724b",D:"#631f20",E:"#9e3125"})
const rng=seed=>n=>((seed=Math.imul(1664525,seed)+1013904223>>>0)/4294967296*n)|0
const r=rng(1808)
const shades=["q","p","P","G","g","l","L"]
function foliage(c,x,y,w,h,s=1){
 const tone=i=>shades[Math.min(s+i,6)]
 for(let i=0;i<w*1.4;i++){
  let u=x+r(w),v=y-r(h),l=r(4)-2
  c.line(u,y,u+l,v,tone(0))
  c.hline(u+l-2,v,3+r(3),tone(1))
  c.hline(u+l,v-1,2+r(2),tone(v<y-h*.72?2:1))
  if(r(5)==0)c.line(u,v,u+2,v-3,tone(3))
 }
}
function vines(c,x,y,w,h){
 for(let i=0;i<w;i+=1+r(5)){
  let len=2+r(h)
  c.vline(x+i,y,len,"p")
  for(let j=0;j<len;j+=2+r(4)){
    let u=x+i+r(3)-1
    c.rect(u-1,y+j,3,2,"P");c.hline(u-1,y+j,2,j>=len*.55?"G":"g")
  }
 }
 foliage(c,x-3,y+1,w+6,4,2)
}
function rot(c,x,y,w,h,col){
 for(let i=0;i<w;i+=2+r(7)){
   let len=1+r(h)
   c.vline(x+i,y,len,col)
   if(i%3)c.rect(x+i,y,2+r(4),Math.max(1,len>>2),col)
 }
}
function pole(c,x,y){
 c.rect(x-3,y,6,165-y,"j");c.vline(x-3,y,165-y,"c");c.vline(x-1,y,159-y,"a")
 for(let v of [y+4,y+14]){
   c.hline(x-18,v,36,"u");c.rect(x-18,v+1,36,2,"q")
   for(let d of [-1,1]){
     c.line(x+d*12,v+2,x,v+11,"q")
     c.rect(x+d*14,v-5,3,5,"j");c.px(x+d*14,v-5,"w")
   }
 }
 c.rect(x-3,120,6,22,"t")
 for(let i=0;i<4;i++)c.line(x-3,126+5*i,x+2,122+5*i,"Y",2)
}
function mark(c,x,y,s){
 c.circ(x,y,7*s,"o")
 for(let i=-2;i<=2;i++)c.hline(x-7*s,y+(i+1)*s*2,15*s,"m")
 c.poly([x-14*s,y-2*s,x-3*s,y,x+2*s,y+3*s,x+14*s,y-5*s,x+6*s,y+5*s,x,y+8*s],"h")
}
scene("woodline",{w:740,h:170},c=>{
 for(let i=0;i<78;i++){
   const x=r(740),y=r(104),w=1+r(4)
   c.rect(x,y,w,162-y,"q");c.vline(x,y,156-y,"a")
   for(let j=0;j<9;j++){
     let u=x+r(25)-13,v=y+r(52)-17
     c.line(x,y+54,u,v,"a");c.ellipse(u,v,6+r(12),4+r(8),"a")
     foliage(c,u-8,v-4,15,5,1)
   }
 }
 for(let x of [16,101,312,491,567,697]){
   const s=r(21)-11
   c.line(x,168,x+s,-1,"j",8);c.line(x-4,168,x+s-4,-1,"b",2)
   for(let j=0;j<16;j++){
     let u=x+r(91)-46,v=r(88)-16
     c.line(x+Math.round(s/2),v+40,u,v,"j",2)
     c.ellipse(u,v,11+r(17),7+r(10),"p")
     foliage(c,u-12,v-6,28,9,2)
     if(j%3===0)vines(c,u-4,v+4,9,19)
   }
 }
 for(let i=0;i<23;i++){
  let x=r(740)
  c.ellipse(x,156,26,13+r(14),"p")
  foliage(c,x-23,150,47,10+r(11),2)
 }
 c.rect(0,156,740,14,"p")
 for(let x=0;x<740;x+=16)foliage(c,x,165,19,11,1)
})
scene("approach",{w:1024,h:171},c=>{
 for(let x=0;x<1060;x+=300){
   const start=x===600?585:x+36,end=x===300?585:x+336
   pole(c,start,13)
   for(let j of [-13,14])c.wire(start+j,15,end+j,15,j>0?36:26,"j")
 }
 for(let x of [0,260,825]){
   c.rect(x,139,142,8,"m");c.hline(x,139,142,"v");c.hline(x,143,142,"u")
   for(let j=x;j<x+140;j+=36){
     c.rect(j,146,5,21,"q");c.vline(j,147,18,"u")
     c.rect(j,141,3,2,"f")
   }
 }
 for(let x=0;x<1024;x+=22)foliage(c,x,166,26,5+r(13),2)
 // Rest-stop sign beside the stranded wagon
 for(let x of [210,258])c.rect(x,91,4,72,"m")
 c.rect(201,82,67,32,"j");c.rect(202,83,65,28,"x");c.box(203,84,63,26,"w")
 mark(c,220,96,1);c.text(238,91,">>>","f",{scale:2})
 c.line(250,86,243,93,"x");vines(c,200,82,12,16)
 // Spilled kit, old rucksack, trail of blood and muddy boot marks
 for(let x of [291,303,334,346,392,425,450,464,482])
   for(let i=0;i<7;i++)c.hline(x+r(16),165+r(6),1+r(4),r(2)?"D":"r")
 c.rect(326,151,19,16,"t");c.rect(328,150,14,15,"y");c.rect(330,154,10,9,"t")
 c.rect(327,153,17,3,"Y");c.rect(329,158,8,6,"r");c.rect(333,158,2,2,"f")
 c.poly([348,163,355,158,361,160,367,166,355,167,346,166],"n")
 c.rect(377,157,13,10,"p");c.rect(376,155,16,4,"b");c.hline(377,155,13,"v")
 c.rect(381,158,3,3,"w");c.hline(357,160,5,"v")
 // The crown lies along the far verge, propped by a fork. The unsupported
 // span over the walking line is only the part between 645 and 695.
 c.poly([530,164,560,154,595,148,622,146,646,157,651,165],"j")
 for(let [x,y,a,b] of [[621,130,579,101],[597,114,568,111],[602,133,551,150],
 [627,124,624,99],[569,133,546,116],[581,145,558,165],[623,131,641,158]]){
   c.line(x,y,a,b,"H",4);c.line(x,y-2,a,b-2,"t",2)
   c.line(a,b,a-18,b-9,"t",2);c.line(a,b,a+5,b-14,"t")
 }
 for(let [x,y,w,h] of [[520,146,31,11],[536,117,24,14],[575,108,35,19],
 [595,126,42,17],[615,99,19,12],[551,137,48,17],[570,152,43,12]]){
   c.ellipse(x,y,w,h,"p");c.ellipse(x-3,y-4,w-4,h-3,"P")
   for(let i=0;i<13;i++){
     let u=x+r(2*w-10)-w+5,v=y-r(h)+4
     c.ellipse(u,v,8,5,v<=y-h/2?"G":"P")
     c.hline(u-4,v-4,7,"g");c.hline(u-1,v-5,4,"l")
   }
   if(y<127)vines(c,x-8,y,16,12)
 }
 c.poly([530,142,574,132,608,130,639,117,668,106,683,103,698,128,661,133,622,142,584,143],"H")
 c.poly([533,140,578,131,603,130,641,116,674,105,681,109,644,127,604,135,571,136],"y")
 c.line(587,132,606,132,"Y");c.line(608,132,650,115,"Y")
 c.line(601,139,621,134,"t",3);c.line(624,132,662,116,"t",4)
 c.line(648,122,669,112,"y",2);c.line(647,129,673,127,"k",2)
 c.poly([608,139,625,130,617,148,604,162,587,165,605,149],"H")
 c.line(619,137,606,154,"y",2);c.line(593,161,607,154,"t",3)
 c.line(596,137,572,122,"H",4);c.line(593,133,573,121,"y")
 c.line(644,119,629,105,"t",5);c.line(630,106,606,99,"t",3)
 c.line(633,108,644,90,"t",2)
 for(let x of [511,534,549,575,589,607,628])foliage(c,x,165,20,8+r(12),2)
 vines(c,548,131,27,15);vines(c,611,125,12,5)
 foliage(c,602,129,23,7,2);foliage(c,623,120,21,6,2)
 // A broken roadside fence stops behind the barricade.
 c.line(945,143,987,153,"m",5);c.line(945,140,987,150,"v")
 foliage(c,973,166,48,15,2)
})
// A rough hinge of splintered heartwood still connects the leaning bole
// to its stump. Roots, loose bark and chips sit on the near shoulder.
sprite("fallen_end",{w:132,h:120},c=>{
 // World anchor 645,84. The near portion continues the distant fork.
 c.poly([2,32,22,22,41,17,55,19,70,28,83,48,99,65,90,79,74,76,64,57,50,46,34,45,9,47],"H")
 c.poly([4,31,28,20,45,17,62,23,73,34,89,57,73,51,57,37,37,31,21,30],"t")
 c.poly([4,31,27,20,44,17,56,19,70,28,84,49,71,40,54,26,39,22,17,30],"y")
 c.line(13,28,38,19,"Y",2);c.line(38,19,55,21,"Y")
 c.line(56,22,70,32,"Y",2);c.line(69,33,79,44,"Y")
 c.line(10,44,37,42,"k",3);c.line(35,43,53,45,"k",3)
 c.line(52,45,66,58,"k",2);c.line(66,57,74,72,"k",3)
 c.line(24,30,42,25,"y",2);c.line(41,25,53,28,"y")
 c.line(32,33,53,35,"H",2);c.line(28,38,51,37,"t")
 c.line(35,40,45,39,"t");c.line(53,40,69,52,"t",2)
 c.line(57,30,79,54,"H",3);c.line(61,31,69,39,"y")
 c.line(66,45,75,55,"y");c.line(76,53,84,59,"t",2)
 c.poly([57,32,65,24,71,10,76,8,70,25,67,37],"t")
 c.line(64,28,73,10,"y",2);c.line(71,10,74,8,"f",2)
 c.line(70,24,89,13,"t",3);c.line(72,21,86,14,"y");c.line(84,16,86,5,"t",2)
 c.line(73,41,91,35,"t",4);c.line(89,35,97,27,"t",2)
 c.line(92,32,102,33,"t",2);c.line(75,39,85,36,"y")
 c.line(74,38,79,46,"Y")
 c.ellipse(49,31,6,4,"H");c.ellipse(50,30,4,3,"y");c.ellipse(51,29,2,2,"t")
 c.line(36,33,45,30,"y")
 // Broken edge. No circular saw cut.
 c.poly([67,53,78,59,76,49,87,60,87,53,94,64,105,53,103,77,75,85],"k")
 c.poly([66,52,82,65,77,50,90,64,91,59,95,67,102,58,99,76,77,80],"Y")
 c.line(79,55,86,69,"f",2);c.line(85,59,89,68,"o")
 c.line(70,57,79,69,"f");c.line(94,70,101,60,"f",2)
 c.poly([54,111,72,96,75,76,70,59,82,74,88,69,91,76,102,69,109,48,110,82,116,96,132,109,107,105,96,112,85,106,74,111],"k")
 c.poly([54,109,75,94,74,68,83,78,87,72,95,80,103,70,108,52,108,87,114,96,128,106,106,101,95,108,78,103],"H")
 c.poly([58,108,76,95,75,72,82,79,84,92,77,101],"y")
 c.poly([83,102,88,77,95,81,103,73,107,63,104,93,111,99,101,98,97,107],"t")
 c.line(82,82,80,94,"t",2);c.line(80,95,68,104,"t")
 c.line(86,98,91,81,"y",2);c.line(99,81,96,97,"H",2)
 c.line(106,67,103,89,"y",2);c.line(79,72,85,78,"Y")
 c.line(90,74,96,78,"Y",2);c.line(97,77,103,70,"o")
 c.line(88,99,83,109,"t",4);c.line(87,98,83,104,"y")
 for(let i=0;i<27;i++){
   let x=34+r(89),y=102+r(11)
   c.line(x,y,x+2+r(6),y-r(3),["t","y","Y","H"][r(4)])
 }
 vines(c,15,22,16,9);foliage(c,28,20,18,6,2)
 foliage(c,47,22,9,4,3);foliage(c,101,98,14,8,1)
 foliage(c,73,112,25,8,1)
})
// The road continues at the same level. Cross bracing and battered drums
// hold the planks, with an abrupt vertical face only on the station side.
function drum(c,x,y,tint,rim){
 c.rect(x,y,24,34,"k");c.ellipse(x+12,y+33,12,3,"k")
 c.rect(x+1,y+1,22,32,tint);c.rect(x+2,y+1,5,31,rim)
 c.vline(x+4,y+2,29,"Y");c.rect(x+18,y+1,5,32,"q")
 c.rect(x+1,y+11,17,10,"v");c.rect(x+2,y+11,4,10,"w");c.rect(x+15,y+11,7,10,"n")
 c.poly([x+8,y+19,x+11,y+13,x+15,y+19],"H")
 for(let j of [0,8,22,31]){
   c.rect(x,y+j,24,3,"j");c.hline(x+1,y+j,21,"n");c.hline(x+1,y+j,9,"v")
 }
 c.ellipse(x+12,y,12,3,"j");c.ellipse(x+12,y,10,2,"u")
 c.ellipse(x+8,y,3,1,"j");c.hline(x+8,y,2,"n")
}
sprite("drum_ramp",{w:140,h:96},c=>{
 c.poly([4,65,75,55,108,59,135,75,100,80,41,76],"j")
 for(let i=0;i<25;i++)c.hline(8+r(112),65+r(10),1+r(6),"m")
 // A collapsed trestle at the back of the lane.
 for(let x of [51,81]){
   c.rect(x,9,5,54,"H");c.vline(x,9,51,"Y")
   c.hline(x,9,5,"f");c.rect(x+1,10,3,16,"y")
 }
 c.line(39,29,87,11,"H",8)
 for(let i=0;i<45;i++){
   let x=40+i,y=24-Math.round(i*.36)
   c.vline(x,y,7,i%13<6?"w":"B")
 }
 c.line(46,58,74,25,"t",4);c.line(44,58,72,25,"y",2)
 drum(c,66,25,"r","R");drum(c,86,31,"R","Y")
 // Pallets and a drum on its side.
 for(let i=0;i<2;i++){
   c.rect(36,54+i*6,36,6,"H");c.rect(35,54+i*6,38,3,"y")
   c.hline(37,54+i*6,34,"Y");c.rect(43,57+i*6,19,3,"k")
 }
 c.ellipse(63,55,12,13,"k");c.ellipse(63,55,11,11,"n")
 c.ellipse(63,55,9,9,"m");c.ellipse(62,54,8,8,"b");c.circ(65,50,2,"j")
 c.line(56,49,60,46,"w");c.line(57,58,67,55,"q")
 // Two plank widths in depth, braced with a rough edge nearest camera.
 for(let i=0;i<3;i++){
   let x=1+i*6,y=60+i*4
   c.poly([x,y,x+93,y-39,x+99,y-35,x+6,y+4],"t")
   c.line(x,y,x+93,y-39,"w")
   c.line(x+1,y+1,x+95,y-38,i===2?"Y":"y",2)
   for(let k=0;k<13;k++){
     let n=2+r(80)
     c.line(x+n,y+2-Math.round(n*.42),x+n+6,y-Math.round(n*.42),r(2)?"t":"Y")
   }
 }
 c.poly([17,71,111,31,111,37,28,73],"H")
 c.line(18,71,111,32,"Y",2);c.line(25,71,110,35,"y",2)
 for(let j of [31,59,89,103]){
   let y=71-Math.round((j-18)*.42)
   c.rect(j,y,2,2,"j");c.px(j,y,"w")
 }
 c.rect(107,32,5,6,"t");c.hline(107,32,5,"f")
 for(let i=0;i<19;i++)c.hline(11+r(101),72+r(5),2+r(4),["H","t","m"][r(3)])
})
// Concrete rails run from one shoulder to the other. Their faces are
// split at the walking lane to let a planted hand stay on the top edge.
function barrier(c,start,end){
 for(let i=start;i<end;i++){
   let x=3+i,y=4+Math.floor(i*.59),h=22+Math.floor(i*.11)
   let edge=i===end-1
   c.vline(x-2,y+10,h-10,"j");c.vline(x+6,y+10,h-10,"m")
   c.vline(x-3,y+h-6,7,"n");c.vline(x+8,y+h-6,7,"j")
   c.vline(x-4,y+h-2,4,"j");c.vline(x+8,y+h-2,4,"j")
   c.vline(x,y,12,"k")
   c.vline(x,y+1,9,"r")
   for(let a=1;a<10;a++)c.px(x,y+a,(a+i)%14<6?"f":a<4?"R":"B")
   c.hline(x,y,9,"u");c.hline(x,y+1,7,"w")
   if(i%11===4)c.px(x,y+8,"t")
   if(edge && end===52){
     c.rect(x,y,9,13,"k");c.rect(x+1,y+1,7,11,"m");c.rect(x+2,y+2,5,2,"o")
     c.rect(x+1,y+13,7,h-13,"m");c.rect(x+2,y+14,2,h-16,"n")
     c.rect(x-4,y+h-6,15,8,"j");c.hline(x-3,y+h-6,13,"v");c.rect(x-2,y+h-5,12,4,"m")
   }
 }
}
sprite("rail",{w:70,h:68},c=>barrier(c,0,19))
sprite("rail_close",{w:70,h:68},c=>barrier(c,19,52))
function pump(c,x){
 c.rect(x-8,160,44,6,"q");c.hline(x-8,160,44,"v")
 c.rect(x,105,23,55,"j");c.rect(x+2,106,19,52,"R")
 c.rect(x+3,108,17,21,"w");c.rect(x+4,111,15,14,"m")
 c.text(x+6,114,"--","V");c.rect(x+5,121,8,2,"o")
 c.rect(x+4,135,15,19,"r");c.rect(x+6,136,12,14,"R")
 c.rect(x+8,139,3,4,"f");c.vline(x+1,110,44,"o")
 c.line(x+22,119,x+32,122,"k",2);c.line(x+32,122,x+32,145,"k",2)
 c.wire(x+24,143,x+32,145,8,"k",2);c.vline(x+24,131,15,"k")
 c.line(x+25,133,x+20,128,"n",3)
 c.hline(x+1,105,21,"f")
}
function windowBay(c,x,y,w,h){
 c.rect(x-2,y-2,w+4,h+5,"j")
 c.grad(x,y,w,h,"unma","v",0.45)
 c.poly([x+1,y+1,x+Math.floor(w*.65),y+1,x+4,y+h-8],"u")
 for(let i=x+2;i<x+w;i+=7+r(4))c.rect(i,y+h-5-r(8),6,5,"q")
 for(let i=x+12;i<x+w;i+=16)c.rect(i,y,2,h,"m")
 c.hline(x,y+8,w,"m");c.hline(x-2,y+h,w+5,"v")
 c.line(x+4,y+18,x+10,y+11,"w");c.line(x+10,y+11,x+15,y+16,"u")
}
function entrance(c,x,col="x"){
 c.rect(x-18,100,36,66,"k");c.rect(x-16,102,32,64,"n")
 c.rect(x-14,104,28,62,col);c.hline(x-14,104,28,"v")
 windowBay(c,x-10,109,20,24)
 c.rect(x-10,141,20,18,"m");c.vline(x+10,135,9,"h")
 c.rect(x-11,95,22,4,"q");c.hline(x-9,97,18,"f")
}
function gate(c,x,y,w){
 c.rect(x-6,y-10,w+12,175-y,"k")
 for(let i=y;i<165;i+=6){
   c.rect(x,i,w,5,"n");c.hline(x,i,w,"u")
   c.hline(x,i+4,w,"m")
 }
 for(let i of [x-5,x+w])for(let j=y+2;j<159;j+=10)c.line(i,j+3,i+4,j,"Y",3)
 c.hline(x,164,w,"v");c.rect(x-8,y-13,w+16,8,"m");c.hline(x-7,y-13,w+14,"w")
}
scene("forecourt",{w:1100,h:171},c=>{
 // Offset 1040. Fuel sign, two bays and a cantilever canopy.
 pole(c,25,24);c.wire(12,25,400,9,39,"j");c.wire(41,25,394,8,29,"q")
 c.rect(125,66,9,100,"j");c.vline(125,66,94,"u")
 c.rect(100,35,59,64,"m");c.rect(103,38,53,57,"q")
 mark(c,129,55,2)
 for(let i of [74,84]){c.hline(108,i,42,"n");c.text(111,i+1,"--  --","v")}
 vines(c,102,35,19,15)
 c.rect(217,61,14,105,"m");c.rect(218,72,3,90,"u")
 c.rect(366,61,14,105,"m");c.rect(367,72,3,90,"u")
 c.rect(163,50,262,19,"j");c.rect(163,50,262,13,"r");c.rect(163,51,262,8,"R")
 c.hline(163,50,262,"f");c.rect(163,59,262,3,"o")
 rot(c,165,52,247,7,"r");vines(c,157,48,69,22);vines(c,324,49,63,12)
 for(const i of [191,267,340])c.rect(i,68,35,2,"v")
 for(const i of [208,346])pump(c,i)
 // Main storefront. Shop door at x=1530, service door at 1874.
 c.rect(420,65,473,101,"a");c.rect(420,71,473,35,"b")
 for(let x=426;x<891;x+=16)c.vline(x,70,91,"q")
 rot(c,422,71,467,26,"a");c.rect(420,138,473,4,"y")
 c.rect(420,151,472,15,"q");c.hline(420,154,472,"b")
 c.rect(418,62,473,11,"j");c.rect(416,60,477,7,"r");c.hline(415,60,477,"w");c.hline(416,62,477,"o")
 for(let x of [433,561,718,772]){c.rect(x,43,44,16,"m");c.hline(x,43,44,"v");for(let i=0;i<6;i++)c.hline(x+2,45+2*i,38,"q")}
 c.rect(475,34,84,34,"k");c.rect(477,36,80,30,"m")
 mark(c,494,50,1);c.text(516,40,"08","f",{scale:3})
 c.rect(516,58,35,2,"o")
 windowBay(c,428,99,36,38);windowBay(c,516,99,97,38)
 entrance(c,490);entrance(c,834,"r")
 c.rect(554,117,22,15,"y");c.line(549,129,584,116,"t",4);c.line(548,126,583,113,"Y")
 gate(c,645,87,99)
 for(let x of [657,684,711]){c.rect(x,101,20,12,"j");c.rect(x+2,103,16,7,"a");c.hline(x+3,106,11,"Y")}
 c.rect(622,111,13,23,"j");c.rect(624,113,9,16,"n");c.hline(625,118,7,"B")
 c.wire(424,69,606,68,19,"j");c.wire(605,70,787,68,23,"j")
 for(let x of [418,533,602,744,860])vines(c,x,60,30+r(20),18+r(31))
 for(let x of [25,68,134,166,249,301,374,404,529,609,752,864,918,988,1042])foliage(c,x,166,22+r(20),6+r(14),2)
 pole(c,948,19);c.wire(795,46,948,22,20,"j")
 c.wire(948,22,1103,30,20,"j");c.wire(960,29,1120,39,24,"q")
 c.rect(987,95,4,69,"n");c.rect(947,84,85,24,"x");c.box(948,85,83,22,"v");c.text(963,90,"08  >>","w",{scale:2})
})
// A single vanishing direction. Floor joints and island ends recede
// 38 px to the left over 21 px of depth. All labels share their shelf lip.
function groceries(c,x,y,tone,type) {
 const h=type===1?9:6
 c.rect(x,y-h,5,h,tone);c.vline(x,y-h,h,"j")
 c.hline(x+1,y-h,4,"v");c.hline(x+1,y-4,4,type===2?"Y":"u")
 c.vline(x+1,y-h+1,2,"w");c.hline(x+1,y-1,4,"a")
 if(type===1){
   c.rect(x+1,y-h-2,3,2,tone);c.hline(x+1,y-h-2,3,"w")
 }
}
function wallRack(c,x){
 c.rect(x,111,168,54,"k");c.rect(x+2,113,164,48,"q")
 for(let i=0;i<3;i++){
   let y=158-i*15
   for(let k=0;k<23;k++){
     if(r(5)<2)continue
     groceries(c,x+5+7*k,y,["C","X","r","b","n","B"][r(6)],r(3))
   }
   c.rect(x,y,168,4,"m");c.hline(x,y,168,"u")
   for(let j=7;j<163;j+=28)c.hline(x+j,y+1,4,"v")
 }
 for(let j of [1,55,112,165]){
   c.rect(x+j,112,3,53,"j");c.vline(x+j,113,50,"n")
 }
 c.hline(x,111,168,"v")
}
// Back edge y=173, player line y=170. Each island is one translucent
// compositing unit, including its end cap and the goods inside it.
function island(c,num){
 const x=41,w=33,back=3,base=89,top=28,spot=num===1?"x":"r"
 c.poly([0,68,39,90,76,90,79,86,50,69,31,65],"k")
 c.poly([back,top-21,x,top,x,base,back,base-21],"k")
 c.poly([back+1,top-19,x-1,top+1,x-1,base-6,back+1,base-24],"m")
 c.rect(x,top,w,base-top,"k");c.rect(x+2,top+2,w-4,base-top-6,"q")
 for(let i=0;i<4;i++){
   let y=base-7-i*14
   c.line(back,y-20,x,y+1,"j",3);c.line(back,y-21,x,y,"n",2)
   c.line(back,y-22,x,y-1,"v")
   c.rect(x,y-1,w,4,"m");c.hline(x,y-1,w,"v");c.hline(x+2,y,w-4,"n")
   c.hline(x+4,y,5,"w");c.hline(x+22,y,4,"w")
   for(let j=0;j<5;j++){
     let u=back+2+j*7,v=y-22+Math.round((u+2-back)*.55)
     let tone=["C","X","y","B","n","b"][r(6)]
     if(r(5)<3)groceries(c,u,v,tone,r(3))
     if(r(4)<2)continue
     groceries(c,x+2+j*6,y-1,tone,r(3))
   }
 }
 for(let u of [back,x,x+w-2]){
   let y=top-(u===back?21:0)
   c.rect(u,y,2,base-top,"n");c.vline(u,y,base-top-3,"u")
 }
 c.poly([back,top-21,back+w,top-21,x+w,top,x,top],"u")
 c.poly([back+3,top-20,back+w-2,top-20,x+w-4,top-2,x+3,top-2],"n")
 c.line(back,top-21,x,top,"v");c.hline(x,top,w,"w")
 c.rect(x+1,top-11,w-3,10,"j");c.rect(x+2,top-10,w-5,8,spot)
 c.hline(x+5,top-7,10,"v");c.hline(x+5,top-5,6,"w")
 c.text(x+20,top-10,""+num,"f")
 c.hline(x+2,base-5,w-4,"n")
}
sprite("aisle_one",{w:80,h:92},c=>island(c,1))
sprite("aisle_two",{w:80,h:92},c=>island(c,2))
function checkout(c,x){
 c.rect(x,138,82,28,"k");c.rect(x+2,141,78,23,"a")
 c.rect(x+2,141,78,4,"y");c.hline(x-1,137,84,"w")
 for(let i=0;i<7;i++)c.vline(x+4+i*12,146,17,"q")
 c.rect(x+8,132,24,5,"j");c.rect(x+14,125,7,8,"n")
 c.rect(x+5,114,22,14,"k");c.rect(x+7,116,18,10,"x");c.hline(x+8,117,8,"V")
 c.rect(x+30,132,16,5,"m");c.hline(x+31,132,14,"n")
 for(let j=0;j<4;j++)c.hline(x+32+j*3,133,2,"w")
 c.rect(x+56,125,12,12,"m");c.box(x+56,125,12,12,"u");c.hline(x+59,128,6,"w")
 c.rect(x+40,148,34,9,"x");c.hline(x+45,152,16,"w");c.hline(x+64,152,6,"o")
 c.wire(x+68,130,x+77,138,10,"k")
}
function supplies(c){
 // An open cardboard tray by the first rack. Its top holds the tin.
 c.rect(152,158,20,11,"H");c.rect(153,159,18,8,"y");c.hline(152,158,20,"w")
 c.hline(157,162,10,"t");c.rect(155,164,4,2,"Y")
 // Foam-lined equipment case left open, with two latches and a handle.
 c.ellipse(256,168,27,3,"k")
 c.poly([231,156,229,142,267,142,271,157],"j")
 c.rect(232,143,35,13,"n");c.rect(234,145,31,11,"q")
 for(let x=235;x<263;x+=4)for(let y=146;y<154;y+=3)c.hline(x,y,2,"a")
 c.hline(231,142,35,"v");c.rect(233,145,5,9,"y")
 c.rect(231,154,42,14,"k");c.rect(232,155,40,10,"n")
 c.rect(234,156,36,8,"u");c.rect(232,165,40,4,"q")
 c.hline(231,164,42,"v");c.hline(234,163,35,"b")
 c.box(247,166,11,4,"n");c.hline(248,169,9,"u")
 for(let x of [238,263]){c.rect(x,164,4,4,"m");c.hline(x,165,4,"f")}
 // A box of ammunition sits on a dropped canvas satchel.
 c.ellipse(303,168,15,3,"k");c.rect(290,163,26,5,"H")
 c.rect(292,162,22,5,"y");c.hline(292,162,21,"v")
 c.rect(295,163,3,5,"t");c.rect(308,163,3,5,"t")
 c.hline(295,164,3,"w");c.hline(308,164,3,"w")
}
function crates(c,x,y,w,h){
 c.rect(x,y,w,h,"t");c.box(x,y,w,h,"y");c.hline(x,y,w,"Y")
 c.rect(x+4,y+3,w-8,3,"j");c.line(x+2,y+h-3,x+w-3,y+2,"y",2)
}
function tire(c,x,y){
 c.circ(x,y,10,"k");c.ring(x,y,9,"q");c.circ(x,y,6,"n");c.ring(x,y,5,"m")
 c.circ(x,y,3,"j");c.hline(x-3,y-6,6,"v")
}
sprite("hood",{w:46,h:8},c=>{
 c.poly([0,1,34,1,43,3,44,6,41,7,3,5],"k")
 c.line(1,2,39,4,"R",3);c.line(3,1,39,3,"o")
 c.hline(8,1,18,"f");c.line(16,4,36,5,"t")
})
sprite("truck",{w:152,h:60},c=>{
 // High-clearance utility pickup, faded flame red, pale roof.
 c.poly([1,23,58,23,61,4,65,1,96,1,116,22,147,24,149,44,5,44],"k")
 c.poly([3,24,60,24,63,4,94,3,114,23,144,25,147,42,4,42],"r")
 c.rect(2,24,135,10,"R");c.rect(2,22,55,3,"r");c.hline(3,22,53,"o")
 c.rect(9,18,24,4,"t");c.rect(11,19,19,2,"j")
 c.poly([65,5,94,5,111,22,64,22],"k")
 c.poly([69,7,92,7,106,21,69,21],"m")
 c.poly([73,7,91,7,96,11,78,11],"u");c.hline(73,7,19,"V")
 c.rect(71,13,4,9,"j");c.rect(75,17,3,5,"j");c.rect(96,15,3,7,"k")
 c.line(96,16,100,13,"k",2)
 c.hline(63,2,34,"h");c.rect(60,3,39,2,"w")
 c.line(98,5,116,22,"v",2);c.hline(116,22,29,"o")
 c.rect(3,30,140,3,"Y");c.hline(4,30,137,"f")
 for(let i=0;i<33;i++)c.hline(5+r(125),30+r(9),1+r(5),"r")
 for(let i of [58,65,107]){c.vline(i,23,19,"t");c.vline(i+1,24,17,"R")}
 c.rect(70,25,8,3,"j");c.hline(70,25,7,"w");c.rect(102,18,8,6,"q");c.hline(102,18,7,"v")
 c.rect(140,25,9,9,"j");c.rect(142,27,6,4,"f");c.hline(142,27,5,"h")
 c.rect(2,26,4,9,"B");c.hline(2,28,3,"z")
 c.rect(0,39,151,6,"m");c.hline(2,39,147,"u")
 for(let x of [24,125]){
   c.circ(x,46,14,"k");c.ring(x,46,14,"t");c.ring(x,46,12,"m")
   c.circ(x,46,8,"n");c.ring(x,46,7,"u");c.circ(x,46,5,"m")
   c.circ(x,46,2,"v");c.hline(x-4,38,8,"w")
 }
 c.rect(17,45,19,4,"q");c.rect(115,45,20,4,"q")
 c.rect(49,43,55,4,"k");c.hline(51,43,51,"n")
})
scene("workshop",{w:1220,h:216,bg:"k"},c=>{
 c.grad(0,28,1220,137,"jmaq","v",.5)
 for(let x=0;x<1220;x+=25){
   c.vline(x,32,134,"q")
   c.vline(x+1,32,134,"m")
   for(let y=50;y<165;y+=24)c.hline(x+3,y,21,"a")
 }
 c.rect(0,113,1220,51,"m");c.rect(0,111,1220,4,"y")
 for(let x=0;x<1220;x+=20)c.vline(x,117,38,"q")
 c.rect(0,154,1220,12,"j")
 for(let x of [10,120,235,352,473,592,742,886,1035,1208]){
   c.rect(x,15,10,151,"j");c.vline(x,37,124,"b");c.vline(x+8,36,128,"k")
   c.rect(x-4,148,17,18,"q");c.hline(x-3,148,14,"n")
 }
 for(let x=8;x<1200;x+=150){
   c.line(x,11,x+78,37,"n",3);c.line(x+78,37,x+150,11,"m",3)
   c.wire(x,36,x+158,36,8+r(20),"k")
 }
 c.rect(0,29,1220,9,"k");c.hline(0,30,1220,"n")
 for(let y of [41,46]){c.rect(3,y,1210,3,"q");c.hline(3,y,1210,"n")}
 for(let x of [98,236,388,657,834,959,1092]){
   c.vline(x-10,28,27,"k");c.vline(x+10,28,27,"k")
   c.rect(x-19,53,38,5,"k");c.hline(x-18,53,36,"n")
   c.hline(x-16,57,32,"u")
 }
 rot(c,2,48,1218,23,"q")
 // Shop. Broken windows, terminal, counter, half-empty shelves.
 for(let x of [140,260,380]){
   c.rect(x,68,78,43,"j")
   c.grad(x+3,71,72,37,"fYyba","v",.68)
   for(let i=0;i<74;i+=4){
     let h=8+r(20)
     c.line(x+i+3,108,x+i+4,108-h,"a",3)
     c.line(x+i+3,109-h,x+i+9,107,"a",3)
   }
   for(let i=0;i<5;i++)c.rect(x+i*18+2,69,2,40,"m")
   c.rect(x+1,79,76,2,"m");c.hline(x,109,78,"u")
   c.line(x+49,83,x+55,92,"w");c.line(x+55,92,x+46,101,"u")
   vines(c,x+4,68,25,18)
 }
 entrance(c,64)
 checkout(c,91)
 wallRack(c,199)
 c.rect(28,78,77,14,"x");c.text(35,81,"<<  08","w")
 // Store room. Bottles and a box of rounds on the packing table.
 crates(c,519,146,35,19);crates(c,552,142,26,23);crates(c,516,126,31,20)
 crates(c,674,146,35,19);crates(c,685,127,31,19)
 for(let x of [550,573,660,684])crates(c,x,71,22,18)
 c.rect(515,89,195,7,"j");c.hline(515,89,195,"v");c.hline(515,91,195,"m")
 c.line(516,130,552,95,"q",4);c.line(710,130,672,95,"q",4)
 c.rect(533,131,126,5,"k");c.rect(535,131,123,3,"y");c.hline(533,131,126,"v")
 for(let x of [542,647])c.rect(x,135,5,30,"q")
 c.rect(570,121,9,10,"t");c.hline(570,121,8,"Y")
 // Shop partitions are edge-on. Hinged leaves are drawn by the level.
 for(let x of [478,747]){
   c.rect(x-9,4,19,94,"k");c.rect(x-6,36,12,62,"m");c.vline(x-5,39,59,"n")
   c.rect(x-12,95,24,5,"j");c.hline(x-9,98,17,"Y")
   c.rect(x-11,160,21,5,"q")
 }
 // Workshop, old tools, overhead hoist, powerless roller door and exit.
 gate(c,819,81,101)
 for(let x of [785,795,805])for(let j=0;j<5;j++){c.rect(x-8,159-j*8,18,7,"j");c.hline(x-8,159-j*8,18,"n")}
 tire(c,785,153)
 c.rect(1045,84,72,53,"t");c.box(1045,84,72,53,"n")
 for(let i=0;i<8;i++){
   const x=1050+i*8,y=89+r(5)
   c.vline(x,y,12+r(24),"v");c.ring(x,y,2,"u");c.hline(x-1,y+12,3,"j")
 }
 c.rect(1043,136,76,29,"q");c.hline(1043,136,76,"w")
 for(let j=0;j<4;j++){c.rect(1054,140+j*6,46,4,"r");c.hline(1070,140+j*6,17,"Y")}
 c.rect(938,33,82,9,"m");c.hline(938,33,82,"u")
 c.vline(978,42,16,"n");c.ring(978,57,3,"w")
 c.rect(926,51,51,47,"j");c.grad(927,53,48,41,"fYt","v",.6)
 for(let x=935;x<978;x+=14)c.vline(x,53,41,"m")
 c.hline(927,72,48,"q");vines(c,923,51,31,23)
 for(let x of [894,1032]){
   c.rect(x-5,61,11,105,"k");c.rect(x-3,61,7,104,"m");c.vline(x-2,62,101,"u")
   c.rect(x-10,161,22,5,"j");c.hline(x-10,161,22,"n")
   for(let y=113;y<147;y+=8)c.line(x-3,y+4,x+2,y,"Y",3)
 }
 // Maintenance platform. The tyres sit on the rear track at 106,
 // the front tread is walkable at 112. The ladder continues above it.
 c.rect(833,106,244,8,"k");c.hline(834,106,242,"v")
 c.rect(835,107,239,5,"n")
 for(let x=837;x<1070;x+=6)c.line(x,107,x-3,110,"m")
 c.rect(830,112,246,7,"j");c.rect(830,112,246,2,"n");c.hline(830,112,245,"w")
 for(let x=834;x<1071;x+=12)c.line(x,117,x+4,113,"Y",4)
 c.rect(896,121,15,20,"m");c.rect(898,124,11,8,"j");c.rect(900,126,3,3,"B")
 for(let x of [842,862]){c.rect(x-2,75,5,93,"j");c.rect(x-1,76,3,91,"y");c.vline(x,77,89,"o")}
 for(let y=81;y<=165;y+=6){
   c.rect(843,y-1,19,3,"j");c.hline(843,y,19,"v");c.hline(843,y-1,18,"w")
 }
 c.hline(840,167,25,"k")
 for(let x of [842,862])c.rect(x-1,165,4,3,"t")
 entrance(c,1161,"r")
 c.rect(1134,80,54,13,"x");c.text(1141,84,">> 08","w")
 // Floor and cooling shadows
 c.rect(0,166,1220,40,"j");c.hline(0,166,1220,"u")
 for(let x=0;x<1220;x+=35){
   c.hline(x,168,33,"m")
   if(x<470)c.line(x,167,x+43,191,"q");else c.line(x,170,x-10,188,"q")
   c.hline(x,188,34,"q")
 }
 for(let i=0;i<410;i++)c.hline(r(1220),169+r(18),2+r(8),r(4)?"q":"m")
 c.rect(0,192,1220,24,"k");c.hline(0,192,1220,"m")
 for(let x of [0,114,460,672,1031,1194])foliage(c,x,168,24,10,1)
 supplies(c)
 c.rect(0,0,13,216,"k");c.rect(1204,0,16,216,"k")
})
