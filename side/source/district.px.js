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


// Exterior starts at world x 2700. Walk surface y=170; a human is 48 px high.
function wall(c,x,y,w,h,a,b){
 c.rect(x,y,w,h,"k");c.rect(x+2,y+2,w-4,h-4,a)
 for(let j=6;j<h-4;j+=6)c.hline(x+2,y+j,w-4,b)
 c.hline(x+3,y+1,w-5,"u");c.rect(x+1,y+h-10,w-2,9,"j")
}
function ivy(c,x,y,w){
 for(let i=0;i<w;i+=3+r(4)){
  let h=r(5)+Math.floor((Math.cos(i*.14)+1)*(6+r(11)))
  c.vline(x+i,y,Math.max(2,h),"p")
  for(let j=0;j<h;j+=3){let s=j<4?3:1;c.hline(x+i-2+r(3),y+j,3+r(3),shades[s+r(2)]);c.hline(x+i-1,y+j+1,2,shades[s])}
 }
}
function pane(c,x,y,w,h,lit=false){
 c.rect(x-3,y-2,w+6,h+5,"k");c.rect(x,y,w,h,lit?"y":"m")
 c.poly([x,y,x+w-4,y,x+Math.floor(w/2),y+Math.floor(h*.4),x,y+Math.floor(h*.65)],lit?"Y":"n")
 c.hline(x-3,y+h+3,w+6,"v")
 for(let i=12;i<w-2;i+=14)c.rect(x+i,y,2,h,"j")
 c.hline(x,y+10,w,"j")
 if(lit){c.hline(x,y+1,w,"f");c.rect(x+4,y+4,3,5,"o")}
 else if(w>22){c.line(x+19,y+4,x+15,y+13,"v");c.line(x+15,y+13,x+23,y+19,"v")}
}
function door(c,x,main="x",lit=false){
 c.rect(x-20,92,40,74,"k");c.rect(x-18,94,36,72,"n");c.rect(x-16,96,32,69,main)
 c.hline(x-16,96,32,"v");c.rect(x-13,100,26,25,"k");c.rect(x-11,102,22,21,lit?"y":"m")
 c.poly([x-11,102,x+9,102,x-11,119],lit?"Y":"n")
 c.hline(x-10,111,21,"k");c.rect(x-11,144,22,16,"m")
 c.rect(x+11,127,2,10,"k");c.hline(x+6,129,8,"f")
 c.rect(x-16,82,32,6,"k");c.rect(x-11,84,22,2,lit?"h":"w")
 c.hline(x-21,165,42,"w")
}
function house(c,x,tone,radio){
 let a=x-126
 wall(c,a,46,251,120,tone,radio?"t":"n")
 c.poly([a-8,46,x-41,1,x+39,1,a+261,46,a+260,49,a-8,49],"k")
 c.poly([a,44,x-40,4,x+36,4,a+251,44],"m")
 for(let i=7;i<42;i+=6)c.hline(x-35-i*2,i,70+i*4,"q")
 c.rect(x+64,4,16,24,"j");c.rect(x+65,5,13,19,"t");c.rect(x+62,3,19,4,"n")
 c.hline(a-8,46,268,"v")
 for(let p of [a+15,x+54]){
  pane(c,p,60,39,26,radio&&p>x);pane(c,p,110,41,35,radio)
  if(!radio)c.line(p-5,138,p+45,118,"y",5)
  else {c.vline(p+5,105,45,"m");c.rect(p+10,119,24,22,"t");c.hline(p+10,121,24,"Y")}
 }
 door(c,x,radio?"t":"x",radio)
 for(let i of [-46,43]){
  c.rect(x+i,85,6,80,"j");c.vline(x+i,86,74,"v")
  c.rect(x+i-2,152,10,14,"n")
 }
 c.poly([x-56,85,x-40,74,x+41,74,x+54,85],"q");c.hline(x-56,85,111,"w")
 if(radio){
  for(let i of [-80,-76])c.vline(x+i,3,60,"k")
  for(let j of [7,14,21,28])c.hline(x-95,j,35,"v")
  c.line(x-78,8,x-122,67,"k");c.line(x-78,8,x-3,75,"k");c.rect(x-80,2,4,3,"E")
  c.rect(x-11,111,22,11,"k");c.hline(x-8,115,16,"o");c.hline(x-8,116,16,"r")
  c.rect(x+29,104,9,14,"k");c.rect(x+30,106,7,9,"v");c.hline(x+31,109,6,"k")
 }
 ivy(c,a,47,109);ivy(c,a+193,47,56)
 for(let p of [a+1,a+60,x+62,x+97])foliage(c,p,165,33,15,1)
}
scene("district_road",{w:2760,h:172},c=>{
 for(let p=0;p<2750;p+=23+r(19))foliage(c,p,164,40,18+r(20),0)
 for(let x of [203,540,831,1257,1481,1626,2110,2540]){
  c.rect(x,38,6,127,"j");c.vline(x,40,115,"v");c.rect(x-14,41,35,4,"q")
  for(let w of [0,9])for(let i=0;i<385;i+=12){
   let y=t=>Math.floor(38+w+Math.sin(t*Math.PI/396)*23)
   c.line(x+i,y(i),x+i+12,y(i+12),"k")
  }
 }
 for(let i=0;i<4;i++){c.rect(194+9*i,127,4,37,"n");c.hline(194+9*i,127,4,"f")}
 c.rect(187,132,49,12,"r")
 for(let i=189;i<230;i+=12)c.line(i,142,i+7,133,"f",4)
 house(c,630,"u",false);house(c,960,"y",true)
 // Low carport for the radio van.
 wall(c,1090,78,147,87,"m","q");c.rect(1095,94,137,71,"j")
 for(let i=0;i<8;i++)c.hline(1100,94+i*8,124,"q")
 ivy(c,1093,79,110)
 // Retail park, glazing behind slats, loading bay at the far right.
 wall(c,1512,39,506,128,"m","q")
 c.rect(1505,32,519,13,"j");c.rect(1506,33,516,7,"n");c.hline(1505,34,517,"w")
 c.rect(1511,48,503,31,"x");c.hline(1511,50,503,"X");c.hline(1511,77,503,"o")
 for(let i of [1533,1631,1700,1770]) pane(c,i,94,i==1533?40:60,53)
 c.rect(1851,85,58,78,"k");for(let j=0;j<18;j++)c.rect(1853,88+j*4,54,3,"n")
 c.text(1640,60,"M A R K E T   /   0 8","w")
 for(let i=0;i<3;i++){c.rect(1591+i*8,56-i*2,6,14+i*2,"o");c.hline(1591+i*8,56-i*2,6,"f")}
 for(let x of [1543,1726,1793])c.line(x-8,141,x+35,113,"t",5)
 for(let x of [1534,1801,1934])ivy(c,x,37,62)
 door(c,1600);door(c,1930,"r")
 for(let x of [1540,1798,1841,1975]){
  c.rect(x,142,6,26,"r");c.rect(x,144,6,6,"o");c.rect(x,153,6,3,"f")
 }
 // Transformer yard and twin stacks.
 for(let p of [2203,2256,2460]){
  c.rect(p,2,22,113,"k");c.rect(p+2,4,18,111,"n")
  for(let j=6;j<91;j+=22){c.rect(p+2,j,18,10,"r");c.rect(p+4,j,9,10,"R");c.hline(p+3,j+10,12,"v")}
 }
 wall(c,2156,55,385,111,"n","m");c.rect(2152,51,394,9,"j");c.hline(2152,51,394,"v")
 for(let i=2169;i<2521;i+=33){pane(c,i,68,26,22);c.rect(i,98,5,67,"m")}
 for(let i of [2184,2240,2380,2440]){
  c.rect(i,116,45,50,"j");c.rect(i+2,120,41,36,"b")
  for(let j=0;j<8;j++)c.rect(i+5+j*4,118,2,41,"q")
  for(let j of [7,21,35]){c.rect(i+j,102,4,16,"k");for(let m=0;m<4;m++)c.hline(i+j-2,104+m*3,8,"v")}
 }
 c.rect(2298,43,65,118,"t");c.hline(2298,43,65,"Y")
 c.poly([2330,51,2317,73,2343,73],"o");c.line(2332,58,2327,65,"k",2);c.line(2327,65,2333,65,"k");c.line(2333,65,2328,70,"k")
 door(c,2330,"r")
 for(let p of [2130,2193,2487,2511,2018,1497,422,471,745,773,1058,1262])foliage(c,p,167,37,25,1)
})
function wheel(c,x,y,r){
 c.circ(x,y,r+1,"k");c.circ(x,y,r-2,"j");c.circ(x,y,r-4,"n");c.ring(x,y,r-5,"u");c.circ(x,y,3,"m");c.hline(x-1,y,3,"w")
}
sprite("outlander",{w:178,h:73},c=>{
 c.rect(3,28,170,30,"k");c.rect(6,12,98,44,"a")
 c.poly([5,12,9,4,121,4,153,32,170,34,175,51,8,51],"m")
 c.hline(10,5,111,"v")
 for(let i=11;i<91;i+=16){c.rect(i,9,14,43,"b");c.vline(i,9,42,"u");c.hline(i,9,14,"u");for(let j=14;j<50;j+=11)c.rect(i+2,j,2,2,"a")}
 c.rect(91,9,33,41,"a");c.poly([96,11,120,11,139,31,96,31],"k");c.poly([101,13,119,13,133,28,101,28],"m");c.poly([102,13,118,13,124,20,117,20,109,28,102,28],"n")
 c.rect(110,31,30,20,"b");c.hline(96,36,8,"k");c.rect(4,46,166,6,"q");c.hline(8,46,162,"X")
 c.rect(31,23,23,10,"m");c.text(35,24,"08","w");c.rect(156,35,15,5,"o");c.hline(157,36,13,"h");c.rect(2,37,4,8,"B");c.rect(164,49,14,6,"n")
 c.rect(28,1,53,3,"k");c.rect(94,2,15,3,"R")
 for(let x of [34,143])wheel(c,x,57,14)
})
sprite("bike",{w:83,h:46},c=>{
 for(let x of [16,66])wheel(c,x,33,11)
 c.line(15,32,36,34,"n",5);c.line(35,33,49,19,"n",4);c.line(66,33,50,6,"k",5);c.line(65,32,50,6,"w",2)
 c.line(48,6,41,5,"k",3);c.line(32,32,24,18,"v",3);c.rect(13,14,22,6,"k");c.hline(12,14,21,"y")
 c.poly([30,15,39,10,49,12,53,19,44,23,31,20],"R");c.hline(38,11,9,"o");c.rect(33,22,12,13,"m");for(let i=25;i<34;i+=3)c.hline(35,i,8,"v")
 c.line(12,24,32,36,"n",4);c.line(12,22,32,34,"w")
 c.circ(58,12,5,"k");c.rect(59,9,4,6,"f");c.rect(10,15,5,4,"E")
})

