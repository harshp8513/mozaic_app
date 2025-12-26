import 'package:animated_digit/animated_digit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:mozaic/app/data/app_colors.dart';
import 'package:mozaic/app/data/app_images.dart';
import 'package:mozaic/app/data/global_constant.dart';
import 'package:mozaic/app/data/text_styles.dart';
import 'package:mozaic/app/data/utils.dart';
import 'package:mozaic/app/models/contractmodel.dart';
import 'package:mozaic/app/modules/contract_detail/controllers/contract_detail_controller.dart';
import 'package:mozaic/app/routes/app_pages.dart';
import 'package:mozaic/app/widgets/custom_network_image_widget.dart';
import 'package:mozaic/flavors/build_config.dart';
import 'package:super_tooltip/super_tooltip.dart';

Widget bottomNavLine() {
  return Align(
    alignment: Alignment.bottomCenter,
    child: Container(
      height: 3.h,
      width: kWidth,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF991EFF),
            Color(0xFF7D60FF),
          ],
        ),
      ),
    ),
  );
}

currentBalanceBox({
  required void Function()? onTap,
  required double availableBalance,
  required double pendingBalance,
  required double processingBalance,
  required SuperTooltipController superTooltipController,
  String title = 'availableBalance',
}) {
  String pendingBalanceValue =
      (pendingBalance + processingBalance).toStringAsFixed(2);

  return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20.0),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.only(
              topRight: Radius.circular(15.0),
              topLeft: Radius.circular(15.0),
              bottomLeft: Radius.circular(12.0),
              bottomRight: Radius.circular(12.0),
            ),
            gradient: LinearGradient(
              colors: [
                Color(0xFF373e50).withOpacity(0.9),
                Color(0xFF282f44).withOpacity(0.7),
              ],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
          ),
          child: Column(
            children: [
              Stack(
                children: [
                  Image.asset(
                    AppImages.balanceBg,
                    width: kWidth,
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12.0.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          height: 16.h,
                        ),
                        Text(
                          title,
                          style: interTextStyle.copyWith(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w500,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          '${availableBalance.toStringAsFixed(2)} USD',
                          style: interTextStyle.copyWith(
                            fontSize: 28.sp,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              pendingBalanceValue != '0.00'
                  ? Padding(
                      padding: const EdgeInsets.symmetric(
                          vertical: 14.0, horizontal: 12.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'pendingBalance'.tr,
                                style: TextStyle(
                                  color: AppColors.whiteColor.withOpacity(0.7),
                                  fontSize: 16.0.sp,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              Padding(
                                padding: EdgeInsets.only(left: 6.w),
                                child: SuperTooltip(
                                  hideTooltipOnBarrierTap: true,
                                  toggleOnTap: true,
                                  hideTooltipOnTap: true,
                                  right: 107.w,
                                  left: 30.w,
                                  top: 6.h,
                                  arrowLength: 8.h,
                                  arrowTipDistance: 17,
                                  showOnTap: true,
                                  elevation: 0.0,
                                  borderColor: AppColors.whiteColor,
                                  borderRadius: 8,
                                  showBarrier: true,
                                  barrierColor: Colors.transparent,
                                  controller: superTooltipController,
                                  backgroundColor: AppColors.whiteColor,
                                  content: Text(
                                    'transferFundsAfterCompleteVerification'.tr,
                                    softWrap: true,
                                    style: interTextStyle.copyWith(
                                      fontSize: 12.sp,
                                      fontWeight: FontWeight.w500,
                                      color: Color(0xFF14171F),
                                    ),
                                  ),
                                  child: SvgPicture.asset(
                                    AppImages.infoCircleIcon,
                                    width: 23,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          Text(
                            '$pendingBalanceValue USD',
                            style: TextStyle(
                              color: AppColors.whiteColor,
                              fontSize: 18.0.sp,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    )
                  : const SizedBox(),
            ],
          ),
        ),
        // child: SizedBox(
        //   height: 120.0.h,
        //   child: Stack(
        //     children: [
        //       Image.asset(
        //         AppImages.balanceBg,
        //         width: kWidth,
        //       ),
        //       Padding(
        //         padding: EdgeInsets.symmetric(horizontal: 16.0.w),
        //         child: Column(
        //           crossAxisAlignment: CrossAxisAlignment.start,
        //           mainAxisAlignment: MainAxisAlignment.center,
        //           children: [
        //             Text(
        //               title.isEmpty ? '' : title.tr,
        //               style: interTextStyle.copyWith(
        //                 fontSize: 16.sp,
        //                 fontWeight: FontWeight.w500,
        //                 color: Colors.white,
        //               ),
        //             ),
        //             Text(
        //               amount,
        //               style: interTextStyle.copyWith(
        //                 fontSize: 28.sp,
        //                 fontWeight: FontWeight.w600,
        //                 color: Colors.white,
        //               ),
        //             )
        //           ],
        //         ),
        //       ),
        //     ],
        //   ),
        // ),
      ));
  // return GestureDetector(
  //   onTap: onTap,
  //   child: Container(
  //     padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 16.h),
  //     decoration: BoxDecoration(
  //       borderRadius: BorderRadius.circular(16.w),
  //       color: AppColors.buttonColor,
  //     ),
  //     child:
  //     Column(
  //       mainAxisAlignment: MainAxisAlignment.center,
  //       crossAxisAlignment: CrossAxisAlignment.center,
  //       children: [
  //         Text(
  //           title.isEmpty ? '' : title.tr,
  //           style: interTextStyle.copyWith(
  //               fontSize: 12.sp,
  //               height: 1.30,
  //               fontWeight: FontWeight.w600,
  //               color: Colors.white),
  //         ),
  //         Text(
  //           amount,
  //           style: interTextStyle.copyWith(
  //             fontSize: 20.sp,
  //             height: 1.4,
  //             fontWeight: FontWeight.w600,
  //             color: Colors.white,
  //           ),
  //         )
  //       ],
  //     ),
  //   ),
  // );
}
moneyInOutBox(
    {required String status,
    required IconData statusIcon,
    required String percentage,
    required String amount,
    required Color statusColor,
    required double payment}) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.center,
    children: [
      Center(
          child: Row(
        children: [
          Container(
            height: 6,
            width: 6,
            decoration:
                BoxDecoration(shape: BoxShape.circle, color: statusColor),
          ),
          SizedBox(width: 4.0.w),
          Text(
            status,
            style: interTextStyle.copyWith(
              fontSize: 14.sp,
              fontWeight: FontWeight.w500,
              color: AppColors.secondaryTextColor,
              height: 1.4,
            ),
          ),
        ],
      )),
      AnimatedDigitWidget(
        value: payment,
        textStyle: interTextStyle.copyWith(
            fontSize: 18.sp,
            fontWeight: FontWeight.w600,
            color: Colors.white,
            height: 1.35),
        suffix: ' USD',
        fractionDigits: 2,
        enableSeparator: true,
      ),
    ],
  );
}

identitySteps(String step, String title, bool isComplete,
    {String notes = '',
    GestureTapCallback? onTap,
    bool isInProgress = false,
    bool disabled = false}) {
  return Container(
    margin: EdgeInsets.only(top: 8.h),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: kWidth - 40.0.w,
          padding: EdgeInsets.all(16.w),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16.w),
            border: Border.all(
              color: const Color(0xFF364670),
              width: 1,
            ),
            color: Colors.transparent,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  isInProgress == true
                      ? Image.asset(
                          AppImages.inProgressImage,
                          height: 24.w,
                          width: 24.w,
                        )
                      : isComplete == true
                          ? Icon(
                              Icons.check_circle_outline,
                              size: 28.sp,
                              color: AppColors.greenColor3,
                            )
                          : Container(
                              height: 24.w,
                              width: 24.w,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12.w),
                                border: Border.all(
                                  color: isComplete == true
                                      ? AppColors.greenColor3
                                      : AppColors.secondaryTextColor,
                                  width: 1,
                                ),
                                color: Colors.transparent,
                              ),
                              child: Text(
                                step,
                                style: interTextStyle.copyWith(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14.sp,
                                    color: AppColors.whiteColor,
                                    height: 1.4),
                              )),
                  SizedBox(width: 14.w),
                  SizedBox(
                    width: kWidth * 0.35,
                    child: Text(
                      maxLines: 3,
                      title,
                      style: interTextStyle.copyWith(
                          fontWeight: FontWeight.w600,
                          fontSize: 14.sp,
                          color: AppColors.whiteColor,
                          height: 1.4),
                    ),
                  )
                ],
              ),
              GestureDetector(
                onTap: disabled || isComplete ? null : onTap!,
                child: Container(
                  alignment: Alignment.center,
                  padding: EdgeInsets.symmetric(
                      horizontal: isInProgress == true
                          ? 16.w
                          : isComplete == true
                              ? 12.w
                              : 32.w),
                  height: 32.h,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(30.w),
                    border: Border.all(
                      color: disabled
                          ? const Color(0xFF1D2335)
                          : isInProgress == true
                              ? Color(0xFF82F4FB)
                              : isComplete == true
                                  ? Colors.transparent
                                  : AppColors.lightPurpleColor,
                    ),
                  ),
                  child: Text(
                    isInProgress == true
                        ? 'continue'.tr
                        : isComplete == true
                            ? 'completed'.tr
                            : 'startNow'.tr,
                    style: interTextStyle.copyWith(
                        fontWeight: FontWeight.bold,
                        fontSize: 14.sp,
                        color: disabled
                            ? AppColors.disableFontColor
                            : isInProgress == true
                                ? Color(0xFF82F4FB)
                                : isComplete == true
                                    ? Color(0xFF5DFE98)
                                    : AppColors.lightPurpleColor,
                        height: 1.45),
                  ),
                ),
              )
            ],
          ),
        ),
      ],
    ),
  );
}

