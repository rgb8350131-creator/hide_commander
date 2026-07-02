// lib/services/dunjia_calculator.dart
import '../models/dunjia_result_model.dart';
import 'divination_service.dart';
import 'shen_sha_service.dart';
import 'solar_term_calculator.dart';

class DunjiaCalculator {
  static const List<int> _luoShuPath = [5, 6, 7, 8, 9, 1, 2, 3, 4];
  static const List<int> _uiOrder = [4, 9, 2, 3, 5, 7, 8, 1, 6];
  static const List<String> _godsYang = ['符', '蛇', '陰', '青', '虎', '玄', '雀', '天', '地'];
  static const List<String> _godsYin = ['符', '陰', '蛇', '青', '虎', '玄', '雀', '地', '天'];
  static const List<String> _stars = ['蓬', '芮', '沖', '輔', '禽', '心', '柱', '任', '英'];
  static const List<String> _doors = ['休', '死', '傷', '杜', '中', '開', '驚', '生', '景'];
  static const List<String> _stems = ['戊', '己', '庚', '辛', '壬', '癸', '乙', '丙', '丁'];
  static const List<String> _allHeavenlyStems = ['甲', '乙', '丙', '丁', '戊', '己', '庚', '辛', '壬', '癸'];
  static const List<String> _earthlyBranches = ['子', '丑', '寅', '卯', '辰', '巳', '午', '未', '申', '酉', '戌', '亥'];
  static const List<String> _sixtyJiaZi = [
    '甲子', '乙丑', '丙寅', '丁卯', '戊辰', '己巳', '庚午', '辛未', '壬申', '癸酉',
    '甲戌', '乙亥', '丙子', '丁丑', '戊寅', '己卯', '庚辰', '辛巳', '壬午', '癸未',
    '甲申', '乙酉', '丙戌', '丁亥', '戊子', '己丑', '庚寅', '辛卯', '壬辰', '癸巳',
    '甲午', '乙未', '丙申', '丁酉', '戊戌', '己亥', '庚子', '辛丑', '壬寅', '癸卯',
    '甲辰', '乙巳', '丙午', '丁未', '戊申', '己酉', '庚戌', '辛亥', '壬子', '癸丑',
    '甲寅', '乙卯', '丙辰', '丁巳', '戊午', '己未', '庚申', '辛酉', '壬戌', '癸亥',
  ];

  static List<DunjiaCellModel> generateBoard({
    required bool isYangDun,
    required int juNumber,
    String timeGanZhi = '甲子',
    String dayGanZhi = '甲子',
    double moonLongitude = 0.0,
    double midheavenLongitude = 0.0,
    double solarLongitude = 0.0,
  }) {
    String timeStem = timeGanZhi[0];
    if (timeStem == '甲') timeStem = '癸';

    final earthBoard = _buildEarthBoard(juNumber, isYangDun);
    final wangShuaiMap = SolarTermCalculator.calculateWangShuai(solarLongitude);

    int zhiShiPalace = earthBoard.indexOf(timeStem) + 1;
    if (zhiShiPalace == 0) zhiShiPalace = 5;

    int zhiFuPalace = _findZhiFuPalace(timeGanZhi, earthBoard, isYangDun);
    final godsBoard = _arrangeGods(zhiFuPalace, isYangDun);
    final starsBoard = _arrangeStars(earthBoard, zhiFuPalace, isYangDun);

    String trueXunShouYi = _getXunShouYi(timeGanZhi);
    final heavenStemsBoard = _arrangeHeavenStems(earthBoard, timeStem, trueXunShouYi, isYangDun);
    final doorsBoard = _arrangeDoors(earthBoard, timeStem, trueXunShouYi, isYangDun);

    int moonPalace = _calculateMoonPalace(moonLongitude, midheavenLongitude);
    final yinGanBoard = _arrangeYinGan(timeStem, moonPalace, isYangDun);

    final shenSha = ShenShaService.calculateShenSha(timeGanZhi);
    final liuQinMap = _calculateLiuQin(timeGanZhi);

    return _mergeToCells(
      earthBoard,
      godsBoard,
      starsBoard,
      heavenStemsBoard,
      doorsBoard,
      yinGanBoard,
      shenSha,
      liuQinMap,
      timeGanZhi,
      wangShuaiMap,
      zhiShiPalace,
      timeStem,
      dayGanZhi,
      isYangDun,
      zhiFuPalace,
      solarLongitude,
    );
  }

