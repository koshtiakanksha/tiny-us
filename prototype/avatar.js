// Draws a Tiny Us avatar. Used by avatar-style.html and avatar-parts.html.
// Everything is drawn in the stickers' own 320 x 320 space and in the same head pose,
// so any hair, beard or glasses fits any face.
// To add a hairstyle, outfit, beard or glasses: add ONE entry below. Nothing else changes.
const LINE='#2a1917'
const mix=(a,b,t)=>'#'+[1,3,5].map(i=>Math.round(parseInt(a.slice(i,i+2),16)*(1-t)+parseInt(b.slice(i,i+2),16)*t).toString(16).padStart(2,'0')).join('')
const COLOURS={
 skin:['Skin',['#f0c9ae','#dba583','#c68b66','#a06a49','#82523a','#654131']],
 eyeColour:['Eye colour',['#7a5140','#a87a45','#7d9468','#7496b0','#8f979c']],
 hairColour:['Hair colour',['#383134','#463633','#6b4a3b','#94674a','#c09c69','#8a5149','#9d9692','#7b7096']],
 clothColour:['Clothes colour',['#dcb672','#8f98b8','#c0918f','#8fa58b','#a898b8','#d8cbbb','#6d7d92','#574e52']],
}
const skinTones=c=>[c,mix(c,'#6b2a1a',.32),mix(c,'#b52f35',.45)]
const hairTones=c=>[c,mix(c,'#0c0506',.45),mix(c,'#e8cfc6',.42)]
const clothTones=c=>[c,mix(c,'#4a2a14',.36),mix(c,'#fff4dd',.36)]

// ---------- shapes that several hairstyles share ----------
const LONG='M196 62C168 62 152 84 143 108C134 126 122 138 108 146M196 64C224 72 238 100 246 142'
const HIGH='M112 128C122 118 124 100 134 88C160 78 206 72 226 84C234 98 236 110 246 122'
// A smooth sheet of hair between two edges, with strands that flow from one edge to the other
function sheet({smooth,warp,line,fill,within,hair,hairDark,hairLight},outer,inner,n=6){
 const a=smooth(outer.map(warp)),b=smooth(inner.map(warp)),d=new Path2D()
 a.forEach((q,i)=>i?d.lineTo(...q):d.moveTo(...q))
 // A soft, slightly uneven hem with rounded corners
 const [x1,y1]=a.at(-1),[x2,y2]=b.at(-1),h=u=>x1+(x2-x1)*u
 d.quadraticCurveTo(h(.04),y1+8,h(.22),y1+8);d.quadraticCurveTo(h(.4),y1+10,h(.5),y1+5);d.quadraticCurveTo(h(.7),y2+10,h(.86),y2+6);d.quadraticCurveTo(h(1),y2+4,x2,y2-6)
 b.slice(0,-1).reverse().forEach(q=>d.lineTo(...q));d.closePath()
 const strand=u=>{const q=new Path2D();a.forEach((v,i)=>q[i?'lineTo':'moveTo'](v[0]+(b[i][0]-v[0])*u,v[1]+(b[i][1]-v[1])*u));return q}
 line(d,hairDark,3);fill(d,hair)
 within(d,()=>{line(strand(0),hairDark,9,.35);line(strand(1),hairDark,11,.35);line(strand(.38),hairLight,13,.13);line(strand(.34),hairLight,6,.15);line(strand(.74),hairLight,5,.12)
  for(let i=1;i<n;i++)line(strand(i/n+(i%2?.03:-.02)),hairDark,i%2?1.5:.9,.5);line(strand(.3),hairLight,1.1,.35);line(strand(.42),hairLight,.9,.3)})
}
const longBack=({mass},bottom)=>mass([[190,42],[126,46],[86,88],[74,150],[68,210],[66,bottom-14],[84,bottom],[180,bottom-6],[256,bottom],[272,bottom-14],[270,200],[264,140],[248,86],[190,42]])
function longFront(k,bottom){
 sheet(k,[[194,54],[232,44],[260,88],[270,150],[272,215],[264,bottom-12]],[[194,60],[222,72],[240,112],[250,166],[250,220],[242,bottom]])
 sheet(k,[[206,46],[156,22],[104,54],[78,118],[67,200],[72,bottom-8]],[[206,58],[172,58],[138,94],[112,138],[110,206],[124,bottom+4]],8)
 k.lock([[202,60],[208,42],[190,27],[158,30],[132,46]],16,{root:.5})
}
// Hair combed tightly back towards one point
function combed({blob,line,fill,within,glow,hair,hairDark,hairLight},tx,ty){
 const d=blob([[107,148],[101,104],[118,60],[150,38],[184,32],[222,40],[248,72],[253,112],[248,136],[243,116],[234,92],[212,72],[186,65],[158,71],[136,92],[122,120],[107,148]])
 line(d,hairDark,3.4);fill(d,hair)
 within(d,()=>{glow(150,58,44,hairLight,'66');glow(222,62,26,hairLight,'44')
  const from=[[112,134],[120,116],[128,102],[138,88],[150,76],[166,69],[184,66],[202,69],[216,76],[228,87],[238,102],[245,122]]
  from.forEach(([x,y],i)=>{const bend=`M${x} ${y}Q${(x+tx)/2+(x-tx)*.28} ${(y+ty)/2-14} ${tx} ${ty}`;line(bend,hairDark,i%3?1:2,.65);line(`M${x+4} ${y-3}Q${(x+tx)/2+(x-tx)*.28+4} ${(y+ty)/2-13} ${tx} ${ty}`,hairLight,i%2?3:1,.2)})
  for(const [x,y] of [[103,128],[103,104],[110,82],[122,62],[138,47]]){const m=`M${x} ${y}Q${x+(tx-x)*.3} ${Math.min(y,ty)-26+(y-47)*.3} ${tx} ${ty}`;line(m,hairDark,1.2,.5);line(m,hairLight,5,.1)}
  line('M107 148C122 120 136 92 158 71C176 63 200 64 212 72C234 92 243 116 248 136',hairDark,5,.3)})
}
function curl({c,line,fill,within,warp,hair,hairDark,hairLight},x,y,r,turn){
 [x,y]=warp([x,y]);const at=(a,k=1)=>[x+Math.cos(turn+a)*r*k,y+Math.sin(turn+a)*r*k].map(v=>v.toFixed(1)).join(' ')
 const d=new Path2D();d.ellipse(x,y,r,r*.86,turn,0,7);line(d,hairDark,2.2);fill(d,hair)
 within(d,()=>{const swirl=k=>`M${at(2.6,1.1)}C${at(1.5,k)} ${at(.1,k)} ${at(-.9,k*.62)}`
  line(swirl(1.15),hairDark,r*.34,.35);line(swirl(.5),hairLight,r*.34,.2);line(swirl(.56),hairLight,1.3,.4);line(swirl(.82),hairDark,1.3,.65);line(swirl(.16),hairDark,1.2,.55)})
}
function tight({blob}){return blob([[108,146],[104,108],[118,66],[150,44],[182,40],[222,50],[246,82],[250,118],[247,138],[243,116],[236,94],[214,78],[186,72],[158,77],[136,94],[122,120],[115,138],[108,146]])}

