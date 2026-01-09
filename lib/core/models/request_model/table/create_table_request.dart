// To parse this JSON data, do
//
//     final createTableRequest = createTableRequestFromJson(jsonString);

import 'dart:convert';

CreateTableRequest createTableRequestFromJson(String str) =>
    CreateTableRequest.fromJson(json.decode(str));

String createTableRequestToJson(CreateTableRequest data) =>
    json.encode(data.toJson());

class CreateTableRequest {
  String tableNumber;
  String? location;
  String status;
  int capacity;
  double? pricePerHour;
  List<String>? amenities;

  CreateTableRequest({
    required this.tableNumber,
    this.location,
    required this.status,
    required this.capacity,
    this.pricePerHour,
    this.amenities,
  });

  factory CreateTableRequest.fromJson(Map<String, dynamic> json) =>
      CreateTableRequest(
        tableNumber: json["tableNumber"],
        location: json["location"],
        status: json["status"],
        capacity: json["capacity"],
        pricePerHour: json["pricePerHour"]?.toDouble(),
        amenities: json["amenities"] == null
            ? []
            : List<String>.from(json["amenities"]!.map((x) => x)),
      );

  Map<String, dynamic> toJson() => {
        "tableNumber": tableNumber,
        "location": location,
        "status": status,
        "capacity": capacity,
        if (pricePerHour != null) "pricePerHour": pricePerHour,
        "amenities": amenities,
      };
}
