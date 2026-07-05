// lib/services/astro_calculator_service.dart
import 'dart:math' as math;

import 'package:astronomia/astronomia.dart';
import 'package:astronomia/coord.dart' as coord;
import 'package:astronomia/elliptic.dart' as elliptic;
import 'package:astronomia/moonposition.dart' as moon;
import 'package:astronomia/nutation.dart' as nutation;
import 'package:astronomia/planetposition.dart';
import 'package:astronomia/solar.dart' as solar;
import 'package:lunar/lunar.dart';

import '../models/astro_result_model.dart';
import '../models/location_model.dart';
import 'mc_calculator.dart'; // 🌟 新增：引入天頂計算器

class AstroCalculatorService {
  static Future<AstroResultModel> calculate({
    required DateTime dateTime,
    required LocationModel location,
  }) async {
    // 1. 公曆格式化 (此時 dateTime 數值上是本地標準時間)
    String solarDate =
        '${dateTime.year}-${dateTime.month.toString().padLeft(2, '0')}-${dateTime.day.toString().padLeft(2, '0')} ${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';

    // 2. 農曆與四柱計算 (使用本地時間數值)
    Solar solarDateObj = Solar.fromDate(dateTime);
    Lunar lunar = solarDateObj.getLunar();

    String lunarDate =
        '${lunar.getYearInGanZhi()}年 ${lunar.getMonthInChinese()}月 ${lunar.getDayInChinese()}';

    String yearPillar = lunar.getYearInGanZhi();
    String monthPillar = lunar.getMonthInGanZhi();
    String dayPillar = lunar.getDayInGanZhi();
    String timePillar = lunar.getTimeInGanZhi();
    String fourPillars = '$yearPillar $monthPillar $dayPillar $timePillar';

    // 3. 天文計算
    // 🌟 核心修正：不信任 .toUtc()，根據經度手動計算真正的 UTC 時間數值
    int timeZoneOffsetHours = (location.longitude / 15.0).round();
    DateTime trueUtcTime = dateTime.subtract(
      Duration(hours: timeZoneOffsetHours),
    );

    double dayFraction =
        (trueUtcTime.hour +
            trueUtcTime.minute / 60.0 +
            trueUtcTime.second / 3600.0) /
        24.0;
    double jd = calendarGregorianToJD(
      trueUtcTime.year,
      trueUtcTime.month,
      trueUtcTime.day + dayFraction,
    );
    double t = j2000Century(jd);

    Map<String, double> longitudes = {};

    // (1) 太陽黃經
    double sunLon = solar.apparentLongitude(t);
    longitudes['太陽：'] = _normalizeDegree(toDeg(sunLon));

    // (2) 月亮黃經 - 🌟 移除錯誤的 4.3 度與章動修正，直接使用精確位置
    var moonPos = moon.position(jd);
    double moonLon = moonPos.lon;
    longitudes['月亮：'] = _normalizeDegree(toDeg(moonLon));

    // (3) 其他行星黃經
    final earth = Planet(planetEarth);
    final planets = {
      '水星：': Planet(planetMercury),
      '金星：': Planet(planetVenus),
      '火星：': Planet(planetMars),
      '木星：': Planet(planetJupiter),
      '土星：': Planet(planetSaturn),
      '天王星：': Planet(planetUranus),
      '海王星：': Planet(planetNeptune),
    };

    double eps = nutation.meanObliquity(t);
    double sinEps = math.sin(eps);
    double cosEps = math.cos(eps);

    planets.forEach((name, planet) {
      var eqPos = elliptic.position(planet, earth, jd);
      var eclPos = coord.eqToEcl(eqPos.ra, eqPos.dec, sinEps, cosEps);
      longitudes[name] = _normalizeDegree(toDeg(eclPos.lon));
    });

    // (3-1) 冥王星計算 - 使用 Meeus 精確算法 (地心視黃經)
    //不顯示冥王星
    longitudes['冥王星：'] = _calculatePlutoGeocentricLongitude(jd);

    // (4) 天頂 (MC) 計算 -  使用專門的 MCCalculator
    double mc = MCCalculator.computeMCFromDateTime(
      utcDateTime: trueUtcTime,
      longitude: location.longitude,
    );
    longitudes['天頂：'] = _normalizeDegree(mc);

    return AstroResultModel(
      solarDate: solarDate,
      lunarDate: lunarDate,
      fourPillars: fourPillars,
      planetaryLongitudes: longitudes,
    );
  }

  // 🌟 輔助方法：計算均時差 (Equation of Time)
  static double getEquationOfTime(DateTime utcDate) {
    DateTime startOfYear = DateTime.utc(utcDate.year, 1, 1);
    int dayOfYear = utcDate.difference(startOfYear).inDays + 1;

    double hour = utcDate.hour + utcDate.minute / 60.0;
    double gamma = 2 * math.pi / 365 * (dayOfYear - 1 + (hour - 12) / 24);

    double eqtime =
        229.18 *
        (0.000075 +
            0.001868 * math.cos(gamma) -
            0.032077 * math.sin(gamma) -
            0.014615 * math.cos(2 * gamma) -
            0.040849 * math.sin(2 * gamma));

    return eqtime;
  }

