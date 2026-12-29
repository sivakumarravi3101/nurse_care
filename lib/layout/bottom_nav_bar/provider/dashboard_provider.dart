import 'package:flutter/cupertino.dart';

class DashboardProvider {
  DashboardProvider._internal();

  static final instance = DashboardProvider._internal();

  final _indexNotifier = ValueNotifier<int>(0);

  ValueNotifier<int> get indexNotifier => _indexNotifier;

  void changeIndex(int index) {
    if (_indexNotifier.value != index) _indexNotifier.value = index;
  }
}
