import 'package:permission_handler/permission_handler.dart';

class Permissions {
  /// Requests storage/audio permission
  /// Returns true if granted
  static Future<bool> requestStoragePermission() async {
    // Check if already granted
    if (await Permission.storage.isGranted || await Permission.audio.isGranted) {
      return true;
    }

    // Request permissions
    final status = await [
      Permission.storage, // Android <= 12
      Permission.audio,   // Android 13+
    ].request();

    // Return true if either permission granted
    return status[Permission.storage]?.isGranted == true ||
        status[Permission.audio]?.isGranted == true;
  }
}
