class ProjectCapaian {
  final String salesman;
  final double target;
  final double total;
  final double persentase;

  ProjectCapaian({
    required this.salesman,
    required this.target,
    required this.total,
    required this.persentase,
  });

  factory ProjectCapaian.fromJson(Map<String, dynamic> json) {
    return ProjectCapaian(
      salesman: json['salesman'] ?? '',
      target: (json['target'] ?? 0).toDouble(),
      total: (json['total'] ?? 0).toDouble(),
      persentase: (json['persentase'] ?? 0).toDouble(),
    );
  }
}