// screens/payment_gateway_setting_screen.dart
import 'package:material_ui/material_ui.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:get/get.dart';
import 'package:remixicon_updated/remixicon_updated.dart';
import 'package:teraschool/helper/app_helper.dart';
import 'package:teraschool/utility/responsive_builder.dart';
import 'package:teraschool/widget/loading_animation_widget.dart';

import '../controllers/payment_gateway_setting_controller.dart';

class PaymentGatewaySettingScreen extends StatefulWidget {
  const PaymentGatewaySettingScreen({super.key});

  @override
  State<PaymentGatewaySettingScreen> createState() => _PaymentGatewaySettingScreenState();
}

class _PaymentGatewaySettingScreenState extends State<PaymentGatewaySettingScreen> {
  late final PaymentGatewaySettingController controller;

  // === PASTEL COLOR PALETTE HARMONY ===
  final Color _bgScaffold = const Color(0xFFF8F9FA);
  final Color _primarySoft = const Color(0xFF5B8DEF);

  @override
  void initState() {
    super.initState();
    controller = Get.put(PaymentGatewaySettingController(context: context));
  }

  @override
  void dispose() {
    Get.delete<PaymentGatewaySettingController>();
    super.dispose();
  }

  // ==========================================
  // WIDGET: FUTURISTIC INPUT FIELD
  // ==========================================
  Widget _futuristicInputField({
    required String title,
    required TextEditingController ctrl,
    IconData? prefixIcon,
    String? hintText,
    bool obscure = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Colors.grey.shade600, letterSpacing: 0.3),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: ctrl,
          obscureText: obscure,
          style: const TextStyle(fontSize: 14, color: Colors.black87),
          decoration: InputDecoration(
            hintText: hintText ?? 'Enter ${title.toLowerCase()}...',
            hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 13),
            prefixIcon: prefixIcon != null ? Icon(prefixIcon, color: Colors.grey.shade400, size: 18) : null,
            filled: true,
            fillColor: const Color(0xFFF9FAFB),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            isDense: true,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: _primarySoft.withOpacity(0.5), width: 1.5),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Payment Settings',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.black87),
        ),
        const SizedBox(height: 2),
        Text(
          'Configure payment gateways and methods for your application.',
          style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final int crossCount = ResponsiveBuilder.isDesktop(context) ? 2 : 1;
    final bool isMobile = MediaQuery.of(context).size.width < 800;

    return Scaffold(
      backgroundColor: _bgScaffold,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20),

          // === HEADER ===
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: _buildHeader(),
          ),
          const SizedBox(height: 20),

          // === FORM CONTENT ===
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const Center(child: LoadingAnimationWidget());
              }

              return SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                child: Align(
                  alignment: Alignment.topLeft,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 900),
                    child: Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(bottom: 40),
                      // Kartu utama dihilangkan karena setiap gateway sudah berupa kartu
                      // Jadi kita susun berurut langsung
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // === PAYPAL ===
                          _GatewayCard(
                            title: 'PayPal',
                            icon: Remix.paypal_fill,
                            iconColor: Colors.blue.shade800,
                            isEnabled: controller.paypalEnabled,
                            isTestMode: controller.paypalSandbox,
                            content: StaggeredGrid.count(
                              crossAxisCount: crossCount,
                              mainAxisSpacing: 16,
                              crossAxisSpacing: 16,
                              children: [
                                StaggeredGridTile.fit(
                                  crossAxisCellCount: 1,
                                  child: _futuristicInputField(title: 'Client ID', ctrl: controller.paypalClientIdController),
                                ),
                                StaggeredGridTile.fit(
                                  crossAxisCellCount: 1,
                                  child: _futuristicInputField(title: 'Secret Key', ctrl: controller.paypalSecretController, obscure: true),
                                ),
                              ],
                            ),
                          ),

                          // === STRIPE ===
                          _GatewayCard(
                            title: 'Stripe',
                            icon: Remix.bank_card_fill,
                            iconColor: Colors.deepPurple,
                            isEnabled: controller.stripeEnabled,
                            isTestMode: controller.stripeTestMode,
                            content: StaggeredGrid.count(
                              crossAxisCount: crossCount,
                              mainAxisSpacing: 16,
                              crossAxisSpacing: 16,
                              children: [
                                StaggeredGridTile.fit(
                                  crossAxisCellCount: 1,
                                  child: _futuristicInputField(title: 'Publishable Key', ctrl: controller.stripePublishableKeyController),
                                ),
                                StaggeredGridTile.fit(
                                  crossAxisCellCount: 1,
                                  child: _futuristicInputField(title: 'Secret Key', ctrl: controller.stripeSecretKeyController, obscure: true),
                                ),
                                StaggeredGridTile.fit(
                                  crossAxisCellCount: crossCount,
                                  child: _futuristicInputField(title: 'Webhook Secret', ctrl: controller.stripeWebhookSecretController, obscure: true, hintText: 'Optional'),
                                ),
                              ],
                            ),
                          ),

                          // === XENDIT ===
                          _GatewayCard(
                            title: 'Xendit',
                            icon: Remix.exchange_dollar_fill,
                            iconColor: Colors.black87,
                            isEnabled: controller.xenditEnabled,
                            isTestMode: controller.xenditTestMode,
                            content: StaggeredGrid.count(
                              crossAxisCount: crossCount,
                              mainAxisSpacing: 16,
                              crossAxisSpacing: 16,
                              children: [
                                StaggeredGridTile.fit(
                                  crossAxisCellCount: 1,
                                  child: _futuristicInputField(title: 'Secret Key', ctrl: controller.xenditSecretKeyController, obscure: true),
                                ),
                                StaggeredGridTile.fit(
                                  crossAxisCellCount: 1,
                                  child: _futuristicInputField(title: 'Webhook Token', ctrl: controller.xenditWebhookTokenController, obscure: true, hintText: 'Validation Token for Callback'),
                                ),
                              ],
                            ),
                          ),

                          // === PAYSTACK ===
                          _GatewayCard(
                            title: 'Paystack',
                            icon: Remix.secure_payment_fill,
                            iconColor: Colors.teal,
                            isEnabled: controller.paystackEnabled,
                            isTestMode: controller.paystackTestMode,
                            content: StaggeredGrid.count(
                              crossAxisCount: crossCount,
                              mainAxisSpacing: 16,
                              crossAxisSpacing: 16,
                              children: [
                                StaggeredGridTile.fit(
                                  crossAxisCellCount: 1,
                                  child: _futuristicInputField(title: 'Public Key', ctrl: controller.paystackPublicKeyController),
                                ),
                                StaggeredGridTile.fit(
                                  crossAxisCellCount: 1,
                                  child: _futuristicInputField(title: 'Secret Key', ctrl: controller.paystackSecretKeyController, obscure: true),
                                ),
                              ],
                            ),
                          ),

                          // === MIDTRANS ===
                          _GatewayCard(
                            title: 'Midtrans',
                            icon: Remix.shopping_bag_3_fill,
                            iconColor: Colors.blue,
                            isEnabled: controller.midtransEnabled,
                            isTestMode: controller.midtransTestMode,
                            content: StaggeredGrid.count(
                              crossAxisCount: crossCount,
                              mainAxisSpacing: 16,
                              crossAxisSpacing: 16,
                              children: [
                                StaggeredGridTile.fit(
                                  crossAxisCellCount: 1,
                                  child: _futuristicInputField(title: 'Merchant ID', ctrl: controller.midtransMerchantIdController),
                                ),
                                StaggeredGridTile.fit(
                                  crossAxisCellCount: 1,
                                  child: _futuristicInputField(title: 'Client Key', ctrl: controller.midtransClientKeyController),
                                ),
                                StaggeredGridTile.fit(
                                  crossAxisCellCount: crossCount,
                                  child: _futuristicInputField(title: 'Server Key', ctrl: controller.midtransServerKeyController, obscure: true),
                                ),
                              ],
                            ),
                          ),

                          // === BANK TRANSFER ===
                          _GatewayCard(
                            title: 'Bank Transfer / Virtual Account',
                            icon: Remix.bank_fill,
                            iconColor: Colors.orange,
                            isEnabled: controller.bankTransferEnabled,
                            isTestMode: null,
                            content: _buildBankTransferContent(crossCount),
                          ),

                          // === OFFLINE PAYMENT ===
                          _GatewayCard(
                            title: 'Offline / Manual Payment',
                            icon: Remix.hand_coin_fill,
                            iconColor: Colors.green,
                            isEnabled: controller.offlineEnabled,
                            isTestMode: null,
                            content: const Padding(
                              padding: EdgeInsets.symmetric(vertical: 8.0),
                              child: Text(
                                "Enables cash payments or manual receipt uploads.",
                                style: TextStyle(color: Colors.grey, fontSize: 13),
                              ),
                            ),
                          ),

                          const SizedBox(height: 32),

                          // === SAVE BUTTON ===
                          _buildSaveButton(),
                          if (!ResponsiveBuilder.isDesktop(context)) const SafeArea(top: false, child: SizedBox()),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildBankTransferContent(int crossCount) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ...controller.bankAccounts.asMap().entries.map((entry) {
          final idx = entry.key;
          final codeCtrl = controller.bankControllers[idx]!['code']!;
          final numCtrl = controller.bankControllers[idx]!['number']!;
          final holderCtrl = controller.bankControllers[idx]!['holder']!;

          return Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFFF9FAFB),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Account #${idx + 1}",
                      style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: Colors.black87),
                    ),
                    InkWell(
                      onTap: () => controller.removeBankAccount(idx),
                      borderRadius: BorderRadius.circular(20),
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Icon(Remix.delete_bin_line, color: Colors.red[400], size: 18),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                StaggeredGrid.count(
                  crossAxisCount: crossCount,
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 16,
                  children: [
                    StaggeredGridTile.fit(
                      crossAxisCellCount: 1,
                      child: _futuristicInputField(title: 'Bank Code', ctrl: codeCtrl, hintText: 'e.g. BCA, MANDIRI'),
                    ),
                    StaggeredGridTile.fit(
                      crossAxisCellCount: 1,
                      child: _futuristicInputField(title: 'Account Number', ctrl: numCtrl),
                    ),
                    StaggeredGridTile.fit(
                      crossAxisCellCount: crossCount,
                      child: _futuristicInputField(title: 'Holder Name', ctrl: holderCtrl),
                    ),
                  ],
                ),
              ],
            ),
          );
        }),
        TextButton.icon(
          onPressed: controller.addBankAccount,
          icon: Icon(Remix.add_circle_line, color: _primarySoft, size: 18),
          label: Text(
            'Add Bank Account',
            style: TextStyle(color: _primarySoft, fontWeight: FontWeight.w600, fontSize: 13),
          ),
          style: TextButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
            backgroundColor: _primarySoft.withOpacity(0.1),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
        ),
      ],
    );
  }

  Widget _buildSaveButton() {
    return SizedBox(
      width: double.infinity,
      height: 45,
      child: ElevatedButton(
        onPressed: controller.isSaving.value ? null : () => controller.save(),
        style: ElevatedButton.styleFrom(
          backgroundColor: _primarySoft,
          disabledBackgroundColor: _primarySoft.withOpacity(0.5),
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        child: controller.isSaving.value
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    AppHelper.translate('save').toUpperCase(),
                    style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w700, letterSpacing: 1.5),
                  ),
                  const SizedBox(width: 8),
                  const Icon(Remix.check_line, color: Colors.white, size: 18),
                ],
              ),
      ),
    );
  }
}

