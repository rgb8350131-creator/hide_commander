// lib/widgets/dunjia_single_cell.dart
import 'package:flutter/material.dart';
import '../models/dunjia_result_model.dart';

class DunjiaSingleCell extends StatelessWidget {
  final DunjiaCellModel cell;
  const DunjiaSingleCell({
    Key? key,
    required this.cell,
  }) : super(key: key);

  static const _border = BorderSide(
    color: Colors.grey,
    width: 1,
  );
  static const Color _cBlue = Color(
    0xFF2196F3,
  );
  static const Color _cRed = Color(
    0xFFF44336,
  );
  static const Color _cPurple = Color(
    0xFF512DA8,
  );
  static const Color _cOrange = Color(
    0xFFFF9800,
  );
  static const Color _cBlack =
      Colors.black87;

  @override
  Widget build(BuildContext context) {
    // 🌟 性能優化：使用 RepaintBoundary 將每個宮位隔離為獨立繪製層，提升拖動/縮放時的幀率
    return RepaintBoundary(
      child: Container(
        width: double.infinity,
        constraints: const BoxConstraints(
          minHeight: 100,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(
            color: Colors.black,
            width: 2,
          ),
        ),
        child: Column(
          children: [
            // 上半部：六行內容
            Expanded(
              flex: 6,
              child: Row(
                children: [
                  // Col 1: 左側標籤列（天鱗、空亡、驛馬、羊刃、三刑、入墓）
                  Expanded(
                    flex: 2,
                    child: Column(
                      children: List.generate(6, (
                          index,
                          ) {
                        Color textColor =
                            _cRed;
                        if (index == 0)
                          textColor =
                              _cBlue; // 天鱗用藍色
                        else if (index == 1)
                          textColor =
                              _cRed; // 空亡用紅色
                        else if (index == 2)
                          textColor =
                              _cRed; // 馬用紅色
                        else if (index == 3)
                          textColor =
                              _cRed; // 羊刃用紅色
                        else if (index == 4)
                          textColor =
                              _cRed; // 三刑用紅色
                        else if (index == 5)
                          textColor =
                              _cRed; // 入墓用紅色
                        return Expanded(
                          child: Container(
                            decoration:
                            const BoxDecoration(
                              border: Border(
                                right:
                                _border,
                                bottom:
                                _border,
                              ),
                            ),
                            child: FittedBox(
                              fit: BoxFit
                                  .contain,
                              child: Padding(
                                padding:
                                const EdgeInsets.all(
                                  2.0,
                                ),
                                child: Text(
                                  _getLeftLabel(
                                    index,
                                  ),
                                  style: TextStyle(
                                    fontFamily:
                                    'NotoSansTC',
                                    color:
                                    textColor,
                                    fontWeight:
                                    FontWeight
                                        .bold,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      }),
                    ),
                  ),
                  // Col 2: 六親 + 光譜 (拉寬至 flex: 2，並改為真正直寫)
                  // Col 2: 六親 + 光譜 (修改為固定字體大小與緊湊間距)
                  Expanded(
                    flex: 2,
                    child: Column(
                      children: [
                        Expanded(
                          flex: 2,
                          child: Container(
                            decoration:
                            const BoxDecoration(
                              border: Border(
                                right:
                                _border,
                                bottom:
                                _border,
                              ),
                            ),
                            child:
                            _buildVerticalAutoText(
                              cell.liuQin1,
                              _cBlue,
                            ),
                          ),
                        ),
                        // L2: 天盤干光譜
                        Expanded(
                          flex: 2,
                          child: Container(
                            decoration:
                            const BoxDecoration(
                              border: Border(
                                right:
                                _border,
                                bottom:
                                _border,
                              ),
                            ),
                            child: _buildVerticalAutoText(
                              cell.guangPuL2,
                              _cBlack,
                            ),
                          ),
                        ),
                        // L3: 地盤干光譜
                        Expanded(
                          flex: 2,
                          child: Container(
                            decoration:
                            const BoxDecoration(
                              border: Border(
                                right:
                                _border,
                                bottom:
                                _border,
                              ),
                            ),
                            child: _buildVerticalAutoText(
                              cell.guangPuL3,
                              _cBlack,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Col 3: 神 + 天盤干 + 地盤干
                  Expanded(
                    flex: 2,
                    child: Column(
                      children: [
                        Expanded(
                          flex: 2,
                          child:
                          _buildBigAutoBox(
                            text:
                            cell.god,
                            color:
                            _cPurple,
                          ),
                        ),
                        Expanded(
                          flex: 2,
                          child:
                          _buildBigAutoBox(
                            text: cell
                                .heavenStem,
                            color:
                            _cOrange,
                          ),
                        ),
                        Expanded(
                          flex: 2,
                          child:
                          _buildBigAutoBox(
                            text: cell
                                .earthStem,
                            color:
                            _cOrange,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Col 4: 引干 + 門 + 星
                  Expanded(
                    flex: 2,
                    child: Column(
                      children: [
                        Expanded(
                          flex: 2,
                          child:
                          _buildBigAutoBox(
                            text: cell
                                .yinStem,
                            color:
                            _cOrange,
                          ),
                        ),
                        Expanded(
                          flex: 2,
                          child:
                          _buildBigAutoBox(
                            text:
                            cell.door,
                            color: _cBlue,
                          ),
                        ),
                        Expanded(
                          flex: 2,
                          child:
                          _buildBigAutoBox(
                            text:
                            cell.star,
                            color: _cBlue,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Col 5: 右側標籤列 (R1, R2, R3, R4, R5, R6)
                  Expanded(
                    flex: 2,
                    child: Column(
                      children: [
                        // R1: 引干六親 (綁定 liuQin2)
                        Expanded(
                          child: Container(
                            decoration:
                            const BoxDecoration(
                              border: Border(
                                bottom:
                                _border,
                              ),
                            ),
                            child: FittedBox(
                              fit: BoxFit
                                  .contain,
                              child: Padding(
                                padding:
                                const EdgeInsets.all(
                                  2.0,
                                ),
                                child: Text(
                                  cell.liuQin2, //  這裡綁定 liuQin2
                                  style: TextStyle(
                                    fontFamily:
                                    'NotoSansTC',
                                    color:
                                    _cBlue,
                                    fontWeight:
                                    FontWeight
                                        .bold,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        // R2: 引干光譜
                        Expanded(
                          child: Container(
                            decoration:
                            const BoxDecoration(
                              border: Border(
                                bottom:
                                _border,
                              ),
                            ),
                            child: FittedBox(
                              fit: BoxFit
                                  .contain,
                              child: Padding(
                                padding:
                                const EdgeInsets.all(
                                  2.0,
                                ),
                                child: Text(
                                  cell.guangPuR2, // 🌟 改為動態數據
                                  style: TextStyle(
                                    fontFamily:
                                    'NotoSansTC',
                                    color:
                                    _cBlack,
                                    fontWeight:
                                    FontWeight
                                        .bold,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        // R3: 歸藏 (綁定 liuQin3)
                        Expanded(
                          child: Container(
                            decoration:
                            const BoxDecoration(
                              border: Border(
                                bottom:
                                _border,
                              ),
                            ),
                            child: FittedBox(
                              fit: BoxFit
                                  .contain,
                              child: Padding(
                                padding:
                                const EdgeInsets.all(
                                  2.0,
                                ),
                                child: Text(
                                  cell.liuQin3,
                                  style: TextStyle(
                                    fontFamily:
                                    'NotoSansTC',
                                    color:
                                    _cBlue,
                                    fontWeight:
                                    FontWeight
                                        .bold,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        // R4: 光譜 (門+日支查表)
                        Expanded(
                          child: Container(
                            decoration:
                            const BoxDecoration(
                              border: Border(
                                bottom:
                                _border,
                              ),
                            ),
                            child: FittedBox(
                              fit: BoxFit
                                  .contain,
                              child: Padding(
                                padding:
                                const EdgeInsets.all(
                                  2.0,
                                ),
                                child: Text(
                                  cell.guangPu, //  改為動態數據
                                  style: TextStyle(
                                    fontFamily:
                                    'NotoSansTC',
                                    color:
                                    _cBlack, // 建議改為藍色，與其他六親/歸藏一致
                                    fontWeight:
                                    FontWeight
                                        .bold,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        // R5: 星/宮六親 (綁定 liuQin4)
                        Expanded(
                          child: Container(
                            decoration:
                            const BoxDecoration(
                              border: Border(
                                bottom:
                                _border,
                              ),
                            ),
                            child: FittedBox(
                              fit: BoxFit
                                  .contain,
                              child: Padding(
                                padding:
                                const EdgeInsets.all(
                                  2.0,
                                ),
                                child: Text(
                                  cell.liuQin4,
                                  style: TextStyle(
                                    fontFamily:
                                    'NotoSansTC',
                                    color:
                                    _cBlue,
                                    fontWeight:
                                    FontWeight
                                        .bold,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        // R6: 強弱
                        Expanded(
                          child: Container(
                            decoration: const BoxDecoration(
                              border: Border(
                                bottom:
                                _border,
                              ), // ✅ 補全下邊框，與上方 R1~R5 保持一致
                            ),
                            child: FittedBox(
                              fit: BoxFit
                                  .contain,
                              child: Padding(
                                padding:
                                const EdgeInsets.all(
                                  2.0,
                                ),
                                child: Text(
                                  cell.qiangRuo,
                                  style: TextStyle(
                                    fontFamily:
                                    'NotoSansTC',
                                    color:
                                    _cBlack,
                                    fontWeight:
                                    FontWeight
                                        .bold,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            // 下半部：宮名 + 值使 + 六親 + 旬首
            Expanded(
              flex: 1,
              child: Row(
                children: [
                  // 宮名 + 旺衰
                  // 宮名 + 旺衰 (中宮特殊處理，只顯示 "中5")
                  Expanded(
                    flex: 3,
                    child: Container(
                      decoration:
                      const BoxDecoration(
                        border: Border(
                          right: _border,
                        ),
                      ),
                      child: FittedBox(
                        fit: BoxFit.contain,
                        child: Padding(
                          padding:
                          const EdgeInsets.all(
                            4.0,
                          ),
                          child: Text(
                            // 🌟 修改：如果是中宮，只顯示 "中5"；否則顯示 "宮名+旺衰"
                            cell.palaceName ==
                                '中5'
                                ? '中5'
                                : '${cell.palaceName}${cell.wangShuai ?? ''}',
                            style: TextStyle(
                              fontFamily:
                              'NotoSansTC',
                              fontSize: 14,
                              fontWeight:
                              FontWeight
                                  .bold,
                              color: _getWangShuaiColor(
                                cell.wangShuai,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  // 值使
                  Expanded(
                    flex: 2,
                    child: Container(
                      decoration:
                      const BoxDecoration(
                        border: Border(
                          right: _border,
                        ),
                      ),
                      child: FittedBox(
                        fit: BoxFit.contain,
                        child: Padding(
                          padding:
                          const EdgeInsets.all(
                            4.0,
                          ),
                          child: Text(
                            (cell.isZhiShiPalace ??
                                false)
                                ? '值使'
                                : ' ',
                            style: TextStyle(
                              fontFamily:
                              'NotoSansTC',
                              color: _cPurple,
                              fontWeight:
                              FontWeight
                                  .bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  // 六親（標籤）
                  // 六親（標籤）-> 改為顯示執符宮查表結果
                  Expanded(
                    flex: 2,
                    child: Container(
                      decoration:
                      const BoxDecoration(
                        border: Border(
                          right: _border,
                        ),
                      ),
                      child: FittedBox(
                        fit: BoxFit.contain,
                        child: Padding(
                          padding:
                          const EdgeInsets.all(
                            4.0,
                          ),
                          child: Text(
                            cell
                                .liuQinBottom
                                .isNotEmpty
                                ? cell.liuQinBottom
                                : '六親', //  改為動態顯示，若無資料則顯示「六親」
                            style: TextStyle(
                              fontFamily:
                              'NotoSansTC',
                              color: _cBlue,
                              fontWeight:
                              FontWeight
                                  .bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  // 旬首
                  Expanded(
                    flex: 2,
                    child: Container(
                      decoration:
                      const BoxDecoration(),
                      child: FittedBox(
                        fit: BoxFit.contain,
                        child: Padding(
                          padding:
                          const EdgeInsets.all(
                            4.0,
                          ),
                          child: Text(
                            cell.isXunShouPalace
                                ? '旬首'
                                : ' ',
                            style: TextStyle(
                              fontFamily:
                              'NotoSansTC',
                              color: _cPurple,
                              fontWeight:
                              FontWeight
                                  .bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getWangShuaiColor(
      String? wangShuai,
      ) {
    if (wangShuai == null)
      return Colors.black;
    switch (wangShuai) {
      case '旺':
        return Colors.red;
      case '相':
        return Colors.orange;
      case '胎':
        return Colors.amber;
      case '沒':
        return Colors.grey;
      case '死':
        return Colors.black54;
      case '囚':
        return Colors.blueGrey;
      case '休':
        return Colors.blue;
      case '廢':
        return Colors.brown;
      default:
        return Colors.black;
    }
  }

  String _getLeftLabel(int index) {
    if (index == 0) {
      bool isTianLin =
          cell.isTianLinPalace ?? false;
      return isTianLin ? '天鱗' : '　　';
    }
    if (index == 1) {
      bool isYiKong =
          cell.isYiKongPalace ?? false;
      return isYiKong ? '空亡' : '　　';
    }
    if (index == 2) {
      bool isYiMa =
          cell.isYiMaPalace ?? false;
      return isYiMa ? '驛馬' : '　　';
    }
    if (index == 3) {
      bool isYangRen =
          cell.isYangRenPalace ?? false;
      return isYangRen ? '羊刃' : '　　';
    }
    if (index == 4) {
      bool isSanXing =
          cell.isSanXingPalace ?? false;
      return isSanXing ? '三刑' : '　　';
    }
    if (index == 5) {
      bool isRuMu =
          cell.isRuMuPalace ?? false;
      return isRuMu ? '入墓' : '　　';
    }
    return '  ';
  }

  Widget _buildBigAutoBox({
    required String text,
    required Color color,
  }) {
    return Container(
      decoration: const BoxDecoration(
        border: Border(
          right: _border,
          bottom: _border,
        ),
      ),
      child: FittedBox(
        fit: BoxFit.contain,
        child: Padding(
          padding: const EdgeInsets.all(
            1.0,
          ),
          child: Text(
            text,
            style: TextStyle(
              fontFamily: 'NotoSansTC',
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ),
      ),
    );
  }

  // 🌟 真正的直寫邏輯：將文字拆分為單個字符，垂直排列，並固定字體大小
  // 🌟 修改後的直寫邏輯：固定字體大小為 12，並使用 height: 1.0 讓間距緊湊
  Widget _buildVerticalAutoText(
      String text,
      Color color,
      ) {
    return FittedBox(
      fit: BoxFit.contain,
      child: Padding(
        padding: const EdgeInsets.all(2.0),
        child: Text(
          text
              .split('')
              .join('\n'), // 將字串轉為直排
          style: TextStyle(
            fontFamily: 'NotoSansTC',
            color: color,
            fontWeight: FontWeight.bold,
            fontSize: 4, // 固定字體大小，與右側橫格一致
            height:
            1.2, // 關鍵：行高設為 1.0，讓間距緊湊，像是同一行的字
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}