# NutriFlow: distribución

## Web
La acción de GitHub compila Flutter 3.50.4, verifica el código y ejecuta los tests.
La compilación usa la base `/NutriFlow/` para GitHub Pages. En Settings → Pages
seleccioná GitHub Actions como fuente de publicación. La publicación se realiza
solo desde `main`; la rama de trabajo genera artefactos de prueba. URL prevista:
https://hidayakettani.github.io/NutriFlow/

En el panel de Supabase, Authentication → URL Configuration, configurá esa URL
exacta como Site URL cuando la web esté realmente publicada. Permití también
esa URL en Redirect URLs. Mantené localhost únicamente durante las pruebas.
Las confirmaciones y recuperación de contraseña pasarán por el sitio web.
El SMTP de prueba de Supabase puede rechazar envíos a personas ajenas al equipo;
configurá SMTP propio para cuentas externas y probá el correo con una cuenta
de prueba antes de invitar a Paula. No des acceso administrativo a los usuarios.

## Android
Actions → NutriFlow — build and publish → ejecución exitosa → Artifacts →
NutriFlow-Android-preview. Extraé el APK del ZIP y transferilo a un teléfono
Android de confianza. Este APK de pruebas usa la firma debug de CI: no es una
versión de Play Store y una compilación posterior puede tener una firma diferente.
Antes de desinstalar una copia anterior, verificá que toda la información necesaria
esté sincronizada o respaldada; desinstalar elimina la biblioteca local.
Para una versión estable, prepará una clave de firma de publicación privada
y conservála para todas las actualizaciones. Nunca subas el keystore ni
las contraseñas al repositorio.

Para la prueba local sin CI: `flutter pub get`, `flutter build apk --debug`.
El proyecto usa Android NDK 30.0.16248370.

## Privacidad
La clave publishable de Supabase está destinada al cliente. Las migraciones
limitan lectura y escritura a la cuenta autenticada con RLS y un bucket privado.
No publiques credenciales de administrador, contraseñas, fotos personales ni
snapshots de usuarios. Antes de compartir, probá iniciar sesión y sincronizar
con dos cuentas de prueba separadas y confirmá la recuperación de contraseña
desde el dominio publicado.
