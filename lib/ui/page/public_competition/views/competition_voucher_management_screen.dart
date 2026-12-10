import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:remixicon_updated/remixicon_updated.dart';
import 'package:teraschool/model/marketplace/competition/competition_voucher_model.dart';
import 'package:teraschool/model/marketplace/competition/public_competition_model.dart';
import 'package:teraschool/widget/dynamic_button.dart';
import 'package:teraschool/widget/loading_animation_widget.dart';
import 'package:teraschool/widget/notification_widget.dart';

import '../controllers/competition_voucher_management_controller.dart';

class CompetitionVoucherManagementScreen extends StatefulWidget {
  final PublicCompetitionModel competition;
  const CompetitionVoucherManagementScreen({super.key, required this.competition});

  @override
  State<CompetitionVoucherManagementScreen> createState() => _CompetitionVoucherManagementScreenState();
}

class _CompetitionVoucherManagementScreenState extends State<CompetitionVoucherManagementScreen> {
  late CompetitionVoucherManagementController controller;

  final Color _primaryColor = const Color(0xFFE56A63);
  final Color _borderColor = Colors.grey.shade200;

  @override
  void initState() {
    super.initState();
    controller = Get.put(CompetitionVoucherManagementController(competition: widget.competition));
  }

  @override
  void dispose() {
    Get.delete<CompetitionVoucherManagementController>();
    super.dispose();
  }

