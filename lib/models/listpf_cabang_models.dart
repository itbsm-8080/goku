// To parse this JSON data, do
//
//     final dataListPfCabang = dataListPfCabangFromJson(jsonString);

import 'dart:convert';

DataListPfCabang dataListPfCabangFromJson(String str) => DataListPfCabang.fromJson(json.decode(str));

String dataListPfCabangToJson(DataListPfCabang data) => json.encode(data.toJson());

class DataListPfCabang {
    DataListPfCabang({
        required this.cabang,
        required this.nilai,
    });

    String cabang;
    int nilai;

    factory DataListPfCabang.fromJson(Map<String, dynamic> json) => DataListPfCabang(
        cabang: json["Cabang"],
        nilai: json["Nilai"],
    );

    Map<String, dynamic> toJson() => {
        "Cabang": cabang,
        "Nilai": nilai,
    };
}
