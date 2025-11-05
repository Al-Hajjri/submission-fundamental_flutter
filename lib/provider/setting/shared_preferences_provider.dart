import 'package:flutter/material.dart';
import 'package:restogo/data/model/app_setting.dart';
import 'package:restogo/service/shared_preferences_service.dart';

class SharedPreferencesProvider extends ChangeNotifier {
  final SharedPreferencesService _service;
  SharedPreferencesProvider(this._service);

  String _message = "";
  String get message => _message;

  AppSettings? _setting;
  AppSettings? get setting => _setting;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  Future<void> saveSettingValue(AppSettings value) async {
    _isLoading = true;
    notifyListeners();

    try {
      await _service.saveSettingValue(value);
      _setting = value;
      _message = "Your data is saved";
    } catch (e) {
      _message = "Failed to save your data";
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> getSettingValue() async {
    try {
      _setting = _service.getSettingValue();
      _message = "Data successfully retrieved";
    } catch (e) {
      _message = "Failed to get your data";
    }
    notifyListeners();
  }
}
