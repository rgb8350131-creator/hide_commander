// lib/services/divination_service.dart
import '../data/divination_tables.dart';
import '../data/constants.dart';

/// 遁甲占斷服務
class DivinationService {

  static int getDayGanIndex(String gan) {
    if (['甲', '乙'].contains(gan)) return 0;
    if (['丙', '丁'].contains(gan)) return 1;
    if (['戊', '己'].contains(gan)) return 2;
    if (['庚', '辛'].contains(gan)) return 3;
    if (['壬', '癸'].contains(gan)) return 4;
    return 0;
  }

  static int getStarIndex(String star) {
    int index = starsList.indexOf(star);
    return index >= 0 ? index : 0;
  }

  static String getStarLiuQin(String star, String dayGan) {
    int starIdx = getStarIndex(star);
    int ganIdx = getDayGanIndex(dayGan);
    if (starIdx < 0 || starIdx >= starLiuQinTable.length) return '';
    if (ganIdx < 0 || ganIdx >= 5) return '';
    return starLiuQinTable[starIdx][ganIdx];
  }

  static String getOtherPalaceStarLiuQin(String zhiFuStar, String otherStar) {
    int zhiFuIdx = getStarIndex(zhiFuStar);
    int otherIdx = getStarIndex(otherStar);
    if (zhiFuIdx < 0 || zhiFuIdx >= 9) return '';
    if (otherIdx < 0 || otherIdx >= 9) return '';
    return otherPalaceStarLiuQinTable[otherIdx][zhiFuIdx];
  }

  static String getStarToPalaceLiuQin(String zhiFuStar, int palaceNum) {
    int starIdx = getStarIndex(zhiFuStar);
    int palaceIdx = palaceNum - 1;
    if (palaceIdx < 0 || palaceIdx > 8) palaceIdx = 0;
    if (starIdx < 0 || starIdx >= 9) return '';
    return starToPalaceLiuQinTable[palaceIdx][starIdx];
  }

  static String _getPalaceWuXing(int palaceNum) {
    if (palaceNum == 1) return '水';
    if (palaceNum == 9) return '火';
    if (palaceNum == 3 || palaceNum == 4) return '木';
    if (palaceNum == 6 || palaceNum == 7) return '金';
    if (palaceNum == 2 || palaceNum == 5 || palaceNum == 8) return '土';
    return '土';
  }

  static bool _sheng(String a, String b) {
    return (a == '木' && b == '火') || (a == '火' && b == '土') ||
        (a == '土' && b == '金') || (a == '金' && b == '水') || (a == '水' && b == '木');
  }

  static bool _ke(String a, String b) {
    return (a == '木' && b == '土') || (a == '土' && b == '水') ||
        (a == '水' && b == '火') || (a == '火' && b == '金') || (a == '金' && b == '木');
  }

  static String getPalaceToPalaceLiuQin(int sourcePalaceNum, int targetPalaceNum) {
    String sourceWx = _getPalaceWuXing(sourcePalaceNum);
    String targetWx = _getPalaceWuXing(targetPalaceNum);
    if (sourceWx == targetWx) return '兄弟';
    if (_sheng(sourceWx, targetWx)) return '子孫';
    if (_sheng(targetWx, sourceWx)) return '父母';
    if (_ke(sourceWx, targetWx)) return '妻財';
    if (_ke(targetWx, sourceWx)) return '官鬼';
    return '兄弟';
  }

  static int getGodIndex(String god) {
    const gods = ['符', '蛇', '陰', '青', '虎', '玄', '雀', '天', '地'];
    int index = gods.indexOf(god);
    return index >= 0 ? index : 0;
  }

  static String getGodLiuQin(String god, String dayGan) {
    int godIdx = getGodIndex(god);
    int ganIdx = getDayGanIndex(dayGan);
    if (godIdx < 0 || godIdx >= godLiuQinTable.length) return '';
    if (ganIdx < 0 || ganIdx >= 5) return '';
    return godLiuQinTable[godIdx][ganIdx];
  }