  static Map<int, String> _arrangeHeavenStems(List<String> earthBoard, String timeStem, String trueXunShouYi, bool isYangDun) {
    Map<int, String> heavenStems = {};
    int xunShouIndex = _stems.indexOf(trueXunShouYi);
    List<String> stemSequence = _rotateList(_stems, xunShouIndex);
    int timeStemPalace = earthBoard.indexOf(timeStem) + 1;
    if (timeStemPalace == 0) timeStemPalace = 5;
    final flyingOrder = _getLuoShuFlyingOrder(timeStemPalace, isYangDun);
    for (int i = 0; i < 9; i++) heavenStems[flyingOrder[i]] = stemSequence[i];
    return heavenStems;
  }

  static Map<int, String> _arrangeDoors(List<String> earthBoard, String timeStem, String trueXunShouYi, bool isYangDun) {
    Map<int, String> doors = {};
    int timeStemPalace = earthBoard.indexOf(timeStem) + 1;
    if (timeStemPalace == 0) timeStemPalace = 5;
    int xunShouPalace = earthBoard.indexOf(trueXunShouYi) + 1;
    if (xunShouPalace == 0) xunShouPalace = 1;
    String zhiShiDoor = _doors[xunShouPalace - 1];
    int zhiShiIndex = _doors.indexOf(zhiShiDoor);
    List<String> doorSequence = _rotateList(_doors, zhiShiIndex);
    final flyingOrder = _getLuoShuFlyingOrder(timeStemPalace, isYangDun);
    for (int i = 0; i < 9; i++) doors[flyingOrder[i]] = doorSequence[i];
    return doors;
  }

  static int _findZhiFuPalace(String timeGanZhi, List<String> earthBoard, bool isYangDun) {
    int currentIndex = _sixtyJiaZi.indexOf(timeGanZhi);
    if (currentIndex == -1) currentIndex = 0;
    int xunIndex = (currentIndex ~/ 10) * 10;
    String xunYi = _getXunYiByXunIndex(xunIndex);
    int xunPalace = earthBoard.indexOf(xunYi) + 1;
    if (xunPalace == 0) xunPalace = 1;
    int steps = currentIndex - xunIndex;
    return _flySteps(xunPalace, steps, isYangDun);
  }

  static String _getXunYiByXunIndex(int xunIndex) {
    const List<String> xunYiMap = ['戊', '己', '庚', '辛', '壬', '癸'];
    return xunYiMap[xunIndex ~/ 10];
  }

  static int _flySteps(int startPalace, int steps, bool isYangDun) {
    int startIndex = _luoShuPath.indexOf(startPalace);
    int targetIndex = isYangDun ? (startIndex + steps) % 9 : (startIndex - steps + 90) % 9;
    return _luoShuPath[targetIndex];
  }

  static List<String> _buildEarthBoard(int ju, bool isYang) {
    List<String> board = List.filled(9, '');
    int startIdx = ju - 1;
    for (int i = 0; i < 9; i++) {
      int palaceIdx = isYang ? (startIdx + i) % 9 : (startIdx - i + 9) % 9;
      board[palaceIdx] = _stems[i];
    }
    return board;
  }

  static Map<int, String> _arrangeGods(int zhiFuPalace, bool isYang) {
    Map<int, String> gods = {};
    final sequence = isYang ? _godsYang : _godsYin;
    final flyingOrder = _getLuoShuFlyingOrder(zhiFuPalace, isYang);
    for (int i = 0; i < 9; i++) gods[flyingOrder[i]] = sequence[i];
    return gods;
  }

  static Map<int, String> _arrangeStars(List<String> earthBoard, int zhiFuPalace, bool isYang) {
    Map<int, String> stars = {};
    int wuPalaceIdx = earthBoard.indexOf('戊');
    final flyingOrder = _getLuoShuFlyingOrder(zhiFuPalace, isYang);
    List<String> starSequence = _rotateList(_stars, wuPalaceIdx);
    for (int i = 0; i < 9; i++) stars[flyingOrder[i]] = starSequence[i];
    return stars;
  }

  static int _calculateMoonPalace(double moonLon, double mcLon) {
    if (mcLon == 0.0) return 1;
    double relativeLon = (moonLon - mcLon + 360) % 360;
    if (relativeLon >= 337.5 || relativeLon < 22.5) return 9;
    if (relativeLon < 67.5) return 4;
    if (relativeLon < 112.5) return 3;
    if (relativeLon < 157.5) return 8;
    if (relativeLon < 202.5) return 1;
    if (relativeLon < 247.5) return 6;
    if (relativeLon < 292.5) return 7;
    return 2;
  }

