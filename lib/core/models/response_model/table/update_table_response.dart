// To parse this JSON data, do
//
//     final updateTableResponse = updateTableResponseFromJson(jsonString);

import 'dart:convert';

UpdateTableResponse updateTableResponseFromJson(String str) => UpdateTableResponse.fromJson(json.decode(str));

String updateTableResponseToJson(UpdateTableResponse data) => json.encode(data.toJson());

class UpdateTableResponse {
    Table? table;

    UpdateTableResponse({
        this.table,
    });

    factory UpdateTableResponse.fromJson(Map<String, dynamic> json) => UpdateTableResponse(
        table: json["table"] == null ? null : Table.fromJson(json["table"]),
    );

    Map<String, dynamic> toJson() => {
        "table": table?.toJson(),
    };
}

class Table {
    String? id;
    String? restaurantId;
    String? tableNumber;
    String? qrCode;
    String? location;
    String? status;
    int? capacity;
    DateTime? createdAt;
    DateTime? updatedAt;
    int? v;

    Table({
        this.id,
        this.restaurantId,
        this.tableNumber,
        this.qrCode,
        this.location,
        this.status,
        this.capacity,
        this.createdAt,
        this.updatedAt,
        this.v,
    });

    factory Table.fromJson(Map<String, dynamic> json) => Table(
        id: json["_id"],
        restaurantId: json["restaurantId"],
        tableNumber: json["tableNumber"],
        qrCode: json["qrCode"],
        location: json["location"],
        status: json["status"],
        capacity: json["capacity"],
        createdAt: json["createdAt"] == null ? null : DateTime.parse(json["createdAt"]),
        updatedAt: json["updatedAt"] == null ? null : DateTime.parse(json["updatedAt"]),
        v: json["__v"],
    );

    Map<String, dynamic> toJson() => {
        "_id": id,
        "restaurantId": restaurantId,
        "tableNumber": tableNumber,
        "qrCode": qrCode,
        "location": location,
        "status": status,
        "capacity": capacity,
        "createdAt": createdAt?.toIso8601String(),
        "updatedAt": updatedAt?.toIso8601String(),
        "__v": v,
    };
}
