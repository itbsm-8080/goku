import 'dart:convert';

import 'package:flutter/foundation.dart';

DataCapaianSales dataCapaianSalesFromJson(String str) => DataCapaianSales.fromJson(json.decode(str));

String dataCapaianSalesToJson(DataCapaianSales data) => json.encode(data.toJson());

class DataCapaianSales {
    DataCapaianSales({
        required this.salesman,
        required this.target,
        required this.total,
        required this.persentase,
    });

    String salesman;
    dynamic target;
    dynamic total;
    dynamic persentase;

    factory DataCapaianSales.fromJson(Map<String, dynamic> json) => DataCapaianSales(
        salesman: json["Salesman"],
        target: json["Target"],
        total: json["Total"].toDouble(),
        persentase: json["persentase"].toDouble(),
    );

    Map<String, dynamic> toJson() => {
        "Salesman": salesman,
        "Target": target,
        "Total": total,
        "persentase": persentase,
    };
}
