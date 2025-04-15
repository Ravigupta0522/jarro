// To parse this JSON data, do
//
//     final createMenuRequest = createMenuRequestFromJson(jsonString);


import 'dart:convert';

CreateMenuRequest createMenuRequestFromJson(String str) => CreateMenuRequest.fromJson(json.decode(str));

String createMenuRequestToJson(CreateMenuRequest data) => json.encode(data.toJson());

class CreateMenuRequest {
    String name;
    String address;
    String phone;
    double latitude;
    double longitude;

    CreateMenuRequest({
        required this.name,
        required this.address,
        required this.phone,
        required this.latitude,
        required this.longitude,
    });

    factory CreateMenuRequest.fromJson(Map<String, dynamic> json) => CreateMenuRequest(
        name: json["name"],
        address: json["address"],
        phone: json["phone"],
        latitude: json["latitude"]?.toDouble(),
        longitude: json["longitude"]?.toDouble(),
    );

    Map<String, dynamic> toJson() => {
        "name": name,
        "address": address,
        "phone": phone,
        "latitude": latitude,
        "longitude": longitude,
    };
}
