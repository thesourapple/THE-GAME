'use strict'
const fs=require('node:fs'),z=require('node:zlib')
const reference=["000000","20212c","2a2d40","363b4f","575864","969594","c3b29c","ae7754","d39668","e4a672","302624","50392f","714e3e","937253","b18a57","8c4233","413f2e","525239","626242","6f6c4c","202b22","2f3e2e","3e4b36","1b1a23","32323e","40404c","5a5c60","7e7e7e","afaaa1","b45b35","c87140","df9258"]
const palette=["000000","111723","212c47","364366","4c5672","b4b1a3","e1d3b8","b8764e","edaa70","ffc68b","302125","553730","8a5740","a0764c","bd9154","a04531","41432b","61603a","777945","969453","12271e","28462f","456344","1b1b26","333845","484d5a","595f68","8c8e8a","b5b2a6","ac512c","d0783f","f5b465"]
function readPNG(file){
 const src=fs.readFileSync(file),w=src.readUInt32BE(16),h=src.readUInt32BE(20),bpp=src[25]===2?3:4
 if(src[24]!==8||![2,6].includes(src[25])||src[28])throw Error('Use a non-interlaced 8-bit RGB or RGBA PNG')
 let blocks=[]
 for(let i=8;i<src.length;){let l=src.readUInt32BE(i);if(src.toString('ascii',i+4,i+8)==='IDAT')blocks.push(src.subarray(i+8,i+8+l));i+=12+l}
 let x=z.inflateSync(Buffer.concat(blocks)),row=w*bpp+1
 for(let y=0;y<h;y++){
  let start=y*row+1,f=x[start-1]
  for(let i=start;i<start+row-1;i++){
   const a=i<start+bpp?0:x[i-bpp],b=y?x[i-row]:0,c=i<start+bpp||!y?0:x[i-row-bpp]
   const pa=Math.abs(b-c),pb=Math.abs(a-c),pc=Math.abs(a+b-2*c)
   x[i]+=f===0?0:f===1?a:f===2?b:f===3?(a+b)>>1:pa<=pb&&pa<=pc?a:pb<=pc?b:c
  }
 }
 return {w,h,pixel:(u,v)=>{if(u<0||u>=w||v<0||v>=h)return [0,0,0,0];const k=v*row+1+u*bpp;return [x[k],x[k+1],x[k+2],bpp===3?255:x[k+3]]}}
}
function u32(n){let b=Buffer.alloc(4);b.writeUInt32BE(n>>>0);return b}
function chunk(id,d){
 const b=Buffer.concat([Buffer.from(id),d]);let c=-1
 for(let a of b){c^=a;for(let i=0;i<8;i++)c=(c>>>1)^((c&1)?0xedb88320:0)}
 return Buffer.concat([u32(d.length),b,u32(~c)])
}
function indexed(w,h,rows,palette){return Buffer.concat([
 Buffer.from('89504e470d0a1a0a','hex'),chunk('IHDR',Buffer.concat([u32(w),u32(h),Buffer.from([8,3,0,0,0])])),
 chunk('PLTE',Buffer.from(palette.join(''),'hex')),chunk('tRNS',Buffer.of(0)),chunk('IDAT',z.deflateSync(rows,{level:9})),chunk('IEND',Buffer.alloc(0))
])}
module.exports={readPNG,indexed,reference,palette}
