import 'package:get/get.dart';
import 'package:mozaic/app/modules/ai_split/view/ai_split_generation_view.dart';
import 'package:mozaic/app/modules/dashboard/views/project_list.dart';
import 'package:mozaic/app/modules/force_upgrade/force_upgrade_view.dart';
import 'package:mozaic/app/modules/passwordless_auth/views/blocked_user_view.dart';
import 'package:mozaic/app/modules/payment_tab/views/payment_status_view.dart';
import 'package:mozaic/app/modules/payment_tab/views/payment_verification_success_view.dart';
import 'package:mozaic/app/modules/payment_tab/views/payment_verification_view.dart';
import 'package:mozaic/app/modules/payment_tab/views/payment_verification_view_payment_flow.dart';
import 'package:mozaic/app/modules/payment_tab/views/pending_payment_verification_view.dart';
import 'package:mozaic/app/modules/split/splits_builder/views/add_assets_source/add_funding_source_view/add_funding_source_view.dart';
import 'package:mozaic/app/modules/splits/binding/splits_builder_bindings.dart';
import 'package:mozaic/app/modules/splits/views/collabs_view.dart';
import 'package:mozaic/app/modules/splits/views/empty_split_builder_view.dart';
import 'package:mozaic/app/modules/splits/views/split_agreements_view.dart';
import 'package:mozaic/app/modules/splits/views/split_dashboard_view.dart';
import 'package:mozaic/app/modules/splits/views/owner_split_builder_view.dart';
import 'package:mozaic/app/modules/splits/views/split_detail_view.dart';
import 'package:mozaic/app/modules/splits/views/splits_builder_view.dart';
import 'package:mozaic/app/modules/splits/views/top_collaborators_view.dart';
import 'package:mozaic/app/modules/splits/views/track_earnings_view.dart';
// import 'package:mozaic/app/modules/split/add_funding_source/views/select_funding_source.dart';
// import 'package:mozaic/app/modules/split/add_recoupment/views/select_assets_view.dart';
// import 'package:mozaic/app/modules/split/splits_builder/views/recoupable_expenses_view.dart';
import 'package:mozaic/app/modules/split/add_collaborators/view/add_collaborators_view.dart';
import 'package:mozaic/app/modules/split/add_funding_source/views/link_google_sense_account.dart';
import 'package:mozaic/app/modules/split/add_recoupment/views/add_recoupment_view.dart';
import 'package:mozaic/app/modules/split/split_agreement/views/recoupable_expenses_view.dart';
import 'package:mozaic/app/modules/split/split_agreement/views/split_agreement_view.dart';
import 'package:mozaic/app/modules/split/splits_builder/views/add_assets_source/add_assets_source_view/add_assets_source_view.dart';
import 'package:mozaic/app/modules/split/splits_builder/views/add_assets_source/integrate_funding_source_view/integrate_funding_source_view.dart';
import 'package:mozaic/app/modules/split/splits_builder/views/add_assets_source/select_assets/select_assets.dart';
import 'package:mozaic/app/modules/waitlist/apply_waitlist.dart';
import 'package:mozaic/app/modules/waitlist/check_waitlist_status_view.dart';
import 'package:mozaic/app/modules/waitlist/waitlist_view.dart';

