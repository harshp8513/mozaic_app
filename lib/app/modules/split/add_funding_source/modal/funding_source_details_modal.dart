import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:mozaic/app/data/app_colors.dart';
import 'package:mozaic/app/data/text_styles.dart';
import 'package:mozaic/app/data/utils.dart';
import 'package:mozaic/app/modules/split/add_funding_source/modal/funding_source_model.dart';
import 'package:mozaic/app/widgets/custom_button.dart';

class FundingSourceDetailsModal extends StatelessWidget {
  final FundingSourceModel fundingSource;

  const FundingSourceDetailsModal({
    Key? key,
    required this.fundingSource,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: AppColors.backgroundColor,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(16.r),
          topRight: Radius.circular(16.r),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Modal header with close button
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Funding Source Details',
                style: interTextStyle.copyWith(
                  fontSize: 20.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColors.whiteColor,
                ),
              ),
              IconButton(
                icon: Icon(Icons.close, color: AppColors.whiteColor),
                onPressed: () => Get.back(),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          
          // Reference ID section
          _buildSectionHeader('Reference ID'),
          _buildDetailItem(
            label: 'Short ID',
            value: fundingSource.shortId ?? 'N/A',
            showCopy: true,
            onCopy: () => _copyToClipboard(fundingSource.shortId ?? ''),
          ),
          
          SizedBox(height: 24.h),
          
          // Account Information section
          _buildSectionHeader('Virtual Bank Account Details'),
          
          if (fundingSource.fundingSource?.receivingAccountInfo != null) ...[
            _buildDetailItem(
              label: 'Account Holder',
              value: fundingSource.fundingSource!.receivingAccountInfo!.accountHolderName ?? 'N/A',
            ),
            _buildDetailItem(
              label: 'Account Number',
              value: fundingSource.fundingSource!.receivingAccountInfo!.accountNumber ?? 'N/A',
              showCopy: true,
              onCopy: () => _copyToClipboard(fundingSource.fundingSource!.receivingAccountInfo!.accountNumber ?? ''),
            ),
            _buildDetailItem(
              label: 'Routing Number',
              value: fundingSource.fundingSource!.receivingAccountInfo!.routingNumber ?? 'N/A',
              showCopy: true,
              onCopy: () => _copyToClipboard(fundingSource.fundingSource!.receivingAccountInfo!.routingNumber ?? ''),
            ),
            _buildDetailItem(
              label: 'Account Type',
              value: fundingSource.fundingSource!.receivingAccountInfo!.accountType ?? 'N/A',
            ),
            _buildDetailItem(
              label: 'Bank Name',
              value: fundingSource.fundingSource!.receivingAccountInfo!.bankName ?? 'N/A',
            ),
          ],
          
          SizedBox(height: 24.h),
          
          // Status Information section
          _buildSectionHeader('Status Information'),
          _buildDetailItem(
            label: 'Status',
            value: _getStatusText(fundingSource.status),
            valueColor: _getStatusColor(fundingSource.status),
          ),
          _buildDetailItem(
            label: 'Created At',
            value: _formatDate(fundingSource.createdAt),
          ),
          if (fundingSource.estimatedCompletedAt != null && 
              fundingSource.estimatedCompletedAt.toString() != "0001-01-01T00:00:00")
            _buildDetailItem(
              label: 'Estimated Completion',
              value: _formatDate(fundingSource.estimatedCompletedAt),
            ),
          
          SizedBox(height: 24.h),
          
          // Action buttons
          Row(
            children: [
              Expanded(
                child: CustomButton(
                  height: 48.h,
                  buttonLabel: 'Close',
                  borderSide: BorderSide(color: AppColors.buttonColor),
                  backgroundColor: AppColors.backgroundColor,
                  child: Center(
                    child: Text(
                      'Close',
                      style: interTextStyle.copyWith(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColors.buttonColor,
                      ),
                    ),
                  ),
                  onPressed: () => Get.back(),
                ),
              ),
              SizedBox(width: 16.w),
              Expanded(
                child: CustomButton(
                  height: 48.h,
                  buttonLabel: 'Copy All Details',
                  borderSide: BorderSide.none,
                  backgroundColor: AppColors.buttonColor,
                  child: Center(
                    child: Text(
                      'Copy All Details',
                      style: interTextStyle.copyWith(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColors.backgroundColor,
                      ),
                    ),
                  ),
                  onPressed: () => _copyAllDetails(),
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: Text(
        title,
        style: interTextStyle.copyWith(
          fontSize: 18.sp,
          fontWeight: FontWeight.w600,
          color: AppColors.whiteColor,
        ),
      ),
    );
  }

  Widget _buildDetailItem({
    required String label,
    required String value,
    Color? valueColor,
    bool showCopy = false,
    VoidCallback? onCopy,
  }) {
    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: AppColors.disableButtonColor,
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: interTextStyle.copyWith(
              color: AppColors.secondaryTextColor,
              fontSize: 14.sp,
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: 4.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  value,
                  style: interTextStyle.copyWith(
                    color: valueColor ?? AppColors.whiteColor,
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              if (showCopy)
                GestureDetector(
                  onTap: onCopy,
                  child: Icon(
                    Icons.content_copy_outlined,
                    color: AppColors.whiteColor,
                    size: 20.r,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime? date) {
    if (date == null || date.toString() == "0001-01-01T00:00:00") {
      return 'Not available';
    }
    return DateFormat('MMM dd, yyyy • hh:mm a').format(date);
  }

  String _getStatusText(int? status) {
    switch (status) {
      case 0:
        return 'Pending';
      case 1:
        return 'Processing';
      case 2:
        return 'Completed';
      case 3:
        return 'Failed';
      default:
        return 'Unknown';
    }
  }

  Color _getStatusColor(int? status) {
    switch (status) {
      case 0:
        return Colors.orange;
      case 1:
        return Colors.blue;
      case 2:
        return Colors.green;
      case 3:
        return Colors.red;
      default:
        return AppColors.whiteColor;
    }
  }

  void _copyToClipboard(String text) {
    Clipboard.setData(ClipboardData(text: text));
    Toast.successToast(message: 'Copied to clipboard');
  }

  void _copyAllDetails() {
    final accountInfo = fundingSource.fundingSource?.receivingAccountInfo;
    if (accountInfo == null) {
      Toast.errorToast(message: 'No account details available');
      return;
    }

    final detailsText = '''
Account Holder: ${accountInfo.accountHolderName ?? 'N/A'}
Account Number: ${accountInfo.accountNumber ?? 'N/A'}
Routing Number: ${accountInfo.routingNumber ?? 'N/A'}
Account Type: ${accountInfo.accountType ?? 'N/A'}
Bank Name: ${accountInfo.bankName ?? 'N/A'}
Reference ID: ${fundingSource.shortId ?? 'N/A'}
''';

    Clipboard.setData(ClipboardData(text: detailsText));
    Toast.successToast(message: 'All details copied to clipboard');
  }
}