// To parse this JSON data, do
//
//     final dataSetoran = dataSetoranFromJson(jsonString);

import 'dart:convert';

DataSetoran dataSetoranFromJson(String str) => DataSetoran.fromJson(json.decode(str));

String dataSetoranToJson(DataSetoran data) => json.encode(data.toJson());

class DataSetoran {
    DataSetoran({
        required this.nomorSetoran,
        required this.customer,
        required this.cusKode,
        required this.tanggal,
        required this.sales,
        required this.nilai,
    });

    String nomorSetoran;
    String customer;
    String? cusKode;
    String tanggal;
    String sales;
    String nilai;

    factory DataSetoran.fromJson(Map<String, dynamic> json) => DataSetoran(
        nomorSetoran: json["nomor_setoran"],
        customer: json["customer"],
        cusKode: json["cus_kode"],
        tanggal: json["tanggal"],
        sales: json["sales"],
        nilai: json["nilai"],
    );

    Map<String, dynamic> toJson() => {
        "nomor_setoran": nomorSetoran,
        "customer": customer,
        "cus_kode": cusKode,
        "tanggal": tanggal,
        "sales": sales,
        "nilai": nilai,
    };
}
