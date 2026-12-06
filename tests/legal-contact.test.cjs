'use strict';
const {test}=require('node:test');
const assert=require('node:assert/strict');
const fs=require('node:fs');
const site=(name)=>fs.readFileSync('site/'+name,'utf8');
test('La web de soporte carga el canal privado que ya se ha configurado',()=>{
  const html=site('soporte.html');
  const js=site('support-contact.js');
  assert.match(html,/src="\.\/support-contact\.js"/);
  assert.match(html,/id="private-support-link"/);
  assert.match(js,/const verified=true;/);
  assert.match(js,/soporte@budviva\.com/);
  assert.doesNotMatch(html,/registro público de incidencias de GitHub/);
  assert.doesNotMatch(html,/href="\.\/compartidos\.html"/);
});
test('La ficha comercial continúa bloqueada hasta resolver la identidad legal',()=>{
  const meta=JSON.parse(fs.readFileSync('docs/APP_STORE_FICHA_ES_2026.json','utf8'));
  assert.equal(meta.availability,'DRAFT_NOT_PUBLISHED');
  const doc=fs.readFileSync('docs/legal/CONTACTO_Y_IDENTIFICACION_COMERCIAL.md','utf8');
  assert.match(doc,/\[ \] Dirección de contacto legal verificable/);
});