  // ── 冥王星擾動項係數表 ──────────────────
  static const List<List<double>> _plutoTerms = [
    [0, 0, 1, -19799805, 19850055, -5452852, -14974862, 66865439, 68951812],
    [0, 0, 2, 897144, -4954829, 3527812, 1672790, -11827535, -332538],
    [0, 0, 3, 611149, 1211027, -1050748, 327647, 1593179, -1438890],
    [0, 0, 4, -341243, -189585, 178690, -292153, -18444, 483220],
    [0, 0, 5, 129287, -34992, 18763, 100326, -65977, -85431],
    [0, 0, 6, -38164, 30893, -30594, -25209, 31174, -6032],
    [0, 1, -1, 20442, -9987, 4878, 11714, -22608, -6723],
    [0, 1, 0, -4063, -9610, 952, -3451, -2689, -8246],
    [0, 1, 1, -6016, -2689, 4030, 7340, -9799, -5175],
    [0, 1, 2, -3956, 3039, 682, 477, -5849, -4492],
    [0, 1, 3, -667, 304, 714, 500, 965, -1280],
    [0, 2, -2, 1276, -1181, 519, -1015, 1814, -513],
    [0, 2, -1, 1152, -1819, 1415, -479, 2225, -67],
    [0, 2, 0, 632, -994, 256, -307, 578, -649],
    [0, 2, 1, -70, 468, -42, -90, -17, -85],
    [1, -1, 0, -56, -90, -67, -42, -116, -89],
    [1, -1, 1, -35, -162, -247, -165, -13, -167],
    [1, 0, -3, -56, 45, -3, -3, -7, -5],
    [1, 0, -2, -47, -198, 31, 44, -5, -95],
    [1, 0, -1, 2040, 459, -147, 148, 12, 367],
    [1, 0, 0, 19, -338, -17, -53, 0, 0],
    [1, 0, 1, -13, 83, -45, -7, 0, 0],
    [1, 0, 2, -12, 80, -4, -6, 0, 0],
    [1, 0, 3, 14, -12, 10, -5, 0, 0],
    [1, 0, 4, 12, -21, 0, -7, 0, 0],
    [1, 1, -2, -14, 18, 1, -2, 0, 0],
    [1, 1, -1, -12, 17, 0, -1, 0, 0],
    [1, 1, 0, -4, -6, 7, 0, 0, 0],
    [1, 1, 1, -7, -3, 1, 1, 0, 0],
    [2, 0, 0, -14, -12, -2, -3, 0, 0],
    [2, 0, 1, 4, 10, -3, 1, 0, 0],
    [2, 0, 2, 5, 2, 0, 2, 0, 0],
    [3, 0, -2, -3, -4, 1, 0, 0, 0],
    [3, 0, -1, 3, 3, -1, 1, 0, 0],
    [3, 0, 0, 2, 2, 1, -1, 0, 0],
  ];

  static const double _L0 = 240.2346;

  static double _calculatePlutoGeocentricLongitude(double jd) {
    final T = (jd - 2451545.0) / 36525.0;
    double earthLon = 100.46645 + 36000.76983 * T + 0.0003032 * T * T;
    earthLon = _normalizeDegree(earthLon);

    double plutoLon = _calculatePlutoHeliocentricLongitude(jd);

    double earthRad = 1.0;
    double plutoRad = 39.5;

    double earthX = earthRad * math.cos(toRad(earthLon));
    double earthY = earthRad * math.sin(toRad(earthLon));

    double plutoX = plutoRad * math.cos(toRad(plutoLon));
    double plutoY = plutoRad * math.sin(toRad(plutoLon));

    double relX = plutoX - earthX;
    double relY = plutoY - earthY;

    double geoLon = toDeg(math.atan2(relY, relX));
    return _normalizeDegree(geoLon);
  }

  static double _calculatePlutoHeliocentricLongitude(double jd) {
    final T = (jd - 2451545.0) / 36525.0;
    final J = 34.35 + 3034.9057 * T;
    final S = 50.08 + 1222.1138 * T;
    final P = 238.96 + 144.9600 * T;

    double sumL = 0;
    for (final t in _plutoTerms) {
      final alpha = toRad(t[0] * J + t[1] * S + t[2] * P);
      final sinA = math.sin(alpha);
      final cosA = math.cos(alpha);
      sumL += t[3] * sinA + t[4] * cosA;
    }

    double L = _L0 + 144.9600 * T + sumL * 1e-6;
    return _normalizeDegree(L);
  }

