import 'dart:convert';

DataCapaianMarketing dataCapaianMarketingFromJson(String str) =>
    DataCapaianMarketing.fromJson(json.decode(str));

String dataCapaianMarketingToJson(DataCapaianMarketing data) =>
    json.encode(data.toJson());

class DataCapaianMarketing {
  DataCapaianMarketing({
    required this.marketing,
    required this.nama,
    required this.target,
    required this.realisasi,
    required this.persentase,
  });

  String marketing;
  String nama;
  dynamic target;
  dynamic realisasi;
  dynamic persentase;

  factory DataCapaianMarketing.fromJson(Map<String, dynamic> json) =>
      DataCapaianMarketing(
        marketing: json["marketing"],
        nama: json["Nama"],
        target: json["target"] == null ? 0 : json["target"],
        realisasi: json["Realisasi"],
        persentase: json["persentase"].toDouble(),
      );

  Map<String, dynamic> toJson() => {
        "marketing": marketing,
        "Nama": nama,
        "target": target,
        "Realisasi": realisasi,
        "persentase": persentase,
      };
}

// Tambahkan di file pencapaian_marketing_models.dart
DataCapaianCabang dataCapaianCabangFromJson(String str) =>
    DataCapaianCabang.fromJson(json.decode(str));

String dataCapaianCabangToJson(DataCapaianCabang data) =>
    json.encode(data.toJson());

class DataCapaianCabang {
  DataCapaianCabang({
    required this.cabang,
    required this.jumlahMarketing,
    required this.target,
    required this.realisasi,
    required this.persentase,
  });

  String cabang;
  int jumlahMarketing;
  dynamic target;
  dynamic realisasi;
  dynamic persentase;

  factory DataCapaianCabang.fromJson(Map<String, dynamic> json) =>
      DataCapaianCabang(
        cabang: json["cabang"] ?? "",
        jumlahMarketing: json["jumlah_marketing"] ?? 0,
        target: json["total_target"] == null ? 0 : json["total_target"],
        realisasi: json["total_realisasi"] == null ? 0 : json["total_realisasi"],
        persentase: json["persentase"] == null ? 0 : json["persentase"].toDouble(),
      );

  Map<String, dynamic> toJson() => {
    "cabang": cabang,
    "jumlah_marketing": jumlahMarketing,
    "total_target": target,
    "total_realisasi": realisasi,
    "persentase": persentase,
  };
}
