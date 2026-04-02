// To parse this JSON data, do
//
//     final dataJabatan = dataJabatanFromJson(jsonString);

import 'dart:convert';

DataJabatan dataJabatanFromJson(String str) => DataJabatan.fromJson(json.decode(str));

String dataJabatanToJson(DataJabatan data) => json.encode(data.toJson());

class DataJabatan {
    DataJabatan({
        required this.nm_jabat,
    });

    String nm_jabat;

    factory DataJabatan.fromJson(Map<String, dynamic> json) => DataJabatan(
        nm_jabat: json["nm_jabat"],
    );

    Map<String, dynamic> toJson() => {
        "nm_jabat": nm_jabat,
    };
}
