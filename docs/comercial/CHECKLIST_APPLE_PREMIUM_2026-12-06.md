# Budviva — Checklist de publicación Premium: exclusivamente requisitos de Apple

**Fecha de revisión:** 6 de diciembre de 2026  
**Criterio solicitado:** preparar Budviva con Premium desde el lanzamiento, siguiendo las exigencias de Apple Developer y App Store Connect. Este documento delimita **solo los trámites que exige Apple**; no determina ni sustituye obligaciones legales de otros organismos.

## Decisiones tomadas
- Apple Developer Program: **Individual (persona física)**.
- Modelo comercial: **descarga gratuita + Budviva Premium mediante suscripciones autorrenovables**.
- Tarifas preliminares para estudiar en App Store Connect: **2,99 €/mes**, **24,99 €/año**; el precio efectivo es el que configure Apple por territorio y muestre StoreKit.
- No se desactivan funcionalidades existentes de usuarios de prueba.
- **No hay productos de compra ni cobros operativos actualmente**; no anunciar disponibilidad Premium sin desarrollar y probar funciones reales.

## Apple exige para vender Premium (sin omitir pasos)
1. [ ] **Membresía activa** de Apple Developer Program como Individual y datos legales de titular verificados.
2. [ ] **App Store Connect > Business > Agreements:** aceptar el **Paid Apps Agreement**, que debe figurar **Active**.
3. [ ] **App Store Connect > Business > Tax Forms:** proporcionar la **información fiscal exigida por Apple**. Apple indica que todos los desarrolladores bajo el acuerdo de pago completan un formulario tributario estadounidense; para un desarrollador fuera de EE. UU. Apple determinará mediante preguntas si corresponde, por ejemplo, **W-8BEN**. **Apple no establece en esta guía que haya que subir un modelo 036 español**. Introducir los datos fiscales únicamente en App Store Connect.
4. [ ] **App Store Connect > Business > Bank Accounts:** añadir y verificar una cuenta bancaria cuyo titular coincida con la persona afiliada a Apple Developer; completar los datos exigidos.
5. [ ] **Comerciante DSA en UE:** confirmar el estatus aplicable. La finalidad lucrativa y las compras integradas son factores señalados expresamente por Apple. Si se declara **trader** como **Individual**, introducir **dirección o apartado postal, teléfono y correo electrónico**, verificar correo y teléfono y aportar documentos que acrediten la dirección. Apple indica que estos datos se muestran públicamente en la ficha europea. No copiar documentos ni domicilio personal a GitHub.
6. [ ] **Identificador comercial definitivo**: reservar Bundle ID propio; reemplazar `com.example.budviva` únicamente cuando esté confirmado y generar firma y distribución adecuadas. Este cambio puede afectar la continuidad de las instalaciones AltStore: hacer copia personal antes de migrar.
7. [ ] **Configurar suscripciones** en App Store Connect: grupo Premium y niveles mensual/anual; ID de producto, descripción, precio por país y capturas/revisión solicitadas. Completar la categoría impositiva de los productos digitales que solicite Apple.
8. [ ] **Implementar StoreKit 2**: obtener productos y precio real localizado; compras; validación y estado de suscripción; restauración; cancelación/gestión mediante enlaces de sistema; manejo de reembolsos, revocaciones, caducidad y periodos de gracia. Para funciones en la nube, validar derechos en el servidor sin confiar en una variable local.
9. [ ] **Ofrecer valor continuado y acceso desde los dispositivos compatibles del usuario**, obligación específica de Apple para suscripciones de renovación automática. Una suscripción no debe basarse en características inexistentes.
10. [ ] **Sandbox + TestFlight**: probar compra mensual/anual, restauración, renovación, expiración, reembolso, pago interrumpido, falta de red, cambio de usuario y cambio de iPhone. El acuerdo Paid Apps debe estar activo para pruebas de compra en Sandbox según Apple.
11. [ ] **Ficha App Store completa**: capturas reales, clasificación por edades, política de privacidad, declaración de datos recogidos, URL de soporte, condiciones de uso y condiciones de renovación. La política y condiciones deben estar accesibles desde app y ficha.
12. [ ] **App Review**: adjuntar primera compra integrada con una versión nueva de la app; especificar cómo comprobar todas las funciones Premium; enviar el paquete con firma de distribución, no la IPA sin firma de AltStore.

## Lo que Apple sí pide y lo que NO consta en su lista de App Store Connect

| Tema | Requisito Apple |
| --- | --- |
| Modelo 036 español | **No figura como documento que Apple solicite expresamente para configurar In-App Purchases** en su guía. |
| Formulario fiscal de Apple (incluido formulario de EE. UU. cuando corresponda) | **Sí, obligatorio según la cuenta y el acuerdo de aplicaciones de pago.** |
| Datos bancarios del titular | **Sí** para recibir ingresos. |
| Alta RETA/autónomos española | **No figura en los pasos de App Store Connect** revisados. |
| Identificación DSA para UE | **Sí**, declaración y verificación de datos de contacto de comerciante cuando corresponda. |
| Cobro Premium sin StoreKit | Enfoque estándar: **No**. Se exige compra integrada para desbloquear funciones digitales, salvo regímenes específicos permitidos. |
| No cumplir ninguna obligación fuera de Apple | **Apple no da una exención general** de la normativa local. Esta lista es exclusivamente operativa para App Store Connect. |

## Orden práctico de ejecución del proyecto

**Apple primero:** revisar cuenta activa, firma e identificador; preparar el bloque visual y técnico de StoreKit 2 con productos identificables, sin activar cargos reales hasta tener Apple Connect configurado; poner en verde datos de pago/Apple; completar fichas legales/revisión; TestFlight; envío de Premium y app a App Review.

**No cerrar como completo** ningún paso que necesite acceso a App Store Connect, documentación del titular o prueba real de compra mientras no exista evidencia.

## Fuentes de Apple (consultadas 6/12/2026)

- IAP — configuración: https://developer.apple.com/help/app-store-connect/configure-in-app-purchase-settings/overview-for-configuring-in-app-purchases/
- Información fiscal: https://developer.apple.com/help/app-store-connect/manage-tax-information/provide-tax-information
- Información bancaria: https://developer.apple.com/help/app-store-connect/manage-banking-information/enter-banking-information
- DSA UE: https://developer.apple.com/help/app-store-connect/manage-compliance-information/manage-european-union-digital-services-act-trader-requirements/
- Directrices de revisión, compras y suscripciones: https://developer.apple.com/app-store/review/guidelines/
- Suscripciones: https://developer.apple.com/app-store/subscriptions/