import '../modules/account/bindings/account_binding.dart';
import '../modules/account/bindings/payment_methods_binding.dart';
import '../modules/account/views/account_view.dart';
import '../modules/account/views/payment_methods_view.dart';
import '../modules/bottom_nav_bar/bindings/bottom_nav_bar_binding.dart';
import '../modules/bottom_nav_bar/views/bottom_nav_bar_view2.dart';
import '../modules/contract_detail/bindings/contract_detail_binding.dart';
import '../modules/contract_detail/views/contract_detail_view.dart';
import '../modules/contract_status/bindings/contract_review_binding.dart';
import '../modules/contract_status/views/contract_review_view.dart';
import '../modules/dashboard/bindings/dashboard_binding.dart';
import '../modules/dashboard/views/dashboard_view.dart';
import '../modules/dashboard/views/important_updates_list.dart';
import '../modules/home/bindings/home_binding.dart';
import '../modules/home/views/home_view.dart';
import '../modules/identification_flow/views/identification_view.dart';
import '../modules/network/bindings/network_binding.dart';
import '../modules/network/views/contact_detail/contact_detail_view.dart';
import '../modules/network/views/contact_detail/contact_payment_detail_view.dart';
import '../modules/network/views/invitation_view.dart';
import '../modules/network/views/network_tab_view.dart';
import '../modules/notification_view/bindings/notification_view_binding.dart';
import '../modules/notification_view/views/notification_view.dart';
import '../modules/passwordless_auth/bindings/passwordless_auth_binding.dart';
import '../modules/passwordless_auth/views/passwordless-auth-login.dart';
import '../modules/passwordless_auth/views/passwordless_auth_view.dart';
import '../modules/passwordless_auth/views/verify-otp-login.dart';
import '../modules/passwordless_auth/views/verify_otp_view.dart';
import '../modules/payment_tab/bindings/payment_tab_binding.dart';
import '../modules/payment_tab/views/add_payment_method_view.dart';
import '../modules/payment_tab/views/payment_method_view.dart';
import '../modules/payment_tab/views/payment_tab_view.dart';
import '../modules/payment_tab/views/payment_waitlist.dart';
import '../modules/payment_tab/views/send_money_view.dart';
import '../modules/payment_tab/views/transaction_details_view.dart';
import '../modules/payment_tab/views/transaction_history_view.dart';
import '../modules/splash_view/bindings/splash_view_binding.dart';
import '../modules/splash_view/views/splash_view_view.dart';
import '../modules/transfer_funds/bindings/transfer_funds_bindings.dart';
import '../modules/transfer_funds/views%20/transfer_funds_status_view.dart';
import '../modules/transfer_funds/views%20/transfer_funds_view.dart';
import '../modules/user_account_view/bindings/notification_setting_binding.dart';
import '../modules/user_account_view/views/notification_setting_view.dart';
import '../modules/waitlist/waitlist_completed_view.dart';
import '../modules/waitlist/waitlist_pending_view.dart';

part 'app_routes.dart';

class AppPages {
  AppPages._();

  // static const ONBOARDING_INITIAL = Routes.ONBOARDING_VIEW1;
  static const HOME_INITIAL = Routes.BOTTOM_NAV_BAR;
  static const SPLASH_VIEW = Routes.SPLASH_VIEW;