// ---------- hair. back: behind the body, over: on the shoulders, front: over the face ----------
const HAIR={
 wavy:{name:'Wavy',ear:9,shade:LONG,back({smooth,warp,line,fill,lock,hairDark}){
  const m=smooth([[190,42],[122,48],[74,90],[52,150],[44,205],[40,250],[56,292],[100,304],[180,290],[250,290],[276,262],[276,205],[270,150],[250,88],[190,42]].map(warp));const d=new Path2D();m.forEach((q,i)=>i?d.lineTo(...q):d.moveTo(...q));line(d,'#120d0e',2,.6);fill(d,hairDark)
  // right side
  lock([[236,80],[258,120],[266,160],[284,186],[270,204]],13)
  lock([[228,70],[256,130],[262,180],[284,218],[288,244],[276,260]],20)
  lock([[238,110],[250,165],[246,205],[268,240],[278,268],[270,286]],25)
  lock([[236,140],[238,190],[232,220],[252,250],[262,282]],24)
  // left side
  lock([[92,110],[60,122],[45,145],[56,168]],13)
  lock([[84,150],[56,180],[36,200],[42,220]],14)
  lock([[92,160],[62,205],[34,238],[30,258],[40,270]],18)
  lock([[96,170],[70,215],[46,250],[46,284],[62,298]],27)
  lock([[108,175],[84,220],[66,255],[74,290],[98,303]],30)
  lock([[118,185],[104,225],[88,255],[96,288],[122,304]],30)
  },over({lock}){
  lock([[92,160],[106,206],[130,234],[126,266],[132,290],[152,306]],28,{root:.8})
  lock([[104,168],[118,208],[150,224],[166,242],[156,266],[158,286],[174,284]],24,{root:.8})
  },front({lock,line,hairDark}){
  // right of the parting
  lock([[196,60],[226,66],[246,104],[250,150],[262,190],[250,222]],26)
  lock([[194,56],[228,50],[256,92],[262,138],[276,172],[268,200]],27)
  // left of the parting, outside in
  lock([[204,50],[160,32],[108,60],[82,108],[60,150],[60,196]],36)
  lock([[204,48],[172,27],[122,50],[98,102],[70,140],[54,174],[64,212]],36)
  lock([[202,50],[172,34],[136,62],[116,108],[82,144],[66,182],[80,216]],34)
  lock([[198,56],[170,42],[142,70],[122,108],[94,140],[78,176],[90,206]],27)
  // the little lift at the top
  lock([[200,62],[210,42],[192,25],[160,28],[132,44]],19,{root:.5})
  lock([[196,62],[184,46],[163,54],[146,78],[130,106],[112,130]],13)
  line('M150 78Q143 100 134 114Q126 126 113 137',hairDark,1.3,.8)
  // loose wisps
  for(const w of [[[82,104],[56,116],[42,138],[46,158],[54,166]],[[52,178],[36,190],[32,206],[42,220]],[[46,226],[28,240],[27,258],[38,270]],[[258,98],[270,116],[276,132],[272,146]],[[266,150],[284,172],[284,192],[270,202]],[[276,214],[292,234],[290,250],[278,258]]])lock(w,5,{lines:0,outline:1.2,root:.8})
  }},
 straight:{name:'Straight',ear:9,shade:LONG,back:k=>longBack(k,292),front:k=>longFront(k,290)},
 bangs:{name:'Bangs',ear:9,shade:'M106 126C140 118 196 112 250 104',back:k=>longBack(k,280),front(k){
  const {lock,blob,line,fill,within,glow,hair,hairDark,hairLight}=k
  sheet(k,[[206,44],[244,60],[264,110],[270,160],[271,215],[262,268]],[[206,60],[232,92],[242,130],[249,170],[250,220],[242,278]])
  sheet(k,[[160,34],[112,58],[84,116],[74,170],[68,225],[76,270]],[[160,60],[128,92],[112,130],[108,172],[108,225],[112,280]])
  const d=blob([[104,132],[102,92],[124,52],[158,34],[196,30],[232,46],[250,82],[253,112],[242,108],[232,101],[222,104],[212,100],[200,106],[188,103],[176,110],[162,108],[150,116],[138,115],[126,124],[116,124],[104,132]])
  line(d,hairDark,3);fill(d,hair)
  within(d,()=>{glow(156,66,44,hairLight,'66');glow(222,66,28,hairLight,'44')
   for(const [x,y] of [[116,124],[138,115],[162,108],[188,103],[212,100],[232,101]])line(`M${x} ${y}Q${x*.8+34} ${y-40} ${x*.35+124} 34`,hairDark,1.7,.7)
   for(const [x,y] of [[127,122],[150,114],[175,108],[200,104],[222,102],[243,106]]){line(`M${x} ${y}Q${x*.8+34} ${y-40} ${x*.35+124} 34`,hairDark,.9,.5);line(`M${x-4} ${y-8}Q${x*.8+30} ${y-42} ${x*.4+112} 44`,hairLight,4,.15)}})
 }},
 bob:{name:'Bob',ear:9,shade:LONG,back({mass,lock}){
  mass([[190,42],[124,46],[82,92],[68,150],[66,206],[90,232],[180,226],[256,226],[280,196],[274,150],[250,86],[190,42]])
  lock([[240,90],[266,140],[276,186],[252,226]],30,{root:.8});lock([[104,120],[74,160],[66,204],[98,236]],32,{root:.8});lock([[112,130],[92,170],[86,206],[116,232]],28,{root:.8})
 },front({lock}){
  lock([[196,58],[232,62],[254,104],[266,150],[266,188],[244,212]],30)
  lock([[202,50],[160,32],[108,62],[80,116],[68,168],[74,206],[100,226]],38)
  lock([[202,50],[170,36],[130,66],[106,114],[88,158],[88,194],[108,212]],33)
  lock([[198,58],[172,44],[146,72],[126,108],[104,142],[96,172]],24)
  lock([[200,62],[210,42],[192,26],[160,30],[134,46]],17,{root:.5})
 }},
 bun:{name:'Bun',shade:HIGH,back(k){const {blob,line,fill,within,glow,hair,hairDark,hairLight}=k
  const d=blob([[170,42],[160,26],[170,9],[192,4],[214,9],[224,26],[214,42],[192,48],[170,42]]);line(d,hairDark,3.4);fill(d,hair)
  within(d,()=>{glow(182,16,20,hairLight,'77');line('M164 32Q180 8 206 14Q222 24 206 36Q188 42 182 30Q184 20 198 24',hairDark,1.7,.75);line('M170 20Q188 6 208 10',hairLight,2,.35);line('M166 38Q190 50 218 38',hairDark,6,.5)})
 },front(k){combed(k,194,36);k.lock([[122,112],[106,136],[100,168],[108,190]],6,{lines:0,outline:1.2,root:.8});k.lock([[244,108],[256,134],[256,158],[250,172]],5,{lines:0,outline:1.2,root:.8})}},
 ponytail:{name:'Ponytail',shade:HIGH,back({lock,line}){
  lock([[226,52],[272,50],[294,96],[284,150],[296,196],[280,232]],38,{root:.6});lock([[226,56],[264,66],[278,112],[268,162],[276,204],[262,222]],32,{root:.6});lock([[228,58],[282,58],[304,112],[298,150],[304,176]],14,{root:.6})
  line('M240 40Q256 52 250 72','#8b6f73',9);line('M240 40Q256 52 250 72',LINE,1.2,.4)
 },front(k){combed(k,246,56);k.lock([[122,112],[106,136],[100,168],[108,190]],6,{lines:0,outline:1.2,root:.8})}},
 curly:{name:'Curly',ear:9,shade:LONG,back(k){
  k.mass([[182,36],[118,46],[84,92],[72,146],[78,196],[104,216],[180,200],[246,212],[272,190],[278,140],[258,84],[220,46],[182,36]])
  for(let i=0;i<24;i++){const u=(118+i*304/23)*Math.PI/180;curl(k,178+99*Math.cos(u),130+101*Math.sin(u),17+i*7%6,i*2.3)}
 },front(k){
  for(let i=0;i<17;i++){const u=(150+i*240/16)*Math.PI/180;curl(k,179+82*Math.cos(u),128+82*Math.sin(u),17+i*5%6,i*1.9+1)}
  ;[[106,146,12],[113,118,15],[128,92,17],[252,130,12],[241,98,15],[150,72,17],[218,74,16],[184,64,17],[202,60,12],[168,58,12]].forEach(([x,y,r],i)=>curl(k,x,y,r,i*2.1))
 }},
 short:{name:'Short',shade:HIGH,front(k){const {lock,line,fill,within,hair,hairDark}=k
  const d=tight(k);line(d,hairDark,3);fill(d,hair);within(d,()=>{for(let i=0;i<8;i++)line(`M${110+i*1.6} ${140-i*4}q${2+i*.3}-14 ${7+i}-26M${247-i*1.2} ${130-i*4}q-1-14 -6-26`,hairDark,1.1,.5)})
  lock([[196,50],[224,46],[246,70],[252,112]],30,{outline:1.6})
  lock([[214,52],[176,30],[132,46],[110,82],[108,116]],36,{outline:1.6})
  lock([[214,56],[180,40],[146,56],[124,86],[118,110]],32,{outline:1.6})
  lock([[214,60],[188,48],[160,62],[140,88]],28,{outline:1.6})
 }},
 quiff:{name:'Quiff',shade:HIGH,front({P,line,fill,within,glow,smooth,late,hair,hairDark,hairLight}){
  const cap=P('M108 142C102 92 118 46 164 34C214 24 250 62 249 128C246 128 243 124 242 116C238 100 234 90 226 82C196 74 160 78 134 90C126 100 124 116 119 126C116 134 113 140 108 142Z')
  line(cap,hairDark,3);fill(cap,hair);within(cap,()=>{glow(150,62,46,hairLight,'50');for(let i=0;i<9;i++)line(`M${110+i*1.6} ${138-i*3}q${2+i*.3}-14 ${7+i}-26M${246-i*1.2} ${124-i*3}q-1-14 -6-26`,hairDark,1.1,.5)})
  // the quiff: one soft shape, swept back to one side, with fine strands
  const up=(x,y)=>[x+late(20)*2.2*Math.max(0,(90-y)/60),y]
  const q=smooth([[124,102],[108,88],[104,66],[118,60],[122,44],[142,42],[154,28],[178,30],[198,22],[216,34],[236,42],[240,60],[250,76],[240,96],[228,85],[206,80],[180,78],[156,83],[138,92],[124,102]].map(v=>up(...v)))
  const d=new Path2D();q.forEach((v,i)=>i?d.lineTo(...v):d.moveTo(...v));line(d,hairDark,3.4);fill(d,hair)
  within(d,()=>{
   line('M120 102Q180 70 246 96',hairDark,20,.3);glow(160,50,34,hairLight,'66');glow(214,50,26,hairLight,'44')
   const strand=(x,y,x2,y2,col,w,al)=>{const [e,f]=up(x2,y2);line(`M${x} ${y}C${x+8} ${y-24} ${e+20} ${f+6} ${e} ${f}`,col,w,al)}
   for(const [x,y,e,f] of [[140,92,112,66],[160,84,126,48],[180,80,150,34],[202,80,176,32],[222,84,202,28],[238,92,232,46]])strand(x,y,e,f,hairDark,2,.75)
   for(const [x,y,e,f] of [[133,94,108,76],[150,87,122,60],[170,81,142,44],[191,79,166,34],[212,81,192,30],[230,87,220,40]]){strand(x,y,e,f,hairLight,4,.16);strand(x+4,y,e+4,f,hairDark,.9,.6);strand(x-3,y,e-2,f+3,hairLight,1,.4)}
  })
  }},
 buzz:{name:'Buzz',front(k){const {c,line,fill,within,glow,hair,hairDark,hairLight}=k
  const d=tight(k);c.save();c.globalAlpha=.82;fill(d,hair);c.restore();line(d,hairDark,2,.5)
  within(d,()=>{glow(156,62,40,hairLight,'44');for(let i=0;i<150;i++){const x=104+148*(i*.6180339%1),y=42+100*(i*.7548777%1);line(`M${x} ${y}l1.500-2`,i%3?hairDark:hairLight,1,i%3?.5:.35)}})
 }},
 bald:{name:'Bald',front({line,glow}){glow(158,72,24,'#ffffff','30');line('M142 74Q152 60 170 58','#ffffff',4,.16)}},
 crop:{name:'Short curls',shade:HIGH,front(k){const {line,fill,within,hair,hairDark}=k
  const d=tight(k);line(d,hairDark,3);fill(d,hair);within(d,()=>{for(let i=0;i<8;i++)line(`M${110+i*1.6} ${140-i*4}q${2+i*.3}-14 ${7+i}-26M${247-i*1.2} ${130-i*4}q-1-14 -6-26`,hairDark,1.1,.5)})
  ;[[116,82,13],[122,62,14],[140,46,15],[163,36,15],[187,32,15],[210,38,15],[230,52,14],[241,72,13],[130,84,14],[146,68,15],[168,58,15],[192,56,15],[214,64,15],[230,82,13],[152,84,11],[174,76,12],[198,76,12]].forEach(([x,y,r],i)=>curl(k,x,y,r,i*2.1))
 }},
}

