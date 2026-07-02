class AstroResultModel {
  final String solarDate; // 公曆
  final String lunarDate; // 陰曆
  // final String lunarDay; // 陰曆初幾
  final String fourPillars; // 四柱 (年月日時)
  final Map<String, double>
  planetaryLongitudes; // 行星黃經

  AstroResultModel({
    required this.solarDate,
    required this.lunarDate,
    // required this.lunarDay,
    required this.fourPillars,
    required this.planetaryLongitudes,
  });
}
