class Alarm {
  final int id;
  final String title;
  final DateTime time;
  final bool isActive;
  final List<String> repeatDays;


  Alarm({
    required this.id,
    required this.title,
    required this.time,
    this.isActive = true,
    this.repeatDays=const [],
  });

  factory Alarm.fromJson(Map<String, dynamic> json) {
    return Alarm(
      id: json["id"],
      title: json["title"],
      time: DateTime.parse(json["time"]),
      isActive: json["isActive"] == 1,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "id": id ,
      "title": title,
      "time": time.toIso8601String(),
      "isActive": isActive ? 1 : 0,
    };
  }

  Alarm copyWith({
    int? id,
    String? title,
    DateTime? time,
    bool? isActive,
    List<String>? repeatDays,
  }) {
    return Alarm(
      id: id ?? this.id,
      title: title ?? this.title,
      time: time ?? this.time,
      isActive: isActive ?? this.isActive,
      repeatDays: repeatDays ?? this.repeatDays,

    );
  }
}
