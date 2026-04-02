import 'dart:convert';

DataSoDtl dataSoDtlFromJson(String str) => DataSoDtl.fromJson(json.decode(str));

String dataSoDtlToJson(DataSoDtl data) => json.encode(data.toJson());

class DataSoDtl {
    DataSoDtl({
        required this.sodSoNomor,
        required this.brgNama,
        required this.sodBrgKode,
        required this.sodBrgSatuan,
        required this.sodQty,
    });

    String? sodSoNomor;
    String brgNama;
    int sodBrgKode;
    String sodBrgSatuan;
    int? sodQty;

    factory DataSoDtl.fromJson(Map<String, dynamic> json) => DataSoDtl(
        sodSoNomor: json["sod_so_nomor"],
        brgNama: json["brg_nama"],
        sodBrgKode: json["sod_brg_kode"],
        sodBrgSatuan: json["sod_brg_satuan"],
        sodQty: json["sod_qty"],
    );

    Map<String, dynamic> toJson() => {
        "sod_so_nomor": sodSoNomor,
        "brg_nama": brgNama,
        "sod_brg_kode": sodBrgKode,
        "sod_brg_satuan": sodBrgSatuan,
        "sod_qty": sodQty,
    };
}
