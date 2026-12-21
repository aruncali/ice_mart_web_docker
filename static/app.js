const $ = s => document.querySelector(s);
const state = {q:"", flavour:"", city:"", max_price:"", veg:"", sort:"relevance"};
let current = null, timer;

async function loadChips() {
  const f = await (await fetch("/api/filters")).json();
  const chips = [{k:"max_price",v:"40",l:"Below ₹40"},{k:"veg",v:"1",l:"Veg only"},
    ...f.flavours.map(x=>({k:"flavour",v:x,l:x})), ...f.cities.map(x=>({k:"city",v:x,l:x}))];
  $("#chips").innerHTML = chips.map(c=>`<button class="chip" data-k="${c.k}" data-v="${c.v}">${c.l}</button>`).join("");
  $("#chips").onclick = e => {
    const b = e.target.closest(".chip"); if (!b) return;
    const {k,v} = b.dataset, on = state[k] === v;
    document.querySelectorAll(`.chip[data-k="${k}"]`).forEach(x=>x.classList.remove("on"));
    state[k] = on ? "" : v; if (!on) b.classList.add("on");
    load();
  };
}

async function load() {
  const p = new URLSearchParams(Object.entries(state).filter(([,v])=>v));
  const d = await (await fetch("/api/products?" + p)).json();
  $("#count").textContent = `${d.count} products available`;
  $("#empty").hidden = d.count > 0;
  $("#grid").innerHTML = d.items.map(card).join("");
}

const esc = s => String(s).replace(/[&<>"]/g, c=>({"&":"&amp;","<":"&lt;",">":"&gt;",'"':"&quot;"}[c]));
function card(p) {
  return `<article class="card">
    <div class="img" style="background:${esc(p.color)}"><span class="veg ${p.veg?"":"nv"}"></span>${p.emoji}</div>
    <div class="body"><h3>${esc(p.name)}</h3>
      <div class="price">₹ ${p.price.toLocaleString("en-IN")}<small>/${esc(p.unit)}</small></div>
      <div class="btns"><button class="btn" onclick="openModal(${p.id},'${esc(p.name).replace(/'/g,"")}')">Contact Supplier</button>
        <a class="call" href="tel:${esc(p.phone)}">Call</a></div>
      <div class="specs"><div><span>Flavour</span>${esc(p.flavour)}</div><div><span>Form</span>${esc(p.form)}</div>
        <div><span>Pack Size</span>${esc(p.pack_size)}</div><div><span>Type</span>${p.veg?"Veg":"Non-Veg"}</div></div></div>
    <div class="sup"><b>${esc(p.supplier)}</b><i>${esc(p.city)}, ${esc(p.state)}</i></div></article>`;
}

function openModal(id, name) {
  current = id; $("#mProduct").textContent = name; $("#mMsg").textContent = ""; $("#modal").hidden = false;
}
$("#cancel").onclick = () => $("#modal").hidden = true;
$("#form").onsubmit = async e => {
  e.preventDefault();
  const body = {...Object.fromEntries(new FormData(e.target)), product_id: current};
  const r = await fetch("/api/enquiry", {method:"POST", headers:{"Content-Type":"application/json"}, body:JSON.stringify(body)});
  const d = await r.json();
  $("#mMsg").style.color = r.ok ? "green" : "#b3261e";
  $("#mMsg").textContent = r.ok ? "Enquiry sent! The supplier will contact you." : d.error;
  if (r.ok) { e.target.reset(); setTimeout(()=>$("#modal").hidden = true, 1500); }
};
$("#q").oninput = e => { clearTimeout(timer); timer = setTimeout(()=>{state.q = e.target.value; load();}, 300); };
$("#sort").onchange = e => { state.sort = e.target.value; load(); };
$("#gridBtn").onclick = () => setView(false); $("#listBtn").onclick = () => setView(true);
function setView(list) {
  $("#grid").classList.toggle("list", list);
  $("#listBtn").classList.toggle("active", list); $("#gridBtn").classList.toggle("active", !list);
}
loadChips(); load();
