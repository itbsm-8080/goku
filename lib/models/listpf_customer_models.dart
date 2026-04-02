// To parse this JSON data, do
//
//     final dataListPfCustomer = dataListPfCustomerFromJson(jsonString);

import 'dart:convert';

DataListPfCustomer dataListPfCustomerFromJson(String str) => DataListPfCustomer.fromJson(json.decode(str));

String dataListPfCustomerToJson(DataListPfCustomer data) => json.encode(data.toJson());

class DataListPfCustomer {
    DataListPfCustomer({
        required this.customer,
        required this.nilai,
    });

    String customer;
    int nilai;

    factory DataListPfCustomer.fromJson(Map<String, dynamic> json) => DataListPfCustomer(
        customer: json["Customer"],
        nilai: json["Nilai"],
    );

    Map<String, dynamic> toJson() => {
        "Customer": customer,
        "Nilai": nilai,
    };
}
