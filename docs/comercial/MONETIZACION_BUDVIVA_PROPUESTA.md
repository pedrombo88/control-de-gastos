# Budviva — Propuesta de monetización (BORRADOR, NO ACTIVA)

**Fecha:** 2026-12-02
**Titular previsto:** persona física (Apple Developer Individual)
**Decisión del titular:** monetizar la aplicación en el futuro.
**Estado:** propuesta de producto, precios orientativos y tareas; no existe facturación activa ni productos configurados en App Store Connect.

## Estrategia recomendada

**Freemium** con versión personal gratuita y suscripción opcional «Budviva Premium» cuando existan funciones de valor recurrente reales y probadas.

| Free (sin pago) | Premium (solo tras implementación, pruebas y revisión de Apple) |
| --- | --- |
| Registrar gastos e ingresos manualmente | Informes avanzados configurables, evolución y comparativas detalladas |
| Balance, presupuestos y objetivos de ahorro básicos | Análisis avanzado de hábitos y compras con agrupación automática verificable |
| Acceso a Compartidos básico tal como ya existe | Herramientas adicionales de grupos y balances que se desarrollen realmente |
| Importación de tickets y revisión manual de productos ya existente | Procesamiento enriquecido de tickets, mejor clasificación y automatizaciones aún por desarrollar |
| Copias de seguridad y control de datos locales | Sincronización cifrada entre dispositivos únicamente cuando esté implementada, auditada y respaldada |

**No retirar ni bloquear sin previo aviso las funciones gratuitas que ya utiliza el usuario.** No anunciar como Premium ninguna característica sin implementar. Evitar la publicidad inicialmente.

## Precios exploratorios

- Mensual: **2,99 €/mes**.
- Anual: **24,99 €/año**, equivalente a 2,08 €/mes (facturación anual; ahorro aproximado del 30,4 % respecto a doce meses mensuales).
- Precio definitivo, países, IVA mostrado, ofertas y disponibilidad: configurar mediante App Store Connect y verificar la información localizada devuelta por StoreKit; no codificar precios como texto fijo en la versión publicada.
- Analizar, según la evidencia de uso, un desbloqueo único (compra integrada no consumible) para funciones sin valor recurrente. Apple exige valor continuado para suscripciones con renovación automática.

## Integración técnica necesaria

1. Crear grupo de suscripción con variantes mensual/anual en App Store Connect y aceptar contratos de aplicaciones de pago.
2. Implementar **StoreKit 2**: obtener productos y precio localizado; comprar, verificar transacciones, restaurar compras y monitorizar renovaciones, expiraciones, reembolsos, revocaciones y período de gracia según proceda.
3. Un único derecho Premium compartido entre compras (no duplicar derechos ni cobrar dos veces). Asegurar acceso sin red cuando haya derecho local verificado válido; no depender exclusivamente de una bandera local manipulable.
4. Para prestaciones compartidas/servidor, diseñar validación segura de recibos/estado y notificaciones del servidor de Apple, y vinculación de derechos a la cuenta sin exponer claves privadas.
5. Pantalla de precios clara, frecuencia de renovación, condiciones, gestión/cancelación y recuperación de compras. Pruebas con StoreKit Testing y Sandbox/TestFlight.
6. No enviar a App Review una pantalla de compra falsa: solo habilitar los botones tras probar los productos reales.
7. Los planes premium de múltiples dispositivos o nube NO pueden lanzarse hasta completar seguridad, disponibilidad, privacidad, copias, recuperación de cuenta y pruebas con datos ficticios.

## Consideraciones Apple

- Funciones digitales de pago dentro de la app: usar compras integradas de Apple (StoreKit) como opción estándar. Las rutas alternativas autorizadas en algunos países tienen reglas y contratos específicos: no suponer que un enlace a Stripe en la UE está permitido sin el régimen aplicable.
- Evaluar inscripción en **App Store Small Business Program** para comisiones reducidas cuando se reúnan los requisitos y Apple apruebe la participación. No deducir ingresos netos sin comisiones, impuestos, reembolsos y costes de infraestructura.
- Para la UE, el hecho de perseguir monetización refuerza la probabilidad de actividad de **comerciante DSA**, aunque el registro Apple Developer siga siendo «Individual». Apple exige declaración y puede publicar dirección, teléfono y correo electrónico verificados. No publicar datos de contacto personales en repositorio público.

## Consideraciones España

- Antes de empezar a cobrar, revisar alta censal en Agencia Tributaria (modelo 036 y epígrafe adecuado), obligaciones de IRPF/IVA y facturación según la operativa y la condición del vendedor.
- Revisar alta RETA con gestoría teniendo en cuenta carácter **habitual, personal, directo y lucrativo**. El volumen bajo de ingresos por sí solo no demuestra exención.
- La normativa de servicios de la sociedad de la información (LSSI) requiere datos del prestador y canales de contacto cuando sea aplicable. Decidir qué dirección legal puede exponerse, distinguiendo verificación Apple DSA y requisitos españoles.
- Verificar contratos con terceros, política RGPD, protección de datos, resolución de solicitudes, servicio de correo operativo y permanencia de Supabase antes de cobrar por funciones remotas.

## Plan de ejecución en orden

**Fase A — Identidad/legal:** decidir condición comerciante UE, datos legalmente publicables, correo y contacto reales, documentación RGPD, fiscalidad y cuenta Apple Developer.

**Fase B — Producto Premium:** medir uso de funciones actuales; diseñar y desarrollar valor adicional; auditoría y prueba de compras, soporte y cancelación.

**Fase C — Piloto:** TestFlight con transacciones en Sandbox; validar restauración, cambio de móvil, gestión de cuenta y errores de red. Transparencia de precios y pruebas de ficha App Store.

**Fase D — Lanzamiento:** activar productos y cobros solo al superar requisitos anteriores. Publicar inicialmente gratis si el Premium aún no está listo.

## Referencias oficiales consultadas (2026-12-02)

- Apple App Review 3.1.1 y 3.1.2: https://developer.apple.com/app-store/review/guidelines/es/
- Apple business models: https://developer.apple.com/app-store/business-models/
- Apple StoreKit: https://developer.apple.com/documentation/storekit
- Apple membership & commission: https://developer.apple.com/programs/whats-included
- Apple UE DSA trader: https://developer.apple.com/help/app-store-connect/manage-compliance-information/manage-european-union-digital-services-act-trader-requirements
- AEAT altas censales: https://sede.agenciatributaria.gob.es/Sede/censos-nif-domicilio-fiscal/tramites-censales-relacionados-empresarios-profesionales-retenedores/cuando-darme-alta-censo-empresarios-retenedores/que-opciones-renuncias-puedo-realizar.html
- Seguridad Social definición de autónomo: https://www.seg-social.es/wps/portal/wss/internet/Trabajadores/Afiliacion/10548/32825/625?changeLanguage=es
- BOE LSSI artículo 10: https://www.boe.es/buscar/act.php?id=BOE-A-2002-13758
