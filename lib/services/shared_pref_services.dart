import 'dart:convert';

import 'package:alarms_app/model/alarm_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AlarmStorage {
  static const String _key = "alarms";

  static Future<void> saveAlarm(List<Alarm> alarms) async {
    final pref = await SharedPreferences.getInstance();
    final jsonList = alarms.map((a) => a.toJson()).toList();
    pref.setString(_key, jsonEncode(jsonList));
  }

  static Future<List<Alarm>> loadAlarm() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_key);
    if (jsonString == null) return [];
    final List decoded = jsonDecode(jsonString);
    return decoded.map((a) => Alarm.fromJson(a)).toList();
  }
}
