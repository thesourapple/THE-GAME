// Radio operator. Seat and wheels stay fixed as the shoulders turn.
// Separate transparent cells are drawn at his interaction point in the house.
pal({K:"#101520", P:"#1d2330", Q:"#35435a", T:"#566e82", S:"#91aeae",
     J:"#18313f", A:"#26515d", B:"#357785", C:"#599893",
     Z:"#935341", F:"#e39255", L:"#ffcf8b", W:"#ffeabc",
     G:"#77847e", D:"#bbc5af", H:"#f0e3be", O:"#d98032"})
sprite("radio_host",{w:160,h:44},c=>{
 // Cloth seat, brake lever and frame behind the hand rim.
 c.ellipse(18,42,17,1,"K")
 c.rect(28,12,2,16,"S");c.rect(28,11,7,2,"K");c.hline(31,11,4,"T")
 c.rect(25,14,3,14,"P");c.rect(9,26,21,3,"K")
 c.line(9,28,8,39,"S",2);c.line(9,36,24,32,"T")
 c.line(12,28,25,33,"Q",2)
 c.circ(7,39,3,"K");c.ring(7,39,2,"T");c.px(7,39,"S")
 c.rect(6,34,3,3,"Q");c.vline(8,36,3,"S")
 c.poly([10,25,15,23,25,24,25,29,12,28,10,27],"Q")
 c.hline(11,25,8,"T")
 for(let frame of [0,1]){
   const x=40+frame*40
   // Upper body, rolled cardigan and lap blanket.
   c.grid(x+10,12,`
     .......GGGG....
     ......JGGGGJ...
     .....BBBAAAAJ..
     ....BABBBBBBAJ.
     ....ABABBBBAAJ.
     ...JAAABBBAAAJ.
     ..JJJJABBBAAAJ.
     .AAJAJABBBAAAJ.
     .AJJAJABBAAAAJ.
     JJAJAJABBAAAAJ.
     FFAJAJAABAAAJJ.
     FFJJJJAAAAAJJJ.
     ..JJJJAAAAAJJJ.
     ...JJJJJJJJJJJ.`)
   c.grid(x+12,2,`
     ....KKKKK...
     ..KSHHHHKK..
     .KDHHHHGGKK.
     .HHHHHGGGKK.
     .LLLFFFGPPK.
     .PPPPPFFPTK.
     .SLPFPTKPTO.
     LLPPFFDKPTK.
     .HHDHHGKPPK.
     .ZHHHHDGG...
     .HHHHDDG....
     ..HHDDG.....
     ...HDD......`)
   if(frame)c.hline(x+13,8,3,"T")
   // Headset boom and microphone.
   c.line(x+20,11,x+18,14,"K");c.hline(x+11,14,8,"K");c.rect(x+10,13,3,2,"P")
   // Forearm rests on the rail.
   c.grid(x+9,16,`
      ..........CCCC..
      .........BBBBBC.
      .........BBBBAA.
      .........BBBBAA.
      .........BBBBAA.
      .........BBBAAA.
      ....CCCCCBBBAAA.
      .LLFBBBBBBBBAAA.
      LFFZABBBBBBAAA..
      F.ZZJAAAAAAAJ...`)
 }
 // Wheel and armrest overlay the moving torso.
 c.rect(129,26,20,2,"K");c.hline(129,26,17,"T")
 for(let angle of [0.28,1.06,1.85,2.63]){
   let a=Math.round(Math.cos(angle)*8),b=Math.round(Math.sin(angle)*8)
   c.line(143-a,32-b,143+a,32+b,"Q")
 }
 c.ring(143,32,10,"K");c.ring(143,32,9,"P");c.ring(143,32,8,"S")
 c.circ(143,32,2,"P");c.circ(143,32,1,"T");c.px(143,31,"H")
 c.vline(131,28,4,"S");c.rect(130,30,3,2,"K")
})
