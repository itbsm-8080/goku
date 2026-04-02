// To parse this JSON data, do
//
//     final dataPiutangCabang = dataPiutangCabangFromJson(jsonString);

import 'dart:convert';

DataPiutangCabang dataPiutangCabangFromJson(String str) =>
    DataPiutangCabang.fromJson(json.decode(str));

String dataPiutangCabangToJson(DataPiutangCabang data) =>
    json.encode(data.toJson());

class DataPiutangCabang {
  DataPiutangCabang({
    required this.slsNama,
    required this.total,
  });

  String slsNama;
  dynamic total;

  factory DataPiutangCabang.fromJson(Map<String, dynamic> json) =>
      DataPiutangCabang(
        slsNama: json["sls_nama"],
        total: json["Total"].toDouble(),
      );

  Map<String, dynamic> toJson() => {
        "sls_nama": slsNama,
        "Total": total,
      };
}
