import 'dart:io';
import 'network_info.dart';

class NetworkInfoImpl implements NetworkInfo {

  /// Checks if the device is connected to the internet by attempting to look up a well-known address.
  @override
  Future<bool> get isConnected async {
    try {
      final result = await InternetAddress.lookup('www.google.com');
      return result.isNotEmpty && result.first.rawAddress.isNotEmpty;
    } catch (_) {
      return false;
    }
  }
}
