// Ground Control / the service bay. Build with pxl, then copy the three PNGs
// from sprites/ to side/. All shapes are drawn on the gameplay pixel grid.
pal({
 k:"#10141f",j:"#1c202b",s:"#2e3440",S:"#465463",g:"#687789",G:"#9ca7ac",
 W:"#f6ebc9",w:"#d9bd94",F:"#ffdf91",f:"#d3934d",b:"#845341",B:"#4e3230",
 h:"#381d26",d:"#692931",r:"#963933",R:"#b74c38",o:"#d56847",O:"#ed9864",
 a:"#242b32",n:"#313f4a",u:"#405868",c:"#628392",C:"#94b1b7",t:"#655758",
 z:"#171721",Z:"#262631",q:"#383945",p:"#504949",v:"#80827b",V:"#bbb4a3"
})
ramps("kjsSgGW","hdrRoOW","knucCW","kBbfFW")

// Door latch, glass, petrol flap, bonnet and hubs share gameplay anchors
// with the old truck. Changing the bodywork doesn't move a repair point.
sprite("bay_pickup",{w:150,h:60},c=>{
 c.rect(7,32,131,12,"k"); c.rect(20,44,107,3,"j")
 c.rect(37,46,31,2,"s"); c.rect(46,48,14,1,"k")
 c.poly([55,23,59,3,62,1,95,1,98,2,118,20,144,22,147,26,148,39,142,42,4,42,1,39,1,23],"h")
 c.poly([57,24,61,3,96,3,114,20,143,23,146,26,146,38,3,38,3,24],"r")
 c.rect(59,1,38,3,"o"); c.hline(62,0,33,"O"); c.hline(63,0,19,"W")
 c.rect(58,4,40,1,"d"); c.line(97,3,115,20,"O",2); c.line(99,4,115,19,"W")
 c.poly([61,21,63,5,95,5,111,20,111,22],"k")
 c.poly([65,6,94,6,108,20,64,20],"n")
 c.poly([66,6,94,6,101,13,64,11],"u")
 c.poly([74,6,86,6,100,17,88,16],"c")
 c.poly([88,6,91,6,101,15,98,14],"C")
 c.poly([65,19,66,9,69,8,74,9,75,13,78,14,79,20],"j")
 c.line(98,19,101,15,"k",2); c.line(99,14,104,18,"k")
 c.rect(65,20,47,2,"j"); c.vline(95,7,13,"a"); c.vline(96,8,11,"v")
 c.rect(59,12,2,8,"O"); c.rect(1,21,55,3,"h")
 c.hline(3,21,51,"w"); c.hline(3,22,52,"B")
 c.hline(116,20,25,"O"); c.hline(115,21,30,"W")
 c.rect(3,24,141,9,"R"); c.hline(4,24,51,"o"); c.hline(62,24,77,"o")
 c.hline(115,22,24,"o")
 c.hline(6,31,49,"r");c.hline(62,31,41,"r");c.hline(106,31,34,"r")
 c.rect(6,36,138,5,"d"); c.hline(36,40,73,"B"); c.hline(37,41,73,"v")
 for (let x of [56,59,104]){
   c.vline(x,22,18,"d"); c.vline(x+1,23,13,"o"); c.vline(x,36,5,"h")
 }
 c.hline(63,26,8,"j"); c.hline(64,25,6,"V")
 c.rect(99,18,4,5,"k"); c.rect(100,15,7,5,"s"); c.rect(100,15,6,1,"G")
 c.rect(106,16,1,3,"g"); c.hline(105,23,5,"h")
 c.rect(1,25,4,9,"h"); c.rect(2,25,2,6,"o"); c.rect(2,26,2,2,"O")
 c.rect(2,32,2,2,"w"); c.rect(141,25,7,11,"j")
 c.rect(142,26,5,5,"V"); c.rect(143,26,4,3,"W"); c.rect(142,32,4,2,"f")
 for(const x of [0,139]){
   c.rect(x,36,11,6,"k"); c.rect(x+1,36,9,4,"S"); c.hline(x+1,36,9,"G")
   c.hline(x+2,37,4,"V"); c.rect(x+2,39,6,1,"a")
 }
 for(const x of [24,125]){
   c.poly([x-16,42,x-14,34,x-9,30,x+8,30,x+14,34,x+16,42],"B")
   c.poly([x-15,43,x-13,35,x-9,31,x+8,31,x+13,35,x+15,43],"k")
   c.hline(x-8,29,16,"O"); c.line(x-14,34,x-9,30,"o")
   c.line(x+9,30,x+14,34,"R")
   c.circ(x,46,13,"k"); c.circ(x,46,11,"j"); c.ring(x,46,10,"a")
   c.circ(x,46,8,"s"); c.circ(x,46,7,"g"); c.ring(x,46,6,"S")
   c.circ(x,46,5,"s"); c.hline(x-3,39,6,"V"); c.hline(x-2,52,5,"G")
   for(let i=0;i<6;i++){
     let a=i*Math.PI/3
     c.rect(x-1+Math.round(Math.cos(a)*4),45+Math.round(Math.sin(a)*4),2,2,"k")
   }
   c.circ(x,46,2,"g"); c.hline(x-1,45,3,"V")
   c.hline(x-4,59,9,"k")
 }
 // Blistered paint along the lower pinch weld. Only a few chips reach
 // the unbroken side panels. The lip of the wheel well stays dark.
 const iron="#492930",oxide="#81402c",dust="#a55b38",edge="#c6804c"
 c.hline(40,39,69,"#632d2a");c.hline(42,40,67,"#59312b")
 for(let [x,y,w] of [[38,38,8],[44,39,9],[53,37,5],[57,39,12],[70,40,7],
       [79,40,5],[90,38,9],[98,39,8],[105,37,5]]){
   c.poly([x,y+2,x+1,y,x+3,y-1,x+w-1,y+1,x+w,41,x+1,41],oxide)
   c.hline(x+1,y,Math.min(w-1,4),dust);c.px(x+2,y-1,edge)
   c.hline(x+1,40,w-2,iron);c.px(x+w-1,39,iron)
 }
 for(const x of [24,125]){
   for(const d of [-1,1]){
     for(let [u,v,w] of [[8,29,3],[11,30,2],[12,31,2],[13,32,2],[14,33,2],[15,35,2],[15,37,2]]){
       const k=x+u*d
       c.rect(k-(d<0?w-1:0),v,w,2,oxide)
       c.px(k,v+1,iron)
       if((u+x+d)%3)c.px(k+d,v,dust)
     }
     c.px(x+13*d,31,edge);c.px(x+15*d,34,dust)
   }
   const d=x===24?1:-1
   c.line(x+5*d,29,x+9*d,29,oxide);c.px(x+9*d,28,dust);c.px(x+10*d,28,edge)
 }
 c.hline(46,34,3,oxide);c.px(46,33,dust)
 c.hline(96,35,3,oxide);c.px(96,34,dust);c.px(101,37,iron)
 c.hline(113,26,7,"d"); c.hline(114,26,5,"V")
})