graphTab({
  required TabController controller,
  required List<Widget> tabs,
  required void Function(int)? onTap,
}) {
  return Container(
    height: 47.h,
    decoration: BoxDecoration(
      color: const Color(0xFF2A334C),
      borderRadius: BorderRadius.circular(30.w),
    ),
    child: Padding(
      padding: EdgeInsets.only(left: 4.w, right: 4.w, top: 4.h, bottom: 4.h),
      child: TabBar(
        controller: controller,
        padding: EdgeInsets.zero,
        tabAlignment: TabAlignment.fill,
        labelPadding: const EdgeInsets.all(0),
        indicatorColor: Colors.transparent,
        dividerColor: Colors.transparent,
        indicator: BoxDecoration(
          color: Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(50),
        ),
        labelColor: Colors.white,
        unselectedLabelColor: AppColors.secondaryTextColor,
        indicatorSize: TabBarIndicatorSize.tab,
        onTap: onTap,
        labelStyle: interTextStyle.copyWith(
          fontSize: 14.sp,
          fontWeight: FontWeight.w600,
          height: 1.4,
        ),
        tabs: tabs,
      ),
    ),
  );
}

separatorLine() {
  return Container(
    padding: EdgeInsets.only(bottom: 20.h),
    margin: EdgeInsets.only(top: 4.h, left: 20.w, right: 20.w),
    decoration: BoxDecoration(
        border: Border(
      top: BorderSide(width: 1.0, color: Color(0xFF364670)),
    )),
  );
}

