import 'package:dio/dio.dart';
import 'package:get/get.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:mozaic/app/data/global_constant.dart';
import 'package:mozaic/app/data/log.dart';
import 'package:mozaic/app/models/notificationsmodel.dart';
import 'package:mozaic/app/services/api_services/api_services.dart';
import 'package:mozaic/app/services/firebase/firebase_analytics.dart';

class NotificationViewController extends GetxController {
  RxList<NotificationsModel> notifications = <NotificationsModel>[].obs;
  RxList<NotificationsModel> filterNotifications = <NotificationsModel>[].obs;
  RxInt filterIndex = 1.obs;

  @override
  void onInit() {
    super.onInit();
    FireBaseAnalytics.logEvent(page: 'NotificationView');
  }

  final _apiServices = Get.find<ApiServices>();

  RxList<NotificationsModel> notificationData = <NotificationsModel>[].obs;

  void setNotificationData(List<NotificationsModel> value) => notificationData.value = value;

  PagingController<int, NotificationsModel> pagingController = PagingController(firstPageKey: 1);

  Future<void> getNotifications(int pageKey) async {
    try {
      final response = await _apiServices.get(
        endPoint: ApiEndpoints.notifications,
        queryParameters: {
          'Limit': GlobalConstant.pageLimit,
          'Page': pageKey,
        },
      );
      if (response != null) {
        if (response.statusCode == 200) {
          notifications.value = mapNotifications(response.data);
          setNotificationData(notifications);
          final isLastPage = notifications.length < GlobalConstant.pageLimit;
          if (isLastPage) {
            pagingController.appendLastPage(notificationData);
          } else {
            final nextPageKey = pageKey + 1;
            pagingController.appendPage(notificationData, nextPageKey);
          }

          filterNotifications.value = pagingController.itemList!.where((element) => element.isRead == false).toList();
        }
      }
    } catch (error) {
      pagingController.error = error;
      Log.d(error.toString());
    }
  }

  Future<bool> putReadNotifications(NotificationsModel notification, int index) async {
    if (notification.isRead == false) {
      try {
        if (filterIndex == 1) {
          notifications[index].isRead = true;
        } else {
          // filterNotifications[index].isRead = true;
        }
        update();

        final response = await _apiServices.put(
          endPoint: '${ApiEndpoints.notifications}/${notification.id.toString()}',
          reqData: {'Read': true},
        );
        if (response != null) {
          if (response.statusCode == 200) {
            var data = response.data;
            Log.d('DATA - $data');
            return true;
          } else {
            return false;
          }
        } else {
          return false;
        }
      } on DioException catch (dioErr) {
        if (dioErr.response != null) {
          final data = dioErr.response!.data;
          Log.d('DATA - $data');
        } else {
          final data = dioErr.response!.data;
          Log.d('DATA - $data');
        }
        Log.e('dioErr.toString() ==== ${dioErr.toString()}');
        return false;
      } catch (err) {
        Log.e('dioErr.toString() ==== ${err.toString()}');
        return false;
      }
    }
    return false;
  }

  Future<void> loadMoreFilteredItems() async {
    if (pagingController.nextPageKey != null) {
      await getNotifications(pagingController.nextPageKey!);
      filterNotifications.value = pagingController.itemList!.where((element) => element.isRead == false).toList();
    }
  }
}
