// school_registration_list_page.dart
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:remixicon_updated/remixicon_updated.dart';
import 'package:teraschool/controller/school/school_registration_list_controller.dart';
import 'package:teraschool/helper/app_helper.dart';
import 'package:teraschool/model/school/school_registration_model.dart';
import 'package:teraschool/utility/app_decoration.dart';
import 'package:teraschool/widget/dynamic_button.dart';
import 'package:teraschool/widget/loading_animation_widget.dart';
import 'package:teraschool/widget/notification_widget.dart';
import 'package:url_launcher/url_launcher_string.dart';

class SchoolRegistrationListPage extends StatefulWidget {
  const SchoolRegistrationListPage({super.key});

  @override
  State<SchoolRegistrationListPage> createState() => _SchoolRegistrationListPageState();
}

class _SchoolRegistrationListPageState extends State<SchoolRegistrationListPage> {
  late SchoolRegistrationListController controller;
  final _searchCtrl = TextEditingController();
  final _scrollController = ScrollController();
  final _reasonCtrl = TextEditingController();

  // Minimalist Palette
  final Color _bgScaffold = const Color(0xFFF8F9FA);
  final Color _primarySoft = const Color(0xFF5B8DEF);
  final Color _dangerSoft = const Color(0xFFE56A63);
  final Color _successSoft = const Color(0xFF23C16B);
  final Color _warningSoft = const Color(0xFFF5A623);
  final Color _tableHeaderBg = const Color(0xFFF1F4F8);

