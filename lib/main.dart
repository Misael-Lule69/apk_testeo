import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Configuración mejorada para Android
  const AndroidInitializationSettings initializationSettingsAndroid =
      AndroidInitializationSettings('@mipmap/ic_launcher');
  const InitializationSettings initializationSettings = InitializationSettings(
    android: initializationSettingsAndroid,
  );
  await flutterLocalNotificationsPlugin.initialize(initializationSettings);

  // Solicitar permiso de notificaciones en Android 13+
  if (!kIsWeb && Platform.isAndroid) {
    await flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestNotificationsPermission();
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Notificación Smartwatch',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const NotificationPage(),
    );
  }
}

class NotificationPage extends StatelessWidget {
  const NotificationPage({super.key});

  Future<void> _sendNotification() async {
    // Usar método nativo para mejor compatibilidad con smartwatches
    const platform = MethodChannel('com.example.testeo/notifications');

    try {
      await platform.invokeMethod('sendSmartwatchNotification', {
        'title': '¡Notificación CMF Watch!',
        'message':
            'Esta notificación aparecerá en tu smartwatch Android Wear OS.',
      });
    } catch (e) {
      // Fallback a notificación Flutter si el método nativo falla
      final AndroidNotificationDetails androidPlatformChannelSpecifics =
          AndroidNotificationDetails(
            'canal_smartwatch',
            'Notificaciones Smartwatch',
            channelDescription: 'Canal para notificaciones Wear OS',
            importance: Importance.max,
            priority: Priority.high,
            ticker: 'notificación',
            playSound: true,
            enableVibration: true,
            visibility: NotificationVisibility.public,
            category: AndroidNotificationCategory.message,
            // Configuración específica para Wear OS
            showWhen: true,
            when: DateTime.now().millisecondsSinceEpoch,
            // Configuración para que aparezca en el smartwatch
            showProgress: false,
            maxProgress: 0,
            indeterminate: false,
            // Configuración de vibración específica para Wear OS
            vibrationPattern: Int64List.fromList([0, 250, 250, 250]),
            // Configuración de LED
            enableLights: true,
            ledColor: Color.fromARGB(255, 255, 0, 0),
            ledOnMs: 1000,
            ledOffMs: 500,
          );

      final NotificationDetails platformChannelSpecifics = NotificationDetails(
        android: androidPlatformChannelSpecifics,
      );

      await flutterLocalNotificationsPlugin.show(
        0,
        '¡Notificación Smartwatch!',
        'Esta notificación aparecerá también en tu smartwatch Android Wear OS.',
        platformChannelSpecifics,
        payload: 'smartwatch_notification',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Enviar notificación'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'Prueba de notificaciones para Wear OS',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _sendNotification,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepPurple,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 30,
                  vertical: 15,
                ),
              ),
              child: const Text('Enviar notificación al smartwatch'),
            ),
            const SizedBox(height: 20),
            const Text(
              'Asegúrate de que:\n'
              '• Tu smartwatch esté conectado\n'
              '• Las notificaciones estén habilitadas\n'
              '• La app tenga permisos',
              style: TextStyle(fontSize: 14, color: Colors.grey),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
