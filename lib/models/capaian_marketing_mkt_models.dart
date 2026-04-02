// To parse this JSON data, do
//
//     final dataCapaianMarketingbyMkt = dataCapaianMarketingbyMktFromJson(jsonString);

import 'dart:convert';

DataCapaianMarketingbyMkt dataCapaianMarketingbyMktFromJson(String str) =>
    DataCapaianMarketingbyMkt.fromJson(json.decode(str));

String dataCapaianMarketingbyMktToJson(DataCapaianMarketingbyMkt data) =>
    json.encode(data.toJson());

class DataCapaianMarketingbyMkt {
  DataCapaianMarketingbyMkt({
    required this.namaGrouppf,
    required this.qtyCapai,
    required this.realisasi,
    required this.qtyTarget,
    required this.target,
    required this.presentase,
  });

  String namaGrouppf;
  int qtyCapai;
  int realisasi;
  int qtyTarget;
  int target;
  dynamic presentase;

  factory DataCapaianMarketingbyMkt.fromJson(Map<String, dynamic> json) =>
      DataCapaianMarketingbyMkt(
        namaGrouppf: json["nama_grouppf"],
        qtyCapai: json["Qty_Capai"],
        realisasi: json["Realisasi"],
        qtyTarget: json["Qty_target"],
        target: json["Target"],
        presentase: json["presentase"].toDouble(),
      );

  Map<String, dynamic> toJson() => {
        "nama_grouppf": namaGrouppf,
        "Qty_Capai": qtyCapai,
        "Realisasi": realisasi,
        "Qty_target": qtyTarget,
        "Target": target,
        "presentase": presentase,
      };
}
