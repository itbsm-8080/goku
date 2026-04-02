// To parse this JSON data, do
//
//     final dataListProduk = dataListProdukFromJson(jsonString);

import 'dart:convert';

DataListProduk dataListProdukFromJson(String str) =>
    DataListProduk.fromJson(json.decode(str));

String dataListProdukToJson(DataListProduk data) => json.encode(data.toJson());

class DataListProduk {
  DataListProduk({
    required this.brgKode,
    required this.brgNama,
    required this.tanggal,
    required this.lastCost,
  });

  int brgKode;
  String brgNama;
  String tanggal;
  dynamic lastCost;

  factory DataListProduk.fromJson(Map<String, dynamic> json) => DataListProduk(
        brgKode: json["brg_kode"],
        brgNama: json["brg_nama"],
        tanggal: json["Tanggal"],
        lastCost: json["LAST_COST"],
      );

  Map<String, dynamic> toJson() => {
        "brg_kode": brgKode,
        "brg_nama": brgNama,
        "Tanggal": tanggal,
        "LAST_COST": lastCost,
      };
}
