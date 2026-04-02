// To parse this JSON data, do
//
//     final dataKaryawan = dataKaryawanFromJson(jsonString);

import 'dart:convert';

DataKaryawan dataKaryawanFromJson(String str) => DataKaryawan.fromJson(json.decode(str));

String dataKaryawanToJson(DataKaryawan data) => json.encode(data.toJson());

class DataKaryawan {
    DataKaryawan({
        required this.karNamasingkat,
        required this.karNama,
        required this.karJabatan,
        required this.slsKode,
        required this.karNik,
    });

    String karNamasingkat;
    String karNama;
    String karJabatan;
    String slsKode;
    String karNik;

    factory DataKaryawan.fromJson(Map<String, dynamic> json) => DataKaryawan(
        karNamasingkat: json["kar_namasingkat"],
        karNama: json["kar_nama"],
        karJabatan: json["kar_jabatan"],
        slsKode: json["sls_kode"],
        karNik: json["kar_nik"],
    );

    Map<String, dynamic> toJson() => {
        "kar_namasingkat": karNamasingkat,
        "kar_nama": karNama,
        "kar_jabatan": karJabatan,
        "sls_kode": slsKode,
        "kar_nik": karNik,
    };
}
