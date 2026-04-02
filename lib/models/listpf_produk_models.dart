// To parse this JSON data, do
//
//     final dataListPfProduk = dataListPfProdukFromJson(jsonString);

import 'dart:convert';

DataListPfProduk dataListPfProdukFromJson(String str) => DataListPfProduk.fromJson(json.decode(str));

String dataListPfProdukToJson(DataListPfProduk data) => json.encode(data.toJson());

class DataListPfProduk {
    DataListPfProduk({
        required this.nama,
        required this.qty,
        required this.nilai,
    });

    String nama;
    int qty;
    int nilai;

    factory DataListPfProduk.fromJson(Map<String, dynamic> json) => DataListPfProduk(
        nama: json["Nama"],
        qty: json["Qty"],
        nilai: json["Nilai"],
    );

    Map<String, dynamic> toJson() => {
        "Nama": nama,
        "Qty": qty,
        "Nilai": nilai,
    };
}
