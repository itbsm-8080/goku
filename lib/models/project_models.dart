class DataProject {
  String pjNomor;
  String pjTanggal;
  String pjUser;
  String pjCusKode;
  String cusNama;
  String pjStatus;
  int? pjKdGrouppf;
  String? namaGrouppf;
  String? pjHasil;

  DataProject({
    required this.pjNomor,
    required this.pjTanggal,
    required this.pjUser,
    required this.pjCusKode,
    required this.cusNama,
    required this.pjStatus,
    this.pjKdGrouppf,
    this.namaGrouppf,
    this.pjHasil,
  });

  factory DataProject.fromJson(Map<String, dynamic> json) => DataProject(
    pjNomor: json["pj_nomor"] ?? "",
    pjTanggal: json["pj_tanggal"] ?? "",
    pjUser: json["pj_user"] ?? "",
    pjCusKode: json["pj_cus_kode"] ?? "",
    cusNama: json["cus_nama"] ?? "",
    pjStatus: json["pj_status"] ?? "OPEN",
    pjKdGrouppf: int.tryParse(json["pj_kd_grouppf"]?.toString() ?? ""),
    namaGrouppf: json["nama_grouppf"],
    pjHasil: json["pj_hasil"],
  );

  Map<String, dynamic> toJson() => {
    "pj_nomor": pjNomor,
    "pj_tanggal": pjTanggal,
    "pj_user": pjUser,
    "pj_cus_kode": pjCusKode,
    "cus_nama": cusNama,
    "pj_status": pjStatus,
    "pj_kd_grouppf": pjKdGrouppf,
    "nama_grouppf": namaGrouppf,
    "pj_hasil": pjHasil,
  };
}

class DataGroupPF {
  int kodeGrouppf;
  String namaGrouppf;
  double hnaGrouppf;

  DataGroupPF({
    required this.kodeGrouppf,
    required this.namaGrouppf,
    required this.hnaGrouppf,
  });

  factory DataGroupPF.fromJson(Map<String, dynamic> json) => DataGroupPF(
    kodeGrouppf: json["kode_grouppf"] ?? 0,
    namaGrouppf: json["nama_grouppf"] ?? "",
    hnaGrouppf: double.tryParse(json["hna_grouppf"]?.toString() ?? "0") ?? 0,
  );

  Map<String, dynamic> toJson() => {
    "kode_grouppf": kodeGrouppf,
    "nama_grouppf": namaGrouppf,
    "hna_grouppf": hnaGrouppf,
  };
}