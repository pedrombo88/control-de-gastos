# Budviva — expediente de identificación legal (BORRADOR, NO PUBLICAR)

**Fecha de revisión:** 2 de diciembre de 2026  
**Estado:** PENDIENTE DE VALIDACIÓN POR EL TITULAR Y REVISIÓN JURÍDICA.  
**Modelo de publicación elegido:** desarrollador persona física / «Individual» en Apple Developer.  
**Nombre comercial del producto:** Budviva.  
**Finalidad comercial declarada (2026-12-02):** el titular desea monetizar Budviva; se prepara un modelo freemium con suscripción prémium futura. **No se han activado cobros.**  
**Sitio público actual:** https://budviva-web.vercel.app/

> ESTE ARCHIVO ES UNA PLANTILLA, NO UN AVISO LEGAL FINAL. No contiene datos reales del titular y no debe usarse para afirmar conformidad legal. El repositorio es visible en Internet: NO introducir DNI/NIF, domicilio residencial, número de teléfono personal ni documentación de verificación sin analizar previamente la exposición pública. No crear un enlace público a un aviso incompleto como solución definitiva.

## 1. Identificación del responsable — campos por cerrar

| Campo | Tratamiento | Pendiente |
| --- | --- | --- |
| Nombre y dos apellidos legales | Visible en App Store como vendedor individual; en aviso legal cuando proceda | Confirmar grafía exacta con Apple Developer |
| NIF del titular | Art. 10.1.e LSSI cuando resulte aplicable | Confirmar formato y forma de publicación con asesoría |
| Domicilio/contacto legal | Art. 10.1.a LSSI cuando resulte aplicable | Decidir una dirección válida y verificable, sin divulgar la vivienda por defecto |
| Correo de privacidad y soporte | Debe funcionar y recibir solicitudes reales de usuarios | Verificar servicio de correo y pruebas de recepción/respuesta |
| Teléfono para DSA UE | Público en la ficha App Store si se declara comerciante | Seleccionar teléfono válido y realizar la verificación de Apple |
| Dirección o apartado postal Apple DSA | Público en App Store si comerciante individual | Apple admite P.O. Box verificable; confirmar separadamente si sirve para la LSSI española |
| Situación de comerciante DSA | Declaración independiente del tipo de cuenta Apple «Individual» | **Monetización prevista: condición de comerciante probable.** Realizar autoevaluación documentada antes del envío a App Store Connect. |
| Registro público / autorización / profesión regulada | Solo si resulta aplicable | Evaluar; no afirmar «No aplica» sin comprobar |
| Condiciones de precio | Aplicarán si el servicio ofrece suscripciones o compras integradas | **Decisión: monetizar.** Precios provisionales de estudio: 2,99 €/mes o 24,99 €/año; no comercializables hasta implementar StoreKit, condiciones, impuestos y pruebas. |
| Proveedores/encargados y transferencias | Política RGPD y contratos de encargado | Supabase, correo transaccional, hosting; verificar servicios reales, países, plazos y bases jurídicas |

### Contacto publicado en la beta

En la política y el soporte aparece **soporte@budviva.com**. El expediente `docs/CONFIGURAR_SOPORTE_PRIVADO.md` documenta que el titular confirmó la recepción del alias mediante Cloudflare Email Routing el 7 de noviembre de 2026 y que un código OTP siguió llegando tras los cambios de DNS. **No se ha confirmado aún una respuesta saliente como @budviva.com ni una auditoría DNS independiente**. Se mantiene la revisión de estos puntos antes de comercializar. No publicar el buzón privado de destino del reenvío.

## 2. Texto base para el AVISO LEGAL (NO PUBLICAR CON LOS MARCADORES)

**Aviso legal de Budviva**  
Última actualización: [FECHA DE APROBACIÓN]

**1. Identificación del prestador.** En cumplimiento de la normativa que resulte aplicable a la prestación del servicio, se facilita la siguiente información:

- Nombre comercial: **Budviva**.
- Titular y responsable de la prestación: **[NOMBRE Y APELLIDOS LEGALES]**, persona física.
- NIF: **[NIF, SI PROCEDE SEGÚN EL RÉGIMEN APLICABLE]**.
- Domicilio de contacto: **[DIRECCIÓN LEGAL VÁLIDA]**.
- Correo electrónico: **[CORREO OPERATIVO Y VERIFICADO]**.
- Otros medios de contacto exigibles: **[TELÉFONO / OTRO MEDIO SI PROCEDE]**.
- Inscripciones o autorizaciones pertinentes: **[SI CORRESPONDE]**.

**2. Objeto.** Budviva es una herramienta para organizar movimientos financieros personales, presupuestos y ahorro. Determinadas funciones opcionales, como Compartidos, utilizan cuentas y sistemas de almacenamiento remoto. Budviva no accede a cuentas bancarias ni ejecuta transferencias ni pagos entre usuarios.

**3. Condiciones de utilización.** El usuario es responsable de revisar los datos introducidos y las importaciones automáticas. Los importes reconocidos a partir de tickets, imágenes y documentos pueden contener errores y requieren validación previa. El servicio se ofrece conforme a las funciones y limitaciones descritas en la aplicación, sin perjuicio de los derechos irrenunciables de consumidores y usuarios cuando sean aplicables.

**4. Propiedad intelectual e industrial.** Los derechos sobre el nombre, marca, interfaz y materiales de Budviva corresponden a sus respectivos titulares. El uso del servicio no implica la cesión de derechos más allá de lo estrictamente necesario para utilizarlo. [VERIFICAR TITULARIDAD Y POSIBLES LICENCIAS DE TERCEROS].

