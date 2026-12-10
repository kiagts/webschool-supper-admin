import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:teraschool/controller/controllers.dart';
import 'package:teraschool/routes/url.dart';
import 'package:teraschool/ui/frontend/fronted_wrapper.dart';
import 'package:teraschool/ui/frontend/screens/article/views/article_detail_page.dart';
import 'package:teraschool/ui/frontend/screens/article/views/article_page.dart';
import 'package:teraschool/ui/frontend/screens/faq/faq_page.dart';
import 'package:teraschool/ui/frontend/screens/feature/feature_module.dart';
import 'package:teraschool/ui/frontend/screens/privacy/privacy_policy_page.dart';
import 'package:teraschool/ui/frontend/screens/term_of_use/term_of_use_page.dart';
// import 'package:teraschool/ui/frontend/screens/partner/agency.dart';
// import 'package:teraschool/ui/frontend/screens/pricing/pricing.dart';
import 'package:teraschool/ui/global_wrapper.dart';
import 'package:teraschool/ui/page/addon/views/addon_list_page.dart';
import 'package:teraschool/ui/page/agency/agency_list_page.dart';
import 'package:teraschool/ui/page/article/views/article_list_screen.dart';
import 'package:teraschool/ui/page/dashboard/views/dashboard_page.dart';
import 'package:teraschool/ui/page/error_page.dart';
import 'package:teraschool/ui/page/forum/views/forum_post_list_screen.dart';
import 'package:teraschool/ui/page/fronted_setting/faq/views/faq_form_screen.dart';
import 'package:teraschool/ui/page/fronted_setting/feature_module/views/feature_module_list_screen.dart';
import 'package:teraschool/ui/page/login_page.dart';
import 'package:teraschool/ui/page/main_page.dart';
import 'package:teraschool/ui/page/package/package_list_page.dart';
import 'package:teraschool/ui/page/payment_setting/views/payment_gateway_setting_screen.dart';
import 'package:teraschool/ui/page/public_competition/views/public_competition_list_page.dart';
import 'package:teraschool/ui/page/public_course/views/public_list_course_page.dart';
import 'package:teraschool/ui/page/public_ebook/views/public_ebook_list_page.dart';
import 'package:teraschool/ui/page/question/views/question_list_screen.dart';
//import 'package:teraschool/ui/page/page.dart';
import 'package:teraschool/ui/page/school/school_list_page.dart';
import 'package:teraschool/ui/page/school/school_registration_list_page.dart';
import 'package:teraschool/ui/page/school/school_registration_page.dart';
import 'package:teraschool/ui/page/setting/about_page_setting.dart';
import 'package:teraschool/ui/page/setting/contact_page_setting.dart';
import 'package:teraschool/ui/page/setting/general_setting.dart';
import 'package:teraschool/ui/page/setting/home_page_setting.dart';
import 'package:teraschool/ui/page/user/views/user_list_page.dart';
import 'package:teraschool/ui/page/subscription/views/user_subscription_report_page.dart';
import 'package:teraschool/ui/page/transaction/views/global_transaction_report_page.dart';

import '../ui/frontend/screens/about/about.dart';
import '../ui/frontend/screens/home/home.dart';

class AppNavigation {
  static final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>();

  static final UserController userController = Get.find<UserController>();

