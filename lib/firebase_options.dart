import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show defaultTargetPlatform, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    
    // Sabit (const) olarak tanımlanan webOptions
    const FirebaseOptions webOptions = FirebaseOptions(
      apiKey: "AIzaSyD56KOG2aS_FMYTLS3NEUMT3xDkL82YsI4",
      authDomain: "ozgeceyizkasa.firebaseapp.com",
      projectId: "ozgeceyizkasa",
      storageBucket: "ozgeceyizkasa.appspot.com",
      messagingSenderId: "1049253736694",
      appId: "1:1049253736694:web:294505e4f2a1be246ebcd7",
    );
    final FirebaseOptions iosOptions = FirebaseOptions(
      apiKey: webOptions.apiKey, 
      appId: "1:1049253736694:ios:xxxxxxxxxxxxxxxxx",
      messagingSenderId: webOptions.messagingSenderId,
      projectId: webOptions.projectId,
      storageBucket: webOptions.storageBucket,
    );


    switch (defaultTargetPlatform) {
      case TargetPlatform.iOS:
        return iosOptions;
      case TargetPlatform.macOS:
      case TargetPlatform.windows:
      case TargetPlatform.linux:
      case TargetPlatform.android:
      case TargetPlatform.fuchsia:
        return webOptions; 
    }
  }
}