// Exterior view, positioned behind the glass. Far ridges, trees, power
// cables and the dusty access road have progressively stronger contrast.
pal({A:"#aec6ce",D:"#c3d2ce",E:"#dfdeca",H:"#f7e6c7",I:"#ffeac1",J:"#fff2d1",
 K:"#e2c7a8",L:"#d7b591",M:"#c4ab91",N:"#b3a490",P:"#90887a",Q:"#74756c",
 T:"#aa9371",U:"#d4af75",X:"#99805e",Y:"#646563",m:"#b8b489",e:"#efcf91"})
sprite("bay_view",{w:600,h:152},c=>{
 let seed=77
 const rnd=n=>{seed=(Math.imul(1664525,seed)+1013904223)>>>0;return Math.floor(seed/4294967296*n)}
 c.grad(0,0,600,87,"AADEHIJJ", "v",0)
 c.rect(0,87,600,65,"K")
 for(let i=0;i<29;i++){
   let x=rnd(568),y=24+rnd(39)
   c.hline(x,y,8+rnd(20),"H"); c.hline(x+3,y-1,rnd(14),"H")
 }
 c.circ(248,64,13,"J")
 for(const [y,col] of [[78,"K"],[88,"M"]]){
   let ridge=[]
   for(let i=0;i<=60;i++)ridge.push(i*10,Math.round(y+5*Math.sin(i*0.55+y)+5*Math.cos(i*0.23)-rnd(3)))
   c.poly([...ridge,600,116,0,116],col)
 }
 for(let x=0;x<600;x+=13+rnd(12)){
   let y=87+rnd(22),w=22+rnd(44)
   c.rect(x,y,w,30,"N"); c.hline(x,y,w,"K")
   if(rnd(3)==0)c.rect(x+5,y-4,8,4,"N")
 }
 function tree(x,y,sz,col,light){
   c.line(x,y,x+2,y-sz,col,2)
   for(let i=0;i<10;i++){
     let xx=x+rnd(32)-15,yy=y-sz+rnd(16)
     c.line(x,y-Math.floor(sz*.25),xx,yy,col)
     c.ellipse(xx,yy,8,6,col)
     for(let j=0;j<8;j++){
       let xx1=xx+rnd(18)-9,yy1=yy-rnd(6)
       c.ellipse(xx1,yy1,1+rnd(4),1+rnd(2),j<6?col:light)
     }
   }
 }
 for(const x of [26,52,109,155,171,287,311,390,426,490,516,577])tree(x,126,35+rnd(25),"T","U")
 for(let x=77;x<600;x+=134){
   c.rect(x,59,2,68,"P");c.hline(x-6,63,15,"P");c.hline(x-5,65,11,"P")
   for(const xx of [-5,0,6])c.vline(x+xx,60,3,"P")
   for(let i=0;i<134;i++){
     let y=Math.round(62+10*Math.sin(i*Math.PI/134))
     c.px(x+i,y,"P");c.px(x+i,y+3,"M")
   }
 }
 c.rect(0,122,600,30,"L"); c.rect(0,127,600,9,"H")
 c.hline(0,127,600,"J");c.hline(0,136,600,"M")
 for(let i=0;i<26;i++)c.hline(rnd(580),128+rnd(19),rnd(20),"K")
 for(let x=0;x<600;x+=24)c.rect(x,106,2,18,"P")
 c.hline(0,108,600,"P");c.hline(0,109,600,"U")
 for(const x of [131,362,478])tree(x,129,53,"Q","T")
 for(let x=3;x<590;x+=22){
   if(x>174&&x<305)continue
   c.ellipse(x,122,12,3+rnd(5),"T"); c.hline(x,125,10,"X")
 }
 c.poly([160,125,164,117,182,114,197,104,223,104,233,114,251,117,254,125],"P")
 c.poly([187,114,199,106,207,106,207,114],"K")
 c.poly([210,106,221,106,229,114,210,114],"H")
 c.hline(166,118,82,"U");c.hline(195,103,28,"H")
 for(const x of [180,235]){c.circ(x,125,6,"Y");c.circ(x,125,3,"P")}
})

