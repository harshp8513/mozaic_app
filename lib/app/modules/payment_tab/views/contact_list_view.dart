import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:gradient_borders/box_borders/gradient_box_border.dart';
import 'package:mozaic/app/data/app_colors.dart';
import 'package:mozaic/app/data/text_styles.dart';
import 'package:mozaic/app/data/utils.dart';
import 'package:mozaic/app/models/contactmodel.dart';
import 'package:mozaic/app/models/search_contact_model.dart';
import 'package:mozaic/app/modules/payment_tab/controllers/send_money_controller.dart';
import 'package:mozaic/app/modules/payment_tab/widgets/common_widgets.dart';
import 'package:mozaic/app/services/firebase/firebase_analytics.dart';
import 'package:mozaic/app/widgets/custom_list_tile.dart';
import 'package:mozaic/app/widgets/custom_network_image_widget.dart';
import 'package:mozaic/app/widgets/custom_text_form_field.dart';
import 'package:mozaic/app/widgets/shimmer/contact_view_shimmer.dart';

class ContactListView extends StatefulWidget {
  const ContactListView({super.key});

  @override
  State<ContactListView> createState() => _ContactListViewState();
}

class _ContactListViewState extends State<ContactListView> {
  final c = Get.put(SendMoneyController());

  @override
  void initState() {
    super.initState();
    FireBaseAnalytics.logEvent(page: 'ContactViewPayment');
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          sendMoneyFlowHeadings(text: 'selectRecipient'.tr),
          SizedBox(height: 20.0.h),
          Obx(() => CustomTextFormField(
              controller: c.searchController.value,
              prefixIcon: Icon(
                Icons.person_add_alt_outlined,
                color: Color(0xFF747C91),
                size: 28.0.h,
              ),
              maxLines: 1,
              readOnly: c.isLoading.value,
              inputFormatters: [
                FilteringTextInputFormatter.deny(RegExp(r'^\s'))
              ],
              onChanged: (value) {
                c.searchData.clear();
                if (value.isNotEmpty) {
                  c.isSearchEnable.value = true;
                  if (c.selectedContactEmail.value.isNotEmpty || c.selectedContactDisplayName.value.isNotEmpty || c.selectedContactImage.value.isNotEmpty || c.isFirstPayment.value) {
                    c.selectedContactEmail.value = '';
                    c.selectedContactDisplayName.value = '';
                    c.selectedContactImage.value = '';
                  }
                } else {
                  c.isSearchEnable.value = false;
                }
                c.userContacts.value.data!.forEach((element) {
                  if ((element.displayName).toString().toLowerCase().contains(value.toLowerCase()) ||
                      (element.firstName).toString().toLowerCase().contains(value.toLowerCase()) ||
                      (element.lastName).toString().toLowerCase().contains(value.toLowerCase())) {
                    c.searchData.add(
                      SearchContactModel(
                        avatar: element.avatarUrl ?? '',
                        displayName: element.displayName ?? element.firstName ?? element.emailAddresses![0].address ?? '',
                        emailAddress: element.emailAddresses![0].address ?? '',
                        lastPaymentAt: element.lastPaymentAt == null || element.lastPaymentAt!.isEmpty ? true : false,
                      ),
                    );
                  }
                });
                c.isNewEmailValid.value = true;
                if (c.searchData.isEmpty) {
                  c.isNewContact.value = true;
                  c.selectedContactEmail.value = c.searchController.value.text;
                  c.selectedContactDisplayName.value = '';
                  c.selectedContactImage.value = '';
                } else {
                  c.isNewContact.value = false;
                  c.selectedContactEmail.value = '';
                }
              },
              hintText: 'searchOrAddRecipientViaEmail'.tr,
              hintStyle: interTextStyle.copyWith(
                color: Color(0xFF747C91),
                fontSize: 16.0.sp,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Obx(() => c.isNewContact.isTrue && c.isNewEmailValid.isFalse
              ? Column(
                  children: [
                    SizedBox(height: 6.0.h),
                    Text('pleaseEnterValidEmail'.tr, style: errorTextStyle.copyWith(fontSize: 16.sp))
                  ],
                )
              : SizedBox()),
          SizedBox(height: 20.0.h),
          Obx(() => c.isLoading.value
              ? Expanded(child: ContactViewShimmer())
              : c.isSearchEnable.value
                  ? c.searchData.isNotEmpty
                      ? Expanded(
                          child: ListView.builder(
                            itemCount: c.searchData.length,
                            physics: BouncingScrollPhysics(),
                            padding: EdgeInsets.zero,
                            itemBuilder: (context, index) {
                              return Obx(
                                () => GestureDetector(
                                  onTap: () {
                                    disposeKeyboard();
                                    c.selectedContactEmail.value = c.searchData[index].emailAddress;
                                    c.selectedContactImage.value = c.searchData[index].avatar;
                                    c.selectedContactDisplayName.value = c.searchData[index].displayName;
                                    c.isFirstPayment.value = c.searchData[index].lastPaymentAt;
                                  },
                                  child: contactBox(
                                    avatar: c.searchData[index].avatar,
                                    displayName: c.searchData[index].displayName,
                                    emailAddress: c.searchData[index].emailAddress,
                                  ),
                                ),
                              );
                            },
                          ),
                        )
                      : GestureDetector(
                          onTap: () {
                            disposeKeyboard();
                          },
                          child: newContactBox(searchText: c.searchController.value.text),
                        )
                  : c.userContacts.value.data != null && c.userContacts.value.data!.isNotEmpty
                      ? Expanded(
                          child: ListView.builder(
                            itemCount: c.userContacts.value.data!.length,
                            physics: BouncingScrollPhysics(),
                            padding: EdgeInsets.zero,
                            itemBuilder: (context, index) {
                              Users data = c.userContacts.value.data![index];
                              return Obx(
                                () => GestureDetector(
                                  onTap: () {
                                    disposeKeyboard();
                                    c.selectedContactEmail.value = data.emailAddresses![0].address ?? '';
                                    c.selectedContactDisplayName.value = data.displayName ?? data.firstName ?? data.emailAddresses![0].address ?? '';
                                    c.selectedContactImage.value = data.avatarUrl ?? '';
                                    c.isFirstPayment.value = data.lastPaymentAt == null || data.lastPaymentAt!.isEmpty ? true : false;
                                  },
                                  child: contactBox(
                                    avatar: data.avatarUrl ?? '',
                                    displayName:
                                        data.displayName ?? 'unknown',
                                    emailAddress: data.emailAddresses![0].address ?? '',
                                  ),
                                ),
                              );
                            },
                          ),
                        )
                      : Expanded(
                          child: Center(
                            child: Text(
                              'contactNotFound'.tr,
                              style: interTextStyle.copyWith(
                                color: AppColors.textWhiteColor,
                                fontSize: 20,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        )),
        ],
      ),
    );
  }

  Widget contactBox({
    required String avatar,
    required String displayName,
    required String emailAddress,
  }) {
    return Container(
      padding: EdgeInsets.all(16.0),
      margin: EdgeInsets.only(bottom: 8.0),
      decoration: BoxDecoration(
        color: Color(0xFF2A334C),
        borderRadius: BorderRadius.circular(12.0),
        border: c.selectedContactEmail.value == emailAddress
            ? const GradientBoxBorder(
                width: 2.0,
                gradient: LinearGradient(
                  stops: [0, 1],
                  begin: Alignment(0.22, -0.7),
                  end: Alignment(0.25, 0.7),
                  colors: [
                    Color(0xFF9821FF),
                    Color(0xFF54BFFF),
                  ],
                ),
              )
            : Border.all(
                color: Colors.transparent,
                width: 2.0,
              ),
      ),
      child: listTile(
        leading: Container(
          height: 45.0.h,
          width: 45.0.w,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
          ),
          clipBehavior: Clip.antiAlias,
          child: networkImage(
            imageUrl: avatar,
          ),
        ),
        title: Text(
          capitalizeUsername(displayName),
          style: interTextStyle.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w600,
            fontSize: 16.0.sp,
          ),
        ),
        subTitle: Text(
          emailAddress,
          style: interTextStyle.copyWith(
            color: AppColors.secondaryTextColor,
            fontWeight: FontWeight.w400,
            fontSize: 12.0.sp,
          ),
        ),
        spaceLeadingTitle: 8.0,
        spaceTitleSubTitle: 0,
      ),
    );
  }
}

Widget newContactBox({
  required String searchText,
}) {
  return Container(
    padding: EdgeInsets.all(16.0),
    decoration: BoxDecoration(
      color: Color(0xFF2A334C),
      borderRadius: BorderRadius.circular(12.0),
      border: const GradientBoxBorder(
        width: 2.0,
        gradient: LinearGradient(
          stops: [0, 1],
          begin: Alignment(0.22, -0.7),
          end: Alignment(0.25, 0.7),
          colors: [
            Color(0xFF9821FF),
            Color(0xFF54BFFF),
          ],
        ),
      ),
    ),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        Expanded(
          child: Text(
            searchText,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: interTextStyle.copyWith(
              fontWeight: FontWeight.w600,
              fontSize: 16.0.sp,
              color: Colors.white,
            ),
          ),
        ),
      ],
    ),
  );
}
