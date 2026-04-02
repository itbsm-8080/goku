// To parse this JSON data, do
//
//     final dataHistoryRekap = dataHistoryRekapFromJson(jsonString);

import 'dart:convert';
import 'dart:typed_data';

DataHistoryRekap dataHistoryRekapFromJson(String str) =>
    DataHistoryRekap.fromJson(json.decode(str));

String dataHistoryRekapToJson(DataHistoryRekap data) =>
    json.encode(data.toJson());

class DataHistoryRekap {
  DataHistoryRekap(
      {required this.id,
      required this.customer,
      required this.cusNama,
      required this.tanggal,
      required this.latitude,
      required this.longitude,
      required this.catatan,
      required this.statusKirim,
      required this.jarak

      // required this.foto,
      });

  int id;
  String customer;
  String cusNama;
  String tanggal;
  String? latitude;
  String? longitude;
  String? catatan;
  int statusKirim;
  int jarak;
  // List foto;

  factory DataHistoryRekap.fromJson(Map<String, dynamic> json) =>
      DataHistoryRekap(
          id: json["id"],
          customer: json["customer"],
          cusNama: json["cus_nama"],
          tanggal: json["tanggal"],
          latitude: json["latitude"],
          longitude: json["longitude"],
          catatan: json["catatan"],
          statusKirim: json["status_kirim"],
          jarak: json["jarak"]
          // foto: Uint8List.fromList((json['foto']['data'] as List)
          //      .map((e) => e as int)
          //      .toList()),
          );

  Map<String, dynamic> toJson() => {
        "id": id,
        "customer": customer,
        "cus_nama": cusNama,
        "tanggal": tanggal,
        "latitude": latitude,
        "longitude": longitude,
        "catatan": catatan,
        "status_kirim": statusKirim,
        "jarak": jarak
        // "foto": foto,
      };
}
