import 'package:shared_preferences/shared_preferences.dart';

import '../models/location_model.dart';

class StorageService {
  static const String _keyLastLocation =
      'last_location';

  // 儲存地點
  static Future<void> saveLastLocation(
    LocationModel location,
  ) async {
    final prefs =
        await SharedPreferences.getInstance();
    await prefs.setString(
      _keyLastLocation,
      location.toStorageString(),
    );
  }

  // 讀取上次地點 (如果沒有則回傳預設值：台北)
  static Future<LocationModel>
  getLastLocation() async {
    final prefs =
        await SharedPreferences.getInstance();
    final String? str = prefs.getString(
      _keyLastLocation,
    );
    if (str != null) {
      return LocationModel.fromStorageString(
        str,
      );
    }
    // 預設值
    return LocationModel(
      name: '台北市',
      latitude: 25.0330,
      longitude: 121.5654,
      country: '台灣',
    );
  }
}
