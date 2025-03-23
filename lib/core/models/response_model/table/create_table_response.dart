// To parse this JSON data, do
//
//     final createTableResponse = createTableResponseFromJson(jsonString);

import 'dart:convert';

CreateTableResponse createTableResponseFromJson(String str) => CreateTableResponse.fromJson(json.decode(str));

String createTableResponseToJson(CreateTableResponse data) => json.encode(data.toJson());

class CreateTableResponse {
    Table? table;

    CreateTableResponse({
        this.table,
    });

    factory CreateTableResponse.fromJson(Map<String, dynamic> json) => CreateTableResponse(
        table: json["table"] == null ? null : Table.fromJson(json["table"]),
    );

    Map<String, dynamic> toJson() => {
        "table": table?.toJson(),
    };
}

class Table {
    String? restaurantId;
    String? tableNumber;
    String? qrCode;
    String? location;
    String? status;
    int? capacity;
    String? id;
    DateTime? createdAt;
    DateTime? updatedAt;
    int? v;

    Table({
        this.restaurantId,
        this.tableNumber,
        this.qrCode,
        this.location,
        this.status,
        this.capacity,
        this.id,
        this.createdAt,
        this.updatedAt,
        this.v,
    });

    factory Table.fromJson(Map<String, dynamic> json) => Table(
        restaurantId: json["restaurantId"],
        tableNumber: json["tableNumber"],
        qrCode: json["qrCode"],
        location: json["location"],
        status: json["status"],
        capacity: json["capacity"],
        id: json["_id"],
        createdAt: json["createdAt"] == null ? null : DateTime.parse(json["createdAt"]),
        updatedAt: json["updatedAt"] == null ? null : DateTime.parse(json["updatedAt"]),
        v: json["__v"],
    );

    Map<String, dynamic> toJson() => {
        "restaurantId": restaurantId,
        "tableNumber": tableNumber,
        "qrCode": qrCode,
        "location": location,
        "status": status,
        "capacity": capacity,
        "_id": id,
        "createdAt": createdAt?.toIso8601String(),
        "updatedAt": updatedAt?.toIso8601String(),
        "__v": v,
    };
}