// Props atlas. The lower row is on the camera side of the gameplay plane.
pal({i:"#373f32",l:"#586043",m:"#818149",y:"#b0a85b",L:"#d5bb66"})
sprite("bay_trim",{w:480,h:464},c=>{
 // 76 x 79. Scuffed steel cabinet with a missing drawer and bench vice.
 c.rect(1,8,74,41,"j");c.rect(2,9,72,39,"n")
 for(let y=11;y<44;y+=4)for(let x=5;x<74;x+=5)c.px(x,y,"a")
 for(let i=0;i<6;i++){
   let x=8+5*i,y=26-i
   if(i==2||i==4)continue
   c.vline(x,15,y-14,"g"); c.rect(x-1,13,3,3,"G");c.px(x,13,"n")
   c.hline(x-1,y,3,"g");c.px(x,14,"n")
 }
 c.hline(5,12,31,"S"); c.hline(32,27,12,"k");c.vline(34,17,15,"w")
 c.rect(31,15,8,3,"G");c.hline(36,17,3,"a")
 c.rect(39,12,9,12,"V");c.hline(41,15,5,"g");c.hline(41,17,4,"g");c.px(43,12,"r")
 c.rect(52,13,19,12,"j");c.rect(53,14,17,9,"d")
 c.text(54,16,"OIL","w");c.rect(66,17,2,3,"f")
 c.rect(1,7,74,3,"k");c.hline(1,7,74,"g");c.hline(2,10,69,"S")
 for(let x of [12,67]){
   let y=x%3<1?32:35
   c.rect(x,y,4,10,"s");c.rect(x+1,y-2,2,3,"g")
   c.rect(x,y+2,3,5,x%2?"b":"u");c.hline(x,y+2,3,"V")
 }
 c.rect(20,39,10,4,"j"); c.rect(18,36,12,4,"S");c.hline(19,36,10,"G")
 c.rect(17,34,5,3,"g");c.rect(27,34,4,3,"v")
 c.vline(14,37,7,"s");c.hline(14,39,4,"s")
 c.rect(1,44,74,34,"a"); c.rect(0,43,76,3,"p");c.hline(0,43,76,"w")
 c.rect(4,48,36,27,"d"); c.rect(5,48,34,26,"r")
 for(let i=0;i<5;i++){
   c.hline(5,49+i*5,34,"h");c.hline(10,50+i*5,22,"V")
   c.hline(10,51+i*5,22,"B")
 }
 c.rect(5,60,34,6,"h");c.rect(5,65,34,5,"R");c.hline(5,65,34,"o")
 c.hline(10,66,22,"V");c.rect(19,64,5,8,"u");c.rect(20,64,2,6,"c")
 c.rect(5,51,32,5,"j");c.hline(5,51,32,"h");c.hline(6,55,31,"B")
 c.line(25,52,32,54,"v");c.hline(12,53,5,"s")
 c.line(45,54,54,51,"k");c.line(44,56,54,53,"g");c.line(44,56,44,70,"S",2)
 for(let x of [43,59]){
   c.rect(x,48,15,26,"S");c.hline(x,48,14,"v");c.rect(x+3,51,8,2,"j")
   c.hline(x+4,51,6,"G");c.vline(x,55,18,"n")
 }
 // Service exit. A frosted glazing panel and a painted wayfinding symbol.
 c.rect(81,19,44,69,"k");c.rect(82,19,42,68,"S");c.hline(82,19,42,"V")
 c.rect(84,21,38,67,"j");c.rect(86,23,35,64,"u")
 c.vline(87,24,62,"c");c.hline(87,23,33,"c")
 c.rect(90,28,27,25,"j");c.grad(91,29,25,22,"wVvgS","v",0)
 c.poly([93,29,104,29,91,42,91,31],"W")
 c.line(91,48,110,29,"V"); c.hline(91,38,25,"a"); c.vline(103,29,22,"a")
 c.hline(90,53,27,"c");c.rect(89,73,29,11,"s")
 c.rect(90,74,27,9,"S");c.hline(90,74,27,"v")
 c.rect(112,56,6,8,"s"); c.rect(108,58,9,2,"W");c.hline(108,59,9,"v")
 // Shop bay numbers on a faded enamel sign.
 for(let i=0;i<2;i++){
   let y=25*i
   c.rect(130,y,42,22,"B");c.rect(131,y+1,40,20,"r")
   c.hline(131,y+1,40,"O");c.text(141,y+4,i?"02":"01","W",{scale:3,gap:1})
   c.rect(133,y+4,2,2,"w");c.rect(167,y+16,2,2,"w")
 }
 // Wall-mounted fire extinguisher in a steel cradle, with pressure dial.
 c.rect(137,61,16,46,"j");c.rect(138,62,14,44,"s")
 c.rect(138,62,14,13,"d");c.rect(139,62,12,12,"r")
 c.rect(143,66,4,6,"W");c.hline(142,64,5,"W");c.vline(148,65,4,"w")
 c.rect(143,78,4,6,"k");c.line(139,78,149,79,"V",2)
 c.line(148,79,154,82,"k",2);c.vline(154,82,15,"k",2)
 c.rect(152,91,4,8,"j");c.hline(152,91,4,"g")
 c.circ(145,87,6,"d");c.rect(139,86,13,22,"d")
 c.rect(140,86,10,20,"r");c.rect(141,85,7,21,"R");c.vline(141,86,20,"o")
 c.rect(141,89,8,10,"V");c.rect(142,91,6,2,"b");c.hline(142,95,5,"S")
 c.circ(145,82,3,"j");c.circ(145,82,2,"W");c.px(144,82,"j")
 c.hline(138,101,15,"s");c.hline(139,108,13,"k")
 // Tyres: two flats and a third leaning against them. Cool foreground.
 for(let y of [112,101]){
   c.ellipse(22,y+8,20,5,"k"); c.rect(2,y,41,9,"k")
   c.ellipse(22,y,20,5,"s"); c.ellipse(22,y,14,3,"k")
   c.hline(12,y-4,21,"S"); c.hline(16,y-5,11,"v")
   for(let x=4;x<39;x+=4)c.line(x,y+4,x+2,y+9,"j")
 }
 c.ellipse(43,109,14,17,"j"); c.ellipse(39,109,13,17,"s")
 c.ellipse(43,109,13,17,"k"); c.ellipse(44,109,9,12,"j")
 c.ellipse(43,109,8,11,"k"); c.line(30,96,36,92,"g")
 c.hline(36,92,8,"v");c.hline(42,97,5,"S");c.line(46,98,51,105,"S")
 for(let i=0;i<4;i++)c.line(26+i%2,104+i*4,29+i%2,102+i*4,"j")
 // Silhouette of the oil cart with a hanging shop towel.
 c.rect(71,101,3,22,"k");c.rect(111,101,3,23,"k")
 c.rect(81,90,18,12,"B"); c.box(85,86,9,7,"B");c.hline(82,90,17,"b")
 c.rect(78,86,2,13,"j");c.rect(77,89,4,12,"s");c.rect(101,94,9,8,"t")
 c.rect(68,99,48,7,"k"); c.hline(68,99,48,"g");c.hline(69,100,46,"p")
 c.rect(68,119,48,6,"k"); c.hline(68,119,48,"s")
 c.rect(78,112,12,7,"j");c.rect(93,114,15,5,"s");c.hline(93,114,15,"S")
 c.rect(92,99,9,13,"s");c.rect(94,99,5,15,"n");c.hline(92,99,9,"g")
 c.vline(100,100,8,"S")
 // Creeper hanging from a broken transom. Each branch carries a cluster
 // of lit leaves on one side and a single cool shadow below.
 for(const [x,y,h,lean] of [[205,2,12,6],[214,1,24,4],[221,3,10,5],
     [230,1,32,-7],[238,1,23,-5],[246,3,16,3],[257,1,9,-2],[264,1,15,3],[273,3,7,-2]]){
   let a=x,b=y
   for(let j=0;j<h;j+=4){
     const xx=x+Math.round(j*lean/h)+Math.round(2*Math.cos(j*.6+x))
     c.line(a,b,xx,y+j+4,"i")
     const d=(j+x)%7<3?1:-1
     c.poly([xx,y+j,xx+d*6,y+j+1,xx+d*4,y+j+5,xx,y+j+3],"i")
     c.rect(xx+(d<0?-4:0),y+j,4,3,j<9?"l":"m")
     c.hline(xx+(d<0?-5:1),y+j,3,j<9?"m":"y")
     if((x+j)%3)c.hline(xx,y+j+4,2,"l")
     a=xx;b=y+j+4
   }
 }
 // Grass growing in a sill joint. Dry leaves along the wall.
 for(let i=0;i<36;i++){
   const x=210+(i*13)%59, y=74-(i*3)%8
   const h=3+Math.floor((Math.sin(i)+1)*6),dx=i%11-5
   c.poly([x-3,76,x+dx,y-h,x+2,75],"i")
   c.line(x,74,x+dx,y-h,i%3?"l":"m")
   c.hline(x+dx,y-h,2,"y")
 }
 c.rect(212,74,57,2,"i")
 for(let [x,y] of [[205,77],[238,78],[260,76],[269,79],[277,77]]){
   c.hline(x,y,6,"B");c.hline(x+2,y-1,3,"f")
 }
 // Coiled air line and a battered compressor. Keep fuel cans for pickups.
 c.rect(209,98,6,20,"s")
 for(let i=0;i<3;i++){
   c.ellipse(216+i*9,112,12,9,"a",true);c.ellipse(216+i*9,113,12,9,"s",true)
 }
 c.hline(204,122,47,"s");c.hline(219,123,30,"a")
 c.line(244,100,250,116,"j",2);c.hline(241,100,5,"v")
 c.circ(252,121,3,"k");c.circ(252,121,1,"v");c.vline(268,118,6,"a")
 c.rect(249,109,21,11,"a");c.ellipse(249,114,5,5,"a");c.ellipse(270,114,4,5,"a")
 c.rect(249,109,21,9,"u");c.ellipse(249,113,4,4,"S");c.ellipse(270,113,3,4,"S")
 c.hline(248,110,22,"c");c.hline(252,110,9,"C")
 c.rect(253,100,14,9,"a");c.rect(256,102,9,5,"s")
 c.hline(255,101,10,"g");c.circ(270,105,3,"a");c.circ(270,105,2,"w");c.px(270,105,"j")

  // Scrapyard vehicles. Shape the negative space of each missing panel.
  // The bottom row is the contact line, including the feet of the stands.
  function anchor(x,y){
    return {
      r:(a,b,w,h,k)=>c.rect(a+x,b+y,w,h,k),
      l:(a,b,d,e,k,w=1)=>c.line(a+x,b+y,d+x,e+y,k,w),
      p:(points,k)=>c.poly(points.map((v,i)=>v+(i%2?y:x)),k),
      o:(a,b,s,k)=>c.circ(a+x,b+y,s,k)
    }
  }
  {
    // Faded blue two-door, stripped front end and missing driver's door.
    const {p,r,l,o}=anchor(0,130)
    const dark="#30333d", trim="#4b4d51", matte="#666569", seal="#363e49"
    const blue="#53717c", wash="#749198", sun="#b4bbb0", oxide="#905c46", copper="#b7825d"
    r(9,36,121,6,dark);r(44,42,52,2,trim)
    p([5,34,8,24,40,19,63,5,70,3,100,3,106,5,123,20,138,22,140,34,133,39,6,39],dark)
    p([6,32,10,24,41,20,63,6,70,4,103,4,123,21,137,23,138,34,8,37],blue)
    r(67,3,36,2,sun);l(42,19,64,5,sun,2);l(103,4,121,19,wash,2)
    r(67,5,35,1,wash);r(66,3,17,1,"w");l(49,15,64,5,"w")
    p([46,20,66,6,101,6,117,20],seal)
    p([50,19,67,7,79,7,79,19],"v")
    p([51,19,66,8,74,8,59,19],"V")
    p([86,8,99,8,111,19,85,19],"#596471")
    p([86,8,95,8,102,16,86,13],"#819194")
    p([86,8,90,8,97,14,93,14],sun)
    r(83,7,2,14,trim);r(87,19,28,1,sun)
    // Torn driver's side, far seat visible in the gap.
    p([46,23,68,7,81,7,81,37,48,37],dark)
    p([52,21,69,8,79,8,79,21],"#8f8780")
    p([53,20,68,9,70,9,62,20],"w")
    p([65,30,70,18,75,17,77,22,75,32,74,35,58,35,58,31],"#69534d")
    r(70,13,6,5,trim);r(70,13,5,1,copper);l(70,18,65,30,copper,2)
    r(57,30,10,2,oxide);l(54,26,52,19,seal,2);l(49,21,56,17,trim,2)
    r(48,36,33,2,blue);r(50,36,29,1,wash);r(49,38,29,2,oxide)
    r(82,21,41,3,wash);r(86,21,36,1,sun);r(117,20,17,2,sun)
    r(82,27,51,2,seal);r(84,30,52,4,"u");r(86,34,15,3,oxide)
    r(132,24,6,5,oxide);r(134,25,4,2,copper);r(128,32,13,4,trim);r(129,32,11,1,sun)
    // Wheel arches, corroded rotors and a pair of axle stands.
    for(let x of [28,111]){
      p([x-16,40,x-14,32,x-8,26,x+8,26,x+15,32,x+16,40],oxide)
      p([x-14,42,x-13,33,x-7,27,x+7,27,x+13,33,x+14,42],dark)
      l(x-8,26,x+7,26,copper);l(x-13,30,x-8,26,wash)
      l(x,30,x-1,39,matte,2);l(x-6,42,x+5,40,trim,2)
      o(x,40,7,dark);o(x,40,6,matte);o(x,40,5,trim);o(x,40,3,oxide);o(x,40,2,dark)
      l(x-3,35,x+2,35,sun);r(x-2,39,2,2,copper)
    }
    for(let x of [48,90]){
      r(x-1,38,3,9,trim)
      p([x-6,53,x-2,44,x+2,44,x+6,53],dark)
      l(x-4,51,x-1,45,copper,2);l(x+1,45,x+4,51,oxide,2)
      r(x-6,52,13,2,dark)
    }
    // Exposed frame rail, air filter housing and the broken left headlight.
    r(3,24,13,9,seal); r(4,26,7,4,trim); r(5,27,5,2,dark)
    r(2,34,11,3,trim); r(2,34,9,1,matte)
    r(10,22,31,3,dark);r(20,19,13,5,trim);r(21,18,9,2,matte)
    l(16,23,22,19,trim,2);r(36,20,6,3,oxide);r(11,24,30,1,wash)
    l(8,36,6,45,trim);l(6,45,12,47,trim);l(12,47,15,39,trim)
    for(let [x,y,d] of [[14,24,4],[36,25,5],[43,31,3],[84,28,6],[94,25,4],[119,24,4],[116,27,3]]){
      r(x,y,d,2,oxide);r(x+2,y,2,1,copper)
    }
  }
  {
    // Front view, a sun-bleached ochre van. Open bonnet over the empty
    // radiator mount, one lamp, one tyre, wooden blocks on the other side.
    const {p,r,l,o}=anchor(149,128)
    const shadow="#2e303a", trim="#4e4847", paint="#916243", light="#bd895a"
    const steel="#716965", glass="#4c5861", glint="#a29984"
    p([6,44,7,10,12,5,62,4,69,10,76,27,78,50,67,54,8,54],shadow)
    p([7,42,9,11,14,6,61,6,68,12,72,28,75,46,7,49],paint)
    r(13,5,49,2,light);r(21,4,40,1,glint)
    p([11,26,13,9,61,9,67,26],shadow)
    p([13,25,15,11,59,11,64,25],glass)
    p([15,20,16,12,44,12,29,20],"#6a7072")
    p([17,18,18,12,26,12,20,18],glint)
    l(39,10,38,24,shadow,2)
    r(50,16,8,8,trim);l(27,23,36,15,trim);l(50,23,58,13,trim)
    r(5,23,4,9,trim);r(2,19,6,8,shadow);r(3,19,5,2,steel)
    r(69,24,6,2,trim);r(73,18,5,9,shadow)
    r(9,42,11,21,shadow);r(11,50,5,11,trim);r(9,62,12,2,shadow)
    r(56,53,18,11,trim);r(55,53,19,4,paint);r(57,59,19,3,paint)
    r(56,53,17,1,glint);r(58,58,14,1,light)
    r(8,28,66,21,shadow);r(22,33,37,14,trim)
    for(let i=0;i<5;i++)r(25,34+i*2,29,1,steel)
    r(32,32,2,14,shadow);r(49,32,1,14,shadow)
    l(9,37,16,28,paint,2);l(67,29,72,39,paint,2)
    r(7,38,15,10,paint);r(58,37,16,11,paint);r(6,40,13,8,trim)
    o(65,42,5,shadow);o(65,42,4,glint);r(62,40,6,2,"V")
    o(13,43,5,shadow);o(13,43,3,trim);r(10,41,6,1,steel)
    r(17,48,48,2,trim);r(8,50,14,2,steel);r(56,50,20,2,steel)
    r(30,51,16,2,steel);r(31,52,13,1,trim)
    // Raised bonnet, bent on its right corner, with two inset stiffeners.
    p([16,31,10,17,13,15,65,15,70,18,63,31],trim)
    p([17,29,12,17,65,17,69,19,62,29],"#704c39")
    p([18,28,15,19,35,19,29,27],trim)
    p([46,27,43,19,64,19,61,28],trim)
    l(13,15,65,15,light,2);l(66,16,70,18,light)
    r(17,28,46,2,paint);r(21,29,37,1,light)
    l(63,28,60,38,steel);l(18,30,20,37,steel)
    l(45,46,50,55,shadow);l(50,55,54,51,shadow)
  }
  {
    // A root mat in the crack by the service door. Its bottom falls
    // two pixels onto the slab, including the handful of dead leaves.
    const {p,l,r}=anchor(241,130)
    p([1,20,6,18,21,17,30,18,38,17,39,21,25,23,7,22],"j")
    p([4,20,14,16,34,17,38,20,27,22,13,21],"p")
    for(const [x,h,dx] of [[5,5,-3],[9,10,-1],[11,7,3],[15,13,-4],[17,5,-3],[20,8,4],
          [24,14,0],[28,11,-2],[30,16,5],[32,9,5],[35,7,-1],[37,12,1]]){
      p([x-3,20,x+dx,20-h,x+2,20],"i")
      l(x,19,x+dx,20-h,x%2?"l":"m")
      r(x+dx,20-h,2,1,x<20?"m":"y")
    }
    r(8,19,28,2,"i");r(14,20,6,1,"l");r(3,21,6,1,"b");r(19,21,4,1,"X")
    r(30,21,5,1,"B");r(26,20,3,1,"X");r(10,22,3,1,"b")
  }

  // A top-down paint layer. The shader projects it onto the concrete,
  // so grime, tyre tracks and scraps stay still when the camera moves.
  {
    const {p,r,l,o}=anchor(0,196)
    const scuff="#65636a", dusty="#928779", old="#635655", wet="#453e43", split="#49464d"
    const pale="#b4a38b", clay="#997251"
    // Tyre prints running in from the service yard, fading out by the drain.
    for(let x of [91,145]){
      p([x,1,x+10,1,x+14,61,x+11,93,x+6,92,x+2,61],scuff)
      for(let [y,len] of [[4,23],[36,9],[51,12],[76,6],[93,5]]){
        let a=x+Math.floor(y/18)
        l(a,y,a+1,y+len,"#58565f",2)
        for(let j=1;j<len;j+=6)l(a+2,y+j,a+7,y+j+2,"#5b5861",2)
      }
    }
    // Dry tide mark and a dark spill from a dismantled engine.
    p([175,133,187,120,207,119,214,124,238,122,250,132,261,154,255,163,
      260,171,274,179,257,184,237,179,228,180,208,167,194,168,184,158],old)
    p([186,145,200,128,217,131,224,126,243,132,251,150,239,152,
      249,165,231,173,206,158,193,160],wet)
    r(205,155,16,2,"#8f8071");r(214,157,13,2,scuff)
    for (let [x,y,rx,ry] of [[238,188,7,5],[249,194,4,3],[275,146,4,7],[271,158,2,3],
        [308,125,14,8],[323,132,4,7],[331,143,6,5],[339,148,2,3],[183,169,3,4]]){
      c.ellipse(x,196+y,rx,ry,old);c.ellipse(x-1,196+y,Math.max(1,rx-2),Math.max(1,ry-2),wet)
    }
    // Debris collects where a cabinet, a lift post or a threshold meets the floor.
    for (let [x,y,w,h] of [[0,99,68,35],[314,107,50,25],[433,114,38,32],
        [33,199,35,20],[132,84,23,15],[367,202,93,32],[251,50,75,24]]){
      p([x,y+6,x+w-6,y,x+w,y+h-9,x+w-4,y+h,x+8,y+h-2,x,y+12],scuff)
      for(let i=0;i<8;i++){
        let a=x+(i*31+7)%(w-5), b=y+(i*11)%(h-3)
        r(a,b,4+i%5,4,i%3?old:split);r(a+1,b,2+i%4,2,[clay,dusty,scuff,pale][i%4])
      }
    }
    // Grease rags, packing straps and cardboard where the old parts were stripped.
    for(let [x,y] of [[52,139],[312,173],[425,152],[92,191]]){
      p([x,y,x+19,y-7,x+29,y-3,x+24,y+9,x+11,y+13,x-3,y+5],old)
      p([x,y-2,x+19,y-9,x+28,y-5,x+17,y+7,x-2,y+4],"#967960")
      l(x+12,y-5,x+17,y+5,"#ba946f",2)
      l(x+22,y+4,x+29,y+9,split,2)
    }
    // A few long cracks with light on the chipped edge. Keep clear space
    // alongside the moving silhouette, avoid stippling the whole floor.
    for (let line of [[67,234,77,208,101,199,111,185,107,170,124,150,122,139],
       [110,186,129,178,145,179,156,174],[276,225,297,195,289,178,307,159,301,149],
       [291,181,312,184,318,191,337,184],[305,159,319,151,338,147,347,132,373,121],
       [395,215,411,190,409,172,431,157,433,149,450,136,457,125,471,122],
       [16,151,37,142,47,128,65,126]]){
      for(let j=0;j<line.length-2;j+=2){
        let [x,y,xx,yy]=line.slice(j,j+4)
        l(x+2,y,xx+2,yy,dusty,2)
        l(x,y,xx,yy,split,2)
      }
    }
    // Faded paint on the runway, isolated torn papers and a discarded glove.
    for(let x of [73,335]){
      for(let [y,d,h] of [[39,0,7],[85,1,13],[140,2,16],[191,0,4],[212,0,12]]){
        r(x+d,y+((x-73)%14),4-d,h,"#777373")
      }
    }
    for(let [x,y,dir] of [[380,146,1],[393,159,-1],[347,192,1],[31,166,-1],[113,206,1]]){
      p([x,y,x+11,y-6*dir,x+14,y+14,x+4,y+19],split)
      p([x,y-2,x+12,y-6*dir-2,x+13,y+10,x+3,y+14],pale)
      l(x+3,y+3,x+9,y+1,dusty,2)
    }
  }


  {
    // Bare metal exposed along the shutter's bottom edge. The flaking
    // paint and the oily hand marks travel with the shutter as it rolls up.
    const {p,r,l}=anchor(292,0)
    const iron="#545664", ochre="#9d7057", rust="#765047", flake="#c09770"
    for (let [x,h,w] of [[1,26,13],[9,10,17],[32,6,23],[50,3,43],[86,7,18],[136,4,22],[147,23,21],[163,35,10]]){
      p([x,108,x,108-h,x+Math.floor(w/2),106-Math.floor(h*.6),x+w,108-Math.floor(h*.25),x+w,108],iron)
      p([x,108,x+1,108-Math.floor(h*.7),x+4,106-Math.floor(h*.4),x+w-2,108],rust)
    }
    for (let [x,y,h,w] of [[1,59,21,14],[3,79,12,24],[32,69,6,9],[57,59,8,10],[105,59,12,6],[146,69,7,13],[152,81,8,16],[168,59,18,5],[117,99,4,18]]){
      r(x,y,w,2,rust);r(x,y+2,3,h,ochre);l(x,y+2,x+w-2,y+3,ochre);r(x+2,y+1,4,1,flake)
      r(x+5,y+3,1,Math.floor(h/2),rust)
    }
    r(76,86,20,6,iron);r(79,94,11,2,iron);r(80,96,3,2,iron)
    // Stapled, dog-eared warning slip, just off the handle.
    p([108,70,118,69,118,80,114,79,111,81,109,79],"#c6aa7b")
    r(109,72,7,2,rust); r(110,76,5,1,ochre);r(111,78,3,1,ochre)
    r(112,70,1,1,iron)
  }
  // Dust on the cabinet feet, scuffed steel, paper and a missing handle.
  c.rect(5,54,32,5,"h");c.hline(6,54,26,"p")
  c.rect(8,55,5,2,"t");c.hline(10,59,20,"b")
  c.rect(43,49,15,26,"j")
  c.rect(44,50,12,8,"s");c.hline(44,59,13,"g");c.hline(44,60,12,"p")
  c.rect(49,65,4,7,"b");c.rect(45,64,2,9,"u")
  c.poly([42,49,51,50,51,76,42,74],"S");c.vline(50,50,26,"g")
  c.rect(46,53,3,1,"j")
  for(let [x,y,w] of [[6,69,5],[29,71,4],[34,60,3],[61,69,8],[62,71,5],[91,82,5],[99,83,13],[114,79,3],[112,56,4],[86,64,2]]){
    c.hline(x,y,w,"b");c.hline(x,y+1,w-1,"p");c.hline(x,y-1,2,"X")
  }
  c.poly([90,28,93,28,98,34,96,37,99,41,90,38],"n")
  c.line(94,33,98,34,"v");c.line(98,34,104,31,"S");c.line(98,34,101,39,"V")
  c.line(104,31,109,32,"v");c.line(109,32,113,29,"v")
  for (let y of [0,25]){
    c.hline(132,y+18,4,"B");c.hline(135,y+20,8,"b");c.hline(162,y+2,7,"b")
    c.vline(133,y+6,4,"b");c.hline(164,y+17,5,"B")
  }

})
