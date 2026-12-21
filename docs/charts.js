// Small SVG chart helpers. No libraries, so the page works from a plain file.
const NS = "http://www.w3.org/2000/svg";
const tip = document.body.appendChild(Object.assign(document.createElement("div"), { id: "tip" }));

function svgEl(parent, name, attrs = {}, text) {
  const node = document.createElementNS(NS, name);
  for (const [key, value] of Object.entries(attrs)) node.setAttribute(key, value);
  if (text !== undefined) node.textContent = text;
  parent.appendChild(node);
  return node;
}

function showTip(event, text) {
  tip.textContent = text;
  tip.style.opacity = 1;
  const box = tip.getBoundingClientRect();
  tip.style.left = Math.max(4, Math.min(event.clientX + 14, innerWidth - box.width - 8)) + "px";
  tip.style.top = Math.max(4, event.clientY - box.height - 10) + "px";
}
const hideTip = () => { tip.style.opacity = 0; };

function niceMax(value) {
  if (value <= 0) return 1;
  const power = 10 ** Math.floor(Math.log10(value));
  return [1, 1.5, 2, 3, 4, 5, 6, 8, 10].map(step => step * power).find(step => step >= value * 0.999);
}

function table(target, columns, rows) {
  const t = document.createElement("table");
  const head = t.createTHead().insertRow();
  columns.forEach(c => { const th = document.createElement("th"); th.textContent = c.name; head.appendChild(th); });
  const body = t.createTBody();
  rows.forEach(r => { const tr = body.insertRow(); columns.forEach(c => { tr.insertCell().textContent = c.get(r); }); });
  target.replaceChildren(t);
}

// rows: [{name, value, detail, muted}]
function barChart(target, rows, format, max) {
  const width = target.clientWidth || 480, left = Math.min(190, width * 0.42), right = 58, step = 34;
  const top = max || Math.max(...rows.map(r => r.value));
  const svg = document.createElementNS(NS, "svg");
  svg.setAttribute("viewBox", `0 0 ${width} ${rows.length * step}`);
  svg.setAttribute("role", "img");
  svg.setAttribute("aria-label", rows.map(r => `${r.name}: ${format(r.value)}`).join("; "));
  rows.forEach((r, i) => {
    const y = i * step + 7, w = Math.max(1, (width - left - right) * r.value / top), k = Math.min(4, w);
    svgEl(svg, "text", { x: left - 10, y: y + 14, "text-anchor": "end", class: "name" }, r.name);
    svgEl(svg, "path", { d: `M${left} ${y}h${w - k}q${k} 0 ${k} ${k}v${20 - 2 * k}q0 ${k} ${-k} ${k}h${k - w}z`, fill: r.muted ? "var(--quiet)" : "var(--series-1)" });
    svgEl(svg, "text", { x: left + w + 7, y: y + 14, class: "value" }, format(r.value));
    const hit = svgEl(svg, "rect", { x: 0, y: i * step, width, height: step, fill: "transparent" });
    hit.addEventListener("pointermove", e => showTip(e, `${r.name}\n${r.detail || format(r.value)}`));
    hit.addEventListener("pointerleave", hideTip);
  });
  target.replaceChildren(svg);
}

// series: [{name, color, values, dashed}]; labels: one per point; missing values are null
function lineChart(target, labels, series, format, height = 240) {
  const width = target.clientWidth || 900, left = 52, right = 12, bottom = 26, top = 10;
  const max = niceMax(Math.max(...series.flatMap(s => s.values.filter(v => v !== null))));
  const x = i => left + (width - left - right) * (labels.length < 2 ? 0.5 : i / (labels.length - 1));
  const y = v => top + (height - top - bottom) * (1 - v / max);
  const svg = document.createElementNS(NS, "svg");
  svg.setAttribute("viewBox", `0 0 ${width} ${height}`);
  svg.setAttribute("role", "img");
  svg.setAttribute("aria-label", series.map(s => s.name).join(" and ") + ` from ${labels[0]} to ${labels.at(-1)}`);
  for (let i = 0; i <= 4; i++) {
    const v = max * i / 4;
    svgEl(svg, "line", { x1: left, x2: width - right, y1: y(v), y2: y(v), stroke: "var(--grid)" });
    svgEl(svg, "text", { x: left - 8, y: y(v) + 4, "text-anchor": "end" }, format(v));
  }
  const every = Math.ceil(labels.length / Math.max(2, Math.floor((width - left) / 85)));
  labels.forEach((label, i) => { if (i % every === 0) svgEl(svg, "text", { x: x(i), y: height - 6, "text-anchor": i ? "middle" : "start" }, label); });
  series.forEach(s => {
    let d = "", pen = false;
    s.values.forEach((v, i) => { if (v === null) { pen = false; return; } d += `${pen ? "L" : "M"}${x(i).toFixed(1)} ${y(v).toFixed(1)}`; pen = true; });
    svgEl(svg, "path", { d, fill: "none", stroke: s.color, "stroke-width": 2, "stroke-linejoin": "round", "stroke-linecap": "round", ...(s.dashed ? { "stroke-dasharray": "6 4" } : {}) });
  });
  const cross = svgEl(svg, "line", { y1: top, y2: height - bottom, stroke: "var(--muted)", opacity: 0 });
  const hit = svgEl(svg, "rect", { x: left, y: 0, width: width - left - right, height, fill: "transparent" });
  hit.addEventListener("pointermove", e => {
    const box = svg.getBoundingClientRect();
    const i = Math.max(0, Math.min(labels.length - 1, Math.round(((e.clientX - box.left) * width / box.width - left) / (width - left - right) * (labels.length - 1))));
    cross.setAttribute("x1", x(i)); cross.setAttribute("x2", x(i)); cross.setAttribute("opacity", 0.6);
    showTip(e, [labels[i], ...series.filter(s => s.values[i] !== null).map(s => `${s.name}: ${format(s.values[i])}`)].join("\n"));
  });
  hit.addEventListener("pointerleave", () => { hideTip(); cross.setAttribute("opacity", 0); });
  target.replaceChildren(svg);
}