/// A professional, clean card widget for each gateway matching the general settings
class _GatewayCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color iconColor;
  final RxBool isEnabled;
  final RxBool? isTestMode;
  final Widget? content;

  const _GatewayCard({
    required this.title,
    required this.icon,
    required this.iconColor,
    required this.isEnabled,
    this.isTestMode,
    this.content,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10), // Samakan radius border
        border: Border.all(color: Colors.grey.shade200), // Hilangkan box-shadow tebal, ganti dengan flat outline border
      ),
      child: Column(
        children: [
          // Header Row
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: iconColor.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: iconColor, size: 24),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Colors.black87),
                  ),
                ),
                Obx(
                  () => Switch.adaptive(
                    value: isEnabled.value,
                    onChanged: (v) => isEnabled.value = v,
                    activeColor: const Color(0xFF5B8DEF),
                  ),
                ),
              ],
            ),
          ),

          // Expandable Content
          Obx(
            () => AnimatedCrossFade(
              firstChild: const SizedBox(width: double.infinity),
              secondChild: Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Divider(height: 1, color: Colors.grey.shade200),
                    const SizedBox(height: 20),

                    if (isTestMode != null) ...[
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Test / Sandbox Mode',
                                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.black87),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Enable this to test payments without real charges.',
                                  style: TextStyle(fontSize: 12, color: Colors.grey),
                                ),
                              ],
                            ),
                          ),
                          Switch.adaptive(
                            value: isTestMode!.value,
                            onChanged: (v) => isTestMode!.value = v,
                            activeColor: Colors.orange,
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                    ],

                    // Config Fields Rendered here
                    ?content,
                  ],
                ),
              ),
              crossFadeState: isEnabled.value ? CrossFadeState.showSecond : CrossFadeState.showFirst,
              duration: const Duration(milliseconds: 300),
            ),
          ),
        ],
      ),
    );
  }
}
