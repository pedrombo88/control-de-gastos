# Budviva — Contacto comercial e identificación legal
**Estado:** expediente en preparación, **no listo para App Store** · revisión: 6 de diciembre de 2026.

## Contacto ya configurado
- [x] Alias `soporte@budviva.com` creado en el dominio `budviva.com`.
- [x] Recepción del reenvío por Cloudflare confirmada por el titular el 7/11/2026.
- [x] Recepción de OTP tras cambios DNS confirmada por el titular.
- [x] Script de contacto incorporado en `site/support-contact.js`.
- [ ] Probar una respuesta **como `soporte@budviva.com`**. Cloudflare Email Routing es reenvío entrante: para responder con el dominio hay que configurar un servicio de salida autorizado e identidad verificada.
- [ ] Auditar MX, SPF, DKIM y DMARC en Cloudflare; no sustituir los registros de Resend de OTP.
- [ ] Probar un proceso real de respuesta a derechos de privacidad y atención a usuarios.

## Identificación en España y la UE
- [x] Apple Developer previsto como persona física (Individual).
- [x] Intención comercial: freemium y posible suscripción; pagos aún no activados.
- [ ] Nombre y apellidos de la persona responsable validados directamente en la cuenta Apple (no publicar documentos de identidad en GitHub).
- [ ] Dirección de contacto legal verificable. Estudiar una dirección profesional válida y distinguir requisitos españoles de los campos DSA de Apple.
- [ ] NIF y demás información del prestador exigible por la LSSI, con publicación limitada a lo estrictamente obligatorio tras revisión jurídica.
- [ ] Declarar condición de comerciante DSA en App Store Connect y verificar la dirección/apartado postal, teléfono y correo que Apple mostrará, si corresponde. Una cuenta Apple «Individual» no equivale a «no comerciante».
- [ ] Completar RGPD: responsable, bases de tratamiento, proveedores, transferencias, conservación, contacto para derechos y bajas efectivas.
- [ ] Revisar el alta censal/actividad (modelo 036) y las obligaciones fiscales y de Seguridad Social antes de cobrar.
- [ ] Revisión jurídica final del aviso legal y las condiciones Premium.
- [ ] Publicar aviso legal definitivo enlazado desde la web y la app solo después de cerrar todos los campos anteriores.

## Protección de datos personales en el proyecto
No pegar direcciones residenciales, DNI/NIF, documentación de Apple, credenciales ni el correo privado receptor de Cloudflare en archivos de GitHub. No marcar el aviso legal como definitivo hasta validar los datos reales. La web y la app siguen en beta.

## Fuentes oficiales
- Apple DSA: https://developer.apple.com/help/app-store-connect/manage-compliance-information/manage-european-union-digital-services-act-trader-requirements
- Ley 34/2002, art. 10: https://www.boe.es/eli/es/l/2002/07/11/34
- RGPD art. 13: https://eur-lex.europa.eu/legal-content/ES/TXT/?uri=CELEX%3A32016R0679
- Agencia Tributaria modelo 036: https://sede.agenciatributaria.gob.es/Sede/censos-nif-domicilio-fiscal/tramites-censales-relacionados-empresarios-profesionales-retenedores/preguntas-frecuentes-modelos-036-037.html
