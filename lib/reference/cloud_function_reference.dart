import 'package:cloud_functions/cloud_functions.dart';

const String region = 'asia-southeast2';
const String cloudRunHash = '7hdfb6esgq-et';

HttpsCallable createDirectCallable(String functionName) {
  final String formattedName = functionName.toLowerCase();
  final String url = 'https://$formattedName-$cloudRunHash.a.run.app/';

  return FirebaseFunctions.instanceFor(region: region).httpsCallableFromUrl(
    url,
    options: HttpsCallableOptions(timeout: const Duration(seconds: 60)),
  );
}

HttpsCallable sendTopicNotification = createDirectCallable('sendTopicNotification');
HttpsCallable sendMultipleNotification = createDirectCallable('sendMultipleNotification');
HttpsCallable getCurrentTime = createDirectCallable('getCurrentTime');
HttpsCallable addAuthUser = createDirectCallable('addAuthUser');
HttpsCallable updateAuthUserEmail = createDirectCallable('updateAuthUserEmail');
HttpsCallable updateAuthUserPassword = createDirectCallable('updateAuthUserPassword');

// Pastikan parameter yang dimasukkan adalah nama fungsi aslinya di Node.js
HttpsCallable getUserByPhone = createDirectCallable('getAuthUserByPhoneNumber');
HttpsCallable encryptDataCloud = createDirectCallable('encryptData');
HttpsCallable decryptDataCloud = createDirectCallable('decryptData');
HttpsCallable deleteAllUthUser = createDirectCallable('deleteAllAuthUsers');
