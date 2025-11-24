import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controller/AlarmController.dart';
import '../model/alarm_model.dart';
import 'package:intl/intl.dart';

class AlarmCard extends StatelessWidget {
  final Alarm alarm;
  final AlarmController controller = Get.find();

  AlarmCard({super.key, required this.alarm});

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: Key(alarm.id.toString()),
      direction: DismissDirection.horizontal,
      background: Container(
        color: Colors.red,
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      secondaryBackground: Container(
        color: Colors.red,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      onDismissed: (direction) {
        controller.deleteAlarm(alarm.id);
        Get.snackbar("Delete", "${alarm.title} successfully!");
      },
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: ListTile(
          leading: const Icon(Icons.alarm),
          title: Text(
            DateFormat.jm().format(alarm.time),
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          subtitle: Text(alarm.title),
          trailing: Obx(() {
            final currentAlarm = controller.alarms.firstWhere(
              (a) => a.id == alarm.id,
              orElse: () => alarm,
            );
            return Switch(
              value: currentAlarm.isActive,
              onChanged: (value) {
                controller.toggleAlarm(alarm.id, value);
              },
            );
          }),
        ),
      ),
    );
  }
}
