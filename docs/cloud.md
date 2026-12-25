# NutriFlow — cuenta opcional

En un proyecto Supabase nuevo, ejecutá las migraciones de `supabase/migrations` en orden una sola vez. La segunda crea el bucket privado para fotos. Para copiar ambas al portapapeles desde la raíz en Windows PowerShell, usá

```powershell
$sql = (Get-ChildItem .\supabase\migrations\*.sql | Sort-Object Name | ForEach-Object { Get-Content -Raw -Encoding UTF8 $_.FullName }) -join "`n"
Set-Clipboard -Value ("begin;`n" + $sql + "`ncommit;")
```

Pegá el contenido en SQL Editor y ejecutalo. Configurá el correo de confirmación y su URL de destino en Supabase Auth antes de invitar a otras personas.

La app incluye la configuración pública de NutriFlow. Para usar otro proyecto, podés reemplazar los valores al compilar. Usá solo la URL HTTPS del proyecto sin barra final y la clave pública de cliente. No uses claves privadas ni la contraseña de la base de datos. En PowerShell

```powershell
$url = Read-Host "Project URL"
$key = Read-Host "Publishable key"
flutter pub get
flutter run -d emulator-5554 --dart-define="SUPABASE_URL=$url" --dart-define="SUPABASE_PUBLISHABLE_KEY=$key"
```

Para probar la web, usá los mismos parámetros con `-d chrome`. Pasá ambas definiciones también a los builds. El recetario local sigue disponible sin iniciar sesión.

## Prueba de aceptación

1. Abrí Configuración → Cuenta y sincronización. Creá una cuenta de prueba y confirmá el correo si se solicita. La sesión se mantiene en memoria hasta cerrar la app.
2. Iniciá sesión. La casilla de importación copia el perfil, recetas, fotos, menú, objetivos, compras y despensa del dispositivo solo si la cuenta está vacía. La biblioteca local sigue separada.
3. Guardá una receta con foto. En Configuración, tocá tu correo y elegí Sincronizar ahora. Iniciá sesión en la web con la misma cuenta y comprobá la receta y la imagen.
4. Cambiá la lista de compras en la web, sincronizá allí y después en el teléfono. Cerrá sesión y comprobá que vuelve la biblioteca local.

La sincronización es manual y también se intenta al iniciar sesión. Sincronizá antes de cambiar de dispositivo. Si ambos tienen cambios pendientes, se detiene la escritura para conservar las dos versiones. No hay fusión automática. Las fotos privadas se almacenan por contenido, con un límite de 8 MiB por archivo. El borrado de una receta no purga las imágenes antiguas del bucket. La caché de cada cuenta queda en el dispositivo después de cerrar sesión. Usá un dispositivo de confianza.
