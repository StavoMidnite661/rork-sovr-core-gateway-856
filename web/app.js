// ---------- Mock data (mirrors iOS, no RORK) ----------
const ACCOUNTS = [
  {id:'acc_cash_stripe', code:'1000.CASH.STRIPE', name:'Stripe Operating', kind:'asset', denomination:'USD', balanceMinor:4_287_412_00},
  {id:'acc_cash_bank', code:'1010.CASH.BANK', name:'FRB Settlement', kind:'asset', denomination:'USD', balanceMinor:12_904_220_00},
  {id:'acc_svt_treasury', code:'1100.SVT.TREASURY', name:'SVT Treasury', kind:'asset', denomination:'SVT', balanceMinor:8_421_000_00},
  {id:'acc_escrow_vendor', code:'1200.ESCROW.VENDOR', name:'Vendor Escrow Pool', kind:'escrow', denomination:'USD', balanceMinor:642_881_00},
  {id:'acc_private_credit', code:'1300.PC.OUTSTANDING', name:'Private Credit Issued', kind:'asset', denomination:'USD', balanceMinor:2_140_550_00},
  {id:'acc_liab_customer', code:'2000.LIAB.CUSTOMER', name:'Customer Float', kind:'liability', denomination:'USD', balanceMinor:4_120_330_00},
  {id:'acc_revenue_fees', code:'4000.REV.FEES', name:'Gateway Fees', kind:'revenue', denomination:'USD', balanceMinor:94_812_00},
  {id:'acc_equity', code:'3000.EQUITY', name:'Sovereign Equity', kind:'equity', denomination:'USD', balanceMinor:18_500_000_00},
];

const APPs = [
  {id:'app_unifiedpay', slug:'unifiedpay-hub', displayName:'UnifiedPay Hub', icon:'creditcard', tint:'#10E0A0', health:'healthy', activeSessions:1284, txnPerMin:42.3, lastHeartbeat: Date(), version:'2.4.1'},
  {id:'app_bridge', slug:'basalt-console', displayName:'Basalt Console', icon:'rectangle.stack', tint:'#E0B341', health:'healthy', activeSessions:24, txnPerMin:2.1, lastHeartbeat: Date(), version:'0.7.2'},
  {id:'app_vendor', slug:'vendor-oracle', displayName:'Vendor Oracle', icon:'antenna', tint:'#7360FE', health:'degraded', activeSessions:87, txnPerMin:6.4, lastHeartbeat: Date(), version:'1.2.0'},
  {id:'app_audit', slug:'audit-witness', displayName:'Audit Witness', icon:'checkmark.seal', tint:'#10E0A0', health:'healthy', activeSessions:4, txnPerMin:0.3, lastHeartbeat: Date(), version:'1.0.4'},
  {id:'app_treasury', slug:'treasury-ops', displayName:'Treasury Ops', icon:'building.columns', tint:'#FBA400', health:'healthy', activeSessions:9, txnPerMin:0.8, lastHeartbeat: Date(), version:'3.1.0'},
];

const CHAIN = Array.from({length:24}, (_,h)=> ({
  id:`blk_${h}`, height:h, hash:`hash_${h}`, prevHash:`prev_${h}`, txnCount:8+(h*2)%34, merkleRoot:`merkle_${h}`, sealedAt:new Date(Date.now()- (24-h)*300*1000), verified:true
}));

const TXNS = (()=> {
  const origins = ['unifiedpay-hub','basalt-console','vendor-oracle','audit-witness','treasury-ops'];
  const memos = ['Card capture','ACH credit','FedNow instant','SVT mint','Vendor payout','Treasury rebalance','Private credit draw','Escrow release','Refund','On-chain settle'];
  const rails = ['stripe','ach','fednow','onchain','internal','svt'];
  let arr=[];
  for(let i=0;i<14;i++){
    const rail = rails[Math.floor(Math.random()*rails.length)];
    const denom = rail==='svt' ? 'SVT' : rail==='onchain' ? 'USDC' : 'USD';
    const amount = 250+Math.random()*842000|0;
    const origin = origins[Math.floor(Math.random()*origins.length)];
    const memo = memos[Math.floor(Math.random()*memos.length)];
    const state = Math.random()<0.7 ? 'posted' : Math.random()<0.15 ? 'voided' : 'pending';
    arr.push({id:`txn_${i}`, hash:`hash_${i}`, prevHash:`prev_${i-1}`||'0'.repeat(64), state, rail, denom, amount, memo, origin, createdAt:new Date(), entries:[{id:uuid(),accountId:`acc_cash_${rail}`,accountCode:`1000.${rail}.STRIPE`,debitMinor:amount,creditMinor:0},{id:uuid(),accountId:`acc_liab_${rail}`,accountCode:`2000.${rail}.STRIPE`,debitMinor:0,creditMinor:amount}]});
  }
  return arr.sort((a,b)=>b.createdAt-a.createdAt);
})();

