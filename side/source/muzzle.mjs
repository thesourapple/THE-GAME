// Optional regeneration: node side/source/muzzle.mjs <pixelfx folder>.
// PixelFX 0.3.1, projectiles/muzzle-pistol. See side/muzzle.LICENSE.txt.
import { resolve } from "node:path";
import { pathToFileURL } from "node:url";
const root = process.argv[2];
const { loadEffect, renderFrames, canvas, save } = await import(pathToFileURL(resolve(root,"tools/lib/fxlib.mjs")));
const fx = await loadEffect("projectiles/muzzle-pistol");
const sheet = canvas(12*96, 3*72, [0,0,0,0]);
for(let j=0;j<3;j++){
  const result = renderFrames(fx, {seed: [13,5,21][j],bg:"none",options:{height:26,brass:["#010101","#020202","#030303","#040404"]}});
  for(let i=0;i<12;i++){
    // Cases are simulated separately, so they can bounce on either elevation.
    const rgba = result.frames[i].clear;
    for(let k=0;k<rgba.length;k+=4){
      if(rgba[k]<7 && rgba[k+1]<7 && rgba[k+2]<7)rgba[k+3]=0;
    }
    sheet.paste(rgba,96,72,96*i,72*j);
  }
}
save(resolve("side/muzzle.png"),sheet.png());
