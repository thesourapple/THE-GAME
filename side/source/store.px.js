// Ground Control • Highway 08. Run pxl build on this file.
// Atlas entries are painted in world units, including the shop door,
// two shelf ends and the opening in the counter for the can.
pal({
 k:"#111624",j:"#1c2331",a:"#283240",s:"#394554",S:"#536476",g:"#79848c",G:"#abb3ad",
 m:"#253a42",n:"#304d52",u:"#416668",U:"#64918b",v:"#93b3a4",C:"#cae0c6",
 t:"#493335",b:"#734538",B:"#99553e",r:"#b95838",R:"#df7546",o:"#e59152",O:"#efb96f",
 l:"#6f5a45",L:"#a37b57",p:"#c79867",P:"#e5b77d",q:"#59494a",Q:"#88746a",d:"#b69476",
 W:"#fff3c8",w:"#ebd8ad",y:"#d3b88d",f:"#fbd481",F:"#ffe6a7",D:"#40242c",h:"#6c3031",
 e:"#343a2f",E:"#50563a",z:"#727640",Z:"#a49746",Y:"#d2b252",H:"#453c32",x:"#3e5970",
 i:"#162430",T:"#29414d",c:"#934139",N:"#482c2a"
})
const rng=seed=>lim=>Math.floor((seed=(Math.imul(seed,1664525)+1013904223)>>>0)*lim/4294967296)
const round=Math.round

function paper(c,x,y,w,h,lit=false){
  c.rect(x,y,w,h,lit?"w":"d"); c.hline(x+2,y+2,w-4,lit?"B":"q")
  for(let j=4;j<h-2;j+=2)c.hline(x+2,y+j,Math.max(1,w-5-(j%3)),lit?"L":"Q")
  c.hline(x+2,y-1,3,"s")
}

// A small enamel alphabet. Keep room names readable on a moving camera.
const glyph={
 "С":[15,16,16,16,16,16,15],"К":[17,18,20,24,20,18,17],
 "Л":[7,9,9,9,9,9,17],"А":[14,17,17,31,17,17,17],
 "Д":[6,10,10,10,10,31,17],"Е":[31,16,16,30,16,16,31],
 "Р":[30,17,17,30,16,16,16],"В":[30,17,17,30,17,17,30],
 "И":[17,17,19,21,25,17,17],"О":[14,17,17,17,17,17,14],
 "Ш":[21,21,21,21,21,21,31],"З":[30,1,1,14,1,1,30],
 "П":[31,17,17,17,17,17,17],"М":[17,27,21,21,17,17,17],
 "Г":[31,16,16,16,16,16,16],"Н":[17,17,17,31,17,17,17],
 "E":[31,16,16,30,16,16,31],"X":[17,17,10,4,10,17,17],
 "I":[14,4,4,4,4,4,14],"T":[31,4,4,4,4,4,4]
}
function enamel(c,x,y,word,ink,scale=1){
  for(const ch of word){
    for(let j=0;j<7;j++)for(let i=0;i<5;i++)
      if(glyph[ch][j] & (16>>i))c.rect(x+i*scale,y+j*scale,scale,scale,ink)
    x+=6*scale
  }
}
function exitSign(c,x,y){
  c.rect(x,y,43,15,"k");c.rect(x+1,y+1,41,13,"#227259");c.hline(x+1,y+1,41,"#84bea1")
  c.rect(x+4,y+3,6,9,"w");c.rect(x+5,y+4,5,8,"#227259")
  c.rect(x+10,y+3,2,2,"W")
  c.line(x+9,y+6,x+7,y+9,"W",2);c.hline(x+10,y+7,4,"W")
  c.line(x+9,y+9,x+12,y+11,"W");c.line(x+7,y+9,x+5,y+11,"W")
  enamel(c,x+17,y+4,"EXIT","W")
}
// 52x15, including the rim. Even at the oblique end of a 3x pan
// each letter stroke has at least one output pixel to itself.
function roomSign(c,x,y,stock){
  const paint=stock?"#35605e":"#864633"
  c.rect(x,y,52,15,"k");c.rect(x+1,y+1,50,12,paint)
  c.hline(x+1,y+1,50,stock?"v":"P");c.vline(x+12,y+3,9,stock?"U":"L")
  if(stock){
    for(const [u,v] of [[2,8],[7,8],[4,4]]){
      c.rect(x+u,y+v,4,3,"W");c.px(x+u+2,y+v,paint)
    }
  }else{
    c.circ(x+5,y+6,3,"w");c.circ(x+4,y+4,2,paint)
    c.line(x+6,y+7,x+10,y+11,"W",2);c.px(x+10,y+11,"b")
  }
  enamel(c,x+(stock?17:15),y+4,stock?"СКЛАД":"СЕРВИС","W")
}
// Open tins have a dark mouth and a peeled-back, bent lid. Broken
// glass is kept low and unlabelled, unlike the collectible bottle.
function refuse(c,x,y,kind){
  if(kind===0){
    c.rect(x,y-5,6,5,"s");c.rect(x+1,y-4,4,3,"l");c.hline(x,y-5,6,"G")
    c.hline(x+1,y-5,4,"k");c.line(x+4,y-6,x+2,y-8,"G");c.hline(x+1,y-8,3,"g")
  }else if(kind===1){
    c.rect(x,y-3,10,3,"T");c.hline(x+1,y-3,7,"U");c.vline(x,y-3,3,"S")
    c.hline(x+3,y-2,4,"g");c.hline(x+10,y-2,3,"u");c.px(x+13,y-1,"v")
  }else if(kind===2){
    c.poly([x,y,x,y-7,x+2,y-4,x+5,y-6,x+5,y],"T")
    c.vline(x+1,y-5,4,"U");c.px(x,y-7,"C");c.hline(x+7,y-1,3,"g");c.px(x+5,y-6,"G")
  }else{
    c.hline(x,y-1,9,"q");c.line(x+1,y-2,x+4,y-3,"d");c.hline(x+4,y-2,3,"Q")
  }
}
function cartons(c,x,y,w,h,open){
  c.rect(x,y,w,h,"H");c.rect(x+1,y+1,w-2,h-2,"b")
  c.rect(x+1,y+1,w-6,h-3,"L");c.hline(x,y,w,"p")
  c.rect(x+4,y+Math.floor(h*.35),Math.min(w-10,8),5,"d")
  c.hline(x+5,y+Math.floor(h*.35)+2,4,"q")
  if(open){
    c.poly([x,y,x-5,y-5,x+w-10,y-5,x+w-6,y],"p")
    c.poly([x,y,x+w-7,y,x+w-4,y+3,x+2,y+4],"t")
    c.poly([x+w-6,y,x+w,y-6,x+w+5,y-6,x+w-1,y+1],"L")
    c.line(x,y,x-5,y-5,"P")
  }else{
    c.rect(x+Math.floor(w*.6),y,3,h-2,"p")
    c.hline(x,y+2,w-2,"b")
  }
}
function ivy(c,x,y,w,len,seed){
  const r=rng(seed)
  for(let i=0;i<w;i+=3+r(5)){
    let h=3+r(len),u=x+i
    c.vline(u,y,h,"e")
    for(let dy=1;dy<h;dy+=2+r(4)){
      let side=r(2)?1:-1,a=u+side*2
      const shade=dy<h*.26?"z":dy<h*.63?"E":"e"
      c.rect(a-2,y+dy-1,4,3,shade);c.hline(a-2,y+dy-1,3,dy<7?"Z":"z")
      c.rect(a-1,y+dy+2,2,1,shade)
    }
  }
}
function stationMark(c,x,y){
  c.circ(x,y,7,"o")
  for(let dy=-3;dy<5;dy+=3)c.hline(x-7,y+dy,15,"n")
  c.poly([x-13,y-2,x-3,y+1,x,y+3,x+13,y-5,x+6,y+5,x,y+8],"W")
}

