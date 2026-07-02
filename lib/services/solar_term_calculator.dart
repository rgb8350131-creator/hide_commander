// lib/services/solar_term_calculator.dart

class SolarTermCalculator {
  /// 二十四節氣對應的太陽黃經（度）
  /// 每個節氣嚴格佔據 15 度
  static const List<Map<String, dynamic>>
  solarTerms = [
    {
      'name': '春分',
      'longitude': 0.0,
      'isYangDun': true,
    },
    {
      'name': '清明',
      'longitude': 15.0,
      'isYangDun': true,
    },
    {
      'name': '穀雨',
      'longitude': 30.0,
      'isYangDun': true,
    },
    {
      'name': '立夏',
      'longitude': 45.0,
      'isYangDun': true,
    },
    {
      'name': '小滿',
      'longitude': 60.0,
      'isYangDun': true,
    },
    {
      'name': '芒種',
      'longitude': 75.0,
      'isYangDun': true,
    },
    {
      'name': '夏至',
      'longitude': 90.0,
      'isYangDun': false,
    },
    {
      'name': '小暑',
      'longitude': 105.0,
      'isYangDun': false,
    },
    {
      'name': '大暑',
      'longitude': 120.0,
      'isYangDun': false,
    },
    {
      'name': '立秋',
      'longitude': 135.0,
      'isYangDun': false,
    },
    {
      'name': '處暑',
      'longitude': 150.0,
      'isYangDun': false,
    },
    {
      'name': '白露',
      'longitude': 165.0,
      'isYangDun': false,
    },
    {
      'name': '秋分',
      'longitude': 180.0,
      'isYangDun': false,
    },
    {
      'name': '寒露',
      'longitude': 195.0,
      'isYangDun': false,
    },
    {
      'name': '霜降',
      'longitude': 210.0,
      'isYangDun': false,
    },
    {
      'name': '立冬',
      'longitude': 225.0,
      'isYangDun': false,
    },
    {
      'name': '小雪',
      'longitude': 240.0,
      'isYangDun': false,
    },
    {
      'name': '大雪',
      'longitude': 255.0,
      'isYangDun': false,
    },
    {
      'name': '冬至',
      'longitude': 270.0,
      'isYangDun': true,
    },
    {
      'name': '小寒',
      'longitude': 285.0,
      'isYangDun': true,
    },
    {
      'name': '大寒',
      'longitude': 300.0,
      'isYangDun': true,
    },
    {
      'name': '立春',
      'longitude': 315.0,
      'isYangDun': true,
    },
    {
      'name': '雨水',
      'longitude': 330.0,
      'isYangDun': true,
    },
    {
      'name': '驚蟄',
      'longitude': 345.0,
      'isYangDun': true,
    },
  ];

  // ========================================
  // 🌟 新增：九宮卦氣旺衰（飛盤鳴法）
  // ========================================

  /// 八節對應的「當令宮位」
  static const Map<String, int>
  _jieqiToWangPalace = {
    '冬至': 1,
    '立春': 8,
    '春分': 3,
    '立夏': 4,
    '夏至': 9,
    '立秋': 2,
    '秋分': 7,
    '立冬': 6,
  };

  /// 後天八卦順時針順序
  static const List<int> _clockwiseOrder = [
    1,
    8,
    3,
    4,
    9,
    2,
    7,
    6,
  ];

  /// 卦氣旺衰八態順序（老師指定）
  static const List<String>
  _wangShuaiStates = [
    '旺',
    '相',
    '胎',
    '沒',
    '死',
    '囚',
    '休',
    '廢',
  ];

