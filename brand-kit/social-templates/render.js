// Renders every slide in the BOATS social templates to high-quality PNGs.
// Usage (from this folder):  node render.js            -> all templates
//                            node render.js gold-poster -> one template
// Output: out/<template>-slide<N>.png at 2160x2700 (2x Instagram portrait 1080x1350).
const {chromium}=require('playwright'); const fs=require('fs'); const path=require('path');
(async()=>{
  const only=process.argv[2]; const files=fs.readdirSync(__dirname).filter(f=>f.endsWith('.html')&&(!only||f===only+'.html'||f===only));
  fs.mkdirSync(path.join(__dirname,'out'),{recursive:true});
  const b=await chromium.launch(); const p=await b.newPage({viewport:{width:1080,height:1350},deviceScaleFactor:2});
  for(const f of files){ await p.goto('file://'+path.join(__dirname,f)); await p.waitForTimeout(2500);
    const n=await p.locator('.s').count();
    for(let i=0;i<n;i++){ const out=path.join(__dirname,'out',`${f.replace('.html','')}-slide${i+1}.png`); await p.locator('.s').nth(i).screenshot({path:out}); console.log('saved',out); } }
  await b.close(); })();