  static final routes = [
    GetPage(
      name: _Paths.HOME,
      page: () => const HomeView(),
      binding: HomeBinding(),
    ),
    GetPage(
      name: _Paths.BOTTOM_NAV_BAR,
      page: () => const BottomNavBarView(),
      binding: BottomNavBarBinding(),
    ),
    GetPage(
      name: _Paths.PAYMENT_TAB,
      page: () => const PaymentTabView(),
      binding: PaymentTabBinding(),
    ),
    GetPage(
      name: _Paths.NETWORK,
      page: () => const NetworkTabView(),
      // page: () => const NetworkView(),
      binding: NetworkBinding(),
    ),
    GetPage(
      name: _Paths.ACCOUNT,
      page: () => AccountView(),
      binding: AccountBinding(),
    ),
    GetPage(
      name: _Paths.PASSWORD_LESS_AUTH,
      page: () => const PasswordLessAuthView(),
      binding: PasswordLessAuthBinding(),
    ),
    GetPage(
      name: _Paths.SPLASH_VIEW,
      page: () => const SplashViewView(),
      binding: SplashViewBinding(),
    ),
    GetPage(
      name: _Paths.VERIFY_OTP,
      page: () => VerifyOtpView(),
      binding: PasswordLessAuthBinding(),
    ),
    GetPage(
      name: _Paths.PAYMENT_METHODS,
      page: () => const PaymentMethodsView(),
      binding: PaymentMethodsBinding(),
    ),
    GetPage(
      name: _Paths.NOTIFICATION_VIEW,
      page: () => const NotificationView(),
      binding: NotificationViewBinding(),
    ),
    GetPage(
      name: _Paths.TRANSACTION_DETAIL_VIEW,
      page: () => TransactionDetailsView(),
      binding: PaymentTabBinding(),
    ),
    GetPage(
      name: _Paths.SPLIT_BUILDER_VIEW,
      page: () => SplitBuilderView(),
      binding: SplitsBuilderBindings(),
    ),
    GetPage(
      name: _Paths.SPLIT_DETAIL_VIEW,
      page: () => SplitDetailView(),
      binding: SplitsBuilderBindings(),
    ),
    GetPage(
      name: _Paths.OWNER_SPLIT_BUILDER_VIEW,
      page: () => OwnerSplitBuilderView(),
      binding: SplitsBuilderBindings(),
    ),
     GetPage(
      name: _Paths.SPLIT_AGREEMENTS_VIEW,
      page: () => SplitAgreementsView(),
      binding: SplitsBuilderBindings(),
    ),
     GetPage(
      name: _Paths.SPLIT_DASHBOARD_VIEW,
      page: () => SplitDashboardView(),
      binding: SplitsBuilderBindings(),
    ),
     GetPage(
      name: _Paths.EMPTY_SPLIT_BUILDER_VIEW,
      page: () => EmptySplitBuilderView(),
      binding: SplitsBuilderBindings(),
    ),
     GetPage(
      name: _Paths.TRACK_EARNING_VIEW,
      page: () => TrackEarningsView(),
      binding: SplitsBuilderBindings(),
    ),
    GetPage(
      name: _Paths.CONTRACT_REVIEW_VIEW,
      page: () => const ContractReviewView(),
      binding: ContractReviewBinding(),
    ),
    GetPage(
      name: _Paths.IDENTIFICATION_VIEW,
      page: () => const IdentificationView(),
      // binding: SelectPaymentMethodBinding(),
    ),
    GetPage(
      name: _Paths.PASSWORD_LESS_AUTH_LOGIN,
      page: () => const PasswordLessAuthLoginView(),
      // binding: PasswordLessAuthBinding(),
    ),
    GetPage(
      name: _Paths.VERIFY_OTP_LOGIN,
      page: () => VerifyOtpLoginView(),
      // binding: PasswordLessAuthBinding(),
    ),
    GetPage(
      name: _Paths.TRANSFER_FUNDS,
      page: () => TransferFundsView(),
      binding: TransferFundsBinding(),
    ),
    GetPage(
      name: _Paths.TRANSFER_FUNDS_STATUS,
      page: () => TransferFundsStatusView(),
    ),
    GetPage(
      name: _Paths.SEND_MONEY_VIEW,
      page: () => SendMoneyView(),
    ),
    GetPage(
      name: _Paths.PAYMENT_METHOD_VIEW,
      page: () => PaymentMethodView(),
    ),
    GetPage(
      name: _Paths.PAYMENT_STATUS_VIEW,
      page: () => PaymentStatusView(),
    ),
    GetPage(
      name: _Paths.TRANSACTION_HISTORY_VIEW,
      page: () => const TransactionHistoryView(),
    ),
    GetPage(
      name: _Paths.INVITATION_VIEW,
      page: () => InvitationView(),
    ),
    GetPage(
      name: _Paths.CONTACT_DETAIL_VIEW,
      page: () => ContactDetailView(),
    ),
    GetPage(
      name: _Paths.CONTACT_PAYMENT_DETAIL_VIEW,
      page: () => ContactPaymentDetailView(),
    ),
    GetPage(
      name: _Paths.DASHBOARD_VIEW,
      page: () => DashboardView(),
      binding: DashboardBinding(),
    ),
    GetPage(
      name: _Paths.IMPORTANT_UPDATES_VIEW,
      page: () => ImportantUpdatesView(),
      binding: DashboardBinding(),
    ),
    GetPage(
      name: _Paths.NOTIFICATION_SETTING,
      page: () => const NotificationSettingView(),
      binding: NotificationSettingBinding(),
    ),
    GetPage(
      name: _Paths.ADD_PAYMENT_METHOD_VIEW,
      page: () => const AddPaymentMethodView(),
      // binding: SetPaymentMethodsBinding(),
    ),
    GetPage(
      name: _Paths.CONTRACT_DETAIL_VIEW,
      page: () => const ContractDetailView(),
      binding: ContractDetailBinding(),
    ),
    GetPage(
      name: _Paths.PROJECT_LIST_VIEW,
      page: () => const ProjectListView(),
      binding: DashboardBinding(),
    ),
    GetPage(
      name: _Paths.WAITLIST_VIEW,
      page: () => const WaitlistView(),
      // binding: ,
    ),
    GetPage(
      name: _Paths.BLOCKED_USER_VIEW,
      page: () => const blockedUserView(),
      // binding: ,
    ),
    GetPage(
      name: _Paths.APPLY_WAITLIST_VIEW,
      page: () => const ApplyWaitlistView(),
      // binding: ,
    ),
    GetPage(
      name: _Paths.PAYMENT_WaitingList_VIEW,
      page: () => const PaymentWaitlistView(),
      // binding: ,
    ),
    GetPage(
      name: _Paths.PENDING_PAYMENT_VERIFICATION_VIEW,
      page: () => const PendingPaymentVerificationView(),
      // binding: ,
    ),
    GetPage(
      name: _Paths.PAYMENT_VERIFICATION_VIEW,
      page: () => const PaymentVerificationView(),
      // binding: ,
    ),
    GetPage(
      name: _Paths.PAYMENT_VERIFICATION_SUCCESS_VIEW,
      page: () => const PaymentVerificationSuccessView(),
      // binding: ,
    ),
    GetPage(
      name: _Paths.PAYMENT_VERIFICATION_VIEW_PAYMENT_FLOW,
      page: () => const PaymentVerificationViewPaymentFlow(),
      // binding: ,
    ),
    GetPage(
      name: _Paths.CHECK_WAITLIST_STATUS_VIEW,
      page: () => const CheckWaitlistStatusView(),
      // binding: ,
    ),
    GetPage(
      name: _Paths.WAITLIST_COMPLETED_VIEW,
      page: () => const WaitlistCompletedView(),
      // binding: ,
    ),
    GetPage(
      name: _Paths.WAITLIST_PENDING_VIEW,
      page: () => const WaitlistPendingView(),
      // binding: ,
    ),
    GetPage(
      name: _Paths.FORCE_UPGRADE_VIEW,
      page: () => const ForceUpgradeView(),
      // binding: ,
    ),GetPage(
      name: _Paths.AI_SPLIT_GENERATION_VIEW,
      page: () => const AiSplitGenerationView(),
      // binding: ,
    ),
    GetPage(
      name: _Paths.SELECT_ASSETS_VIEW,
      page: () => const SelectAssetsView(),
      // binding: ,
    ),
    GetPage(
      name: _Paths.ADD_COLLABORATORS_VIEW,
      page: () => const AddCollaboratorsView(),
      // binding: ,
    ),
    GetPage(
      name: _Paths.RECOUPABLE_EXPENSES_VIEW,
      page: () => const RecoupableExpensesView(),
      // binding: ,
    ),
    GetPage(
      name: _Paths.SPLIT_AGREEMENT_VIEW,
      page: () => const SplitAgreementView(),
      // binding: ,
    ),
    GetPage(
      name: _Paths.ADD_ASSET_SOURCE_VIEW,
      page: () => const AddAssetsSourceView(),
      // binding: ,
    ),
    GetPage(
      name: _Paths.INTEGRATE_FUNDING_SOURCE_VIEW,
      page: () => const IntegrateFundingSourceView(),
      // binding: ,
    ),
    GetPage(
      name: _Paths.ADD_RECOUPMENT_ASSETS_VIEW,
      page: () => const AddRecoupmentAssetsView(),
      // binding: ,
    ),
    GetPage(
      name: _Paths.LINK_GOOGLE_SENSE_ACCOUNT_VIEW,
      page: () => const LinkGoogleSenseAccountView(),
      // binding: ,
    ),
    GetPage(
      name: _Paths.ADD_FUNDING_SOURCE_VIEW,
      page: () => const AddFundingSourceView(),
      // binding: ,
    ),
    GetPage(
      name: _Paths.COLLABS_VIEW,
      page: () => const CollabsView(),
      // binding: ,
    ),
    GetPage(
      name: _Paths.TOP_COLLABORATORS_VIEW,
      page: () => const TopCollaboratorsView(),
      // binding: ,
    ),
  ];
}
