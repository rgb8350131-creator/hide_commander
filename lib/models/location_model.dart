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
    return LocationModel(
      country: parts[0],
      name: parts[1],
      latitude: double.parse(parts[2]),
      longitude: double.parse(parts[3]),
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
