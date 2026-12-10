import 'package:material_ui/material_ui.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:get/get.dart';
import 'package:remixicon_updated/remixicon_updated.dart';
import 'package:teraschool/helper/helper.dart';
import 'package:teraschool/model/fronted/feature_module_model.dart';
import 'package:teraschool/routes/go_routes_config.dart';
import 'package:teraschool/utility/app_decoration.dart';
import 'package:teraschool/widget/dynamic_button.dart';
import 'package:teraschool/widget/loading_animation_widget.dart';
import 'package:teraschool/widget/notification_widget.dart';

import '../controllers/feature_module_list_controller.dart';
import 'feature_module_form_screen.dart';

class FeatureModuleListScreen extends StatefulWidget {
  const FeatureModuleListScreen({super.key});

  @override
  State<FeatureModuleListScreen> createState() => _FeatureModuleListScreenState();
}

class _FeatureModuleListScreenState extends State<FeatureModuleListScreen> {
  late FeatureModuleListController controller;

  // === TEMA FUTURISTIC & SMOOTH (Menyesuaikan Package List) ===
  final Color _bgScaffold = const Color(0xFFF8F9FA);
  final Color _primarySoft = const Color(0xFF5B8DEF); // Soft Blue
  final Color _dangerSoft = const Color(0xFFE56A63); // Soft Red
  final Color _surfaceColor = Colors.white;
  final Color _cardBg = const Color(0xFFF4F5F7); // Untuk flat card bg

  @override
  void initState() {
    super.initState();
    controller = Get.put(FeatureModuleListController(context: context));
    // Listener untuk pencarian instan
    controller.searchController.addListener(() {
      controller.searchQuery.value = controller.searchController.text;
    });
  }

  @override
  void dispose() {
    Get.delete<FeatureModuleListController>();
    super.dispose();
  }

  int _crossAxisCount(BuildContext ctx) {
    final width = MediaQuery.of(ctx).size.width;
    if (width >= 1200) return 4;
    if (width >= 900) return 3;
    if (width >= 600) return 2;
    return 1;
  }

  @override
  Widget build(BuildContext context) {
    final bool isMobile = MediaQuery.of(context).size.width < 800;

    return Scaffold(
      backgroundColor: _bgScaffold,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20),

          // === HEADER & SEARCH ===
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: isMobile ? _buildMobileHeader() : _buildDesktopHeader(),
          ),
          const SizedBox(height: 20),

