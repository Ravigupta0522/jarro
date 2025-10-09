// To parse this JSON data, do
//
//     final saveTokenResponse = saveTokenResponseFromJson(jsonString);

import 'dart:convert';

SaveTokenResponse saveTokenResponseFromJson(String str) =>
    SaveTokenResponse.fromJson(json.decode(str));

String saveTokenResponseToJson(SaveTokenResponse data) =>
    json.encode(data.toJson());

class SaveTokenResponse {
  String? message;
  Data? data;

  SaveTokenResponse({
    this.message,
    this.data,
  });

  factory SaveTokenResponse.fromJson(Map<String, dynamic> json) =>
      SaveTokenResponse(
        message: json["message"],
        data: json["data"] == null ? null : Data.fromJson(json["data"]),
      );

  Map<String, dynamic> toJson() => {
        "message": message,
        "data": data?.toJson(),
      };
}

class Data {
  String? id;
  String? platform;
  String? mobileNumber;
  int? v;
  Payload? payload;
  String? token;
  DateTime? updatedAt;

  Data({
    this.id,
    this.platform,
    this.mobileNumber,
    this.v,
    this.payload,
    this.token,
    this.updatedAt,
  });

  factory Data.fromJson(Map<String, dynamic> json) => Data(
        id: json["_id"],
        platform: json["platform"],
        mobileNumber: json["mobileNumber"],
        v: json["__v"],
        payload:
            json["payload"] == null ? null : Payload.fromJson(json["payload"]),
        token: json["token"],
        updatedAt: json["updatedAt"] == null
            ? null
            : DateTime.parse(json["updatedAt"]),
      );

  Map<String, dynamic> toJson() => {
        "_id": id,
        "platform": platform,
        "mobileNumber": mobileNumber,
        "__v": v,
        "payload": payload?.toJson(),
        "token": token,
        "updatedAt": updatedAt?.toIso8601String(),
      };
}

class Payload {
  String? deviceId;
  String? appVersion;
  String? customData;

  Payload({
    this.deviceId,
    this.appVersion,
    this.customData,
  });

  factory Payload.fromJson(Map<String, dynamic> json) => Payload(
        deviceId: json["deviceId"],
        appVersion: json["appVersion"],
        customData: json["customData"],
      );

  Map<String, dynamic> toJson() => {
        "deviceId": deviceId,
        "appVersion": appVersion,
        "customData": customData,
      };
}
