import 'dart:async';

import 'package:alarms_app/main.dart';
import 'package:alarms_app/services/shared_pref_services.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import 'package:timezone/timezone.dart' as tz;
import '../model/alarm_model.dart';
import '../services/ringtone_services.dart';


import 'package:permission_handler/permission_handler.dart';
import 'package:android_intent_plus/android_intent.dart';

Future<void> checkAndRequestExactAlarmPermission() async {
  if (await Permission.scheduleExactAlarm.isDenied) {
    final intent = AndroidIntent(
      action: 'android.settings.REQUEST_SCHEDULE_EXACT_ALARM',
      package: 'com.example.alarms_app',
    );
    await intent.launch();
  }
}


class AlarmController extends GetxController {
  var alarms = <Alarm>[].obs;
  final RingToneServices _ringToneServices = RingToneServices();

  @override
  void onInit() {
    super.onInit();
    loadAlarms();
  }
  var selectedTime = TimeOfDay.now().obs;
  var alarmName = "".obs;
  var repeatDays = <String>[].obs;
  var soundEnabled = true.obs;
  var vibrationEnabled = true.obs;
  var snoozeEnabled = true.obs;

  Future<void> loadAlarms() async{
    final data = await AlarmStorage.loadAlarm();
    alarms.value=data;
    for(var alarm in alarms){
      if(alarm.isActive){
        scheduleAlarm(alarm);
      }
    }
  }
  Future<void> scheduleAlarm(Alarm alarm) async {
    // print("Scheduling alarm===>> ${alarm.title}----->>> at ${alarm.time}---->>>");
try {
  final now = DateTime.now();
  print("Current time---->>> $now");

  DateTime scheduled = DateTime(
    now.year,
    now.month,
    now.day,
    alarm.time.hour,
    alarm.time.minute,
  );
  // print("Initial scheduled time:---->> $scheduled");
  // print("Alarm scheduled successfully at----->> $scheduled");

  if (scheduled.isBefore(now)) {
    scheduled = scheduled.add(const Duration(days: 1));
    // print("Updated (next day) scheduled time---->>> $scheduled");

  }
  final scheduledTZ = tz.TZDateTime.from(scheduled, tz.local);

  final int notificationId = alarm.id.hashCode & 0x7FFFFFFF;
  final AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
    'alarm_channel_id',
    'Alarm Notifications',
    channelDescription: 'Channel for Alarm notifications',
    importance: Importance.max,
    priority: Priority.high,
    playSound: false,
    sound: RawResourceAndroidNotificationSound('alarm_sound'),
    enableVibration: true,
    ongoing: true,
    autoCancel: false,
    fullScreenIntent: true,
    category: AndroidNotificationCategory.alarm,
    actions: <AndroidNotificationAction>[
      AndroidNotificationAction(
        'DISMISS_ACTION',
        'Dismiss',
        showsUserInterface: true,
        cancelNotification: true,
      ),
      AndroidNotificationAction(
          'SNOOZE_ACTION',
        'Snooze 5 min',
        showsUserInterface: true,
        cancelNotification: true,
      )
    ],
  );

  final NotificationDetails notificationDetails = NotificationDetails(
    android: androidDetails,
    iOS: DarwinNotificationDetails(presentSound: true),
  );

  await flutterLocalNotificationsPlugin.cancel(notificationId);
  print("Old notification (if any) cancelled===>>");
  await checkAndRequestExactAlarmPermission();

  await flutterLocalNotificationsPlugin.zonedSchedule(
    notificationId,
    'Alarm',
    alarm.title,
    scheduledTZ,
    notificationDetails,
    androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
    matchDateTimeComponents: DateTimeComponents.time,
    payload: 'alarm_${alarm.id}',
  );
  final result = await flutterLocalNotificationsPlugin.pendingNotificationRequests();
  print("$result--------?????");
  // print("Alarm scheduled successfully at $scheduledTZ (id=$notificationId)");

  // print("----->>> Alarm scheduled at $scheduled with id---->>> $notificationId");
 }catch (e, s) {
  print(" Error in scheduleAlarm------>>> $e");
  print(s);

}
  }


  Future<void> addAlarm(Alarm alarm) async{
    // print("Adding alarm=====>>--->>> ${alarm.title} at ${alarm.time}");
    alarms.add(alarm);
    await AlarmStorage.saveAlarm(alarms);
    if(alarm.isActive){
      print("Alarm is active, scheduling it---->>.");
      scheduleAlarm(alarm);
    }
  }
  Future<void> toggleAlarm(int id, bool isActive)async{
    final index =alarms.indexWhere((a)=> a.id ==id);
    if(index != -1){
      final updated=alarms[index].copyWith(isActive: isActive);
      alarms[index]=updated;
      await AlarmStorage.saveAlarm(alarms);
      if(isActive){
        scheduleAlarm(updated);
      } else{
        cancelAlarm(id);
        _ringToneServices.stopRingTone();
      }
    }
  }
  Future<void> deleteAlarm(int id) async {
    alarms.removeWhere((a) => a.id == id);
    await AlarmStorage.saveAlarm(alarms);
     cancelAlarm(id);
  }

  void cancelAlarm(int id) async{
    final int notificationId = id.hashCode & 0x7FFFFFFF;
    await flutterLocalNotificationsPlugin.cancel(notificationId);
  }

  @override
  void onClose() {
    _ringToneServices.dispose();
    super.onClose();
  }

///---------- Test Notification -------///
  // Future<void> sendTestNotification() async {
  //   const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
  //     'alarm_channel_id',
  //     'Alarm Notifications',
  //     channelDescription: 'Channel for Alarm notifications',
  //     importance: Importance.max,
  //     priority: Priority.high,
  //     playSound: true,
  //     sound: RawResourceAndroidNotificationSound('alarm_sound'),
  //   );
  //
  //   const NotificationDetails notificationDetails =
  //   NotificationDetails(android: androidDetails);
  //
  //   await flutterLocalNotificationsPlugin.show(
  //     999,
  //     'Test Alarm',
  //     'This is a test notification',
  //     notificationDetails,
  //     payload: 'alarm_test',
  //   );
  // }
}