// Ground Control / service road, late summer.
// Build with pxl and copy the two scenes to side/. The tree silhouettes
// tile at 740 units. Keep the sun gap above the first stretch of guardrail.
const rng=seed=>limit=>Math.floor((seed=(Math.imul(seed,1664525)+1013904223)>>>0)*limit/4294967296)
const round=Math.round
pal({
 A:"#748aa1",B:"#9697a1",C:"#bda4a0",D:"#dbaca0",E:"#f2bc99",F:"#ffd19e",G:"#ffe4b2",
 H:"#fff5ce",I:"#ffeabc",J:"#ffd99e",K:"#f3c091",L:"#dca885",M:"#c49479",
 N:"#a27a6c",O:"#816d68",P:"#68636a",Q:"#505961",R:"#454e59",
 a:"#15212b",b:"#1e2a31",c:"#293536",d:"#38423b",e:"#4c533f",f:"#636441",
 g:"#85804a",h:"#ab904c",i:"#cda555",j:"#efd07a",k:"#111c25",
 t:"#3b3534",u:"#5c4b3c",v:"#8e6943",w:"#bb8951",x:"#414744",y:"#615846",z:"#8a7553"
})

scene("horizon",{w:448,h:178},c=>{
  const r=rng(221)
  c.grad(0,0,448,102,"AABBCCDDEEFFFGG","v",0)
  c.rect(0,102,448,76,"L")
  // Low broken clouds laid in broad interlocking shapes.
  for(const [x,y,span] of [[-8,31,86],[63,17,51],[258,24,137],[334,39,132],[11,51,101],[216,56,92]]){
    let off=0
    while(off<span){
      const w=16+r(29),h=2+r(4)
      c.poly([x+off,y,x+off+9,y-h,x+off+w-4,y-h+1,x+off+w+5,y+1,x+off+10,y+1],y<34?"C":"E")
      c.hline(x+off+7,y+2,w-4,y<34?"D":"F")
      off+=w-7
    }
    c.hline(x+11,y+5,round(span*.47),y<34?"D":"G")
  }
  c.circ(148,72,23,"G");c.circ(148,72,16,"I");c.circ(148,72,13,"H")
  c.hline(110,69,29,"I");c.hline(156,78,36,"G")
  c.hline(37,74,56,"G");c.hline(210,67,60,"G")
  // In the valley the ridges lose contrast towards the sun.
  for(const [base,col,jag] of [[88,"L",3],[103,"N",5],[119,"P",7]]){
    for(let x=0;x<448;x++){
      const y=round(base+9*Math.sin(x*.026+base)+4*Math.cos(x*.039-base)+2*Math.sin(x*.087))
      c.vline(x,y-r(jag),178-y+jag,col)
      if(r(9)==0){
        const h=3+r(jag+2)
        c.poly([x-3,y+3,x,y-h,x+3,y+3],col)
      }
    }
  }
},glow("H",{r:66,strength:.60,bands:36,color:"#ffd181"}))

