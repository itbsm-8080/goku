// To parse this JSON data, do
//
//     final dataSalesman = dataSalesmanFromJson(jsonString);

import 'dart:convert';

DataSalesman dataSalesmanFromJson(String str) => DataSalesman.fromJson(json.decode(str));

String dataSalesmanToJson(DataSalesman data) => json.encode(data.toJson());

class DataSalesman {
    DataSalesman({
        required this.slsKode,
        required this.slsNama,
        required this.slsAlamat,
        required this.slsKota,
        required this.slsTelp,
        required this.slsTglmasuk,
        required this.dateCreate,
        required this.dateModified,
        required this.userCreate,
        required this.userModified,
        required this.slsCabang,
        required this.slsInsentif,
        required this.slsSpvKode,
    });

    String? slsKode;
    String slsNama;
    String? slsAlamat;
    String? slsKota;
    String? slsTelp;
    dynamic slsTglmasuk;
    dynamic dateCreate;
    dynamic dateModified;
    String? userCreate;
    String? userModified;
    String? slsCabang;
    int slsInsentif;
    dynamic slsSpvKode;

    factory DataSalesman.fromJson(Map<String, dynamic> json) => DataSalesman(
        slsKode: json["sls_kode"],
        slsNama: json["sls_nama"],
        slsAlamat: json["sls_alamat"],
        slsKota: json["sls_kota"],
        slsTelp: json["sls_telp"],
        slsTglmasuk: json["sls_tglmasuk"],
        dateCreate: json["date_create"],
        dateModified: json["date_modified"],
        userCreate: json["user_create"],
        userModified: json["user_modified"],
        slsCabang: json["sls_cabang"],
        slsInsentif: json["sls_insentif"],
        slsSpvKode: json["sls_spv_kode"],
    );

    Map<String, dynamic> toJson() => {
        "sls_kode": slsKode,
        "sls_nama": slsNama,
        "sls_alamat": slsAlamat,
        "sls_kota": slsKota,
        "sls_telp": slsTelp,
        "sls_tglmasuk": slsTglmasuk,
        "date_create": dateCreate,
        "date_modified": dateModified,
        "user_create": userCreate,
        "user_modified": userModified,
        "sls_cabang": slsCabang,
        "sls_insentif": slsInsentif,
        "sls_spv_kode": slsSpvKode,
    };

    @override
    String toString() => slsNama;
}
