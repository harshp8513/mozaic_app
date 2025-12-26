import 'package:get/get.dart';
import 'package:mozaic/app/services/authentication_service/authentication_service.dart';
import 'package:mozaic/app/services/internet_service/internet_service.dart';

import 'app/services/api_services/api_services.dart';
import 'app/services/storage_services/storage_services.dart';
import 'app/services/translation/translation_service.dart';
import 'app/services/firebase/firebase_analytics_service.dart';

void initAllServices() {
  Get.put(StorageService(), permanent: true);
  Get.put(TranslationService(), permanent: true);
  Get.put(ApiServices(), permanent: true);
  Get.put(AuthenticationService(), permanent: true);
  Get.put(InternetService(), permanent: true);
  Get.put(FirebaseAnalyticsService());
}