  static Map<int, String> _arrangeYinGan(String timeStem, int moonPalace, bool isYang) {
    Map<int, String> yinGanBoard = {};
    int timeStemIndex = _stems.indexOf(timeStem);
    if (timeStemIndex == -1) timeStemIndex = 0;
    List<String> stemSequence = _rotateList(_stems, timeStemIndex);
    final flyingOrder = _getLuoShuFlyingOrder(moonPalace, isYang);
    for (int i = 0; i < 9; i++) yinGanBoard[flyingOrder[i]] = stemSequence[i];
    return yinGanBoard;
  }

  static Map<int, List<String>> _calculateLiuQin(String timeGanZhi) {
    Map<int, List<String>> liuQinMap = {};
    for (int i = 1; i <= 9; i++) {
      List<String> liuQin = [];
      for (int j = 0; j < 4; j++) {
        int liuQinIndex = (i + j) % 5;
        switch (liuQinIndex) {
          case 0: liuQin.add('妻財'); break;
          case 1: liuQin.add('父母'); break;
          case 2: liuQin.add('子孫'); break;
          case 3: liuQin.add('兄弟'); break;
          case 4: liuQin.add('官鬼'); break;
        }
      }
      liuQinMap[i] = liuQin;
    }
    return liuQinMap;
  }

  static List<int> _getLuoShuFlyingOrder(int startPalace, bool isYang) {
    List<int> order = [];
    int startIndex = _luoShuPath.indexOf(startPalace);
    for (int i = 0; i < 9; i++) {
      int currentIndex = isYang ? (startIndex + i) % 9 : (startIndex - i + 9) % 9;
      order.add(_luoShuPath[currentIndex]);
    }
    return order;
  }

  static String _getYangRenGanByTimeZhi(String timeZhi) {
    switch (timeZhi) {
      case '卯': return '癸';
      case '午': return '丙';
      case '酉': return '庚';
      case '子': return '壬';
      default: return '';
    }
  }

  static List<String> _getGongXingZhi(int palaceNum) {
    switch (palaceNum) {
      case 1: return ['卯'];
      case 8: return ['申', '未', '巳', '戌'];
      case 3: return ['子'];
      case 4: return ['寅', '申', '辰'];
      case 9: return ['午'];
      case 2: return ['戌', '巳', '丑', '寅'];
      case 7: return ['酉'];
      case 6: return ['亥', '丑', '未'];
      default: return [];
    }
  }

  static int _getRuMuPalace(String stem, double solarLongitude) {
    bool isSpring = (solarLongitude >= 315 || solarLongitude < 45);
    bool isSummer = (solarLongitude >= 45 && solarLongitude < 135);
    bool isAutumn = (solarLongitude >= 135 && solarLongitude < 225);
    bool isWinter = (solarLongitude >= 225 && solarLongitude < 315);
    switch (stem) {
      case '甲': return 2;
      case '乙': return 6;
      case '丙': return 6;
      case '丁': return 8;
      case '庚': return 8;
      case '辛': return 4;
      case '壬': return 4;
      case '癸': return 2;
      case '戊':
        if (isSpring) return 2;
        if (isSummer) return 6;
        if (isAutumn) return 8;
        if (isWinter) return 4;
        return 4;
      case '己':
        if (isSpring) return 6;
        if (isSummer) return 8;
        if (isAutumn) return 4;
        if (isWinter) return 2;
        return 2;
      default: return 0;
    }
  }

