class EstimasiDetail {
  final int esdEshId;
  final String kodeCustomer;
  final String namaCustomer;
  int targetSales;
  final int avgSales;
  int estimasiSales;

  EstimasiDetail({
    required this.esdEshId,
    required this.kodeCustomer,
    required this.namaCustomer,
    required this.targetSales,
    required this.avgSales,
    required this.estimasiSales,
  });

  factory EstimasiDetail.fromJson(Map<String, dynamic> json) {
    return EstimasiDetail(
      esdEshId: json['esd_esh_id'] ?? 0,
      kodeCustomer: json['esd_cus_kode'] ?? '',
      namaCustomer: json['nama_customer'] ?? '',
      targetSales: json['esd_targetsales'] ?? 0,
      avgSales: json['avg_sales'] ?? 0,
      estimasiSales: json['esd_estimasisales'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'esd_esh_id': esdEshId,
      'esd_cus_kode': kodeCustomer,
      'esd_targetsales': targetSales,
      'esd_estimasisales': estimasiSales,
    };
  }
}