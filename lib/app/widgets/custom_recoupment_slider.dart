import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:mozaic/app/data/app_colors.dart';
import 'package:mozaic/app/data/utils.dart';
import 'package:mozaic/app/models/contractmodel.dart';
import 'package:mozaic/app/widgets/custom_network_image_widget.dart';
import 'package:mozaic/app/widgets/custom_slider.dart';

import '../data/text_styles.dart';

class CustomRecoupmentComponent<T> extends StatelessWidget {
  final dynamic avatar;
  final String title;
  final double recouped;
  final double remaining;
  final double sliderValue;
  final ValueChanged<double>? onChanged;
  final List<RecoupableTerm>? recoupables;

  const CustomRecoupmentComponent({
    this.avatar,
    this.title = 'User',
    this.recouped = 0,
    this.remaining = 0,
    this.sliderValue = 0,
    this.onChanged,
    this.recoupables,
    super.key,
  });

  Map<String, dynamic> getTotalValue() {
    double total = 0.0;
    double recoupedTotal = 0.0;
    double remainingTotal = 0.0;
    for (var rec in recoupables!) {
      total += rec.maximumTake!;
      recoupedTotal += rec.amount!;
      remainingTotal += rec.balance!;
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

  Map<String, dynamic> getRecoupedDetail(RecoupableTerm recoupe) {
    return {
      'total': formatTotal(recoupe.maximumTake!),
      'recoupedTotal': formatTotal(recoupe.amount!),
      'remainingTotal': formatTotal(recoupe.balance!),
      'recoupedPercentage': recoupe.maximumTake! > 0.0
          ? ((recoupe.amount! * 100) / recoupe.maximumTake!).ceilToDouble()
          : 0.0,
      'recoupedTotalPercentage': recoupe.amount! > 0.0
          ? ((recoupe.amount! * 100) / recoupe.amount!).ceilToDouble()
          : 0.0,
    };
  }

  bool isRecoupablesAvailable() {
    return (recoupables != null && recoupables!.isNotEmpty);
  }

  @override
  Widget build(BuildContext context) {
    Map<String, dynamic> total = getTotalValue();
    return Container(
      margin: EdgeInsets.only(left: 20.w, right: 20.w),
      width: kWidth,
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16.w),
        border: Border.all(
          color: const Color(0xFF364670),
          width: 1,
        ),
        color: const Color(0xFF1D2335),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'recoupments'.tr,
            style: interTextStyle.copyWith(
              fontWeight: FontWeight.w600,
              fontSize: 16.sp,
              height: 1.5.h,
            ),
          ),
          SizedBox(height: 8.h),
          isRecoupablesAvailable()
              ? const SizedBox()
              : Container(
                  padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 20.h),
                  child: Align(
                    alignment: Alignment.center,
                    child: Text(
                      'noRecoupmentsFound'.tr,
                      style: interTextStyle.copyWith(
                          color: AppColors.textWhiteColor,
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w600,
                          height: 1.4),
                    ),
                  )),
          isRecoupablesAvailable()
              ? RichText(
                  text: TextSpan(
                    text: 'yourContractEstablished'.tr,
                    style: interTextStyle.copyWith(
                      fontWeight: FontWeight.w600,
                      fontSize: 12.sp,
                      height: 1.3,
                    ),
                    children: <TextSpan>[
                      TextSpan(
                        text: 'recoupmentOf'.tr,
                        style: interTextStyle.copyWith(
                          fontWeight: FontWeight.w600,
                          fontSize: 12.sp,
                          color: const Color(0xFF31EEF9),
                          height: 1.3,
                        ),
                      ),
                      TextSpan(
                        text: 'USD ${total["recoupedTotal"]}',
                        style: interTextStyle.copyWith(
                          fontWeight: FontWeight.w600,
                          fontSize: 12.sp,
                          color: const Color(0xFF31EEF9),
                          height: 1.3,
                        ),
                      ),
                      TextSpan(
                        text: 'atTakeOf'.tr,
                        style: interTextStyle.copyWith(
                          fontWeight: FontWeight.w600,
                          fontSize: 12.sp,
                          color: const Color(0xFF31EEF9),
                          height: 1.3,
                        ),
                      ),
                      TextSpan(
                        text: '100%',
                        style: interTextStyle.copyWith(
                          fontWeight: FontWeight.w600,
                          fontSize: 12.sp,
                          color: const Color(0xFF31EEF9),
                          height: 1.3,
                        ),
                      ),
                      TextSpan(
                        text: 'untilPayBack'.tr,
                        style: interTextStyle.copyWith(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w600,
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                )
              : const SizedBox(),
          SizedBox(height: isRecoupablesAvailable() ? 20.h : 0.0),
          isRecoupablesAvailable()
              ? Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12.w),
                    color: AppColors.disableButtonColor,
                  ),
                  margin: EdgeInsets.only(
                      top: 12.h, left: 4.w, right: 4.w, bottom: 4.w),
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${'yourProjectRecouped'.tr} ${total["recoupedTotalPercentage"]}% ${'recouped'.tr}',
                        style: interTextStyle.copyWith(
                          fontWeight: FontWeight.w600,
                          fontSize: 14.sp,
                          height: 1.5,
                        ),
                      ),
                      SizedBox(height: 16.h),
                      CustomSlider(
                        min: 0.0,
                        max: 100.0,
                        value: total['recoupedTotalPercentage'],
                        trackHeight: 8,
                      ),
                      SizedBox(width: 32.h),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'recouped'.tr,
                                style: interTextStyle.copyWith(
                                  fontWeight: FontWeight.w400,
                                  fontSize: 12.sp,
                                  height: 1.3,
                                  color: Colors.white.withOpacity(0.5),
                                ),
                              ),
                              Text(total['recoupedTotal'].toString(),
                                  style: interTextStyle.copyWith(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14.sp,
                                    height: 2.h,
                                  ))
                            ],
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                'remaining'.tr,
                                style: interTextStyle.copyWith(
                                  fontWeight: FontWeight.w400,
                                  fontSize: 12.sp,
                                  height: 1.5,
                                  color: Colors.white.withOpacity(0.5),
                                ),
                              ),
                              Text(
                                total['remainingTotal'].toString(),
                                style: interTextStyle.copyWith(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14.sp,
                                  height: 1.5,
                                ),
                              )
                            ],
                          )
                        ],
                      )
                    ],
                  ))
              : const SizedBox(),
          isRecoupablesAvailable()
              ? ListView.separated(
                  shrinkWrap: true,
                  itemCount: recoupables!.length,
                  physics: const BouncingScrollPhysics(),
                  separatorBuilder: (BuildContext context, int index) =>
                      Container(
                    child: Column(
                      children: [
                        SizedBox(height: 20.h),
                        const Divider(),
                        SizedBox(height: 20.h),
                      ],
                    ),
                  ),
                  itemBuilder: (BuildContext context, int index) {
                    RecoupableTerm recoupe = recoupables![index];
                    Map<String, dynamic> recoupedDetail =
                        getRecoupedDetail(recoupe);
                    return Column(
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Container(
                                  clipBehavior: Clip.antiAlias,
                                  decoration: BoxDecoration(
                                      borderRadius:
                                          BorderRadius.circular(100.0.w)),
                                  height: 40.w,
                                  width: 40.w,
                                  child: networkImage(
                                      imageUrl: recoupe.to!.avatarUrl ?? ''),

                                  ///Cached Network image commented
                                  // child: CachedNetworkImage(
                                  //   imageUrl: recoupe.to!.avatarUrl ?? '',
                                  //   placeholder: (BuildContext context, String url) => Container(
                                  //       padding: const EdgeInsets.all(20), child: const CircularProgressIndicator()),
                                  //   errorWidget: (BuildContext context, String url, dynamic error) => Image.asset(
                                  //     AppImages.defaultImage,
                                  //     fit: BoxFit.fill,
                                  //   ),
                                  //   fit: BoxFit.fill,
                                  // ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  recoupe.to!.getPersonaName(),
                                  style: interTextStyle.copyWith(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14.sp,
                                    height: 1.5,
                                  ),
                                )
                              ],
                            ),
                            // recoupedTotal
                            // remainingTotal
                            // recoupedPercentage
                            Row(children: [
                              Text(
                                recoupedDetail['total'],
                                style: interTextStyle.copyWith(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14.sp,
                                    height: 1.5),
                              ),
                              const SizedBox(width: 8),
                            ])
                          ],
                        ),
                        SizedBox(height: 8.h),
                        CustomSlider(
                          min: 0.0,
                          max: 100.0,
                          value: recoupedDetail['recoupedTotalPercentage'],
                        ),
                        SizedBox(height: 8.h),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'recouped'.tr,
                                  style: interTextStyle.copyWith(
                                    fontSize: 12.sp,
                                    color: Colors.white.withOpacity(0.5),
                                    height: 1.3.h,
                                  ),
                                ),
                                Text(
                                  recoupedDetail['recoupedTotal'],
                                  style: interTextStyle.copyWith(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14.sp,
                                    height: 2.h,
                                  ),
                                )
                              ],
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  'remaining'.tr,
                                  style: interTextStyle.copyWith(
                                    fontSize: 12.sp,
                                    height: 2.h,
                                    color: Colors.white.withOpacity(0.5),
                                  ),
                                ),
                                Text(
                                  recoupedDetail['remainingTotal'],
                                  style: interTextStyle.copyWith(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14.sp,
                                  ),
                                )
                              ],
                            )
                          ],
                        )
                      ],
                    );
                  },
                )
              : const SizedBox()
        ],
      ),
    );
  }
}

// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:mozaic/app/data/app_colors.dart';
// import 'package:mozaic/app/data/app_images.dart';
// import 'package:mozaic/app/widgets/custom_slider.dart';
//
// import '../data/text_styles.dart';
//
// class CustomRecoupmentComponent<T> extends StatelessWidget {
//   final dynamic avatar;
//   final String title;
//   final double recouped;
//   final double remaining;
//   final double sliderValue;
//   final ValueChanged<double>? onChanged;
//
//   const CustomRecoupmentComponent({
//     this.avatar,
//     this.title = 'User',
//     this.recouped = 0,
//     this.remaining = 0,
//     this.sliderValue = 0,
//     this.onChanged,
//     super.key,
//   });
//
//   static const items = [
//     {
//       'avatar': AssetImage(
//         AppImages.girlProfile,
//       ),
//       'name': 'Eleanor Pena',
//       'value': 20.0,
//       'recouped': 0,
//       'remaining': 0,
//     },
//     {
//       'avatar': AssetImage(
//         AppImages.profile,
//       ),
//       'name': 'Eleanor Pena',
//       'value': 18.0,
//       'recouped': 20,
//       'remaining': 40,
//     }
//   ];
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       margin: EdgeInsets.only(left: 20.w, right: 20.w),
//       padding: const EdgeInsets.all(16.0),
//       decoration: BoxDecoration(
//         borderRadius: BorderRadius.circular(16.w),
//         border: Border.all(
//           color: const Color(0xFF364670),
//           width: 1,
//         ),
//         color: const Color(0xFF1D2335),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             'Recoupments',
//             style: interTextStyle.copyWith(
//               fontWeight: FontWeight.w600,
//               fontSize: 16.sp,
//               height: 1.5,
//             ),
//           ),
//           SizedBox(height: 8.h),
//           RichText(
//             text: TextSpan(
//               text: 'Your contract has an established ',
//               style: interTextStyle.copyWith(
//                 fontWeight: FontWeight.w600,
//                 fontSize: 12.sp,
//                 height: 1.3,
//               ),
//               children: <TextSpan>[
//                 TextSpan(
//                   text: 'of \$22.5K at a take of 100%',
//                   style: interTextStyle.copyWith(
//                     fontWeight: FontWeight.w600,
//                     fontSize: 12.sp,
//                     color: const Color(0xFF31EEF9),
//                   ),
//                 ),
//                 TextSpan(
//                   text: ' until paid back.',
//                   style: interTextStyle.copyWith(
//                     fontSize: 12.sp,
//                     fontWeight: FontWeight.w600,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           SizedBox(height: 20.h),
//           Container(
//               decoration: BoxDecoration(
//                 borderRadius: BorderRadius.circular(12.w),
//                 color: const Color(0xFF2A334C),
//               ),
//               margin: EdgeInsets.only(
//                   top: 12.h, left: 4.w, right: 4.w, bottom: 4.w),
//               padding: const EdgeInsets.all(16.0),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     'Your Project is 75% recouped',
//                     style: interTextStyle.copyWith(
//                       fontWeight: FontWeight.w600,
//                       fontSize: 14.sp,
//                       height: 1.4,
//                     ),
//                   ),
//                   SizedBox(height: 16.h),
//                   CustomSlider(
//                     min: 0.0,
//                     max: 100.0,
//                     value: sliderValue,
//                     trackHeight: 8,
//                   ),
//                   SizedBox(width: 32.h),
//                   Row(
//                     crossAxisAlignment: CrossAxisAlignment.center,
//                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                     children: [
//                       Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Text(
//                             'Recouped',
//                             style: interTextStyle.copyWith(
//                               fontWeight: FontWeight.w400,
//                               fontSize: 12.sp,
//                               height: 1.3,
//                               color: AppColors.secondaryTextColor,
//                             ),
//                           ),
//                           Text('\$${(recouped).toStringAsFixed(0)}',
//                               style: interTextStyle.copyWith(
//                                 fontWeight: FontWeight.w600,
//                                 fontSize: 14.sp,
//                                 height: 1.4,
//                               ))
//                         ],
//                       ),
//                       Column(
//                         crossAxisAlignment: CrossAxisAlignment.end,
//                         children: [
//                           Text(
//                             'Remaining',
//                             style: interTextStyle.copyWith(
//                               fontWeight: FontWeight.w400,
//                               fontSize: 12.sp,
//                               height: 1.3,
//                               color: AppColors.secondaryTextColor,
//                             ),
//                           ),
//                           Text(
//                             '\$${(remaining).toStringAsFixed(0)}',
//                             style: interTextStyle.copyWith(
//                               fontWeight: FontWeight.w600,
//                               fontSize: 14.sp,
//                               height: 1.4,
//                             ),
//                           )
//                         ],
//                       )
//                     ],
//                   )
//                 ],
//               )),
//           ListView.separated(
//             shrinkWrap: true,
//             itemCount: items.length,
//             physics: const BouncingScrollPhysics(),
//             separatorBuilder: (BuildContext context, int index) => Container(
//               child: Column(
//                 children: [
//                   SizedBox(height: 20.h),
//                   const Divider(),
//                   SizedBox(height: 20.h),
//                 ],
//               ),
//             ),
//             itemBuilder: (BuildContext context, int index) {
//               return Container(
//                 child: Column(
//                   children: [
//                     Row(
//                       crossAxisAlignment: CrossAxisAlignment.center,
//                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                       children: [
//                         Row(
//                           children: [
//                             Container(
//                               height: 40.w,
//                               width: 40.w,
//                               decoration: BoxDecoration(
//                                 shape: BoxShape.circle,
//                                 image: DecorationImage(
//                                     image: items[index]['avatar'] as dynamic,
//                                     fit: BoxFit.fill),
//                               ),
//                             ),
//                             const SizedBox(width: 8),
//                             Text(
//                               items[index]['name'] as String,
//                               style: interTextStyle.copyWith(
//                                   fontWeight: FontWeight.w600,
//                                   fontSize: 14.sp,
//                                   height: 1.4),
//                             )
//                           ],
//                         ),
//                         Row(children: [
//                           Text(
//                             '\$200',
//                             style: interTextStyle.copyWith(
//                                 fontWeight: FontWeight.w600,
//                                 fontSize: 14.sp,
//                                 height: 1.4),
//                           ),
//                           const SizedBox(width: 8),
//                         ])
//                       ],
//                     ),
//                     SizedBox(height: 8.h),
//                     CustomSlider(
//                       min: 0.0,
//                       max: 100.0,
//                       value: items[index]['value'] as double,
//                       trackHeight: 4.0,
//                     ),
//                     SizedBox(height: 8.h),
//                     Row(
//                       crossAxisAlignment: CrossAxisAlignment.center,
//                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                       children: [
//                         Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             Text(
//                               'Recouped',
//                               style: interTextStyle.copyWith(
//                                 fontWeight: FontWeight.w400,
//                                 fontSize: 12.sp,
//                                 height: 1.3,
//                                 color: AppColors.secondaryTextColor,
//                               ),
//                             ),
//                             Text(
//                               '\$${(items[index]['recouped'] as int?)?.toStringAsFixed(0) ?? '0'}',
//                               style: interTextStyle.copyWith(
//                                 fontWeight: FontWeight.w600,
//                                 fontSize: 14.sp,
//                                 height: 1.4,
//                               ),
//                             )
//                           ],
//                         ),
//                         Column(
//                           crossAxisAlignment: CrossAxisAlignment.end,
//                           children: [
//                             Text(
//                               'Remaining',
//                               style: interTextStyle.copyWith(
//                                 fontWeight: FontWeight.w400,
//                                 fontSize: 12.sp,
//                                 height: 1.3,
//                                 color: AppColors.secondaryTextColor,
//                               ),
//                             ),
//                             Text(
//                               '\$${(items[index]['remaining'] as int?)?.toStringAsFixed(0) ?? '0'}',
//                               style: interTextStyle.copyWith(
//                                   fontWeight: FontWeight.w600,
//                                   fontSize: 14.sp,
//                                   height: 1.4),
//                             )
//                           ],
//                         )
//                       ],
//                     )
//                   ],
//                 ),
//               );
//             },
//           )
//         ],
//       ),
//     );
//   }
// }
