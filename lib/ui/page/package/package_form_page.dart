// package_form_page.dart
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart' hide FormFieldValidator;
import 'package:form_field_validator/form_field_validator.dart';
import 'package:get/get.dart';
import 'package:remixicon_updated/remixicon_updated.dart';
import 'package:teraschool/controller/package/package_form_controller.dart';
import 'package:teraschool/model/package/package_model.dart';
import 'package:teraschool/utility/app_decoration.dart';
import 'package:teraschool/utility/responsive_builder.dart';
import 'package:teraschool/widget/dynamic_button.dart';

class PackageFormPage extends StatefulWidget {
  final PackageModel? package;
  const PackageFormPage({super.key, this.package});

  @override
  State<PackageFormPage> createState() => _PackageFormPageState();
}

class _PackageFormPageState extends State<PackageFormPage> {
  late PackageFormController controller;

  // Clean Futuristic Pastel Palette
  final Color _bgScaffold = const Color(0xFFF4F7FC); // Sangat soft grayish-blue
  final Color _primarySoft = const Color(0xFF5B8DEF);
  final Color _accentGlow = const Color(0xFF5B8DEF).withValues(alpha: 0.15); // Efek pendaran

  @override
  void initState() {
    super.initState();
    controller = Get.put(PackageFormController(packageData: widget.package));
  }

  @override
  void dispose() {
    Get.delete<PackageFormController>();
    super.dispose();
  }

  // Desain Input Compact 45px[cite: 18]
  Widget _futuristicInputField(String title, TextEditingController ctrl, {TextInputType? type, int maxLines = 1}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Colors.grey.shade600, letterSpacing: 0.3),
        ),
        const SizedBox(height: 6),
        SizedBox(
          height: maxLines == 1 ? 45 : null,
          child: TextFormField(
            controller: ctrl,
            keyboardType: type,
            maxLines: maxLines,
            style: AppDecoration.inputTextStyle(context), //[cite: 18]
            validator: MultiValidator([RequiredValidator(errorText: 'Required')]).call,
            decoration:
                AppDecoration.customInputDecoration(
                  context,
                  hintText: 'Enter $title...',
                  borderRadius: 8,
                  bgColor: const Color(0xFFF9FAFB), // Warna field sedikit kontras dari putih
                ).copyWith(
                  isDense: true,
                ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgScaffold,
      appBar: AppBar(
        backgroundColor: Colors.transparent, // Menyatu dengan background ala futuristik
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: const IconThemeData(color: Colors.black87),
        centerTitle: true,
        title: Text(
          widget.package == null ? 'CREATE SUBSCRIPTION' : 'EDIT SUBSCRIPTION',
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.black54, letterSpacing: 1.5), // Tipografi tipis, kapital
        ),
      ),
      body: Form(
        key: controller.formKey,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 800), // Dibuat lebih ramping dari 900 agar lebih elegan di tengah
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              physics: const BouncingScrollPhysics(),
              child: Container(
                margin: const EdgeInsets.only(bottom: 40),
                padding: EdgeInsets.all(ResponsiveBuilder.isDesktop(context) ? 30 : 20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20), // Melengkung mulus
                  boxShadow: [
                    BoxShadow(color: _accentGlow, blurRadius: 40, spreadRadius: -5, offset: const Offset(0, 10)), // Glowing Shadow
                  ],
                  border: Border.all(color: Colors.white.withValues(alpha: 0.5), width: 2), // Glass effect edge
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // === HEADER FORM ===
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(color: _primarySoft.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
                          child: Icon(Remix.vip_crown_line, color: _primarySoft, size: 20),
                        ),
                        const SizedBox(width: 14),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Package Details',
                                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.black87),
                              ),
                              Text('Configure subscription plan and premium access.', style: TextStyle(fontSize: 12, color: Colors.grey)),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),

                    // === GENERAL INFO ===
                    Row(
                      children: [
                        Expanded(flex: 3, child: _futuristicInputField('Package Name', controller.nameController)),
                        const SizedBox(width: 16),
                        Expanded(flex: 2, child: _futuristicInputField('Duration (Days)', controller.durationDaysController, type: TextInputType.number)),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _futuristicInputField('Description', controller.descriptionController, maxLines: 5),

                    const SizedBox(height: 16),

                    Row(
                      children: [
                        Expanded(child: _futuristicInputField('Price (IDR)', controller.priceController, type: TextInputType.number)),
                        const SizedBox(width: 16),
                        Expanded(child: _futuristicInputField('Discount Price', controller.discountPriceController, type: TextInputType.number)),
                      ],
                    ),

                    const SizedBox(height: 24),
                    // Elegant Popular Switch
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFAFAFA),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.grey.shade100),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              const Icon(Remix.fire_line, color: Color(0xFFF59E0B), size: 18),
                              const SizedBox(width: 10),
                              const Text(
                                'Mark as Popular Package',
                                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: Colors.black87),
                              ),
                            ],
                          ),
                          Obx(
                            () => CupertinoSwitch(
                              activeTrackColor: const Color(0xFFF59E0B),
                              value: controller.isPopular.value,
                              onChanged: (v) => controller.isPopular.value = v,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 32),
                    Divider(color: Colors.grey.shade100, height: 1),
                    const SizedBox(height: 32),

                    // === PREMIUM FEATURES (FUTURISTIC CHIPS) ===
                    const Text(
                      'PREMIUM ACCESS',
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Colors.grey, letterSpacing: 1.2),
                    ),
                    const SizedBox(height: 16),

                    Obx(
                      () => Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: controller.availableFeatures.map((module) {
                          final isChecked = controller.selectedFeatures.contains(module);
                          return InkWell(
                            onTap: () {
                              if (isChecked) {
                                controller.selectedFeatures.remove(module);
                              } else {
                                controller.selectedFeatures.add(module);
                              }
                            },
                            borderRadius: BorderRadius.circular(30), // Kapsul
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 250),
                              curve: Curves.easeInOut,
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                              decoration: BoxDecoration(
                                color: isChecked ? _primarySoft : Colors.white,
                                borderRadius: BorderRadius.circular(30),
                                border: Border.all(color: isChecked ? _primarySoft : Colors.grey.shade200, width: 1.5),
                                boxShadow: isChecked ? [BoxShadow(color: _primarySoft.withValues(alpha: 0.3), blurRadius: 10, offset: const Offset(0, 4))] : [],
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    isChecked ? Remix.check_line : Remix.add_line,
                                    color: isChecked ? Colors.white : Colors.grey.shade500,
                                    size: 14,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    module.replaceAll('_', ' '),
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: isChecked ? FontWeight.w600 : FontWeight.w500,
                                      color: isChecked ? Colors.white : Colors.grey.shade600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),

                    const SizedBox(height: 40),

                    // === ACTION BUTTON ===
                    SizedBox(
                      width: double.infinity,
                      height: 45, // TINGGI PASTI 45px
                      child: DynamicButton(
                        //[cite: 17]
                        onTap: () => controller.save(context: context),
                        backgroundColor: _primarySoft,
                        hoverColor: _primarySoft.withValues(alpha: 0.85),
                        borderRadius: BorderRadius.circular(8),
                        isLoading: controller.isLoading.value,
                        builder: (isHovered) {
                          return const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'PUBLISH PACKAGE',
                                style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 1.2),
                              ),
                              SizedBox(width: 8),
                              Icon(Remix.arrow_right_up_line, color: Colors.white, size: 16),
                            ],
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
