// Dusk, 384 x 216 viewport, 504 pixels of camera travel.
pal({ A:"#2a4c56", B:"#39626b", C:"#577c7b", D:"#839788", E:"#b7ac86",
 F:"#e8b474", G:"#ffd28b", H:"#fff2be", I:"#e99661", J:"#748578",
 L:"#486861", M:"#375855", N:"#294844", O:"#1e3737", P:"#142c2e",
 Q:"#0d2124", R:"#0b181c", S:"#72988a", T:"#ff7542", U:"#9b9d7e" })
const rnd=seed=>n=>((seed=Math.imul(1664525,seed)+1013904223>>>0)/4294967296*n)|0
const round=Math.round
function tree(c,x,y,h,shade,seed){
  const r=rnd(seed)
  c.line(x,y-h,x,y,shade,h>70?2:1)
  for(let i=2;i<h*.88;i+=1+r(3)){
    const l=1+r(2)+round(i*0.20*(0.40+r(60)/100))
    for(const d of [-1,1]){
      const w=l+r(Math.max(1,l*.37))
      const v=y-h+i
      if(h>34)c.poly([x,v-1,x+d*w,v+round(w*.68),x,v+round(w*.52)+3],shade)
      c.line(x,v,x+d*w,v+round(w*.53),shade)
      for(let j=1;j<w;j+=1+r(2)){
        const p=v+round(j*.5)
        c.line(x+j*d,p,x+(j+1+r(3))*d,p+1+r(4),shade)
      }
    }
  }
}
function ridge(c,w,h,seed,shade,jag,trees){
  const r=rnd(seed)
  for(let x=0;x<w;x++){
    const y=h+round(Math.sin(x*.027+seed)*8+Math.cos(x*.042-seed)*3+Math.sin(x*.012)*9)+r(jag)
    c.vline(x,y,172-y,shade)
    if(trees && r(3)===1)tree(c,x,y+4,4+r(trees),shade,x*128)
  }
}
scene("dusk",{w:448,h:178,bg:"A"},c=>{
  const r=rnd(647)
  c.grad(0,0,448,99,"ABCDEFG","v",0.79)
  c.rect(0,99,448,79,"G")
  for(let i=0;i<42;i++){
    const x=r(448),y=r(65),w=7+r(68)
    const col=y<21?"B":y<38?"C":y<55?"D":"E"
    c.hline(x,y,w,col)
    c.hline(x+5,y+1,w-5,col)
    for(let k=0;k<w;k+=6+r(13)) c.hline(x+k,y-r(3)-1,3+r(18),col)
    c.hline(x+w-12,y+2,14+r(24),y>43?"F":y>25?"D":"C")
  }
  c.circ(143,68,16,"G");c.circ(143,68,13,"H")
  c.hline(103,72,37,"G");c.hline(146,78,46,"F")
  c.hline(68,67,58,"F");c.hline(150,61,35,"G")
  ridge(c,448,90,5,"U",3,0)
  ridge(c,448,101,1,"J",4,5)
  ridge(c,448,120,8,"L",4,10)
},glow("H",{r:35,strength:.64,bands:10,color:"#ffb060"}))

function mast(c,x,start,base,w,col,led){
  c.vline(x,start,base-start,col)
  const y=start+20
  for(let d of [-1,1]){
    c.line(x+d*2,y,x+w*d,base,col,2)
    c.line(x,y+17,x+76*d,base,col)
    c.line(x,y+38,x+90*d,base,col)
    c.vline(x+4*d,y-6,20,col)
    c.rect(x+5*d-1,y-5,3,12,col)
  }
  for(let i=y;i<base;i+=10){
    const b=round((i-y)/(base-y)*(w-2))+2
    c.line(x-b,i,x+b+1,i+10,col);c.line(x+b,i,x-b-1,i+10,col)
    c.hline(x-b,i,2*b+1,col)
  }
  for(const i of [y+4,y+24,y+53]){
    c.rect(x-10,i,21,3,col)
    c.box(x-10,i-3,21,4,col)
  }
  c.line(x-3,y-1,x-3,y-11,col)
  c.rect(x-1,start,3,2,led)
  c.line(x+4,y+23,x+10,y+16,col)
  c.circ(x+10,y+16,3,col)
}
scene("relay",{w:550,h:175},c=>{
  const r=rnd(1403)
  for(let i=0;i<36;i++){
    let x=r(550),w=8+r(24),y=95+r(30)
    c.rect(x,y,w,52,"L"); c.rect(x+2,y-r(5),5,10,"L")
    if(r(3)===1)c.vline(x+5,y-15,17,"L")
    for(let j=2;j<w-3;j+=4)if(r(5)==0)c.hline(x+j,y+5,2,"E")
  }
  mast(c,216,13,140,11,"M","T")
  mast(c,469,52,145,7,"M","T")
  ridge(c,550,135,16,"M",5,20)
  for(let x=0;x<558;x+=4+r(10)){
    const h=r(22)+(x<88 || (x>264&&x<360) || x>485?58:25)
    tree(c,x,145,h,"M",x*71)
  }
  ridge(c,550,149,20,"N",4,28)
  for(let i=0;i<18;i++){
    const x=r(540),y=r(5)+137
    c.hline(x,y,22+r(57),"M")
  }
},glow("T",{r:6,strength:1.0}))
scene("treeline",{w:709,h:174},c=>{
  const r=rnd(34)
  for(let x=0;x<712;x+=6+r(8)){
    const z=Math.cos(x*.0195)-.5*Math.sin(x*.056)
    let h=round(56+Math.max(0,z)*47)+r(28)
    if(x>100&&x<240)h=23+r(21)
    tree(c,x,169,h,"O",x*37)
  }
  for(const [x,h] of [[6,184],[26,139],[68,103],[86,75],[246,110],[270,126],[296,144],[366,105],[548,124],[528,102],[681,180]])
    tree(c,x,168,h,"P",91*x)
  for(let x=0;x<710;x+=6+r(8)) tree(c,x,171,18+r(27),"P",x*263)
})
