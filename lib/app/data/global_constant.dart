import 'package:flutter/services.dart';

class GlobalConstant {
  // static const String baseUrlProd = "https://api-devappserver.azurewebsites.net";
  // static const String baseUrlDev =  "https://api-devappserver.azurewebsites.net";

  var isDevEnv = false;
  static GlobalConstant instance = GlobalConstant();
  static const String baseUrlProd = 'https://api.dev.mozaic.io';

  // 'https://api.demo.mozaic.io'; //Demo
  // 'https://web-mozaic-lighthouse-api-prod-01.azurewebsites.net'; //Prod

  // static const String baseUrlProd = "https://web-mozaic-lighthouse-api-prod-01.azurewebsites.net";
  static const String baseUrlDev = 'https://api.dev.mozaic.io';
  static final String mozaicWebDomain = 'app.dev.mozaic.io';
  static const String auth0BaseUrlProd = 'https://auth-dev.mozaic.io';
  static const String auth0BaseUrlDev = 'https://auth-dev.mozaic.io';
  static const String appName = 'Mozaic';
  static const String appNameDev = 'Mozaic';
  static const String openNativeAuth0 = 'OpenNativeAuth0';
  static const String logout = 'Logout';
  static const String renewAccessToken = 'RenewAccessToken';
  static const String setLocale = 'SetLocale';
  static const Map<String, String> langCodes = {
    'en': 'English',
    'es': 'Spanish'
  };

  // Auth0 POST request values for Passwordless
  static final String clientId = instance.isDevEnv
      ? 'B7E3HNlPx7l6zFUgZR5VwSZ1PJLlyy2C'
      : 'RkGcyIqt31ON7uWz3xa8XIKfDaFzaVIR';
  static final String clientSecret = instance.isDevEnv
      ? 'zBvUb5-6bI3lAnU8T6gZSDpeJkX5LwhbnT2mW8dIZJnVCL_ZLVj38gfpYJr7RMvW'
      : 'ylekpi-NBqcNXXHTGmAbe6eAZ0RDnQ5ErkOOb5Oo187P2-jtg3U9tTZl00vltw2D';
  static const String emailType = 'email';
  static const String smsType = 'sms';
  static const String codeTypeOtp = 'code';
  static const String linkTypeOtp = 'link';
  static const String scope = 'openid profile offline_access';
  static const String grantType =
      'http://auth0.com/oauth/grant-type/passwordless/otp';
  static final String domainUrl =
      instance.isDevEnv ? 'auth-dev.mozaic.io' : 'auth.mozaic.io';
  static final String iOSRedirectUri =
      'com.app.mozaic://$domainUrl/ios/com.app.mozaic/callback';
  static final String androidRedirectUri =
      'mozaicapp://$domainUrl/android/com.app.mozaic/callback';
  static final String audience = instance.isDevEnv
      ? 'https://mozaic-api-dev.azurewebsites.net/'
      : 'https://mozaic-api.azurewebsites.net/';
  static const String refreshTokenGrant = 'refresh_token';

  // M2M Auth0 Details
  static final String m2mClientId = instance.isDevEnv
      ? 'I6qlQzCFlvSbomPXaXlpgTYhI8A4ew92'
      : '6fihmPb2EWfkvaxAJqa6fk5SxIKl4RGx';
  static final String m2mClientSecret = instance.isDevEnv
      ? '6nA2oEdkBEofJaSpJFhd5ONvZQJfBxGAi3uA449lOwVMtXNpBnf1qZ8kwJS3GcTR'
      : 'kZUiSeEfh7i12iMs_afUuqqXAmzHh3eboBpBKooar-3DAlszM9SqNFL4SUwYW54i';
  static final String m2mAudience = 'https://mozaic-dev.us.auth0.com';
  static final String m2mGrantType = 'client_credentials';
  static final String searchEmailQuery =
      '(identities.connection:"email" OR identities.connection:"mozaic-membership-v2") AND email:"!@#"';
  static final String searchPhoneQuery =
      'identities.connection:"sms" AND (phone_number:"!@#" OR identities.profileData.phone_number:"!@#")';
  static final String sortUsers = 'created_at:-1';
  static final String searchEngineVersion = 'v3';

  // Stripe
  static const String publishableTestKey = 'pk_test_qlhiEIwyaQ5Klp4phVwnlN5f';
  // static const String publishableTestKey =
  //     'pk_test_51QVEKPA06r80jB3bMG3QW1E4KhFPtfXurXSgJNA5xs3NyUtFN5UGqJo6rtWiHXqvvfm0SIvRykFILoI2Ly5PKpWc00biuRMRe0';
  // static const String publishableLiveKey = 'pk_live_Uu13nwTf47tmXYB2MnkpIAZB';

  static const pageLimit = 15;
  static const defaultCurrency = 'USD';
  static const otpResendSeconds = 30;
  static const minAgeAllowed = 18;
  static const maxAgeAllowed = 120;
  static const daysInYear = 365;
  static const backgroundTimeLimit = 15;
  static const paymentLimit = 999999.99;

