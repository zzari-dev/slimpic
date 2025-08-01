import 'dart:io';
import 'package:permission_handler/permission_handler.dart';
import 'package:device_info_plus/device_info_plus.dart';

class PermissionService {
  static Future<bool> requestStoragePermission() async {
    if (!Platform.isAndroid) return true;
    
    if (Platform.isAndroid) {
      final androidInfo = await DeviceInfoPlugin().androidInfo;
      
      if (androidInfo.version.sdkInt >= 33) {
        // Android 13+ (API 33+)
        final status = await Permission.photos.request();
        return status.isGranted;
      } else if (androidInfo.version.sdkInt >= 30) {
        // Android 11+ (API 30+)
        final status = await Permission.manageExternalStorage.request();
        return status.isGranted;
      } else {
        // Android 10 이하
        final status = await Permission.storage.request();
        return status.isGranted;
      }
    }
    
    return true;
  }
}