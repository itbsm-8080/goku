// To parse this JSON data, do
//
//     final dataHistoryJualMkt = dataHistoryJualMktFromJson(jsonString);

import 'dart:convert';

DataHistoryJualMkt dataHistoryJualMktFromJson(String str) =>
    DataHistoryJualMkt.fromJson(json.decode(str));

String dataHistoryJualMktToJson(DataHistoryJualMkt data) =>
    json.encode(data.toJson());

class DataHistoryJualMkt {
  DataHistoryJualMkt({
    required this.brgKode,
    required this.brgNama,
    required this.qty,
  });

  int brgKode;
  String brgNama;
  int qty;

  factory DataHistoryJualMkt.fromJson(Map<String, dynamic> json) =>
      DataHistoryJualMkt(
        brgKode: json["brg_kode"],
        brgNama: json["brg_nama"],
        qty: json["Qty"],
      );

  Map<String, dynamic> toJson() => {
        "brg_kode": brgKode,
        "brg_nama": brgNama,
        "Qty": qty,
      };
}