  static CustomTransitionPage fadePage({required Widget child, LocalKey? key}) => CustomTransitionPage(
    key: key,
    child: child,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      return FadeTransition(
        opacity: CurveTween(curve: Curves.easeInOutCirc).animate(animation),
        child: child,
      );
    },
  );

  static CustomTransitionPage slidePage({required Widget child, LocalKey? key, Offset? offset}) => CustomTransitionPage(
    key: key,
    child: child,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      return SlideTransition(
        position: Tween<Offset>(
          begin: offset ?? const Offset(1, 0), // Slide from right to left
          end: Offset.zero,
        ).animate(CurveTween(curve: Curves.easeInOut).animate(animation)),
        child: child,
      );
    },
  );

  /// Page Route Helper with NoTransitionPage
  static GoRoute pageRoute({required String path, required Widget Function(BuildContext context, GoRouterState state) pageBuilder, List<RouteBase> routes = const [], GlobalKey<NavigatorState>? parentNavigatorKey}) {
    return GoRoute(
      parentNavigatorKey: parentNavigatorKey,
      path: path,
      pageBuilder: (context, state) => fadePage(key: state.pageKey, child: pageBuilder(context, state)),
      routes: routes,
    );
  }

  /// GoRouter Configuration
  static final GoRouter router = GoRouter(
    routerNeglect: true,
    initialLocation: Url.home,
    debugLogDiagnostics: true,
    navigatorKey: _rootNavigatorKey,
    errorPageBuilder: (context, state) {
      return MaterialPage(key: state.pageKey, child: ErrorPage());
    },
    routes: <RouteBase>[
      ShellRoute(
        navigatorKey: GlobalKey<NavigatorState>(),
        redirect: (context, state) async {
          FirebaseAuth auth = FirebaseAuth.instance;
          if (auth.currentUser == null) {
            return Url.loginUrl;
          }
          return null;
        },
        builder: (context, state, child) => GlobalWrapper(
          child: MainPage(state: state, child: child),
        ),
        routes: [
          pageRoute(path: Url.admin, pageBuilder: (context, state) => DashboardPage()),
          pageRoute(path: Url.packages, pageBuilder: (context, state) => PackageListPage()),
          pageRoute(path: Url.userManagement, pageBuilder: (context, state) => UserListPage()),
          pageRoute(path: Url.agencyAdmin, pageBuilder: (context, state) => AgencyListPage()),
          pageRoute(path: Url.school, pageBuilder: (context, state) => SchoolListPage()),
          pageRoute(path: Url.questionBank, pageBuilder: (context, state) => QuestionListScreen()),
          pageRoute(path: Url.generalSettings, pageBuilder: (context, state) => GeneralSettingForm()),
          pageRoute(path: Url.paymentGatewaySettings, pageBuilder: (context, state) => PaymentGatewaySettingScreen()),
          pageRoute(path: Url.homePageSettings, pageBuilder: (context, state) => HomeSettingScreen()),
          pageRoute(path: Url.featurePageSettings, pageBuilder: (context, state) => FeatureModuleListScreen()),
          pageRoute(path: Url.aboutPageSettings, pageBuilder: (context, state) => AboutSettingScreen()),
          pageRoute(path: Url.contactPageSettings, pageBuilder: (context, state) => ContactSettingScreen()),
          pageRoute(path: Url.faqPageSettings, pageBuilder: (context, state) => FAQFormScreen()),
          pageRoute(path: Url.articleManagement, pageBuilder: (context, state) => ArticleListScreen()),
          pageRoute(path: Url.forumManagement, pageBuilder: (context, state) => ForumPostListScreen()),
          pageRoute(path: Url.schoolRegistrations, pageBuilder: (context, state) => SchoolRegistrationListPage()),

          pageRoute(path: Url.competitions, pageBuilder: (context, state) => PublicCompetitionListPage()),
          pageRoute(path: Url.ebooks, pageBuilder: (context, state) => const PublicEbookListPage()),
          pageRoute(path: Url.courses, pageBuilder: (context, state) => const PublicCourseListPage()),
          pageRoute(path: Url.addons, pageBuilder: (context, state) => const AddonListPage()),
          pageRoute(path: Url.userSubscriptions, pageBuilder: (context, state) => const UserSubscriptionReportPage()),
          pageRoute(path: Url.globalTransactions, pageBuilder: (context, state) => const GlobalTransactionReportPage()),
          // pageRoute(path: Url.exams, pageBuilder: (context, state) => const ExamListPage()),
        ],
      ),
      //Frontend
      ShellRoute(
        pageBuilder: (context, state, child) => fadePage(
          key: state.pageKey,
          child: GlobalWrapper(
            child: FrontedWrapper(state: state, child: child),
          ),
        ),
        routes: [
          pageRoute(path: Url.home, pageBuilder: (context, state) => HomeScreen()),

          pageRoute(
            path: '${Url.feature}/:slug',
            pageBuilder: (context, state) {
              final slug = state.pathParameters['slug'];
              return FeatureModulePage(slug: slug ?? 'xxx');
            },
          ),
          pageRoute(path: Url.about, pageBuilder: (context, state) => AboutScreen()),
          pageRoute(path: Url.faq, pageBuilder: (context, state) => FaqPage()),
          pageRoute(path: Url.privacyPolicy, pageBuilder: (context, state) => PrivacyPolicyPage()),
          pageRoute(path: Url.termOfUse, pageBuilder: (context, state) => TermOfUse()),
          pageRoute(path: Url.article, pageBuilder: (context, state) => ArticlePage()),
          pageRoute(path: Url.registerSchool, pageBuilder: (context, state) => const SchoolRegistrationPage()),
          pageRoute(
            path: '${Url.article}/:id',
            pageBuilder: (context, state) {
              final id = state.pathParameters['id'];
              return ArticleDetailPage(id: id);
            },
          ),
          // pageRoute(
          //   path: Url.pricing,
          //   pageBuilder: (context, state) => PricingScreen(),
          // ),
          // pageRoute(
          //   path: Url.agency,
          //   pageBuilder: (context, state) => AgencyScreen(),
          // ),
        ],
      ),
      pageRoute(
        path: Url.loginUrl,
        pageBuilder: (context, state) => GlobalWrapper(child: LoginPage()),
      ),
      // pageRoute(
      //   path: '/export',
      //   pageBuilder: (context, state) => GlobalWrapper(child: ExportFirestoreCollectionScreen()),
      // ),
      // pageRoute(
      //   path: '/import',
      //   pageBuilder: (context, state) => GlobalWrapper(child: ImportFirestoreCollectionScreen()),
      // ),
    ],
  );

  /// Go Back Helper
  static void goBack({String? backRoute, required BuildContext context}) {
    if (GoRouter.of(context).canPop()) {
      context.pop();
    } else {
      context.go(backRoute ?? '/');
    }
  }
}

Future<dynamic> pushScreen({required BuildContext context, required Widget widget}) {
  return Navigator.of(context).push(
    PageRouteBuilder(
      pageBuilder: (context, animation, secondaryAnimation) => widget,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        const begin = Offset(0.0, 1.0);
        const end = Offset.zero;
        const curve = Curves.easeInOut;
        var tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
        return SlideTransition(position: animation.drive(tween), child: child);
      },
    ),
  );
}

Future<dynamic> pushGlobalScreen({required Widget widget}) async {
  final navigator = AppNavigation._rootNavigatorKey.currentState;

  if (navigator == null) return null;
  return navigator.push(
    PageRouteBuilder(
      pageBuilder: (context, animation, secondaryAnimation) => widget,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        const begin = Offset(0.0, 1.0);
        const end = Offset.zero;
        const curve = Curves.easeInOut;
        var tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
        return SlideTransition(position: animation.drive(tween), child: child);
      },
    ),
  );
}
