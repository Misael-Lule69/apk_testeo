# Solución de problemas: Notificaciones en Wear OS

## Problemas identificados y soluciones implementadas:

### 1. **Permisos faltantes en AndroidManifest.xml**
✅ **Solucionado**: Se agregaron los permisos necesarios:
- `POST_NOTIFICATIONS`: Para enviar notificaciones
- `VIBRATE`: Para vibración
- `WAKE_LOCK`: Para mantener la app activa
- `RECEIVE_BOOT_COMPLETED`: Para notificaciones después del reinicio
- `WEARABLE_COMPANION`: Para compatibilidad con Wear OS
- `WEARABLE_COMPANION_APP`: Para apps companion de Wear OS

### 2. **Configuración mejorada de notificaciones**
✅ **Solucionado**: Se mejoró la configuración del canal de notificación con:
- Configuración específica para Wear OS
- Patrón de vibración optimizado
- Configuración de LED
- Visibilidad pública
- Categoría de mensaje

### 3. **Dependencias de Wear OS**
✅ **Solucionado**: Se agregaron las dependencias necesarias:
- `com.google.android.gms:play-services-wearable:18.1.0`
- `androidx.wear:wear:1.3.0`

### 4. **MainActivity mejorado**
✅ **Solucionado**: Se agregó soporte nativo para:
- Creación de canales de notificación
- Verificación de permisos
- Apertura de configuraciones de notificación

## Pasos adicionales para verificar:

### 1. **Verificar configuración del smartwatch:**
- Asegúrate de que el smartwatch esté conectado al teléfono
- Verifica que las notificaciones estén habilitadas en la app del smartwatch
- Comprueba que la app tenga permisos en el smartwatch

### 2. **Verificar configuración del teléfono:**
- Ve a Configuración > Aplicaciones > testeo > Notificaciones
- Asegúrate de que las notificaciones estén habilitadas
- Verifica que el canal "Notificaciones Smartwatch" esté activo

### 3. **Verificar configuración de Wear OS:**
- En el smartwatch, ve a Configuración > Notificaciones
- Asegúrate de que las notificaciones del teléfono estén habilitadas
- Verifica que la app "testeo" tenga permisos

### 4. **Probar la aplicación:**
1. Ejecuta `flutter clean`
2. Ejecuta `flutter pub get`
3. Ejecuta `flutter run`
4. Presiona el botón "Enviar notificación al smartwatch"

## Posibles problemas adicionales:

### 1. **Smartwatch no conectado:**
- Verifica la conexión Bluetooth
- Reinicia tanto el teléfono como el smartwatch
- Verifica que Google Play Services esté actualizado

### 2. **Notificaciones no aparecen:**
- Verifica que el smartwatch no esté en modo "No molestar"
- Comprueba que la batería del smartwatch no esté baja
- Verifica que el smartwatch no esté en modo avión

### 3. **App no aparece en el smartwatch:**
- Algunas apps no aparecen automáticamente en Wear OS
- Las notificaciones deberían aparecer aunque la app no esté instalada en el smartwatch

## Comandos para probar:

```bash
# Limpiar y reconstruir
flutter clean
flutter pub get
flutter run

# Para ver logs detallados
flutter run --verbose
```

## Contacto:
Si los problemas persisten, verifica:
1. La versión de Android en el teléfono (mínimo API 21)
2. La versión de Wear OS en el smartwatch
3. Que Google Play Services esté actualizado en ambos dispositivos 