// ---------- hats. One that hides the hair is drawn instead of it, the others sit on top ----------
const HATLINE='M-20 330V236Q44 124 100 106Q176 66 254 92Q306 104 326 226V330Z'   // hair is only drawn below this line
const HAT={
 none:{name:'None'},
 beanie:{name:'Beanie',front({blob,line,fill,within,glow,scarf,scarfDark,scarfLight}){
  const d=blob([[102,112],[100,74],[122,36],[164,16],[208,18],[242,44],[256,84],[252,96],[230,86],[184,78],[134,90],[102,112]]);line(d,LINE,4.4);fill(d,scarf)
  within(d,()=>{glow(146,48,46,scarfLight,'aa');glow(240,70,36,scarfDark,'66');line('M126 100Q120 56 150 24M152 90Q148 48 172 18M180 84Q182 46 190 18M208 84Q216 50 208 20M234 90Q240 60 226 32',scarfDark,1.8,.5)})
  const b=blob([[94,122],[93,102],[126,78],[180,64],[230,72],[260,92],[262,110],[232,94],[184,87],[134,99],[94,122]]);line(b,LINE,4);fill(b,scarfLight)
  within(b,()=>{for(let i=0;i<15;i++){const u=i/14,x=98+u*160,y=112-Math.sin(u*2.5)*40+u*8;line(`M${x} ${y-16}L${x+(u-.5)*-3} ${y+14}`,scarfDark,1.7,.6)}})
 }},
 cap:{name:'Cap',front({blob,line,fill,within,glow,scarf,scarfDark,scarfLight}){
  const d=blob([[101,112],[99,78],[120,42],[160,24],[204,24],[240,48],[255,84],[252,93],[230,84],[188,80],[144,88],[101,112]]);line(d,LINE,4.4);fill(d,scarf)
  within(d,()=>{glow(146,54,44,scarfLight,'aa');line('M182 24Q170 50 172 84M182 24Q130 44 116 100M182 24Q230 40 242 92',scarfDark,1.8,.65)})
  const n=blob([[182,20],[176,24],[182,28],[189,24],[182,20]]);line(n,LINE,2.4);fill(n,scarfLight)
  const b=blob([[98,114],[108,88],[142,70],[186,63],[230,70],[258,96],[232,92],[190,92],[146,100],[98,114]]);line(b,LINE,4);fill(b,scarfDark)
  within(b,()=>{glow(170,74,50,scarfLight,'66');line('M106 104Q134 80 186 73Q228 74 250 90',scarfLight,1.4,.5)})
 }},
 headscarf:{name:'Headscarf',hidesHair:true,ear:0,shade:'M112 176C108 110 136 72 182 68C226 70 246 112 246 172',back({blob,line,fill,scarfDark}){
  const d=blob([[180,28],[122,42],[92,92],[88,150],[96,206],[112,250],[250,250],[266,200],[270,146],[254,82],[222,40],[180,28]]);line(d,LINE,4);fill(d,scarfDark)
 },over({blob,line,fill,within,glow,scarf,scarfDark,scarfLight}){
  const d=blob([[104,196],[96,232],[108,262],[140,284],[182,292],[224,282],[256,256],[262,226],[250,190],[180,206],[104,196]]);line(d,LINE,4);fill(d,scarf)
  within(d,()=>{glow(150,262,50,scarfLight,'99');line('M108 214C140 244 206 250 256 206',scarfDark,16,.45);line('M102 226C140 262 214 262 258 222M108 246C146 276 200 278 240 258M132 238C150 262 176 278 196 288',scarfDark,2,.75)})
 },front({blob,line,fill,within,glow,scarf,scarfDark,scarfLight}){
  const d=blob([[180,26],[122,40],[92,90],[88,150],[98,200],[132,230],[184,238],[236,224],[264,190],[270,144],[254,82],[222,38],[180,26]])
  const hole=blob([[180,70],[144,82],[122,114],[116,152],[124,184],[150,205],[184,212],[218,206],[240,186],[245,152],[238,112],[216,82],[180,70]])
  const both=new Path2D(d);both.addPath(hole);line(both,LINE,4)
  within(both,()=>{fill(d,scarf);glow(136,66,50,scarfLight,'aa');glow(236,70,36,scarfLight,'77');glow(250,190,34,scarfDark,'77')
   line(hole,scarfDark,9,.5);line('M150 40C112 70 100 120 104 180M182 32C132 52 110 100 112 160M206 36C246 66 262 116 256 184M104 196C130 224 170 230 214 224',scarfDark,2,.7);line(hole,scarfLight,2,.5)},'evenodd')
  line(hole,LINE,2)
 }},
 turban:{name:'Turban',hidesHair:true,shade:HIGH,front({blob,line,fill,within,glow,scarf,scarfDark,scarfLight}){
  const d=blob([[108,136],[94,104],[98,64],[126,30],[170,12],[212,14],[248,38],[264,78],[258,114],[249,128],[236,98],[212,82],[190,76],[160,82],[134,98],[108,136]]);line(d,LINE,4.4);fill(d,scarf)
  within(d,()=>{glow(140,54,46,scarfLight,'aa');glow(230,54,36,scarfLight,'77')
   line('M108 136C134 98 160 82 190 76C212 82 236 98 249 128',scarfDark,9,.45)
   line('M190 76C156 74 122 92 100 120M190 70C152 62 116 76 95 100M191 62C158 46 120 54 98 78M192 54C168 32 138 32 116 44',scarfDark,2.2,.8)
   line('M192 76C220 78 244 96 256 118M193 68C226 64 250 80 262 100M194 60C224 46 250 56 262 76M194 52C214 30 234 28 250 42',scarfDark,2.2,.8)
   line('M186 72C154 67 120 83 100 108M198 72C226 72 248 88 258 108M188 56C160 40 132 42 110 58',scarfLight,2.4,.35);line('M190 76Q194 58 192 40Q190 26 182 14',scarfDark,2.4,.8)})
 }},
}

// ---------- clothes. behind: behind the neck, body: the outline, on: the details ----------
const PLAIN='M94 306C97 266 110 243 136 240C148 238 156 238 165 236C174 252 200 254 212 235C244 230 262 262 262 300Q262 306 256 306Z'
const TOP={
 sweater:{name:'Sweater',body:PLAIN,on({line,clothDark}){line('M160 262C180 272 226 268 229 238',clothDark,1.9,.8);line('M181 252 178 264M196 252 199 266M208 246 217 258M171 247 165 258',clothDark,1.7,.55)}},
 hoodie:{name:'Hoodie',body:'M90 306C92 266 108 246 138 241C150 252 168 262 188 264C208 260 224 250 232 238C256 242 268 268 268 300Q268 306 262 306Z',
  behind({P,line,fill,clothDark}){const h=P('M136 246C132 222 158 214 183 216C210 212 238 218 234 244C224 262 150 264 136 246Z');line(h,LINE,5);fill(h,clothDark)},
  over({P,line,fill,within,glow,sway,cloth,clothLight}){
  const f=P('M137 240C146 254 166 262 187 264C188 270 188 276 186 280C162 278 136 262 130 243ZM233 237C226 250 208 260 189 264C188 270 189 276 191 280C214 274 236 258 240 240Z')
  line(f,LINE,2.6);fill(f,cloth);within(f,()=>{glow(150,258,26,clothLight,'aa');glow(224,254,24,clothLight,'99')})
  for(const [x,l] of [[172,298],[206,296]]){const s=sway*1.2;const d=`M${x} 276Q${x-1+s} 286 ${x+s} ${l}`;line(d,LINE,6.4);line(d,'#d9d0c4',3.6)}
  }},
 shirt:{name:'Shirt',behind({fill,skin}){fill('M160 236L188 270L218 234Z',skin)},body:'M94 306C97 266 110 243 136 240L163 234L188 268L214 233C246 230 262 262 262 300Q262 306 256 306Z',over({P,line,fill,within,glow,cloth,clothDark,clothLight}){
  line('M188 268Q190 288 188 306M197 266Q200 286 198 306',clothDark,1.7,.8)
  for(const y of [280,298]){const b=new Path2D();b.arc(193.5,y,2.3,0,7);fill(b,clothLight);line(b,clothDark,1)}
  for(const d of ['M162 228C158 236 154 246 154 256L170 270L189 266C178 258 168 246 162 228Z','M215 227C220 236 226 244 228 252L212 268L189 266C200 256 210 244 215 227Z']){const f=P(d);line(f,LINE,3);fill(f,clothLight);within(f,()=>{glow(190,268,34,clothDark,'66')})}
 }},
 kurta:{name:'Kurta',behind({fill,skin}){fill('M160 236L188 270L218 234Z',skin)},body:'M94 306C97 266 110 243 136 240L162 234C170 246 178 252 186 256L188 262L191 256C200 252 208 245 214 233C246 230 262 262 262 300Q262 306 256 306Z',over({P,line,fill,cloth,clothDark,clothLight}){
  const b=P('M159 226C164 240 174 250 187 254L186 264C170 260 157 250 152 236ZM217 225C212 239 203 249 191 254L193 264C208 259 219 248 224 235Z');line(b,LINE,2.8);fill(b,clothLight)
  const p=P('M181 262H198L199 306H181Z');line(p,clothDark,2.4,.9);fill(p,clothLight);line('M185 266V306M194.500 266V306',clothDark,1.1,.7)
  for(const y of [272,285,298]){const o=new Path2D();o.arc(189.8,y,2,0,7);fill(o,clothDark)}
 }},
}

// ---------- beards ----------
const JAW='M113 150C118 164 122 172 134 178C150 184 158 174 172 171C182 168 192 167 202 168C214 170 222 172 232 164C240 158 243 150 245 140C250 168 248 184 236 198C224 212 206 221 186 222C160 222 134 212 122 194C114 182 111 168 113 150Z'
const TASH=['M187 172C178 168 166 173 159 183C169 183 181 182 188 178Z','M187 172C196 166 208 168 216 176C206 178 196 179 188 178Z']
const BEARD={
 none:{name:'None'},
 stubble:{name:'Stubble',on({c,P,line,fill,within,face,hair,hairDark}){within(face,()=>{const b=P(JAW);c.save();c.globalAlpha=.24;fill(b,hair);for(const d of TASH)fill(d,hair);c.restore()
  within(b,()=>{for(let i=0;i<120;i++){const x=112+136*(i*.6180339%1),y=150+66*(i*.7548777%1);line(`M${x} ${y}l${(x-184)*.012} 2.200`,hairDark,.9,.42)}})})}},
 moustache:{name:'Moustache',on({P,line,fill,within,hair,hairDark,hairLight}){for(const d of ['M187 169C176 164 162 169 151 184C146 188 142 187 140 184C143 194 154 194 163 190C172 186 183 184 188 179Z','M187 169C198 161 212 163 222 174C228 177 231 175 232 172C231 182 221 185 212 182C203 180 194 181 188 179Z']){const q=P(d);line(q,hairDark,2.4);fill(q,hair);within(q,()=>line('M186 172Q168 170 150 186M189 172Q208 166 226 177',hairLight,1.6,.4))}}},
 full:{name:'Beard',on({P,line,fill,within,glow,skin,hair,hairDark,hairLight}){
  const b=P('M113 150C118 164 122 172 134 178C150 184 158 174 172 171C182 168 192 167 202 168C214 170 222 172 232 164C240 158 243 150 245 140C250 168 248 184 236 198C224 212 206 221 186 222C160 222 134 212 122 194C114 182 111 168 113 150Z')
  line(b,hairDark,2.6);fill(b,hair)
  within(b,()=>{glow(150,204,40,hairLight,'44');for(let i=0;i<17;i++){const u=i/16,x=122+u*120,y=184+Math.sin(u*Math.PI)*22-u*8,k=(u-.5)*9;line(`M${x-k*.4} ${y}q${k*.2} 7 ${k} 13`,i%3?hairDark:hairLight,1.2,i%3?.7:.45)}})
  const lip=P('M169 182C176 176 200 173 207 177C205 190 196 195 187 195C178 195 171 191 169 182Z');fill(lip,skin)
  for(const d of ['M187 172C178 168 166 173 159 183C169 183 181 182 188 178Z','M187 172C196 166 208 168 216 176C206 178 196 179 188 178Z']){fill(d,hair);line(d,hairDark,1.2)}
 }},
}
// ---------- glasses ----------
const GLASSES={
 none:{name:'None'},
 round:{name:'Round',on({line,fill}){
  const g=new Path2D();g.ellipse(141,154,29,27,-.08,0,7);g.moveTo(242,139);g.ellipse(215,140,27,26,-.08,0,7);fill(g,'#ffffff0c')
  line(g,LINE,4.6);line(g,'#6d5a50',1.4,.8);line('M170 149Q178 142 188 145M112 151L106 152M242 137L248 137',LINE,4.4)
  line('M124 146q4-9 12-11M200 131q4-7 10-9','#fff',2.6,.22)
 }},
 square:{name:'Square',on({line,fill}){
  const g=new Path2D();const box=(x,y,w,h,t)=>{const q=new Path2D();q.roundRect(-w/2,-h/2,w,h,9);g.addPath(q,new DOMMatrix().translate(x,y).rotate(t))}
  box(140,155,58,44,-7);box(215,140,54,43,-7);fill(g,'#ffffff0c');line(g,LINE,5);line(g,'#6d5a50',1.4,.8)
  line('M169 150Q178 143 188 145M111 155L105 153M242 137L248 136',LINE,4.4);line('M120 146l10-5M196 131l9-4','#fff',2.6,.22)
 }},
}
// ---------- earrings. Each is drawn once per ear ----------
const GOLD='#d3ae68'
const EARRINGS={
 none:{name:'None'},
 stud:{name:'Studs',on({fill,line},x,y){const d=new Path2D();d.arc(x,y,3.4,0,7);line(d,LINE,1.8);fill(d,GOLD);const h=new Path2D();h.arc(x-1,y-1,1,0,7);fill(h,'#fff6df')}},
 hoop:{name:'Hoops',on({line},x,y){const d=new Path2D();d.ellipse(x,y+9,7.5,9.5,0,0,7);line(d,LINE,4.6);line(d,GOLD,2.4)}},
}
const LIPS={natural:{name:'Natural'},rose:{name:'Rose',colour:'#c26a70'},berry:{name:'Berry',colour:'#8f3f52'}}
const BROWS={thin:{name:'Thin',wide:.01},natural:{name:'Natural',wide:1.4},thick:{name:'Thick',wide:3.4}}