**5. Privacidad.** El tratamiento de datos personales se describe en la Política de privacidad, con información sobre responsable, finalidades, bases jurídicas, destinatarios, conservación, transferencias y derechos. Se puede consultar desde la app y desde la web pública.

**6. Precios y contratación.** Se estudia un modelo freemium con una eventual suscripción de renovación automática «Budviva Premium». Antes de comercializarla será necesario informar del precio final y su periodicidad, funciones incluidas, procedimiento de compra, gestión y cancelación, y garantizar los derechos legales de los consumidores. [REVISAR Y APROBAR ANTES DE PUBLICAR; NO ANUNCIAR SUSCRIPCIONES QUE NO SE PUEDAN CONTRATAR].

**7. Legislación aplicable.** Se aplicará la normativa que corresponda sin perjuicio de las normas imperativas de protección del consumidor ni de los derechos reconocidos por la legislación de su residencia.

## 3. Actualización obligatoria de la política de privacidad

La política actualmente alojada en `site/privacidad.html` todavía reconoce que faltan identificación legal, bases jurídicas concretas, plazos, transferencias y vías de ejercicio de derechos. No puede marcarse como definitiva con solo reemplazar el nombre.

Revisar de manera separada:
1. Responsable y medio de contacto verificable (art. 13.1.a RGPD).
2. Finalidades y legitimación para autenticación, cuentas, Compartidos, copia/retención, soporte y registros.
3. Proveedores: proyecto Supabase de Budviva, prestador de OTP/correo, Vercel y demás servicios realmente utilizados; distinguir datos locales y remotos.
4. Tiempo de conservación por finalidad y copias, bloqueos y borrados de proveedores.
5. Posibles transferencias fuera del EEE, garantías y encargados del tratamiento.
6. Derechos (acceso, rectificación, supresión, limitación, oposición, portabilidad, reclamación ante AEPD) y procedimientos reales.
7. Validación de exigencias particulares por tratamiento de información financiera, privacidad por diseño y seguridad; nunca prometer garantías no verificadas.

## 4. Ficha pública de Apple en la UE — comerciante según DSA

Publicar en una cuenta **Individual** no equivale automáticamente a «no comerciante». Apple pide autoevaluar si se actúa con fines profesionales o comerciales. Según las instrucciones oficiales, si el titular de la app se declara comerciante individual, para su ficha pública debe proporcionar y verificar **dirección o apartado postal, teléfono y correo electrónico**, además de los datos exigidos por App Store Connect. La selección de un apartado postal para Apple no significa por sí sola que sustituya cualquier obligación distinta de domicilio bajo la LSSI española.

**NO introducir aquí datos de identidad personales para Apple.** Deben aportarse directamente en App Store Connect tras comprobar qué será público.

## 5. Publicación y seguridad

- La web en Vercel es pública; **no desplegar todavía este borrador como Aviso legal definitivo**.
- Cuando se verifiquen todos los campos, generar `site/aviso-legal.html` y añadir su enlace al pie de página y a los Ajustes de iOS, preservando la copia de privacidad incluida en la aplicación.
- Reemplazar la nota de la Política de privacidad que indica que falta identificar al responsable solo cuando se hayan cerrado el resto de obligaciones RGPD.
- Confirmar que el teléfono, correo y dirección elegidos pueden hacerse públicos.
- Mantener documentación de respaldo y acreditación de domicilio **fuera del repositorio**.
- Revisar obligaciones fiscales/alta de actividad según cómo se monetice: la membresía Apple Individual no constituye por sí misma asesoramiento tributario.

## 6. Referencias verificadas

- Ley 34/2002, art. 10 (BOE): https://www.boe.es/buscar/act.php?id=BOE-A-2002-13758
- Información del prestador (Gobierno de España): https://lssi.digital.gob.es/lssi/la-ley/aspectos-basicos/obligaciones-y-responsabilidades-de-los-prestadores
- RGPD, art. 13: https://eur-lex.europa.eu/legal-content/ES/TXT/?uri=CELEX%3A32016R0679
- AEPD, información por capas: https://www.aepd.es/derechos-y-deberes/conoce-tus-derechos/derecho-de-informacion
- Apple, DSA y comerciante individual: https://developer.apple.com/help/app-store-connect/manage-compliance-information/manage-european-union-digital-services-act-trader-requirements

### Decisión comercial 2 de diciembre de 2026

El titular quiere obtener ingresos con Budviva. Dada la finalidad lucrativa proyectada, debe prepararse la declaración de comerciante bajo la DSA de la UE, sin asumir que una cuenta Apple Developer «Individual» equivale a «no comerciante». Apple prevé mostrar dirección/apartado postal, teléfono y correo electrónico para comerciantes individuales y requiere su verificación. Esto es **independiente** de las exigencias de información de la LSSI española. Para suscripciones iOS se propone usar StoreKit y App Store Connect, con evaluación de inscripción al App Store Small Business Program. Revisar alta censal y posible alta en RETA antes de iniciar cobros regulares.

La propuesta de funciones y precios se documenta en `docs/comercial/MONETIZACION_BUDVIVA_PROPUESTA.md`. Ningún precio ni característica Premium debe figurar en la web como disponible hasta su implementación y aprobación. Ningún dato legal personal se ha publicado con este cambio.
