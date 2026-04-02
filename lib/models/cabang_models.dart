// To parse this JSON data, do
//
//     final dataCabang = dataCabangFromJson(jsonString);

import 'dart:convert';

DataCabang dataCabangFromJson(String str) => DataCabang.fromJson(json.decode(str));

String dataCabangToJson(DataCabang data) => json.encode(data.toJson());

class DataCabang {
    DataCabang({
        required this.id,
        required this.cabang,
        required this.dbase,
    });

    int id;
    String cabang;
    String dbase;

    factory DataCabang.fromJson(Map<String, dynamic> json) => DataCabang(
        id: json["id"],
        cabang: json["cabang"],
        dbase: json["dbase"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "cabang": cabang,
        "dbase": dbase,
    };
}