// ---------- female or male: the shape of the face and body, and which parts each one can pick ----------
const BODY={
 female:{name:'Female',wide:1,jaw:1,blush:'78',
  parts:{hair:['wavy','straight','bangs','bob','bun','ponytail','curly','short'],hat:['none','beanie','cap','headscarf'],earrings:['none','stud','hoop'],lips:['natural','rose','berry'],lashes:['soft','long'],beard:['none']},
  face:'M115 118C110 150 112 172 124 188C140 206 162 213 184 213C210 212 232 201 241 186C248 172 247 146 242 122C240 68 218 41 179 41C139 41 115 70 115 118Z'},
 male:{name:'Male',wide:1.1,jaw:1.055,blush:'48',
  parts:{hair:['short','quiff','crop','buzz','curly','wavy','bald'],hat:['none','beanie','cap','turban'],earrings:['none','stud'],lips:['natural'],lashes:['soft'],beard:['none','stubble','moustache','full']},
  face:'M114 118C109 150 109 174 118 193C132 211 160 217 184 217C212 216 238 206 247 190C252 174 249 146 243 120C241 68 218 41 179 41C139 41 114 70 114 118Z'},
}
const PARTS={body:['Female or male',BODY],hair:['Hair',HAIR],hat:['Headwear',HAT],brows:['Eyebrows',BROWS],lashes:['Lashes',{soft:{name:'Soft'},long:{name:'Long'}}],lips:['Lips',LIPS],beard:['Facial hair',BEARD],glasses:['Glasses',GLASSES],earrings:['Earrings',EARRINGS],top:['Clothes',TOP]}
// The choices this body can pick from
const options=(body,key)=>BODY[body].parts[key]||Object.keys(PARTS[key][1])
const START={
 female:{body:'female',skin:1,hair:'wavy',hairColour:1,eyeColour:0,brows:'natural',lashes:'long',lips:'natural',beard:'none',hat:'none',glasses:'none',earrings:'none',top:'sweater',clothColour:0},
 male:{body:'male',skin:1,hair:'quiff',hairColour:1,eyeColour:0,brows:'thick',lashes:'soft',lips:'natural',beard:'stubble',hat:'none',glasses:'none',earrings:'none',top:'hoodie',clothColour:3},
}

