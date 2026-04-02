// To parse this JSON data, do
//
//     final dataPf = dataPfFromJson(jsonString);

import 'dart:convert';

DataPf dataPfFromJson(String str) => DataPf.fromJson(json.decode(str));

String dataPfToJson(DataPf data) => json.encode(data.toJson());

class DataPf {
    DataPf({
        required this.grupPf,
        required this.nama,
        required this.hna,
    });

    String grupPf;
    String nama;
    int hna;

    factory DataPf.fromJson(Map<String, dynamic> json) => DataPf(
        grupPf: json["GrupPf"],
        nama: json["Nama"],
        hna: json["HNA"],
    );

    Map<String, dynamic> toJson() => {
        "GrupPf": grupPf,
        "Nama": nama,
        "HNA": hna,
    };
}
