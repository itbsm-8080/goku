// To parse this JSON data, do
//
//     final dataHistoryJualCabang = dataHistoryJualCabangFromJson(jsonString);

import 'dart:convert';

DataHistoryJualCabang dataHistoryJualCabangFromJson(String str) => DataHistoryJualCabang.fromJson(json.decode(str));

String dataHistoryJualCabangToJson(DataHistoryJualCabang data) => json.encode(data.toJson());

class DataHistoryJualCabang {
    DataHistoryJualCabang({
        required this.salesman,
        required this.total,
    });

    String salesman;
    dynamic total;

    factory DataHistoryJualCabang.fromJson(Map<String, dynamic> json) => DataHistoryJualCabang(
        salesman: json["salesman"],
        total: json["Total"].toDouble(),
    );

    Map<String, dynamic> toJson() => {
        "salesman": salesman,
        "Total": total,
    };
}
