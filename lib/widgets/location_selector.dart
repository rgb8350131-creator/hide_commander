import 'package:flutter/material.dart';

import '../models/location_model.dart';
import '../services/location_data_service.dart';
import '../services/storage_service.dart';

class LocationSelector
    extends StatefulWidget {
  final Function(LocationModel)
  onLocationSelected;

  const LocationSelector({
    super.key,
    required this.onLocationSelected,
  });

  @override
  State<LocationSelector> createState() =>
      _LocationSelectorState();
}

class _LocationSelectorState
    extends State<LocationSelector> {
  LocationModel? _selectedLocation;
  List<LocationModel> _allLocations = [];

  @override
  void initState() {
    super.initState();
    _allLocations =
        LocationDataService.getAllLocations();
    _loadLastLocation();
  }

  Future<void> _loadLastLocation() async {
    LocationModel lastLoc =
        await StorageService.getLastLocation();

    // 🌟 安全防護網：確保讀取出來的地點，真的存在於我們的下拉選單列表中
    LocationModel? matchedLoc;
    try {
      // 使用 name 和 country 來尋找，避免浮點數精度問題
      matchedLoc = _allLocations.firstWhere(
        (loc) =>
            loc.name == lastLoc.name &&
            loc.country == lastLoc.country,
      );
    } catch (e) {
      // 如果找不到（例如列表更新了，舊的地點被刪除），則預設為列表第一個
      matchedLoc = _allLocations.isNotEmpty
          ? _allLocations.first
          : null;
    }

    if (matchedLoc != null) {
      setState(() {
        _selectedLocation = matchedLoc;
      });
      widget.onLocationSelected(
        matchedLoc,
      ); // 通知父層
    }
  }

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<
      LocationModel
    >(
      value: _selectedLocation,
      // decoration: const InputDecoration(
      //   labelText: '選擇地點',
      // ),
      items: _allLocations.map((
        LocationModel loc,
      ) {
        return DropdownMenuItem<
          LocationModel
        >(
          value: loc,
          child: Text(
            '${loc.country} - ${loc.name}',
          ),
        );
      }).toList(),
      onChanged: (LocationModel? newValue) {
        if (newValue != null) {
          setState(() {
            _selectedLocation = newValue;
          });
          StorageService.saveLastLocation(
            newValue,
          ); // 記住選擇
          widget.onLocationSelected(
            newValue,
          );
        }
      },
    );
  }
}
