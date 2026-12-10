// routes/url.dart
class Url {
  // Frontend Routes
  static const String home = '/';
  static const String pricing = '/pricing';
  static const String product = '/product';
  static const String agency = '/agency';
  static const String about = '/about';
  static const String contact = '/contact';
  static const String privacyPolicy = '/privacy-policy';
  static const String termOfUse = '/term-of-use';
  static const String feature = '/feature';
  static const String article = '/article';
  static const String faq = '/faq';

  // Auth Routes
  static const String loginUrl = '/login';
  static const String signupUrl = '/signup';

  // Admin Dashboard Routes
  static const String admin = '/admin-dashboard';
  static const String packages = '/packages';
  static const String agencyAdmin = '/agency-admin';
  static const String school = '/school';

  // System Settings (Expandable)
  static const String generalSettings = '/settings/general';
  static const String paymentGatewaySettings = '/settings/payment-gateway';

  // Frontend Settings (Expandable)
  static const String homePageSettings = '/frontend/home-setting';
  static const String featurePageSettings = '/frontend/feature-setting';
  static const String aboutPageSettings = '/frontend/about-setting';
  static const String contactPageSettings = '/frontend/contact-setting';
  static const String faqPageSettings = '/frontend/faq-setting';

  static const String articleManagement = '/article-management';
  static const String forumManagement = '/forum-management';
  static const String userManagement = '/user-management';

  static const String questionBank = '/question-bank';

  // Legacy (if still needed elsewhere)
  static const String setting = "/setting";

  static const String registerSchool = '/register-school';
  static const String schoolRegistrations = '/school-registrations';

  // Public Content Routes
  static const String competitions = '/competitions';
  static const String ebooks = '/ebooks';
  static const String courses = '/courses';
  static const String exams = '/exams';

  // Learning Addons (Lab & Game untuk Skulhub)
  static const String addons = '/addons';

  // Finance & Subscription Reports (Super Admin)
  static const String userSubscriptions = '/user-subscriptions';
  static const String globalTransactions = '/global-transactions';
}