sprite("store_trim",{w:512,h:384},c=>{
  // 0,0 48x91. Glazed exit, visible from the road and from the till.
  c.rect(3,20,42,71,"k");c.rect(5,22,38,69,"s")
  c.rect(7,24,34,66,"j");c.rect(8,25,31,64,"n")
  c.vline(9,25,64,"U");c.vline(38,26,61,"m")
  c.hline(8,25,31,"v");c.hline(7,89,34,"g")
  c.rect(11,28,25,32,"k")
  c.grad(12,29,23,29,"wypLqsa","v",0)
  c.poly([12,29,22,29,12,43],"F")
  c.line(34,34,15,57,"y")
  c.rect(14,39,20,2,"q");c.vline(21,29,28,"t")
  c.rect(11,61,25,2,"U");c.rect(12,75,23,11,"m");c.hline(12,75,23,"j")
  c.rect(30,64,5,8,"j");c.rect(27,65,7,2,"w");c.hline(28,67,6,"S")
  c.hline(11,86,17,"u");c.hline(32,83,4,"Q")
  exitSign(c,3,2)
  c.hline(18,18,12,"k");c.hline(19,19,10,"O")

  // 52,0 92x72. Counter at x=87, y=96. Tin rests at (162,158).
  c.rect(53,41,90,30,"k");c.rect(55,44,86,24,"m")
  c.rect(56,45,51,20,"n");c.hline(57,45,50,"u")
  for(let i=0;i<4;i++)c.vline(61+i*13,46,19,"m")
  c.rect(54,67,88,2,"s")
  c.rect(107,46,32,19,"j");c.rect(109,48,28,14,"k")
  c.rect(109,62,29,2,"L");c.hline(109,62,29,"P")
  c.rect(53,41,90,5,"B");c.rect(52,39,92,3,"q")
  c.hline(53,39,90,"w");c.hline(53,40,90,"p")
  c.rect(60,44,5,2,"t");c.hline(91,44,12,"L")
  c.rect(62,13,23,17,"k");c.rect(63,14,21,15,"s")
  c.rect(64,15,19,12,"i");c.hline(66,16,12,"u")
  c.rect(69,29,7,6,"a");c.rect(63,34,19,5,"s");c.hline(63,34,19,"G")
  c.rect(86,31,19,8,"j");c.rect(87,31,17,5,"S");c.hline(88,31,16,"G")
  c.rect(95,32,4,2,"m");c.rect(103,32,10,6,"k");c.hline(104,35,8,"g")
  c.hline(90,37,8,"G");c.hline(84,38,23,"s")
  c.rect(115,25,7,14,"n");c.hline(115,25,7,"U");c.vline(116,21,9,"k")
  c.vline(120,22,7,"r")
  c.rect(128,32,12,7,"b");c.hline(128,32,12,"p")
  paper(c,81,49,11,14);c.line(87,52,89,55,"h")
  // Snap-down till drawer left open after a hasty search.
  c.rect(54,52,18,9,"k");c.rect(55,54,16,6,"B")
  c.hline(55,54,16,"p");c.hline(58,56,9,"t")
  c.line(58,23,58,34,"k");c.line(58,34,61,37,"k")
  c.vline(57,24,6,"b");c.rect(56,29,3,4,"j")

  // 150,0 122x70. Wall rack, empty stretches between groups of tins.
  c.rect(150,3,122,66,"j");c.rect(152,4,118,62,"a")
  for(let x of [150,208,268]){
    c.rect(x,3,3,67,"s");c.vline(x,4,64,"g")
  }
  for(let y of [5,25,43,62]){
    c.rect(150,y,122,3,"m");c.hline(150,y,122,"G");c.hline(151,y+1,119,"g")
    for(let x of [156,182,215,251])c.hline(x,y+1,6,"y")
  }
  c.rect(150,0,122,5,"n");c.hline(150,0,122,"w");c.hline(154,2,30,"o")
  c.rect(252,6,7,3,"p");c.hline(254,7,4,"q")
  refuse(c,158,25,0);refuse(c,235,25,3);refuse(c,219,43,2)
  refuse(c,169,62,1);refuse(c,251,62,3)
  // Hanging price strips, shelf dust and a torn-back liner.
  c.poly([245,26,263,26,259,29,254,29,249,34],"s")
  c.line(245,26,249,32,"g");c.hline(220,24,28,"s")
  c.vline(156,44,4,"Q");c.hline(186,42,14,"s")
  c.poly([156,9,191,9,185,11,164,11,160,14],"s")
  c.rect(160,66,77,3,"i")

  // 280,0 83x99. Cold cabinet, one leaf ajar with a broken pane.
  c.rect(280,0,83,99,"j");c.rect(282,2,79,95,"s");c.hline(282,2,78,"G")
  c.rect(284,4,75,15,"n");c.hline(284,18,75,"u")
  c.poly([285,16,297,9,309,14,336,6,352,6,326,15,306,16],"U")
  c.rect(306,7,19,2,"w");c.rect(305,10,14,4,"C")
  c.hline(327,8,10,"O");c.rect(327,11,7,2,"O")
  for(let x of [285,322]){
    c.rect(x,21,36,66,"k");c.rect(x+2,23,32,62,"i")
    c.rect(x+4,24,28,60,"m");c.rect(x+3,24,30,2,"G")
    for(let y of [40,55,69,83]){
      c.hline(x+3,y,30,"S");c.hline(x+3,y+1,30,"j")
    }
  }
  refuse(c,290,83,2);refuse(c,334,69,1)
  c.line(323,56,348,62,"k",2);c.line(324,55,348,61,"g")
  c.hline(327,82,6,"U");c.hline(336,81,3,"v")
  c.poly([287,24,309,24,287,59],"u");c.line(310,25,296,49,"U")
  c.poly([325,24,352,24,353,40,346,32,340,39,340,30,333,35],"S")
  c.line(325,24,333,35,"G");c.line(346,32,352,38,"g");c.vline(355,24,60,"U")
  c.rect(314,45,3,15,"a");c.vline(315,46,12,"g")
  c.rect(320,85,41,2,"g");c.hline(281,88,78,"G")
  for(let y of [91,93,95])c.hline(288,y,54,"j")
  c.rect(351,92,4,2,"r")
  // 370,0 69x36. Lockbox on the floor. The weapon is a separate pickup.
  c.rect(375,9,37,24,"k");c.rect(376,10,35,18,"S")
  c.rect(378,11,31,15,"i");c.hline(379,12,29,"m")
  for(let j=0;j<4;j++)for(let i=0;i<7;i++)c.hline(380+i*4,13+j*3,2,"a")
  c.rect(373,25,41,9,"k");c.rect(374,26,39,5,"s");c.hline(374,26,39,"G")
  c.rect(387,29,12,4,"j");c.hline(389,31,8,"g");c.vline(387,29,3,"g");c.vline(398,29,3,"g")
  for(let x of [376,409])c.rect(x,27,2,4,"P")
  c.rect(418,27,21,7,"t");c.hline(418,27,21,"p")
  c.rect(420,29,16,3,"B");c.hline(421,32,13,"k")
  // 370,40 98x47. Packing table surface, storage shelf below.
  c.rect(370,49,98,4,"i");c.rect(370,48,98,2,"L");c.hline(370,48,98,"y")
  for(let x of [372,460]){
    c.rect(x,53,5,34,"j");c.vline(x,53,33,"S");c.rect(x-1,84,7,3,"k")
  }
  c.rect(376,78,85,4,"a");c.hline(376,78,84,"g")
  cartons(c,381,66,22,12,true);refuse(c,409,78,1);refuse(c,432,78,0)
  c.poly([451,78,443,68,451,70,456,75,458,78],"q")
  c.line(446,70,450,75,"d")
  c.rect(443,58,10,20,"n");c.rect(445,56,6,2,"U");c.hline(443,62,10,"g")
  c.rect(420,42,10,6,"H");c.hline(420,42,10,"p")

  // 0,100 and 112,100: two freestanding 32x65x68 gondolas.
  // Colour groups and open spaces make the two ends easy to distinguish.
  for(let i of [0,1]){
    const x=112*i, tone=i?"B":"n", rim=i?"o":"U"
    for(let [u,wid] of [[x,32],[x+36,68]]){
      c.rect(u,100,wid,65,"k");c.rect(u+1,101,wid-2,60,"i")
      c.rect(u+3,110,wid-6,49,"j")
      for(let y of [126,143,159]){
        c.rect(u+1,y,wid-2,3,"s")
        c.hline(u+1,y,wid-2,"g");c.hline(u+5,y+1,6,"G")
        if(wid>40)c.hline(u+40,y+1,4,"y")
        if(wid>40){
          if(y===126)refuse(c,u+(i?41:18),y,i?0:1)
          if(y===159)refuse(c,u+7,y,i?2:3)
        }else if(y===(i?159:143))refuse(c,u+(i?6:15),y,i?1:0)
        c.hline(u+wid-14,y-1,8,"a")
      }
      if(i && wid<=32){
        c.line(u+8,126,u+6,133,"Q");c.hline(u+5,132,3,"d")
      }
      c.vline(u+1,110,51,"s");c.vline(u+wid-2,110,51,"a")
      c.rect(u+1,101,wid-2,8,tone);c.hline(u,100,wid,rim)
      c.hline(u+3,104,wid-13,"G");c.hline(u+4,106,round(wid*.4),"S")
      c.text(u+wid-8,102,i?"2":"1","w")
      c.rect(u+2,162,wid-4,3,"j")
    }
    c.rect(x,169,32,68,"a");c.hline(x,169,32,"g")
    c.rect(x+2,172,28,62,"s");c.vline(x+2,173,58,"S")
    if(i){c.rect(x+9,183,12,9,"Q");c.hline(x+11,185,8,"q")}
  }
  // A sun-bleached noticeboard and time clock, 230,108 79x54.
  c.rect(230,108,79,54,"t");c.rect(232,110,75,50,"l")
  c.hline(230,108,79,"d");c.vline(230,108,54,"L")
  paper(c,236,115,14,22,true);paper(c,258,124,10,12)
  paper(c,274,112,20,26);paper(c,269,136,13,16,true)
  c.rect(243,135,15,18,"s");c.rect(244,137,13,12,"n")
  c.circ(248,141,2,"d");c.rect(246,144,6,5,"a");c.hline(244,150,12,"w")
  c.line(291,130,303,144,"h");c.line(303,131,294,144,"h")
  // 316,107 107x76. Pallets, open boxes and a red sack truck.
  for(const x of [317,352,386]){
    c.rect(x,177,33,6,"t");c.hline(x,177,33,"L");c.rect(x+4,180,24,3,"k")
  }
  cartons(c,322,157,27,20,true)
  c.poly([349,173,357,171,369,174,382,171,385,177,348,177],"t")
  c.line(349,173,364,176,"p");c.hline(367,175,13,"l")
  c.poly([362,170,371,153,389,157,386,176,378,177],"b")
  c.poly([368,164,371,154,387,158,383,174,376,170],"H")
  c.poly([370,154,360,149,378,150,388,158],"L");c.line(372,155,387,158,"p")
  c.poly([365,167,355,164,363,173,374,176],"p")
  refuse(c,351,172,0);refuse(c,400,177,1)
  c.line(394,129,388,179,"D",4);c.line(394,129,388,179,"r",2)
  c.line(406,129,400,177,"h",3);c.hline(393,129,15,"r")
  c.hline(386,176,24,"D");c.hline(387,175,23,"o")
  for(let j=0;j<3;j++)c.line(393-j,139+j*10,404-j,139+j*10,"B",2)
  for(let x of [388,404]){c.circ(x,178,4,"k");c.circ(x,178,2,"g")}

  // Ivy only spills over the damaged lintels.
  ivy(c,46,173,53,26,873);ivy(c,155,173,57,17,768)
  // 230,187 94x28. Petrol company enamel.
  c.rect(230,187,94,28,"j");c.rect(231,188,92,26,"n");c.hline(231,188,91,"v")
  stationMark(c,250,200)
  c.text(271,192,"08","w",{scale:3,gap:1});c.hline(271,209,43,"o")
  c.hline(304,193,13,"v");c.hline(304,196,7,"U");c.hline(304,200,11,"U")
  c.rect(238,211,4,3,"t");c.rect(240,212,8,2,"B")
  roomSign(c,337,190,true);roomSign(c,405,190,false)
  exitSign(c,338,216)
  // Front of an opened parts bin for the service mezzanine.
  cartons(c,425,226,26,13,true)
  c.rect(435,227,7,4,"Q");c.hline(436,228,5,"t")
  refuse(c,460,239,1);refuse(c,481,239,0)
  // Bent papers, broken glass and the lip of a crushed carton.
  c.poly([378,232,391,228,398,231,404,230,403,235,384,237],"H")
  c.poly([379,231,390,227,396,230,402,230,390,234],"L")
  c.line(387,229,383,231,"P");c.line(394,230,390,234,"b")
  c.hline(401,236,7,"g");c.hline(407,234,3,"C");c.hline(409,237,6,"U")

  // Floor print, 0,244 375x132. One atlas pixel covers 2x2 units of
  // concrete. The key light and shelf shadows are applied by the shader.
  const speck=rng(879)
  for(let [x,y] of [[76,314],[121,300],[86,322],[146,291],[197,348],[240,336],
     [270,305],[323,321],[345,297],[79,341],[57,343],[225,283]]){
    for(let i=0;i<4;i++){
      let u=x+speck(11)-5,v=y+speck(9)-4
      c.poly([u,v,u+3,v-1,u+6,v+1,u+2,v+2],i%2?"Q":"l")
    }
  }
  for(let [x,y] of [[94,328],[137,317],[152,321],[224,305],[333,299],[342,330],[281,329]]){
    c.poly([x,y,x+6,y-2,x+9,y+2,x+3,y+5],"y")
    c.line(x+2,y+1,x+6,y,"Q");c.hline(x+4,y+2,3,"L")
  }
  for(let [x,y] of [[27,298],[171,317],[287,339],[245,292]]){
    c.line(x,y,x+7,y-10,"a");c.line(x+7,y-10,x+6,y-14,"a")
    c.line(x+6,y-14,x+15,y-19,"a");c.line(x+7,y-10,x+12,y-8,"a")
    c.line(x+12,y-8,x+14,y-4,"a");c.line(x+1,y,x+6,y-6,"d")
  }
  // Scattered glass, one faint boot tread from the yard.
  for(let [x,y] of [[45,302],[216,298],[200,322],[317,321]]){
    for(let j=0;j<7;j++)c.hline(x+speck(22),y+speck(13),1+speck(2),j%3===0?"G":"s")
  }
  for(let i=0;i<6;i++){
    const x=23+i*9,y=318-(i%2)*5+i
    c.line(x,y,x+3,y+1,"q",2);c.hline(x-2,y,1,"H")
  }
})

