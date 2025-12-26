import 'package:country_picker_pro/country_picker_pro.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:mozaic/app/data/app_colors.dart';
import 'package:mozaic/app/data/global_constant.dart';
import 'package:mozaic/app/data/json/country_json.dart';
import 'package:mozaic/app/data/log.dart';
import 'package:mozaic/app/data/text_styles.dart';
import 'package:mozaic/app/services/translation/translation_service.dart';
import 'package:mozaic/app/widgets/custom_list_tile.dart';
import 'package:mozaic/app/widgets/custom_network_image_widget.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:url_launcher/url_launcher.dart';

import 'app_images.dart';

double kHeight = Get.mediaQuery.size.height;
double kWidth = Get.mediaQuery.size.width;
double kShortestSide = Get.mediaQuery.size.shortestSide;
bool kIsSmallestWidth = (Get.mediaQuery.size.shortestSide <= 380 &&
        Get.mediaQuery.size.shortestSide >= 350)
    ? true
    : false;
bool kIsMediumWidth = (Get.mediaQuery.size.shortestSide <= 410 &&
        Get.mediaQuery.size.shortestSide >= 381)
    ? true
    : false;
bool kIsIPad = kShortestSide >= 600;

double heightRatio = kHeight / 932; // According to design in iPhone 15 Pro Max
double widthRatio = kWidth / 430; // According to design in iPhone 15 Pro Max

double topInset = Get.mediaQuery.padding.top;
double bottomInset = Get.mediaQuery.padding.bottom;

String capitalizeWords(String input) {
  if (input.isEmpty) return input;
  return input
      .split(' ')
      .map((word) => word[0].toUpperCase() + word.substring(1))
      .join(' ');
}

extension MillisecondsToTime on String {
  String toMinutesAndSeconds() {
    int milliseconds = int.tryParse(this) ?? 0;

    int seconds = (milliseconds / 1000).floor();

    int minutes = (seconds / 60).floor();
    int remainingSeconds = seconds % 60;

    return '$minutes:$remainingSeconds';
  }
}

BoxDecoration getGradientButton() {
  return BoxDecoration(
    gradient: const LinearGradient(
      stops: [0, 1],
      begin: Alignment(0.26, -1.4),
      end: Alignment(0.29, 1.4),
      colors: [
        Color(0xFF991EFF),
        Color(0xFF56BBFF),
      ],
    ),
    borderRadius: BorderRadius.circular(50),
  );
}

void showErrorDialog(String message) {
  showDialog(
    barrierDismissible: false,
    context: Get.context!,
    builder: (BuildContext context) {
      return AlertDialog(
        alignment: Alignment.center,
        title: const Text('Error', style: TextStyle(color: Colors.white)),
        content: Text(message,maxLines: 5, style: const TextStyle(color: Colors.white)),
        actions: [
          TextButton(
            child: const Text('OK'),
            onPressed: () {
              Get.back();
            },
          ),
        ],
      );
    },
  );
}

Widget getLoaderBack(bool isLoading) {
  return isLoading
      ? const Opacity(
          opacity: 0.8,
          child: ModalBarrier(dismissible: false, color: Colors.black),
        )
      : const SizedBox();
}

Widget getLoader(bool isLoading) {
  return isLoading
      ? const Center(
          child: CircularProgressIndicator(),
        )
      : const SizedBox();
}

String formatTotal(double total) {
  final translateService = Get.find<TranslationService>();
  final oCcy = new NumberFormat('#,##0.00', translateService.langCode.value);
  return oCcy.format(total);
}

