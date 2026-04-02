// To parse required this JSON data, do
//
//     final dataRencanaKunjungan = dataRencanaKunjunganFromJson(jsonString);

import 'dart:convert';

DataRencanaKunjungan dataRencanaKunjunganFromJson(String str) => DataRencanaKunjungan.fromJson(json.decode(str));

String dataRencanaKunjunganToJson(DataRencanaKunjungan data) => json.encode(data.toJson());

class DataRencanaKunjungan {
    DataRencanaKunjungan({
        required this.mkId,
        required this.mkSlsNama,
        required this.mkCbgKode,
        required this.mkNama,
    });

    int mkId;
    String mkSlsNama;
    String mkCbgKode;
    String mkNama;

    factory DataRencanaKunjungan.fromJson(Map<String, dynamic> json) => DataRencanaKunjungan(
        mkId: json["mk_id"],
        mkSlsNama: json["mk_sls_nama"],
        mkCbgKode: json["mk_cbg_kode"],
        mkNama: json["mk_nama"],
    );

    Map<String, dynamic> toJson() => {
        "mk_id": mkId,
        "mk_sls_nama": mkSlsNama,
        "mk_cbg_kode": mkCbgKode,
        "mk_nama": mkNama,
    };
}
