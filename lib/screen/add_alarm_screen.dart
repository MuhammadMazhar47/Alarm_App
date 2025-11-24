import 'package:alarms_app/model/alarm_model.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../controller/AlarmController.dart';
import '../services/ringtone_services.dart';

class AddAlarmScreen extends StatelessWidget {
  AddAlarmScreen({super.key});

  final AlarmController controller = Get.put(AlarmController());
  final RingToneServices _ringToneServices = RingToneServices();

  final Map<String, String> fullDayNames = {
    "M": "Mon",
    "Tu": "Tue",
    "W": "Wed",
    "Th": "Thu",
    "F": "Fri",
    "Sa": "Sat",
    "Su": "Sun",
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Add Alarm")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Obx(() {
              return Center(
                child: GestureDetector(
                  onTap: () async {
                    final picked = await showTimePicker(
                      context: context,
                      initialTime: controller.selectedTime.value,
                      builder: (context, child) {
                        return MediaQuery(
                          data: MediaQuery.of(
                            context,
                          ).copyWith(alwaysUse24HourFormat: false),
                          child: child!,
                        );
                      },
                    );
                    if (picked != null) {
                      controller.selectedTime.value = picked;
                    }
                  },
                  child: Text(
                    controller.selectedTime.value.format(context),
                    style: const TextStyle(
                      fontSize: 48,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              );
            }),
            const SizedBox(height: 10),
            Obx(() {
              String selectedText;
              if (controller.repeatDays.isEmpty) {
                String today = DateFormat('EEE').format(DateTime.now());
                selectedText = 'Today - $today';
              } else {
                selectedText =
                    "Every ${controller.repeatDays.map((d) => fullDayNames[d]!).join(", ")}";
              }
              return Text(
                selectedText,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              );
            }),

            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children:
                  [
                    {"key": "M", "label": "M"},
                    {"key": "Tu", "label": "T"},
                    {"key": "W", "label": "W"},
                    {"key": "Th", "label": "T"},
                    {"key": "F", "label": "F"},
                    {"key": "Sa", "label": "S"},
                    {"key": "Su", "label": "S"},
                  ].map((day) {
                    return Obx(() {
                      final isSelected = controller.repeatDays.contains(
                        day["key"],
                      );
                      return GestureDetector(
                        onTap: () {
                          if (isSelected) {
                            controller.repeatDays.remove(day["key"]);
                          } else {
                            controller.repeatDays.add(day["key"]!);
                          }
                        },
                        child: CircleAvatar(
                          radius: 18,
                          backgroundColor:
                              isSelected ? Colors.blue : Colors.grey.shade300,
                          child: Text(
                            day["label"]!,
                            style: TextStyle(
                              color:
                                  day["key"] == "Su"
                                      ? Colors.red
                                      : (isSelected
                                          ? Colors.white
                                          : Colors.black),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      );
                    });
                  }).toList(),
            ),
            const SizedBox(height: 20),
            TextField(
              onChanged: (val) => controller.alarmName.value = val,
              decoration: const InputDecoration(
                labelText: "Alarm name",
                border: UnderlineInputBorder(),
              ),
            ),

            const SizedBox(height: 20),
            Obx(
              () => SwitchListTile(
                title: const Text("Alarm sound"),
                value: controller.soundEnabled.value,
                onChanged: (val) {
                  controller.soundEnabled.value = val;
                  if (val) {
                    _ringToneServices.playRingTone();
                  } else {
                    _ringToneServices.stopRingTone();
                  }
                },
              ),
            ),
            Obx(
              () => SwitchListTile(
                title: const Text("Snooze"),
                value: controller.snoozeEnabled.value,
                onChanged: (val) => controller.snoozeEnabled.value = val,
              ),
            ),
            const SizedBox(height: 100),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      _ringToneServices.stopRingTone();
                      Get.back();
                    },
                    child: const Text("Cancel"),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      final now = DateTime.now();
                      final selectedTime = controller.selectedTime.value;
                      final alarmTime = DateTime(
                        now.year,
                        now.month,
                        now.day,
                        selectedTime.hour,
                        selectedTime.minute,
                      );
                      DateTime finalAlarmTime = alarmTime;
                      if (alarmTime.isBefore(now)) {
                        finalAlarmTime = alarmTime.add(Duration(days: 1));
                      }

                      final alarm = Alarm(
                        id: DateTime.now().millisecondsSinceEpoch,
                        title:
                            controller.alarmName.value.isEmpty
                                ? "Alarm"
                                : controller.alarmName.value,
                        time: finalAlarmTime,
                        isActive: true,
                        repeatDays: controller.repeatDays.toList(),
                      );
                      _ringToneServices.stopRingTone();
                      Get.back(result: alarm);
                    },
                    child: const Text("Save"),
                  ),
                ),

                // ElevatedButton(
                //   onPressed: () {
                //     final ring = RingToneServices();
                //     ring.playRingTone();
                //   },
                //   child: const Text("Test Ringtone"),
                // )
                // ElevatedButton(
                //   onPressed:controller.sendTestNotification,
                //   child: Text("Send Test Notification"),
                // )
              ],
            ),
          ],
        ),
      ),
    );
  }
}