  void _showGenerateDialog() {
    final qtyCtrl = TextEditingController(text: '50');
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        backgroundColor: Colors.white,
        child: Container(
          width: 400,
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Remix.coupon_line, color: _primaryColor, size: 20),
                  const SizedBox(width: 8),
                  const Text(
                    'Generate Vouchers',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.black87),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text('Tentukan jumlah voucher yang akan dibuat.', style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
              const SizedBox(height: 12),
              SizedBox(
                height: 40,
                child: TextField(
                  controller: qtyCtrl,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(fontSize: 13),
                  decoration: InputDecoration(
                    hintText: 'Maks. 500',
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    enabledBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: _borderColor),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: _primaryColor),
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: Text('Cancel', style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _primaryColor,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 0),
                    ),
                    onPressed: () {
                      final qty = int.tryParse(qtyCtrl.text) ?? 0;
                      Navigator.pop(ctx);
                      controller.generateVouchers(context, qty);
                    },
                    child: const Text('Generate', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showDeleteConfirmation() {
    NotificationWidget(title: 'Bulk Delete Vouchers', description: 'Anda yakin ingin menghapus ${controller.selectedCodes.length} voucher yang dipilih? Tindakan ini tidak dapat dibatalkan.').deleteAlert(
      context: context,
      onConfirm: () async => await controller.bulkDeleteVouchers(context),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: const IconThemeData(color: Colors.black87, size: 20),
        centerTitle: true,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: _borderColor, height: 1),
        ),
        title: Column(
          children: [
            const Text(
              'VOUCHER MANAGEMENT',
              style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: Colors.grey, letterSpacing: 1.0),
            ),
            const SizedBox(height: 2),
            Text(
              widget.competition.title ?? 'Event',
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.black87),
            ),
          ],
        ),
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1000),
          child: Container(
            color: Colors.white,
            height: double.infinity,
            child: Obx(() {
              if (controller.isLoading.value) {
                return const Center(child: LoadingAnimationWidget());
              }

              final total = controller.vouchers.length;
              final used = controller.vouchers.where((v) => v.isUsed == true).length;
              final available = total - used;
              final filteredList = controller.filteredVouchers;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(total, available, used),
                  Divider(height: 1, color: _borderColor, thickness: 1),
                  _buildFilterAndBulkActions(filteredList.length), // 🔹 TAB FILTER & BULK ACTION BAR
                  Divider(height: 1, color: _borderColor, thickness: 1),
                  Expanded(
                    child: filteredList.isEmpty
                        ? _buildEmptyState()
                        : Stack(
                            children: [
                              GridView.builder(
                                padding: const EdgeInsets.all(24),
                                physics: const BouncingScrollPhysics(),
                                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                                  maxCrossAxisExtent: 240,
                                  mainAxisExtent: 85,
                                  crossAxisSpacing: 16,
                                  mainAxisSpacing: 16,
                                ),
                                itemCount: filteredList.length,
                                itemBuilder: (ctx, idx) {
                                  return _buildVoucherCard(filteredList[idx]);
                                },
                              ),
                              if (controller.isDeleting.value)
                                Container(
                                  color: Colors.white.withOpacity(0.5),
                                  child: const Center(child: LoadingAnimationWidget()),
                                ),
                            ],
                          ),
                  ),
                ],
              );
            }),
          ),
        ),
      ),
    );
  }

  // 🔹 WIDGET HEADER STATISTIK & BUTTONS 🔹
  Widget _buildHeader(int total, int available, int used) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      child: Wrap(
        spacing: 16,
        runSpacing: 16,
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              border: Border.all(color: _borderColor),
              borderRadius: BorderRadius.circular(6),
              color: Colors.white,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildStatItem('Total', total.toString(), Colors.black87),
                _buildVerticalDivider(),
                _buildStatItem('Available', available.toString(), const Color(0xFF23C16B)),
                _buildVerticalDivider(),
                _buildStatItem('Used', used.toString(), Colors.grey.shade500),
              ],
            ),
          ),

          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (total > 0)
                DynamicButton(
                  onTap: controller.printVouchers,
                  backgroundColor: Colors.white,
                  hoverColor: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(6),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  builder: (_) => Row(
                    children: [
                      Icon(Remix.printer_line, size: 14, color: Colors.grey.shade700),
                      const SizedBox(width: 8),
                      Text(
                        'Print PDF',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Colors.grey.shade700),
                      ),
                    ],
                  ),
                ),
              const SizedBox(width: 12),
              DynamicButton(
                onTap: controller.isGenerating.value ? null : _showGenerateDialog,
                backgroundColor: _primaryColor,
                hoverColor: _primaryColor.withOpacity(0.85),
                borderRadius: BorderRadius.circular(6),
                isLoading: controller.isGenerating.value,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                builder: (_) => const Row(
                  children: [
                    Icon(Remix.add_line, size: 14, color: Colors.white),
                    SizedBox(width: 6),
                    Text(
                      'Generate',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Colors.white),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // 🔹 TAB FILTER & BULK ACTIONS 🔹
  Widget _buildFilterAndBulkActions(int currentListLength) {
    final filters = ['All', 'Available', 'Used'];
    final selectedCount = controller.selectedCodes.length;
    final isAllSelected = selectedCount > 0 && selectedCount == currentListLength;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      color: const Color(0xFFF9FAFB),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Filter Tabs
          Row(
            children: filters.map((filter) {
              final isActive = controller.currentFilter.value == filter;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: InkWell(
                  onTap: () => controller.setFilter(filter),
                  borderRadius: BorderRadius.circular(30),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: isActive ? _primaryColor.withOpacity(0.1) : Colors.transparent,
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Text(
                      filter,
                      style: TextStyle(fontSize: 12, fontWeight: isActive ? FontWeight.w600 : FontWeight.w500, color: isActive ? _primaryColor : Colors.grey.shade600),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),

          // Bulk Actions
          if (currentListLength > 0)
            Row(
              children: [
                InkWell(
                  onTap: controller.toggleSelectAll,
                  borderRadius: BorderRadius.circular(4),
                  child: Row(
                    children: [
                      Icon(isAllSelected ? Remix.checkbox_circle_fill : Remix.checkbox_blank_circle_line, size: 18, color: isAllSelected ? _primaryColor : Colors.grey.shade400),
                      const SizedBox(width: 6),
                      Text('Select All', style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                    ],
                  ),
                ),
                if (selectedCount > 0) ...[
                  const SizedBox(width: 16),
                  Container(height: 14, width: 1, color: _borderColor),
                  const SizedBox(width: 16),
                  Text(
                    '$selectedCount terpilih',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.black87),
                  ),
                  const SizedBox(width: 12),
                  InkWell(
                    onTap: controller.isDeleting.value ? null : _showDeleteConfirmation,
                    borderRadius: BorderRadius.circular(4),
                    child: Row(
                      children: [
                        const Icon(Remix.delete_bin_line, size: 16, color: Colors.red),
                        const SizedBox(width: 4),
                        Text(
                          'Delete',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.red.shade600),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, style: TextStyle(fontSize: 10, color: Colors.grey.shade500)),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: color),
        ),
      ],
    );
  }

  Widget _buildVerticalDivider() {
    return Container(
      height: 24,
      width: 1,
      color: _borderColor,
      margin: const EdgeInsets.symmetric(horizontal: 16),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Remix.coupon_line, size: 40, color: Colors.grey.shade300),
          const SizedBox(height: 12),
          Text('Belum ada kode voucher untuk filter ini.', style: TextStyle(fontSize: 13, color: Colors.grey.shade500)),
        ],
      ),
    );
  }

  // 🔹 KARTU VOUCHER MINIMALIS (DAPAT DIPILIH) 🔹
  Widget _buildVoucherCard(CompetitionVoucherModel voucher) {
    final bool isUsed = voucher.isUsed == true;
    final bool isSelected = controller.selectedCodes.contains(voucher.code);

    return InkWell(
      onTap: () => controller.toggleSelection(voucher.code!),
      borderRadius: BorderRadius.circular(6),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isUsed ? const Color(0xFFF9FAFB) : (isSelected ? _primaryColor.withOpacity(0.05) : Colors.white),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: isSelected ? _primaryColor : _borderColor, width: isSelected ? 1.5 : 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    voucher.code ?? '',
                    style: TextStyle(fontFamily: 'Courier', fontSize: 14, fontWeight: FontWeight.w600, color: isUsed ? Colors.grey.shade500 : Colors.black87, letterSpacing: 1.0),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                // Custom Checkbox Minimalis
                Icon(
                  isSelected ? Remix.checkbox_circle_fill : Remix.checkbox_blank_circle_line,
                  size: 18,
                  color: isSelected ? _primaryColor : Colors.grey.shade300,
                ),
              ],
            ),
            Row(
              children: [
                Icon(Icons.circle, size: 6, color: isUsed ? Colors.grey.shade400 : const Color(0xFF23C16B)),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    isUsed ? 'Terpakai: ${voucher.usedByUserId ?? 'Unknown'}' : 'Tersedia',
                    style: TextStyle(fontSize: 10, color: Colors.grey.shade500),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