  /// 根據太陽黃經取得當前所屬「八節」
  static String getJieqiFromLongitude(
    double lon,
  ) {
    lon = lon % 360;
    if (lon < 0) lon += 360;
    // 八節：冬至270, 立春315, 春分0, 立夏45, 夏至90, 立秋135, 秋分180, 立冬225
    if (lon >= 270 && lon < 315)
      return '冬至';
    if (lon >= 315 && lon < 360)
      return '立春';
    if (lon >= 0 && lon < 45) return '春分';
    if (lon >= 45 && lon < 90) return '立夏';
    if (lon >= 90 && lon < 135) return '夏至';
    if (lon >= 135 && lon < 180)
      return '立秋';
    if (lon >= 180 && lon < 225)
      return '秋分';
    if (lon >= 225 && lon < 270)
      return '立冬';
    return '冬至';
  }

  /// 🌟 核心：根據太陽黃經，計算九宮卦氣旺衰
  static Map<int, String>
  calculateWangShuai(
    double solarLongitude,
  ) {
    String jieqi = getJieqiFromLongitude(
      solarLongitude,
    );
    int wangPalace =
        _jieqiToWangPalace[jieqi] ?? 1;
    int startIndex = _clockwiseOrder
        .indexOf(wangPalace);

    Map<int, String> result = {};
    for (int i = 0; i < 8; i++) {
      int palace =
          _clockwiseOrder[(startIndex + i) %
              8];
      result[palace] = _wangShuaiStates[i];
    }
    // 🌟 修改：中五宮旺衰固定為 '胎休'
    result[5] = '胎';
    return result;
  }

  /// 傳統三元換局對照表（根据您的口诀）
  /// 格式：{'name': 節氣名, 'upper': 上元局數, 'middle': 中元局數, 'lower': 下元局數}
  static const List<Map<String, dynamic>>
  juTable = [
    // 陽遁
    {
      'name': '冬至',
      'upper': 1,
      'middle': 7,
      'lower': 4,
    },
    {
      'name': '小寒',
      'upper': 2,
      'middle': 8,
      'lower': 5,
    },
    {
      'name': '大寒',
      'upper': 3,
      'middle': 9,
      'lower': 6,
    },
    {
      'name': '立春',
      'upper': 8,
      'middle': 5,
      'lower': 2,
    },
    {
      'name': '雨水',
      'upper': 9,
      'middle': 6,
      'lower': 3,
    },
    {
      'name': '驚蟄',
      'upper': 1,
      'middle': 7,
      'lower': 4,
    },
    {
      'name': '春分',
      'upper': 3,
      'middle': 9,
      'lower': 6,
    },
    {
      'name': '清明',
      'upper': 4,
      'middle': 1,
      'lower': 7,
    },
    {
      'name': '穀雨',
      'upper': 5,
      'middle': 2,
      'lower': 8,
    },
    {
      'name': '立夏',
      'upper': 4,
      'middle': 1,
      'lower': 7,
    },
    {
      'name': '小滿',
      'upper': 5,
      'middle': 2,
      'lower': 8,
    },
    {
      'name': '芒種',
      'upper': 6,
      'middle': 3,
      'lower': 9,
    },
    // 陰遁
    {
      'name': '夏至',
      'upper': 9,
      'middle': 3,
      'lower': 6,
    },
    {
      'name': '小暑',
      'upper': 8,
      'middle': 2,
      'lower': 5,
    },
    {
      'name': '大暑',
      'upper': 7,
      'middle': 1,
      'lower': 4,
    },
    {
      'name': '立秋',
      'upper': 2,
      'middle': 5,
      'lower': 8,
    },
    {
      'name': '處暑',
      'upper': 1,
      'middle': 4,
      'lower': 7,
    },
    {
      'name': '白露',
      'upper': 9,
      'middle': 3,
      'lower': 6,
    },
    {
      'name': '秋分',
      'upper': 7,
      'middle': 1,
      'lower': 4,
    },
    {
      'name': '寒露',
      'upper': 6,
      'middle': 9,
      'lower': 3,
    },
    {
      'name': '霜降',
      'upper': 5,
      'middle': 8,
      'lower': 2,
    },
    {
      'name': '立冬',
      'upper': 6,
      'middle': 9,
      'lower': 3,
    },
    {
      'name': '小雪',
      'upper': 5,
      'middle': 8,
      'lower': 2,
    },
    {
      'name': '大雪',
      'upper': 4,
      'middle': 7,
      'lower': 1,
    },
  ];