/* simple uuid */
function uuid(){
  return Math.random().toString(36).substr(2,9);
}

/* helpers */
function fmtMinor(minor, denom){
  const major = minor/100;
  return denom==='SVT' ? `Ƨ${major.toFixed(2)}` : denom==='USDC' ? `◈${major.toFixed(2)}` : `$${major.toFixed(2)}`;
}
function stateTint(s){
  switch(s){
    case 'posted': return '#10E0A0';
    case 'voided': return '#FE5663';
    case 'pending': return '#FBA400';
  }
}
function healthTint(h){
  switch(h){
    case 'healthy': return '#10E0A0';
    case 'degraded': return '#FBA400';
    case 'offline': return '#FE5663';
  }
}

/* render functions */
function renderHeader(){
  const connected = true; // mock
  const header = document.getElementById('header');
  header.innerHTML = `
    <div style="display:flex;align-items:center;">
      <div style="width:6px;height:6px;border-radius:50%;background:#10E0A0;box-shadow:0 0 6px rgba(16,224,160,0.6);margin-right:6px;"></div>
      <span style="font-size:10px;font-weight:bold;letter-spacing:1.6;color:#10E0A0;">GATEWAY LIVE</span>
      <span style="margin-left:auto;font-size:13px;font-weight:600;color:#fff;">${new Date().toLocaleTimeString()}</span>
      <span style="font-size:9px;color:rgba(255,255,255,0.38);">UTC</span>
    </div>
  `;
}
function renderKPIs(){
  const totalAssets = ACCOUNTS.filter(a=>a.kind==='asset' && a.denomination==='USD').reduce((s,a)=>s+a.balanceMinor,0);
  const totalSVT = ACCOUNTS.filter(a=>a.denomination==='SVT').reduce((s,a)=>s+a.balanceMinor,0);
  const postedToday = TXNS.filter(t=>t.state==='posted').length;
  const pending = TXNS.filter(t=>t.state==='pending').length;
  const grid = document.getElementById('kpi-grid');
  grid.innerHTML = `
    <div class="kpi-card"><div class="label">Total Assets</div><div class="value">${fmtMinor(totalAssets,'USD')}</div><div class="trend">+2.4% trend</div></div>
    <div class="kpi-card"><div class="label">Sovereign Value</div><div class="value">${fmtMinor(totalSVT,'SVT')}</div><div class="trend">+0.8% trend</div></div>
    <div class="kpi-card"><div class="label">Posted Today</div><div class="value">${postedToday}</div><div class="trend">+12.1% trend</div></div>
    <div class="kpi-card"><div class="label">Pending</div><div class="value">${pending}</div><div class="trend">${pending>4?'-3.2%':'1.1%'} trend</div></div>
  `;
}
function renderHealth(){
  const health = {ledgerOk:true, chainVerified:true, pendingTxns:TXNS.filter(t=>t.state==='pending').length, p99LatencyMs:18, nodesOnline:6, nodesTotal:6, lastSeal:new Date()};
  const container = document.getElementById('health-panel');
  container.innerHTML = `
    <div style="display:flex;justify-content:space-between;margin-bottom:0.5rem;">
      <span class="section-label">System Health</span>
      <span style="color:#10E0A0;">${health.chainVerified?'VERIFIED':'DRIFT'}</span>
    </div>
    <div style="display:grid;grid-template-columns:1fr 1fr;gap:0.5rem 1rem;">
      <div><span style="color:rgba(255,255,255,0.62);">Double-entry integrity</span><span style="color:#10E0A0;">${health.ledgerOk?'OK':'FAIL'}</span></div>
      <div><span style="color:rgba(255,255,255,0.62);">Hash chain</span><span>h=${CHAIN[0]?.height??0}</span></div>
      <div><span style="color:rgba(255,255,255,0.62);">p99 latency</span><span>${health.p99LatencyMs}ms</span></div>
      <div><span style="color:rgba(255,255,255,0.62);">Nodes</span><span>${health.nodesOnline}/${health.nodesTotal}</span></div>
    </div>
    <div style="margin-top:0.5rem;"><span style="color:rgba(255,255,255,0.62);">Last seal</span><span>2h ago</span></div>
  `;
}
function renderFeed(){
  const feed = document.getElementById('feed');
  feed.innerHTML = '<div class="section-label">Live Transaction Feed</div>';
  const recent = TXNS.slice(0,8);
  const table = document.createElement('table'); table.className='table';
  const headerRow = document.createElement('tr');
  ['Memo','Rail','Amount','Origin','State'].forEach(h=>{const th=document.createElement('th'); th.textContent=h; headerRow.appendChild(th); });
  table.appendChild(headerRow);
  recent.forEach(tx=>{const tr=document.createElement('tr');
    tr.innerHTML=`<td>${tx.memo}</td><td>${tx.rail}</td><td>${fmtMinor(tx.amount,tx.denomination)}</td><td>${tx.origin}</td><td style="color:${stateTint(tx.state)};">${tx.state}</td>`;
    table.appendChild(tr);});
  feed.appendChild(table);
}
function renderLedger(){
  const main = document.getElementById('main');
  main.innerHTML = `
    <div class="section-label">Ledger Accounts</div>
    <div class="card"><table class="table">
      <thead><tr><th>Account</th><th>Code</th><th>Kind</th><th>Balance</th></tr></thead>
      <tbody>
        ${ACCOUNTS.map(a=>`<tr><td>${a.name}</td><td>${a.code}</td><td style="color:${a.kind==='asset'?'#10E0A0':a.kind==='liability'?'#FE5663':a.kind==='equity'?'#E0B341':a.kind==='revenue'?'#3CE2F5':a.kind==='expense'?'#FBA400':'#7360FE'}">${a.kind}</td><td>${fmtMinor(a.balanceMinor,a.denomination)}</td></tr>`).join('')}
      </tbody>
    </table></div>
  `;
}
function renderChain(){
  const main = document.getElementById('main');
  main.innerHTML = `
    <div class="section-label">Hash Chain (Audit Trail)</div>
    <div class="card"><table class="table">
      <thead><tr><th>#</th><th>Hash</th><th>Verified</th></tr></thead>
      <tbody>
        ${CHAIN.map((b,i)=>`<tr><td>${b.height}</td><td>${b.hash.substring(0,8)}…</td><td style="color:${b.verified?'#10E0A0':'#FE5663'}">${b.verified?'Yes':'No'}</td></tr>`).join('')}
      </tbody>
    </table></div>
  `;
}
function renderTopology(){
  const main = document.getElementById('main');
  main.innerHTML = `
    <div class="section-label">Network Topology</div>
    <div class="card" style="display:grid;grid-template-columns:repeat(auto-fit,minmax(180px,1fr));gap:1rem;">
      ${Apps.map(a=>`
        <div style="background:var(--surface);border-radius:12px;padding:1rem;text-align:center;">
          <div style="width:48px;height:48px;margin:0 auto 0.5rem;border-radius:8;background:${a.tint};color:#000;font-weight:bold;font-size:1.2rem;line-height:48;">${a.icon[0]}</div>
          <div style="font-weight:600;margin-bottom:0.2rem;">${a.displayName}</div>
          <div style="font-size:0.8rem;color:rgba(255,255,255,0.62);">Sessions: ${a.activeSessions}</div>
          <div style="font-size:0.8rem;color:rgba(255,255,255,0.62);">tx/min: ${a.txnPerMin.toFixed(1)}</div>
          <div style="margin-top:0.3rem;">
            <span style="display:inline-block;padding:0.2rem 0.4rem;border-radius:10px;background:${a.tint}20;color:${a.tint};font-size:0.7rem;">${a.health}</span>
          </div>
          <div style="font-size:0.7rem;color:rgba(255,255,255,0.5);margin-top:0.3rem;">v${a.version}</div>
        </div>`).join('')}
    </div>
  `;
}
function renderSettings(){
  const main = document.getElementById('main');
  main.innerHTML = `
    <div class="section-label">Settings</div>
    <div class="card">
      <div style="margin-bottom:0.5rem;"><label style="display:block;margin-bottom0.2rem;">Gateway URL</label><input style="width:100%;padding:0.5rem;border-radius:6;border:1px solid var(--border);background:#00000033;color:#fff;" value="https://gateway.sovr.local/v1"></div>
      <div style="margin-bottom:0.5rem;"><label style="display:block;margin-bottom0.2rem;">WebSocket URL</label><input style="width:100%;padding:0.5rem;border-radius:6;border:1px solid var(--border);background:#00000033;color:#fff;" value="wss://gateway.sovr.local/v1/stream"></div>
      <button style="width:100%;padding:0.6rem;border:none;border-radius:8;background:#10E0A0;color:#000;font-weight:600;margin-top:0.5rem;">Refresh Data</button>
    </div>
    <div class="card" style="margin-top:1rem;">
      <div style="font-size:0.85rem;color:rgba(255,255,255,0.5);">SOVR Core Gateway v1.0.0</div>
    </div>
  `;
}

/* app init */
document.addEventListener('DOMContentLoaded',()=>{
  renderHeader();
  renderKPIs();
  renderHealth();
  renderFeed();

  const nav = document.getElementById('nav');
  const sections = ['kpi','health','feed','ledger','chain','topology','settings'];
  const buttons = document.querySelectorAll('#nav button');
  const render = id=>{sections.forEach(s=>document.getElementById(s).style.display='none');document.getElementById(id).style.display='block';};

  buttons.forEach(b=>b.addEventListener('click',()=>render(b.dataset.section)));
  // initial render
  render('kpi');

  // expose for debugging
  window.soVR = {ACCOUNTS,TXNS,CHAIN,Apps};
});