  static const nativeChannel = const MethodChannel('MozaicNativeChannel');

  static const contactUsEmailId = 'support@mozaic.io';
  static const webUrl = 'www.mozaic.io';
  static const termsOfService = 'terms-and-conditions/';
  static const privacyPolicy = 'privacy-policy/';
}

class ApiEndpoints {
  static const String tenants = '/api/tenants';
  static const String registerDeviceToken = '/api/push-notifications';
  static const String deleteDeviceToken = '/api/push-notifications';
  static const String deleteAccount = '/api/account';
  static const String permission = '/api/permissions';
  static const String hasPaymentsOrContracts =
      '/api/payments/has-payments-or-contacts';
  static const String waitlist = '/api/waitlist';
  static const String addPayoutMethods =
      '/api/wallets/stripe-us/payout-methods'; // "stripe-us" may be dynamic in future as we have many options
  static const String addPaymentMethods =
      '/api/wallets/stripe-us/payment-methods'; // "stripe-us" may be dynamic in future as we have many options
  static const String getWalletPaymentMethods = '/api/wallets/stripe-us';
  static const String getContacts = '/api/contacts';
  static const String getAvatar = '/api/avatars';
  static const String getRequestContacts = '/api/contacts/requests';
  static const String getSearchContacts = '/api/contacts/search';
  static const String postCreateUserContacts = '/api/contacts/invite';
  static const String getAuth0UserProfile = '/userinfo';
  static const String auth0SendOtp = '/passwordless/start';
  static const String mozaicAuthSendOtp = '/api/account/auth/otp';
  static const String auth0VerifyOtp = '/oauth/token';
  static const String mozaicAuthVerifyOtp = '/api/account/auth/otp-verify';
  static const String mozaicAuthRefreshToken =
      '/api/account/auth/refresh-token';
  static const String transactions = '/api/payments';
  static const String balance = '/api/wallets/balances';
  static const String notificationSetting = '/api/user-preferences';
  static const String notifications = '/api/notifications';
  static const String unReadCount = '/api/notifications/count';
  static const String getContractsAPI = '/api/contracts';
  static const String getEarnings = '/api/contracts/!@id/payments/totals';
  static const String getTransactions = '/api/contracts/!@id/payments';
  static const String image = '/image';
  static const String paymentPush = '/api/payment-pushes/bulk';
  static const String singlePaymentPush = '/api/payment-pushes';
  static const String invitationPaymentDetail = '/api/payments';
  static const String acceptPayment = '/api/payments/accept';
  static const String transferPayment = '/api/payments/transfer';
  static const String calculateFees = '/api/payment-pushes/fees';
  static const String taskList = '/api/activity/task-list?Type=firstPayout';
  static const String verification = '/api/tenants/verification';
  static const String updateTask =
      '/api/activity/!@activity-key/task/!@task-id';
  static const String acceptInvitation = '/api/contacts';
  static const String declineInvitation = '/api/contacts';
  static const String uploadAvatars = '/api/avatars/';
  static const String getAvatars = '/api/avatars';
  static const String analytics = '/api/analytics'; // for chart data points
  static const String pendingPayment =
      '/api/payments?payment_accept_status=pending&payment_accept_status=accepted&payment_accept_status=suspended';

  // static const String pendingPayment = '/api/payments/pending-payments';
  static const String acceptDeclinePendingPayment =
      '/api/payments/pending-payments';
  static const String addPaymentPayoutMethods =
      '/api/wallets/stripe-us/payment-payout-methods';
  static const String editContact = '/api/contacts/invite/';
  static const String contactInvite = '/api/invite-token/decrypt?token=';
  static const String withdrawPayment = '/api/payment-transfers';
  static const String transferPaymentData = '/api/transactions';
  static const String reports =
      '/api/reports?reportType=CollaboratorInsight&viewer=null&IsMobileView=true';
  static const String verifyMicroPayment =
      '/api/wallets/stripe-us/payment-methods/';

  static const String m2mApiVersion = '/api/v2/';
  static const String linkAccount = 'users/!@/identities';
  static const String checkVersion ='/api/version';
  static const String user = 'user';
  static const String simpleSplit = '/api/simple-splits';
  static const String getSplits = '/api/simple-splits';
  static const String splitsStatus = '/api/simple-splits';
  //YoutubeConnect
  static const String youtubeAuth = '/api/connectors/youtube/oauth';
  static const String youtubeConnect = '/api/connectors/youtube/authenticate';
  static const String portfolioItem = '/api/portfolio/items';
  static const String connectItem = '/api/connectors/youtube/items';
  static const String youtubeCheck = '/api/connectors/youtube/check-auth';
  static const String youtubeRevoke = '/api/connectors/youtube/revoke-access';
  static const String fundingSource = '/api/funding';

  static const String username = 'username';
}
