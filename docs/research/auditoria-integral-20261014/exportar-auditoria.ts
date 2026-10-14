import { resolve } from 'node:path';

const dir = import.meta.dir;
const read = async (name: string) => Bun.file(resolve(dir, name)).json();
const claims = await read('afirmaciones.json');
const refs = await read('referencias.json');

function csvValue(value: unknown): string {
	const raw = value == null ? '' : typeof value === 'object' ? JSON.stringify(value) : String(value);
	return `"${raw.replaceAll('"', '""')}"`;
}

async function exportCsv(name: string, rows: Record<string, unknown>[], columns: string[]) {
	const lines = [columns, ...rows.map(row => columns.map(column => row[column]))];
	await Bun.write(resolve(dir, name), '\uFEFF' + lines.map(row => row.map(csvValue).join(',')).join('\r\n') + '\r\n');
}

await exportCsv('afirmaciones.csv', claims, [
	'claim_id', 'block_id', 'unit_id', 'localizador', 'paginas_pdf_verificadas',
	'texto', 'aspecto_atomico', 'tipo', 'fuente', 'evidence_ids', 'hallazgo_ids', 'localizador_fuente', 'resultado',
	'confianza', 'problema', 'correccion', 'gravedad', 'alcance_verificacion', 'texto_actual_unidad'
]);
await exportCsv('referencias.csv', refs, [
	'reference_id', 'key', 'texto_actual', 'url_actual', 'tipo_publicacion',
	'estado', 'campos', 'localizador_original', 'evidencia_resumen', 'acceso_original',
	'citas_en_bloques', 'paginas_pdf_referencia_verificadas', 'confianza'
]);
console.log(JSON.stringify({ afirmaciones: claims.length, referencias: refs.length, exportaciones: ['afirmaciones.csv', 'referencias.csv'] }));

