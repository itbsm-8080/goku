import 'dart:convert';

DataSoHdr dataSoHdrFromJson(String str) => DataSoHdr.fromJson(json.decode(str));

String dataSoHdrToJson(DataSoHdr data) => json.encode(data.toJson());

class DataSoHdr {
    DataSoHdr({
        required this.soNomor,
        required this.soTanggal,
        required this.soCusKode,
        required this.cusNama,
        required this.soStatuskirim,
        required this.soStatuseksekusi,
    });

    String soNomor;
    String soTanggal;
    String? soCusKode;
    String cusNama;
    int soStatuskirim;
    int soStatuseksekusi;

    factory DataSoHdr.fromJson(Map<String, dynamic> json) => DataSoHdr(
        soNomor: json["so_nomor"],
        soTanggal: json["so_tanggal"],
        soCusKode: json["so_cus_kode"],
        cusNama: json["cus_nama"],
        soStatuskirim: json["so_statuskirim"],
        soStatuseksekusi: json["so_statuseksekusi"]
    );

    Map<String, dynamic> toJson() => {
        "so_nomor": soNomor,
        "so_tanggal": soTanggal,
        "so_cus_kode": soCusKode,
        "cus_nama": cusNama,
        "so_statuskirim": soStatuskirim,
        "so_statuseksekusi": soStatuseksekusi
    };
}
