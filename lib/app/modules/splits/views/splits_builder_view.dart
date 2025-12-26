import 'dart:async';
import 'dart:collection';

import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:mozaic/app/data/app_colors.dart';
import 'package:mozaic/app/data/app_images.dart';
import 'package:mozaic/app/data/global_constant.dart';
import 'package:mozaic/app/data/text_styles.dart';
import 'package:mozaic/app/data/utils.dart';
import 'package:mozaic/app/models/transactionmodel.dart';
import 'package:mozaic/app/modules/dashboard/widget/common_widgets.dart';
import 'package:mozaic/app/modules/payment_tab/controllers/payment_tab_controller.dart';
import 'package:mozaic/app/modules/payment_tab/widgets/common_widgets.dart';
import 'package:mozaic/app/modules/splits/controllers/splits_builder_controller.dart';
import 'package:mozaic/app/modules/splits/views/split_recoupment_view.dart';
import 'package:mozaic/app/modules/splits/views/track_earnings_view.dart';
import 'package:mozaic/app/modules/splits/widgets/common_widgets.dart';
import 'package:mozaic/app/modules/waitlist/apply_waitlist.dart';
import 'package:mozaic/app/routes/app_pages.dart';
import 'package:mozaic/app/services/authentication_service/authentication_service.dart';
import 'package:mozaic/app/services/firebase/firebase_analytics.dart';
import 'package:mozaic/app/widgets/custom_button.dart';

import 'dart:math';

import 'package:mozaic/app/widgets/custom_network_image_widget.dart';

class SplitBuilderView extends StatefulWidget {
  SplitBuilderView({Key? key}) : super(key: key);

  @override
  State<SplitBuilderView> createState() => _SplitBuilderViewState();
}

class _SplitBuilderViewState extends State<SplitBuilderView> {
  late final SplitBuilderController _c;
  Timer? tooltipTimer;
  late final List<String> dropDownList;
  late final List<MenuEntry> dropDownEntries;

  final authService = Get.find<AuthenticationService>();
  final _paymentController = Get.put(PaymentTabController());

  @override
  void initState() {
    super.initState();
    _c = Get.put(SplitBuilderController());
    FireBaseAnalytics.logEvent(page: 'SplitBuilderView');

    dropDownList = <String>[
      'Advanced',
      'Advanced-1',
      'Advanced-2',
    ];
    dropDownEntries = UnmodifiableListView<MenuEntry>(
      dropDownList.map((String name) => MenuEntry(value: name, label: name)),
    );
    _c.dropDownSelection = dropDownList.first;
  }

