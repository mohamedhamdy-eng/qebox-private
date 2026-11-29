import 'package:cloud_functions/cloud_functions.dart';

import 'app_environment.dart';

extension AppCallable on FirebaseFunctions {
  /// A server function by name: on Cloud Functions as before, or on the demo server
  /// when the demo build sets FUNCTIONS_URL.
  HttpsCallable callable(String name) {
    final base = AppFirebaseOptions.functionsUrl;
    return base.isEmpty
        ? httpsCallable(name)
        : httpsCallableFromUrl('$base/$name');
  }
}
