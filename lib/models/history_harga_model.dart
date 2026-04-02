class HistoryHargaModel {
  final String brgKode;
  final String brgNama;
  final double fpdHarga;
  final double fpdDiscpr;
  final String fpTanggal;

  HistoryHargaModel({
    required this.brgKode,
    required this.brgNama,
    required this.fpdHarga,
    required this.fpdDiscpr,
    required this.fpTanggal,
  });

  factory HistoryHargaModel.fromJson(Map<String, dynamic> json) {
    return HistoryHargaModel(
      brgKode: json['brg_kode']?.toString() ?? '',
      brgNama: json['brg_nama']?.toString() ?? '',
      fpdHarga: double.tryParse(json['fpd_harga']?.toString() ?? '0') ?? 0,
      fpdDiscpr: double.tryParse(json['fpd_discpr']?.toString() ?? '0') ?? 0,
      fpTanggal: json['fp_tanggal']?.toString() ?? '',
    );
  }
}