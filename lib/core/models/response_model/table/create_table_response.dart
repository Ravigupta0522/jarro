// To parse this JSON data, do
//
//     final createTableResponse = createTableResponseFromJson(jsonString);

import 'dart:convert';

import 'package:vfoods/core/models/response_model/table/table_response.dart';

CreateTableResponse createTableResponseFromJson(String str) =>
    CreateTableResponse.fromJson(json.decode(str));

String createTableResponseToJson(CreateTableResponse data) =>
    json.encode(data.toJson());

class CreateTableResponse {
  TableModel? table;

  CreateTableResponse({
    this.table,
  });

  factory CreateTableResponse.fromJson(Map<String, dynamic> json) =>
      CreateTableResponse(
        table:
            json["table"] == null ? null : TableModel.fromJson(json["table"]),
      );

  Map<String, dynamic> toJson() => {
        "table": table?.toJson(),
      };
}