scene("canopy",{w:740,h:170},c=>{
  const r=rng(975)
  // Each bough has one connected shadow, several leaf masses and a single
  // broken rim towards the low sun. No all-over stippling on the walk line.
  function clump(x,y,w,h,ramp){
    const X=n=>x+round(n*w),Y=n=>y+round(n*h)
    c.poly([X(-1),Y(.32),X(-.83),Y(-.28),X(-.33),Y(-.87),X(.43),Y(-.77),
      X(.98),Y(-.22),X(.88),Y(.36),X(.36),Y(.87),X(-.45),Y(.76)],ramp[0])
    for(let i=0;i<16;i++){
      const a=i*.3927
      const u=X(Math.cos(a)*.81),v=Y(Math.sin(a)*.72)
      const size=round(w*.21)+r(4)
      c.ellipse(u,v,size,round(h*.26)+r(3),ramp[0])
      if(i%3==0)c.ellipse(u+r(8)-5,v+3,4,3,ramp[0])
    }
    for(let j=0;j<10;j++){
      const p=-.91+j*.18
      const u=X(p), v=Y(-Math.sqrt(1-p*p)*.80)+r(5)-3
      const l=3+r(6)
      c.ellipse(u,v,l,2+r(5),ramp[1])
      c.ellipse(u-2,v-3,l-2,2+r(3),ramp[2])
      if(j<7 && r(3)>0){
        c.hline(u-3,v-5,2+r(6),ramp[3]);c.hline(u-6,v-4,4,ramp[3])
        if(r(3)==0)c.rect(u-8,v-7,2,2,ramp[3])
      }
    }
    for(let i=0;i<7;i++){
      let u=x+r(w*2)-w,v=y+r(h)-round(h*.56)
      c.ellipse(u,v,2+r(5),1+r(3),ramp[1])
    }
    // A few overhanging sprays break up the lower canopy, away from
    // the sky edge. Choose the lit side for each connected group.
    const leaf=rng(x*501+y*233+w)
    for(let i=0;i<6;i++){
      let u=X(-.96+leaf(174)*.01),v=Y(.36+leaf(45)*.01)
      const shade=i%3===0?ramp[1]:ramp[0]
      c.line(u-4,v-3,u+1,v+4,shade,2)
      c.rect(u-6,v+2,7,3,shade);c.rect(u+2,v+2,5,2,shade)
      c.hline(u-6,v+6,4,shade);c.hline(u+1,v+5,4,shade)
    }
    if(ramp[0]==="x"||ramp[0]==="b"){
      for(let j=0;j<7;j++){
        const u=X(-.87+leaf(82)*.01),v=Y(-.42+leaf(77)*.01)
        c.hline(u,v,3+leaf(6),ramp[1]);c.hline(u+1,v-1,5,ramp[1])
        c.hline(u-3,v+2,3,ramp[2]);c.rect(u+3,v+2,2,2,ramp[1])
      }
    }
  }
  // The intermediate trees are grouped to leave sight lines to the hills.
  for(const [x,y,w] of [[66,70,43],[118,94,41],[178,110,31],[314,81,45],
            [365,63,30],[422,97,42],[542,92,38],[628,69,39],[669,91,36]]){
    c.line(x-3,162,x,y,"x",4)
    for(const dir of [-1,1]){
      c.line(x-2,y+42,x+dir*round(w*.62),y+8,"x",2)
      clump(x+dir*round(w*.41),y+13,round(w*.60),16,"xeyz")
    }
    clump(x,y-3,round(w*.69),20,"xefg")
  }
  // Roots flare out onto the bank. Draw tapering limbs before the leaves.
  function oak(x,lean,fork,span){
    const k=x+lean
    c.poly([x-15,161,x-6,130,k-6,fork+14,k-1,fork-20,k+4,fork,k+9,fork+40,x+8,138,x+17,162],"a")
    c.poly([x-7,146,k-6,fork+14,k-1,fork-20,k+1,fork+32,x-2,125],"t")
    c.line(x-6,129,k-6,fork+14,"u",2);c.line(k-6,fork+14,k-2,fork-17,"v")
    for(const dir of [-1,1]){
      const limb=k+dir*span,elbow=k+dir*round(span*.53),rise=fork-(dir==1?14:28)+((x+dir*11)%23)-11
      c.poly([k-4,fork+38,elbow,rise+20,limb,rise,elbow,rise+26,k+3,fork+46],"a")
      c.line(k-4,fork+38,elbow,rise+20,"u")
      c.line(elbow,rise+20,limb,rise,"t",2)
      c.line(elbow,rise+22,elbow+dir*6,rise-4,"b",3)
      c.line(limb,rise,limb+dir*9,rise-15,"b",2)
      c.line(limb,rise,limb+dir*19,rise-5,"b")
      clump(limb,rise-3,24,13,dir<0?"cdfh":"bcef")
      clump(elbow,rise-9,31,20,dir<0?"cegi":"bcdf")
    }
    // A few bare dead twigs and a broken low branch in silhouette.
    const dir=lean<0?-1:1
    const knot=fork+52+(x%19)
    c.poly([k,knot+7,k-dir*15,knot-10,k-dir*24,knot-22,k-dir*23,knot-27,k-dir*11,knot-11,k,knot],"a")
    c.line(k-dir*15,knot-10,k-dir*32,knot-15,"b")
    c.line(k-dir*18,knot-12,k-dir*27,knot-23,"a")
    c.line(k-dir*22,knot-27,k-dir*24,knot-28,"v",2)
    clump(k,fork-32,36,25,"bcdg")
    clump(k+10,fork-54,29,19,"bcdf")
  }
  oak(73,10,45,48);oak(377,-9,41,54);oak(535,13,63,56);oak(682,-8,31,41)
  // Lower brambles at the edge of the asphalt, in broken runs.
  c.rect(0,151,740,19,"b")
  for(let x=18;x<723;x+=17+r(24)){
    const y=148+r(9),w=18+r(12)
    clump(x,y,w,9+r(7),r(3)==0?"cdeg":"bcde")
  }
  // Share a bramble across the wrap instead of cutting a dark edge.
  for(let x of [0,740]){
    c.ellipse(x,155,22,13,"b");c.ellipse(x,144,12,5,"c")
    c.ellipse(x,140,7,2,"d");c.hline(x-5,138,6,"e")
  }
  for(let x=0;x<740;x+=4+r(7)){
    const h=3+r(12)
    c.line(x,166,x-2,166-h,"a",2)
    c.line(x,166,x+6,166-h,"c",2)
    if(r(3)==0)c.hline(x+3,166-h,5,"f")
  }
})