  String checkTransactionType(TransactionDetail transactionDetail) {
    return authService.user.value.tenantId == null ||
            authService.user.value.tenantId!.isEmpty
        ? '+'
        : transactionDetail.to!.userId == null &&
                transactionDetail.from!.userId ==
                    authService.user.value.tenantId!
            ? '-'
            : transactionDetail.to!.userId == authService.user.value.tenantId!
                ? '+'
                : '-';
  }
  String getTransactionProfile(TransactionDetail transactionDetail) {
    String status = checkTransactionType(transactionDetail);
    if (status == '-') {
      return '${GlobalConstant.baseUrlDev}${ApiEndpoints.getAvatars}/${transactionDetail.to!.userAccountId!}'
          '?avatar-type=profile#';
    } else {
      return '${GlobalConstant.baseUrlDev}${ApiEndpoints.getAvatars}/${transactionDetail.from!.userAccountId!}'
          '?avatar-type=profile#';
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        return false;
      },
      child: Scaffold(
        backgroundColor: AppColors.backgroundColor,
        appBar: AppBar(
          centerTitle: true,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => Get.back(),
          ),
          title: Text(
            'splitsBuilder'.tr,
            style: interTextStyle.copyWith(
              fontSize: 20.sp,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          backgroundColor: Colors.transparent,
          elevation: 0,
          actions: [
            IconButton(
                icon: SvgPicture.asset(
                  AppImages.trash,
                  height: 24.h,
                  width: 24.w,
                  color: Colors.white,
                ),
                onPressed: () {}),
            SizedBox(width: 8.w),
          ],
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Info Text
                // Container(
                //   margin:
                //       EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                //   padding:
                //       EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                //   decoration: BoxDecoration(
                //     gradient: LinearGradient(
                //       begin: Alignment.topLeft,
                //       end: Alignment.bottomRight,
                //       colors: [
                //         Color.fromARGB(255, 48, 26, 120),
                //         Color(0xFF171725),
                //       ],
                //     ),
                //     borderRadius: BorderRadius.circular(16.r),
                //     border: Border.all(
                //       color: Colors.white.withOpacity(0.1),
                //       width: 1,
                //     ),
                //   ),
                //   child: Row(
                //     crossAxisAlignment: CrossAxisAlignment.start,
                //     children: [
                //       Container(
                //         width: 40.w,
                //         height: 40.w,
                //         child: Image.asset(
                //           AppImages.icAI,
                //         ),
                //       ),
                //       SizedBox(width: 16.w),
                //       Expanded(
                //         child: RichText(
                //           text: TextSpan(
                //             style: interTextStyle.copyWith(
                //               fontSize: 15.sp,
                //               color: Colors.white.withOpacity(0.9),
                //               height: 1.5,
                //               letterSpacing: 0.3,
                //             ),
                //             children: [
                //               TextSpan(
                //                 text: 'All set. Once you hit ',
                //               ),
                //               TextSpan(
                //                 text: '\'Publish Split\'',
                //                 style: TextStyle(
                //                   fontWeight: FontWeight.w600,
                //                   color: Colors.white,
                //                 ),
                //               ),
                //               TextSpan(
                //                 text:
                //                     ', your collaborators will get a text invite to view.',
                //               ),
                //             ],
                //           ),
                //         ),
                //       ),
                //     ],
                //   ),
                // ),
                splitBalanceBox(
                 onTap: () async {
                      Get.to(() => TrackEarningsView());
                    },
                  title: 'splitsEarnings'.tr,
                  subTitle: 'yourEarnings'.tr,
                  splitBalance: 0.00,
                  yourEarnings: 0.00,
                ),
                SizedBox(height: 20.h),
                SplitDetailHeader(
                  title: 'Song 1 Master',
                  createdDate: 'Created on 27 May, 2025',
                  imageUrl: '', // Add your image URL here
                  isActive: true,
                  creatorImageUrl: '', // Add creator's image URL here
                ),
                separatorLine(),
                // Assets Source Section
                SectionHeader(
                  title: 'assetsSource'.tr + '(6)',
                  onEditTap: () {
                    print('assetsSource ::');
                  },
                ),
                SizedBox(height: 12.h),
                Container(
      margin: EdgeInsets.symmetric(horizontal: 20.w),
                child: YoutubeChannelCard(
                  isVisibleSeeAll: false,
                  channelName: 'Olivia Musics',
                  profileImage: AppImages.profileDefault,
                  videoThumbnails:
                      List.generate(4, (index) => AppImages.youtubeVideo1),
                  videoTitles:
                      List.generate(4, (index) => 'Friday Nights at the St...'),
                  videoDurations: List.generate(4, (index) => '5:14'),
                  onTap: () {
                    // Handle tap event
                  },
                ),
                ),
                SizedBox(height: 16.h),
                // Funding Source Section
                // SectionHeader(
                //   title: 'fundingSource'.tr,
                //   onEditTap: () {},
                // ),
                // SizedBox(height: 12.h),
                // // Funding Source Section
                // Container(
                //   margin: EdgeInsets.symmetric(horizontal: 20.w),
                //   decoration: BoxDecoration(
                //     color: Color(0xFF171725),
                //     borderRadius: BorderRadius.circular(16.r),
                //     border: Border.all(
                //       color: Colors.white.withOpacity(0.1),
                //       width: 1,
                //     ),
                //   ),
                //   child: Column(
                //     crossAxisAlignment: CrossAxisAlignment.start,
                //     children: [
                //       Container(
                //         padding: EdgeInsets.all(16.w),
                //         decoration: BoxDecoration(
                //           color: Color(0xFF2A334C),
                //           borderRadius: BorderRadius.only(
                //             topLeft: Radius.circular(12.0),
                //             topRight: Radius.circular(12.0),
                //           ),
                //           border: Border.all(
                //             color: Colors.white.withOpacity(0.05),
                //             width: 1,
                //           ),
                //         ),
                //         child: Row(
                //           children: [
                //             Container(
                //               height: 42.h,
                //               width: 42.h,
                //               clipBehavior: Clip.antiAlias,
                //               decoration: BoxDecoration(
                //                 color: Color(0xFF6154FD).withOpacity(0.2),
                //                 shape: BoxShape.circle,
                //               ),
                //               child: networkImage(
                //                   imageUrl: AppImages.profileDefault),
                //             ),
                //             SizedBox(width: 12.w),
                //             Column(
                //               crossAxisAlignment: CrossAxisAlignment.start,
                //               children: [
                //                 Text(
                //                   '314*****33',
                //                   style: interTextStyle.copyWith(
                //                     fontSize: 18.sp,
                //                     fontWeight: FontWeight.w600,
                //                     color: Colors.white,
                //                   ),
                //                 ),
                //                 Text(
                //                   'Oliver Nathalie | Mosaic Virtual',
                //                   style: interTextStyle.copyWith(
                //                     fontSize: 14.sp,
                //                     color: Colors.white.withOpacity(0.7),
                //                   ),
                //                 ),
                //               ],
                //             ),
                //           ],
                //         ),
                //       ),
                //       Padding(
                //         padding: EdgeInsets.symmetric(
                //             horizontal: 16.w, vertical: 8.h),
                //         child: Row(
                //           children: [
                //             Text(
                //               'Split Funding from Google Adsense',
                //               style: interTextStyle.copyWith(
                //                 fontSize: 14.sp,
                //                 color: Colors.white.withOpacity(0.6),
                //               ),
                //             ),
                //             SizedBox(width: 8.w),
                //             Image.asset(
                //               AppImages.google_adsense_logo,
                //               width: 20.w,
                //               height: 20.w,
                //             ),
                //           ],
                //         ),
                //       ),
                //     ],
                //   ),
                // ),
                // SizedBox(height: 24.h),
                // Split Agreement Section
                SectionHeader(
                  title: 'splitAgreements'.tr,
                  onTap: () {
                    Get.toNamed(Routes.SPLIT_AGREEMENTS_VIEW);
                  },
                  showEdit: false,
                  buttonTitle: 'viewDetails'.tr,
                ),
                SizedBox(height: 20.h),
                AspectRatio(
                  aspectRatio: 2,
                  child: PieChart(
                    PieChartData(
                        centerSpaceRadius: 60, // Donut effect
                        sectionsSpace: 0,
                        pieTouchData: PieTouchData(
                          enabled: true,
                          touchCallback:
                              (FlTouchEvent event, pieTouchResponse) {
                            setState(() {
                              if (!event.isInterestedForInteractions ||
                                  pieTouchResponse == null ||
                                  pieTouchResponse.touchedSection == null) {
                                tooltipTimer?.cancel();

                                // Start a timer to reset the touchedIndex after 2 seconds
                                tooltipTimer =
                                    Timer(const Duration(seconds: 2), () {
                                  _c.touchedPieChartIndex = -1;
                                  _c.update();
                                });
                                return;
                              }
                              _c.touchedPieChartIndex = pieTouchResponse
                                  .touchedSection!.touchedSectionIndex;

                              tooltipTimer?.cancel();

                              tooltipTimer =
                                  Timer(const Duration(seconds: 2), () {
                                _c.touchedPieChartIndex = -1;
                                _c.update();
                              });
                            });
                          },
                        ),
                        sections: _c.showingSections()),
                  ),
                ),
                SizedBox(height: 16.h),
                Container(
                  margin: EdgeInsets.symmetric(horizontal: 20.w),
                  child: Column(
                    children: [
                      Divider(
                        color: Color(0xFF364670),
                        thickness: 1,
                      ),
                      SizedBox(height: 12.h),
                      Container(
                        width: double.infinity,
                        alignment: Alignment.center,
                        child: RichText(
                          textAlign: TextAlign.center,
                          text: TextSpan(
                            style: interTextStyle.copyWith(
                              fontSize: 12.sp,
                              color: Colors.white.withOpacity(0.7),
                              fontWeight: FontWeight.w500,
                            ),
                            children: [
                              TextSpan(text: 'recoupmentOf'.tr),
                              TextSpan(
                                text: '\$3000',
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                              TextSpan(
                                  text:
                                      'deductedSplitAgreementDescription'.tr),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SplitAgreementList(
                  agreements: _c.splitAgreements,
                  onItemTap: () {},
                ),
                
                // Recoupment Section
                SectionHeader(
                  title: 'Recoupment (3)',
                  onTap: () {
                    Get.to(() => SplitRecoupmentView());
                  },
                  showEdit: false,
                  buttonTitle: 'viewDetails'.tr,
                ),
                SizedBox(height: 8.h),
                Container(
                  margin: EdgeInsets.symmetric(horizontal: 20.w),
                  child: Container(
                    child: Column(
                      children: _c.recoupmentData
                          .map((data) => recoupmentBox(
                                image: data['image'],
                                userName: data['userName'],
                                part: data['part'],
                                designation: data['designation'],
                                details: data['details'],
                                onTap: () {},
                                showProgress: true,
                                progressDetails: data['progressDetails'],
                                recoupedTotalPercentage:
                                    data['recoupedTotalPercentage'],
                              ))
                          .toList(),
                    ),
                  ),
                ),

                // Transaction view
                SizedBox(height: 8.h),
                Container(
                  color: Colors.transparent,
                  child: Padding(
                    padding:
                        EdgeInsets.only(left: 20.w, right: 20.w, bottom: 0.h),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'recentTransactions'.tr,
                          style: interTextStyle.copyWith(
                            fontSize: 18.0.sp,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                        _paymentController.recentTransactionList.length > 3
                            ? TextButton(
                                onPressed: () {
                                  Get.toNamed('/transaction-history-view');
                                },
                                child: Text(
                                  'viewAll'.tr,
                                  style: interTextStyle.copyWith(
                                    fontSize: 14.0.sp,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFFC3B8FA),
                                    decoration: TextDecoration.underline,
                                    decorationColor: Color(0xFFC3B8FA),
                                    height: 1.0,
                                  ),
                                ),
                              )
                            : SizedBox(
                                height: 50.0.h,
                              ),
                      ],
                    ),
                  ),
                ),
                Container(
                  color: Colors.transparent,
                  child: Padding(
                      padding: EdgeInsets.only(
                          left: 20.w, right: 20.w, bottom: 10.h),
                      child: _paymentController.recentTransactionList.isEmpty
                          ? SizedBox(
                              height: 100.h,
                              child: Center(
                                child: Text(
                                  'noTransactionFound'.tr,
                                  style: interTextStyle.copyWith(
                                    color: Colors.white,
                                    fontSize: 16.0.sp,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ))
                          : // Projects / Splits / Simple Contract
                          Container(
                              color: Colors.transparent,
                              child: ListView.builder(
                                itemCount: _paymentController
                                            .recentTransactionList.length >
                                        3
                                    ? 3
                                    : _paymentController
                                        .recentTransactionList.length,
                                padding: EdgeInsets.zero,
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemBuilder: (context, index) {
                                  TransactionDetail userTransaction =
                                      _paymentController
                                          .recentTransactionList[index];
                                  return transactionBox(
                                    image:
                                        getTransactionProfile(userTransaction),
                                    userName:
                                        userTransaction.direction == 'transfer'
                                            ? 'balanceTransfer'.tr
                                            : userTransaction.direction ==
                                                        'payout' &&
                                                    userTransaction.status ==
                                                        'PayoutFailed'
                                                ? getCardNumForTransaction(
                                                    userTransaction)
                                                : userTransaction.object ==
                                                        'payment-transfer'
                                                    ? getCardNumForTransaction(
                                                        userTransaction)
                                                    : getUserNameForTransaction(
                                                        userTransaction),
                                    transactionType:
                                        checkTransactionType(userTransaction),
                                    quantity: userTransaction
                                        .amount!.formattedQuantity!,
                                    transactionDate:
                                        userTransaction.transactionDate!,
                                    status:
                                        userTransaction.paymentDisplayStatus!,
                                    memo: userTransaction.memo ?? '',
                                    isTransferred:
                                        userTransaction.direction == 'transfer'
                                            ? true
                                            : userTransaction.direction ==
                                                        'payout' &&
                                                    userTransaction.status ==
                                                        'PayoutFailed'
                                                ? true
                                                : userTransaction.object ==
                                                        'payment-transfer'
                                                    ? true
                                                    : false,
                                    onTap: () {
                                      _c.setSelectedTransactionIndex(index);
                                      Get.toNamed(
                                        Routes.TRANSACTION_DETAIL_VIEW,
                                        arguments: [userTransaction],
                                      );
                                    },
                                  );
                                },
                              ),
                            )),
                ),

                // Publish Splits BTN
                Center(
                  child: Container(
                    margin: EdgeInsets.symmetric(horizontal: 20.w),
                    child: CustomButton(
                      buttonLabel: '',
                      borderSide: BorderSide.none,
                      backgroundColor: AppColors.buttonColor,
                      child: Center(
                        child: Padding(
                          padding: EdgeInsets.only(left: 40.w, right: 40.w),
                          child: Text(
                            'publishSplit'.tr,
                            maxLines: 1,
                            textAlign: TextAlign.center,
                            overflow: TextOverflow.ellipsis,
                            style: interTextStyle.copyWith(
                              fontSize: 16.0.sp,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textWhiteColor,
                            ),
                          ),
                        ),
                      ),
                      onPressed: () async {
                        Get.toNamed(Routes.SPLIT_DETAIL_VIEW);
                      },
                    ),
                  ),
                ),
                SizedBox(height: 20.h),

                // // Recoupment Section
                // SectionHeader(
                //   title: 'Recoupment (3)',
                //   onEditTap: () {},
                // ),
                // SizedBox(height: 8.h),
                // Container(
                //   margin: EdgeInsets.symmetric(horizontal: 20.w),
                //   child: Container(
                //     child: Column(
                //       children: _c.recoupmentData
                //           .map((data) => recoupmentBox(
                //                 image: data['image'],
                //                 userName: data['userName'],
                //                 part: data['part'],
                //                 designation: data['designation'],
                //                 details: data['details'],
                //                 onTap: () {},
                //               ))
                //           .toList(),
                //     ),
                //   ),
                // ),
                // SizedBox(height: 24.h),
                // //Dropdown selector
                // Container(
                //   margin: EdgeInsets.symmetric(horizontal: 20.w),
                //   decoration: BoxDecoration(
                //     color: Color(0xFF171725),
                //     borderRadius: BorderRadius.circular(12.r),
                //     border: Border.all(
                //       color: Color(0xFF364670),
                //       width: 1,
                //     ),
                //   ),
                //   child: DropdownButtonHideUnderline(
                //     child: DropdownButton2<String>(
                //       isExpanded: true,
                //       items: dropDownEntries
                //           .map((item) => DropdownMenuItem<String>(
                //                 value: item.value,
                //                 child: Row(
                //                   children: [
                //                     Image.asset(
                //                       AppImages.settingsGear,
                //                       width: 24.w,
                //                       height: 24.w,
                //                       color: Colors.white,
                //                     ),
                //                     SizedBox(width: 12.w),
                //                     Text(
                //                       item.label,
                //                       style: interTextStyle.copyWith(
                //                         fontSize: 16.sp,
                //                         fontWeight: FontWeight.w600,
                //                         color: Colors.white,
                //                       ),
                //                     ),
                //                   ],
                //                 ),
                //               ))
                //           .toList(),
                //       value: _c.dropDownSelection,
                //       onChanged: (value) {
                //         setState(() {
                //           _c.dropDownSelection = value!;
                //         });
                //       },
                //       buttonStyleData: ButtonStyleData(
                //         padding: EdgeInsets.symmetric(
                //             horizontal: 4.w, vertical: 4.h),
                //         decoration: BoxDecoration(
                //           color: Color(0xFF171725),
                //           borderRadius: BorderRadius.circular(12.r),
                //         ),
                //       ),
                //       dropdownStyleData: DropdownStyleData(
                //         maxHeight: 200,
                //         decoration: BoxDecoration(
                //           color: Color(0xFF171725),
                //           borderRadius: BorderRadius.circular(12.r),
                //           border: Border.all(
                //             color: Color(0xFF364670),
                //             width: 1,
                //           ),
                //         ),
                //         offset: Offset(0, -4),
                //       ),
                //       menuItemStyleData: MenuItemStyleData(
                //         height: 56.h,
                //         padding: EdgeInsets.symmetric(horizontal: 16.w),
                //       ),
                //       iconStyleData: IconStyleData(
                //         icon: Icon(
                //           Icons.keyboard_arrow_down,
                //           color: Colors.white,
                //           size: 24.w,
                //         ),
                //       ),
                //     ),
                //   ),
                // ),
                // SizedBox(height: 24.h),
                // Center(
                //   child: Container(
                //     margin: EdgeInsets.symmetric(horizontal: 20.w),
                //     child: CustomButton(
                //       buttonLabel: '',
                //       borderSide: BorderSide.none,
                //       backgroundColor: AppColors.buttonColor,
                //       child: Center(
                //         child: Padding(
                //           padding: EdgeInsets.only(left: 40.w, right: 40.w),
                //           child: Text(
                //             'next'.tr,
                //             maxLines: 1,
                //             textAlign: TextAlign.center,
                //             overflow: TextOverflow.ellipsis,
                //             style: interTextStyle.copyWith(
                //               fontSize: 16.0.sp,
                //               fontWeight: FontWeight.w700,
                //               color: AppColors.textWhiteColor,
                //             ),
                //           ),
                //         ),
                //       ),
                //       onPressed: () async {},
                //     ),
                //   ),
                // ),
                // SizedBox(height: 20.h),
                // Center(
                //   child: TextButton(
                //     onPressed: () {},
                //     child: Text(
                //       'Delete Draft',
                //       style: interTextStyle.copyWith(
                //         fontSize: 16.sp,
                //         fontWeight: FontWeight.w600,
                //         color: Color(0xFFA8A8FF),
                //         decoration: TextDecoration.underline,
                //       ),
                //     ),
                //   ),
                // ),
                // SizedBox(height: 20.h),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String getCardNumForTransaction(TransactionDetail transactionDetail) {
    String userName = '';
    String paymentMethod = '';

    paymentMethod = transactionDetail.paymentProcessingDetail!.paymentMethod! ==
            'bank_account'
        ? 'bankAccount'.tr
        : transactionDetail.paymentProcessingDetail!.paymentMethod!;
    userName = paymentMethod +
        ' ****' +
        transactionDetail.paymentProcessingDetail!.last4Digits!;

    return userName;
  }

  String getUserNameForTransaction(TransactionDetail transactionDetail) {
    String userName = '';
    if (_paymentController.authService.user.value.tenantId == null ||
        _paymentController.authService.user.value.tenantId!.isEmpty) {
      userName = transactionDetail.from!.name!;
    } else if (transactionDetail.to!.userId == null &&
        transactionDetail.from!.userId ==
            _paymentController.authService.user.value.tenantId!) {
      userName = transactionDetail.to!.name!;
    } else if (transactionDetail.to!.userId ==
        _paymentController.authService.user.value.tenantId!) {
      userName = transactionDetail.from!.name!;
    } else {
      userName = transactionDetail.to!.name!;
    }
    return userName;
  }
}
