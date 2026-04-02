// To parse this JSON data, do
//
//     final dataUnit = dataUnitFromJson(jsonString);

import 'dart:convert';

DataUnit dataUnitFromJson(String str) => DataUnit.fromJson(json.decode(str));

String dataUnitToJson(DataUnit data) => json.encode(data.toJson());

class DataUnit {
    DataUnit({
        required this.kdUnit,
        required this.nmUnit,
        required this.dbase,
        required this.cabang,
    });

    String kdUnit;
    String nmUnit;
    String dbase;
    String cabang;

    factory DataUnit.fromJson(Map<String, dynamic> json) => DataUnit(
        kdUnit: json["kd_unit"],
        nmUnit: json["nm_unit"],
        dbase: json["dbase"],
        cabang: json["cabang"],
    );

    Map<String, dynamic> toJson() => {
        "kd_unit": kdUnit,
        "nm_unit": nmUnit,
        "dbase": dbase,
        "cabang": cabang,
    };
}
