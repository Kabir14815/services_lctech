const {chromium}=require(process.env.PLAYWRIGHT||'playwright');const {spawn}=require('child_process');
(async()=>{const mode=process.argv[2],b=await chromium.launch({channel:'chrome'});
const open=async(w,h)=>{const p=await b.newPage({viewport:{width:w,height:h}});p.on('pageerror',e=>console.log('ERR',e.message));await p.goto('file://'+__dirname+'/film.html',{waitUntil:'networkidle'});await p.evaluate(async()=>{await Promise.all(['800 40px Archivo','700 40px Archivo'].map(f=>document.fonts.load(f)));await document.fonts.ready});return p};
if(mode=='stills'){const p=await open(960,540);const out=process.argv[3];for(const t of process.argv.slice(4)){await p.evaluate(t=>seek(t),+t);await p.screenshot({path:out+'/f'+String(Math.round(t*100)).padStart(5,'0')+'.png'})}}
else{const enc=async(w,h,dur,fps,loop,out,crf)=>{const p=await open(w,h),f=spawn('ffmpeg',['-v','error','-y','-f','image2pipe','-c:v','mjpeg','-r',''+fps,'-i','-','-c:v','libx264','-crf',crf,'-preset','slow','-pix_fmt','yuv420p','-movflags','+faststart',out],{stdio:['pipe','inherit','inherit']});
for(let i=0;i<Math.round(dur*fps);i++){await p.evaluate(([t,l])=>seek(t,l),[i/fps,loop]);const s=await p.screenshot({type:'jpeg',quality:95});if(!f.stdin.write(s))await new Promise(r=>f.stdin.once('drain',r))}f.stdin.end();await new Promise(r=>f.on('close',r));await p.close();console.log('done',out)};
if(mode=='film')await enc(1920,1080,35,30,0,process.argv[3],'20');
else for(const i of[1,2,3,4])await enc(640,480,6.5,24,i,process.argv[3]+'/loop'+i+'.mp4','25')}
await b.close()})();