  @override
  void initState() {
    super.initState();
    controller = Get.put(SchoolRegistrationListController(context: context));

    _searchCtrl.addListener(() => controller.search(_searchCtrl.text));

    _scrollController.addListener(() {
      if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent * 0.9 && controller.hasMorePages.value && !controller.isLoadingMore.value) {
        controller.nextPage();
      }
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _scrollController.dispose();
    _reasonCtrl.dispose();
    Get.delete<SchoolRegistrationListController>();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isMobile = MediaQuery.of(context).size.width < 800;

    return Obx(
      () => Scaffold(
        backgroundColor: _bgScaffold,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: isMobile ? _buildMobileHeader() : _buildDesktopHeader(),
            ),
            const SizedBox(height: 24),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: _buildSegmentedTabs(),
            ),
            const SizedBox(height: 16),

            Expanded(
              child: controller.firstLoading.value
                  ? const LoadingAnimationWidget()
                  : controller.items.isEmpty
                  ? Center(
                      child: Text('No registrations found in this tab.', style: TextStyle(fontSize: 13, color: Colors.grey.shade400)),
                    )
                  : Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.grey.shade200),
                        ),
                        child: isMobile ? _buildMobileListView() : _buildDesktopTableView(),
                      ),
                    ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildDesktopHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'School Registrations',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.black87),
            ),
            const SizedBox(height: 2),
            Text('Review and approve new partnership requests', style: TextStyle(fontSize: 12, color: Colors.grey.shade500)),
          ],
        ),
        _buildSearchField(width: 260),
      ],
    );
  }

  Widget _buildMobileHeader() {
    return _buildSearchField();
  }

  Widget _buildSearchField({double? width}) {
    return SizedBox(
      width: width,
      height: 40,
      child: TextField(
        controller: _searchCtrl,
        style: AppDecoration.inputTextStyle(context),
        decoration: AppDecoration.customInputDecoration(
          context,
          hintText: 'Search by Institution ID...',
          prefixIcon: Icon(Remix.search_line, color: Colors.grey.shade400, size: 16),
          borderRadius: 8,
          bgColor: Colors.white,
        ).copyWith(isDense: true),
      ),
    );
  }

  Widget _buildSegmentedTabs() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _tabItem('Pending', 'pending', Remix.time_line, _warningSoft),
          const SizedBox(width: 16),
          _tabItem('Approved', 'approved', Remix.check_double_line, _successSoft),
          const SizedBox(width: 16),
          _tabItem('Declined', 'rejected', Remix.close_circle_line, _dangerSoft),
        ],
      ),
    );
  }

  Widget _tabItem(String title, String statusKey, IconData icon, Color color) {
    bool isActive = controller.selectedTab.value == statusKey;
    return InkWell(
      onTap: () => controller.changeTab(statusKey),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? color.withOpacity(0.1) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: isActive ? color.withOpacity(0.3) : Colors.transparent),
        ),
        child: Row(
          children: [
            Icon(icon, size: 14, color: isActive ? color : Colors.grey.shade500),
            const SizedBox(width: 6),
            Text(
              title,
              style: TextStyle(
                fontSize: 13,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
                color: isActive ? color : Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMobileListView() {
    return ListView.separated(
      controller: _scrollController,
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.zero,
      itemCount: controller.items.length + (controller.isLoadingMore.value ? 1 : 0),
      separatorBuilder: (_, _) => Divider(height: 1, color: Colors.grey.shade100),
      itemBuilder: (ctx, idx) {
        if (idx == controller.items.length) {
          return const Center(
            child: Padding(padding: EdgeInsets.all(12), child: CircularProgressIndicator()),
          );
        }
        return _buildMobileListItem(controller.items[idx]);
      },
    );
  }

  Widget _buildDesktopTableView() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double tableWidth = constraints.maxWidth > 850 ? constraints.maxWidth : 850;

        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          padding: EdgeInsets.zero,
          child: ConstrainedBox(
            constraints: BoxConstraints(minWidth: tableWidth, maxWidth: tableWidth),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildTableHeader(),
                Expanded(
                  child: ListView.separated(
                    controller: _scrollController,
                    physics: const BouncingScrollPhysics(),
                    padding: EdgeInsets.zero,
                    itemCount: controller.items.length + (controller.isLoadingMore.value ? 1 : 0),
                    separatorBuilder: (_, _) => Divider(height: 1, color: Colors.grey.shade100),
                    itemBuilder: (ctx, idx) {
                      if (idx == controller.items.length) {
                        return const Center(
                          child: Padding(padding: EdgeInsets.all(12), child: CircularProgressIndicator()),
                        );
                      }
                      return _buildDesktopTableRow(controller.items[idx]);
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildTableHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: _tableHeaderBg,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(9)),
      ),
      child: Row(
        children: [
          _tableCell('Institution', flex: 3, isHeader: true),
          _tableCell('Contact Person', flex: 2, isHeader: true),
          _tableCell('Date', flex: 1, isHeader: true),
          if (controller.selectedTab.value == 'pending') _tableCell('Actions', width: 140, isHeader: true, align: Alignment.center),
          if (controller.selectedTab.value != 'pending') _tableCell('Details', width: 80, isHeader: true, align: Alignment.center),
        ],
      ),
    );
  }

  Widget _buildDesktopTableRow(SchoolRegistrationModel reg) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(color: const Color(0xFFF4F7FC), borderRadius: BorderRadius.circular(8)),
                  child: (reg.logo != null)
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.network(reg.logo!, fit: BoxFit.cover),
                        )
                      : Icon(Remix.building_line, color: _primarySoft, size: 18),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        reg.schoolName ?? 'Unknown',
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.black87),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${reg.domain} | NPSN: ${reg.institutionCode}',
                        style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  reg.contactPersonName ?? '-',
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Colors.black87),
                ),
                Text(reg.contactEmail ?? '-', style: TextStyle(fontSize: 11, color: Colors.grey.shade500)),
              ],
            ),
          ),
          Expanded(
            flex: 1,
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                AppHelper.dateFormat(timestamp: reg.createdAt, format: 'dd MMM yyyy'),
                style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
              ),
            ),
          ),

          if (controller.selectedTab.value == 'pending')
            SizedBox(
              width: 140,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _actionButton(icon: Remix.check_line, color: _successSoft, onTap: () => _confirmApprove(reg)),
                  const SizedBox(width: 8),
                  _actionButton(icon: Remix.close_line, color: _dangerSoft, onTap: () => _showDeclineDialog(reg)),
                  const SizedBox(width: 8),
                  _actionButton(icon: Remix.eye_line, color: Colors.grey.shade600, onTap: () => _showDetailsDialog(reg)),
                ],
              ),
            )
          else
            SizedBox(
              width: 80,
              child: Center(
                child: _actionButton(icon: Remix.eye_line, color: Colors.grey.shade600, onTap: () => _showDetailsDialog(reg)),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildMobileListItem(SchoolRegistrationModel reg) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(color: const Color(0xFFF4F7FC), borderRadius: BorderRadius.circular(8)),
                child: (reg.logo != null)
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.network(reg.logo!, fit: BoxFit.cover),
                      )
                    : Icon(Remix.building_line, color: _primarySoft, size: 18),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      reg.schoolName ?? 'Unknown',
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.black87),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      reg.domain ?? '-',
                      style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              _actionButton(icon: Remix.eye_line, color: Colors.grey.shade600, onTap: () => _showDetailsDialog(reg)),
            ],
          ),
          const SizedBox(height: 12),
          Text('PIC: ${reg.contactPersonName} (${reg.contactPhone})', style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
          const SizedBox(height: 12),

          if (controller.selectedTab.value == 'pending')
            Row(
              children: [
                Expanded(
                  child: DynamicButton(
                    onTap: () => _confirmApprove(reg),
                    backgroundColor: _successSoft,
                    minimumSize: const Size(0, 35),
                    borderRadius: BorderRadius.circular(6),
                    builder: (_) => const Text('Approve', style: TextStyle(color: Colors.white, fontSize: 12)),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: DynamicButton(
                    onTap: () => _showDeclineDialog(reg),
                    backgroundColor: _dangerSoft.withOpacity(0.1),
                    strokeColor: _dangerSoft,
                    minimumSize: const Size(0, 35),
                    borderRadius: BorderRadius.circular(6),
                    builder: (_) => Text('Decline', style: TextStyle(color: _dangerSoft, fontSize: 12)),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _actionButton({required IconData icon, required Color color, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Icon(icon, size: 16, color: color),
      ),
    );
  }

  Widget _tableCell(String text, {int? flex, double? width, bool isHeader = false, Alignment align = Alignment.centerLeft}) {
    final textWidget = Align(
      alignment: align,
      child: Text(
        text,
        style: TextStyle(fontSize: 12, fontWeight: isHeader ? FontWeight.w500 : FontWeight.normal, color: isHeader ? Colors.grey.shade600 : Colors.black87),
      ),
    );
    if (width != null) return SizedBox(width: width, child: textWidget);
    return Expanded(flex: flex ?? 1, child: textWidget);
  }

  void _confirmApprove(SchoolRegistrationModel reg) {
    NotificationWidget(title: 'Approve Registration', description: 'This will officially create the school instance and activate their system. Proceed?').deleteAlert(context: context, onConfirm: () async => await controller.approveRegistration(reg));
  }

  void _showDeclineDialog(SchoolRegistrationModel reg) {
    _reasonCtrl.clear();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Decline Registration', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Please provide a reason for declining:', style: TextStyle(fontSize: 12)),
            const SizedBox(height: 10),
            TextField(
              controller: _reasonCtrl,
              maxLines: 3,
              style: const TextStyle(fontSize: 13),
              decoration: InputDecoration(
                hintText: 'E.g. Invalid document...',
                filled: true,
                fillColor: const Color(0xFFF9FAFB),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
          ),
          DynamicButton(
            onTap: () {
              if (_reasonCtrl.text.trim().isEmpty) {
                NotificationWidget(title: 'Required', description: 'Reason cannot be empty.').error(context);
                return;
              }
              Navigator.pop(ctx);
              controller.declineRegistration(reg, _reasonCtrl.text.trim());
            },
            backgroundColor: _dangerSoft,
            borderRadius: BorderRadius.circular(8),
            minimumSize: const Size(0, 35),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            builder: (_) => const Text('Submit Decline', style: TextStyle(color: Colors.white, fontSize: 12)),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // FUTURISTIC MODAL DETAILS
  // ==========================================
  void _showDetailsDialog(SchoolRegistrationModel reg) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        insetPadding: const EdgeInsets.all(20),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header Dialog
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Registration Details',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(ctx),
                      icon: Icon(Remix.close_circle_fill, color: Colors.grey.shade300, size: 24),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Content Scrollable
                Flexible(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Identitas Utama
                        Row(
                          children: [
                            Container(
                              width: 50,
                              height: 50,
                              decoration: BoxDecoration(
                                color: const Color(0xFFF9FAFB),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: Colors.grey.shade200),
                              ),
                              child: (reg.logo != null)
                                  ? ClipRRect(
                                      borderRadius: BorderRadius.circular(10),
                                      child: Image.network(reg.logo!, fit: BoxFit.cover),
                                    )
                                  : Icon(Remix.building_line, color: _primarySoft, size: 24),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    reg.schoolName ?? 'Unknown School',
                                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.black87),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    reg.domain ?? 'No Subdomain',
                                    style: TextStyle(fontSize: 13, color: Colors.grey.shade500, fontWeight: FontWeight.w500),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),

                        _softDivider(),

                        // School Information
                        _sectionTitle('School Information'),
                        _detailRowFuturistic('Institution ID', reg.institutionCode, Remix.ri_id_card_line),
                        _detailRowFuturistic('Full Address', reg.address, Remix.map_pin_line),

                        _softDivider(),

                        // Contact Person
                        _sectionTitle('Contact Person'),
                        _detailRowFuturistic('PIC Name', reg.contactPersonName, Remix.user_smile_line),
                        _detailRowFuturistic('Phone & WhatsApp', '${reg.contactPhone ?? '-'} / ${reg.whatsappNumber ?? '-'}', Remix.phone_line),
                        _detailRowFuturistic('Email Address', reg.contactEmail, Remix.mail_send_line),

                        _softDivider(),

                        // Technical & Extras
                        _sectionTitle('Technical & Additional Info'),
                        _detailRowFuturistic('Superadmin Email', reg.adminEmail, Remix.user_star_line),
                        _detailRowFuturistic('Applicant Message', reg.applicantMessage?.isEmpty ?? true ? 'No message attached.' : reg.applicantMessage, Remix.message_3_line),

                        if (reg.supportingDocument != null) ...[
                          const SizedBox(height: 12),
                          InkWell(
                            onTap: () => launchUrlString(reg.supportingDocument!),
                            borderRadius: BorderRadius.circular(8),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                              decoration: BoxDecoration(
                                color: _primarySoft.withOpacity(0.05),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: _primarySoft.withOpacity(0.3)),
                              ),
                              child: Row(
                                children: [
                                  Icon(Remix.file_download_line, color: _primarySoft, size: 18),
                                  const SizedBox(width: 12),
                                  Text(
                                    'View Supporting Document',
                                    style: TextStyle(color: _primarySoft, fontSize: 13, fontWeight: FontWeight.w600),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Komponen Divider Futuristik
  Widget _softDivider() {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 16),
      height: 1,
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(1),
      ),
    );
  }

  // Komponen Judul Seksi
  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Colors.grey.shade400, letterSpacing: 1.2),
      ),
    );
  }

  // Komponen Baris Detail Futuristik
  Widget _detailRowFuturistic(String label, String? value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFFF9FAFB),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 16, color: Colors.grey.shade500),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(fontSize: 11, color: Colors.grey.shade500, fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 2),
                Text(
                  value ?? '-',
                  style: const TextStyle(fontSize: 13, color: Colors.black87, fontWeight: FontWeight.w600, height: 1.4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