  // 🌟 修正：天頂計算 (直接接收真正的 UTC 時間，使用 IAU 2006 精確公式)
  static double _calculateMidheaven(DateTime trueUtcTime, double longitude) {
    int year = trueUtcTime.year;
    int month = trueUtcTime.month;
    int day = trueUtcTime.day;
    double hour =
        trueUtcTime.hour +
        trueUtcTime.minute / 60.0 +
        trueUtcTime.second / 3600.0;

    int y = year;
    int m = month;
    if (m <= 2) {
      y -= 1;
      m += 12;
    }
    int a = (y / 100).floor();
    int b = 2 - a + (a / 4).floor();

    double jd =
        (365.25 * (y + 4716)).floor() +
        (30.6001 * (m + 1)).floor() +
        day +
        hour / 24.0 +
        b -
        1524.5;

    double T = (jd - 2451545.0) / 36525.0;

    // IAU 2006 GMST 公式
    double gmst =
        280.46061837 +
        360.98564736629 * (jd - 2451545.0) +
        0.000387933 * T * T -
        T * T * T / 38710000.0;

    gmst = ((gmst % 360) + 360) % 360;

    double lst = gmst + longitude;
    lst = ((lst % 360) + 360) % 360;

    double epsilon =
        23.439291111 -
        0.013004167 * T -
        0.0000001639 * T * T +
        0.0000005036 * T * T * T;

    double ramcRad = toRad(lst);
    double epsRad = toRad(epsilon);

    double sinRamc = math.sin(ramcRad);
    double cosRamc = math.cos(ramcRad);

    double mc = toDeg(math.atan2(sinRamc, cosRamc / math.cos(epsRad)));
    mc = _normalizeDegree(mc);

    return mc;
  }

  static double _normalizeDegree(double deg) {
    deg = deg % 360;
    if (deg < 0) deg += 360;
    return deg;
  }

  static double toDeg(double rad) {
    return rad * 180.0 / math.pi;
  }

  static double toRad(double deg) {
    return deg * math.pi / 180.0;
  }

  static String getZodiacSign(double longitude) {
    longitude = _normalizeDegree(longitude);

    const List<String> signs = [
      '戌白羊',
      '酉金牛',
      '申雙子',
      '未巨蟹',
      '午獅子',
      '巳處女',
      '辰天秤',
      '卯天蠍',
      '寅射手',
      '丑摩羯',
      '子水瓶',
      '亥雙魚',
    ];

    int signIndex = (longitude / 30).floor();
    double degreeInSign = longitude % 30;
    int degrees = degreeInSign.floor();
    int minutes = ((degreeInSign - degrees) * 60).round();

    if (minutes == 60) {
      degrees += 1;
      minutes = 0;
    }

    return '${signs[signIndex]} ${degrees}°${minutes.toString().padLeft(2, '0')}\'';
  }

  // 🌟 修正：判斷行星是否逆行 (接收本地時間和經度，內部手動計算 UTC)
  static bool isRetrograde(
    String planetKey,
    DateTime localTime,
    double longitude,
  ) {
    if (planetKey == '太陽：' || planetKey == '月亮：') return false;

    // 🌟 核心修正：根據經度手動計算真正的 UTC 時間
    int timeZoneOffsetHours = (longitude / 15.0).round();
    DateTime trueUtcTime = localTime.subtract(
      Duration(hours: timeZoneOffsetHours),
    );

    int daysToCompare;
    if (planetKey == '冥王星：') {
      daysToCompare = 10;
    } else if (planetKey == '海王星：' || planetKey == '天王星：') {
      daysToCompare = 5;
    } else {
      daysToCompare = 1;
    }

    double dayFraction =
        (trueUtcTime.hour +
            trueUtcTime.minute / 60.0 +
            trueUtcTime.second / 3600.0) /
        24.0;
    double jd1 = calendarGregorianToJD(
      trueUtcTime.year,
      trueUtcTime.month,
      trueUtcTime.day + dayFraction,
    );

    double jdBefore = jd1 - daysToCompare / 2;
    double jdAfter = jd1 + daysToCompare / 2;

    double lonBefore = _calculateSinglePlanetLongitude(planetKey, jdBefore);
    double lonAfter = _calculateSinglePlanetLongitude(planetKey, jdAfter);

    double diff = lonAfter - lonBefore;

    if (diff > 180) diff -= 360;
    if (diff < -180) diff += 360;

    double dailyChange = diff / daysToCompare;
    double threshold = (planetKey == '冥王星：') ? 0.001 : 0.01;

    return dailyChange < -threshold;
  }

  static double _calculateSinglePlanetLongitude(String planetKey, double jd) {
    if (planetKey == '冥王星：') {
      return _calculatePlutoGeocentricLongitude(jd);
    }
    final earth = Planet(planetEarth);
    final planets = {
      '水星：': Planet(planetMercury),
      '金星：': Planet(planetVenus),
      '火星：': Planet(planetMars),
      '木星：': Planet(planetJupiter),
      '土星：': Planet(planetSaturn),
      '天王星：': Planet(planetUranus),
      '海王星：': Planet(planetNeptune),
    };

    if (!planets.containsKey(planetKey)) return 0;

    double t = j2000Century(jd);
    double eps = nutation.meanObliquity(t);
    double sinEps = math.sin(eps);
    double cosEps = math.cos(eps);

    var eqPos = elliptic.position(planets[planetKey]!, earth, jd);
    var eclPos = coord.eqToEcl(eqPos.ra, eqPos.dec, sinEps, cosEps);

    return _normalizeDegree(toDeg(eclPos.lon));
  }
}
