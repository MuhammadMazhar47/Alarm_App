import 'package:alarms_app/controller/AlarmController.dart';
import 'package:alarms_app/screen/dismiss_snooze_screen.dart';
import 'package:alarms_app/screen/splash_screen.dart';
import 'package:alarms_app/services/ringtone_services.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  tz.initializeTimeZones();
  tz.setLocalLocation(tz.getLocation('Asia/Karachi'));

  const AndroidInitializationSettings androidInitSettings =
      AndroidInitializationSettings("@mipmap/ic_launcher");

  final InitializationSettings initSettings = InitializationSettings(
    android: androidInitSettings,
    iOS: DarwinInitializationSettings(),
  );

  await flutterLocalNotificationsPlugin.initialize(
    initSettings,
    onDidReceiveNotificationResponse: (response) async {
      print(
        "Notification received--->>>> ${response.payload}, "
        "action: ${response.actionId}",
      );

      if (response.actionId == 'DISMISS_ACTION') {
        RingToneServices().stopRingTone();
        if (response.payload != null && response.payload!.contains('alarm_')) {
          final alarmId = int.tryParse(response.payload!.split('_').last);
          if (alarmId != null) {
            final int notificationId = alarmId.hashCode & 0x7FFFFFFF;
            await flutterLocalNotificationsPlugin.cancel(notificationId);
          }
        }
        return;
      }

      if (response.actionId == 'SNOOZE_ACTION') {
        RingToneServices().stopRingTone();
        return;
      }

      if (response.payload != null &&
          response.payload!.toString().contains('alarm_')) {
        final alarmId = int.tryParse(response.payload!.split('_').last);
        if (alarmId != null) {
          final controller = Get.find<AlarmController>();
          final alarm = controller.alarms.firstWhereOrNull(
            (a) => a.id == alarmId,
          );

          if (alarm != null) {
            Get.to(() => AlarmRingScreen(alarm: alarm));
          } else {
            print(" Alarm not found for id---->>>>>> $alarmId");
          }
        }
      }
    },
  );

  const AndroidNotificationChannel channel = AndroidNotificationChannel(
    'alarm_channel_id',
    'Alarm Notifications',
    description: 'Channel for Alarm notifications',
    importance: Importance.max,
    playSound: true,
    sound: RawResourceAndroidNotificationSound('alarm_sound'),
  );

  await flutterLocalNotificationsPlugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >()
      ?.createNotificationChannel(channel);

  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Alarm',
      debugShowCheckedModeBanner: false,
      home: SplashScreen(),
    );
  }
}
