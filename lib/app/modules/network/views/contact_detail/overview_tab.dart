import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:mozaic/app/data/text_styles.dart';
import 'package:mozaic/app/modules/network/controllers/contact_detail_controller.dart';
import 'package:mozaic/app/modules/network/controllers/invitation_view_controller.dart';
import 'package:mozaic/app/modules/network/widgets/contact_detail_widgets.dart';

class OverviewTab extends StatefulWidget {
  const OverviewTab({super.key});

  @override
  State<OverviewTab> createState() => _OverviewTabState();
}

class _OverviewTabState extends State<OverviewTab> {
  ContactDetailController controller = Get.put(ContactDetailController());
  InvitationViewController invitationViewController = Get.put(InvitationViewController());

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20.0),
        child: controller.userData.value.contactStatus == 'invited' ? _invitedView() : _acceptedView(),
      ),
      physics: const BouncingScrollPhysics(),
    );
  }

  _invitedView() {
    return Stack(
      children: [
        SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 20.0.h),
              contactDetailField(
                controller: controller.nameController.value,
                hintText: 'name'.tr,
                labelText: 'name'.tr,
                onChanged: (value) {},
                validator: (value) {
                  return '';
                },
              ),
              SizedBox(height: 24.0.h),
              Text(
                'contactDetails'.tr,
                style: interTextStyle.copyWith(
                  fontSize: 16.0.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              SizedBox(height: 16.0.h),
              contactDetailField(
                controller: controller.emailController.value,
                hintText: 'email'.tr,
                labelText: 'email'.tr,
                readOnly: true,
                onChanged: (value) {},
                validator: (value) {
                  return '';
                },
              ),
              SizedBox(height: 16.0.h),
              contactDetailField(
                controller: controller.emailMessageController.value,
                hintText: 'emailMessage'.tr,
                labelText: 'emailMessage'.tr,
                maxLines: 7,
                alignLabelWithHint: true,
                keyboardType: TextInputType.multiline,
                onChanged: (value) {},
                validator: (value) {
                  return '';
                },
              ),
              SizedBox(height: 16.0.h),
              resendEmailText(
                onTap: () {
                  invitationViewController.inviteUser(
                    name: controller.nameController.value.text,
                    email: controller.emailController.value.text,
                  );
                },
              ),
              SizedBox(height: 30.0.h),
            ],
          ),
        ),
      ],
    );
  }

  _acceptedView() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 20.0.h),
          Form(
            key: controller.formKey.value,
            child: contactDetailField(
              controller: controller.nameController.value,
              hintText: 'nickname'.tr,
              labelText: 'nickname'.tr,
              onChanged: (value) {},
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'pleaseEnterNickName'.tr;
                }
                return null;
              },
            ),
          ),
          SizedBox(height: 24.0.h),
          Text(
            'contactDetails'.tr,
            style: interTextStyle.copyWith(
              fontSize: 16.0.sp,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          SizedBox(height: 16.0.h),
          infoForUserBox(userName: controller.userData.value.displayName ?? ''),
          SizedBox(height: 16.0.h),
          contactDetailField(
            controller: controller.firstNameController.value,
            hintText: 'firstName'.tr,
            labelText: 'firstName'.tr,
            readOnly: true,
            enabled: false,
            onChanged: (value) {},
            validator: (value) {
              return '';
            },
          ),
          SizedBox(height: 16.0.h),
          contactDetailField(
            controller: controller.lastNameController.value,
            hintText: 'lastName'.tr,
            labelText: 'lastName'.tr,
            readOnly: true,
            enabled: false,
            onChanged: (value) {},
            validator: (value) {
              return '';
            },
          ),
          SizedBox(height: 16.0.h),
          contactDetailField(
            controller: controller.emailController.value,
            hintText: 'email'.tr,
            labelText: 'email'.tr,
            readOnly: true,
            enabled: false,
            keyboardType: TextInputType.emailAddress,
            onChanged: (value) {},
            validator: (value) {
              return '';
            },
          ),
          SizedBox(height: 16.0.h),
        ],
      ),
    );
  }
}