// Outside the same station. The roof's fascia is painted separately;
// the two pump columns belong to the plane behind it.
function growth(c,x,y,w,h,seed){
  let r=rng(seed)
  c.hline(x,y,w,"k")
  for(let i=0;i<w;i+=2+r(4)){
    let height=3+r(h),dx=r(9)-4
    c.line(x+i,y,x+i+dx,y-height,"e",2)
    c.line(x+i,y,x+i-dx,y-round(height*.75),"E")
    c.hline(x+i+dx-2,y-height,3+r(3),r(5)?"z":"Z")
    if(i%3)c.hline(x+i,y-3,3,"z")
  }
}
function vent(c,x,y){
  c.rect(x,y,42,17,"j");c.rect(x+1,y+1,40,15,"s");c.hline(x,y,42,"g")
  for(let i=0;i<4;i++)c.hline(x+4,y+4+i*3,33,"k")
  c.vline(x+31,y+4,10,"s");c.vline(x+30,y+3,10,"g")
}
function petrolPump(c,x,left){
  // Rounded cast metal shell and sun-bleached, empty readout.
  c.rect(x-18,160,40,7,"j");c.rect(x-17,160,38,3,"q");c.hline(x-16,160,35,"G")
  c.rect(x-13,106,28,54,"j");c.rect(x-12,104,26,54,"a")
  c.rect(x-11,103,24,56,"B");c.rect(x-11,105,21,53,"r")
  c.rect(x-11,104,24,3,"o");c.hline(x-9,103,20,"F")
  c.vline(x-12,106,47,"P")
  c.rect(x-10,109,22,21,"y");c.rect(x-9,110,20,19,"G")
  c.rect(x-8,111,17,12,"m");c.rect(x-7,112,15,5,"i")
  c.hline(x-6,118,12,"n");c.hline(x-6,119,3,"g");c.hline(x+1,119,3,"s")
  c.rect(x-9,124,5,4,"n");c.rect(x-3,124,5,4,"a");c.rect(x+3,124,5,4,"B")
  c.hline(x-8,125,3,"v");c.hline(x+4,125,2,"o")
  c.rect(x-8,132,18,22,"b");c.rect(x-7,133,16,20,"B")
  c.rect(x-7,133,15,15,"r");c.hline(x-7,133,14,"R")
  c.rect(x-6,137,5,7,"O");c.hline(x-5,138,3,"b")
  c.hline(x-10,155,20,"b");c.hline(x+5,143,3,"l")
  c.rect(x-5,148,5,4,"B");c.hline(x+3,151,6,"b")
  let hand=left?-1:1
  const X=t=>x+t*hand
  c.line(X(14),115,X(21),118,"k",2)
  c.line(X(21),118,X(25),125,"k",2)
  c.line(X(25),125,X(24),146,"k",2)
  c.wire(X(15),139,X(24),146,9,"k",2)
  c.line(X(15),139,X(16),126,"k",3)
  c.line(X(16),126,X(13),123,"S",3)
  c.line(X(15),126,X(16),132,"T",2)
  c.line(X(16),127,X(20),132,"j",2)
  c.line(X(19),135,X(16),137,"j")
}
function shopDoor(c,x,paint){
  c.rect(x-19,98,39,69,"k");c.rect(x-17,101,34,65,"S")
  c.rect(x-16,102,32,63,"i");c.rect(x-15,103,30,62,paint)
  c.hline(x-15,103,30,"G");c.rect(x-12,106,24,27,"j")
  c.grad(x-11,107,22,25,"Qgnma","v",0)
  c.poly([x-11,107,x+4,107,x-11,125],"g");c.line(x-11,121,x-1,108,"G")
  c.hline(x-11,115,22,"a");c.vline(x-2,107,25,"a")
  c.line(x+5,118,x-2,124,"G");c.line(x-2,124,x+3,129,"S")
  c.rect(x-12,145,24,16,"a");c.rect(x-10,146,20,13,paint)
  c.rect(x+8,135,4,8,"j");c.rect(x+4,136,7,2,"W")
  c.hline(x-18,165,36,"g")
  c.rect(x-11,93,22,4,"k");c.hline(x-9,94,18,"O")
}
function glazing(c,x,w){
  const r=rng(x)
  c.rect(x-2,92,w+4,45,"j")
  c.grad(x,94,w,41,"ydQSxTmi","v",0)
  for(let u=x;u<x+w-3;u+=3+r(8)){
    let h=7+r(12)
    c.rect(u,134-h,4,h,"i")
  }
  c.poly([x,94,x+round(w*.54),94,x+3,120],"Q")
  c.line(x+2,119,x+round(w*.5),94,"d")
  for(let i=x+19;i<x+w-3;i+=21){
    c.rect(i,94,2,41,"j");c.vline(i+2,95,38,"s")
  }
  c.hline(x,104,w,"j");c.hline(x,105,w,"a");c.hline(x,135,w,"g")
  c.hline(x-2,137,w+4,"b")
}

