'use strict';
// TTR Analytics Observatory — shared operational metric definitions (v0.1).
(function(root){
 const key=x=>String(x??'');
 const serviceIds=new Set([3,4,5,6,7,10]);
 const pct=(n,d)=>d?100*n/d:null;
 const ratio=(n,d)=>d?{n,d,pct:pct(n,d)}:{n,d,pct:null};
 function normalizeReviews(reviews,matches,officials,players,types){
  const index=items=>new Map(items.map(x=>[key(x.id),x]));
  const m=index(matches),o=index(officials),p=index(players),t=index(types);
  return reviews.map(r=>{
   const match=m.get(key(r.match_id)),type=t.get(key(r.challenge_type_id)),target=r.challenge_target, outcome=r.outcome;
   const caller=target==='official'&&r.calling_official==='U'?o.get(key(r.umpire_id)):target==='official'&&r.calling_official==='AU'?o.get(key(r.assistant_umpire_id)):null;
   const knownTarget=['official','opponent'].includes(target),conclusive=['successful','unsuccessful'].includes(outcome);
   const measured=(v,min,max)=>v!==null&&v!==undefined&&v!==''&&Number.isFinite(Number(v))&&Number(v)>=min&&Number(v)<=max?Number(v):null;
   return {...r,day:match?.match_date||'',table:match?.table_number??null,scheduledTime:match?.scheduled_time||'',teamA:match?.team_a||'',teamB:match?.team_b||'',aspect:type?.label||'Unknown challenge type',service:type?.service_related??serviceIds.has(Number(r.challenge_type_id)),callerName:caller?.name||'',callerId:caller?.id??null,challengerName:p.get(key(r.challenger_id))?.name||'Unknown player',knownTarget,conclusive,expectedCategory:outcome==='inconclusive'?'Inconclusive':knownTarget&&conclusive?(target==='official'?(outcome==='successful'?'U/AU call NOT correct':'U/AU call correct'):(outcome==='successful'?'Challenging opponent correct':'Challenging opponent NOT correct')):null,angle:measured(r.measured_angle,0,180),height:measured(r.measured_height,0,Infinity)};
  });
 }
 function filterRows(rows,filters={}){
  return rows.filter(r=>(!filters.day||r.day===filters.day)&&(!filters.table||key(r.table)===key(filters.table))&&(!filters.target||r.challenge_target===filters.target));
 }
 function metrics(rows){
  const n=rows.length,official=rows.filter(r=>r.challenge_target==='official'),p2p=rows.filter(r=>r.challenge_target==='opponent');
  const of=official.filter(r=>r.conclusive),op=p2p.filter(r=>r.conclusive);
  return {total:n,official:official.length,p2p:p2p.length,unknownTarget:n-official.length-p2p.length,service:rows.filter(r=>r.service).length,successful:rows.filter(r=>r.outcome==='successful').length,unsuccessful:rows.filter(r=>r.outcome==='unsuccessful').length,inconclusive:rows.filter(r=>r.outcome==='inconclusive').length,officialConfirmed:of.filter(r=>r.outcome==='unsuccessful').length,officialOverturned:of.filter(r=>r.outcome==='successful').length,p2pCorrect:op.filter(r=>r.outcome==='successful').length,p2pIncorrect:op.filter(r=>r.outcome==='unsuccessful').length,officialRate:ratio(of.filter(r=>r.outcome==='unsuccessful').length,of.length),p2pRate:ratio(op.filter(r=>r.outcome==='successful').length,op.length),serviceRate:ratio(rows.filter(r=>r.service).length,n)};
 }
 function group(rows,field){
  const buckets=new Map();for(const r of rows){const k=typeof field==='function'?field(r):r[field];if(!buckets.has(k))buckets.set(k,[]);buckets.get(k).push(r);}
  return [...buckets].map(([label,rows])=>({label,rows,...metrics(rows)}));
 }
 function quality(rows){
  return [{name:'Missing match context',count:rows.filter(r=>!r.day||r.table===null).length},{name:'Unknown challenge target',count:rows.filter(r=>!r.knownTarget).length},{name:'Unknown outcome',count:rows.filter(r=>!r.conclusive&&r.outcome!=='inconclusive').length},{name:'Missing calling official (U/AU)',count:rows.filter(r=>r.challenge_target==='official'&&!r.callerId).length},{name:'Report category mismatch',count:rows.filter(r=>r.expectedCategory!==null&&r.expectedCategory!==r.report_category).length},{name:'Conclusive angle review without valid measurement',count:rows.filter(r=>Number(r.challenge_type_id)===4&&r.conclusive&&r.angle===null).length},{name:'Conclusive height review without valid measurement',count:rows.filter(r=>Number(r.challenge_type_id)===3&&r.conclusive&&r.height===null).length}];
 }
 root.TTRAnalytics={normalizeReviews,filterRows,metrics,group,quality};
})(typeof window!=='undefined'?window:globalThis);