Widget transactionCard({
  required void Function()? onTap,
  required String transactionProfileImage,
  required String userName,
  required String transactionType,
  required String quantity,
  required String transactionDate,
  required Widget transactionTypeBadge,
}) {
  return GestureDetector(
    onTap: onTap,
    child: Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12.w),
      ),
      margin: EdgeInsets.only(bottom: 8.h, right: 20.w, left: 20.w),
      height: kIsIPad ? 78.h : 68.h,
      padding: EdgeInsets.only(left: 12.w),
      child: Center(
        child: Row(
          children: [
            Container(
              clipBehavior: Clip.antiAlias,
              decoration: const BoxDecoration(shape: BoxShape.circle),
              height: 40.h,
              width: 40.h,
              child: networkImage(imageUrl: transactionProfileImage),
            ),
            SizedBox(width: 8.0.w),
            Container(
              color: Colors.transparent,
              width: kWidth - 115.w,
              padding: EdgeInsets.only(top: 10.h),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        userName,
                        style: interTextStyle.copyWith(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w600,
                          height: 1.4,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(width: 4.h),
                      Text(
                        '$transactionType \$$quantity',
                        style: interTextStyle.copyWith(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w600,
                          height: 1.4,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 4.h),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        transactionDate,
                        style: interTextStyle.copyWith(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w500,
                            height: 1.33,
                            color: AppColors.secondaryTextColor),
                      ),
                      SizedBox(width: 4.h),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Container(
                            padding: EdgeInsets.symmetric(
                                horizontal: 12.0, vertical: 2.0),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(50.0),
                              color: transactionType == '+'
                                  ? Color(0xFF5DFE98)
                                  : Color(0xFFFFCA63),
                            ),
                            child: Text(
                              transactionType == '+'
                                  ? 'received'.tr
                                  : 'sent'.tr,
                              style: interTextStyle.copyWith(
                                fontSize: 12.sp,
                                color: Colors.black,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  )
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

ThemeData keyboardToolbarTheme(BuildContext context) {
  return Theme.of(context).copyWith(
    disabledColor: AppColors.disableArrow,
    iconTheme: IconTheme.of(context).copyWith(
      color: AppColors.enableArrow,
      size: 35,
    ),
  );
}

permissionAlert({
  required String title,
  required String content,
}) {
  showDialog(
    barrierDismissible: false,
    context: Get.context!,
    builder: (BuildContext context) {
      return AlertDialog(
        title: Text(title),
        content: Text(content),
        actions: <Widget>[
          TextButton(
            onPressed: () {
              Get.back();
            },
            child: Text('doNotAllow'.tr),
          ),
          TextButton(
            onPressed: () {
              Get.back();
              openAppSettings();
            },
            child: Text('allow'.tr),
          )
        ],
      );
    },
  );
}

List<String> getCountriesToRemove() {
  List<String> remove = [];
  countryCodes.forEach((element) {
    if (element['iso2_cc'].toString().toLowerCase() != 'us') {
      remove.add(element['iso2_cc']);
    }
  });
  return remove;
}

void openCountryPicker(BuildContext context, ValueChanged<Country> onSelect,
    {bool showPhoneCode = false}) {
  CountrySelector(
    context: context,
    // countryPreferred: <String>['US'],
    // remove: getCountriesToRemove(),
    showPhoneCode: showPhoneCode,
    appBarTitle: '',
    onSelect: onSelect,
    listType: ListType.list,
    appBarBackgroundColour: Colors.black,
    appBarFontSize: 20.sp,
    appBarFontStyle: FontStyle.normal,
    appBarFontWeight: FontWeight.bold,
    appBarTextColour: Colors.white,
    appBarTextCenterAlign: true,
    backgroundColour: Colors.black,
    backIcon: Icons.arrow_back,
    backIconColour: Colors.white,
    countryFontStyle: FontStyle.normal,
    countryFontWeight: FontWeight.w500,
    countryTextColour: Colors.white,
    countryTitleSize: 18.sp,
    dividerColour: Colors.white38,
    searchBarAutofocus: true,
    searchBarIcon: Icons.search,
    searchBarBackgroundColor: Colors.black,
    searchBarBorderColor: Colors.white.withOpacity(0.85),
    searchBarBorderWidth: 1.5,
    searchBarOuterBackgroundColor: Colors.black,
    searchBarTextColor: Colors.white,
    searchBarHintColor: Colors.white,
    countryTheme: CountryThemeData(appBarBorderRadius: 10, flagSize: 26.sp),
    showSearchBox: true,
  );
}

String? isDobValid(String? value) {
  if (value == null || value.trim().isEmpty) {
    return 'pleaseEnterDOB'.tr;
  } else if (value == '00/00/0000') {
    return 'invalidBirthdate'.tr;
  } else if (value.length < 10) {
    return 'invalidBirthdateShouldBe'.tr;
  }
  try {
    DateFormat format = DateFormat('MM/dd/yyyy');
    final dob = format.parseStrict(value);
    final now = DateTime(
        DateTime.now().year, DateTime.now().month, DateTime.now().day, 0, 0, 0);
    final min = now.subtract(Duration(
        days: GlobalConstant.daysInYear * GlobalConstant.minAgeAllowed));
    final max = now.subtract(Duration(
        days: GlobalConstant.daysInYear * GlobalConstant.maxAgeAllowed));

    if (dob.isAfter(min) || dob.isBefore(max)) {
      return 'ageShouldBeBetween'
          .tr
          .replaceAll(RegExp('@1'), '${GlobalConstant.minAgeAllowed}')
          .replaceAll(RegExp('@2'), '${GlobalConstant.maxAgeAllowed}');
    }
  } catch (e) {
    return 'invalidBirthdateShouldBe'.tr;
  }
  return null;
}

void disposeKeyboard() {
  return FocusManager.instance.primaryFocus?.unfocus();
}

String greetings() {
  final currentTime = DateTime.now();
  final hour = currentTime.hour;
  if (hour < 12) {
    return 'morning'.tr;
  } else if (hour < 18) {
    return 'afternoon'.tr;
  } else {
    return 'evening'.tr;
  }
}

String getFirstPayoutStepsTitle(String title) {
  switch (title) {
    case 'verify_identification':
      return 'identityVerification'.tr;
    case 'add_payout_method':
      return 'addPaymentMethod'.tr;
    case 'add_contact':
      return 'addContact'.tr;
    case 'make_payment':
      return 'makeWithdraw'.tr;
    //
    case 'task_verify_identity':
      return 'verifyIdentity'.tr;
    case 'task_add_payout_method':
      return 'bankOrDebitCard'.tr;
    case 'task_accept_payment_request':
      return 'acceptAPayment'.tr;
    default:
      return title;
  }
}

class Toast {
  //Info Toast
  static infoToast({required String message}) {
    return Get.showSnackbar(
      GetSnackBar(
        borderColor: Color(0xFF82F4FB),
        borderRadius: 12.0,
        padding: EdgeInsets.all(12.0),
        backgroundColor: AppColors.surfaceBackground,
        margin: EdgeInsets.all(20.0),
        duration: const Duration(seconds: 2),
        animationDuration: const Duration(milliseconds: 700),
        snackPosition: SnackPosition.TOP,
        messageText: _messageText(AppImages.subtract, 'Info', message,
            Color(0xFF82F4FB).withOpacity(0.1)),
      ),
    );
  }

  //Warning Toast
  static warningToast({required String message}) {
    return Get.showSnackbar(
      GetSnackBar(
        borderColor: Color(0xFFFFCA63),
        borderRadius: 12.0,
        padding: EdgeInsets.all(12.0),
        backgroundColor: AppColors.surfaceBackground,
        margin: EdgeInsets.all(20.0),
        duration: const Duration(seconds: 2),
        animationDuration: const Duration(milliseconds: 700),
        snackPosition: SnackPosition.TOP,
        messageText: _messageText(AppImages.warning, 'Warning', message,
            Color(0xFFFFCA63).withOpacity(0.1)),
      ),
    );
  }

  //Error Toast
  static errorToast({required String message}) {
    return Get.showSnackbar(
      GetSnackBar(
        borderColor: Color(0xFFFE768E),
        borderRadius: 12.0,
        padding: EdgeInsets.all(12.0),
        backgroundColor: AppColors.surfaceBackground,
        margin: EdgeInsets.all(20.0),
        duration: const Duration(seconds: 2),
        animationDuration: const Duration(milliseconds: 700),
        snackPosition: SnackPosition.TOP,
        messageText: _messageText(AppImages.closeRounded, 'Error', message,
            Color(0xFFFE768E).withOpacity(0.1)),
      ),
    );
  }

  //Success Toast
  static successToast({required String message}) {
    return Get.showSnackbar(
      GetSnackBar(
        borderColor: Color(0xFF5DFE98),
        borderRadius: 12.0,
        padding: EdgeInsets.all(12.0),
        backgroundColor: AppColors.surfaceBackground,
        margin: EdgeInsets.all(20.0),
        duration: const Duration(seconds: 2),
        animationDuration: const Duration(milliseconds: 700),
        snackPosition: SnackPosition.TOP,
        messageText: _messageText(AppImages.checkRounded, 'Success', message,
            Color(0xFF5DFE98).withOpacity(0.1)),
      ),
    );
  }

  static Widget _messageText(
      String icon, String title, String message, Color iconBgColor) {
    return listTile(
      leading: Container(
        padding: EdgeInsets.all(10.0),
        decoration: BoxDecoration(
          color: iconBgColor,
          shape: BoxShape.circle,
        ),
        child: Image.asset(
          icon,
          height: 20.0.h,
          width: 20.0.w,
        ),
      ),
      title: Text(
        title,
        style: interTextStyle.copyWith(
          fontWeight: FontWeight.w600,
          fontSize: 14.0.sp,
          color: Colors.white,
        ),
      ),
      subTitle: Text(
        message,
        maxLines: 5,
        style: interTextStyle.copyWith(
          fontWeight: FontWeight.w500,
          fontSize: 12.0.sp,
          color: AppColors.secondaryTextColor,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      trailing: GestureDetector(
        onTap: () {
          Get.back();
        },
        child: Icon(
          Icons.close_rounded,
          color: Color(0xFF99A0A7),
        ),
      ),
      spaceTitleSubTitle: 0,
      spaceLeadingTitle: 12.0,
    );
  }
}

bool isValidWebUrl(String url) {
  String pattern =
      r'[\w-]+(\.[\w-]+)+([\w.,@?^=%&amp;:/~+#-]*[\w@?^=%&amp;/~+#-])?';
  RegExp regExp = new RegExp(pattern);
  return regExp.hasMatch(url);
}

bool isOnly0s(String str) {
  String pattern = r'^(?=.*?[1-9])\d+(\.\d+)?$';
  RegExp regExp = new RegExp(pattern);
  return regExp.hasMatch(str) == false;
}

void openMailComposer(String emailId) async {
  final Uri params = Uri(
    scheme: 'mailto',
    path: emailId,
  );
  if (await canLaunchUrl(params)) {
    await launchUrl(params);
  } else {
    Log.d('Could not launch in openMailComposer $params');
    Toast.errorToast(message: 'somethingWentWrong'.tr);
  }
}

void openLink(String link, String path, {bool isExternal = false}) async {
  final Uri params = Uri(
    scheme: 'https',
    host: link,
    path: path,
  );
  if (await canLaunchUrl(params)) {
    await launchUrl(
      params,
      mode: isExternal?LaunchMode.externalApplication:LaunchMode.platformDefault
    );
  } else {
    Log.d('Could not launch in openLink $params');
    Toast.errorToast(message: 'somethingWentWrong'.tr);
  }
}

String paymentStatus({required String status}) {
  switch (status.toLowerCase()) {
    case 'posted':
      return 'succeeded'.tr;
    case 'sent':
      return 'succeeded'.tr;
    case 'completed':
      return 'succeeded'.tr;
    case 'received':
      return 'succeeded'.tr;
    case 'pending':
      return 'processing'.tr;
    case 'processing':
      return 'processing'.tr;
    case 'declined':
      return 'failed'.tr;
    case 'suspended':
      return 'failed'.tr;
    case 'failed':
      return 'failed'.tr;
    default:
      return 'processing'.tr;
  }
}

Color paymentStatusColor({required String status}) {
  switch (status.toLowerCase()) {
    case 'posted':
      return Color(0xFF5DFE98);
    case 'sent':
      return Color(0xFF5DFE98);
    case 'completed':
      return Color(0xFF5DFE98);
    case 'received':
      return Color(0xFF5DFE98);
    case 'pending':
      return Color(0xFF31E1F9);
    case 'processing':
      return Color(0xFF31E1F9);
    case 'declined':
      return Color(0xFFFE768E);
    case 'suspended':
      return Color(0xFFFE768E);
    default:
      return Color(0xFFFE768E);
  }
}

String capitalizeUsername(String input) {
  if (input.isEmpty) return input;
  return input
      .split(' ')
      .map((word) => word[0].toUpperCase() + word.substring(1))
      .join(' ');
}

// String convertToAgo(DateTime input) {
//   Duration diff = DateTime.now().difference(input);
//   if (diff.inDays >= 360) {
//     return '';
//   } else if (diff.inDays >= 1) {
//     return '${diff.inDays} ${'dayAgo'.tr}';
//   } else if (diff.inHours >= 1) {
//     return '${diff.inHours} ${'hourAgo'.tr}';
//   } else if (diff.inMinutes >= 1) {
//     return '${diff.inMinutes} ${'minuteAgo'.tr}';
//   } else if (diff.inSeconds >= 1) {
//     return '${diff.inSeconds} ${'secondAgo'.tr}';
//   } else {
//     return 'justNow'.tr;
//   }
// }

String convertToAgo(DateTime input) {
  Duration diff = DateTime.now().difference(input);

  if (diff.inDays == 1) {
    return '1 ${'dayAgo'.tr}';
  } else if (diff.inDays == 2) {
    return '2 ${'dayAgo'.tr}';
  } else if (diff.inDays >= 3) {
    return '';
  } else if (diff.inHours >= 1) {
    return '${diff.inHours} ${'hourAgo'.tr}';
  } else if (diff.inMinutes >= 1) {
    return '${diff.inMinutes} ${'minuteAgo'.tr}';
  } else if (diff.inSeconds >= 1) {
    return '${diff.inSeconds} ${'secondAgo'.tr}';
  } else {
    return 'justNow'.tr;
  }
}

// String dateTimeFormat(DateTime input) {
//   DateTime now = DateTime.now();
//   Duration diff = now.difference(input);
//   DateFormat timeFormat = DateFormat('hh:mm a');
//   if (diff.inDays == 0) {
//     String time = timeFormat.format(input);
//     return 'today'.tr + ' ' + time;
//   }
//   else if (diff.inDays == 1) {
//     String time = timeFormat.format(input);
//     return 'yesterday'.tr + ' ' + time;
//   }
//   else {
//     String formattedDate = DateFormat('MMM dd, yyyy').format(input);
//     return formattedDate;
//   }
// }

String formatDate(DateTime date) {
  DateTime now = DateTime.now();

  if (isSameDay(date, now)) {
    return 'today'.tr + ' ' + DateFormat.jm().format(date);
  }
  if (isSameDay(date, now.subtract(Duration(days: 1)))) {
    return 'yesterday'.tr + ' ' + DateFormat.jm().format(date);
  }
  return DateFormat('MMM dd, yyyy').format(date);
}

bool isSameDay(DateTime date1, DateTime date2) {
  return date1.year == date2.year &&
      date1.month == date2.month &&
      date1.day == date2.day;
}
