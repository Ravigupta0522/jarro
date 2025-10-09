// To parse this JSON data, do
//
//     final saveTokenRequest = saveTokenRequestFromJson(jsonString);

import 'dart:convert';

SaveTokenRequest saveTokenRequestFromJson(String str) =>
    SaveTokenRequest.fromJson(json.decode(str));

String saveTokenRequestToJson(SaveTokenRequest data) =>
    json.encode(data.toJson());

class SaveTokenRequest {
  String? mobileNumber;
  String? token;
  String? platform;
  Payload? payload;

  SaveTokenRequest({
    this.mobileNumber,
    this.token,
    this.platform,
    this.payload,
  });

  factory SaveTokenRequest.fromJson(Map<String, dynamic> json) =>
      SaveTokenRequest(
        mobileNumber: json["mobileNumber"],
        token: json["token"],
        platform: json["platform"],
        payload:
            json["payload"] == null ? null : Payload.fromJson(json["payload"]),
      );

  Map<String, dynamic> toJson() => {
        "mobileNumber": mobileNumber,
        "token": token,
        "platform": platform,
        "payload": payload?.toJson(),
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
