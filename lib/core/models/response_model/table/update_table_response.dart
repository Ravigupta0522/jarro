// To parse this JSON data, do
//
//     final updateTableResponse = updateTableResponseFromJson(jsonString);

import 'dart:convert';

import 'package:vfoods/core/models/response_model/table/table_response.dart';

UpdateTableResponse updateTableResponseFromJson(String str) =>
    UpdateTableResponse.fromJson(json.decode(str));

String updateTableResponseToJson(UpdateTableResponse data) =>
    json.encode(data.toJson());

class UpdateTableResponse {
  TableModel? table;

  UpdateTableResponse({
    this.table,
  });

  factory UpdateTableResponse.fromJson(Map<String, dynamic> json) =>
      UpdateTableResponse(
        table:
            json["table"] == null ? null : TableModel.fromJson(json["table"]),
      );

  Map<String, dynamic> toJson() => {
        "table": table?.toJson(),
      };
}
