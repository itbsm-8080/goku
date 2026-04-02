// To parse this JSON data, do
//
//     final detailRekap = detailRekapFromJson(jsonString);

import 'dart:convert';
import 'dart:typed_data';

DetailRekap detailRekapFromJson(String str) => DetailRekap.fromJson(json.decode(str));

String detailRekapToJson(DetailRekap data) => json.encode(data.toJson());

class DetailRekap {
    DetailRekap({
        required this.id,
        required this.cusKode,
        required this.latitude,
        required this.longitude,
        required this.tanggal,
        required this.foto,
        required this.user,
        required this.keperluan,
        required this.note,
        required this.isDetail,
        required this.perusahaan,
    });

    int id;
    String? cusKode;
    String? latitude;
    String? longitude;
    String? tanggal;
    List foto;
    String? user;
    String? keperluan;
    String? note;
    int isDetail;
    dynamic perusahaan;

    factory DetailRekap.fromJson(Map<String, dynamic> json) => DetailRekap(
        id: json["id"],
        cusKode: json["cus_kode"],
        latitude: json["latitude"],
        longitude: json["longitude"],
        tanggal: json["tanggal"],
        foto: Uint8List.fromList((json['foto']['data'] as List)
             .map((e) => e as int)
             .toList()),
        user: json["user"],
        keperluan: json["keperluan"],
        note: json["note"],
        isDetail: json["isDetail"],
        perusahaan: json["perusahaan"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "cus_kode": cusKode,
        "latitude": latitude,
        "longitude": longitude,
        "tanggal": tanggal,
        "foto": foto,
        "user": user,
        "keperluan": keperluan,
        "note": note,
        "isDetail": isDetail,
        "perusahaan": perusahaan,
    };
}