          // === LIST / GRID ===
          Expanded(
            child: Obx(() {
              if (controller.firstLoading.value) {
                return const Center(child: LoadingAnimationWidget());
              }

              if (controller.filteredItems.isEmpty) {
                return Center(
                  child: Text(
                    controller.searchController.text.isEmpty ? AppHelper.translate('no_data') : AppHelper.translate('no_results_found'),
                    style: TextStyle(fontSize: 13, color: Colors.grey.shade400),
                  ),
                );
              }

              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Container(
                  decoration: BoxDecoration(
                    color: _surfaceColor,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 15, offset: const Offset(0, 5))],
                  ),
                  child: RefreshIndicator(
                    onRefresh: controller.refreshData,
                    color: _primarySoft,
                    child: MasonryGridView.count(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.all(20),
                      crossAxisCount: _crossAxisCount(context),
                      mainAxisSpacing: 20,
                      crossAxisSpacing: 20,
                      itemCount: controller.filteredItems.length,
                      itemBuilder: (ctx, idx) {
                        final module = controller.filteredItems[idx];
                        final displayIndex = idx + 1;

                        return _buildFeatureModuleCard(
                          rowNumber: displayIndex,
                          module: module,
                          onEdit: () async {
                            await pushGlobalScreen(widget: FeatureModuleFormScreen(module: module));
                            controller.refreshData();
                          },
                          onDelete: () {
                            NotificationWidget(
                              title: AppHelper.translate('delete_confirmation'),
                              description: AppHelper.translate('delete_item_confirmation'),
                            ).deleteAlert(
                              context: context,
                              onConfirm: () async {
                                final success = await controller.deleteData(data: module, context: context);
                                if (success) controller.refreshData();
                              },
                            );
                          },
                        );
                      },
                    ),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  // ==========================================
  // HEADER BUILDERS
  // ==========================================

  Widget _buildDesktopHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppHelper.translate('feature_modules').toTitleCase(),
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.black87),
            ),
            const SizedBox(height: 2),
            Text('Manage application feature modules', style: TextStyle(fontSize: 12, color: Colors.grey.shade500)),
          ],
        ),
        Row(
          children: [
            _buildSearchField(width: 240),
            const SizedBox(width: 12),
            _buildAddButton(),
          ],
        ),
      ],
    );
  }

  Widget _buildMobileHeader() {
    return Row(
      children: [
        Expanded(child: _buildSearchField()),
        const SizedBox(width: 12),
        _buildAddButton(iconOnly: true),
      ],
    );
  }

  Widget _buildSearchField({double? width}) {
    return SizedBox(
      width: width,
      height: 40,
      child: TextField(
        controller: controller.searchController,
        style: AppDecoration.inputTextStyle(context),
        decoration:
            AppDecoration.customInputDecoration(
              context,
              hintText: AppHelper.translate('search').toTitleCase(),
              prefixIcon: Icon(Remix.search_line, color: Colors.grey.shade400, size: 16),
              borderRadius: 8,
              bgColor: Colors.white,
            ).copyWith(
              isDense: true,
              suffixIcon: Obx(
                () => controller.searchQuery.isNotEmpty
                    ? IconButton(
                        icon: Icon(Remix.close_line, size: 16, color: Colors.grey.shade500),
                        onPressed: () => controller.searchController.clear(),
                      )
                    : const SizedBox(),
              ),
            ),
      ),
    );
  }

  Widget _buildAddButton({bool iconOnly = false}) {
    return SizedBox(
      height: 40,
      child: DynamicButton(
        onTap: () async {
          await pushGlobalScreen(widget: const FeatureModuleFormScreen());
          controller.refreshData();
        },
        backgroundColor: _primarySoft,
        hoverColor: _primarySoft.withOpacity(0.85),
        borderRadius: BorderRadius.circular(8),
        padding: EdgeInsets.symmetric(horizontal: iconOnly ? 14 : 16),
        builder: (isHovered) {
          return Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Remix.add_line, size: 16, color: Colors.white),
              if (!iconOnly) ...[
                const SizedBox(width: 6),
                Text(
                  AppHelper.translate('new_module').toTitleCase(),
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: Colors.white),
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  // ==========================================
  // CARD BUILDER
  // ==========================================

  Widget _buildFeatureModuleCard({
    required int rowNumber,
    required FeatureModuleModel module,
    required VoidCallback onEdit,
    required VoidCallback onDelete,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _cardBg, // Warna abu-abu halus untuk card
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Header: Number & Actions
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Circle Number Indicator
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: _primarySoft.withOpacity(0.15),
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Text(
                  '$rowNumber',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: _primarySoft),
                ),
              ),
              // Action Buttons
              Row(
                children: [
                  _actionButton(
                    icon: Remix.edit_line,
                    bgColor: const Color(0xFFF0F4FF),
                    iconColor: _primarySoft,
                    onTap: onEdit,
                  ),
                  const SizedBox(width: 6),
                  _actionButton(
                    icon: Remix.delete_bin_line,
                    bgColor: const Color(0xFFFFF0F0),
                    iconColor: _dangerSoft,
                    onTap: onDelete,
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Media Preview
          if (module.media != null && module.media!.isNotEmpty)
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: SizedBox(
                height: 70,
                width: 70,
                child: module.mediaType == MediaType.svg ? Image.network(module.media!, fit: BoxFit.contain) : Image.network(module.media!, fit: BoxFit.cover),
              ),
            )
          else
            Container(
              height: 70,
              width: 70,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(Remix.image_line, size: 30, color: Colors.grey.shade300),
            ),

          const SizedBox(height: 16),

          // Title
          Text(
            module.title ?? AppHelper.translate('untitled'),
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: Colors.black87),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),

          const SizedBox(height: 4),

          // Label
          if (module.label?.isNotEmpty == true)
            Text(
              module.label!,
              style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),

          const SizedBox(height: 12),

          // Feature Count Chip
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Remix.apps_2_line, size: 12, color: Colors.grey.shade600),
                const SizedBox(width: 4),
                Text(
                  '${module.features?.length ?? 0} ${AppHelper.translate('features').toLowerCase()}',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: Colors.grey.shade600),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Tinted Tiny Action Button Component
  Widget _actionButton({required IconData icon, required Color bgColor, required Color iconColor, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(6)),
        child: Icon(icon, size: 14, color: iconColor),
      ),
    );
  }
}
