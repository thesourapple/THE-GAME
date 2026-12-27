// Highway 08 east. Origin 2060, shoes 170. Cargo centres in roadside.gd.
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

sprite("fuel_tin",{w:14,h:18,outline:"k"},c=>{
 c.box(4,0,9,5,"r");c.hline(5,0,7,"o")
 c.rect(1,1,3,4,"n");c.rect(0,0,4,2,"w")
 c.poly([0,4,4,3,12,3,14,6,14,17,0,17],"r")
 c.rect(1,5,10,11,"R");c.hline(1,4,10,"o");c.vline(1,6,9,"z")
 c.line(3,7,9,13,"r");c.line(3,13,9,7,"r");c.rect(5,9,3,3,"Y")
 c.hline(1,16,11,"o");c.vline(12,6,8,"B")
})
sprite("start_battery",{w:20,h:13,outline:"k"},c=>{
 c.rect(2,1,3,3,"R");c.hline(2,0,3,"f");c.rect(15,0,3,4,"u")
 c.rect(0,3,20,10,"m");c.hline(0,3,20,"w");c.hline(0,5,20,"j")
 c.rect(2,6,3,6,"B");c.rect(6,7,10,4,"o")
 c.vline(2,4,3,"f");c.hline(1,5,3,"f");c.hline(15,5,3,"V")
 c.hline(7,9,6,"t");c.rect(17,6,2,6,"n")
})
sprite("line_filter",{w:11,h:14,outline:"k"},c=>{
 c.rect(4,0,3,14,"u");c.vline(4,0,14,"w")
 c.rect(1,2,9,10,"n");c.rect(1,3,7,8,"Y");c.rect(2,3,3,8,"f");c.vline(2,3,7,"h")
 c.rect(1,5,9,3,"X");c.hline(1,5,7,"V")
 for(let y of [2,10]){c.hline(0,y,11,"v");c.hline(1,y,6,"w")}
})
function tyre(c,x){
 c.circ(x,151,13,"k");c.ring(x,151,11,"m");c.circ(x,151,8,"n")
 c.ring(x,151,6,"q");c.circ(x,151,3,"u");c.hline(x-4,143,7,"v")
 for(let dx of [-4,4]) c.rect(x+dx,150,2,2,"k")
}
function van(c){
 // A maintenance van with a stripped side hatch and a folding parts tray.
 c.ellipse(132,164,89,4,"j")
 c.poly([43,147,44,126,62,119,83,94,197,94,203,101,203,153,44,153],"k")
 c.poly([45,130,46,127,64,120,84,96,197,96,201,101,201,145,45,145],"u")
 c.hline(84,96,113,"w");c.rect(87,98,111,4,"v");c.rect(43,135,160,11,"x")
 c.hline(48,134,153,"V");c.hline(48,137,144,"X");c.rect(43,145,161,7,"m")
 c.rect(96,90,47,5,"j");c.hline(97,90,45,"n")
 for(let i of [101,128])c.rect(i,91,10,2,"r")
 c.poly([69,119,85,100,100,100,100,120,69,120],"k")
 c.poly([73,117,86,102,96,102,96,117],"m")
 c.poly([79,110,86,102,96,102,96,107],"n")
 c.line(67,121,88,97,"w");c.rect(66,118,11,4,"j")
 c.vline(101,100,48,"q");c.vline(70,123,16,"n");c.rect(90,122,8,2,"q")
 c.rect(45,130,10,5,"t");c.hline(45,131,9,"f");c.rect(39,146,15,6,"n")
 c.rect(198,126,5,12,"B");c.rect(198,128,4,3,"R")
 for(let x of [74,171]){c.circ(x,151,16,"q");tyre(c,x)}
 c.rect(112,106,24,23,"x");c.rect(122,110,4,15,"w");c.rect(116,115,16,5,"w")
 c.rect(144,102,47,27,"m");c.rect(146,104,43,23,"j")
 c.rect(147,105,41,4,"t");c.hline(148,115,40,"n")
 for(let i of [149,154,170,178]) { c.rect(i,116,4,9,"b");c.hline(i,116,4,"f") }
 for(let x of [156,165,182])c.vline(x,106,6,"u")
 c.poly([141,101,146,94,199,94,192,101],"m");c.hline(146,94,53,"w")
 c.hline(142,100,51,"u");c.line(192,101,189,109,"t")
 c.rect(144,128,46,4,"n");c.hline(143,128,47,"v")
 for(let j=0;j<23;j++){let i=102+r(40);c.hline(i,141+r(6),2+r(5),"t")}
 c.rect(175,140,39,22,"k");c.rect(176,141,37,17,"r")
 for(let y of [141,146,151]){c.rect(178,y,33,4,"R");c.hline(188,y,13,"Y")}
 c.rect(174,140,41,3,"n");c.hline(174,140,41,"w")
 for(let x of [180,208])c.circ(x,162,3,"k")
 c.rect(169,135,11,5,"t");c.hline(169,135,11,"Y")
}
function power(c){
 // Sun-faded generator under a leaning sheet-metal canopy.
 for(let x of [404,577]){
  c.rect(x,61,7,105,"m");c.vline(x,64,99,"v");c.rect(x-4,155,16,10,"q")
  c.line(x,97,x+24,66,"n",3)
 }
 c.rect(394,55,211,11,"j");c.hline(393,54,211,"w");c.hline(393,55,211,"n")
 for(let i=0;i<210;i+=6)c.rect(394+i,56,4,5,"u")
 c.rect(467,66,43,3,"m");c.hline(469,68,39,"v")
 c.wire(408,64,577,67,23,"j");c.wire(410,70,463,93,10,"m")
 c.rect(422,149,143,16,"j");c.rect(421,150,145,4,"n");c.hline(421,149,143,"v")
 c.rect(442,83,9,15,"j");c.rect(443,81,13,4,"n");c.hline(444,81,11,"u")
 c.rect(425,94,111,55,"k");c.rect(427,96,107,48,"y")
 c.rect(429,97,103,8,"Y");c.hline(428,95,104,"f")
 c.rect(431,104,46,34,"t")
 for(let j=106;j<138;j+=4){c.hline(433,j,42,"n");c.rect(433,j+1,41,2,"j")}
 c.rect(481,99,2,43,"r");c.rect(487,106,28,16,"m")
 c.rect(489,108,15,7,"k");c.hline(490,109,8,"u");c.rect(508,109,4,4,"R")
 c.circ(505,114,1,"B");c.rect(519,106,10,35,"t")
 c.poly([500,124,506,137,494,137],"f");c.vline(500,129,4,"r");c.px(500,135,"r")
 for(let x of [428,520])c.rect(x,144,12,5,"q")
 c.wire(521,117,546,136,8,"B");c.wire(522,128,558,136,8,"k")
 for(let x=427;x<530;x+=2+r(12))c.vline(x,140-r(6),2+r(4),"t")
 c.rect(536,151,26,4,"q");c.hline(536,151,26,"Y")
}
scene("east_verge",{w:824,h:172},c=>{
 for(let x of [116,369,668]){
  c.rect(x,15,6,149,"q");c.vline(x,17,146,"n");c.rect(x-15,24,36,4,"j")
  for(let i of [-10,14]){c.rect(x+i,19,3,5,"m");c.hline(x+i,19,3,"v")}
  c.rect(x-1,120,9,22,"k");for(let y=121;y<138;y+=6)c.line(x-1,y+4,x+5,y,"Y",2)
 }
 for(let [a,b] of [[-18,116],[116,369],[369,668],[668,881]]){
  c.wire(a,20,b,20,28,"j");c.wire(a+14,24,b+14,24,36,"m")
 }
 for(let x=276;x<684;x+=54){
  c.rect(x,107,5,58,"m");c.vline(x,108,54,"u")
  c.line(x,110,x+54,110,"j",2)
  for(let i=0;i<54;i+=9){
   c.line(x+i,112,x+i+24,160,"m");c.line(x+i,112,x+i-24,160,"m")
  }
 }
 for(let i=0;i<28;i++)foliage(c,16+r(755),165,26+r(16),11+r(17),1)
 van(c);power(c)
 c.rect(631,95,4,70,"j");c.rect(605,78,60,27,"x");c.box(606,79,58,25,"u")
 // Route plate at the queue. Lettering is baked into the metal.
 c.hline(608,79,51,"v");c.hline(606,104,57,"q")
 c.rect(644,83,17,16,"m");c.box(644,83,17,16,"v");c.text(647,87,"08","f")
 const letters=[[17,17,21,21,21,21,31],[14,17,17,17,17,17,14],[15,16,16,16,16,16,15],[15,16,16,16,16,16,15],[31,16,16,30,16,16,31]]
 letters.forEach((glyph,i)=>glyph.forEach((bits,j)=>{
  for(let b=0;b<5;b++)if(bits&(16>>b))c.px(610+i*6+b,87+j,"w")
 }))
 c.hline(617,98,23,"u");c.hline(609,99,20,"m")
 c.rect(606,101,8,3,"t");c.hline(609,101,8,"y");c.hline(654,80,7,"n")
 for(let [x,y] of [[608,81],[660,81],[609,100],[661,101]]){
  c.rect(x,y,2,2,"m");c.px(x,y,"V")
 }
 for(let i of [17,45,80,130,211,259,292,340,366,385,414,454,557,588,640,714]){
  foliage(c,i,166,18+r(16),5+r(10),2)
 }
})
sprite("near_fence",{w:106,h:46},c=>{
 for(let x of [12,86]){c.rect(x,9,7,34,"k");c.rect(x+1,10,3,31,"m");c.hline(x,10,6,"n")}
 c.poly([0,7,98,1,104,15,6,22],"j")
 c.line(2,8,99,2,"n",4);c.line(2,8,99,2,"u")
 c.line(5,17,101,11,"m",4)
 for(let x=19;x<90;x+=20)c.line(x,8,x+3,13,"r",3)
 foliage(c,4,43,27,13,0);foliage(c,61,44,36,9,0)
})
