import '../models/location_model.dart';

class LocationDataService {
  // 🌟 台灣 22 個完整縣市 (附帶精確經緯度，用於計算地方時)
  static final List<LocationModel>
  taiwanLocations = [
    // 六都
    LocationModel(
      name: '台北市',
      latitude: 25.0330,
      longitude: 121.5654,
      country: '台灣',
    ),
    LocationModel(
      name: '新北市',
      latitude: 25.0124,
      longitude: 121.4659,
      country: '台灣',
    ),
    LocationModel(
      name: '桃園市',
      latitude: 24.9936,
      longitude: 121.3010,
      country: '台灣',
    ),
    LocationModel(
      name: '台中市',
      latitude: 24.1477,
      longitude: 120.6736,
      country: '台灣',
    ),
    LocationModel(
      name: '台南市',
      latitude: 22.9999,
      longitude: 120.2269,
      country: '台灣',
    ),
    LocationModel(
      name: '高雄市',
      latitude: 22.6273,
      longitude: 120.3014,
      country: '台灣',
    ),

    // 3個市
    LocationModel(
      name: '基隆市',
      latitude: 25.1283,
      longitude: 121.7419,
      country: '台灣',
    ),
    LocationModel(
      name: '新竹市',
      latitude: 24.8018,
      longitude: 120.9702,
      country: '台灣',
    ),
    LocationModel(
      name: '嘉義市',
      latitude: 23.4811,
      longitude: 120.4490,
      country: '台灣',
    ),

    // 13個縣
    LocationModel(
      name: '新竹縣',
      latitude: 24.8267,
      longitude: 121.0119,
      country: '台灣',
    ),
    LocationModel(
      name: '苗栗縣',
      latitude: 24.5648,
      longitude: 120.8185,
      country: '台灣',
    ),
    LocationModel(
      name: '彰化縣',
      latitude: 24.0761,
      longitude: 120.5438,
      country: '台灣',
    ),
    LocationModel(
      name: '南投縣',
      latitude: 23.9611,
      longitude: 120.9719,
      country: '台灣',
    ),
    LocationModel(
      name: '雲林縣',
      latitude: 23.7092,
      longitude: 120.4317,
      country: '台灣',
    ),
    LocationModel(
      name: '嘉義縣',
      latitude: 23.4518,
      longitude: 120.2554,
      country: '台灣',
    ),
    LocationModel(
      name: '屏東縣',
      latitude: 22.6830,
      longitude: 120.4879,
      country: '台灣',
    ),
    LocationModel(
      name: '宜蘭縣',
      latitude: 24.7025,
      longitude: 121.7378,
      country: '台灣',
    ),
    LocationModel(
      name: '花蓮縣',
      latitude: 23.9865,
      longitude: 121.6053,
      country: '台灣',
    ),
    LocationModel(
      name: '台東縣',
      latitude: 22.7970,
      longitude: 121.1133,
      country: '台灣',
    ),
    LocationModel(
      name: '澎湖縣',
      latitude: 23.5712,
      longitude: 119.5793,
      country: '台灣',
    ),
    LocationModel(
      name: '金門縣',
      latitude: 24.4319,
      longitude: 118.3311,
      country: '台灣',
    ),
    LocationModel(
      name: '連江縣(馬祖)',
      latitude: 26.1974,
      longitude: 119.9506,
      country: '台灣',
    ),
  ];

  // 國際城市 (您可以繼續擴充)
  static final List<LocationModel>
  internationalLocations = [
    LocationModel(
      name: '北京',
      latitude: 39.9042,
      longitude: 116.4074,
      country: '中國',
    ),
    LocationModel(
      name: '上海',
      latitude: 31.2304,
      longitude: 121.4737,
      country: '中國',
    ),
    LocationModel(
      name: '東京',
      latitude: 35.6895,
      longitude: 139.6917,
      country: '日本',
    ),
    LocationModel(
      name: '大阪',
      latitude: 34.6937,
      longitude: 135.5023,
      country: '日本',
    ),
    LocationModel(
      name: '首爾',
      latitude: 37.5665,
      longitude: 126.9780,
      country: '韓國',
    ),
    LocationModel(
      name: '曼谷',
      latitude: 13.7563,
      longitude: 100.5018,
      country: '泰國',
    ),
    LocationModel(
      name: '新加坡',
      latitude: 1.3521,
      longitude: 103.8198,
      country: '新加坡',
    ),
    LocationModel(
      name: '吉隆坡',
      latitude: 3.1390,
      longitude: 101.6869,
      country: '馬來西亞',
    ),
    LocationModel(
      name: '紐約',
      latitude: 40.7128,
      longitude: -74.0060,
      country: '美國',
    ),
    LocationModel(
      name: '洛杉磯',
      latitude: 34.0522,
      longitude: -118.2437,
      country: '美國',
    ),
    LocationModel(
      name: '舊金山',
      latitude: 37.7749,
      longitude: -122.4194,
      country: '美國',
    ),
    LocationModel(
      name: '倫敦',
      latitude: 51.5074,
      longitude: -0.1278,
      country: '英國',
    ),
    LocationModel(
      name: '巴黎',
      latitude: 48.8566,
      longitude: 2.3522,
      country: '法國',
    ),
    LocationModel(
      name: '溫哥華',
      latitude: 49.2827,
      longitude: -123.1207,
      country: '加拿大',
    ),
    LocationModel(
      name: '多倫多',
      latitude: 43.6532,
      longitude: -79.3832,
      country: '加拿大',
    ),
    LocationModel(
      name: '雪梨',
      latitude: -33.8688,
      longitude: 151.2093,
      country: '澳洲',
    ),
    LocationModel(
      name: '墨爾本',
      latitude: -37.8136,
      longitude: 144.9631,
      country: '澳洲',
    ),
  ];

  static List<LocationModel>
  getAllLocations() {
    // 將台灣放在前面，國際城市在後面
    return [
      ...taiwanLocations,
      ...internationalLocations,
    ];
  }
}
