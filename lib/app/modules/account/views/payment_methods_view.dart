import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:mozaic/app/data/app_colors.dart';
import 'package:mozaic/app/data/app_images.dart';
import 'package:mozaic/app/data/text_styles.dart';
import 'package:mozaic/app/modules/account/controllers/payment_methods_controller.dart';
import 'package:mozaic/app/modules/account/views/add_bank_account_view.dart';
import 'package:mozaic/app/modules/account/views/debit_card_view.dart';
import 'package:mozaic/app/services/firebase/firebase_analytics.dart';
import 'package:mozaic/app/widgets/custom_appbar.dart';

import '../../../data/utils.dart';

class PaymentMethodsView extends StatefulWidget {
  const PaymentMethodsView({super.key});

  @override
  State<PaymentMethodsView> createState() => _PaymentMethodsViewState();
}

class _PaymentMethodsViewState extends State<PaymentMethodsView> with SingleTickerProviderStateMixin {
  final _c = Get.put(PaymentMethodsController());

  @override
  void initState() {
    super.initState();
    FireBaseAnalytics.logEvent(page: 'PaymentMethodView');
  }

  Widget getCardImage(String brand) {
    switch (brand) {
      case 'Visa':
        return Image.asset(
          AppImages.visa_card,
          fit: BoxFit.cover,
        );
      case 'MasterCard':
        return Image.asset(
          AppImages.master_card,
          fit: BoxFit.cover,
        );

      case 'Discover':
        return Image.asset(
          AppImages.master_card,
          fit: BoxFit.cover,
        );
      case '':
        return Image.asset(
          AppImages.bank,
          fit: BoxFit.cover,
        );
      default:
        return Icon(Icons.credit_card, size: 48.w);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Image.asset(
            AppImages.appBackground,
            fit: BoxFit.cover,
            width: kWidth,
            height: kHeight,
          ),
          SafeArea(
            child: Obx(
              () => Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 20),
                    child: CustomAppBar(
                      isLeadingWidget: true,
                      isMiddleWidget: true,
                      isTrailingWidget: true,
                      padding: EdgeInsets.only(left: 0, right: 0, bottom: 16.h, top: 10.h),
                      leadingWidget: GestureDetector(
                        onTap: () => Get.back(),
                        child: SizedBox(
                          height: 30.w,
                          width: 30.w,
                          child: Image.asset(
                            AppImages.back,
                            fit: BoxFit.fill,
                          ),
                        ),
                      ),
                      middleWidget: Text(
                        _c.payType.value == 'paymentMethod'.tr ? 'paymentMethod'.tr : 'payoutMethods'.tr,
                        style: interTextStyle.copyWith(
                          color: AppColors.textWhiteColor,
                          fontSize: 20.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      trailingWidget: GestureDetector(
                        onTap: () {
                          showModalBottomSheet<void>(
                              context: context,
                              builder: (BuildContext context) {
                                return Container(
                                  height: 600.h,
                                  width: kWidth,
                                  color: const Color(0xFF0C0B18),
                                  child: BackdropFilter(
                                    filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.start,
                                      mainAxisSize: MainAxisSize.min,
                                      children: <Widget>[
                                        Container(
                                          height: 64.h,
                                          width: kWidth,
                                          color: Colors.white.withOpacity(0.05),
                                          child: Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            crossAxisAlignment: CrossAxisAlignment.center,
                                            children: [
                                              SizedBox(height: 32.w, width: 32.w),
                                              Text(
                                                'selectWithdrawalMethod'.tr,
                                                style: interTextStyle.copyWith(
                                                  fontSize: 20.sp,
                                                  color: AppColors.textWhiteColor,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                              IconButton(
                                                onPressed: () => Navigator.pop(context),
                                                icon: Icon(
                                                  Icons.close_outlined,
                                                  color: Colors.white.withOpacity(0.5),
                                                  size: 32.sp,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        ListView.builder(
                                          padding: EdgeInsets.zero,
                                          itemCount: _c.payMethodList.length,
                                          shrinkWrap: true,
                                          physics: const AlwaysScrollableScrollPhysics(),
                                          itemBuilder: (context, index) {
                                            final paymentMethod = _c.payMethodList[index];
                                            return GestureDetector(
                                              onTap: () {
                                                Navigator.pop(context);
                                                if (index == 0) {
                                                  Get.to(const DebitCardView(), arguments: [_c.payType.value]);
                                                } else if (index == 2) {
                                                  Get.to(const BankAccountView(), arguments: [_c.payType.value]);
                                                }
                                              },
                                              child: Container(
                                                margin: EdgeInsets.only(top: 10.h, left: 17.w, right: 17.w),
                                                decoration: BoxDecoration(
                                                  border: Border.all(color: Colors.white.withOpacity(0.05), width: 0.5),
                                                  borderRadius: BorderRadius.circular(16.w),
                                                ),
                                                child: Container(
                                                  decoration: BoxDecoration(
                                                    color: (paymentMethod.comingSoon ?? false)
                                                        ? const Color(0xFF0C0B18)
                                                        : Colors.white.withOpacity(0.05),
                                                    borderRadius: BorderRadius.circular(14.0),
                                                  ),
                                                  child: Padding(
                                                    padding: EdgeInsets.all(16.w),
                                                    child: Row(
                                                      crossAxisAlignment: CrossAxisAlignment.center,
                                                      children: [
                                                        Expanded(
                                                          child: Wrap(
                                                            verticalDirection: VerticalDirection.down,
                                                            direction: Axis.vertical,
                                                            spacing: -3,
                                                            children: [
                                                              Text(
                                                                paymentMethod.title.toString(),
                                                                style: interTextStyle.copyWith(
                                                                  fontSize: 16.sp,
                                                                  fontWeight: FontWeight.w600,
                                                                  color: Colors.white,
                                                                ),
                                                              ),
                                                              SizedBox(height: 5.h),
                                                              paymentMethod.subtitle.toString().isNotEmpty
                                                                  ? Text(
                                                                      paymentMethod.subtitle.toString(),
                                                                      style: interTextStyle.copyWith(
                                                                        fontSize: 14.sp,
                                                                        fontWeight: FontWeight.w400,
                                                                        color: (paymentMethod.comingSoon ?? false)
                                                                            ? const Color(0xFFFBBC05)
                                                                            : Colors.white.withOpacity(0.5),
                                                                      ),
                                                                    )
                                                                  : const SizedBox(),
                                                            ],
                                                          ),
                                                        ),
                                                        Container(
                                                          padding: const EdgeInsets.all(8.0),
                                                          decoration: BoxDecoration(
                                                            color: AppColors.lightPurpleColor,
                                                            borderRadius: BorderRadius.circular(8.w),
                                                          ),
                                                          child: Center(
                                                            child: Image.asset(
                                                              paymentMethod.image.toString(),
                                                              height: 24.h,
                                                              width: 24.w,
                                                              color: Colors.black,
                                                            ),
                                                          ),
                                                        )
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            );
                                          },
                                        )
                                      ],
                                    ),
                                  ),
                                );
                              });
                        },
                        child: Container(
                          height: 40.h,
                          width: 40.w,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.green,
                          ),
                          child: const Icon(
                            Icons.add_rounded,
                            color: Colors.black,
                            size: 24,
                          ),
                        ),
                      ),
                    ),
                  ),
                  _c.isLoading.value == true
                      ? const Expanded(child: Center(child: CircularProgressIndicator()))
                      : Expanded(
                          child: RefreshIndicator(
                            onRefresh: () async {
                              await _c.getWalletPaymentMethods();
                            },
                            child: _c.paymentList.isEmpty
                                ? Center(
                                    child: Text(
                                      _c.payType.value == 'paymentMethod'.tr ? 'paymentMethodNotFound'.tr : 'payoutMethodNotFound'.tr,
                                      style: interTextStyle.copyWith(
                                        fontSize: 18.0.sp,
                                        color: AppColors.secondaryTextColor,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  )
                                : Padding(
                                    padding: EdgeInsets.only(top: 24.h, bottom: 14.h),
                                    child: ListView.builder(
                                      padding: EdgeInsets.zero,
                                      itemCount: _c.paymentList.length,
                                      shrinkWrap: true,
                                      physics: const AlwaysScrollableScrollPhysics(),
                                      itemBuilder: (context, index) {
                                        final paymentMethod = _c.paymentList[index];
                                        return _paymentMethodCard(
                                          cardImage: getCardImage(paymentMethod.brand.toString()),
                                          name: _c.payType.value == 'paymentMethod'.tr
                                              ? paymentMethod.paymentMethodType.toString() == 'Card'
                                                  ? paymentMethod.brand.toString()
                                                  : paymentMethod.accountHolderType.toString()
                                              : paymentMethod.payoutMethodType.toString() == 'Card'
                                                  ? paymentMethod.brand.toString()
                                                  : paymentMethod.accountBankName.toString(),
                                          accountNumber: '*${paymentMethod.lastFour.toString()}',
                                          payType: _c.payType.value,
                                          defaultForCurrency: paymentMethod.defaultForCurrency,
                                          moreTap: () {},
                                        );
                                      },
                                    ),
                                  ),
                          ),
                        ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  _paymentMethodCard({
    required Widget cardImage,
    required String name,
    required String accountNumber,
    required String payType,
    required dynamic defaultForCurrency,
    required void Function() moreTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(14.w),
      ),
      margin: EdgeInsets.only(bottom: 10.h, right: 20.w, left: 20.w),
      child: ListTile(
        horizontalTitleGap: 10,
        leading: ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: (kIsIPad ? 48 : 48).w,
            minHeight: (kIsIPad ? 48 : 48).w,
          ),
          child: cardImage,
        ),
        title: Text(
          name,
          style: interTextStyle.copyWith(fontSize: 14.sp, fontWeight: FontWeight.w500, color: Colors.white.withOpacity(0.5)),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Padding(
                  padding: EdgeInsets.only(top: 0.0.h),
                  child: Text(
                    accountNumber,
                    style: interTextStyle.copyWith(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                // three dots image...
              ],
            ),
          ],
        ),
        trailing: SizedBox(
          width: 130.w,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              payType == 'paymentMethod'.tr
                  ? (defaultForCurrency ?? false)
                      ? Container(
                          padding: EdgeInsets.fromLTRB(8.0.w, 3.0.h, 8.0.w, 3.0.h),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(50),
                            color: const Color(0xFF22C55E),
                          ),
                          child: Text(
                            'preferred'.tr,
                            style: interTextStyle.copyWith(fontSize: 12.sp, fontWeight: FontWeight.w500, color: Colors.black.withOpacity(0.8)),
                          ),
                        )
                      : const SizedBox()
                  : const SizedBox(),
              GestureDetector(
                onTap: moreTap,
                child: Image.asset(
                  AppImages.options,
                  fit: BoxFit.cover,
                  width: 32.w,
                  height: 32.w,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
