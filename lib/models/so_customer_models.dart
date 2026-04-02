// To parse this JSON data, do
//
//     final dataSoCustomer = dataSoCustomerFromJson(jsonString);

import 'dart:convert';

DataSoCustomer dataSoCustomerFromJson(String str) => DataSoCustomer.fromJson(json.decode(str));

String dataSoCustomerToJson(DataSoCustomer data) => json.encode(data.toJson());

class DataSoCustomer {
    DataSoCustomer({
        required this.cusKode,
        required this.cusNama,
    });

    String cusKode;
    String cusNama;

    factory DataSoCustomer.fromJson(Map<String, dynamic> json) => DataSoCustomer(
        cusKode: json["cus_kode"],
        cusNama: json["cus_nama"],
    );

    Map<String, dynamic> toJson() => {
        "cus_kode": cusKode,
        "cus_nama": cusNama,
    };
}