  static List<DunjiaCellModel> _mergeToCells(
      List<String> earth,
      Map<int, String> gods,
      Map<int, String> stars,
      Map<int, String> heavenStems,
      Map<int, String> doors,
      Map<int, String> yinGan,
      Map<String, String> shenSha,
      Map<int, List<String>> liuQinMap,
      String timeGanZhi,
      Map<int, String> wangShuaiMap,
      int zhiShiPalace,
      String timeStem,
      String dayGanZhi,
      bool isYangDun,
      int zhiFuPalace,
      double solarLongitude,
      ) {
    List<DunjiaCellModel> cells = [];
    String xunShou = _calculateXunShou(timeGanZhi);
    String xunShouYi = _getXunShouYi(timeGanZhi);
    int xunShouPalaceIndex = earth.indexOf(xunShouYi);
    int xunShouPalaceNum = xunShouPalaceIndex + 1;
    int luoShuIndex = _luoShuPath.indexOf(xunShouPalaceNum);
    int nextLuoShuIndex = isYangDun ? (luoShuIndex + 1) % 9 : (luoShuIndex - 1 + 9) % 9;
    int yiKongPalaceNum = _luoShuPath[nextLuoShuIndex];

    String timeZhi = timeGanZhi.length > 1 ? timeGanZhi[1] : '子';
    int yiMaPalaceNum = 0;
    if (['寅', '午', '戌'].contains(timeZhi)) yiMaPalaceNum = 2;
    else if (['巳', '酉', '丑'].contains(timeZhi)) yiMaPalaceNum = 6;
    else if (['亥', '卯', '未'].contains(timeZhi)) yiMaPalaceNum = 4;
    else if (['申', '子', '辰'].contains(timeZhi)) yiMaPalaceNum = 8;

    String dayGan = dayGanZhi.isNotEmpty ? dayGanZhi[0] : '';
    int timeZhiYangRenPalace = 0;
    String timeZhiYangRenGan = _getYangRenGanByTimeZhi(timeZhi);
    if (timeZhiYangRenGan.isNotEmpty) {
      int foundIndex = earth.indexOf(timeZhiYangRenGan);
      if (foundIndex >= 0) timeZhiYangRenPalace = foundIndex + 1;
    }

    String xunShouZhi = xunShou.length > 1 ? xunShou[1] : '子';
    int ruMuTimeStemPalace = _getRuMuPalace(timeStem, solarLongitude);
    int ruMuXunShouYiPalace = _getRuMuPalace(xunShouYi, solarLongitude);
    String zhiFuStarName = stars[zhiFuPalace] ?? '';

    for (int palaceNum in _uiOrder) {
      int idx = palaceNum - 1;
      List<String> liuQin = liuQinMap[palaceNum] ?? ['妻財', '父母', '子孫', '兄弟'];
      bool isXunShouPalace = (idx == xunShouPalaceIndex);
      String wangShuai = wangShuaiMap[palaceNum] ?? '';
      bool isZhiShiPalace = (palaceNum == zhiShiPalace);
      bool isTianLinPalace = (heavenStems[palaceNum] == timeStem);
      bool isYiKongPalace = (palaceNum == yiKongPalaceNum);
      bool isYiMaPalace = (yiMaPalaceNum != 0 && palaceNum == yiMaPalaceNum);
      bool isYangRenPalace = (timeZhiYangRenPalace != 0 && palaceNum == timeZhiYangRenPalace);

      List<String> gongXingZhi = _getGongXingZhi(palaceNum);
      bool isSanXingPalace = false;
      if (palaceNum == zhiFuPalace && gongXingZhi.contains(timeZhi)) isSanXingPalace = true;
      if (isXunShouPalace && gongXingZhi.contains(xunShouZhi)) isSanXingPalace = true;
      if (isZhiShiPalace && gongXingZhi.contains(xunShouZhi)) isSanXingPalace = true;

      bool isRuMuPalace = false;
      if (palaceNum == zhiFuPalace && palaceNum == ruMuTimeStemPalace) isRuMuPalace = true;
      if (isXunShouPalace && palaceNum == ruMuXunShouYiPalace) isRuMuPalace = true;
      if (isZhiShiPalace && palaceNum == ruMuXunShouYiPalace) isRuMuPalace = true;

      // 🌟 優化命名：計算 L1 (liuQin1): 九神六親
      String nineGodLiuQin = '';
      String godName = gods[palaceNum] ?? '';
      nineGodLiuQin = DivinationService.getGodLiuQin(godName, dayGan);

      // 🌟 優化命名：計算 R5 (liuQin4) - 星六親
      String starLiuQin = '';
      String starName = stars[palaceNum] ?? '';
      if (palaceNum == zhiFuPalace) {
        starLiuQin = DivinationService.getStarLiuQin(starName, dayGan);
      } else {
        starLiuQin = DivinationService.getOtherPalaceStarLiuQin(zhiFuStarName, starName);
      }

      // 🌟 優化命名：计算 B3 (liuQinBottom) - 宫六亲
      String palaceLiuQin;
      if (palaceNum == zhiFuPalace) {
        palaceLiuQin = DivinationService.getStarToPalaceLiuQin(zhiFuStarName, zhiFuPalace);
      } else {
        palaceLiuQin = DivinationService.getPalaceToPalaceLiuQin(zhiFuPalace, palaceNum);
      }

      // 🌟 優化命名：計算 R3 (liuQin3): 歸藏
      String guiCangValue = DivinationService.calculateGuiCang(
        palaceNum: palaceNum,
        door: doors[palaceNum] ?? '休',
        wangShuai: wangShuai,
      );

      String dayZhi = dayGanZhi.length > 1 ? dayGanZhi[1] : '子';

      // 🌟 優化命名：計算 L2, L3, R2 的光譜
      String heavenStemSpectrum = DivinationService.getTianGanRiZhiGuangPu(heavenStems[palaceNum] ?? '', dayZhi);
      String earthStemSpectrum = DivinationService.getTianGanRiZhiGuangPu(earth[idx], dayZhi);
      String yinStemSpectrum = DivinationService.getTianGanRiZhiGuangPu(yinGan[palaceNum] ?? '', dayZhi);
      String qiangRuoValue = DivinationService.getQiangRuo(starName, dayZhi);

      // 🌟 優化命名：計算 R4 (光譜/門日支)
      String doorSpectrum = DivinationService.getMenRiZhiGuangPu(doors[palaceNum] ?? '休', dayZhi);

      cells.add(
        DunjiaCellModel(
          palaceName: _getPalaceName(palaceNum),
          god: gods[palaceNum] ?? '',
          star: starName,
          door: doors[palaceNum] ?? '',
          heavenStem: heavenStems[palaceNum] ?? '',
          earthStem: earth[idx],
          yinStem: yinGan[palaceNum] ?? '',
          shiGan: timeGanZhi,
          kongWang: shenSha['kongWang'] ?? '',
          yiMa: shenSha['yiMa'] ?? '',
          yangRen: shenSha['yangRen'] ?? '',
          sanXing: shenSha['sanXing'] ?? '',
          ruMu: shenSha['ruMu'] ?? '',
          zhiShi: doors[1] ?? '休',
          xunShou: xunShou,
          guiCang: _getGuiCang(palaceNum),
          liuQin1: nineGodLiuQin, // 🌟 使用九神六親查表結果
          liuQin2: DivinationService.getYinGanLiuQin(yinGan[palaceNum] ?? '', dayGan), // 🌟 R1: 引干六親
          liuQin3: guiCangValue, // 🌟 使用歸藏查表結果
          liuQin4: starLiuQin,
          liuQinBottom: palaceLiuQin,
          guangPu: doorSpectrum,
          qiangRuo: qiangRuoValue,
          guangPuL2: heavenStemSpectrum, //  新增：填入 L2 數據
          guangPuL3: earthStemSpectrum, // 🌟 新增：填入 L3 數據
          guangPuR2: yinStemSpectrum, // 🌟 新增：填入 R2 數據
          isXunShouPalace: isXunShouPalace,
          wangShuai: wangShuai,
          isZhiShiPalace: isZhiShiPalace,
          isTianLinPalace: isTianLinPalace,
          isYiKongPalace: isYiKongPalace,
          isYiMaPalace: isYiMaPalace,
          isYangRenPalace: isYangRenPalace,
          isSanXingPalace: isSanXingPalace,
          isRuMuPalace: isRuMuPalace,
        ),
      );
    }
    return cells;
  }

