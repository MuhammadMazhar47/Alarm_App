import 'package:alarms_app/controller/AlarmController.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../widget/alarm_card_widget.dart';
import 'add_alarm_screen.dart';

class HomeScreen extends StatelessWidget {
  HomeScreen({super.key});
  final AlarmController controller = Get.put(AlarmController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Center(child: Text('Alarms'))),
      body: Obx(() {
        return controller.alarms.isEmpty
            ? Center(child: Text('No alarms'))
            : ListView.builder(
              itemCount: controller.alarms.length,
              itemBuilder: (context, index) {
                final alarm = controller.alarms[index];
                return AlarmCard(alarm: alarm);
              },
            );
      }),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await Get.to(() => AddAlarmScreen());
          if (result != null) {
            controller.addAlarm(result);
          }
        },
        child: Icon(Icons.add),
      ),
    );
  }
}
