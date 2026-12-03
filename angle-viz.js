'use strict';
(function(){
const $=id=>document.getElementById(id);
const radians=a=>a*Math.PI/180;
function point(a,r,x=96,y=350){return [x+r*Math.sin(radians(a)),y-r*Math.cos(radians(a))];}
function normalize(rows){return rows.filter(d=>d.angle!==null&&d.angle!==undefined&&d.angle!==''&&Number.isFinite(Number(d.angle))&&Number(d.angle)>=0&&Number(d.angle)<=180&&d.outcome!=='inconclusive'&&!/inconclusive/i.test(d.decision||'')).map(d=>({...d,angle:Number(d.angle),official:d.target==='opponent'?'':d.official||'Unknown calling official'}));}
function filterRows(rows,official,range,target){return rows.filter(d=>(!official||d.official===official)&&(!target||d.target===target)&&(!range||(range==='legal'?d.angle<=30:d.angle>30)));}
const color=d=>d.angle<=30?'#80e2cc':'#ff9797';
const delta=a=>(a-30>0?'+':'')+(a-30).toFixed(2)+'°';
function angleCounts(rows){const green=rows.filter(d=>d.angle<=30).length;return {total:rows.length,green,red:rows.length-green};}
function rayStyle(row,highlight,activeId){const active=row.id===activeId,match=highlight!==null&&row.official===highlight,dim=highlight!==null&&!match;return {width:active?3.7:match?2.6:1.35,opacity:active?1:match?1:dim?.10:.43,dot:active?5:match?4:2.9,dotOpacity:active||match?1:dim?.18:.8,dim,raise:active||match};}
let liveRows=[],importedRows=[],selected=null,highlightOfficial=null,importName='',importError='';
let reportRows=normalize(window.angleReportSnapshot||[]),reportUpdated=null,reportBusy=false;
function parseReportRows(rows,allowEmpty=false){
 const header=rows.findIndex(r=>/service\s+toss\s+angle/i.test(r[1]||'')&&/umpire/i.test(r[2]||'')&&/decision/i.test(r[3]||''));
 if(header<0)throw Error('Expected the Report tab: angle in B, umpire in C, decision in D, P2P angle in F.');
 const parse=v=>{const s=String(v??'').trim().replace(/\s*°\s*$/,'').replace(',','.');return /^\d+(?:\.\d+)?$/.test(s)&&Number(s)>=0&&Number(s)<=180?Number(s):null;};
 const out=[];let invalid=0;
 for(let i=header+1;i<rows.length;i++){const r=rows[i];if(!/^\d+$/.test(String(r[0]||'').trim()))continue;
 for(const [col,target] of [[1,'official'],[5,'opponent']]){const raw=String(r[col]??'').trim();if(!raw)continue;const angle=parse(raw);if(angle===null){invalid++;continue;}out.push({id:'import-'+target+'-'+(i+1),angle,target,official:target==='official'?String(r[2]||'').trim():'',category:target==='official'?String(r[3]||'').trim():'',decision:target==='official'?String(r[3]||'').trim():'',source:'Imported Report row '+(i+1)});}
 }
 if(invalid)throw Error(invalid+' invalid angle value(s); check Report columns B and F.');
 if(!out.length&&!allowEmpty)throw Error('No measured angles found in Report.');
 return normalize(out);
}
function currentSource(){const mode=$('angleSource').value;return mode==='live'?liveRows:mode==='upload'?importedRows:reportRows;}
function draw(){
 const host=$('anglePlot'),list=$('angleList'),detail=$('angleDetail');if(!host)return;
 const mode=$('angleSource').value,source=currentSource();
 $('angleSourceNote').textContent=(mode==='live'?'Live TTR Log; Statistics table filter applies.':mode==='snapshot'?'Google Sheets Report · '+source.length+' measurements · '+(reportUpdated?'Last successful refresh: '+reportUpdated.toLocaleString('en-GB',{timeZone:'Asia/Shanghai'})+' (UTC+8)':'Saved copy from 2026-12-03; live update not confirmed. Click Refresh Google Sheets data.')+'. Table and date unknown; Statistics table filter does not apply.':'Imported Report '+(importName||'(no file loaded)')+' · '+source.length+' measurements. Table and date unknown; Statistics table filter does not apply.')+(importError?' Import error: '+importError:'');
 const target=$('angleTarget').value,officialEl=$('angleOfficial'),old=officialEl.value;
 const names=[...new Set(source.filter(d=>(!target||d.target===target)&&d.official).map(d=>d.official))].sort((a,b)=>a.localeCompare(b));
 if([...officialEl.options].map(o=>o.value).join('|')!==['',...names].join('|')){officialEl.replaceChildren(new Option('All officials',''),...names.map(n=>new Option(n,n)));officialEl.value=names.includes(old)?old:'';}
 officialEl.disabled=target==='opponent';
 const data=filterRows(source,officialEl.value,$('angleRange').value,target).sort((a,b)=>a.angle-b.angle||String(a.created).localeCompare(String(b.created))||a.id.localeCompare(b.id));
 const counts=angleCounts(data);
 $('angleTotal').textContent=counts.total;$('angleLegalCount').textContent=counts.green;$('angleFaultCount').textContent=counts.red;
 const nameList=$('angleOfficialButtons'),highlightSummary=$('angleHighlightSummary');
 const buckets=new Map();for(const d of data){if(!buckets.has(d.official))buckets.set(d.official,[]);buckets.get(d.official).push(d);}
 if(highlightOfficial!==null&&!buckets.has(highlightOfficial))highlightOfficial=null;
 nameList.replaceChildren();
 host.replaceChildren();list.replaceChildren();detail.textContent='Select a ray or an observation.';
 if(!window.d3){host.textContent='D3 library unavailable. Reload with an internet connection.';return;}
 const d3=window.d3,W=480,H=720,x=96,y=350,R=288;
 const svg=d3.select(host).append('svg').attr('viewBox','0 0 '+W+' '+H).attr('role','group').attr('aria-label','Measured service toss angles from vertical; legal limit 30 degrees');
 const arc=d3.arc().innerRadius(0).outerRadius(R).startAngle(0).endAngle(radians(30));
 svg.append('path').attr('d',arc()).attr('transform','translate('+x+','+y+')').attr('fill','#80e2cc').attr('opacity',.085);
 [90,180,288].forEach(r=>{const p=d3.path();p.arc(x,y,r,-Math.PI/2,Math.PI/2);svg.append('path').attr('d',p.toString()).attr('class','angle-grid').attr('stroke-dasharray','3 5');});
 for(let a=0;a<=180;a+=15){const p1=point(a,R-5,x,y),p2=point(a,R+5,x,y),p3=point(a,R+19,x,y);
 svg.append('line').attr('x1',p1[0]).attr('y1',p1[1]).attr('x2',p2[0]).attr('y2',p2[1]).attr('stroke','#8294a8');
 svg.append('text').attr('x',p3[0]).attr('y',p3[1]+4).attr('text-anchor',a===0||a===180?'middle':'start').attr('class','angle-label').text(a+'°');}
 const line=(a,r,stroke,width,dash)=>{const p=point(a,r,x,y);return svg.append('line').attr('x1',x).attr('y1',y).attr('x2',p[0]).attr('y2',p[1]).attr('stroke',stroke).attr('stroke-width',width).attr('stroke-dasharray',dash||null);};
 line(0,R,'#dce5ee',2);line(30,R,'#e9c46a',2,'7 5');
 svg.append('text').attr('x',x-8).attr('y',32).attr('text-anchor','end').attr('class','angle-label').text('Vertical');
 svg.append('text').attr('x',250).attr('y',69).attr('fill','#e9c46a').attr('font-size',12).text('Legal limit');
 svg.append('circle').attr('cx',x).attr('cy',y).attr('r',4).attr('fill','#eef3f8');
 svg.append('text').attr('x',x-9).attr('y',y+4).attr('text-anchor','end').attr('class','angle-label').text('Origin');
 // Distinct radial endpoints for close or identical angles, without altering angle.
 const used=[];const plotted=data.map(d=>{let lane=0;while(used.some(p=>p.lane===lane&&Math.abs(p.angle-d.angle)<1.35))lane++;used.push({lane,angle:d.angle});return {...d,r:R-9-(lane%18)*12};});
 const layer=svg.append('g'),buttons=new Map(),groups=new Map(),nameButtons=new Map(),byId=new Map(plotted.map(d=>[d.id,d]));
 function updateHighlightSummary(){
  nameButtons.forEach((b,key)=>b.setAttribute('aria-pressed',String(key===highlightOfficial)));
  highlightSummary.replaceChildren();
  if(highlightOfficial===null){highlightSummary.textContent='All rays visible · '+counts.total+' challenges';return;}
  const c=angleCounts(buckets.get(highlightOfficial)||[]);highlightSummary.append(document.createTextNode((highlightOfficial||'P2P challenges')+' · '+c.total+' challenges · '));
  const green=document.createElement('strong'),red=document.createElement('strong');green.className='angle-green';green.textContent=c.green+' Legal';red.className='angle-red';red.textContent=c.red+' Fault';highlightSummary.append(green,document.createTextNode(' / '),red);
 }
 function makeNameButton(key,label,rows){
  const b=document.createElement('button');b.type='button';const name=document.createElement('span');name.textContent=label;
  const nums=document.createElement('span');nums.className='angle-mini';const c=angleCounts(rows);
  for(const [value,cls,word] of [[c.green,'angle-green','Legal'],[c.red,'angle-red','Fault']]){const n=document.createElement('strong');n.className=cls;n.textContent=value;n.title=word;nums.append(n);}
  b.append(name,nums);b.setAttribute('aria-label',label+': '+c.green+' Legal, '+c.red+' Fault');
  b.addEventListener('click',()=>{highlightOfficial=highlightOfficial===key?null:key;selected=null;restore();updateHighlightSummary();});
  nameButtons.set(key,b);nameList.append(b);
 }
 makeNameButton(null,'All officials / reset',data);
 [...buckets.keys()].sort((a,b)=>a.localeCompare(b)).forEach(key=>makeNameButton(key,key||'P2P challenges',buckets.get(key)));
 updateHighlightSummary();
 function show(d,lock=false){if(lock)selected=d?.id||null;groups.forEach((g,id)=>{const st=rayStyle(byId.get(id),highlightOfficial,d?.id);g.select('.ray-visible').attr('stroke-width',st.width).attr('opacity',st.opacity);g.select('.ray-dot').attr('r',st.dot).attr('opacity',st.dotOpacity);if(st.raise)g.raise();});if(d&&groups.has(d.id))groups.get(d.id).raise();buttons.forEach((b,id)=>{b.classList.toggle('selected',id===d?.id);b.classList.toggle('dimmed',rayStyle(byId.get(id),highlightOfficial,d?.id).dim&&id!==d?.id);b.setAttribute('aria-pressed',String(id===selected));});
 detail.textContent=d?((d.target==='opponent'?'P2P challenge':d.official+(d.caller?' · '+d.caller:''))+'\nMeasured: '+d.angle.toFixed(2)+'°  |  '+(d.angle<=30?'Within limit':'Above limit')+'\n'+[d.day,d.table?'Table '+d.table:'',d.match,d.category||d.decision,d.source].filter(Boolean).join(' · ')):'Select a ray or an observation.';}
 const restore=()=>show(plotted.find(d=>d.id===selected)||null);
 plotted.forEach(d=>{
 const p=point(d.angle,d.r,x,y),g=layer.append('g').attr('class','angle-ray').attr('tabindex',0).attr('role','button').attr('aria-label',(d.official||'P2P')+' '+d.angle.toFixed(2)+' degrees').style('cursor','pointer');groups.set(d.id,g);
 g.append('line').attr('class','ray-visible').attr('x1',x).attr('y1',y).attr('x2',p[0]).attr('y2',p[1]).attr('stroke',color(d)).attr('stroke-width',1.35).attr('opacity',.43);
 g.append('line').attr('x1',x).attr('y1',y).attr('x2',p[0]).attr('y2',p[1]).attr('stroke','transparent').attr('stroke-width',9);
 g.append('circle').attr('class','ray-dot').attr('cx',p[0]).attr('cy',p[1]).attr('r',2.9).attr('fill',color(d));
 g.append('title').text((d.official||'P2P')+' · '+d.angle.toFixed(2)+'°');
 g.on('pointerenter focus',()=>show(d)).on('pointerleave blur',restore).on('click',()=>show(d,true)).on('keydown',e=>{if(e.key==='Enter'||e.key===' '){e.preventDefault();show(d,true);}if(e.key==='Escape'){show(null,true);}});
 const b=document.createElement('button');b.type='button';const n=document.createElement('span'),v=document.createElement('strong');n.textContent=d.official||'P2P challenge';v.textContent=d.angle.toFixed(2)+'°';v.style.color=color(d);b.append(n,v);const sub=document.createElement('small');sub.textContent=[delta(d.angle),d.day,d.table?'T'+d.table:''].filter(Boolean).join(' · ');b.append(sub);b.setAttribute('aria-pressed','false');b.addEventListener('click',()=>show(d,true));b.addEventListener('pointerenter',()=>show(d));b.addEventListener('pointerleave',restore);b.addEventListener('focus',()=>show(d));b.addEventListener('blur',restore);buttons.set(d.id,b);list.append(b);
 });
 if(!plotted.length){list.textContent='No conclusive measured angles for the selected filters.';selected=null;}else if(!plotted.some(d=>d.id===selected))selected=null;
 restore();
}
function parseReportCSV(text,allowEmpty=false){
 if(!window.d3)throw Error('D3 library unavailable.');
 text=text.replace(/^\uFEFF/,'');
 let rows=window.d3.csvParseRows(text);
 if(!rows.some(r=>/service\s+toss\s+angle/i.test(r[1]||'')))rows=window.d3.dsvFormat(';').parseRows(text);
 return parseReportRows(rows,allowEmpty);
}
async function refreshReport(automatic=false){
 if(reportBusy)return;
 const button=$('angleRefresh'),status=$('angleRefreshStatus');
 reportBusy=true;button.disabled=true;button.textContent='Refreshing…';status.textContent='Reading Report…';
 const controller=new AbortController(),timeout=setTimeout(()=>controller.abort(),20000);
 try{
 const url=new URL('https://docs.google.com/spreadsheets/d/1piThnXxOYQbfd_Zm-Fev4A_vbNj0-4DgURQrNcbGGKc/export');
 url.searchParams.set('format','csv');url.searchParams.set('gid','804251037');url.searchParams.set('_',String(Date.now()));
 const response=await fetch(url,{cache:'no-store',credentials:'omit',signal:controller.signal});
 if(!response.ok)throw Error('Google Sheets returned HTTP '+response.status);
 const csv=await response.text();
 if(/^\s*</.test(csv)||/text\/html/i.test(response.headers.get('content-type')||''))throw Error('Google returned a sign-in page or HTML instead of CSV.');
 const next=parseReportCSV(csv,true).map(d=>({...d,id:d.id.replace(/^import-/,'sheet-'),source:d.source.replace('Imported Report','Google Sheets · Report')}));
 reportRows=next;reportUpdated=new Date();importError='';selected=null;
 if(!automatic){highlightOfficial=null;$('angleSource').value='snapshot';$('angleOfficial').value='';$('angleTarget').value='';$('angleRange').value='';}
 draw();status.textContent='Updated · '+next.length+' measurements ('+next.filter(d=>d.target==='official').length+' U/AU, '+next.filter(d=>d.target==='opponent').length+' P2P).';
 }catch(err){status.textContent='Refresh failed. Previous data retained. '+(err.name==='AbortError'?'Request timed out.':err.message||String(err))+' Use CSV import if needed.';}
 finally{clearTimeout(timeout);reportBusy=false;button.disabled=false;button.textContent='Refresh Google Sheets data';}
}
$('angleRefresh').addEventListener('click',()=>refreshReport(false));
window.refreshAngleReportOnOpen=()=>{if($('angleSource').value==='snapshot')refreshReport(true);};
window.renderAngleViz=rows=>{liveRows=normalize(rows);draw();};
$('angleSource').addEventListener('change',()=>{selected=null;highlightOfficial=null;$('angleOfficial').value='';$('angleRange').value='';$('angleTarget').value=$('angleSource').value==='live'?'official':'';draw();if($('angleSource').value==='snapshot')refreshReport(true);});
$('angleFile').addEventListener('change',async e=>{const file=e.target.files[0];if(!file)return;try{if(file.size>5*1024*1024)throw Error('CSV exceeds 5 MB.');if(!window.d3)throw Error('D3 library unavailable.');const text=(await file.text()).replace(/^\uFEFF/,'');let rows=window.d3.csvParseRows(text);if(!rows.some(r=>/service\s+toss\s+angle/i.test(r[1]||'')))rows=window.d3.dsvFormat(';').parseRows(text);const parsed=parseReportRows(rows);importedRows=parsed;highlightOfficial=null;importName=file.name;importError='';$('angleSource').value='upload';$('angleOfficial').value='';$('angleTarget').value='';$('angleRange').value='';selected=null;}catch(err){importError=err.message||String(err);}finally{e.target.value='';draw();}});
$('angleTarget').value=$('angleSource').value==='live'?'official':'';
['angleOfficial','angleRange','angleTarget'].forEach(id=>$(id)?.addEventListener('change',()=>{selected=null;highlightOfficial=null;draw();}));
})();