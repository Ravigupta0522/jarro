// To parse this JSON data, do
//
//     final getTableResponse = getTableResponseFromJson(jsonString);

import 'dart:convert';

TableResponse getTableResponseFromJson(String str) =>
    TableResponse.fromJson(json.decode(str));

String getTableResponseToJson(TableResponse data) => json.encode(data.toJson());

class TableResponse {
  List<TableModel>? tables;
  int? page;
  int? limit;
  int? totalTables;
  int? totalPages;

  TableResponse({
    this.tables,
    this.page,
    this.limit,
    this.totalTables,
    this.totalPages,
  });

  factory TableResponse.fromJson(Map<String, dynamic> json) => TableResponse(
        tables: json["tables"] == null
            ? []
            : List<TableModel>.from(
                json["tables"]!.map((x) => TableModel.fromJson(x))),
        page: json["page"],
        limit: json["limit"],
        totalTables: json["totalTables"],
        totalPages: json["totalPages"],
      );

  Map<String, dynamic> toJson() => {
        "tables": tables == null
            ? []
            : List<dynamic>.from(tables!.map((x) => x.toJson())),
        "page": page,
        "limit": limit,
        "totalTables": totalTables,
        "totalPages": totalPages,
      };
}

class TableModel {
  String? id;
  String? restaurantId;
  String? tableNumber;
  String? qrCode;
  String? qrCodeUrl;
  String? location;
  String? status;
  int? capacity;
  double? pricePerHour;
  List<String>? amenities;
  DateTime? createdAt;
  DateTime? updatedAt;
  int? v;

  TableModel({
    this.id,
    this.restaurantId,
    this.tableNumber,
    this.qrCode,
    this.qrCodeUrl,
    this.location,
    this.status,
    this.capacity,
    this.pricePerHour,
    this.amenities,
    this.createdAt,
    this.updatedAt,
    this.v,
  });

  factory TableModel.fromJson(Map<String, dynamic> json) => TableModel(
        id: json["_id"],
        restaurantId: json["restaurantId"],
        tableNumber: json["tableNumber"],
        qrCode: json["qrCode"],
        qrCodeUrl: json["qrCodeUrl"],
        location: json["location"],
        status: json["status"],
        capacity: json["capacity"],
        pricePerHour: json["pricePerHour"]?.toDouble(),
        amenities: json["amenities"] == null
            ? []
            : List<String>.from(json["amenities"]!.map((x) => x)),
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
        "restaurantId": restaurantId,
        "tableNumber": tableNumber,
        "qrCode": qrCode,
        "qrCodeUrl": qrCodeUrl,
        "location": location,
        "status": status,
        "capacity": capacity,
        "pricePerHour": pricePerHour,
        "amenities": amenities == null
            ? []
            : List<dynamic>.from(amenities!.map((x) => x)),
        "createdAt": createdAt?.toIso8601String(),
        "updatedAt": updatedAt?.toIso8601String(),
        "__v": v,
      };
}