function roadPole(c,x,y){
  c.rect(x-3,y,7,166-y,"j");c.hline(x-18,y+4,37,"j")
  c.vline(x-3,y,162-y,"g");c.vline(x-1,y+3,161-y,"s")
  for(let d of [-1,1]){
    c.rect(x-1+d*15,y-1,3,5,"t");c.hline(x-1+d*15,y-1,3,"G")
    c.line(x+d*14,y+5,x,y+12,"j")
  }
  c.rect(x-3,125,6,17,"b")
  for(let y=128;y<144;y+=5)c.line(x-3,y,x+2,y-4,"p",2)
}
scene("station_front",{w:1100,h:172},c=>{
  const r=rng(124)
  roadPole(c,25,23);roadPole(c,955,33)
  c.wire(10,22,541,24,37,"j");c.wire(40,23,541,20,29,"a")
  c.wire(541,24,940,33,40,"j");c.wire(942,33,1101,42,30,"a")
  c.wire(969,33,1100,34,22,"s")
  // Price pylon, one lost number strip. The same sign is on the cooler wall.
  for(let x of [95,135]){
    c.rect(x,52,6,113,"j");c.rect(x,90,2,72,"S")
    c.rect(x-3,159,11,7,"a")
  }
  c.rect(85,32,65,69,"k");c.rect(86,33,63,65,"n");c.hline(86,33,63,"P")
  c.rect(87,34,61,31,"m");c.rect(87,66,61,4,"B");c.hline(87,66,61,"O")
  stationMark(c,103,50);c.text(121,42,"08","w",{scale:2,gap:1})
  for(let y of [73,85]){
    c.rect(89,y,56,10,"i");c.hline(90,y+1,53,"a")
    c.rect(92,y+3,22,4,"n")
    c.rect(94,y+3,7,1,"G")
    if(y==73)c.text(121,y+2,"3 8","G")
    else c.line(119,y+4,141,y+7,"s",2)
  }
  ivy(c,86,33,18,19,35)
  // Pumps and roof are projected separately from the wall.
  // Storefront x420..623. High parapet of the taller garage next to it.
  c.rect(417,53,477,114,"k")
  c.grad(421,68,469,95,"astqQQqssaa","v",0)
  c.rect(420,137,471,25,"m");c.rect(420,136,471,5,"b")
  c.hline(421,136,469,"R");c.hline(422,162,469,"s")
  for(let x=422;x<894;x+=17){
    c.vline(x,71,65,"s");c.vline(x,141,21,"n")
  }
  for(let x=420;x<894;x+=3+r(12)){
    let h=4+r(19)
    c.rect(x,68,1+r(3),h,"s");c.vline(x+2,68,h+6,"a")
  }
  c.rect(623,29,167,136,"j");c.grad(625,30,163,132,"aaSSssaaa","v",0)
  for(let x=630;x<784;x+=9){
    c.vline(x,33,124,"a");c.vline(x+1,34,119,"s")
  }
  c.rect(617,26,177,7,"j");c.hline(618,26,175,"G");c.hline(619,28,171,"S")
  for(let x of [418,608,790,884]){
    c.rect(x,54,9,112,"j");c.vline(x,57,103,"g");c.rect(x+2,76,3,86,"s")
  }
  vent(c,430,39);vent(c,552,39);vent(c,810,38)
  c.rect(573,20,4,21,"j");c.hline(571,21,8,"q")
  c.vline(541,17,37,"s");c.hline(534,20,22,"j");c.hline(537,24,14,"a")
  for(let [x,w] of [[409,211],[787,114]]){
    c.rect(x,51,w,19,"j");c.rect(x,52,w,10,"B")
    c.rect(x,52,w,6,"r");c.hline(x,51,w,"P");c.hline(x,59,w,"o")
    c.rect(x,64,w,3,"a");c.hline(x,64,w,"S")
    for(let j=4;j<w-10;j+=14+r(15))c.rect(x+j,53,2,3+r(5),"b")
  }
  glazing(c,428,39);glazing(c,514,90)
  // Ruptured end pane, with a view of the rack through the missing glass.
  c.poly([556,106,573,106,577,112,574,125,577,134,556,134,560,127,556,123,562,114],"k")
  c.poly([579,111,587,116,594,110,602,108,602,133,579,133],"j")
  c.line(556,123,562,114,"U");c.line(561,114,557,108,"v")
  c.line(579,110,586,115,"G");c.line(587,116,594,109,"u")
  c.hline(562,128,12,"n");c.hline(580,128,21,"s")
  c.hline(565,134,4,"v");c.hline(589,133,7,"U")
  c.line(430,112,455,102,"U");c.line(448,105,456,100,"C")
  c.poly([431,96,446,96,430,104],"p")
  c.line(518,130,545,109,"U");c.line(529,125,542,115,"U")
  shopDoor(c,490,"u");shopDoor(c,834,"b")
  c.rect(461,39,81,30,"j");c.rect(462,40,79,28,"n");c.hline(462,40,78,"w")
  stationMark(c,478,53);c.text(497,45,"08","W",{scale:3,gap:1})
  c.hline(497,63,34,"o");c.hline(527,46,10,"v");c.hline(527,49,6,"g")
  c.rect(463,65,5,3,"t");c.hline(468,65,6,"B")
  // A half torn poster taped inside the glass. Age has faded the ink.
  c.poly([432,106,448,105,449,114,444,119,444,123,440,122,439,126,435,123,433,125],"a")
  c.poly([432,106,447,105,448,114,444,117,443,121,440,120,438,124,434,122,433,124],"y")
  c.line(433,109,446,108,"b",2);c.hline(435,112,7,"q");c.hline(436,114,9,"Q")
  c.rect(437,117,4,2,"l");c.line(431,106,435,105,"g");c.hline(444,105,5,"g")
  c.poly([451,121,462,122,460,128,454,130,455,127,451,128],"Q")
  c.hline(453,124,5,"b");c.hline(457,126,4,"q")
  // Faded masonry, a couple of missing cladding strips and a corroded drain.
  for(const [x,y,u] of [[529,152,19],[553,143,7],[434,154,13],[844,91,18],[577,144,11]]){
    c.hline(x,y,u,"T");c.hline(x+2,y+1,round(.6*u),"i");c.vline(x+3,y+2,4,"T")
  }
  for(let x of [598,612,879]){
    c.vline(x,69,65,"j");c.vline(x+1,69,57,"S")
    c.hline(x-1,87,4,"q");c.hline(x-1,117,4,"q")
  }
  c.rect(613,117,5,36,"j");c.vline(614,118,31,"l");c.line(614,149,610,157,"s",3)

  // Roller shutter and lintel. The painted opening matches the repair animation.
  c.rect(637,80,115,86,"k");c.rect(645,87,99,78,"j")
  for(let y=87;y<160;y+=8){
    c.rect(645,y,99,7,"s");c.hline(645,y,99,"g");c.hline(645,y+6,99,"a")
    c.hline(646+r(46),y+2,18+r(24),"S")
  }
  for(let x of [639,745]){
    c.rect(x,87,6,77,"j")
    for(let y=91;y<162;y+=10)c.line(x,y+4,x+5,y,"p",3)
  }
  c.rect(634,73,121,11,"a");c.hline(634,73,121,"g")
  c.hline(638,81,115,"k")
  for(let [x,y,w] of [[647,137,12],[659,153,23],[715,154,17],[709,95,9],[678,146,12]]){
    c.hline(x,y,w,"q");c.hline(x+2,y+1,w-3,"t");c.vline(x+6,y,4,"q")
  }
  c.hline(646,161,95,"t");c.hline(648,159,42,"q")
  c.line(715,143,730,145,"S");c.line(725,145,740,140,"g")
  c.rect(761,110,17,25,"j");c.rect(762,111,15,23,"S");c.hline(764,113,10,"g")
  c.rect(765,118,7,4,"h");c.vline(769,135,29,"a")
  c.wire(763,110,753,83,4,"k")
  for(let x of [802,863]){
    c.rect(x,135,6,31,"t");c.rect(x,135,4,27,"L");c.hline(x,135,5,"P")
    c.rect(x,141,5,6,"q");c.rect(x,152,5,6,"q")
  }
  c.rect(932,76,71,29,"j");c.rect(933,77,69,27,"n")
  c.hline(934,77,67,"v");c.text(939,83,"08","w",{scale:2})
  enamel(c,966,86,"ШОССЕ","w");c.hline(965,96,32,"U")
  ivy(c,417,53,37,29,153);ivy(c,572,52,43,19,199)
  ivy(c,771,26,15,33,936);ivy(c,857,52,40,39,207)
  for(let [x,w] of [[3,54],[77,48],[123,38],[188,9],[293,16],[402,54],[508,44],[585,39],[748,41],[865,59],[947,54],[1052,41]])
    growth(c,x,165,w,13,x*43)
})
sprite("canopy_lip",{w:480,h:176},c=>{
  const r=rng(474)
  c.rect(9,6,285,19,"j");c.rect(10,7,283,14,"B")
  c.rect(10,7,283,8,"r");c.hline(9,6,285,"P")
  c.hline(10,8,283,"R");c.hline(10,16,283,"O");c.hline(10,17,283,"o")
  c.hline(10,24,283,"S")
  for(let i=12;i<287;i+=9+r(18)){
    c.vline(i,7,13,"b");c.rect(i+1,8,2,2+r(9),"B")
    if(r(2))c.hline(i+5,19,6,"t")
  }
  ivy(c,10,6,43,29,58);ivy(c,224,6,29,18,44)
  growth(c,15,6,33,3,33)
  // Two cast pumps sit on the near island. The uprights and canopy
  // are independent planes in forecourt.gd.
  petrolPump(c,33,true);petrolPump(c,95,false)
  for(const x of [33,95]){
    c.hline(x-9,108,22,"b");c.hline(x-6,116,9,"T")
    c.hline(x-7,127,6,"g");c.rect(x+2,134,6,9,"B")
    c.hline(x+3,136,4,"p");c.hline(x+3,138,2,"L")
    c.rect(x-10,153,3,4,"t");c.px(x-7,155,"q")
    c.vline(x+7,147,6,"b");c.hline(x+5,156,7,"t")
  }
  c.line(89,113,95,115,"s");c.px(93,113,"g")
  c.poly([84,133,97,135,95,151,85,152],"b")
  c.poly([85,135,95,136,93,151,85,150],"H")
  c.vline(91,136,12,"k");c.hline(87,143,5,"r")
  c.poly([82,134,88,138,87,152,81,148],"r");c.line(82,135,81,149,"p")
  // Side of the building. Utility cabinet, louvres, conduit and a downpipe.
  c.rect(140,45,121,115,"a");c.grad(142,47,117,111,"sSmTas","v",0)
  c.rect(141,127,119,32,"m");c.hline(140,126,121,"b",3)
  c.rect(140,45,121,15,"b");c.hline(140,47,120,"L");c.hline(140,58,121,"D")
  c.rect(140,60,120,7,"j")
  for(let x=144;x<260;x+=13){c.vline(x,67,89,"a");c.vline(x+1,67,39,"s")}
  c.rect(148,73,66,20,"k");c.rect(150,74,62,17,"S")
  for(let x=153;x<211;x+=8)c.vline(x,74,16,"j",2)
  c.hline(148,92,66,"g");c.rect(187,104,39,29,"k");c.rect(188,105,37,26,"S")
  c.rect(190,107,19,16,"a");c.rect(193,109,14,6,"n")
  c.rect(215,109,7,5,"b");c.hline(216,110,4,"p")
  for(let x=192;x<223;x+=9){c.vline(x,132,22,"k");c.vline(x+1,132,20,"S")}
  c.rect(239,59,9,95,"k");c.rect(241,59,6,95,"s")
  c.vline(242,62,92,"g");c.hline(238,100,11,"a");c.hline(238,144,11,"a")
  growth(c,143,159,114,14,10)
  // The two broken planks are bolted to the studs, clear of the glass.
  for(const [y,dy] of [[50,5],[76,-13]]){
    c.poly([274,y,347,y+dy,342,y+dy+3,346,y+dy+7,274,y+7],"H")
    c.poly([274,y-1,346,y+dy-1,341,y+dy+2,346,y+dy+5,275,y+5],"L")
    c.line(274,y-1,346,y+dy-1,"P");c.line(283,y+1,321,y+dy*.6+2,"b")
    c.line(301,y+4,326,y+dy*.74+4,"p")
    for(let x of [279,299,339]){
      const k=y+round((x-274)*dy/72)+2
      c.rect(x,k,2,2,"H");c.px(x,k,"G")
    }
  }
  // Chipped door lintels, shop name and the repair shop fascia.
  c.rect(274,94,67,16,"m");c.hline(274,94,67,"v")
  c.hline(274,109,67,"j");enamel(c,287,99,"МАГАЗИН","w")
  c.rect(273,117,112,24,"j");c.rect(274,118,110,21,"b");c.hline(274,118,110,"P")
  c.circ(285,126,6,"w");c.circ(282,123,4,"b");c.line(288,129,294,135,"w",3)
  enamel(c,304,122,"СЕРВИС","w",2)
  c.hline(306,138,11,"t");c.rect(379,119,4,3,"t")
  // Low objects anchoring the walls to the pavement.
  for(let i=0;i<3;i++){
    let x=391+(i===2?4:0), y=148-i*9
    c.ellipse(x+14,y+6,14,4,"k");c.rect(x,y,29,6,"j")
    c.ellipse(x+14,y,14,4,"s");c.ellipse(x+14,y,10,2,"k")
    c.hline(x+7,y-3,11,"g")
    for(let j=1;j<29;j+=4)c.line(x+j,y+3,x+j-2,y+7,"k")
  }
  c.ellipse(426,140,13,16,"k");c.ellipse(422,140,11,16,"s")
  c.ellipse(422,140,8,12,"k");c.ellipse(422,140,6,9,"i")
  c.line(415,128,421,125,"g");c.vline(411,137,7,"S")
  cartons(c,314,148,25,15,true)
  c.rect(279,152,28,11,"D");c.hline(279,152,28,"r")
  for(let j=0;j<5;j++)c.rect(281+j*5,155,3,5,"k")
  refuse(c,343,163,1)
  // Cut steel exterior dustbin, tipped onto one side.
  c.poly([368,81,396,74,399,92,373,99],"k")
  c.poly([369,82,395,75,397,90,373,96],"n")
  for(let i=0;i<3;i++)c.line(370+i,83+4*i,394+i,77+4*i,"u")
  c.ellipse(395,83,6,10,"S");c.ellipse(396,83,4,8,"k");c.line(392,77,395,74,"G")
  c.poly([398,94,401,89,410,92,419,90,423,98,406,99],"a")
  c.line(400,92,409,94,"g");c.line(417,94,423,97,"q");refuse(c,426,99,1)
  c.hline(391,100,41,"j")
  // Pump numbers and one missing lens.
  for(let i=0;i<2;i++){
    let x=310+25*i
    c.rect(x,9,19,19,"k");c.rect(x+1,10,17,17,"n");c.hline(x+1,10,17,"v")
    c.text(x+5,13,i?"2":"1","w",{scale:2})
    if(i)c.line(x+2,21,x+5,25,"s")
  }
  // Oxidised bollards set in front of the pumps.
  for(let i=0;i<2;i++){
    let x=361+17*i
    c.rect(x-2,39,12,4,"k");c.rect(x,13,8,28,"H")
    c.rect(x+1,12,6,26,"b");c.hline(x+1,12,6,"P")
    c.vline(x+1,14,21,"L");c.rect(x,17,7,5,"y")
    c.hline(x+1,20,3,"P");c.rect(x,33,5,5,"t")
    if(i){c.rect(x+2,15,4,4,"H");c.vline(x+3,19,6,"b")}
  }
  // Patches of verge are independent of the base wall.
  growth(c,8,87,68,15,200);growth(c,87,87,47,9,456)
  ivy(c,409,17,57,29,84)
})
