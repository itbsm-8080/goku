// To parse this JSON data, do
//
//     final dataHistoryRekapMgr = dataHistoryRekapMgrFromJson(jsonString);

import 'dart:convert';

DataHistoryRekapMgr dataHistoryRekapMgrFromJson(String str) => DataHistoryRekapMgr.fromJson(json.decode(str));

String dataHistoryRekapMgrToJson(DataHistoryRekapMgr data) => json.encode(data.toJson());

class DataHistoryRekapMgr {
    DataHistoryRekapMgr({
        required this.karNama,
        required this.kunjungan,
    });

    String karNama;
    int kunjungan;

    factory DataHistoryRekapMgr.fromJson(Map<String, dynamic> json) => DataHistoryRekapMgr(
        karNama: json["kar_nama"],
        kunjungan: json["kunjungan"],
    );

    Map<String, dynamic> toJson() => {
        "kar_nama": karNama,
        "kunjungan": kunjungan,
    };
}
