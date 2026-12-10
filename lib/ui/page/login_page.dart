import 'dart:ui'; // Ditambahkan untuk efek BackdropFilter (Glassmorphism)
import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';
import 'package:form_field_validator/form_field_validator.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:remixicon_updated/remixicon_updated.dart';
import 'package:teraschool/controller/controllers.dart';
import 'package:teraschool/helper/helper.dart';
import 'package:teraschool/routes/url.dart';
import 'package:teraschool/utility/utility.dart';
import 'package:teraschool/widget/widget.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final FirebaseAuth auth = FirebaseAuth.instance;
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passController = TextEditingController();
  bool isPasswordObscure = true;
  ValueNotifier<bool> isLoading = ValueNotifier(false);
  UserController userController = Get.find();

  GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final SettingController settingController = Get.find<SettingController>();

  Future<void> getUserCustomClaims() async {
    User? user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      final idTokenResult = await user.getIdTokenResult(true);

      // Retrieve custom claims
      String? agencyId = idTokenResult.claims?['agencyId'];
      String? schoolId = idTokenResult.claims?['schoolId'];
      String? role = idTokenResult.claims?['role'];

      print("Agency ID: $agencyId");
      print("School ID: $schoolId");
      print("Role: $role");
    }
  }

  @override
  void initState() {
    super.initState();
    getUserCustomClaims();
  }

  @override
  Widget build(BuildContext context) {
    init(GoRouter.of(context));
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FF), // Soft background color
      resizeToAvoidBottomInset: false,
      extendBody: true,
      body: Stack(
        children: [
          // 1. Futuristic Soft Background Gradient
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFFE0EAFC), Color(0xFFCFDEF3)], // Soft pastel blue gradient
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),

          // 2. Decorative Soft Orbs (Futuristic Feel)
          Positioned(
            top: -100,
            left: -100,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [Colors.purpleAccent.withValues(alpha: 0.2), Colors.transparent],
                ),
              ),
            ),
          ),
          Positioned(
            bottom: -50,
            right: -50,
            child: Container(
              width: 250,
              height: 250,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [Colors.blueAccent.withValues(alpha: 0.2), Colors.transparent],
                ),
              ),
            ),
          ),

          // 3. Main Login Card (Glassmorphism & Responsive)
          Center(
            child: SingleChildScrollView(
              // Ditambahkan agar aman saat keyboard muncul di mobile
              child: Container(
                margin: const EdgeInsets.all(20),
                constraints: const BoxConstraints(maxWidth: 450), // Maksimal lebar untuk Desktop
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(25), // Rounded corners lembut
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15), // Efek Blur / Kaca
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 30),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.4), // Tembus pandang
                        borderRadius: BorderRadius.circular(25),
                        border: Border.all(color: Colors.white.withValues(alpha: 0.6), width: 1.5), // Border putih halus
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.05),
                            blurRadius: 30,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Form(
                        key: formKey,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Logo
                            Obx(() => SizedBox(height: 120, child: ImageNetworkWidget(imageUrl: settingController.generalSettings.value?.logo ?? ''))),
                            const SizedBox(height: 15),

                            // Teks Welcoming
                            Text(
                              tr('login_welcome').toSentenceCase(),
                              style: bodyBold(fontSize: 22).copyWith(color: Colors.black87),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 5),
                            Text(
                              tr('login_to_continue').toSentenceCase(),
                              style: body(fontSize: 15).copyWith(color: Colors.black54),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 35),

                            // Form Input
                            Column(
                              children: [
                                OutlineInputWidget(
                                  textEditingController: _emailController,
                                  hintText: tr('email').toSentenceCase(),
                                  keyBoardType: TextInputType.emailAddress,
                                  prefixIcon: const Icon(Remix.mail_line, color: Colors.black54),
                                  inputColor: Colors.white.withValues(alpha: 0.7), // Sesuaikan dengan warna soft glass
                                  labelColor: textColor,
                                  borderColor: Colors.white.withValues(alpha: 0.8),
                                  maxLines: 1,
                                  validator: MultiValidator([RequiredValidator(errorText: 'required'), EmailValidator(errorText: tr('enter_valid_email_address').toSentenceCase())]),
                                ),
                                const SizedBox(height: 15),
                                OutlineInputWidget(
                                  textEditingController: _passController,
                                  hintText: tr('password').toSentenceCase(),
                                  inputColor: Colors.white.withValues(alpha: 0.7),
                                  borderColor: Colors.white.withValues(alpha: 0.8),
                                  labelColor: textColor,
                                  obscureText: isPasswordObscure,
                                  maxLines: 1,
                                  prefixIcon: const Icon(Remix.key_2_line, color: Colors.black54),
                                  validator: MultiValidator([
                                    RequiredValidator(errorText: 'required'),
                                    MinLengthValidator(8, errorText: tr('password_validation_digit', args: ['8']).toSentenceCase()),
                                  ]),
                                  suffixIcon: GestureDetector(
                                    onTap: () => setState(() => isPasswordObscure = !isPasswordObscure),
                                    child: Icon(isPasswordObscure ? Remix.eye_off_line : Remix.eye_line, color: Colors.black54),
                                  ),
                                ),
                                const SizedBox(height: 40),

                                // Submit Button
                                ValueListenableBuilder(
                                  valueListenable: isLoading,
                                  builder: (context, value, child) {
                                    return SolidButtonWidget(
                                      onTap: () async {
                                        if (!formKey.currentState!.validate() || isLoading.value) return;
                                        isLoading.value = true;
                                        await Future.delayed(const Duration(seconds: 1));
                                        if (context.mounted) {
                                          await userController.login(context: context, email: _emailController.text, password: _passController.text);
                                        }
                                        isLoading.value = false;
                                      },
                                      bgColor: primary ?? Colors.blueAccent, // Pastikan ada fallback jika variabel primary null
                                      isLoading: isLoading.value,
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          const Icon(Remix.login_circle_line, color: Colors.white, size: 20),
                                          const SizedBox(width: 8),
                                          Text(tr('sign_in').toSentenceCase(), style: bodyBold(fontSize: 15).copyWith(color: Colors.white)),
                                        ],
                                      ),
                                    );
                                  },
                                ),
                                const SizedBox(height: 20),

                                // Home Text Button
                                TextButton(
                                  onPressed: () => context.go(Url.home),
                                  child: Text(
                                    tr('home').toSentenceCase(),
                                    style: TextStyle(color: Colors.black87, fontWeight: FontWeight.w500),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> init(GoRouter router) async {
    User? currentUser = auth.currentUser;
    if (currentUser != null) {
      Future.delayed(const Duration(seconds: 1), () => router.go(Url.admin));
    }
  }
}
