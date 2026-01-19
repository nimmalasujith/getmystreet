import 'dart:io';

import 'package:flutter/foundation.dart';

String getPlatform() {
  if (kIsWeb) {
    return "Web";
  } else if (Platform.isAndroid) {
    return "Android";
  } else if (Platform.isIOS) {
    return "iOS";
  } else if (Platform.isWindows) {
    return "Windows";
  } else if (Platform.isMacOS) {
    return "macOS";
  } else if (Platform.isLinux) {
    return "Linux";
  } else {
    return "Unknown";
  }
}