  /// 🌟 核心起局：根據太陽黃經計算遁甲局數（嚴格區間法）
  static Map<String, dynamic>
  calculateJuByLongitude(
    double solarLongitude,
  ) {
    // 1. 標準化黃經到 0-360 範圍 (處理負數或超過360的情況)
    solarLongitude =
        (solarLongitude % 360 + 360) % 360;

    // 2. 嚴格根據 15 度區間尋找當前節氣
    String termName = _findCurrentTerm(
      solarLongitude,
    );

    // 3. 判斷陰陽遁（黃經 270~360 及 0~90 為陽遁，90~270 為陰遁）
    bool isYangDun =
        (solarLongitude >= 270 ||
        solarLongitude < 90);

    // 4. 計算局數
    int juNumber = _calculateJuNumberByTerm(
      termName,
      solarLongitude,
    );

    return {
      'isYangDun': isYangDun,
      'juNumber': juNumber,
      'termName': termName,
    };
  }

  /// 🌟 嚴格根據 15 度區間尋找當前節氣（解決邊界 Bug）
  static String _findCurrentTerm(
    double longitude,
  ) {
    for (var term in solarTerms) {
      double startLon = term['longitude'];
      double endLon = startLon + 15.0;

      // 判斷 longitude 是否落在 [startLon, startLon + 15) 的區間內
      if (longitude >= startLon &&
          longitude < endLon) {
        return term['name'];
      }
    }
    // 防呆：若因浮點數誤差剛好等於 360.0，歸入春分 (0度)
    return '春分';
  }

  /// 🌟 根據節氣名稱和黃經位置計算局數（嚴格 5 度劃分法）
  static int _calculateJuNumberByTerm(
    String termName,
    double longitude,
  ) {
    // 1. 找到該節氣在 juTable (三元口訣) 中的配置
    Map<String, dynamic>? termData;
    for (var data in juTable) {
      if (data['name'] == termName) {
        termData = data;
        break;
      }
    }
    if (termData == null) return 1; // 預設值

    // 2. 找到該節氣的起始黃經
    double termStartLon = 0;
    for (var term in solarTerms) {
      if (term['name'] == termName) {
        termStartLon = term['longitude'];
        break;
      }
    }

    // 3. 計算在當前節氣中的偏移量（度）
    double offset =
        longitude - termStartLon;
    if (offset < 0) offset += 360; // 防呆處理

    // 🌟 4. 嚴格按照法則：0-5度上元，5-10度中元，10度以後下元
    int yuanIndex;
    if (offset < 5.0) {
      yuanIndex = 0; // 上元 (0.00 ~ 4.99...)
    } else if (offset < 10.0) {
      yuanIndex = 1; // 中元 (5.00 ~ 9.99...)
    } else {
      yuanIndex =
          2; // 下元 (10.00 ~ 14.99...)
    }

    // 5. 根據上中下元，回傳對應的局數
    if (yuanIndex == 0)
      return termData['upper']!;
    if (yuanIndex == 1)
      return termData['middle']!;
    return termData['lower']!;
  }

  /// 根據日期時間計算太陽黃經（簡化版，用於測試按鈕或快速估算）
  static double calculateSolarLongitude(
    DateTime dateTime,
  ) {
    int year = dateTime.year;
    if (dateTime.month < 3) year--;
    DateTime springEquinox = DateTime(
      year,
      3,
      21,
    );
    Duration diff = dateTime.difference(
      springEquinox,
    );
    double days = diff.inSeconds / 86400.0;
    double longitude =
        (days * 0.9856) % 360;
    if (longitude < 0) longitude += 360;
    return longitude;
  }

  /// 獲取當前節氣資訊
  static Map<String, dynamic>
  getCurrentTermInfo(DateTime dateTime) {
    double longitude =
        calculateSolarLongitude(dateTime);
    return calculateJuByLongitude(
      longitude,
    );
  }
}
