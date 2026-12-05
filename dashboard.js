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
  const q=A.quality(rows),issues=q.reduce((s,x)=>s+x.count,0);
  $('dashQualityStatus').textContent=issues?issues+' flagged checks (may overlap)':'No issues detected by the current checks';
  $('dashQualityStatus').classList.toggle('error',issues>0);
  table('dashQuality',[['name','Validation check'],['count','Flagged records']],q);
 }
 window.renderTTRDashboard=(input)=>{all=A.normalizeReviews(input.reviews,input.matches,input.officials,input.players,input.types);matches=input.matches;loadedAt=input.loadedAt;const el=$('dashDay'),prior=el.value,days=[...new Set([...matches.map(m=>m.match_date),...all.map(r=>r.day)].filter(Boolean))].sort();if([...el.options].map(o=>o.value).join('|')!==['',...days].join('|')){el.replaceChildren(new Option('All dates',''),...days.map(d=>new Option(d,d)));el.value=days.includes(prior)?prior:'';}render();};
 ['dashDay','dashTable','dashTarget'].forEach(id=>$(id).addEventListener('change',render));
})();