// ---------- what she is doing. Drawn once, for every avatar ----------
// place: moves and sizes the whole figure. behind: behind everything. arms: between hair and body. front: over everything.
// eyes: open, down or shut. bare: no glasses or hat (a scarf or turban stays on).
const DRINKS={coffee:{name:'Coffee'},chai:{name:'Chai'},tea:{name:'Tea'}}
const ease=x=>{x=Math.min(1,Math.max(0,x));return x*x*(3-2*x)}
// Goes up, stays, comes down, rests. Returns 0 to 1
const lift=(t,up,stay,down,rest)=>{t%=up+stay+down+rest;return t<up?ease(t/up):t<up+stay?1:t<up+stay+down?1-ease((t-up-stay)/down):0}
function forearm({line,smooth,cloth,clothDark,clothLight},pts,w=34){
 const s=smooth(pts),path=(a,b)=>{const d=new Path2D();s.slice(a,b).forEach((q,i)=>i?d.lineTo(...q):d.moveTo(...q));return d},n=s.length
 const all=path(0,n),cuff=path(n-4,n)
 line(all,LINE,w+4.6);line(all,cloth,w);line(all,clothLight,w*.4,.35);line(cuff,clothDark,w+1,.45);line(cuff,cloth,w-3)
}
function hand({c,line,fill,skin,skinDark},x,y,turn=0,size=1,flip=1){
 c.save();c.translate(x,y);c.rotate(turn);c.scale(size*flip,size)
 const d='M-13 9C-17-2 -14-13 -5-15C3-18 13-14 14-4C15 5 11 14 1 15C-6 16 -11 14 -13 9Z';line(d,LINE,4.4);fill(d,skin);line('M-5-14Q-3-7 -5-2M3-15Q5-8 3-3M10-11Q11-6 9-2',skinDark,1.6,.8);c.restore()
}
function steam({line},x,y,t,al=1){for(let i=0;i<3;i++){const u=(t*.28+i/3)%1,a=x-10+i*10,b=y-u*34;line(`M${a} ${b}q${5*Math.sin(t+i)}-7 0-13q${-5*Math.sin(t+i)}-6 0-11`,'#e9dfd8',3.4,al*.34*Math.sin(u*Math.PI))}}
const P2=d=>new Path2D(d)
const cut=(c,y=306)=>{const d=new Path2D();d.rect(-100,-200,520,200+y);c.clip(d)}   // poses end in the same flat line as the body
const POSE={
 hanging:{name:'Hanging out'},
 sleeping:{name:'Sleeping',eyes:'shut',mouth:'asleep',bare:1,slow:.6,
  place(c){c.translate(160,190);c.rotate(-.2);c.scale(.9,.9);c.translate(-172,-178)},
  behind({blob,line,fill,glow,within}){const d=blob([[40,110],[30,190],[34,262],[110,282],[230,276],[318,250],[322,170],[304,96],[200,82],[96,88],[40,110]],0);line(d,LINE,4.4);fill(d,'#cfc4d2');within(d,()=>{glow(110,130,90,'#ffffff','44');glow(290,240,80,'#6b5f78','77');line('M52 120Q70 132 74 150M306 112Q288 126 284 142M50 250Q72 240 80 226',"#8d8199",2,.6)})},
  front(k){const {blob,line,fill,glow,within,t}=k,b=Math.sin(t*.7)*1.6
   const d=blob([[-30,250],[30,238+b],[96,232+b],[150,240+b],[200,232+b],[262,236+b],[330,226],[400,250],[400,420],[-60,420],[-30,250]],0);line(d,LINE,4.4);fill(d,'#66658c')
   within(d,()=>{glow(110,262,80,'#a6a4cf','66');line(`M-30 266Q30 ${254+b} 96 ${249+b}T200 ${249+b}T330 243`,'#a6a4cf',9,.5);line('M60 300Q90 276 84 262M230 304Q214 280 224 262M150 306Q160 290 154 276','#3f3e5e',2.2,.6)})
   hand(k,112,238+b,-.1,.95);hand(k,226,235+b,.15,.95,-1)},
  after({c,line,t}){for(let i=0;i<3;i++){const u=(t*.16+i/3)%1,z=6+u*8,x=252+u*34+Math.sin(u*6+i)*4,y=74-u*58;c.save();c.translate(x,y);line(`M${-z/2} ${-z/2}h${z}l${-z} ${z}h${z}`,'#cfc4e6',2.6,.75*Math.sin(u*Math.PI));c.restore()}}},
 drinking:{name:'Morning drink',bare:0,
  eyes:({sip})=>sip>.55?'shut':'down',
  front(k,a){const {c,line,fill,glow,within,P,t,sip}=k,y=262-sip*58,tilt=-sip*.22
   c.save();cut(c)
   if(sip<.9)steam(k,186,y-26,t,1-sip)
   c.translate(186,y);c.rotate(tilt);c.translate(-186,-y)
   if(a.drink==='chai'){const g=P(`M160 ${y-26}H212L206 ${y+30}Q186 ${y+36} 166 ${y+30}Z`);line(g,LINE,4.6);fill(g,'#b98352');within(g,()=>{fill(`M150 ${y-30}H220V${y-17}H150Z`,'#e8dccf');glow(174,y+4,26,'#e2b27c','88');line(`M168 ${y-20}L172 ${y+26}`,'#fff',4,.25)});line(`M160 ${y-26}H212`,'#efe6dc',2,.8)}
   else{const m=P(`M156 ${y-26}Q186 ${y-32} 216 ${y-26}L212 ${y+24}Q208 ${y+34} 186 ${y+34}Q164 ${y+34} 160 ${y+24}Z`);line(m,LINE,4.6);fill(m,'#d9cdbf');within(m,()=>{glow(172,y-8,32,'#ffffff','66');glow(214,y+22,30,'#8a7565','88')});const o=new Path2D();o.ellipse(186,y-26,28,4.6,0,0,7);fill(o,a.drink==='tea'?'#a9793f':'#4a2f25');line(o,LINE,1.8)
    if(a.drink==='tea'){line(`M206 ${y-24}Q216 ${y-14} 211 ${y-2}`,'#f3ebe0',1.6);line(`M206 ${y-2}h10v11h-10Z`,LINE,3);fill(`M206 ${y-2}h10v11h-10Z`,'#8fa58b')}else line(`M186 ${y+13}C176 ${y+5} 178 ${y-3} 186 ${y+2}C194 ${y-3} 196 ${y+5} 186 ${y+13}Z`,'#b98f8f',2.4,.9)}
   c.translate(186,y);c.rotate(-tilt);c.translate(-186,-y)
   forearm(k,[[84,346],[108,y+52],[146,y+18]]);forearm(k,[[286,346],[262,y+52],[226,y+18]])
   hand(k,157,y+8,.35);hand(k,214,y+8,-.35,1,-1);c.restore()}},
 eating:{name:'Eating',eyes:({sip})=>sip>.55?'happy':'down',
  front(k){const {c,line,fill,glow,within,t,sip:u}=k,X=(a,b)=>a+(b-a)*u,hx=X(250,238),hy=X(236,214),x=X(204,197),y=X(252,196);c.save();cut(c)
   steam(k,170,240,t,.8)
   const food=new Path2D();food.ellipse(178,256,46,8,0,0,7);line(food,LINE,4.6);fill(food,'#c08a55');line('M146 255l8 2M166 252l9 1M196 258l9-2M186 252l5 2','#8fa58b',3.4,.9)
   forearm(k,[[306,350],[304,X(300,292)],[hx+9,hy+16]])
   line(`M${hx} ${hy}L${x+7} ${y-3}`,LINE,7);line(`M${hx} ${hy}L${x+7} ${y-3}`,'#a5a7b4',3.4)
   const s=new Path2D();s.ellipse(x,y,9,6,-.3,0,7);line(s,LINE,4);fill(s,'#a5a7b4');const b=new Path2D();b.ellipse(x-1,y-3,6.5,4.5,-.3,0,7);fill(b,'#c08a55')
   hand(k,hx,hy,-.5,1,-1)
   const bowl='M132 256Q178 272 224 256Q224 298 196 302H160Q132 298 132 256Z';line(bowl,LINE,4.6);fill(bowl,'#d9cdbf');within(P2(bowl),()=>{glow(152,272,34,'#ffffff','66');glow(220,296,34,'#8a7565','88');line('M130 274Q178 290 226 274','#b98f8f',3,.7)})
   forearm(k,[[58,346],[82,308],[126,290]]);hand(k,137,284,1,1);c.restore()}},
 packing:{name:'Packing',eyes:'down',
  front(k){const {c,line,fill,glow,within,sip:u}=k,y=262-u*36;c.save();cut(c)
   const inside=new Path2D();inside.ellipse(182,252,48,9,0,0,7);line(inside,LINE,4.6);fill(inside,'#3b3130')
   line('M164 250Q166 228 182 228Q198 228 200 250',LINE,9);line('M164 250Q166 228 182 228Q198 228 200 250','#6f5d51',5)
   c.save();c.translate(196,y);c.rotate(.1);const b='M-20-27H16Q20-27 20-23V27H-20Z';line(b,LINE,4.4);fill(b,'#b98f8f');within(P2(b),()=>{glow(-8,-16,30,'#e2c3c0','88');fill('M-20-27H-13V27H-20Z','#8e6869')});line('M-5-14H11',"#ecdcd6",3,.7);c.restore()
   forearm(k,[[308,350],[302,300-u*10],[228,y-6]]);hand(k,219,y-14,-.5,1,-1)
   const bag='M132 251Q182 266 232 251L242 316H122Z';line(bag,LINE,4.6);fill(bag,'#8b7565');within(P2(bag),()=>{glow(152,270,44,'#c4ab97','88');glow(232,306,40,'#54443b','99');line('M130 259Q182 275 234 259','#54443b',2,.8)})
   const pocket='M154 282H210Q214 282 214 288V316H150V288Q150 282 154 282Z';line(pocket,LINE,2.6,.7);fill(pocket,'#7d6858');line('M156 290H208','#c4ab97',2,.6)
   forearm(k,[[56,346],[80,308],[124,276]]);hand(k,135,266,.9,1);c.restore()}},
 walking:{name:'Walking',full:1,
  place(c,k){c.translate(160,8-(1-Math.cos(k.step*2))*1.6);c.scale(.795,.795);c.translate(-178,-6)},
  ground({c,line,fill,t}){const o=new Path2D();o.ellipse(164,306,62,8,0,0,7);fill(o,'#00000040');for(let i=0;i<5;i++){const x=((i*83-t*GROUND)%415+415)%415-45,h=7+i%3*4;line(`M${x} 312q-3 ${-h} -7 ${-h-1}M${x} 312q0 ${-h} 2 ${-h-5}M${x} 312q4 ${-h+1} 9 ${-h+1}`,'#6f8570',2.6,.75)}}},
 stretching:{name:'Stretching',eyes:'shut',mouth:({reach})=>reach>.6?'yawn':'smile',
  place(c,k){c.translate(160,314);c.rotate(Math.sin(k.t*.9)*.05*k.reach);c.scale(.86,.86*(1+k.reach*.03));c.translate(-180,-306)},
  arms(k){const u=k.reach,X=(a,b)=>a+(b-a)*u
   forearm(k,[[112,276],[X(62,58),X(218,190)],[X(74,70),X(150,92)],[X(122,150),X(78,12)]],34);forearm(k,[[250,276],[X(298,304),X(214,186)],[X(288,282),X(146,88)],[X(238,204),X(76,10)]],34)
   hand(k,X(128,164),X(64,-6),.5,1.15);hand(k,X(232,190),X(62,-7),-.5,1.15,-1)}},
 working:{name:'Working',eyes:'down',
  front(k,a){const {c,line,fill,glow,within,P,t,clothDark}=k;c.save();cut(c)
   glow(186,196,80,'#bcd0ea','30')
   const tap=i=>Math.max(0,Math.sin(t*9+i*2.4))*2.4*(Math.sin(t*.9+i)>-.4?1:0)
   forearm(k,[[62,330],[88,282+tap(0)],[120,272+tap(0)]]);forearm(k,[[304,330],[284,282+tap(1)],[252,272+tap(1)]])
   const desk=P('M-20 290H360V320H-20Z');fill(desk,'#5b4037');line('M-20 290H360',LINE,3)
   const l=P('M112 228Q112 220 120 220H252Q260 220 260 228L266 292H106Z');line(l,LINE,4.6);fill(l,'#8d8f9d');within(l,()=>{glow(140,232,70,'#c9ccd8','88');glow(256,290,60,'#5a5c6b','88')});line('M186 266C172 256 174 245 186 251C198 245 200 256 186 266Z','#d9d0dc',2.6,.9)
   line('M98 294H274',LINE,8);line('M98 294H274','#a5a7b4',4);c.restore()}},
 scrolling:{name:'Scrolling',eyes:'down',
  front(k){const {c,line,fill,glow,within,t}=k;c.save();cut(c)
   glow(196,186,70,'#bcd0ea','38')
   forearm(k,[[70,346],[74,276],[104,222]]);hand(k,112,202,.35,1.08)
   forearm(k,[[300,346],[268,300],[228,284]])
   // The thumb belongs to the hand and reaches around the edge to the screen. It pushes up quickly and comes back slowly
   const swipe=t*1.1%1,u=swipe<.4?ease(swipe/.4):1-ease((swipe-.4)/.6),thumb=`M238 270Q${251-u*2} ${257-u*7} ${229-u} ${246-u*11}`
   line(thumb,LINE,14);line(thumb,k.skin,9.8)
   c.save();c.translate(212,250);c.rotate(-.16);const f=new Path2D();f.roundRect(-23,-40,46,82,9);line(f,LINE,4.6);fill(f,'#5d6275');within(f,()=>{glow(-10,-26,46,'#9aa0b8','88')});const e=new Path2D();e.roundRect(-18,-35,17,17,5);fill(e,'#3b3e4d');for(const [x,y] of [[-13.5,-30.5],[-6,-23]]){const o=new Path2D();o.arc(x,y,2.6,0,7);fill(o,'#8b90a6')}c.restore()
   hand(k,232,274,-.5,1.05,-1)
   c.restore()},
  after({c,line,fill,t}){const u=t*.22%1,x=262+Math.sin(u*7)*6,y=216-u*70,d=`M${x} ${y+9}C${x-14} ${y-1} ${x-9} ${y-11} ${x} ${y-4}C${x+9} ${y-11} ${x+14} ${y-1} ${x} ${y+9}Z`;c.save();c.globalAlpha=.8*Math.sin(u*Math.PI);fill(d,'#b98f8f');c.restore()}},
}
// ---------- little moments. When nothing else is going on, they do one of these ----------
function peace(k,x,y,turn=0,size=1,flip=1){const {c,line,skin}=k;c.save();c.translate(x,y);c.rotate(turn);c.scale(size*flip,size)
 const f='M-6 -8L-13 -35M4 -10L11 -36';line(f,LINE,15);line(f,skin,10.6);c.restore();hand(k,x,y,turn,size,flip)}
