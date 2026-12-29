import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';

abstract class NetworkUtils {
  static Future<bool> isInternetAccess() async {
    return await InternetConnection().hasInternetAccess;
  }

  static fetchData() {}
}
