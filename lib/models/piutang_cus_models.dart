// To parse this JSON data, do
//
//     final dataPiutangCus = dataPiutangCusFromJson(jsonString);

import 'dart:convert';

DataPiutangCus dataPiutangCusFromJson(String str) => DataPiutangCus.fromJson(json.decode(str));

String dataPiutangCusToJson(DataPiutangCus data) => json.encode(data.toJson());

class DataPiutangCus {
    DataPiutangCus({
        required this.nomor,
        required this.tanggal,
        required this.total,
    });

    String nomor;
    String tanggal;
    dynamic total;

    factory DataPiutangCus.fromJson(Map<String, dynamic> json) => DataPiutangCus(
        nomor: json["Nomor"],
        tanggal: json["Tanggal"],
        total: json["Total"].toDouble(),
    );

    Map<String, dynamic> toJson() => {
        "Nomor": nomor,
        "Tanggal": tanggal,
        "Total": total,
    };
}
