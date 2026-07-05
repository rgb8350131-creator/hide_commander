class LocationModel {
  final String name;
  final double latitude;
  final double longitude;
  final String country;

  LocationModel({
    required this.name,
    required this.latitude,
    required this.longitude,
    required this.country,
  });

  // 轉換成字串，方便儲存
  String toStorageString() =>
      '$country|$name|$latitude|$longitude';

  // 從字串還原
  factory LocationModel.fromStorageString(
    String str,
  ) {
    final parts = str.split('|');
    // 驗證格式：必須有 4 個部分
    if (parts.length != 4) {
      // 格式錯誤時回傳預設值（台北）
      return LocationModel(
        name: '台北市',
        latitude: 25.0330,
        longitude: 121.5654,
        country: '台灣',
      );
    }
    // 驗證經緯度是否為有效數字
    final latitude = double.tryParse(parts[2]);
    final longitude = double.tryParse(parts[3]);
    if (latitude == null || longitude == null) {
      // 解析失敗時回傳預設值（台北）
      return LocationModel(
        name: '台北市',
        latitude: 25.0330,
        longitude: 121.5654,
        country: '台灣',
      );
    }
    return LocationModel(
      country: parts[0],
      name: parts[1],
      latitude: latitude,
      longitude: longitude,
    );
  }

  // 實現 == 運算子：只比較名稱和國家，忽略經緯度的浮點數誤差
  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is LocationModel &&
        other.name == name &&
        other.country == country;
  }

  // 實現 hashCode：配合 == 運算子
  @override
  int get hashCode {
    return name.hashCode ^ country.hashCode;
  }
}
