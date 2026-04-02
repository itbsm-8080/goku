// To parse this JSON data, do
//
//     final dataHistoryFp = dataHistoryFpFromJson(jsonString);

import 'dart:convert';

DataHistoryFp dataHistoryFpFromJson(String str) =>
    DataHistoryFp.fromJson(json.decode(str));

String dataHistoryFpToJson(DataHistoryFp data) => json.encode(data.toJson());

class DataHistoryFp {
  DataHistoryFp({
    required this.nama,
    required this.qty,
    required this.harga,
    required this.disc,
  });

  String nama;
  dynamic qty;
  dynamic harga;
  dynamic disc;

  factory DataHistoryFp.fromJson(Map<String, dynamic> json) => DataHistoryFp(
      nama: json["Nama"],
      qty: json["Qty"],
      harga: json["harga"],
      disc: json["disc"]);

  Map<String, dynamic> toJson() =>
      {"Nama": nama, "Qty": qty, "harga": harga, "disc": disc};
}