const coverage = await read('cobertura.json');
const findingsFile = Bun.file(resolve(dir, 'hallazgos.json'));
const findings = await findingsFile.exists() ? await findingsFile.json() : [];
const findingsArray = Array.isArray(findings) ? findings : findings.hallazgos || findings.findings || [];
const severityCounts = findingsArray.reduce((totals: Record<string, number>, finding: Record<string, unknown>) => {
	const key = String(finding.gravedad || 'sin clasificación');
	totals[key] = (totals[key] || 0) + 1;
	return totals;
}, {});
await exportCsv('hallazgos.csv', findingsArray, [
	'hallazgo_id', 'gravedad', 'categoria', 'localizador', 'antes', 'despues_propuesto',
	'explicacion', 'efecto_sobre_conclusion', 'evidencia', 'claim_ids', 'necesario_antes_publicar'
]);
const markdown = await Bun.file(resolve(dir, 'auditoria.md')).text();
const presentation: Record<string, Record<string, string>> = {};
for (const section of markdown.split(/(?=^### H\d{2} —)/m)) {
	const id = section.match(/^### (H\d{2}) —/m)?.[1];
	if (!id) continue;
	presentation[id] = {
		antes: section.match(/\*\*Actual:\*\* (.+)/)?.[1] || '',
		despues: section.match(/\*\*Propuesto:\*\* (.+)/)?.[1] || '',
		explicacion: section.match(/\*\*Propuesto:\*\* .+\n\n([\s\S]*?)\n\n\*\*Efecto:/)?.[1] || ''
	};
}
const json = JSON.stringify({ claims, refs, coverage, findings, presentation }).replaceAll('<', '\\u003c');
const html = `<!doctype html>
<html lang="es"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Auditoría del informe de ciberseguridad de Venezuela</title>
<style>
:root{color-scheme:light dark;--audit-fg:#18232e;--audit-muted:#596873;--audit-border:#cbd3d9;--audit-card:#f0f4f6;--audit-accent:#176082}
html,body{background:transparent;color:var(--foreground,var(--audit-fg));margin:0;font:15px/1.55 system-ui,sans-serif}
main{max-width:1040px;margin:0 auto}h1{font-size:24px;line-height:1.25;margin:0 0 12px}h2{font-size:19px;margin:0 0 8px}p{margin:0 0 12px}a{color:var(--accent,var(--audit-accent));overflow-wrap:anywhere}small,.muted{color:var(--muted-foreground,var(--audit-muted))}
.stats{display:grid;grid-template-columns:repeat(3,1fr);gap:12px;margin:16px 0}.stat{background:var(--card,var(--audit-card));border-radius:var(--radius,8px);padding:16px}.stat strong{display:block;font-size:25px;line-height:1.25}
.controls{display:flex;gap:8px;flex-wrap:wrap;margin:18px 0 12px}input,select,button{font:inherit;color:var(--foreground,var(--audit-fg));background:transparent;border:1px solid var(--border,var(--audit-border));border-radius:6px;padding:8px 10px}input{flex:1;min-width:160px}button{cursor:pointer}button[aria-pressed=true]{font-weight:700;border-color:var(--accent,var(--audit-accent))}
article{border-top:1px solid var(--border,var(--audit-border));padding:16px 0}.tags{display:flex;flex-wrap:wrap;gap:8px;font-size:12px;color:var(--muted-foreground,var(--audit-muted));margin-bottom:6px}.label{font-weight:700}.sentence{font-size:16px;margin-bottom:9px}.pair{display:grid;grid-template-columns:1fr 1fr;gap:16px;margin-top:10px}.pair>div{padding:16px;background:var(--card,var(--audit-card));border-radius:var(--radius,8px)}.pair p{margin:5px 0 0}.pagination{display:flex;align-items:center;gap:10px;margin:18px 0}.evidence{font-size:13px;margin-top:8px;overflow-wrap:anywhere}details{margin:8px 0}summary{cursor:pointer;color:var(--muted-foreground,var(--audit-muted))}pre{white-space:pre-wrap;overflow-wrap:anywhere;font:12px/1.5 ui-monospace,monospace}#results:empty{padding:20px 0}
@media(prefers-color-scheme:dark){:root{--audit-fg:#e0e7eb;--audit-muted:#a1afb8;--audit-border:#3f505b;--audit-card:#202d35;--audit-accent:#80c1df}}
@media(max-width:540px){.stats{grid-template-columns:1fr}.stat{display:flex;justify-content:space-between;align-items:center}.pair{grid-template-columns:1fr}h1{font-size:21px}}
</style></head><body><main>
<h1>Auditoría independiente · 14 de octubre de 2026</h1>
<p>Revisión documental del informe, con comparación de afirmaciones y fuentes. Cada resultado mantiene su alcance: correspondencia con una publicación, declaración atribuida, inferencia, recomendación o verificación parcial.</p>
<div class="stats"><div class="stat"><strong>${coverage.unidades_con_afirmaciones}/${coverage.unidades_originales}</strong><span>unidades del cuerpo cubiertas</span></div><div class="stat"><strong>${coverage.afirmaciones_cuerpo}</strong><span>afirmaciones del cuerpo examinadas</span></div><div class="stat"><strong>${coverage.referencias}</strong><span>referencias examinadas</span></div></div>
<p class="muted">El libro también incluye ${coverage.comprobaciones_bibliograficas} comprobaciones de campos bibliográficos. Cubrir una afirmación no equivale a certificarla como un hecho. Las fuentes del PNUD y la aclaratoria de Yummy mantienen límites de recuperación; las cifras agregadas de terceros conservan su atribución.</p>
<p><b>Dictamen:</b> ${findingsArray.length} hallazgos (${severityCounts.media || 0} de gravedad media y ${severityCounts.baja || 0} baja). No se identificaron errores críticos o altos que alteren la tesis. El informe requiere correcciones de precisión, método y referencias antes de publicar; la tesis sigue siendo parcial y condicional.</p>
<div class="controls" role="group" aria-label="Vista"><button data-view="findings" aria-pressed="true">Hallazgos y diff</button><button data-view="claims" aria-pressed="false">Afirmaciones</button><button data-view="refs" aria-pressed="false">Referencias</button></div>
<div class="controls"><input id="search" type="search" placeholder="Buscar texto, ID, fuente o bloque" aria-label="Buscar en la auditoría"><select id="status" aria-label="Filtrar por resultado"><option value="">Todos los resultados</option></select></div>
<p id="count" class="muted" aria-live="polite"></p><div id="results"></div><div class="pagination"><button id="prev">Anterior</button><span id="page"></span><button id="next">Siguiente</button></div>
<p class="muted">La versión original se conserva sin cambios. Consulta auditoria.md, cambios-propuestos.diff y los libros CSV/JSON para reproducir la revisión.</p>
</main><script type="application/json" id="audit-data">${json}</script>
<script>
const data=JSON.parse(document.getElementById('audit-data').textContent);let view='findings',page=0;const size=20;
const esc=x=>String(x??'').replace(/[&<>"']/g,c=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]));
const list=x=>Array.isArray(x)?x.join(', '):typeof x==='object'?JSON.stringify(x):String(x??'');
const result=x=>view==='claims'?x.resultado:view==='refs'?x.estado:(x.gravedad||x.severidad||'sin clasificación');
const titles={H01:'Fecha de publicación y citas del IESA',H02:'Fecha completa de la nota sobre startups',H03:'URLs de archivo consignadas',H04:'Alcance del cuestionario de URBE',H05:'Enlace al informe de ENISA',H06:'DOI y duplicación editorial de URBE',H07:'Recuperación indirecta de la aclaratoria de Yummy',H08:'Acceso parcial a la fuente del PNUD',H09:'Fecha editorial de las fichas del registro',H10:'Orden y agrupación de las citas APA',H11:'Número de artículo en la referencia de Heiding',H12:'Alcance del control de enlaces del PDF',H13:'Modalidad condicional de la tesis'};
function rows(){if(view==='claims')return data.claims;if(view==='refs')return data.refs;return Array.isArray(data.findings)?data.findings:(data.findings.hallazgos||data.findings.findings||[])}
function fillStatuses(){const el=document.getElementById('status');el.innerHTML='<option value="">Todos los resultados</option>'+[...new Set(rows().map(result))].sort().map(x=>'<option>'+esc(x)+'</option>').join('')}
function card(x){
 if(view==='claims')return '<article><div class="tags"><b>'+esc(x.claim_id)+'</b><span>'+esc(x.block_id)+' · '+esc(x.unit_id)+'</span><span>PDF: '+esc(list(x.paginas_pdf_verificadas)||'ubicación por bloque/JSON')+'</span></div><p class="sentence">'+esc(x.texto)+'</p><p><b>'+esc(x.resultado)+'</b> · '+esc(x.tipo)+'</p>'+(x.problema?'<p>'+esc(x.problema)+'</p>':'')+(x.correccion?'<p><span class="label">Propuesta:</span> '+esc(x.correccion)+'</p>':'')+'<div class="evidence">Fuentes: '+esc(list(x.fuente)||'juicio/método del informe')+' · '+esc(x.localizador_fuente)+'</div><details><summary>Unidad original y alcance</summary><p>'+esc(x.texto_actual_unidad)+'</p><small>'+esc(x.alcance_verificacion)+' · '+esc(x.tipo_localizacion_pdf)+'</small></details></article>';
 if(view==='refs'){const u=x.acceso_original?.url_recuperada||x.url_actual;return '<article><div class="tags"><b>'+esc(x.reference_id)+'</b><span>'+esc(x.key)+'</span><span>'+esc(x.estado)+'</span></div><p class="sentence">'+esc(x.texto_actual)+'</p><p>'+esc(x.evidencia_resumen)+'</p><p><a href="'+esc(u)+'" target="_blank" rel="noopener noreferrer">Fuente recuperada</a></p><details><summary>Campos bibliográficos y acceso</summary><pre>'+esc(JSON.stringify({campos:x.campos,acceso:x.acceso_original,localizador:x.localizador_original},null,2))+'</pre></details></article>'}
 const id=x.hallazgo_id||x.id||x.finding_id||'';const pretty=data.presentation?.[id]||{};const title=titles[id]||x.titulo||x.asunto||x.categoria||x.problema||x.descripcion||id;const before=pretty.antes||x.antes||x.texto_actual||x.original||'';const after=pretty.despues||x.despues_propuesto||x.despues||x.texto_propuesto||x.propuesta||x.correccion||'';
 const links=(x.evidencia||[]).filter(e=>e.url).map(e=>'<a href="'+esc(e.url)+'" target="_blank" rel="noopener noreferrer">'+esc(e.localizador||'Fuente original')+'</a>').join(' · ');
 return '<article><div class="tags"><b>'+esc(id)+'</b><span>'+esc(result(x))+'</span><span>'+esc(list(x.localizador||x.localizadores||x.bloques||x.block_id))+'</span><span>'+esc(x.necesario_antes_publicar?'Corrección antes de publicar':'Limitación o mejora explícita')+'</span></div><h2>'+esc(title)+'</h2>'+((before||after)?'<div class="pair"><div><b>Texto actual</b><p>'+esc(list(before))+'</p></div><div><b>Propuesta</b><p>'+esc(list(after))+'</p></div></div>':'')+'<p style="margin-top:12px">'+esc(pretty.explicacion||x.explicacion)+'</p>'+(links?'<p class="evidence">'+links+'</p>':'')+'<details><summary>Localizadores y efecto sobre la conclusión</summary><pre>'+esc(JSON.stringify(x,null,2))+'</pre></details></article>';
}
function render(){const q=document.getElementById('search').value.toLocaleLowerCase('es'),s=document.getElementById('status').value;const filtered=rows().filter(x=>(!s||result(x)===s)&&(!q||JSON.stringify(x).toLocaleLowerCase('es').includes(q)));const max=Math.max(1,Math.ceil(filtered.length/size));page=Math.max(0,Math.min(page,max-1));document.getElementById('results').innerHTML=filtered.slice(page*size,(page+1)*size).map(card).join('')||'<p>No hay resultados para este filtro.</p>';document.getElementById('count').textContent=filtered.length+' registros en esta vista';document.getElementById('page').textContent='Página '+(page+1)+' de '+max;document.getElementById('prev').disabled=page===0;document.getElementById('next').disabled=page===max-1}
document.querySelectorAll('[data-view]').forEach(b=>b.onclick=()=>{view=b.dataset.view;page=0;document.querySelectorAll('[data-view]').forEach(t=>t.setAttribute('aria-pressed',String(t===b)));fillStatuses();render()});document.getElementById('search').oninput=()=>{page=0;render()};document.getElementById('status').onchange=()=>{page=0;render()};document.getElementById('prev').onclick=()=>{page--;render()};document.getElementById('next').onclick=()=>{page++;render()};fillStatuses();render();console.log('Audit reader loaded:',data.claims.length,'claims,',data.refs.length,'references,',rows().length,'findings');
</script></body></html>`;
await Bun.write(resolve(dir, 'lector-auditoria.html'), html);
console.log(JSON.stringify({ lectorHtmlBytes: Buffer.byteLength(html) }));
const compactJson = JSON.stringify({ claims: [], refs: [], coverage, findings, presentation }).replaceAll('<', '\\u003c');
const compactHtml = html.replace(json, compactJson)
	.replace(/<div class="controls" role="group" aria-label="Vista">.*?<\/div>/, '')
	.replace('Cada resultado mantiene su alcance:', 'El dictamen y los 13 hallazgos se presentan abajo. Los libros completos de afirmaciones y referencias acompañan la entrega. Cada resultado mantiene su alcance:');
await Bun.write(resolve(dir, 'resumen-auditoria.html'), compactHtml);