  static String _getXunShouYi(String timeGanZhi) {
    int currentIndex = _sixtyJiaZi.indexOf(timeGanZhi);
    if (currentIndex == -1) return '戊';
    int xunIndex = (currentIndex ~/ 10) * 10;
    return _getXunYiByXunIndex(xunIndex);
  }

  static String _calculateXunShou(String timeGanZhi) {
    String gan = timeGanZhi[0];
    String zhi = timeGanZhi.length > 1 ? timeGanZhi[1] : '子';
    int ganIndex = _allHeavenlyStems.indexOf(gan);
    int zhiIndex = _earthlyBranches.indexOf(zhi);
    if (ganIndex == -1) ganIndex = 0;
    if (zhiIndex == -1) zhiIndex = 0;
    int xunZhiIndex = zhiIndex - ganIndex;
    if (xunZhiIndex < 0) xunZhiIndex += 12;
    return '甲${_earthlyBranches[xunZhiIndex]}';
  }

  static String _getGuiCang(int palaceNumber) {
    const guiCang = {1: '兌', 2: '震', 3: '', 4: '坎', 5: '中', 6: '離', 7: '乾', 8: '', 9: '坤'};
    return guiCang[palaceNumber] ?? '';
  }

  static String _getPalaceName(int number) {
    const names = {1: '坎1', 2: '坤2', 3: '震3', 4: '巽4', 5: '中5', 6: '乾6', 7: '兌7', 8: '艮8', 9: '離9'};
    return names[number] ?? '未知';
  }

  static List<T> _rotateList<T>(List<T> list, int shift) {
    List<T> rotated = List.from(list);
    for (int i = 0; i < shift; i++) {
      if (rotated.isNotEmpty) rotated.add(rotated.removeAt(0));
    }
    return rotated;
  }
}