Object.assign(POSE,{
 selfie:{name:'Selfie',moment:1,eyes:'side',mouth:'grin',
  place(c,k){c.translate(148,314);c.rotate(-.05+Math.sin(k.t*.9)*.015);c.scale(.9,.9);c.translate(-180,-306)},
  front(k){const {c,line,fill,glow,within,t}=k,y=Math.sin(t*1.1)*2;c.save();cut(c);forearm(k,[[288,352],[336,278],[318,186+y]]);forearm(k,[[70,346],[62,284],[92,238]]);c.restore()
   c.save();c.translate(306,132+y);c.rotate(.2);const f=new Path2D();f.roundRect(-20,-37,40,74,8);line(f,LINE,4.6);fill(f,'#5d6275');within(f,()=>glow(-8,-22,42,'#9aa0b8','88'));const e=new Path2D();e.roundRect(-15,-32,15,15,4.5);fill(e,'#3b3e4d');const o=new Path2D();o.arc(-7.5,-24.5,3.4,0,7);fill(o,'#8b90a6');c.restore()
   hand(k,314,168+y,-.2,1,-1);peace(k,96,226,-.2,.95)}},
 listening:{name:'Music',moment:1,eyes:'shut',music:1},
 pouting:{name:'Pouting',moment:1,eyes:'up',mouth:'pout',
  front(k){const {c}=k,b=k.slow*1.2;c.save();cut(c);forearm(k,[[296,340],[270,296+b],[150,284+b]]);hand(k,140,283+b,-1.4,.95);forearm(k,[[66,340],[98,300+b],[226,276+b]]);hand(k,236,273+b,1.3,.95);c.restore()}},
 posing:{name:'Posing',moment:1,eyes:'wink',mouth:'grin',
  place(c,k){c.translate(160,314);c.rotate(.05+Math.sin(k.t*1.1)*.03);c.scale(.94,.94);c.translate(-172,-306)},
  front(k){const {c}=k;c.save();cut(c);forearm(k,[[286,350],[312,284],[278,222]]);c.restore();peace(k,268,206,-.55,1.05)}},
 bubblegum:{name:'Bubblegum',moment:1,eyes:({gum})=>gum>.5?'down':'open',mouth:'gum'},
 daydreaming:{name:'Daydreaming',moment:1,eyes:'up',
  front(k){const {c}=k;c.save();cut(c);forearm(k,[[62,346],[74,284],[112,222]]);forearm(k,[[306,346],[294,278],[250,212]]);c.restore();hand(k,119,205,.4,1.08);hand(k,244,196,-.4,1.08,-1)},
  after({c,line,fill,t}){const b=Math.sin(t*.8)*2,ink='#bdb2d0';c.save();c.globalAlpha=.8;for(const [x,y,r] of [[238,82,3],[248,68,4.6]]){const o=new Path2D();o.arc(x,y+b*.5,r,0,7);fill(o,ink)}
   const o=new Path2D();for(const [x,y,r] of [[258,44,10],[272,36,13],[287,42,11],[273,48,12]]){o.moveTo(x+r,y+b);o.arc(x,y+b,r,0,7)}fill(o,ink);fill(`M273 ${53+b}C263 ${45+b} 265 ${37+b} 273 ${41+b}C281 ${37+b} 283 ${45+b} 273 ${53+b}Z`,'#a8707c');c.restore()}},
})
// ---------- the 8 moods, for a tap. The same 8 as Akanksha's stickers ----------
// Each one comes up, stays and goes again: k.mood is 0 to 1, k.beat is the seconds since it began.
// head: how far the head tilts. brows: turn and lift of the left one, then the right one. onFace: moves with the head.
const MOOD_TIME=4.3,SPARK='#d6b97c'
function sparks({c,line,mood},x,y,turn){c.save();c.globalAlpha*=mood;c.translate(x,y);c.rotate(turn);for(const [a,l] of [[-.5,11],[0,15],[.5,11]]){const d=`M${Math.sin(a)*13} ${-Math.cos(a)*13}L${Math.sin(a)*(13+l)} ${-Math.cos(a)*(13+l)}`;line(d,LINE,8);line(d,SPARK,4.4)}c.restore()}
// 4 points is a sparkle, 5 is a star
function star({c,line,fill,mood},x,y,r,points,turn=0){const d=new Path2D();for(let i=0;i<points*2;i++){const a=i*Math.PI/points-Math.PI/2+turn,q=i%2?r*(points===4?.3:.5):r;d[i?'lineTo':'moveTo'](x+Math.cos(a)*q,y+Math.sin(a)*q)}d.closePath();c.save();c.globalAlpha*=mood;line(d,LINE,4.4);fill(d,SPARK);c.restore()}
function tear({c,line,fill},x,y,r,turn=0,al=1){c.save();c.globalAlpha*=al;c.translate(x,y);c.rotate(turn);const d=`M0 ${-r*1.7}C${r*.5} ${-r*.7} ${r} ${-r*.2} ${r} ${r*.3}A${r} ${r} 0 0 1 ${-r} ${r*.3}C${-r} ${-r*.2} ${-r*.5} ${-r*.7} 0 ${-r*1.7}Z`;line(d,'#51718a',2.4);fill(d,'#a9c6d8');line(`M${-r*.4} ${r*.1}v${r*.3}`,'#ffffff',1.8,.8);c.restore()}
const crossed=(k,y)=>{forearm(k,[[306,330],[266,y+20],[134,y-16]]);hand(k,125,y-19,-1.2,.95);forearm(k,[[56,330],[98,y+22],[224,y-1]]);hand(k,234,y-4,1.3,.95)}
const up=(c,s=.93)=>{c.translate(160,314);c.scale(s,s);c.translate(-178,-306)}   // a little smaller, so there is room around the head
Object.assign(POSE,{
 didIt:{name:'Did it',mood:1,eyes:({mood})=>mood>.4?'happy':'open',mouth:({mood})=>mood>.3?'grin':'smile',
  place:c=>up(c),head:({mood,t})=>mood*(.03+Math.sin(t*3)*.02),brows:({mood:u})=>[0,-5*u,0,-5*u],
  front(k){const {c}=k,y=240-k.mood*10;c.save();cut(c);forearm(k,[[74,350],[92,300],[150,y+18]]);forearm(k,[[300,350],[284,300],[226,y+16]]);c.restore();hand(k,166,y,.3,1.08);hand(k,209,y-2,-.3,1.08,-1)},
  after(k){sparks(k,262,74,.8);star(k,52,84,11,4)}},
 bigOne:{name:'Big one',mood:1,eyes:({mood})=>mood>.3?'wide':'open',mouth:({mood})=>mood>.3?'wow':'smile',
  place:c=>up(c),brows:({mood:u})=>[-.05*u,-9*u,.05*u,-9*u],
  front(k){const {c}=k,d=(1-k.mood)*56;c.save();cut(c);forearm(k,[[62,346],[72,290+d*.6],[112,222+d]]);forearm(k,[[306,346],[298,284+d*.6],[251,212+d]]);hand(k,119,203+d,.35,1.12);hand(k,245,194+d,-.35,1.12,-1);c.restore()},
  after(k){sparks(k,264,76,.8);star(k,54,80,12,4);star(k,72,56,6.5,4)}},
 funny:{name:'Funny',mood:1,eyes:({mood})=>mood>.3?'happy':'open',mouth:({mood})=>mood>.2?'laugh':'smile',
  place(c,k){up(c);c.translate(0,Math.sin(k.t*11)*.9*k.mood)},head:({mood,t})=>mood*(-.13+Math.sin(t*2.2)*.03),brows:({mood:u})=>[0,-4*u,0,-4*u],
  onFace(k){tear(k,114,168,7,.5,k.mood);tear(k,243,152,7,-.5,k.mood)},
  front(k){const {c}=k;c.save();cut(c);crossed(k,290);c.restore()},after(k){sparks(k,262,70,.8)}},
 moment:{name:'Moment',mood:1,eyes:({mood})=>mood>.7?'wink':'open',mouth:'grin',
  place:c=>up(c),head:({mood})=>mood*.03,
  front(k){const {c,line,fill,glow,within,mood:u}=k,y=278-u*104,x=184-u*26;c.save();cut(c)
   forearm(k,[[58,350],[66,300-u*22],[x-54,y+34]]);forearm(k,[[312,350],[318,300-u*22],[x+62,y+34]])
   const b=new Path2D();b.roundRect(x-49,y-30,98,64,11);const h=`M${x-21} ${y-28}L${x-14} ${y-44}H${x+14}L${x+21} ${y-28}Z`;line(h,LINE,5);fill(h,'#4c4854');line(b,LINE,5);fill(b,'#4c4854')
   within(b,()=>{glow(x-28,y-20,44,'#8d8798','88');line(`M${x-60} ${y+22}H${x+60}`,'#37333d',7,.6)})
   const o=(r,f,w=0)=>{const d=new Path2D();d.arc(x,y+3,r,0,7);if(w)line(d,LINE,w);fill(d,f)};o(25,'#6b6675',5);o(18,'#2b2831');o(11,'#454a63')
   const g=new Path2D();g.arc(x-6,y-3,3.6,0,7);fill(g,'#ffffffaa');const r=new Path2D();r.arc(x+36,y-19,3.4,0,7);fill(r,'#b98f8f')
   hand(k,x-51,y+10,.4,1.05);hand(k,x+53,y+10,-.4,1.05,-1);c.restore()},
  after(k){sparks(k,264,86,.9)}},
 avoidedIt:{name:'Avoided it',mood:1,eyes:({mood})=>mood>.3?'glance':'open',mouth:({mood})=>mood>.3?'kiss':'smile',
  place:c=>up(c),head:({mood})=>mood*.05,brows:({mood:u})=>[.2*u,4*u,-.2*u,-3*u],
  front(k){const {c}=k;c.save();cut(c);crossed(k,284+k.slow*1.2);c.restore()},
  after({c,line,fill,mood,t}){const b=Math.sin(t*1.6)*2,d=new Path2D();c.save();c.globalAlpha=mood;for(const [x,y,r] of [[268,62+b,9],[281,53+b,10],[285,67+b,8]]){d.moveTo(x+r,y);d.arc(x,y,r,0,7)}line(d,LINE,5);fill(d,'#b98f93');line(`M257 ${75+b}l-6 5`,LINE,6);line(`M257 ${75+b}l-6 5`,'#b98f93',3);c.restore()}},
 hardOne:{name:'Hard one',mood:1,eyes:({mood})=>mood>.3?'sad':'open',mouth:({mood})=>mood>.3?'sad':'smile',
  place:c=>up(c),head:({mood})=>-.05*mood,brows:({mood:u})=>[-.3*u,-2*u,.3*u,-2*u],
  // One slow tear down the cheek
  onFace(k){const u=Math.min(1,Math.max(0,(k.beat-.7)/2.6));if(u>0&&u<1)tear(k,147-u*2,174+u*26,5.4,0,Math.sin(u*Math.PI)**.5)},
  front(k){const {c}=k;c.save();cut(c);forearm(k,[[62,346],[74,286],[114,226]]);forearm(k,[[306,346],[294,280],[250,216]]);c.restore();hand(k,121,209,.4,1.08);hand(k,244,200,-.4,1.08,-1)}},
 rest:{name:'Rest',mood:1,eyes:({beat})=>beat>.4&&beat<3.9?'shut':'open',mouth:({beat})=>beat>.4&&beat<1.8?'yawn':'asleep',
  place:c=>up(c),head:({beat})=>.13*ease((beat-1.7)/.7)*(1-ease((beat-3.8)/.5)),brows:({beat})=>{const u=ease((beat-.3)/.3)*(1-ease((beat-1.7)/.4));return[-.08*u,-6*u,.08*u,-6*u]},
  front(k){const {c,blob,line,fill,glow,within,beat}=k,b=k.slow*1.4,y=ease((beat-.2)/.4)*(1-ease((beat-1.7)/.6))
   c.save();cut(c);const d=blob([[104,250+b],[98,290],[106,330],[190,336],[272,330],[280,286],[270,246+b],[190,240+b],[104,250+b]],0);line(d,LINE,4.6);fill(d,'#d5cabb')
   within(d,()=>{glow(150,262,60,'#ffffff','55');glow(262,310,60,'#8a7565','66');line(`M118 ${262+b}Q132 268 138 280M258 ${258+b}Q246 266 242 276`,'#9c8d7e',2,.7)})
   forearm(k,[[58,344],[92,306+b],[166,290+b]]);hand(k,178,288+b,1.3,.98)
   forearm(k,[[318,344],[304-y*4,302-y*18+b],[238-y*8,284-y*58+b]]);hand(k,228-y*10,278-y*70+b,-1.2+y*.8,.98,-1);c.restore()},
  after(k){star(k,274,60+Math.sin(k.t)*2,11,5,.2);star(k,290,86+Math.sin(k.t+1)*2,5.5,5,-.1)}},
 treat:{name:'Treat',mood:1,eyes:({mood})=>mood>.3?'crossed':'open',mouth:({mood})=>mood>.3?'tongue':'smile',
  place:c=>up(c),head:({mood,t})=>Math.sin(t*2.4)*.08*mood,brows:({mood:u})=>[0,-5*u,0,-5*u],
  front(k){const {c,t}=k,d=(1-k.mood)*70,w=Math.sin(t*2.4)*.08;c.save();cut(c);forearm(k,[[66,352],[72,306+d*.5],[96,262+d]]);forearm(k,[[304,352],[298,304+d*.5],[274,258+d]]);peace(k,99,245+d,-.12+w,1);peace(k,270,241+d,.12+w,1,-1);c.restore()},
  after(k){sparks(k,262,72,.8)}},
})
const TROUSERS='#4b4f66',SHOES='#d8cdc0'
// One step: the foot stands still on the ground, which moves back under them, then lifts and swings forward.
const STRIDE=21,STANDS=.56,PACE=5.2,GROUND=STRIDE*2*.795/STANDS*PACE/(2*Math.PI)
function gait(step,o){const u=((step/(2*Math.PI)+o)%1+1)%1
 if(u<STANDS){const v=u/STANDS;return{x:STRIDE*(1-2*v),up:0,turn:v<.2?-.3*(1-v/.2):v>.75?.42*ease((v-.75)/.25):0}}
 const v=(u-STANDS)/(1-STANDS),e=ease(v);return{x:STRIDE*(2*e-1),up:Math.sin(v*Math.PI)*13,turn:.42+(-.3-.42)*e}}
