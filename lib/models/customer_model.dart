// To parse this JSON data, do
//
//     final dataCustomer = dataCustomerFromJson(jsonString);

import 'dart:convert';

DataCustomer dataCustomerFromJson(String str) => DataCustomer.fromJson(json.decode(str));

String dataCustomerToJson(DataCustomer data) => json.encode(data.toJson());

class DataCustomer {
    DataCustomer({
        required this.cusKode,
        required this.cusNama,
        required this.cusAlamat,
        required this.cusKota,
        required this.cusFax,
        required this.cusTelp,
        required this.cusCp,
        required this.cusEmail,
        required this.cusPiutang,
        required this.cusJcKode,
        required this.cusTop,
        required this.cusShipaddress,
        required this.cusNpwp,
        required this.cusNamanpwp,
        required this.cusAlamatnpwp,
        required this.cusKotanpwp,
        required this.dateCreate,
        required this.dateModified,
        required this.userCreate,
        required this.userModified,
        required this.cusCabang,
        required this.cusGcKode,
        required this.cusLocked,
    });

    String? cusKode;
    String cusNama;
    String? cusAlamat;
    dynamic cusKota;
    dynamic cusFax;
    dynamic cusTelp;
    dynamic cusCp;
    dynamic cusEmail;
    dynamic cusPiutang;
    String? cusJcKode;
    dynamic cusTop;
    String? cusShipaddress;
    dynamic cusNpwp;
    dynamic cusNamanpwp;
    dynamic cusAlamatnpwp;
    dynamic cusKotanpwp;
    dynamic dateCreate;
    dynamic dateModified;
    dynamic userCreate;
    dynamic userModified;
    String? cusCabang;
    String? cusGcKode;
    int cusLocked;

    factory DataCustomer.fromJson(Map<String, dynamic> json) => DataCustomer(
        cusKode: json["Cus_kode"],
        cusNama: json["Cus_nama"],
        cusAlamat: json["Cus_alamat"],
        cusKota: json["Cus_kota"],
        cusFax: json["Cus_fax"],
        cusTelp: json["Cus_telp"],
        cusCp: json["Cus_CP"],
        cusEmail: json["cus_email"],
        cusPiutang: json["Cus_piutang"],
        cusJcKode: json["cus_jc_kode"],
        cusTop: json["cus_top"],
        cusShipaddress: json["cus_shipaddress"],
        cusNpwp: json["cus_npwp"],
        cusNamanpwp: json["cus_namanpwp"],
        cusAlamatnpwp: json["cus_alamatnpwp"],
        cusKotanpwp: json["cus_kotanpwp"],
        dateCreate: json["date_create"],
        dateModified: json["date_modified"],
        userCreate: json["user_create"],
        userModified: json["user_modified"],
        cusCabang: json["cus_cabang"],
        cusGcKode: json["cus_gc_kode"],
        cusLocked: json["cus_locked"],
    );

    Map<String, dynamic> toJson() => {
        "Cus_kode": cusKode,
        "Cus_nama": cusNama,
        "Cus_alamat": cusAlamat,
        "Cus_kota": cusKota,
        "Cus_fax": cusFax,
        "Cus_telp": cusTelp,
        "Cus_CP": cusCp,
        "cus_email": cusEmail,
        "Cus_piutang": cusPiutang,
        "cus_jc_kode": cusJcKode,
        "cus_top": cusTop,
        "cus_shipaddress": cusShipaddress,
        "cus_npwp": cusNpwp,
        "cus_namanpwp": cusNamanpwp,
        "cus_alamatnpwp": cusAlamatnpwp,
        "cus_kotanpwp": cusKotanpwp,
        "date_create": dateCreate,
        "date_modified": dateModified,
        "user_create": userCreate,
        "user_modified": userModified,
        "cus_cabang": cusCabang,
        "cus_gc_kode": cusGcKode,
        "cus_locked": cusLocked,
    };

  @override
  String toString() => cusNama;
}
