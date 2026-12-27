// Ground Control pistol set. No samples, same deterministic take on every build.
// Run node side/source/pistol.cjs from the Godot project root.
const fs = require('node:fs')
const SR=48000, TAU=2*Math.PI
let seed
const rand=()=>((seed=Math.imul(seed,1664525)+1013904223>>>0)/2147483648-1)
const samples=s=>Math.round(s*SR)
const signal=n=>new Float64Array(samples(n))
function burst(dst,at,rise,decay,level,lo,hi) {
  const start=samples(at), end=Math.min(dst.length,start+samples(decay*10))
  const a=1-Math.exp(-TAU*lo/SR), b=1-Math.exp(-TAU*hi/SR)
  let slow=0,fast=0
  for(let i=start;i<end;i++){
    let t=(i-start)/SR
    fast+=b*(rand()-fast)
    slow+=a*(fast-slow)
    dst[i]+=level*(fast-slow)*Math.exp(-t/decay)*(1-Math.exp(-t/rise))
  }
}
function pulse(dst,at,size,scale) {
  for(let i=samples(at),j=0;j<samples(size*8);i++,j++){
    let t=j/(SR*size)
    dst[i]+=scale*(1-t)*Math.exp(-t)*(1-Math.exp(-25*t))
  }
}
function slide(x,at,vol) {
  burst(x,at,0.00006,0.005,vol,1800,13500)
  burst(x,at+0.0024,0.00008,0.004,vol*0.6,1200,6600)
  for(const hz of [1760,2718,3670,6301]){
    let phase=0
    for(let i=samples(at),j=0;j<samples(0.038);i++,j++){
      phase+=TAU*hz/SR
      x[i]+=0.082*vol*Math.sin(phase)*Math.exp(-j/(0.006*SR))
    }
  }
}
function chamber(inp,inside,pan) {
  const out = Float64Array.from(inp)
  // Distinct early reflections followed by a progressively darker, diffuse tail.
  const times=inside?[.006,.011,.017,.022,.027,.043,.054,.066]:[.019,.057,.086,.128,.174,.231]
  for(const [i,delay] of times.entries()){
    const offset=samples(delay+pan*rand()*.0016)
    const amount=(inside?.40:.18)*Math.pow(.80,i)*(i%2?-1:1)
    let pole=0
    for(let n=offset;n<out.length;n++){
      pole+=(inp[n-offset]-pole)*(inside?.63:.28)
      out[n]+=amount*pole
    }
  }
  for(let k=0;k<24;k++){
    let buf=signal(.025+0.003*k+.002*rand()),damp=0
    let tail=inside?.60:1.05
    let decay=Math.pow(.001,buf.length/(SR*tail))
    let a=(inside?.058:.021)*Math.pow(.972,k)*(k%3?1:-1)
    for(let i=0;i<out.length;i++){
      const index=i%buf.length
      damp+=(buf[index]-damp)*(inside?.45:.19)
      out[i]+=damp*a
      buf[index]=inp[i]+damp*decay
    }
  }
  let dc=0
  return out.map((v,i)=>{
    dc+=.0034*(v-dc)
    return Math.tanh(1.28*(v-dc))*Math.min(1,(out.length-i)/1500)
  })
}
function write(name,l,r,peak=.90) {
  const size=l.length*4
  const b=Buffer.alloc(44+size)
  b.write("RIFF",0);b.writeUInt32LE(36+size,4);b.write("WAVEfmt ",8)
  b.writeUInt32LE(16,16);b.writeUInt16LE(1,20);b.writeUInt16LE(2,22)
  b.writeUInt32LE(SR,24);b.writeUInt32LE(4*SR,28)
  b.writeUInt16LE(4,32);b.writeUInt16LE(16,34);b.write("data",36);b.writeUInt32LE(size,40)
  const max=Math.max(...l.map(Math.abs),...r.map(Math.abs))
  for(let i=0;i<l.length;i++){
    b.writeInt16LE(Math.round(peak*32767*l[i]/max),44+i*4)
    b.writeInt16LE(Math.round(peak*32767*r[i]/max),46+i*4)
  }
  fs.writeFileSync('side/'+name+'.wav',b)
}
for(let variant of [0,1]){
  for(let inside of [false,true]){
    seed=567+variant*63
    let x=signal(inside?.68:1.08)
    const d=1+0.07*variant
    pulse(x,.0002,.00019*d,2.2)
    pulse(x,.00054,.00145*d,2.7)
    pulse(x,.0048,.0017*d,-1.23)
    burst(x,.0001,.000095,.0063,2.1,1800,15500)
    burst(x,.0007,.00042,.0165,2.9,500,5600)
    burst(x,.0012,.0007,.0315,4.8,95,920)
    burst(x,.0015,.0012,.041,4.9,40,260)
    burst(x,.004,.002,.058,.37,410,3550)
    slide(x,.0104,.68)
    slide(x,.047+variant*.002,.58)
    write('pistol_'+(inside?'room':'road')+variant,chamber(x,inside,1),chamber(x,inside,-1))
  }
}
const clink=signal(.21)
for(let [t,v] of [[0,1],[.053,.35],[.096,.14]]){
  burst(clink,t,.00003,.002,.4*v,3400,11500)
  for(let f of [3405,5582,8893,10201]){
    for(let j=samples(t);j<clink.length;j++){
      const u=j/SR-t
      clink[j]+=.11*Math.sin(TAU*f*u)*Math.exp(-u*58)*v
    }
  }
}
write('brass',clink,clink,.58)
