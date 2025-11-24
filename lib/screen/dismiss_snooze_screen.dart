import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:timezone/timezone.dart' as tz;
import '../main.dart';
import '../model/alarm_model.dart';
import '../services/ringtone_services.dart';

class AlarmRingScreen extends StatelessWidget {
  final Alarm alarm;

  const AlarmRingScreen({super.key, required this.alarm});

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      RingToneServices().playRingTone();
    });

    final int notificationId = alarm.id.hashCode & 0x7FFFFFFF;

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              children: [
                const SizedBox(height: 130),
                Text(
                  DateFormat('hh:mm a').format(alarm.time),
                  style: const TextStyle(
                    fontSize: 70,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  DateFormat('EEE, MMM d').format(alarm.time),
                  style: const TextStyle(fontSize: 20, color: Colors.white70),
                ),
                const SizedBox(height: 20),
                Text(
                  alarm.title ?? "Alarm",
                  style: const TextStyle(fontSize: 22, color: Colors.white),
                ),
              ],
            ),

            // CircleAvatar(
            //   radius: 40,
            //   backgroundColor: Colors.white,
            //   child: Icon(Icons.close, size: 50, color: Colors.deepPurple.shade400),
            // ),
            Padding(
              padding: const EdgeInsets.all(30.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orangeAccent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 30,
                        vertical: 15,
                      ),
                    ),
                    onPressed: () async {
                      RingToneServices().stopRingTone();

                      await flutterLocalNotificationsPlugin.cancel(
                        notificationId,
                      );

                      final snoozeTime = tz.TZDateTime.from(
                        DateTime.now().add(const Duration(minutes: 5)),
                        tz.local,
                      );

                      await flutterLocalNotificationsPlugin.zonedSchedule(
                        notificationId,
                        "Alarm (Snoozed)",
                        "Alarm will ring again in 5 mins",
                        snoozeTime,
                        NotificationDetails(
                          android: AndroidNotificationDetails(
                            'alarm_channel_id',
                            'Alarm Notifications',
                            channelDescription:
                                'Channel for Alarm notifications',
                            importance: Importance.max,
                            priority: Priority.high,
                            playSound: false,
                            fullScreenIntent: true,
                            sound: RawResourceAndroidNotificationSound(
                              'alarm_sound',
                            ),
                          ),
                        ),
                        androidScheduleMode:
                            AndroidScheduleMode.exactAllowWhileIdle,
                        payload: 'alarm_${alarm.id}',
                      );
                      SystemNavigator.pop();
                      Get.back();
                    },

                    child: const Text(
                      "Snooze 5 min",
                      style: TextStyle(fontSize: 17, color: Colors.white),
                    ),
                  ),

                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.redAccent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 30,
                        vertical: 15,
                      ),
                    ),
                    onPressed: () async {
                      RingToneServices().stopRingTone();
                      await flutterLocalNotificationsPlugin.cancel(
                        notificationId,
                      );
                      Get.back();
                    },
                    child: const Text(
                      "Dismiss",
                      style: TextStyle(fontSize: 17, color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
