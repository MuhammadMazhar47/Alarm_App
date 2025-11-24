import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controller/AlarmController.dart';
import 'home_alarm_screen.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    Future.delayed(const Duration(seconds: 2), () {
      Get.off(() => HomeScreen());
    });
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: Colors.purple),
            SizedBox(height: 20),
            Text("Loading...", style: TextStyle(color: Colors.white)),
          ],
        ),
      ),
    );
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  Future<void> initializeApp() async {
    await Future.delayed(const Duration(seconds: 2));
    final controller = Get.put(AlarmController());
    await controller.loadAlarms();
  }

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Alarm',
      home: FutureBuilder(
        future: initializeApp(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Scaffold(
              backgroundColor: Colors.black,
              body: Center(
                child: CircularProgressIndicator(color: Colors.purple),
              ),
            );
          } else if (snapshot.hasError) {
            return Scaffold(
              body: Center(child: Text("Error: ${snapshot.error}")),
            );
          } else {
            return HomeScreen();
          }
        },
      ),
    );
  }
}