// Legs and swinging arms, seen a little from the side. The far leg is half a step behind, and darker
function legs(k){const {c,line,fill,step}=k;c.save();c.translate(0,16)
 for(const [x,o] of [[189,.5],[173,0]]){
  const g=gait(step,o),far=o>0,fx=x+g.x,fy=344-g.up-Math.max(0,g.turn)*7,kx=(x+fx)/2+5+g.up*.9
  const tone=far?mix(TROUSERS,'#1d191b',.28):TROUSERS,d=`M${x} 282Q${kx} ${312-g.up*.3} ${fx-3} ${fy-8}`
  line(d,LINE,36);line(d,tone,31)
  c.save();c.translate(fx+4,fy+2);c.rotate(g.turn);const s='M-19 8Q-21-9 -5-11Q16-9 23 2Q26 9 19 9H-17Z';line(s,LINE,4.4);fill(s,far?mix(SHOES,'#1d191b',.22):SHOES);line('M-17 5H22','#8a7c70',2,.7);c.restore()}
 const hips='M148 258Q147 286 155 293H208Q216 286 214 258Z';line(hips,LINE,4.4);fill(hips,TROUSERS);c.restore()
}
// Each arm goes forward when the leg on its side goes back
function swing(k,side){const near=side<0,a=-Math.cos(k.step+(near?0:Math.PI)),x=near?146:214,hx=x+(near?-5:5)+a*13,hy=309-Math.max(0,a)*8
 hand(k,hx+a*4,hy+9,-a*.35,.78,near?1:-1);forearm(k,[[x,254],[x+(near?-7:4)+a*3,281],[hx,hy]],25)}

// ---------- headphones. Worn on top of anything, so they belong to no pose and no look ----------
// The band rests on the hair, so it sits lower on flat hair
const BAND={bald:38,buzz:32,bun:27,straight:20,short:22,quiff:18,bangs:22,ponytail:25}
function headphones({c,line,fill,glow,within},top=14){
 const band=`M107 160C100 98 128 ${top+3} 180 ${top}C234 ${top-3} 262 84 250 148`
 line(band,LINE,15);line(band,'#8a83a0',10.4);line(`M112 118C116 74 140 ${top+12} 178 ${top+5}`,'#c3bdd3',2.6,.55)
 for(const [x,y,turn,s] of [[108,172,-.1,1],[250,160,-.1,-1]]){c.save();c.translate(x,y);c.rotate(turn)
  const pad=new Path2D();pad.ellipse(s*6,0,11,22,0,0,7);line(pad,LINE,4.4);fill(pad,'#4d485c')
  const cup=new Path2D();cup.ellipse(-s*3,0,13,24,0,0,7);line(cup,LINE,4.4);fill(cup,'#8a83a0');within(cup,()=>glow(-s*3-5,-10,20,'#d3cde2','88'));c.restore()}
}
// Two little notes, instead of the z's
function notes({line,fill,c,t}){for(let i=0;i<2;i++){const u=(t*.17+i/2)%1,x=262+u*26+Math.sin(u*6+i)*4,y=78-u*54;c.save();c.globalAlpha=.75*Math.sin(u*Math.PI);const o=new Path2D();o.ellipse(x,y,4.6,3.5,-.35,0,7);fill(o,'#cfc4e6');line(`M${x+4} ${y-1}V${y-16}Q${x+10} ${y-13} ${x+10} ${y-7}`,'#cfc4e6',2.2);c.restore()}}

