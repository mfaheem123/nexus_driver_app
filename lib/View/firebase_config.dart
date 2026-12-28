import 'dart:io';
import 'package:firebase_core/firebase_core.dart';

class ConfigFirebaseConfig {
  static FirebaseOptions get platformOptions {
    if (Platform.isIOS || Platform.isMacOS) {
      // iOS and MacOS — values from GoogleService-Info.plist
      return const FirebaseOptions(
        appId: '1:532500206034:ios:d20edd6ca502c3ab97f80b',
        apiKey: 'AIzaSyC4DTpY1IF4zhcOnTf4Sng150TbWr_44Fw',
        projectId: 'nexus-texh-group-ltd',
        messagingSenderId: '532500206034',
        storageBucket: 'nexus-texh-group-ltd.firebasestorage.app',
        iosBundleId: 'com.nexus.driverApp',
      );
    } else {
      // Android — values from google-services.json
      return const FirebaseOptions(
        appId: '1:532500206034:android:0a0db606acd1fe0e97f80b',
        apiKey: 'AIzaSyAzvp_IeHtCbWpIyRxOusMFktg3NK6AwA8',
        projectId: 'nexus-texh-group-ltd',
        messagingSenderId: '532500206034',
        storageBucket: 'nexus-texh-group-ltd.firebasestorage.app',
      );
    }
  }
}