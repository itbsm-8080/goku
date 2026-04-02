// To parse this JSON data, do
//
//     final dataHistoryJualSales = dataHistoryJualSalesFromJson(jsonString);

import 'dart:convert';

DataHistoryJualSales dataHistoryJualSalesFromJson(String str) => DataHistoryJualSales.fromJson(json.decode(str));

String dataHistoryJualSalesToJson(DataHistoryJualSales data) => json.encode(data.toJson());

class DataHistoryJualSales {
    DataHistoryJualSales({
        required this.cusNama,
        required this.total,
    });

    String cusNama;
    dynamic total;

    factory DataHistoryJualSales.fromJson(Map<String, dynamic> json) => DataHistoryJualSales(
        cusNama: json["cus_nama"],
        total: json["Total"],
    );

    Map<String, dynamic> toJson() => {
        "cus_nama": cusNama,
        "Total": total,
    };
}
