// To parse this JSON data, do
//
//     final createTableRequest = createTableRequestFromJson(jsonString);


import 'dart:convert';

CreateTableRequest createTableRequestFromJson(String str) => CreateTableRequest.fromJson(json.decode(str));

String createTableRequestToJson(CreateTableRequest data) => json.encode(data.toJson());

class CreateTableRequest {
    String tableNumber;
    String qrCode;
    String location;
    String status;
    int capacity;

    CreateTableRequest({
        required this.tableNumber,
        required this.qrCode,
        required this.location,
        required this.status,
        required this.capacity,
    });

    factory CreateTableRequest.fromJson(Map<String, dynamic> json) => CreateTableRequest(
        tableNumber: json["tableNumber"],
        qrCode: json["qrCode"],
        location: json["location"],
        status: json["status"],
        capacity: json["capacity"],
    );

    Map<String, dynamic> toJson() => {
        "tableNumber": tableNumber,
        "qrCode": qrCode,
        "location": location,
        "status": status,
        "capacity": capacity,
    };
}