function counter(c,x,y,w,tone){
 c.rect(x,y,w,166-y,"k");c.rect(x+3,y+4,w-6,159-y,tone)
 c.hline(x,y,w,"v");c.hline(x,y+1,w,"w")
 for(let a=9;a<w-6;a+=23){
  c.vline(x+a-4,y+4,157-y,"j")
  c.hline(x+a,y+7,10,"u")
 }
}
function rack(c,x,y,w){
 c.rect(x,y,w,166-y,"k");c.rect(x+2,y+2,w-4,160-y,"m")
 for(let i=y+21;i<165;i+=21){
  c.hline(x+2,i,w-4,"u");c.hline(x+2,i+1,w-4,"j")
  for(let p=x+4;p<x+w-8;p+=6+r(4)){
   if(!r(2))continue
   let h=5+r(10)
   c.rect(p,i-h,5,h,["u","t","b","r","n"][r(5)]);c.hline(p,i-h,5,"v")
  }
 }
}
function screen(c,x,y,w=32,h=21){
 c.rect(x,y,w,h,"k");c.rect(x+3,y+3,w-6,h-6,"x")
 for(let i=6;i<h-4;i+=3)c.hline(x+5,y+i,4+r(w-15),"V")
 c.rect(x+5,y+h-2,3,1,"o")
}
for(let [id,w] of [["garage",602],["home",537],["market",772],["plant",701]]){
 scene("room_"+id,{w,h:216},c=>{
  c.rect(0,0,w,216,"k");wall(c,21,29,w-42,141,id=="home"?"t":"m",id=="home"?"H":"j")
  for(let x=28;x<w-40;x+=93){
   c.rect(x,27,10,142,"j");c.vline(x+1,37,126,"n")
   c.line(x+2,27,x+38,78,"j",5);c.vline(x+13,26,51,"k")
   c.rect(x-4,24,94,6,"k");c.hline(x,25,92,"n")
   if(x>80 && x<w-98)pane(c,x+17,53,58,32,id!="plant")
   if(x>100)ivy(c,x+8,51,22)
  }
  c.rect(21,163,w-42,28,"j");c.hline(22,165,w-44,"n");c.hline(22,169,w-44,"u")
  for(let i=0;i<67;i++)c.hline(23+r(w-70),171+r(18),3+r(14),"q")
  for(let x=68;x<w-40;x+=150){
   c.vline(x-10,24,18,"k");c.vline(x+10,24,18,"k")
   c.rect(x-19,40,38,7,"k");c.hline(x-17,41,34,"n");c.hline(x-13,45,26,id=="plant"?"r":"v")
  }
  door(c,55)
  if(id=="garage"){
   rack(c,104,93,61);counter(c,191,127,131,"r")
   for(let x=207;x<320;x+=19){c.vline(x,98,20,"v");c.ring(x,98,2,"u");c.rect(x-2,111,4,9,"y")}
   for(let x of [489,553]){c.circ(x,149,16,"k");c.ring(x,149,9,"n");c.ring(x,149,13,"m")}
   wall(c,333,64,132,102,"n","m")
  }
  if(id=="home"){
   rack(c,96,89,56);rack(c,430,83,68)
   for(let x=164;x<423;x+=67){
    c.rect(x,70,42,45,"k");c.rect(x+2,71,38,42,"m")
    for(let i=0;i<7;i++){c.hline(x+6,74+i*5,29,"j");c.hline(x+9+r(14),74+i*5,5,i%2?"R":"G")}
    c.line(x+4,87,x+36,110,"k");c.line(x+36,110,x+42,70,"k")
   }
   counter(c,160,135,261,"t")
   for(let x of [181,223,262,343,375])screen(c,x,113)
   // The operator is drawn from the actor atlas, independently of the wall.
  }
  if(id=="market"){
   for(let p of [106,217,345,476,582]){
    rack(c,p,77,74)
    c.rect(p+6,62,60,14,"x");c.hline(p+7,63,58,"V")
    c.text(p+27,66,"0"+Math.floor(p/100),"w")
   }
   door(c,710,"t");counter(c,390,131,80,"n")
  }
  if(id=="plant"){
   for(let x of [109,225,343]){
    c.rect(x,54,25,110,"j");c.rect(x+4,55,17,89,"n");c.vline(x+7,55,83,"u")
    for(let y of [66,91,123])c.rect(x-2,y,29,7,"q")
    c.rect(x-25,103,86,58,"k");c.rect(x-22,106,81,52,"a")
    c.circ(x+26,133,23,"q");c.ring(x+26,133,22,"u");c.circ(x+26,133,18,"b")
    for(let i=0;i<6;i++)c.hline(x+13,123+i*4,26,"q")
    c.rect(x+38,109,13,9,"y");c.rect(x+40,111,4,3,"o")
   }
   counter(c,495,133,152,"n");rack(c,468,65,39);screen(c,529,99,52,34)
   for(let x of [244,417,548]){
    for(let i=0;i<12;i++)c.hline(x+r(48),163+r(12),3+r(15),"D")
    c.rect(x,159,48,8,"k");c.rect(x+7,155,24,8,"b");c.rect(x,156,10,8,"r")
    c.line(x+26,160,x+39,150,"m",6);c.line(x+39,150,x+47,164,"m",5)
   }
  }
 })
}
