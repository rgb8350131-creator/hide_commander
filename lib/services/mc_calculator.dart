// lib/services/mc_calculator.dart
import 'dart:math' as math;

/// 天頂 (Midheaven / MC) 精確計算
///
/// 計算流程：
/// 1. 出生日期時間 (需為 UT 世界時) -> 儒略日 (JD)
/// 2. JD -> 格林威治平恆星時 GMST (IAU 1982 公式)
/// 3. 計算章動 Δψ, Δε -> 修正得真恆星時 GAST (Equation of Equinoxes)
/// 4. GAST + 地理經度 -> 當地恆星時 RAMC (子午線赤經)
/// 5. 計算真黃赤交角 ε (平均值 IAU2006 + 章動修正)
/// 6. MC = atan2( sin(RAMC), cos(RAMC) × cos(ε) )
class MCCalculator {
  static const double _deg2rad = math.pi / 180.0;
  static const double _rad2deg = 180.0 / math.pi;

  /// 計算儒略日 (Julian Day)，輸入為 UT 世界時
  static double julianDay(
      int year,
      int month,
      int day,
      int hour,
      int minute,
      double second,
      ) {
    double dayFraction = hour / 24.0 + minute / 1440.0 + second / 86400.0;
    double y = year.toDouble();
    double m = month.toDouble();
    if (m <= 2) {
      y -= 1;
      m += 12;
    }
    double a = (y / 100).floorToDouble();
    double b = 2 - a + (a / 4).floorToDouble(); // 格里曆修正
    double jd = (365.25 * (y + 4716)).floorToDouble() +
        (30.6001 * (m + 1)).floorToDouble() +
        day +
        dayFraction +
        b -
        1524.5;
    return jd;
  }

  /// 由 JD 計算儒略世紀數 T (以 J2000.0 為基準: JD 2451545.0)
  static double julianCenturies(double jd) => (jd - 2451545.0) / 36525.0;

  /// 格林威治平恆星時 GMST (單位:度)，IAU 1982 公式
  static double gmstDegrees(double jd) {
    double t = julianCenturies(jd);
    double gmst = 280.46061837 +
        360.98564736629 * (jd - 2451545.0) +
        0.000387933 * t * t -
        (t * t * t) / 38710000.0;
    return _normalizeDegrees(gmst);
  }

  /// 簡化章動計算，回傳 [Δψ (經度章動), Δε (交角章動)]，單位:度
  static List<double> nutation(double t) {
    double omega = _normalizeDegrees(125.04452 - 1934.136261 * t);
    double lSun = _normalizeDegrees(280.4665 + 36000.7698 * t);
    double lMoon = _normalizeDegrees(218.3165 + 481267.8813 * t);

    double omegaR = omega * _deg2rad;
    double lSunR = lSun * _deg2rad;
    double lMoonR = lMoon * _deg2rad;

    // Δψ (經度章動, 角秒)
    double dPsi = -17.20 * math.sin(omegaR) -
        1.32 * math.sin(2 * lSunR) -
        0.23 * math.sin(2 * lMoonR) +
        0.21 * math.sin(2 * omegaR);

    // Δε (交角章動, 角秒)
    double dEps = 9.20 * math.cos(omegaR) +
        0.57 * math.cos(2 * lSunR) +
        0.10 * math.cos(2 * lMoonR) -
        0.09 * math.cos(2 * omegaR);

    return [dPsi / 3600.0, dEps / 3600.0]; // 轉換成度
  }

  /// 真黃赤交角 (平均值 IAU2006 + 章動修正)，單位:度
  static double obliquity(double t, {bool applyNutation = true}) {
    double seconds = 21.448 - 46.8150 * t - 0.00059 * t * t + 0.001813 * t * t * t;
    double meanObliquity = 23.0 + 26.0 / 60.0 + seconds / 3600.0;

    if (!applyNutation) return meanObliquity;

    List<double> nut = nutation(t);
    return meanObliquity + nut[1];
  }

  /// 計算 RAMC (當地子午線赤經，含真恆星時修正)，單位:度
  static double ramc(double jd, double geoLongitude) {
    double t = julianCenturies(jd);
    double gmst = gmstDegrees(jd);
    List<double> nut = nutation(t);
    double eps = obliquity(t);

    // 分點方程 (Equation of Equinoxes)：把平恆星時修正為真恆星時
    double equationOfEquinoxes = nut[0] * math.cos(eps * _deg2rad);
    double gast = gmst + equationOfEquinoxes;
    double localSiderealDeg = gast + geoLongitude;

    return _normalizeDegrees(localSiderealDeg);
  }

  /// 核心公式：由 RAMC 與黃赤交角計算天頂 MC 黃道經度 (0~360度)
  static double calculateMC(double ramcDeg, double obliquityDeg) {
    double ramcRad = ramcDeg * _deg2rad;
    double epsRad = obliquityDeg * _deg2rad;

    double y = math.sin(ramcRad);
    double x = math.cos(ramcRad) * math.cos(epsRad);
    double mcRad = math.atan2(y, x);

    return _normalizeDegrees(mcRad * _rad2deg);
  }

  /// 主函式：輸入出生日期時間 (UT) 與地理經度，輸出天頂 MC 黃道經度
  static double computeMC({
    required int year,
    required int month,
    required int day,
    required int hour,
    required int minute,
    double second = 0,
    required double geoLongitude, // 東經正, 西經負
  }) {
    double jd = julianDay(year, month, day, hour, minute, second);
    double t = julianCenturies(jd);
    double ramcDeg = ramc(jd, geoLongitude);
    double eps = obliquity(t);

    return calculateMC(ramcDeg, eps);
  }

  /// 把黃道經度 (0~360) 轉成「星座 + 度分秒」方便顯示
  static String toZodiacString(double eclipticLongitude) {
    const signs = [
      '牡羊座', '金牛座', '雙子座', '巨蟹座', '獅子座', '處女座',
      '天秤座', '天蠍座', '射手座', '摩羯座', '水瓶座', '雙魚座'
    ];

    int signIndex = (eclipticLongitude / 30).floor() % 12;
    double degInSign = eclipticLongitude % 30;
    int deg = degInSign.floor();
    double minFloat = (degInSign - deg) * 60;
    int min = minFloat.floor();
    int sec = ((minFloat - min) * 60).round();

    return '${signs[signIndex]} $deg°$min\'$sec"';
  }

  static double _normalizeDegrees(double deg) {
    double d = deg % 360.0;
    if (d < 0) d += 360.0;
    return d;
  }

  /// 🌟 便捷方法：從 DateTime (UT) 計算天頂
  static double computeMCFromDateTime({
    required DateTime utcDateTime,
    required double longitude,
  }) {
    return computeMC(
      year: utcDateTime.year,
      month: utcDateTime.month,
      day: utcDateTime.day,
      hour: utcDateTime.hour,
      minute: utcDateTime.minute,
      second: utcDateTime.second + utcDateTime.millisecond / 1000.0,
      geoLongitude: longitude,
    );
  }
} // <--- 🌟 請確保這個大括號有被複製到！它用來關閉 class MCCalculator