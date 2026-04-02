import 'dart:convert';

class EstimasiHeader {
  final int eshId;
  final String eshSlsKode;
  final int eshPeriode;
  final int eshTahun;
  final int eshLock;

  EstimasiHeader({
    required this.eshId,
    required this.eshSlsKode,
    required this.eshPeriode,
    required this.eshTahun,
    required this.eshLock,
  });

  factory EstimasiHeader.fromJson(Map<String, dynamic> json) {
    return EstimasiHeader(
      eshId: json['esh_id'] ?? 0,
      eshSlsKode: json['esh_sls_kode'] ?? '',
      eshPeriode: json['esh_periode'] ?? 0,
      eshTahun: json['esh_tahun'] ?? 0,
      eshLock: json['esh_lock'] ?? 0,
    );
  }
}