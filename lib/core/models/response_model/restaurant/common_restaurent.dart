import 'dart:convert';

/// =======================
/// Restaurant Common Model
/// =======================

CommonRestaurant commonRestaurentFromJson(String str) =>
    CommonRestaurant.fromJson(json.decode(str));

String commonRestaurentToJson(CommonRestaurant data) =>
    json.encode(data.toJson());

class CommonRestaurant {
  String? id;
  String? name;
  String? address;
  String? phone;
  String? ownerId;
  double? latitude;
  double? longitude;
  bool? status;
  String? logoUrl;
  OperatingHours? operatingHours;
  DateTime? createdAt;
  DateTime? updatedAt;
  int? v;

  CommonRestaurant({
    this.id,
    this.name,
    this.address,
    this.phone,
    this.ownerId,
    this.latitude,
    this.longitude,
    this.status,
    this.logoUrl,
    this.operatingHours,
    this.createdAt,
    this.updatedAt,
    this.v,
  });

  factory CommonRestaurant.fromJson(Map<String, dynamic> json) =>
      CommonRestaurant(
        id: json["_id"],
        name: json["name"],
        address: json["address"],
        phone: json["phone"],
        ownerId: json["ownerId"],
        latitude: json["latitude"]?.toDouble(),
        longitude: json["longitude"]?.toDouble(),
        status: json["status"],
        logoUrl: json["logoUrl"],
        operatingHours: json["operatingHours"] == null
            ? null
            : OperatingHours.fromJson(json["operatingHours"]),
        createdAt: json["createdAt"] == null
            ? null
            : DateTime.parse(json["createdAt"]),
        updatedAt: json["updatedAt"] == null
            ? null
            : DateTime.parse(json["updatedAt"]),
        v: json["__v"],
      );

  Map<String, dynamic> toJson() => {
        "_id": id,
        "name": name,
        "address": address,
        "phone": phone,
        "ownerId": ownerId,
        "latitude": latitude,
        "longitude": longitude,
        "status": status,
        "logoUrl": logoUrl,
        "operatingHours": operatingHours?.toJson(),
        "createdAt": createdAt?.toIso8601String(),
        "updatedAt": updatedAt?.toIso8601String(),
        "__v": v,
      };
}

/// =======================
/// Operating Hours Model
/// =======================

class OperatingHours {
  bool? is24x7;
  List<Schedule>? schedule;

  OperatingHours({
    this.is24x7,
    this.schedule,
  });

  factory OperatingHours.fromJson(Map<String, dynamic> json) => OperatingHours(
        is24x7: json["is24x7"],
        schedule: json["schedule"] == null
            ? []
            : List<Schedule>.from(
                json["schedule"].map((x) => Schedule.fromJson(x)),
              ),
      );

  Map<String, dynamic> toJson() => {
        "is24x7": is24x7,
        "schedule":
            schedule == null ? [] : schedule!.map((x) => x.toJson()).toList(),
      };
}

/// =======================
/// Schedule Model
/// =======================

class Schedule {
  String? id;
  String? day;
  bool? isOpen;
  String? openTime;
  String? closeTime;

  Schedule({
    this.id,
    this.day,
    this.isOpen,
    this.openTime,
    this.closeTime,
  });

  factory Schedule.fromJson(Map<String, dynamic> json) => Schedule(
        id: json["_id"],
        day: json["day"],
        isOpen: json["isOpen"],
        openTime: json["openTime"],
        closeTime: json["closeTime"],
      );

  Map<String, dynamic> toJson() => {
        "_id": id,
        "day": day,
        "isOpen": isOpen,
        "openTime": openTime,
        "closeTime": closeTime,
      };

  Schedule copyWith({
    String? id,
    String? day,
    bool? isOpen,
    String? openTime,
    String? closeTime,
  }) {
    return Schedule(
      id: id ?? this.id,
      day: day ?? this.day,
      isOpen: isOpen ?? this.isOpen,
      openTime: openTime ?? this.openTime,
      closeTime: closeTime ?? this.closeTime,
    );
  }
}
