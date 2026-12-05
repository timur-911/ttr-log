'use strict';
// Read-only operational view. No writes, no additional network requests.
(function(){
 const $=id=>document.getElementById(id),A=window.TTRAnalytics;
 const esc=x=>String(x??'').replace(/[&<>"']/g,c=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]));
 const percent=r=>r.pct===null?'—':r.pct.toFixed(1)+'%';
 const rate=r=>r.pct===null?'—':percent(r)+' ('+r.n+'/'+r.d+')';
 const number=x=>x===null?'—':String(x);
 let all=[],matches=[],loadedAt=null;
 function table(host,columns,data){
  $(host).innerHTML=data.length?'<table><thead><tr>'+columns.map(c=>'<th>'+esc(c[1])+'</th>').join('')+'</tr></thead><tbody>'+data.map(r=>'<tr>'+columns.map(c=>'<td>'+esc(typeof c[0]==='function'?c[0](r):r[c[0]])+'</td>').join('')+'</tr>').join('')+'</tbody></table>':'<p class="muted dash-empty">No observations in the selected scope.</p>';
 }

 function renderAspectExplorer(rows){
  const aspect=$('dashAspectFilter'),previous=aspect.value,values=[...new Set(all.map(r=>r.aspect))].sort();
  if([...aspect.options].map(o=>o.value).join('|')!==['',...values].join('|')){aspect.replaceChildren(new Option('All aspects',''),...values.map(x=>new Option(x,x)));aspect.value=values.includes(previous)?previous:'';}
  const row=$('dashSliceRows').value,col=$('dashSliceCols').value;
  const t=A.crossTab(rows,row,col,aspect.value);
  $('dashSliceNote').textContent=t.total+' reviews · '+([row,col].some(x=>['official','internal'].includes(x))?'P2U only; P2P excluded.':'All selected targets.')+' Counts, not rates.';
  table('dashSliceTable',[['label',$('dashSliceRows').selectedOptions[0].textContent],...t.columns.map((c,i)=>[r=>r.values[i],c]),['total','Total']],[...t.rows,...(t.total?[{label:'Total',values:t.totals,total:t.total}]:[])]);
 }
 let scopedRows=[];
 const fmt=v=>v===null?'—':Number(v).toFixed(2);
 function renderServiceLab(rows){
  const id=$('labMeasure').value,d=A.measures[id],source=A.measureRows(rows,id),obs=A.observations(rows,id),s=A.describe(obs,id);
  const skipped=source.filter(r=>!r.conclusive).length,missing=source.filter(r=>r.conclusive&&!Number.isFinite(r[id])).length;
  $('labScope').textContent=d.label+' · '+d.unit+' · '+s.n+' valid conclusive measurements · '+skipped+' non-conclusive/unknown outcome excluded · '+missing+' missing/invalid measurement(s). '+(id==='trajectory'?'Minimum visibility during trajectory; 0% = fault under current recording convention.':id==='strike'?'100% = legal under current recording convention.':id==='angle'?'Legal ≤ 30°.':'Legal ≥ 16 cm.');
  const cards=[['Measured',s.n],['Legal',s.legal],['Fault',s.fault],['Fault share',percent(s.faultRate)],['Mean',fmt(s.mean)],['Median',fmt(s.median)],['Min',fmt(s.min)],['Max',fmt(s.max)],['Q1',fmt(s.q1)],['Q3',fmt(s.q3)],['Sample SD',fmt(s.sd)],['Mean signed legal margin',fmt(s.meanMargin)]];
  $('labKpis').innerHTML=cards.map(([k,v])=>'<div class="dash-kpi"><span>'+esc(k)+'</span><strong>'+esc(v)+'</strong></div>').join('');
  const bins=A.distribution(obs,id),max=Math.max(1,...bins.map(x=>x.n));
  $('labHistogram').innerHTML=bins.map(b=>'<div class="dash-aspect-row"><span>'+esc(b.label+' '+d.unit)+'</span><div class="lab-stack" title="Legal '+b.legal+'; fault '+b.fault+'"><i class="lab-legal" style="width:'+100*b.legal/max+'%"></i><i class="lab-fault" style="width:'+100*b.fault/max+'%"></i></div><b>'+b.n+'</b></div>').join('');
  table('labBins',[['label','Range ('+d.unit+')'],['n','n'],['legal','Legal'],['fault','Fault'],['successful','Successful'],['unsuccessful','Unsuccessful']],bins);
  const min=d.type===5?0:Math.min(0,s.min??0),maxV=d.type===5?100:Math.max(d.threshold*1.15,s.max??0,1),pos=v=>100*(v-min)/(maxV-min);
  $('labBoxplot').innerHTML=s.n?'<div class="lab-boxplot" role="img" aria-label="'+esc('Min '+fmt(s.min)+', Q1 '+fmt(s.q1)+', median '+fmt(s.median)+', Q3 '+fmt(s.q3)+', max '+fmt(s.max))+'"><span class="lab-threshold" style="left:'+pos(d.threshold)+'%"></span><span class="lab-whisker" style="left:'+pos(s.min)+'%;width:'+(pos(s.max)-pos(s.min))+'%"></span><span class="lab-quartile" style="left:'+pos(s.q1)+'%;width:'+(pos(s.q3)-pos(s.q1))+'%"></span><span class="lab-median" style="left:'+pos(s.median)+'%"></span><span class="lab-dot" style="left:'+pos(s.min)+'%"></span><span class="lab-dot" style="left:'+pos(s.max)+'%"></span></div><div class="row between muted"><small>'+fmt(min)+' '+d.unit+'</small><small>Reference '+d.threshold+' '+d.unit+'</small><small>'+fmt(maxV)+' '+d.unit+'</small></div>':'<p class="muted">No valid conclusive measurements.</p>';
  const dim=$('labGroup').value,groups=A.measureGroups(obs,id,dim);
  table('labGroups',[['label',$('labGroup').selectedOptions[0].textContent],['n','n'],['legal','Legal'],['fault','Fault'],[r=>percent(r.faultRate),'Fault share'],[r=>fmt(r.min),'Min'],[r=>fmt(r.q1),'Q1'],[r=>fmt(r.median),'Median'],[r=>fmt(r.q3),'Q3'],[r=>fmt(r.max),'Max'],[r=>fmt(r.mean),'Mean'],[r=>fmt(r.sd),'Sample SD'],[r=>fmt(r.meanMargin),'Mean margin'],['successful','Successful'],['unsuccessful','Unsuccessful']],groups);
  table('labObservations',[['day','Date'],['table','Table'],['challengerName','Challenger'],['subjectName','Subject player'],[r=>A.dimensions.official(r),'Calling official'],[r=>A.dimensions.target(r),'Target'],[r=>A.dimensions.discipline(r),'Discipline'],[r=>fmt(r.value),'Value ('+d.unit+')'],[r=>fmt(d.margin(r.value)),'Signed margin'],[r=>d.legal(r.value)?'Legal':'Fault','Measured class'],['outcome','Recorded outcome']],obs.slice().sort((a,b)=>a.value-b.value));
 }
 window.renderTTRResearch=rows=>{scopedRows=rows;renderAspectExplorer(rows);renderServiceLab(rows);};
 ['dashAspectFilter','dashSliceRows','dashSliceCols'].forEach(id=>$(id).addEventListener('change',()=>renderAspectExplorer(scopedRows)));
 ['labMeasure','labGroup'].forEach(id=>$(id).addEventListener('change',()=>renderServiceLab(scopedRows)));
 function render(){
  const filters={day:$('dashDay').value,table:$('dashTable').value,target:$('dashTarget').value},rows=A.filterRows(all,filters),m=A.metrics(rows);
  $('dashUpdated').textContent=loadedAt?'Supabase · Last successful refresh: '+loadedAt.toLocaleString('en-GB',{timeZone:'Asia/Shanghai',hourCycle:'h23'})+' (UTC+8)':'Supabase · Waiting for first successful load';
  const cards=[['Total challenges',m.total,'All recorded reviews'],['Service-related',percent(m.serviceRate),m.service+' / '+m.total+' reviews'],['U/AU decisions confirmed',percent(m.officialRate),m.officialRate.n+' / '+m.officialRate.d+' conclusive calls'],['P2P challenges successful',percent(m.p2pRate),m.p2pRate.n+' / '+m.p2pRate.d+' conclusive P2P'],['U/AU challenges',m.official,'Including inconclusive'],['P2P challenges',m.p2p,'Including inconclusive'],['Inconclusive',m.inconclusive,'Excluded from decision rates'],['Successful challenges',m.successful,'U/AU and P2P combined']];
  $('dashKpis').innerHTML=cards.map(([label,value,detail])=>'<div class="dash-kpi"><span>'+esc(label)+'</span><strong>'+esc(value)+'</strong><small>'+esc(detail)+'</small></div>').join('');
  const dateGroups=A.group(rows,r=>r.day||'Unknown date').sort((a,b)=>a.label.localeCompare(b.label));
  // Include scheduled dates with zero reviews, without representing them as completed matches.
  const dates=[...new Set(matches.filter(m=>(!filters.day||m.match_date===filters.day)&&(!filters.table||String(m.table_number)===filters.table)).map(m=>m.match_date))].sort();
  for(const d of dates)if(!dateGroups.some(g=>g.label===d))dateGroups.push({label:d,...A.metrics([])});
  dateGroups.sort((a,b)=>a.label.localeCompare(b.label));
  const columns=[['label','Date'],['total','Total'],['official','U/AU'],['p2p','P2P'],['inconclusive','Inconclusive'],[r=>rate(r.officialRate),'U/AU confirmed'],[r=>rate(r.p2pRate),'P2P successful']];
  table('dashDaily',columns,dateGroups);
  const aspects=A.group(rows,'aspect').sort((a,b)=>b.total-a.total||a.label.localeCompare(b.label));
  $('dashAspectBars').innerHTML=aspects.map(g=>'<div class="dash-aspect-row"><span>'+esc(g.label)+'</span><div class="dash-track"><i style="width:'+100*g.total/Math.max(1,m.total)+'%"></i></div><b>'+g.total+'</b></div>').join('');
  table('dashAspects',[['label','Challenge aspect'],['total','Total'],['officialConfirmed','U/AU confirmed'],['officialOverturned','U/AU overturned'],['p2pCorrect','P2P successful'],['p2pIncorrect','P2P unsuccessful'],['inconclusive','Inconclusive']],aspects);
  const officials=A.group(rows.filter(r=>r.challenge_target==='official'),r=>r.callerName||'Unknown calling official').sort((a,b)=>b.total-a.total||a.label.localeCompare(b.label));
  table('dashOfficials',[['label','Calling official'],['total','Challenges'],['officialConfirmed','Confirmed'],['officialOverturned','Overturned'],['inconclusive','Inconclusive'],[r=>rate(r.officialRate),'Confirmed / conclusive']],officials);
  const p2p=A.group(rows.filter(r=>r.challenge_target==='opponent'),'aspect').sort((a,b)=>b.total-a.total);
  table('dashP2P',[['label','Challenge aspect'],['total','P2P'],['p2pCorrect','Successful'],['p2pIncorrect','Unsuccessful'],['inconclusive','Inconclusive'],[r=>rate(r.p2pRate),'Success rate']],p2p);
  const measures=[{label:'Service toss angle (°)',values:rows.filter(r=>Number(r.challenge_type_id)===4&&r.conclusive&&r.angle!==null).map(r=>r.angle),fault:v=>v>30},{label:'Service toss height (cm)',values:rows.filter(r=>Number(r.challenge_type_id)===3&&r.conclusive&&r.height!==null).map(r=>r.height),fault:v=>v<16}].map(x=>({label:x.label,n:x.values.length,faults:x.values.filter(x.fault).length,min:x.values.length?Math.min(...x.values).toFixed(2):'—',max:x.values.length?Math.max(...x.values).toFixed(2):'—',mean:x.values.length?(x.values.reduce((s,v)=>s+v,0)/x.values.length).toFixed(2):'—'}));
  table('dashService',[['label','Measurement'],['n','Measured'],['faults','Beyond legal limit'],['min','Min'],['max','Max'],['mean','Mean']],measures);
  const players=A.group(rows,'challengerName').sort((a,b)=>b.total-a.total||a.label.localeCompare(b.label));
  table('dashPlayers',[['label','Challenger'],['total','Challenges'],['successful','Successful'],['unsuccessful','Unsuccessful'],['inconclusive','Inconclusive']],players);
  const recent=[...rows].sort((a,b)=>String(b.created_at).localeCompare(String(a.created_at))).slice(0,10);
  table('dashRecent',[['day','Date'],['table','Table'],[r=>[r.teamA,r.teamB].filter(Boolean).join(' / '),'Match'],['challengerName','Challenger'],['aspect','Aspect'],[r=>r.challenge_target==='opponent'?'P2P':r.calling_official||'Unknown','Caller'],['outcome','Outcome']],recent);
  window.renderTTRResearch(rows);
  const q=A.quality(rows),issues=q.reduce((s,x)=>s+x.count,0);
  $('dashQualityStatus').textContent=issues?issues+' flagged checks (may overlap)':'No issues detected by the current checks';
  $('dashQualityStatus').classList.toggle('error',issues>0);
  table('dashQuality',[['name','Validation check'],['count','Flagged records']],q);
 }
 window.renderTTRDashboard=(input)=>{all=A.normalizeReviews(input.reviews,input.matches,input.officials,input.players,input.types);matches=input.matches;loadedAt=input.loadedAt;const el=$('dashDay'),prior=el.value,days=[...new Set([...matches.map(m=>m.match_date),...all.map(r=>r.day)].filter(Boolean))].sort();if([...el.options].map(o=>o.value).join('|')!==['',...days].join('|')){el.replaceChildren(new Option('All dates',''),...days.map(d=>new Option(d,d)));el.value=days.includes(prior)?prior:'';}render();};
 ['dashDay','dashTable','dashTarget'].forEach(id=>$(id).addEventListener('change',render));
})();
