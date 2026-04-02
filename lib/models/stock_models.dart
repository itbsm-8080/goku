// To parse this JSON data, do
//
//     final dataStock = dataStockFromJson(jsonString);

import 'dart:convert';

DataStock dataStockFromJson(String str) => DataStock.fromJson(json.decode(str));

String dataStockToJson(DataStock data) => json.encode(data.toJson());

class DataStock {
    DataStock({
        required this.brgKode,
        required this.brgNama,
        required this.brgSatuan,
        required this.stockBarang,
    });

    int brgKode;
    String brgNama;
    String brgSatuan;
    dynamic stockBarang;

    factory DataStock.fromJson(Map<String, dynamic> json) => DataStock(
        brgKode: json["brg_kode"],
        brgNama: json["brg_nama"],
        brgSatuan: json['brg_satuan'],
        stockBarang: json["stock_barang"],
    );

    Map<String, dynamic> toJson() => {
        "brg_kode": brgKode,
        "brg_nama": brgNama,
        "brg_satuan": brgSatuan,
        "stock_barang": stockBarang,
    };
}
