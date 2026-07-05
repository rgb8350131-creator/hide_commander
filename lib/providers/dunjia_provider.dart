import 'package:flutter/material.dart';
import '../models/astro_result_model.dart';
import '../models/dunjia_result_model.dart';
import '../models/location_model.dart';
import '../services/astro_calculator_service.dart';
import '../services/dunjia_calculator.dart';
import '../services/solar_term_calculator.dart';
import '../services/storage_service.dart';

class DunjiaProvider extends ChangeNotifier {
  // 🌟 狀態變數 (原本在 HomePage 裡的)
  LocationModel? _currentLocation;
  DateTime _standardTime = DateTime.now();
  DateTime _trueSolarTime = DateTime.now();
  AstroResultModel? _result;
  bool _isLoading = false;
  List<DunjiaCellModel> _dunjiaCells = [];
  String _currentJuName = '陽遁一局';

  //  Getters (供 UI 讀取)
  LocationModel? get currentLocation => _currentLocation;
  DateTime get standardTime => _standardTime;
  DateTime get trueSolarTime => _trueSolarTime;
  AstroResultModel? get result => _result;
  bool get isLoading => _isLoading;
  List<DunjiaCellModel> get dunjiaCells => _dunjiaCells;
  String get currentJuName => _currentJuName;

  // 🌟 初始化
  Future<void> init() async {
    LocationModel lastLoc = await StorageService.getLastLocation();
    _currentLocation = lastLoc;
    _standardTime = _getLocalStandardTime(lastLoc.longitude);
    _trueSolarTime = _calculateTrueSolarTime(_standardTime, lastLoc.longitude);
    notifyListeners();
    calculateAstro();
  }

  // 🌟 核心計算邏輯
  Future<void> calculateAstro() async {
    if (_currentLocation == null) return;
    _isLoading = true;
    notifyListeners();

    try {
      AstroResultModel result = await AstroCalculatorService.calculate(
        dateTime: _trueSolarTime,
        location: _currentLocation!,
      );
      _result = result;
      _isLoading = false;
      notifyListeners();

      double solarLon = _result!.planetaryLongitudes['太陽：'] ?? 0;
      _updateDunjiaBoardByLongitude(solarLon);
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      // 注意：這裡無法直接顯示 SnackBar，需要回傳錯誤或透過 callback 處理
      print('計算錯誤：$e');
    }
  }

  void _updateDunjiaBoardByLongitude(double longitude) {
    var juInfo = SolarTermCalculator.calculateJuByLongitude(longitude);
    double moonLon = _result?.planetaryLongitudes['月亮：'] ?? 0.0;
    double mcLon = _result?.planetaryLongitudes['天頂：'] ?? 0.0;
    String timeGanZhi = '甲子';

    if (_result != null && _result!.fourPillars.length >= 4) {
      timeGanZhi = _result!.fourPillars.substring(_result!.fourPillars.length - 2);
    }

    _dunjiaCells = DunjiaCalculator.generateBoard(
      isYangDun: juInfo['isYangDun'],
      juNumber: juInfo['juNumber'],
      timeGanZhi: timeGanZhi,
      dayGanZhi: _result != null && _result!.fourPillars.split(' ').length > 2
          ? _result!.fourPillars.split(' ')[2]
          : '甲子',
      moonLongitude: moonLon,
      midheavenLongitude: mcLon,
      solarLongitude: longitude,
    );

    _currentJuName = '${juInfo['isYangDun'] ? "陽遁" : "陰遁"}${juInfo['juNumber']}局 (${juInfo['termName']})';
    notifyListeners();
  }

  //  用戶操作處理
  void onLocationSelected(LocationModel loc) {
    _currentLocation = loc;
    _standardTime = _getLocalStandardTime(loc.longitude);
    _trueSolarTime = _calculateTrueSolarTime(_standardTime, loc.longitude);
    notifyListeners();
    calculateAstro();
  }

  void onTimeSelected(DateTime time) {
    _standardTime = time;
    if (_currentLocation != null) {
      _trueSolarTime = _calculateTrueSolarTime(_standardTime, _currentLocation!.longitude);
    }
    notifyListeners();
    calculateAstro();
  }

  void useCurrentTime() {
    if (_currentLocation == null) return;
    _standardTime = _getLocalStandardTime(_currentLocation!.longitude);
    _trueSolarTime = _calculateTrueSolarTime(_standardTime, _currentLocation!.longitude);
    notifyListeners();
    calculateAstro();
  }

  // 🌟 輔助方法 (從 HomePage 移過來)
  DateTime _getLocalStandardTime(double longitude) {
    DateTime localNow = DateTime.now();  // 直接獲取本地時間
    return DateTime(
      localNow.year,
      localNow.month,
      localNow.day,
      localNow.hour,
      localNow.minute,
      localNow.second,
    );
  }


  DateTime _calculateTrueSolarTime(DateTime standardTime, double longitude) {
    double standardMeridian = (longitude / 15.0).round() * 15.0;
    double longitudeDiff = longitude - standardMeridian;
    int longitudeOffsetMinutes = (longitudeDiff * 4).round();
    double eotMinutes = AstroCalculatorService.getEquationOfTime(standardTime.toUtc());
    return standardTime.add(Duration(minutes: longitudeOffsetMinutes + eotMinutes.round()));
  }

  String formatDateTime(DateTime dt) {
    return '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')} ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }
}