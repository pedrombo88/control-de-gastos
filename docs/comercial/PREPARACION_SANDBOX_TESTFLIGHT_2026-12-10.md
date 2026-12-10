# Budviva Premium — puesta en marcha Apple (10-12-2026)

## Estado real
- Grupo «Budviva Premium» creado por el titular en App Store Connect.
- Productos confirmados por captura: `com.budviva.app.premium.monthly` (1 mes) y `com.budviva.app.premium.yearly` (1 año). Ambos figuraban «En preparación para el envío».
- En la captura se mostraban en **niveles diferentes**: mensual nivel 1 y anual nivel 2. Como entregan la misma funcionalidad, Apple recomienda ubicarlos en **el mismo nivel**. Cambio manual pendiente en App Store Connect.
- Código SwiftUI incorporado con StoreKit 2, verificación de transacciones, restauración y pantalla de análisis histórico Premium en Ajustes. NO afirma que haya compras reales verificadas ni aprobación Apple.
- El contrato Paid Apps, la información fiscal/bancaria, los productos, los precios por región y las capturas de revisión deben revisarse en App Store Connect. No manipular datos del titular en GitHub.

## En App Store Connect (cuenta del titular)
1. **Budviva > Monetización > Suscripciones > Budviva Premium**: pulsar «Editar» y asignar ambos productos al **mismo nivel**.
2. En cada producto comprobar los IDs exactos anteriores y que la periodicidad sea correcta. Establecer precios por país; los precios mostrados a los usuarios los obtiene StoreKit, no son constantes locales.
3. Completar en el grupo el **nombre comercial** y las localizaciones exigidas, y en cada suscripción nombre y descripción que reflejen funcionalidades realmente disponibles. El primer valor Premium desarrollado es análisis histórico por meses y categorías, basado en datos locales.
4. Subir las **capturas para App Review** de la pantalla de compra real cuando la versión de iOS se haya compilado y probado. No presentar una captura de una pantalla ficticia.
5. Revisar **Negocio** y verificar que el Paid Apps Agreement esté **Activo**, los datos bancarios/fiscales estén aceptados y DSA/UE completada donde corresponda.
6. Antes de revisar en Apple, usar StoreKit/Sandbox en el iPhone y TestFlight para verificar compra, renovación, cancelación, restauración, cambio de móvil, conexión y ausencia de accesos Premium sin compra válida.
7. **Primera presentación** de este tipo de suscripción: Apple exige enviarla junto con una nueva versión de la app y su grupo de suscripción. Añadir a la misma propuesta la versión iOS y los dos productos (si ambos van a salir de inicio).
8. Solo entonces pulsar **Añadir para revisión** y completar el envío. Ni la IPA para AltStore ni el informe de compilación constituyen por sí mismos una carga firmada en App Store Connect.

## Verificaciones automáticas de 10 de diciembre de 2026
- Una ejecución completa anterior compiló, pero falló por tests de OCR de precios separados y dos pruebas UI que intentaban saltar el acceso con una opción de prueba obsoleta. El código de OCR y las pruebas UI están corregidos en commits posteriores; comprobar el nuevo resultado de GitHub Actions antes de declarar los fallos resueltos.
- Comprobaciones generales JavaScript del commit de corrección: correctas.
- Firma de distribución y TestFlight reales: **pendientes**.

## Fuentes Apple
- Niveles: https://developer.apple.com/help/app-store-connect/reference/in-app-purchases-and-subscriptions/auto-renewable-subscription-information/
- Primera presentación: https://developer.apple.com/help/app-store-connect/manage-submissions-to-app-review/submit-an-in-app-purchase
- Capturas para suscripción: https://developer.apple.com/documentation/appstoreconnectapi/subscription-app-store-review-screenshots
- StoreKit 2: https://developer.apple.com/documentation/storekit
