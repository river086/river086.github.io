class PspSystem {
  const PspSystem({
    required this.totalProjects,
    required this.completedProjects,
    required this.totalTasks,
    required this.completedTasks,
    required this.totalHoursTracked,
    required this.productivityScore,
    required this.qualityScore,
    required this.defectRate,
    required this.consultingIncome,
    required this.monthsSinceLastConsult,
  });

  static const initial = PspSystem(
    totalProjects: 0,
    completedProjects: 0,
    totalTasks: 0,
    completedTasks: 0,
    totalHoursTracked: 0,
    productivityScore: 50,
    qualityScore: 50,
    defectRate: 15.0,
    consultingIncome: 0,
    monthsSinceLastConsult: 99,
  );

  final int totalProjects;
  final int completedProjects;
  final int totalTasks;
  final int completedTasks;
  final double totalHoursTracked;
  final double productivityScore;
  final double qualityScore;
  final double defectRate;
  final double consultingIncome;
  final int monthsSinceLastConsult;

  PspSystem copyWith({
    int? totalProjects,
    int? completedProjects,
    int? totalTasks,
    int? completedTasks,
    double? totalHoursTracked,
    double? productivityScore,
    double? qualityScore,
    double? defectRate,
    double? consultingIncome,
    int? monthsSinceLastConsult,
  }) =>
      PspSystem(
        totalProjects: totalProjects ?? this.totalProjects,
        completedProjects: completedProjects ?? this.completedProjects,
        totalTasks: totalTasks ?? this.totalTasks,
        completedTasks: completedTasks ?? this.completedTasks,
        totalHoursTracked: totalHoursTracked ?? this.totalHoursTracked,
        productivityScore: productivityScore ?? this.productivityScore,
        qualityScore: qualityScore ?? this.qualityScore,
        defectRate: defectRate ?? this.defectRate,
        consultingIncome: consultingIncome ?? this.consultingIncome,
        monthsSinceLastConsult: monthsSinceLastConsult ?? this.monthsSinceLastConsult,
      );
}