separatorLineForList() {
  return Container(
    padding: EdgeInsets.only(bottom: 16.h),
    margin: EdgeInsets.only(top: 4.h, left: 20.w, right: 20.w),
    decoration: BoxDecoration(
        border: Border(
      top: BorderSide(width: 1.0, color: Color(0xFF364670)),
    )),
  );
}

Widget splitsCard({
  required String imageUrl,
  required String title,
  required bool isActive,
  required int index,
}) {
  return InkWell(
    onTap: () {
      final controller = Get.put(ContractDetailController());
      controller.setIsPending(isActive == false);
      controller.setSelectedContractIndex(index);
      Get.toNamed(Routes.CONTRACT_DETAIL_VIEW);
    },
    child: Container(
      decoration: BoxDecoration(
        color: Color(0xFF2A334C),
        borderRadius: BorderRadius.circular(12.w),
      ),
      margin: EdgeInsets.only(bottom: 8.h, right: 20.w, left: 20.w),
      height: kIsIPad ? 108.h : 98.h,
      padding: EdgeInsets.only(left: 8.w),
      child: Row(
        children: [
          Container(
            clipBehavior: Clip.antiAlias,
            decoration:
                BoxDecoration(borderRadius: BorderRadius.circular(8.0.w)),
            height: 80.h,
            width: 80.h,
            child: networkImage(
                imageUrl: imageUrl, boxFit: BoxFit.contain, isSplit: true),
          ),
          SizedBox(width: 16.0.w),
          Container(
            padding: EdgeInsets.only(top: 8.h),
            color: Colors.transparent,
            width: kIsIPad ? kWidth * 0.8 : kWidth - 155.w,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: interTextStyle.copyWith(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    height: 1.5,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 10.h),
                Container(
                  width: 80.w,
                  padding: EdgeInsets.fromLTRB(10.w, 3.h, 10.w, 3.h),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.all(Radius.circular(15.w)),
                    color: isActive
                        ? const Color(0xFF5DFE98)
                        : const Color(0xFFFFCA63),
                    border: Border.all(
                      width: 1,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      isActive ? 'active'.tr : 'pending'.tr,
                      style: interTextStyle.copyWith(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w500,
                        color: Colors.black,
                        height: 1.45,
                      ),
                    ),
                  ),
                )
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

Widget splitsCards({
  required String imageUrl,
  required String title,
  required bool isActive,
  required int index,
  Map<String, double>? splitList,
  List<RecoupableTerm>? recoupmentList,
  String? earning,
  String? paymentDate,
  List<FlatRateTerm>? collabIds,
  List<Income>? initiativeUser,
  String? primaryUser,
}) {
  Map<String, dynamic> getTotalValue() {
    double total = 0.0;
    double recoupedTotal = 0.0;
    double remainingTotal = 0.0;

    for (var rec in recoupmentList ?? []) {
      total += rec.maximumTake ?? 0.0;
      recoupedTotal += rec.amount ?? 0.0;
      remainingTotal += rec.balance ?? 0.0;
    }

    return {
      'total': formatTotal(total),
      'recoupedTotal': formatTotal(recoupedTotal),
      'remainingTotal': formatTotal(remainingTotal),
      'recoupedPercentage': total > 0.0 ? ((recoupedTotal) / total) : 0.0,
      'recoupedTotalPercentage': recoupedTotal > 0.0
          ? ((recoupedTotal * 100) / recoupedTotal).ceilToDouble()
          : 0.0,
    };
  }

  Map<String, dynamic> total = getTotalValue();

  Widget buildField(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.tr,
          style: interTextStyle.copyWith(
              fontSize: 14.sp,
              fontWeight: FontWeight.w500,
              color: AppColors.secondaryTextColor,
              height: 1.4),
        ),
        Text(
          value,
          style: interTextStyle.copyWith(
            fontWeight: FontWeight.bold,
            fontSize: 14.sp,
            height: 1.5,
          ),
        ),
      ],
    );
  }

  return InkWell(
    onTap: () {
      final controller = Get.put(ContractDetailController());
      controller.setIsPending(!isActive);
      controller.setSelectedContractIndex(index);
      Get.toNamed(Routes.CONTRACT_DETAIL_VIEW);
    },
    child: Container(
      decoration: BoxDecoration(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(12.w),
      ),
      margin: EdgeInsets.only(right: 20.w, left: 12.w),
      height: kIsIPad ? 108.h : 220.h,
      padding: EdgeInsets.only(left: 8.w),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8.0.w),
                ),
                height: 80.h,
                width: 80.h,
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: networkImage(
                        imageUrl: imageUrl,
                        boxFit: BoxFit.contain,
                        isSplit: true,
                      ),
                    ),
                    Positioned(
                      bottom: 0.0.w,
                      left: 0.0.w,
                      right: 0.0.w,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (collabIds!.length > 0)
                            for (int i = 0; i < collabIds.length; i++)
                              Container(
                                margin: EdgeInsets.symmetric(vertical: 0),
                                child: Align(
                                  widthFactor: 0.5,
                                  child: Container(
                                    height: 30.0,
                                    width: 30.0,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: Colors.black,
                                        width: 2.0,
                                      ),
                                    ),
                                    child: networkImage(
                                        borderRadius: BorderRadius.circular(15),
                                        imageUrl:
                                            '${BuildConfig.instance.config.baseUrl}${ApiEndpoints.uploadAvatars}${collabIds[i].to!.userAccountId!}?avatar-type=profile'),
                                  ),
                                ),
                              )
                        ],
                      ),
                    ),
                    if (collabIds.length > 2)
                      Positioned(
                        bottom: 0.0.w,
                        left: 45.0.w,
                        right: 0.0.w,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              margin: EdgeInsets.symmetric(vertical: 0),
                              child: Align(
                                widthFactor: 0.5,
                                child: CircleAvatar(
                                  radius: 14.0.w,
                                  backgroundColor: Colors.black,
                                  child: CircleAvatar(
                                    backgroundColor: Colors.white,
                                    radius: 12.0.w,
                                    child: Center(
                                      child: Text(
                                        '${collabIds.length - 2}+',
                                        style: interTextStyle.copyWith(
                                          fontSize: 14.sp,
                                          fontWeight: FontWeight.w600,
                                          height: 0.5,
                                          color: const Color(0xFF171725),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              SizedBox(width: 16.0.w),
              // Title and progress details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: interTextStyle.copyWith(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 4.0.h),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              clipBehavior: Clip.antiAlias,
                              decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(100.0.w)),
                              height: 20.w,
                              width: 20.w,
                              child: initiativeUser!.length > 0
                                  ? networkImage(
                                      imageUrl:
                                          '${BuildConfig.instance.config.baseUrl}${ApiEndpoints.uploadAvatars}${initiativeUser[0].header?.initiatedBy?.userAccountId}?avatar-type=profile')
                                  : networkImage(
                                      imageUrl: AppImages.profileDefault),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              primaryUser == null ||
                                      primaryUser == '' ||
                                      primaryUser == ' '
                                  ? 'N/A'
                                  : primaryUser,
                              style: interTextStyle.copyWith(
                                fontWeight: FontWeight.bold,
                                fontSize: 16.sp,
                                height: 1.5,
                              ),
                            )
                          ],
                        ),
                      ],
                    ),
                    SizedBox(height: 4.0.h),
                    Text(
                      'recouped'.tr,
                      style: interTextStyle.copyWith(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w500,
                          color: AppColors.secondaryTextColor),
                    ),
                    SizedBox(height: 4.0.h),
                    Row(
                      children: [
                        Expanded(
                            child: ClipRRect(
                          borderRadius: BorderRadius.circular(10.0),
                          child: LinearProgressIndicator(
                            value: total['recoupedTotalPercentage'],
                            backgroundColor:
                                const Color(0xFF343949).withOpacity(1),
                            valueColor: total['recoupedTotalPercentage'] < 100.0
                                ? AlwaysStoppedAnimation<Color>(
                                    const Color(0xFFDDF88B).withOpacity(1))
                                : AlwaysStoppedAnimation<Color>(
                                    const Color(0xFF42CA7B).withOpacity(1)),
                            minHeight: 8,
                          ),
                        )),
                        Padding(
                          padding: EdgeInsets.only(left: 12.0),
                          child: Text(
                            '${total["recoupedTotalPercentage"]}%',
                            style: interTextStyle.copyWith(
                              fontWeight: FontWeight.bold,
                              fontSize: 14.sp,
                            ),
                          ),
                        )
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 20.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              buildField(
                'totalEarnings',
                earning == null || earning == '' || earning == ' '
                    ? 'N/A'
                    : earning,
              ),
              Container(
                width: 1.5,
                height: 40.0,
                color: const Color(0xFF343949).withOpacity(1),
                margin: EdgeInsets.symmetric(vertical: 5.0),
              ),
              buildField(
                'lastPayment',
                paymentDate == null || paymentDate == '' || paymentDate == ' '
                    ? 'N/A'
                    : paymentDate,
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

Widget gridCards({
  required String imageUrl,
  required String title,
  required bool isActive,
  required int index,
  String? startDate,
  String? endDate,
  Map<String, double>? splitList,
  List<RecoupableTerm>? recoupmentList,
  String? earning,
  String? paymentDate,
  String? primaryUser,
  List<FlatRateTerm>? collabIds,
  List<Income>? initiativeUser,
}) {
  Map<String, dynamic> getTotalValue() {
    double total = 0.0;
    double recoupedTotal = 0.0;
    double remainingTotal = 0.0;

    for (var rec in recoupmentList ?? []) {
      total += rec.maximumTake ?? 0.0;
      recoupedTotal += rec.amount ?? 0.0;
      remainingTotal += rec.balance ?? 0.0;
    }

    return {
      'total': formatTotal(total),
      'recoupedTotal': formatTotal(recoupedTotal),
      'remainingTotal': formatTotal(remainingTotal),
      'recoupedPercentage':
          total > 0.0 ? ((recoupedTotal * 100) / total).ceilToDouble() : 0.0,
      'recoupedTotalPercentage': recoupedTotal > 0.0
          ? ((recoupedTotal * 100) / recoupedTotal).ceilToDouble()
          : 0.0,
    };
  }

  Map<String, dynamic> total = getTotalValue();

  return InkWell(
    onTap: () {
      final controller = Get.put(ContractDetailController());
      controller.setIsPending(!isActive);
      controller.setSelectedContractIndex(index);
      Get.toNamed(Routes.CONTRACT_DETAIL_VIEW);
    },
    child: Container(
      decoration: BoxDecoration(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(12.w),
      ),
      margin: EdgeInsets.only(bottom: 8.h, right: 20.w, left: 10.w),
      height: kIsIPad ? 108.h : 500.h,
      padding: EdgeInsets.only(left: 8.w),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(100.0.w),
                ),
                height: 40.0.w,
                width: 40.0.w,
                child: initiativeUser!.length > 0
                    ? networkImage(
                        imageUrl:
                            '${BuildConfig.instance.config.baseUrl}${ApiEndpoints.uploadAvatars}${initiativeUser[0].header?.initiatedBy?.userAccountId}?avatar-type=profile')
                    : networkImage(imageUrl: AppImages.profileDefault),
              ),
              SizedBox(width: 8.0.w),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    primaryUser == null ||
                            primaryUser == '' ||
                            primaryUser == ' '
                        ? 'N/A'
                        : primaryUser,
                    style: interTextStyle.copyWith(
                      fontWeight: FontWeight.bold,
                      fontSize: 16.sp,
                      height: 1.5,
                    ),
                  ),
                  Text(
                    endDate == null || endDate == ''
                        ? ''
                        : '${startDate} - ${endDate}',
                    style: interTextStyle.copyWith(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                      height: 1.5,
                      color: const Color(0xFFCED4E8),
                    ),
                  ),
                ],
              ),
            ],
          ),
          SizedBox(height: 10.0.h),
          // Project Profile Image
          Expanded(
            child: Container(
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8.0.w),
              ),
              child: Stack(
                children: [
                  Positioned.fill(
                    child: networkImage(
                      imageUrl: imageUrl,
                      isSplit: true,
                    ),
                  ),
                  Positioned(
                    width: 70.0.w,
                    bottom: 12.0.w,
                    right: 12.0.w,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (collabIds!.length > 0)
                          for (int i = 0; i < collabIds.length; i++)
                            Container(
                              margin: EdgeInsets.symmetric(vertical: 0),
                              child: Align(
                                  widthFactor: 0.5,
                                  child: Container(
                                    height: 30.0,
                                    width: 30.0,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: Colors.black,
                                        width: 2.0,
                                      ),
                                    ),
                                    child: networkImage(
                                        borderRadius: BorderRadius.circular(15),
                                        imageUrl:
                                            '${BuildConfig.instance.config.baseUrl}${ApiEndpoints.uploadAvatars}${collabIds[i].to!.userAccountId!}?avatar-type=profile'),
                                  )),
                            )
                      ],
                    ),
                  ),
                  if (collabIds.length > 2)
                    Positioned(
                      width: 20.0.w,
                      bottom: 12.0.w,
                      right: 12.0.w,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            margin: EdgeInsets.symmetric(vertical: 0),
                            child: Align(
                              widthFactor: 0.5,
                              child: CircleAvatar(
                                radius: 20.0.w,
                                backgroundColor: Colors.black,
                                child: CircleAvatar(
                                  backgroundColor: Colors.white,
                                  radius: 18.0.w,
                                  child: Center(
                                    child: Text(
                                      '${collabIds.length - 2}+',
                                      style: interTextStyle.copyWith(
                                        fontSize: 14.sp,
                                        fontWeight: FontWeight.w600,
                                        height: 0.5,
                                        color: const Color(0xFF171725),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          )
                        ],
                      ),
                    )
                ],
              ),
            ),
          ),
          SizedBox(height: 2.0.h),
          Text(
            title,
            style: interTextStyle.copyWith(
              fontSize: 18.sp,
              fontWeight: FontWeight.w600,
              height: 1.5,
              color: const Color(0xFFCED4E8),
            ),
          ),
          // Recouped Section
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'recouped'.tr,
                      style: interTextStyle.copyWith(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w500,
                        color: AppColors.secondaryTextColor,
                        height: 1.4,
                      ),
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(10.0),
                            child: LinearProgressIndicator(
                              value: total['recoupedTotalPercentage'],
                              backgroundColor:
                                  const Color(0xFF343949).withOpacity(1),
                              valueColor: total['recoupedTotalPercentage'] <
                                      100.0
                                  ? AlwaysStoppedAnimation<Color>(
                                      const Color(0xFFDDF88B).withOpacity(1))
                                  : AlwaysStoppedAnimation<Color>(
                                      const Color(0xFF42CA7B).withOpacity(1)),
                              minHeight: 8,
                            ),
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.only(left: 16.0),
                          child: Text(
                            '${total["recoupedTotalPercentage"]}%',
                            style: interTextStyle.copyWith(
                              fontWeight: FontWeight.bold,
                              fontSize: 16.sp,
                              height: 1.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 4.0.h),
          // Earnings and Last Payment Section
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'totalEarnings'.tr,
                    style: interTextStyle.copyWith(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w500,
                      color: AppColors.secondaryTextColor,
                      height: 1.4,
                    ),
                  ),
                  Text(
                    earning == null || earning == '' || earning == ' '
                        ? 'N/A'
                        : earning,
                    style: interTextStyle.copyWith(
                      fontWeight: FontWeight.bold,
                      fontSize: 16.sp,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 4.0.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'lastPayment'.tr,
                    style: interTextStyle.copyWith(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w500,
                      color: AppColors.secondaryTextColor,
                      height: 1.4,
                    ),
                  ),
                  Text(
                    paymentDate == null ||
                            paymentDate == '' ||
                            paymentDate == ' '
                        ? 'N/A'
                        : paymentDate,
                    style: interTextStyle.copyWith(
                      fontWeight: FontWeight.bold,
                      fontSize: 16.sp,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ),
  );
}
