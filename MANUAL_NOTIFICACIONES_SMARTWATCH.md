# Manual Completo: Notificaciones en Smartwatches Android Wear OS

## 📋 Tabla de Contenidos
1. [Requisitos Previos](#requisitos-previos)
2. [Configuración del Proyecto](#configuración-del-proyecto)
3. [Permisos Necesarios](#permisos-necesarios)
4. [Archivos de Configuración](#archivos-de-configuración)
5. [Servicios Implementados](#servicios-implementados)
6. [Configuración en el Dispositivo](#configuración-en-el-dispositivo)
7. [Solución de Problemas](#solución-de-problemas)
8. [Comandos de Instalación](#comandos-de-instalación)

---

## 🎯 Requisitos Previos

### Hardware y Software:
- **Teléfono Android**: Mínimo API 21 (Android 5.0)
- **Smartwatch**: Android Wear OS 2.0 o superior
- **Conexión**: Bluetooth entre teléfono y smartwatch
- **Google Play Services**: Actualizado en ambos dispositivos

### Herramientas de Desarrollo:
- **Flutter SDK**: Versión 3.8.1 o superior
- **Android Studio**: Para desarrollo nativo
- **ADB**: Para depuración

---

## ⚙️ Configuración del Proyecto

### 1. Dependencias en pubspec.yaml
```yaml
dependencies:
  flutter:
    sdk: flutter
  flutter_local_notifications: ^17.0.0
  cupertino_icons: ^1.0.8
```

### 2. Dependencias en build.gradle.kts
```kotlin
dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.0.4")
    
    // Dependencias para Wear OS
    implementation("com.google.android.gms:play-services-wearable:18.1.0")
    implementation("androidx.wear:wear:1.3.0")
}
```

---

## 🔐 Permisos Necesarios

### 1. Permisos Básicos de Notificación
```xml
<!-- Permisos para notificaciones -->
<uses-permission android:name="android.permission.POST_NOTIFICATIONS" />
<uses-permission android:name="android.permission.VIBRATE" />
<uses-permission android:name="android.permission.WAKE_LOCK" />
<uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED" />
<uses-permission android:name="android.permission.ACCESS_NOTIFICATION_POLICY" />
<uses-permission android:name="android.permission.FOREGROUND_SERVICE" />
<uses-permission android:name="android.permission.FOREGROUND_SERVICE_NOTIFICATION" />
```

### 2. Permisos Específicos para Wear OS
```xml
<!-- Permisos específicos para Wear OS y smartwatches -->
<uses-permission android:name="android.permission.WEARABLE_COMPANION" />
<uses-permission android:name="android.permission.WEARABLE_COMPANION_APP" />
<uses-permission android:name="android.permission.BIND_NOTIFICATION_LISTENER_SERVICE" />
<uses-permission android:name="android.permission.SYSTEM_ALERT_WINDOW" />
```

### 3. Permisos de Conectividad
```xml
<!-- Permisos para Bluetooth y conectividad -->
<uses-permission android:name="android.permission.BLUETOOTH" />
<uses-permission android:name="android.permission.BLUETOOTH_ADMIN" />
<uses-permission android:name="android.permission.BLUETOOTH_CONNECT" />
<uses-permission android:name="android.permission.BLUETOOTH_SCAN" />
<uses-permission android:name="android.permission.ACCESS_NETWORK_STATE" />
<uses-permission android:name="android.permission.INTERNET" />
```

---

## 📁 Archivos de Configuración

### 1. AndroidManifest.xml
```xml
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <!-- TODOS LOS PERMISOS LISTADOS ARRIBA -->
    
    <application
        android:label="testeo"
        android:name="${applicationName}"
        android:icon="@mipmap/ic_launcher"
        android:allowBackup="true"
        android:fullBackupContent="true"
        android:requestLegacyExternalStorage="true">
        
        <activity
            android:name=".MainActivity"
            android:exported="true"
            android:launchMode="singleTop"
            android:taskAffinity=""
            android:theme="@style/LaunchTheme"
            android:configChanges="orientation|keyboardHidden|keyboard|screenSize|smallestScreenSize|locale|layoutDirection|fontScale|screenLayout|density|uiMode"
            android:hardwareAccelerated="true"
            android:windowSoftInputMode="adjustResize">
            
            <meta-data
              android:name="io.flutter.embedding.android.NormalTheme"
              android:resource="@style/NormalTheme" />
              
            <intent-filter>
                <action android:name="android.intent.action.MAIN"/>
                <category android:name="android.intent.category.LAUNCHER"/>
            </intent-filter>
        </activity>
        
        <meta-data
            android:name="flutterEmbedding"
            android:value="2" />
            
        <!-- Servicio para notificaciones de smartwatch -->
        <service
            android:name=".NotificationService"
            android:enabled="true"
            android:exported="false"
            android:foregroundServiceType="notification" />
            
        <!-- Receptor para notificaciones de smartwatch -->
        <receiver
            android:name=".NotificationReceiver"
            android:enabled="true"
            android:exported="true">
            <intent-filter>
                <action android:name="android.intent.action.BOOT_COMPLETED" />
                <action android:name="android.intent.action.MY_PACKAGE_REPLACED" />
                <action android:name="android.intent.action.PACKAGE_REPLACED" />
                <data android:scheme="package" />
            </intent-filter>
        </receiver>
    </application>
</manifest>
```

### 2. Archivos de Recursos
#### strings.xml
```xml
<?xml version="1.0" encoding="utf-8"?>
<resources>
    <string name="app_name">testeo</string>
    <string name="notification_channel_name">Notificaciones Smartwatch</string>
    <string name="notification_channel_description">Canal para notificaciones Wear OS</string>
</resources>
```

#### wear.xml
```xml
<?xml version="1.0" encoding="utf-8"?>
<resources>
    <!-- Configuración específica para Wear OS -->
    <bool name="wear_enabled">true</bool>
    <string name="wear_app_name">testeo</string>
    <string name="wear_notification_title">Notificación Smartwatch</string>
    <string name="wear_notification_text">Mensaje desde el teléfono</string>
</resources>
```

---

## 🔧 Servicios Implementados

### 1. NotificationService.kt
```kotlin
package com.example.testeo

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.Service
import android.content.Context
import android.content.Intent
import android.os.Build
import android.os.IBinder
import androidx.core.app.NotificationCompat

class NotificationService : Service() {
    
    companion object {
        private const val CHANNEL_ID = "canal_smartwatch"
        private const val NOTIFICATION_ID = 1
        private const val SERVICE_ID = 1001
    }
    
    override fun onCreate() {
        super.onCreate()
        createNotificationChannel()
    }
    
    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        val notification = createNotification()
        startForeground(SERVICE_ID, notification)
        return START_STICKY
    }
    
    override fun onBind(intent: Intent?): IBinder? {
        return null
    }
    
    private fun createNotificationChannel() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                CHANNEL_ID,
                "Notificaciones Smartwatch",
                NotificationManager.IMPORTANCE_HIGH
            ).apply {
                description = "Canal para notificaciones Wear OS"
                enableVibration(true)
                enableLights(true)
                setShowBadge(true)
                lockscreenVisibility = Notification.VISIBILITY_PUBLIC
                setAllowBubbles(true)
            }
            
            val notificationManager = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
            notificationManager.createNotificationChannel(channel)
        }
    }
    
    private fun createNotification(): Notification {
        return NotificationCompat.Builder(this, CHANNEL_ID)
            .setContentTitle("Servicio de Notificaciones")
            .setContentText("Manteniendo conexión con smartwatch")
            .setSmallIcon(android.R.drawable.ic_dialog_info)
            .setPriority(NotificationCompat.PRIORITY_HIGH)
            .setCategory(NotificationCompat.CATEGORY_SERVICE)
            .setVisibility(NotificationCompat.VISIBILITY_PUBLIC)
            .setOngoing(true)
            .build()
    }
    
    fun sendSmartwatchNotification(title: String, message: String) {
        val notification = NotificationCompat.Builder(this, CHANNEL_ID)
            .setContentTitle(title)
            .setContentText(message)
            .setSmallIcon(android.R.drawable.ic_dialog_info)
            .setPriority(NotificationCompat.PRIORITY_HIGH)
            .setCategory(NotificationCompat.CATEGORY_MESSAGE)
            .setVisibility(NotificationCompat.VISIBILITY_PUBLIC)
            .setAutoCancel(true)
            .setVibrate(longArrayOf(0, 250, 250, 250))
            .setLights(0xFF0000FF.toInt(), 1000, 500)
            .build()
        
        val notificationManager = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        notificationManager.notify(NOTIFICATION_ID, notification)
    }
}
```

### 2. NotificationReceiver.kt
```kotlin
package com.example.testeo

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.util.Log

class NotificationReceiver : BroadcastReceiver() {
    
    companion object {
        private const val TAG = "NotificationReceiver"
    }
    
    override fun onReceive(context: Context, intent: Intent) {
        when (intent.action) {
            Intent.ACTION_BOOT_COMPLETED -> {
                Log.d(TAG, "Boot completed, starting notification service")
                startNotificationService(context)
            }
            Intent.ACTION_MY_PACKAGE_REPLACED -> {
                Log.d(TAG, "Package replaced, starting notification service")
                startNotificationService(context)
            }
            Intent.ACTION_PACKAGE_REPLACED -> {
                Log.d(TAG, "Package replaced, starting notification service")
                startNotificationService(context)
            }
        }
    }
    
    private fun startNotificationService(context: Context) {
        try {
            val serviceIntent = Intent(context, NotificationService::class.java)
            if (android.os.Build.VERSION.SDK_INT >= android.os.Build.VERSION_CODES.O) {
                context.startForegroundService(serviceIntent)
            } else {
                context.startService(serviceIntent)
            }
            Log.d(TAG, "Notification service started successfully")
        } catch (e: Exception) {
            Log.e(TAG, "Error starting notification service", e)
        }
    }
}
```

### 3. MainActivity.kt Mejorado
```kotlin
package com.example.testeo

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import android.content.Context
import android.app.NotificationChannel
import android.app.NotificationManager
import android.os.Build
import android.content.Intent
import android.provider.Settings

class MainActivity : FlutterActivity() {
    private val CHANNEL = "com.example.testeo/notifications"
    
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        
        createNotificationChannel()
        startNotificationService()
        
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "createNotificationChannel" -> {
                    createNotificationChannel()
                    result.success(null)
                }
                "checkNotificationPermissions" -> {
                    val hasPermission = checkNotificationPermissions()
                    result.success(hasPermission)
                }
                "openNotificationSettings" -> {
                    openNotificationSettings()
                    result.success(null)
                }
                "sendSmartwatchNotification" -> {
                    val title = call.argument<String>("title") ?: "Notificación"
                    val message = call.argument<String>("message") ?: "Mensaje desde el teléfono"
                    sendSmartwatchNotification(title, message)
                    result.success(null)
                }
                else -> {
                    result.notImplemented()
                }
            }
        }
    }
    
    private fun createNotificationChannel() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                "canal_smartwatch",
                "Notificaciones Smartwatch",
                NotificationManager.IMPORTANCE_HIGH
            ).apply {
                description = "Canal para notificaciones Wear OS"
                enableVibration(true)
                enableLights(true)
                setShowBadge(true)
            }
            
            val notificationManager = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
            notificationManager.createNotificationChannel(channel)
        }
    }
    
    private fun checkNotificationPermissions(): Boolean {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            checkSelfPermission(android.Manifest.permission.POST_NOTIFICATIONS) == android.content.pm.PackageManager.PERMISSION_GRANTED
        } else {
            true
        }
    }
    
    private fun openNotificationSettings() {
        val intent = Intent().apply {
            action = Settings.ACTION_APP_NOTIFICATION_SETTINGS
            putExtra(Settings.EXTRA_APP_PACKAGE, packageName)
        }
        startActivity(intent)
    }
    
    private fun startNotificationService() {
        try {
            val serviceIntent = Intent(this, NotificationService::class.java)
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                startForegroundService(serviceIntent)
            } else {
                startService(serviceIntent)
            }
        } catch (e: Exception) {
            // Log error if needed
        }
    }
    
    private fun sendSmartwatchNotification(title: String, message: String) {
        try {
            val serviceIntent = Intent(this, NotificationService::class.java)
            serviceIntent.putExtra("title", title)
            serviceIntent.putExtra("message", message)
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                startForegroundService(serviceIntent)
            } else {
                startService(serviceIntent)
            }
        } catch (e: Exception) {
            // Log error if needed
        }
    }
}
```

---

## 📱 Configuración en el Dispositivo

### 1. Configuración en el Teléfono Android

#### Verificar Permisos:
1. Ve a **Configuración > Aplicaciones > testeo**
2. Toca **Permisos**
3. Asegúrate de que estos permisos estén habilitados:
   - **Notificaciones**
   - **Almacenamiento**
   - **Teléfono** (si es necesario)

#### Configurar Notificaciones:
1. Ve a **Configuración > Aplicaciones > testeo > Notificaciones**
2. Asegúrate de que estén **habilitadas**
3. Verifica que el canal "Notificaciones Smartwatch" esté activo
4. Configura la importancia como **Alta**

### 2. Configuración en el Smartwatch

#### Verificar Conexión:
1. Asegúrate de que el smartwatch esté conectado al teléfono
2. Verifica que la conexión Bluetooth esté activa
3. Comprueba que Google Play Services esté actualizado

#### Configurar Notificaciones:
1. En el smartwatch, ve a **Configuración**
2. Busca **Notificaciones** o **Apps**
3. Busca la app "testeo"
4. Asegúrate de que las notificaciones estén **habilitadas**

#### Configuración Específica:
- **Modo No molestar**: Desactívalo temporalmente
- **Batería**: Asegúrate de que tenga suficiente batería
- **Modo avión**: Desactívalo
- **Conexión**: Verifica que esté conectado al teléfono

---

## 🔧 Solución de Problemas

### 1. Notificaciones no aparecen en el smartwatch

#### Verificar en el Teléfono:
```bash
# Verificar logs de la app
flutter run --verbose

# Verificar logs del sistema
adb logcat | grep -i notification
```

#### Verificar en el Smartwatch:
1. **Modo No molestar**: Desactívalo
2. **Batería baja**: Carga el smartwatch
3. **Conexión perdida**: Reinicia ambos dispositivos
4. **Google Play Services**: Actualiza en ambos dispositivos

### 2. App no aparece en el smartwatch
- Las notificaciones deberían aparecer aunque la app no esté instalada
- Verifica que las notificaciones del teléfono estén habilitadas en el smartwatch

### 3. Conexión Bluetooth perdida
1. Reinicia tanto el teléfono como el smartwatch
2. Verifica que la conexión Bluetooth esté activa
3. Comprueba que Google Play Services esté actualizado

### 4. Permisos no se solicitan
```kotlin
// En MainActivity.kt, verificar que se solicite el permiso
if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
    if (checkSelfPermission(android.Manifest.permission.POST_NOTIFICATIONS) != android.content.pm.PackageManager.PERMISSION_GRANTED) {
        requestPermissions(arrayOf(android.Manifest.permission.POST_NOTIFICATIONS), 1001)
    }
}
```

---

## 📦 Comandos de Instalación

### 1. Limpiar y Reconstruir
```bash
# Limpiar proyecto
flutter clean

# Obtener dependencias
flutter pub get

# Construir APK de debug
flutter build apk --debug

# Construir APK de release
flutter build apk --release
```

### 2. Instalar en el Dispositivo
```bash
# Instalar APK
flutter install

# Ejecutar en modo debug
flutter run

# Ejecutar con logs detallados
flutter run --verbose
```

### 3. Verificar Instalación
```bash
# Verificar dispositivos conectados
flutter devices

# Verificar logs
adb logcat | grep -i testeo
```

---

## 📋 Checklist de Verificación

### ✅ Configuración del Proyecto
- [ ] Dependencias agregadas en pubspec.yaml
- [ ] Dependencias agregadas en build.gradle.kts
- [ ] Todos los permisos en AndroidManifest.xml
- [ ] Servicios implementados (NotificationService.kt, NotificationReceiver.kt)
- [ ] MainActivity mejorado

### ✅ Configuración del Teléfono
- [ ] App instalada correctamente
- [ ] Permisos de notificación habilitados
- [ ] Canal de notificación creado
- [ ] Servicio en primer plano activo

### ✅ Configuración del Smartwatch
- [ ] Smartwatch conectado al teléfono
- [ ] Conexión Bluetooth activa
- [ ] Google Play Services actualizado
- [ ] Notificaciones habilitadas en el smartwatch
- [ ] Modo "No molestar" desactivado

### ✅ Pruebas
- [ ] App se abre correctamente
- [ ] Botón "Enviar notificación" funciona
- [ ] Notificación aparece en el teléfono
- [ ] Notificación aparece en el smartwatch
- [ ] Vibración funciona en el smartwatch

---

## 🆘 Contacto y Soporte

Si los problemas persisten:

1. **Verificar versiones:**
   - Android en el teléfono (mínimo API 21)
   - Wear OS en el smartwatch
   - Google Play Services en ambos dispositivos

2. **Logs de depuración:**
   ```bash
   adb logcat | grep -i notification
   adb logcat | grep -i testeo
   ```

3. **Reiniciar dispositivos:**
   - Reinicia tanto el teléfono como el smartwatch
   - Vuelve a conectar vía Bluetooth

4. **Verificar configuración:**
   - Revisa todos los permisos
   - Verifica la configuración de notificaciones
   - Comprueba la conexión Bluetooth

---

## 📚 Recursos Adicionales

- [Documentación oficial de Flutter Local Notifications](https://pub.dev/packages/flutter_local_notifications)
- [Guía de Wear OS para desarrolladores](https://developer.android.com/training/wearables)
- [Documentación de Android Notifications](https://developer.android.com/guide/topics/ui/notifiers/notifications)

---

*Este manual cubre todos los aspectos necesarios para implementar notificaciones en smartwatches Android Wear OS. Si sigues todos los pasos correctamente, las notificaciones deberían funcionar sin problemas.* 