function draw(c,look,time,doing='hanging',music=false){
 const pose=POSE[doing],wears=music||pose.music,bops=wears&&(doing==='sleeping'||doing==='listening'),a={drink:'coffee',...START[look.body||'female'],...look,lashes:look.lashes==='long'}
 if(pose.bare){a.glasses='none';if(!HAT[a.hat].hidesHair)a.hat='none'}
 const body=BODY[a.body],hat=HAT[a.hat],style=hat.hidesHair?hat:HAIR[a.hair],iris=COLOURS.eyeColour[1][a.eyeColour]
 const [skin,skinDark,blush]=skinTones(COLOURS.skin[1][a.skin]),[hair,hairDark,hairLight]=hairTones(COLOURS.hairColour[1][a.hairColour]),[cloth,clothDark,clothLight]=clothTones(COLOURS.clothColour[1][a.clothColour])
 // A scarf or turban is a lighter shade of the clothes, so the two don't melt together
 const [scarf,scarfDark,scarfLight]=clothTones(mix(COLOURS.clothColour[1][a.clothColour],'#efe2d2',.3))
 const t=time+(a.seed||0)*1.7, slow=Math.sin(t*1.15*(pose.slow||1)), sway=Math.sin(t*.8)*(pose.slow?.35:1)
 const step=t*PACE, sip=lift(t,1.1,1.5,1.1,2.6), beat=time%MOOD_TIME, mood=lift(beat,.35,2.8,.45,.7), reach=lift(t,1.4,2.2,1.4,1.2), gum=lift(t,2.2,1,.7,1.6)
 const late=y=>Math.sin(t*.8-.5-(y-60)/170)               // hair follows the head a moment later
 const warp=([x,y])=>{const k=Math.max(0,(y-70)/230);return[x+late(y)*7*k*k**.3,y]}
 const P=d=>new Path2D(d)
 const fill=(d,f)=>{c.fillStyle=f;c.fill(d instanceof Path2D?d:P(d))}
 const line=(d,s=LINE,w=2.4,al=1)=>{c.save();c.globalAlpha*=al;c.strokeStyle=s;c.lineWidth=w;c.lineCap=c.lineJoin='round';c.stroke(d instanceof Path2D?d:P(d));c.restore()}
 const glow=(x,y,r,col,al)=>{const g=c.createRadialGradient(x,y,0,x,y,r);g.addColorStop(0,col+al);g.addColorStop(1,col+'00');c.fillStyle=g;c.fillRect(x-r,y-r,2*r,2*r)}
 const within=(d,f,rule='nonzero')=>{c.save();c.clip(d,rule);f();c.restore()}
 // A smooth line through points
 const smooth=(p,n=9)=>{const o=[];for(let i=0;i<p.length-1;i++){const a=p[i-1]||p[i],b=p[i],d=p[i+1],e=p[i+2]||d;for(let j=0;j<n;j++){const u=j/n,q=k=>.5*(2*b[k]+(d[k]-a[k])*u+(2*a[k]-5*b[k]+4*d[k]-e[k])*u*u+(3*b[k]-a[k]-3*d[k]+e[k])*u**3);o.push([q(0),q(1)])}}o.push(p.at(-1));return o}
 // One lock of hair: a ribbon that is thin at the tip, with lighter and darker strands inside
 const lock=(pts,w,{root=.55,tip=0,tone=0,lines=1,outline=2}={})=>{
  const s=smooth(pts.map(warp)),n=s.length-1
  const nor=s.map((q,i)=>{const a=s[Math.max(0,i-1)],b=s[Math.min(n,i+1)],l=Math.hypot(b[0]-a[0],b[1]-a[1])||1;return[-(b[1]-a[1])/l,(b[0]-a[0])/l]})
  const wide=i=>{const u=i/n;return w/2*(u<.35?root+(1-root)*Math.sin(u/.35*Math.PI/2):Math.max(tip*(u>.97?.85:1),Math.pow(Math.max(0,Math.cos((u-.35)/.65*Math.PI/2)),.75)))}
  const off=(k,from=0,to=1)=>{const d=new Path2D();let f=1;s.forEach((q,i)=>{if(i/n<from||i/n>to)return;const x=q[0]+nor[i][0]*wide(i)*k,y=q[1]+nor[i][1]*wide(i)*k;f?d.moveTo(x,y):d.lineTo(x,y);f=0});return d}
  const d=new Path2D();s.forEach((q,i)=>{const x=q[0]+nor[i][0]*wide(i),y=q[1]+nor[i][1]*wide(i);i?d.lineTo(x,y):d.moveTo(x,y)})
  for(let i=n;i>=0;i--)d.lineTo(s[i][0]-nor[i][0]*wide(i),s[i][1]-nor[i][1]*wide(i))
  if(outline)line(d,hairDark,outline*1.5,.85)
  fill(d,tone<0?hairDark:hair)
  if(!lines)return
  within(d,()=>{
   // Broad and see-through first, so it reads as soft paint and not as stripes
   line(off(.85),hairDark,w*.42,.3);line(off(.95),hairDark,w*.2,.35)
   line(off(-.3,.1,.85),hairLight,w*.5,.12);line(off(-.35,.16,.62),hairLight,w*.26,.17);line(off(-.4,.24,.5),hairLight,w*.1,.3)
   line(off(.25,.1,.95),hairDark,.9,.45);line(off(-.65,.3,1),hairDark,.8,.35)
  })
 }
 const blob=(pts,move=1)=>{const d=new Path2D();smooth(move?pts.map(warp):pts).forEach((q,i)=>i?d.lineTo(...q):d.moveTo(...q));d.closePath();return d}
 const mass=pts=>{const d=blob(pts);line(d,'#120d0e',2,.6);fill(d,hairDark)}
 const k={c,t,beat,mood,step,sip,reach,gum,slow,P,fill,line,glow,within,smooth,lock,blob,mass,warp,late,sway,skin,skinDark,hair,hairDark,hairLight,cloth,clothDark,clothLight,scarf,scarfDark,scarfLight}
 const ask=v=>typeof v==='function'?v(k):v,eyes=ask(pose.eyes)||'open',mouth=bops?'smile':ask(pose.mouth)||'smile'
 c.clearRect(0,0,320,320);c.save();pose.ground?.(k);pose.place?.(c,k);pose.behind?.(k)
 // Resting with music: a gentle nod
 const nod=bops?Math.sin(t*3.4):0
 const tilt=pose.head?.(k)||0
 const headMove=()=>{c.translate(183,214);c.rotate(sway*.022+nod*.035+tilt);c.translate(-183,-214+slow*1.1+nod*1.6)}
 const under=()=>{if(hat.front&&!hat.hidesHair)c.clip(P(HATLINE))}
 const withHead=f=>{if(!f)return;c.save();headMove();under();f(k);c.restore()}
 withHead(style.back)
 pose.arms?.(k)
 if(pose.full){legs(k);swing(k,1)}

 // body
 c.save();c.translate(180,306);c.scale((1+slow*.004)*body.wide,1+slow*.009);c.translate(-180,-306)
 if(pose.full){c.translate(180,238);c.scale(.66,.98);c.translate(-180,-238)}   // a small body under a big head
 const top=TOP[a.top];top.behind?.(k)
 const neck=P('M166 200C168 226 167 236 160 244C176 262 206 258 218 238C204 232 201 222 201 200Z');line(neck,LINE,4);fill(neck,skin)
 within(neck,()=>{c.globalAlpha=.75;fill('M150 190H220V222Q186 238 150 224Z',skinDark)})

 const shirt=P(top.body);line(shirt,LINE,4.4);fill(shirt,cloth)
 within(shirt,()=>{
  glow(130,262,60,clothLight,'90');glow(225,262,40,clothLight,'70');glow(180,312,70,clothDark,'66');glow(262,300,42,clothDark,'77');glow(96,306,36,clothDark,'77')
  line('M241 256C232 276 224 292 218 308',clothDark,3,.75);line('M208 276Q204 294 199 308',clothDark,5,.22);line('M96 294Q116 288 140 300M262 292Q244 286 220 302',clothDark,2,.8)
  top.on?.(k)
 })
 top.over?.(k)
 c.restore()
 if(pose.full)swing(k,-1)
 withHead(style.over)

 // head
 c.save();headMove()
 const ear=style.ear??12
 if(ear)for(const [x,y,s] of [[111,174,1],[247,162,-1]]){const e=new Path2D();e.ellipse(x,y,ear,16,s*-.12,0,7);line(e,LINE,4.4);fill(e,skin);line(`M${x-s*4} ${y-7}q${s*7} 3 ${s*4} 13`,skinDark,2.2,.9)}
 const face=P(body.face)
 line(face,LINE,4.4);fill(face,skin)
 k.face=face
 within(face,()=>{
  glow(180,130,75,'#ffd9b8','30');glow(140,181,27,blush,body.blush);glow(227,167,25,blush,body.blush)
  line(body.face,skinDark,9,.33)
  if(style.shade)line(style.shade,skinDark,12,.52)
  line('M134 186l3-7M141 187l3-7M224 172l3-7M231 170l3-7',blush,1.3,.5)
 })
 c.save();if(a.beard==='full'){c.translate(183,150);c.scale(body.jaw,1.01);c.translate(-183,-150)}BEARD[a.beard].on?.(k);c.restore()
 // eyes. The whole eye squashes towards its lower edge to blink
 const since=t%4.3,blink=since<.2?Math.sin(since/.2*Math.PI):0,close=eyes==='shut'?1:eyes==='down'||eyes==='glance'?Math.max(blink,.3):blink,[lookX,look2]={down:[0,6],up:[3,-6],side:[6,-3],glance:[11,-1],sad:[2,-3]}[eyes]||[0,0]
 const eye=(shape,lid,wing,ix,iy,hx,hy,by,shut,happy)=>{
  if(eyes==='happy'){line(happy,LINE,4.4);if(a.lashes)line(shut[1],LINE,1.7);return}
  if(close>.7||eyes==='wink'&&ix>180){line(shut[0],LINE,4);if(a.lashes)line(shut[1],LINE,1.7);return}
  c.save();c.translate(0,by);c.scale(1,1-close*.9);c.translate(0,-by)
  if(eyes==='wide'){c.translate(ix,by-14);c.scale(1.07,1.13);c.translate(-ix,14-by)}
  if(eyes==='crossed'){const n=ix<180?10:-10;ix+=n;hx+=n;iy+=3;hy+=3}
  iy+=look2;hy+=look2;ix+=lookX;hx+=lookX
  const d=P(shape);fill(d,'#f6efeb')
  within(d,()=>{
   const o=new Path2D();o.ellipse(ix,iy,17.5,19,0,0,7);const g=c.createLinearGradient(0,iy-17,0,iy+17);g.addColorStop(0,'#1d100e');g.addColorStop(.42,mix(iris,'#1d100e',.62));g.addColorStop(1,mix(iris,'#ffd9a8',.16));fill(o,g);line(o,'#1d100e',2)
   const p=new Path2D();p.ellipse(ix+1,iy-1,8,9,0,0,7);fill(p,'#170c0b')
   line(lid,'#2a1917',9,.28)
  })
  const h=new Path2D();h.ellipse(hx,hy,eyes==='sad'?7:5.6,eyes==='sad'?5.6:4.3,-.25,0,7);within(d,()=>fill(h,'#fff'))
  const q=new Path2D();q.arc(ix-6,iy+10,1.5,0,7);q.arc(ix+7,iy+9,1,0,7);fill(q,'#ffdcb8cc')
  line(shape,LINE,1.6);line(lid,LINE,a.lashes?4.8:3.8);if(a.lashes)fill(wing[0],LINE),line(wing[1],LINE,1.7)
  c.restore()
 }
 eye('M119 158C122 146 132 139 144 139C156 140 164 149 165 163C152 164 142 168 132 170C124 169 120 165 119 158Z','M117 157C121 145 131 138 144 138C156 139 163 147 165 160',['M116 160C113 154 112 148 109 143C114 146 118 146 124 142L122 154Z','M116 151l-8-1M121 145l-5-6M124 169l-4 3'],146,153,152,149,166,['M118 160Q142 170 164 157','M121 162l-6 4M127 164l-4 5'],'M119 164Q140 140 165 161')
 eye('M197 156C194 146 196 134 206 127C217 121 229 125 234 134C237 143 234 150 229 153C219 153 208 154 197 156Z','M196 152C194 142 197 133 206 126C217 120 230 124 235 135',['M229 125C234 127 237 124 240 118C241 124 241 134 237 143L232 136Z','M236 131l7-3M231 124l3-7M231 153l5 1'],210,143,204,139,154,['M197 150Q218 156 236 142','M233 145l6 3M228 148l4 4'],'M197 154Q214 130 237 145')
 line('M126 138C134 131 148 131 159 139M195 133C199 121 212 116 226 119',skinDark,1.6,.85)
 const by=-close*-1.5+slow*.3
 c.save();c.translate(0,by);const brow=mix(hair,LINE,.85),[turnL,liftL,turnR,liftR]=pose.brows?.(k)||[0,0,0,0]
 for(const [d,x,y,turn,lift] of [['M121 124C126 113 144 109 157 117C158 119 157 121 155 121C143 118 132 119 121 124Z',139,117,turnL,liftL],['M189 113C188 106 200 97 212 97C221 97 228 101 232 106C218 103 203 104 191 114Z',210,105,turnR,liftR]]){c.save();c.translate(x,y+lift);c.rotate(turn);c.translate(-x,-y);fill(d,brow);line(d,brow,BROWS[a.brows].wide);c.restore()}
 c.restore()
 line('M184 166Q188 169 191 165',skinDark,2.4)
 // mouth
 const lip=LIPS[a.lips].colour;if(['kiss','wow','sad'].includes(mouth)){}   // these bring their own lips
 else if(lip){fill('M173 183Q181 177.500 187 181Q193 176 202 178.500Q196 191 187.500 192Q178 191 173 183Z',lip);line('M181 188Q188 190 194 186','#fff',1.6,.25)}
 else fill('M176 185Q189 190 200 181Q194 191 187 191Q180 191 176 185Z',blush+'99') 
 if(mouth==='grin'){const d='M171 180Q188 187 204 175Q204 195 190 197Q175 197 171 180Z';fill(d,'#6b2f30');within(P(d),()=>{fill('M168 176Q188 190 208 172V181Q188 195 168 186Z','#efe6e0');const g=new Path2D();g.ellipse(190,197,9,5,0,0,7);fill(g,'#c77a78')});line(d,LINE,2.4)}
 else if(mouth==='laugh'){const d='M168 179Q188 186 207 173Q209 205 190 208Q170 207 168 179Z';fill(d,'#6b2f30');within(P(d),()=>{fill('M164 174Q188 190 212 168V180Q188 195 164 185Z','#efe6e0');const g=new Path2D();g.ellipse(191,206,12,8,0,0,7);fill(g,'#c77a78')});line(d,LINE,2.6)}
 else if(mouth==='wow'){const o=new Path2D();o.ellipse(188,190,8,12,-.1,0,7);fill(o,'#6b2f30');within(o,()=>{const g=new Path2D();g.ellipse(188,200,7,5,0,0,7);fill(g,'#c77a78')});line(o,LINE,2.6)}
 else if(mouth==='sad'){fill('M177 192Q180 184 188 185Q196 182 201 188Q196 196 189 195Q182 197 177 192Z',lip||mix(skin,blush,.7));line('M177 192Q183 185 188 188Q194 183 201 188',LINE,2.4);line('M184 200Q189 202 194 199',skinDark,2,.8)}
 else if(mouth==='kiss'){glow(141,184,19,blush,'66');const d='M190 178Q202 177 200 184Q198 186 195 186Q201 189 198 194Q192 198 187 193Q183 185 190 178Z';fill(d,lip||mix(skin,blush,.8));line(d,LINE,2.2);line('M188 186H195',LINE,2)}
 else if(mouth==='tongue'){const d='M180 184V197Q181 207 190 206Q199 205 198 195L197 181Z';fill(d,'#c77a78');line(d,LINE,2.4);line('M189 187L190 196','#9d5557',1.6,.8);line('M173 182Q188 189 203 177',LINE,2.6)}
 else if(mouth==='pout'){glow(141,184,19,blush,'88');glow(229,170,17,blush,'88');fill('M178 188Q182 179 188 182Q194 177 199 184Q196 192 188 192Q181 193 178 188Z',lip||mix(skin,blush,.75));line('M179 188Q188 181 199 185',LINE,2.4);line('M184 197Q189 199 194 196',skinDark,2,.8)}
 else if(mouth==='yawn'){const o=new Path2D();o.ellipse(188,187,8.5,10.5,-.15,0,7);fill(o,'#6b2f30');line(o,LINE,2.4);within(o,()=>{const g=new Path2D();g.ellipse(188,196,7,5,0,0,7);fill(g,'#c77a78')})}
 else if(mouth==='asleep')line('M180 184Q188 188 196 182',LINE,2.4)
 else{line('M174 183Q188 189 201 179',LINE,2.4);if(a.beard!=='full')line('M173.500 183h.1M201.500 178.500h.1',LINE,4)}
 if(ear)for(const [x,y] of [[107,187],[251,175]])EARRINGS[a.earrings].on?.(k,x,y)
 GLASSES[a.glasses].on?.(k)
 c.save();under();style.front?.(k);c.restore()
 if(!hat.hidesHair)hat.front?.(k)
 pose.onFace?.(k)
 // The bubble is in front of a scarf
 if(mouth==='gum'){const r=3+gum*22,o=new Path2D();o.arc(189,184+r*.45,r,0,7);line(o,LINE,4);fill(o,'#c495a2');within(o,()=>glow(189-r*.35,184+r*.1,r*.8,'#f0d5dc','99'))}
 if(wears)headphones(k,a.hat==='none'?BAND[a.hair]:14)
 c.restore()
 pose.front?.(k,a);bops?notes(k):pose.after?.(k,a)
 c.restore()
}

// ---------- my day. Everyone sets their own. Times are minutes after midnight, days are 0 (Sunday) to 6 ----------
const DAY={sleep:23*60,wake:7*60,works:true,workDays:[1,2,3,4,5],from:9*60,to:17*60,lunch:13*60,drink:'coffee'}
const DRINK_TIME=60,LUNCH_TIME=30   // how long the morning drink and lunch last
const inside=(now,from,to)=>from===to?false:from<to?now>=from&&now<to:now>=from||now<to   // also works past midnight
// What she does by the clock. Walking, stretching and scrolling come from sensors, and win over this.
function doingAt(day,weekday,now){
 if(inside(now,day.sleep,day.wake))return'sleeping'
 if(inside(now,day.wake,(day.wake+DRINK_TIME)%1440))return'drinking'
 if(inside(now,day.lunch,(day.lunch+LUNCH_TIME)%1440))return'eating'
 // Work that runs past midnight belongs to the day it started
 const started=day.from>day.to&&now<day.to?(weekday+6)%7:weekday
 if(day.works&&day.workDays.includes(started)&&inside(now,day.from,day.to))return'working'
 return'hanging'
}