  static String getYinGanLiuQin(String yinGan, String dayGan) {
    int dayIdx = getDayGanIndex(dayGan);
    int yinIdx = getDayGanIndex(yinGan);
    if (dayIdx < 0 || dayIdx >= 5) return '';
    if (yinIdx < 0 || yinIdx >= 5) return '';
    return yinGanLiuQinTable[dayIdx][yinIdx];
  }

  static int getDayZhiIndex(String zhi) {
    if (['亥', '子'].contains(zhi)) return 0;
    if (['寅', '卯'].contains(zhi)) return 1;
    if (['巳', '午'].contains(zhi)) return 2;
    if (['申', '酉'].contains(zhi)) return 3;
    if (['丑', '辰', '未', '戌'].contains(zhi)) return 4;
    return 0;
  }

  static String getQiangRuo(String star, String dayZhi) {
    int starIdx = getStarIndex(star);
    int zhiIdx = getDayZhiIndex(dayZhi);
    if (starIdx < 0 || starIdx >= qiangRuoTable.length) return '';
    if (zhiIdx < 0 || zhiIdx >= 5) return '';
    return qiangRuoTable[starIdx][zhiIdx];
  }

  static int getTianGanIndex(String gan) {
    int index = allHeavenlyStems.indexOf(gan);
    return index >= 0 ? index : 0;
  }

  static String getTianGanRiZhiGuangPu(String gan, String dayZhi) {
    int ganIdx = getTianGanIndex(gan);
    int zhiIdx = getDayZhiIndex(dayZhi);
    if (ganIdx < 0 || ganIdx >= tianGanRiZhiTable.length) return '';
    if (zhiIdx < 0 || zhiIdx >= 5) return '';
    return tianGanRiZhiTable[ganIdx][zhiIdx];
  }

  static int getMenIndex(String men) {
    int index = doorList.indexOf(men);
    return index >= 0 ? index : 0;
  }

  static String getMenRiZhiGuangPu(String men, String dayZhi) {
    int menIdx = getMenIndex(men);
    int zhiIdx = getDayZhiIndex(dayZhi);
    if (menIdx < 0 || menIdx >= menRiZhiTable.length) return '';
    if (zhiIdx < 0 || zhiIdx >= 5) return '';
    return menRiZhiTable[menIdx][zhiIdx];
  }

  static String getPalaceGuaName(int palaceNum) {
    const map = {1: '坎', 2: '坤', 3: '震', 4: '巽', 5: '中', 6: '乾', 7: '兌', 8: '艮', 9: '離'};
    return map[palaceNum] ?? '坎';
  }

  static int getWangShuaiColumnIndex(String wangShuai) {
    switch (wangShuai) {
      case '旺': return 0;
      case '相': case '廢': return 1;
      case '胎': case '休': return 2;
      case '沒': case '囚': return 3;
      case '死': return 4;
      default: return 0;
    }
  }

  static int _getGuaXiangIndex(String guaXiang) {
    const guas = ['坎', '坤', '震', '巽', '乾', '兌', '艮', '離'];
    return guas.indexOf(guaXiang);
  }

  static String calculateGuiCang({required int palaceNum, required String door, required String wangShuai}) {
    String palaceGua = getPalaceGuaName(palaceNum);
    String? guaXiang = guicangTable1[palaceGua]?[door];
    if (guaXiang == null) return '歸藏';
    int colIndex = getWangShuaiColumnIndex(wangShuai);
    int rowIndex = _getGuaXiangIndex(guaXiang);
    if (rowIndex < 0 || rowIndex >= guicangTable2.length) return '歸藏';
    if (colIndex < 0 || colIndex >= 5) return '歸藏';
    return guicangTable2[rowIndex][colIndex];
  }
}