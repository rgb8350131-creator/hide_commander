// lib/theme/app_theme.dart
import 'package:flutter/material.dart';

/// 應用程式統一主題與樣式
class AppTheme {
  AppTheme._(); // 私有構造函數，防止實例化

  // ========================================
  // 顏色定義
  // ========================================
  static const Color cBlue = Color(0xFF2196F3);
  static const Color cRed = Color(0xFFF44336);
  static const Color cPurple = Color(0xFF512DA8);
  static const Color cOrange = Color(0xFFFF9800);
  static const Color cBlack = Colors.black87;

  static const Color borderGrey = Colors.grey;
  static const Color borderBlack = Colors.black;

  // ========================================
  // 邊框定義
  // ========================================
  static const BorderSide borderThin = BorderSide(color: borderGrey, width: 1);
  // 注意：Border.all 無法直接放入 BorderSide 物件，故保留顏色與寬度供外部使用

  // ========================================
  // 字體與文本樣式
  // ========================================
  static const String fontFamily = 'NotoSansTC';

  /// 通用粗體字樣式
  static TextStyle textStyleBold({
    required Color color,
    double fontSize = 14,
  }) {
    return TextStyle(
      fontFamily: fontFamily,
      color: color,
      fontWeight: FontWeight.bold,
      fontSize: fontSize,
    );
  }

  /// 特粗字樣式 (用於神、干、星、門)
  static TextStyle textStyleHeavy({
    required Color color,
    double fontSize = 14,
  }) {
    return TextStyle(
      fontFamily: fontFamily,
      color: color,
      fontWeight: FontWeight.w700,
      fontSize: fontSize,
    );
  }

  /// 垂直排列的微小字樣式 (用於 L2, L3 等)
  static TextStyle textStyleVertical({
    required Color color,
  }) {
    return TextStyle(
      fontFamily: fontFamily,
      color: color,
      fontWeight: FontWeight.bold,
      fontSize: 4,
      height: 1.2,
    );
  }
}