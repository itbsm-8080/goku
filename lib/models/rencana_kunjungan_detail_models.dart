// To parse this JSON data, do
//
//     final dataRencanaKunjunganDetail = dataRencanaKunjunganDetailFromJson(jsonString);

import 'dart:convert';

DataRencanaKunjunganDetail dataRencanaKunjunganDetailFromJson(String str) => DataRencanaKunjunganDetail.fromJson(json.decode(str));

String dataRencanaKunjunganDetailToJson(DataRencanaKunjunganDetail data) => json.encode(data.toJson());

class DataRencanaKunjunganDetail {
    DataRencanaKunjunganDetail({
        required this.id,
        required this.mkdMkId,
        required this.mkdCusKode,
        required this.cusNama,

    });

    int id;
    int mkdMkId;
    String mkdCusKode;
    String cusNama;

    factory DataRencanaKunjunganDetail.fromJson(Map<String, dynamic> json) => DataRencanaKunjunganDetail(
        id: json["id"],
        mkdMkId: json["mkd_mk_id"],
        mkdCusKode: json["mkd_cus_kode"],
        cusNama: json["Cus_nama"],

    );

    Map<String, dynamic> toJson() => {
        "id": id.toString(),
        "mkd_mk_id": mkdMkId,
        "mkd_cus_kode": mkdCusKode,
        "Cus_nama":cusNama,
    };
}
