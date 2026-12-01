import SwiftUI
import WebKit

/// Dirección pública de la web informativa de Budviva.
/// La política también se incluye de forma local para consultarla sin conexión.
enum BudvivaPublicWebsite {
    static let base = URL(string:"https://budviva-web.vercel.app")!
    static let privacy = base.appendingPathComponent("privacidad.html")
    static let support = base.appendingPathComponent("soporte.html")
    static let dataRights = base.appendingPathComponent("datos-y-privacidad.html")
}

struct BudvivaPrivacyScreen: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        LocalPrivacyHTML()
            .navigationTitle("Política de privacidad")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement:.topBarTrailing) {
                    Button("Cerrar") { dismiss() }
                }
            }
    }
}

private struct LocalPrivacyHTML: UIViewRepresentable {
    func makeUIView(context:Context) -> WKWebView {
        let view=WKWebView(frame:.zero)
        view.isOpaque=false
        view.backgroundColor=UIColor.systemBackground
        view.scrollView.backgroundColor=UIColor.systemBackground
        // No se envían datos del usuario al mostrar la política.
        view.loadHTMLString(Self.document,baseURL:BudvivaPublicWebsite.base)
        return view
    }

    func updateUIView(_ uiView:WKWebView,context:Context) {}

    private static let document = #"""
<!doctype html>
<html lang="es"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1,viewport-fit=cover"><meta name="theme-color" content="#12263a"><meta name="robots" content="index,follow"><meta name="description" content="Privacidad y tratamiento de datos en la aplicación Budviva"><title>Política de privacidad · Budviva</title><link rel="icon" type="image/svg+xml" href="./brand-approved.png"><style>:root{color-scheme:light}*{box-sizing:border-box}body{margin:0;background:#f4f7fb;color:#18324b;font:15px/1.65 -apple-system,BlinkMacSystemFont,"Segoe UI",sans-serif}header{background:#12263a;color:#fff;padding:24px 18px}header div,main,footer{max-width:760px;margin:0 auto}header b{font-size:23px;letter-spacing:-.6px}header small{display:block;color:#b9d5e5;font-size:12px}main{padding:34px 18px 46px}h1{font-size:31px;line-height:1.16;letter-spacing:-1px;margin:0 0 13px}h2{font-size:19px;margin:30px 0 10px;line-height:1.3;color:#163651}p,li{color:#40576b}p{margin:10px 0}ul{padding-left:22px}li{margin-bottom:7px}a{color:#1473bf}a:focus-visible{outline:3px solid #199d90;outline-offset:4px}main article{background:#fff;border:1px solid #e0e8ef;box-shadow:0 8px 28px rgba(20,50,90,.045);border-radius:20px;padding:26px 27px} .intro{font-size:17px;color:#40576b}.note{border-radius:12px;background:#edf5f8;padding:14px 16px;font-size:13px}footer{padding:0 18px 40px;color:#718292;font-size:12px}.back{display:inline-block;text-decoration:none;color:#d4f0ff;font-weight:700;margin-top:6px}@media(max-width:450px){main{padding:15px 11px 32px}main article{padding:22px 16px}h1{font-size:27px}}</style></head><body><header><div><b>budviva</b><small>Tu dinero, más claro</small></div></header><main><article>
<h1>Política de privacidad</h1>
<p class="intro">Budviva es una herramienta de gestión de finanzas personales en fase beta. La gestión personal es local; la función opcional Compartidos emplea cuentas de usuario y una base de datos independiente para los gastos que decides compartir.</p>
<p class="note"><strong>Resumen:</strong> los movimientos personales, objetivos, presupuestos, tickets y desgloses permanecen en tu dispositivo. Solo los gastos que confirmas expresamente en Compartidos y los datos necesarios de la cuenta se transmiten al servicio de sincronización Supabase. La otra persona vinculada puede consultar los gastos comunes de vuestro grupo de Compartidos.</p>
<h2>1. Qué información utilizas en Budviva</h2>
<p>Puedes introducir fechas, conceptos, importes, categorías, presupuestos, reglas recurrentes, objetivos de ahorro y aportaciones. También puedes seleccionar fotografías de tickets, imágenes, archivos PDF, texto y CSV para extraer datos y revisar los movimientos sugeridos.</p>
<h2>2. Dónde se guardan los datos</h2>
<p>Los datos financieros personales se guardan en el almacenamiento local del navegador (localStorage) y no se sincronizan automáticamente entre dispositivos. Las credenciales temporales de Compartidos se guardan localmente para mantener la sesión; evita abrirlo en un dispositivo ajeno.</p>
<p><strong>Compartidos (opcional):</strong> si creas una cuenta, Supabase Auth procesa tu correo electrónico para autenticarte. Los nombres visibles de los participantes, las asociaciones a un grupo de Compartidos, los códigos de invitación protegidos mediante hash, los conceptos, importes, fechas y reparto de los gastos comunes y las compensaciones se almacenan en un proyecto Supabase independiente con región Europa (Irlanda). El segundo participante ve los gastos comunes y las compensaciones confirmadas y pendientes, no el resto de tu información privada.</p>
<p>Compartir un movimiento personal prepara una copia del concepto, fecha e importe para que la revises; solo se sube al confirmar el formulario. No se envían automáticamente fotos de tickets, extractos, ingresos, presupuestos ni el resto del historial personal.</p>
<p>La versión actual puede conservar fotografías, PDF, CSV y otros originales importados o adjuntados manualmente en el almacenamiento IndexedDB de este mismo dispositivo, asociados a movimientos que confirmes. El almacenamiento depende de las cuotas y del espacio disponible en Safari. Si falla, la app solicita una decisión expresa antes de guardar únicamente los movimientos.</p>
<h2>3. Tratamiento de tickets y extractos</h2>
<p>El reconocimiento OCR y la lectura de PDF se ejecutan en el navegador. Las bibliotecas Tesseract.js, los archivos del modelo de español y PDF.js se distribuyen desde el mismo origen de Budviva mediante GitHub Pages. Su descarga inicial y posterior actualización genera solicitudes al proveedor de alojamiento GitHub Pages, no a servicios CDN de terceros. No está implementada una función de envío deliberado de tus tickets o extractos a un servidor propio de Budviva.</p>
<p>La extracción de datos puede contener errores. La aplicación exige revisar las operaciones antes de guardarlas. No conectes tus credenciales bancarias: Budviva no solicita acceso a cuentas bancarias.</p>
<h2>4. Copias de seguridad y exportaciones</h2>
<p>Desde Ajustes puedes descargar una copia completa JSON con los registros y originales guardados, una copia opcional cifrada con contraseña mediante AES-256-GCM, y exportar los movimientos a CSV. Los JSON sin cifrar y CSV pueden incluir información financiera sensible. Las copias cifradas usan una contraseña que Budviva no recupera ni almacena: si la pierdes, perderás el acceso a esa copia. Guarda tus archivos y contraseñas de forma segura. Evita compartirlos sin necesidad.</p>
<h2>5. Alojamiento y terceros</h2>
<p>La web se publica mediante GitHub Pages, que puede tratar datos técnicos de conexión. La función opcional Compartidos utiliza Supabase como proveedor de autenticación y almacenamiento de los gastos compartidos, comunicándose por HTTPS. El proyecto dedicado a Budviva está alojado en la región europea eu-west-1. Los correos de verificación, acceso y baja de cuenta se envían a través de Supabase Auth con el proveedor SMTP Resend y el dominio budviva.com. El envío puede implicar datos técnicos necesarios para la entrega y registros de seguridad gestionados por estos proveedores. La información financiera personal de la PWA no se envía deliberadamente a Resend.</p>
<h2>6. Conservación, control y eliminación</h2>
<p>Puedes editar y borrar movimientos individuales, eliminar objetivos y aportaciones y utilizar <strong>Ajustes → Borrar datos financieros</strong> para eliminar los registros personales y documentos originales almacenados en este dispositivo. Esta acción <strong>no borra los datos de Compartidos almacenados en Supabase</strong>. Las copias de seguridad que hayas descargado, los archivos que hayas compartido y los registros técnicos de proveedores externos no se eliminan al borrar los datos locales.</p>
<p>En <a href="https://budviva-web.vercel.app/soporte.html">Compartidos</a> puedes exportar el historial, comprobar sin borrar datos si tu cuenta tiene referencias compartidas y gestionar el cierre del grupo. Si el grupo no tiene movimientos, puedes salir de él individualmente. Si existen gastos o compensaciones, el cierre requiere la aprobación de las dos personas cuando ambas siguen vinculadas; esta operación elimina definitivamente el historial compartido del grupo.</p>
<p>Una vez desvinculada tu cuenta de Compartidos y sin referencias financieras pendientes, puedes solicitar la <strong>eliminación definitiva de tu cuenta de acceso</strong> desde la pantalla de Compartidos sin grupo. Se exige confirmar expresamente la operación y verificar tu identidad mediante tu contraseña actual o mediante un código de un solo uso enviado al correo de la cuenta. El envío del código utiliza Supabase Auth y Resend. La eliminación de la cuenta no borra los registros personales guardados localmente en tu navegador; para eliminarlos, utiliza también Ajustes → Borrar datos financieros. El recorrido de baja por OTP se ha probado con una cuenta de ensayo y el cierre de Compartidos con doble autorización; las pruebas no sustituyen la validación jurídica previa al lanzamiento.</p>
<p>También puedes borrar los datos de este sitio desde los ajustes de Safari, pero haz una copia de seguridad antes si quieres conservarlos. La preferencia del tema puede permanecer en el navegador.</p>
<h2>7. Seguridad y limitaciones</h2>
<p>Se utiliza HTTPS en la web y las comunicaciones con Supabase. Las tablas de Compartidos tienen habilitada la seguridad por fila (RLS), con acceso limitado a los miembros autorizados de Compartidos. El almacenamiento local del navegador no sustituye al almacenamiento cifrado de una aplicación bancaria y tampoco protege frente a todos los riesgos de un dispositivo compartido o comprometido. No introduzcas contraseñas bancarias ni otros secretos. La autenticación por correo y la baja mediante OTP se han probado con datos de ensayo. Continúan pendientes las pruebas de distintos dispositivos y proveedores de correo, la revisión de conservación de datos y los controles de distribución comercial.</p>
<h2>8. Base jurídica, conservación y ejercicio de derechos</h2>
<p>El correo electrónico se utiliza para verificar la identidad y gestionar el acceso opcional a Compartidos. Los datos de los gastos comunes se tratan para proporcionar la función elegida por las dos personas. El fundamento jurídico concreto de cada operación, los plazos de conservación y las condiciones contractuales con los proveedores deben documentarse y validarse antes del lanzamiento comercial; este texto de beta no debe presentarse como una política RGPD definitiva.</p>
<p>Los movimientos personales y documentos locales se conservan hasta que los eliminas, borras el almacenamiento del sitio o el dispositivo los retira según sus políticas. Los registros de Compartidos se eliminan mediante el cierre conjunto del grupo; la cuenta de acceso se puede eliminar después por separado. Los proveedores pueden conservar registros técnicos o copias temporales conforme a sus políticas y obligaciones, que deben precisarse en la política comercial definitiva.</p>
<p>Consulta el <a href="https://budviva-web.vercel.app/datos-y-privacidad.html">centro de control de tus datos</a> para exportar información y acceder a las opciones de borrado. Antes de comercializar, Budviva debe identificar legalmente al responsable y documentar los procedimientos para solicitudes de acceso, rectificación, supresión, portabilidad y otros derechos aplicables, aunque el contacto por correo ya está disponible. También deben indicarse las garantías sobre transferencias internacionales, si existen, y el derecho a reclamar ante la <a href="https://www.aepd.es/" rel="noopener" target="_blank">Agencia Española de Protección de Datos</a>.</p>
<h2>9. Contacto y cambios</h2>
<p>Para consultas generales y ayuda técnica, utiliza la <a href="https://budviva-web.vercel.app/soporte.html">página de soporte</a>. No publiques datos financieros ni identificadores personales en incidencias públicas de GitHub. Para consultas técnicas o sobre el tratamiento de datos, puedes escribir a <a href="mailto:soporte@budviva.com">soporte@budviva.com</a>, cuya recepción se ha comprobado mediante Cloudflare Email Routing. <strong>La identificación legal del responsable, el procedimiento y los plazos de respuesta a derechos siguen pendientes de revisión y documentación</strong> antes del lanzamiento comercial.</p>
</article></main><footer>Budviva · Documentación pública de la versión beta · 7 de noviembre de 2026</footer></body></html>
"""#
}
