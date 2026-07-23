import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;


class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        return macos;
      case TargetPlatform.windows:
        return windows;
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for linux - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyCvomo4gxLdc_d4rdqD5M6FT-O4jcJRhBo',
    appId: '1:734363378727:web:cb75c786ce10531321da02',
    messagingSenderId: '734363378727',
    projectId: 'navi-5897f',
    authDomain: 'navi-5897f.firebaseapp.com',
    storageBucket: 'navi-5897f.firebasestorage.app',
    measurementId: 'G-PYDC9Z8V7W',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyADP1iPgVmPZadDu5Z6Df-Tdxkblg-XFmQ',
    appId: '1:734363378727:android:1c41359ed3e1de5e21da02',
    messagingSenderId: '734363378727',
    projectId: 'navi-5897f',
    storageBucket: 'navi-5897f.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyDFnlrHBwxQ5an_Zw9uUMcSCNrFlEX3NWA',
    appId: '1:734363378727:ios:79af349bae81487021da02',
    messagingSenderId: '734363378727',
    projectId: 'navi-5897f',
    storageBucket: 'navi-5897f.firebasestorage.app',
    iosBundleId: 'com.example.navi',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyDFnlrHBwxQ5an_Zw9uUMcSCNrFlEX3NWA',
    appId: '1:734363378727:ios:79af349bae81487021da02',
    messagingSenderId: '734363378727',
    projectId: 'navi-5897f',
    storageBucket: 'navi-5897f.firebasestorage.app',
    iosBundleId: 'com.example.navi',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyCvomo4gxLdc_d4rdqD5M6FT-O4jcJRhBo',
    appId: '1:734363378727:web:c8f5fa22307663f221da02',
    messagingSenderId: '734363378727',
    projectId: 'navi-5897f',
    authDomain: 'navi-5897f.firebaseapp.com',
    storageBucket: 'navi-5897f.firebasestorage.app',
    measurementId: 'G-8MZ3BEP0X4',
  );
}
