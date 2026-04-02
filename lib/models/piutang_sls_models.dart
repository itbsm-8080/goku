// To parse this JSON data, do
//
//     final dataPiutangSls = dataPiutangSlsFromJson(jsonString);

import 'dart:convert';

DataPiutangSls dataPiutangSlsFromJson(String str) => DataPiutangSls.fromJson(json.decode(str));

String dataPiutangSlsToJson(DataPiutangSls data) => json.encode(data.toJson());

class DataPiutangSls {
    DataPiutangSls({
        required this.customer,
        required this.total,
    });

    String customer;
    dynamic total;

    factory DataPiutangSls.fromJson(Map<String, dynamic> json) => DataPiutangSls(
        customer: json["Customer"],
        total: json["Total"],
    );

    Map<String, dynamic> toJson() => {
        "Customer": customer,
        "Total": total,
    };
}
