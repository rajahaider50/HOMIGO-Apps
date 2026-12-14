import 'package:firebase_core/firebase_core.dart';
import 'core/constants.dart';

class DefaultFirebaseOptions {
  static const FirebaseOptions android = FirebaseOptions(
    apiKey: FirebaseCfg.apiKey,
    appId: FirebaseCfg.appId,
    messagingSenderId: FirebaseCfg.messagingSenderId,
    projectId: FirebaseCfg.projectId,
    authDomain: FirebaseCfg.authDomain,
    databaseURL: FirebaseCfg.databaseURL,
    storageBucket: FirebaseCfg.storageBucket,
  );
}
