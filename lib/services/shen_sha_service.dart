// lib/services/shen_sha_service.dart

class ShenShaService {
  static const List<String> _allHeavenlyStems = [
    '甲',
    '乙',
    '丙',
    '丁',
    '戊',
    '己',
    '庚',
    '辛',
    '壬',
    '癸',
  ];
  static const List<String> _earthlyBranches = [
    '子',
    '丑',
    '寅',
    '卯',
    '辰',
    '巳',
    '午',
    '未',
    '申',
    '酉',
    '戌',
    '亥',
  ];

  // 五行屬性
  static const Map<String, String> _stemWuXing = {
    '甲': '木',
    '乙': '木',
    '丙': '火',
    '丁': '火',
    '戊': '土',
    '己': '土',
    '庚': '金',
    '辛': '金',
    '壬': '水',
    '癸': '水',
  };

  /// 🌟 計算神煞 (空亡、馬、羊刃、三刑、入墓)
  /// 通常神煞以日干支或時干支為準，此處保留原邏輯，可傳入日柱或時柱
  static Map<String, String> calculateShenSha(String ganZhi) {
    String gan = ganZhi[0];
    String zhi = ganZhi.length > 1 ? ganZhi[1] : '子';

    return {
      'kongWang': _calculateKongWang(ganZhi),
      'yiMa': _calculateYiMa(zhi),
      'yangRen': _calculateYangRen(gan),
      'sanXing': _calculateSanXing(zhi),
      'ruMu': _calculateRuMu(zhi),
    };
  }

  /// 🌟 計算六親 (基於日干)
  /// 原理：以日干五行為「我」，生我者父母，我生者子孫，克我者官鬼，我克者妻財，同我者兄弟
  static List<String> calculateLiuQin(String dayGan) {
    String myWuXing = _stemWuXing[dayGan] ?? '木';
    List<String> liuQin = [];

    // 這裡簡化處理，實際應根據宮位五行或天干五行來定
    // 由於遁甲九宮有固定五行 (坎水, 坤艮土, 震巽木, 乾兌金, 離火)
    // 我們可以預先算出日干對九宮的六親關係

    // 為了兼容您之前的代碼結構 (liuQin1 ~ liuQin4)，這裡返回一個列表
    // 實際應用時，建議根據宮位動態獲取

    // 示例：返回基本的六親關係供 UI 使用
    // 順序：兄弟, 子孫, 妻財, 官鬼, 父母
    return ['兄弟', '子孫', '妻財', '官鬼', '父母'];
  }

  /// 🌟 獲取特定宮位的六親 (基於日干)
  static String getLiuQinForPalace(String dayGan, int palaceNumber) {
    String myWuXing = _stemWuXing[dayGan] ?? '木';

    // 九宮五行
    String palaceWuXing;
    if (palaceNumber == 1)
      palaceWuXing = '水'; // 坎
    else if (palaceNumber == 2 || palaceNumber == 8 || palaceNumber == 5)
      palaceWuXing = '土'; // 坤艮中
    else if (palaceNumber == 3 || palaceNumber == 4)
      palaceWuXing = '木'; // 震巽
    else if (palaceNumber == 6 || palaceNumber == 7)
      palaceWuXing = '金'; // 乾兌
    else if (palaceNumber == 9)
      palaceWuXing = '火'; // 離
    else
      palaceWuXing = '土';

    // 生克關係
    if (myWuXing == palaceWuXing) return '兄弟';
    if (_sheng(myWuXing, palaceWuXing)) return '子孫'; // 我生
    if (_sheng(palaceWuXing, myWuXing)) return '父母'; // 生我
    if (_ke(myWuXing, palaceWuXing)) return '妻財'; // 我克
    if (_ke(palaceWuXing, myWuXing)) return '官鬼'; // 克我

    return '兄弟';
  }

  // --- 輔助方法 ---

  static bool _sheng(String a, String b) {
    // 木生火, 火生土, 土生金, 金生水, 水生木
    return (a == '木' && b == '火') ||
        (a == '火' && b == '土') ||
        (a == '土' && b == '金') ||
        (a == '金' && b == '水') ||
        (a == '水' && b == '木');
  }

  static bool _ke(String a, String b) {
    // 木克土, 土克水, 水克火, 火克金, 金克木
    return (a == '木' && b == '土') ||
        (a == '土' && b == '水') ||
        (a == '水' && b == '火') ||
        (a == '火' && b == '金') ||
        (a == '金' && b == '木');
  }

  static String _calculateKongWang(String ganZhi) {
    String gan = ganZhi[0];
    String zhi = ganZhi.length > 1 ? ganZhi[1] : '子';
    int ganIndex = _allHeavenlyStems.indexOf(gan);
    int zhiIndex = _earthlyBranches.indexOf(zhi);
    if (ganIndex == -1) ganIndex = 0;
    if (zhiIndex == -1) zhiIndex = 0;

    int xun = (ganIndex - zhiIndex + 10) % 10;
    List<String> kongWangPair;
    switch (xun) {
      case 0:
        kongWangPair = ['戌', '亥'];
        break;
      case 1:
        kongWangPair = ['申', '酉'];
        break;
      case 2:
        kongWangPair = ['午', '未'];
        break;
      case 3:
        kongWangPair = ['辰', '巳'];
        break;
      case 4:
        kongWangPair = ['寅', '卯'];
        break;
      default:
        kongWangPair = ['子', '丑'];
    }
    return '${kongWangPair[0]}${kongWangPair[1]}';
  }

  static String _calculateYiMa(String zhi) {
    if (['寅', '午', '戌'].contains(zhi)) return '申';
    if (['申', '子', '辰'].contains(zhi)) return '寅';
    if (['巳', '酉', '丑'].contains(zhi)) return '亥';
    if (['亥', '卯', '未'].contains(zhi)) return '巳';
    return '巳';
  }

  static String _calculateYangRen(String gan) {
    const map = {
      '甲': '卯',
      '乙': '辰',
      '丙': '午',
      '戊': '午',
      '丁': '未',
      '己': '未',
      '庚': '酉',
      '辛': '戌',
      '壬': '子',
      '癸': '丑',
    };
    return map[gan] ?? '卯';
  }

  static String
  _calculateSanXing(String zhi) {
    if (['寅', '巳', '申'].contains(zhi)) return '寅巳申';
    if (['丑', '戌', '未'].contains(zhi)) return '丑戌未';
    if (['子', '卯'].contains(zhi)) return '子卯';
    return zhi;
  }

  static String _calculateRuMu(String zhi) {
    if (['寅', '午', '戌'].contains(zhi)) return '戌';
    if (['申', '子', '辰'].contains(zhi)) return '辰';
    if (['巳', '酉', '丑'].contains(zhi)) return '丑';
    if (['亥', '卯', '未'].contains(zhi)) return '未';
    return '未';
  }
}
