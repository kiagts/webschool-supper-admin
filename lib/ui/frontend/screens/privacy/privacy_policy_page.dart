import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_widget_from_html/flutter_widget_from_html.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:remixicon/remixicon.dart';
import 'package:teraschool/helper/helper.dart';
import 'package:teraschool/reference/firebase_reference.dart';
import 'package:teraschool/routes/url.dart';
import 'package:teraschool/utility/responsive_builder.dart';
import 'package:teraschool/utility/utility.dart';

class PrivacyPolicyPage extends StatefulWidget {
  const PrivacyPolicyPage({super.key});

  @override
  State<PrivacyPolicyPage> createState() => _PrivacyPolicyPageState();
}

class _PrivacyPolicyPageState extends State<PrivacyPolicyPage> {
  final FirestoreReferences _dbRefs = Get.find<FirestoreReferences>();
  final privacy = RxString('');
  final firstLoading = RxBool(true);

  void getData() async {
    print('get Data');
    try {
      DocumentSnapshot documentSnapshot = await _dbRefs.frontendSettingsRef.doc('privacy_policy').get();
      if (!documentSnapshot.exists) {
        firstLoading.value = false;
        return;
      } else {
        final data = documentSnapshot.data() as Map<String, dynamic>;
        privacy.value = data['data'];
        firstLoading.value = false;
        return;
      }
    } catch (e) {
      print(e);
    }
  }

  @override
  void initState() {
    super.initState();
    getData();
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = ResponsiveBuilder.isDesktop(context);
    final isMobile = !isDesktop;

    return Container(
      constraints: BoxConstraints(minHeight: MediaQuery.of(context).size.height - 300),
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? desktopContentPadding : kSpacing,
        vertical: isDesktop ? 50 : 20,
      ),
      child: Obx(
        () => Column(
          children: [
            // ── Breadcrumb ──
            _buildBreadcrumb(isDesktop),
            const SizedBox(height: 40),
            HtmlWidget(
              privacy.value,
              onErrorBuilder: (context, element, error) => Text('$element error: $error'),
              onLoadingBuilder: (context, element, loadingProgress) => const Center(child: CircularProgressIndicator()),
              renderMode: RenderMode.column,
              textStyle: body(fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }

  // ── Breadcrumb: Row (Desktop) / Column (Mobile) ──
  Widget _buildBreadcrumb(bool isDesktop) {
    return Row(
      children: [
        InkWell(
          splashColor: Colors.transparent,
          hoverColor: Colors.transparent,
          onTap: () => context.go(Url.home),
          child: Text(
            AppHelper.translate('home').toTitleCase(),
            style: bodySemiBold(color: Colors.grey, fontSize: 16),
          ),
        ),
        const SizedBox(width: 6),
        const Icon(Remix.arrow_right_s_line, size: 16, color: Colors.grey),
        const SizedBox(width: 6),
        Text(
          AppHelper.translate('privacy_policy').toTitleCase(),
          style: bodySemiBold(fontSize: 16),
        ),
      ],
    );
  }
}
