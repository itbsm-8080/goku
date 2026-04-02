// To parse this JSON data, do
//
//     final dataHistoryCustomer = dataHistoryCustomerFromJson(jsonString);

import 'dart:convert';

DataHistoryCustomer dataHistoryCustomerFromJson(String str) =>
    DataHistoryCustomer.fromJson(json.decode(str));

String dataHistoryCustomerToJson(DataHistoryCustomer data) =>
    json.encode(data.toJson());

class DataHistoryCustomer {
  DataHistoryCustomer({
    required this.faktur,
    required this.tanggal,
    required this.total,
  });

  String faktur;
  String tanggal;
  dynamic total;

  factory DataHistoryCustomer.fromJson(Map<String, dynamic> json) =>
      DataHistoryCustomer(
        faktur: json["Faktur"],
        tanggal: json["Tanggal"],
        total: json["Total"],
      );

  Map<String, dynamic> toJson() => {
        "Faktur": faktur,
        "Tanggal": tanggal,
        "Total": total,
      };
}
