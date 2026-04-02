// To parse this JSON data, do
//
//     final dataPiutangFp = dataPiutangFpFromJson(jsonString);

import 'dart:convert';

DataPiutangFp dataPiutangFpFromJson(String str) => DataPiutangFp.fromJson(json.decode(str));

String dataPiutangFpToJson(DataPiutangFp data) => json.encode(data.toJson());

class DataPiutangFp {
    DataPiutangFp({
        required this.nama,
        required this.qty,
    });

    String nama;
    int qty;

    factory DataPiutangFp.fromJson(Map<String, dynamic> json) => DataPiutangFp(
        nama: json["Nama"],
        qty: json["Qty"],
    );

    Map<String, dynamic> toJson() => {
        "Nama": nama,
        "Qty": qty,
    };
}
