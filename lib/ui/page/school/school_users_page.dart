import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:eva_icons_flutter/eva_icons_flutter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:remixicon_updated/remixicon_updated.dart';
import 'package:teraschool/controller/school/school_users_controller.dart';
import 'package:teraschool/helper/capitalize.dart';
import 'package:teraschool/model/model.dart';
import 'package:teraschool/model/school/school_model.dart';
import 'package:teraschool/reference/reference.dart';
import 'package:teraschool/routes/go_routes_config.dart';
import 'package:teraschool/ui/page/school/school_user_form_page.dart';
import 'package:teraschool/utility/app_decoration.dart';
import 'package:teraschool/widget/dynamic_button.dart';
import 'package:teraschool/widget/widget.dart';

class SchoolUsersPage extends StatefulWidget {
  final SchoolModel school;
  const SchoolUsersPage({super.key, required this.school});

  @override
  State<SchoolUsersPage> createState() => _SchoolUsersPageState();
}

class _SchoolUsersPageState extends State<SchoolUsersPage> {
  late SchoolUsersController controller;
  final _searchCtrl = TextEditingController();
  final _scrollController = ScrollController();
  final dbRefs = Get.find<FirestoreReferences>();

  // Pastel Color Palette (Meniru SchoolListPage)
  final Color _bgScaffold = const Color(0xFFF8F9FA);
  final Color _primarySoft = const Color(0xFF5B8DEF);
  final Color _dangerSoft = const Color(0xFFE56A63);
  final Color _successSoft = const Color(0xFF23C16B);
  final Color _tableHeaderBg = const Color(0xFFF1F4F8);

  // Role List
  final List<String> _roles = ['all', 'student', 'teacher', 'parent', 'staff'];

  @override
  void initState() {
    super.initState();
    controller = Get.put(
      SchoolUsersController(context: context, school: widget.school),
      tag: widget.school.id,
    );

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
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isMobile = MediaQuery.of(context).size.width < 800;

    return Obx(
      () => Scaffold(
        backgroundColor: _bgScaffold,
        appBar: AppBar(
          backgroundColor: _bgScaffold,
          elevation: 0,
          centerTitle: true,
          leading: IconButton(
            icon: const Icon(Remix.arrow_left_line, color: Colors.black87, size: 20),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text(
            '${widget.school.name}',
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Colors.black87),
          ),
          actions: [
            IconButton(
              icon: Icon(EvaIcons.pieChart, color: _primarySoft, size: 20),
              tooltip: 'User Statistics',
              onPressed: _showCompactColorfulStats,
            ),
            const SizedBox(width: 8),
          ],
        ),
        body: Center(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 1200),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: isMobile ? _buildMobileHeader() : _buildDesktopHeader(),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: controller.firstLoading.value
                      ? const LoadingAnimationWidget()
                      : controller.items.isEmpty
                      ? Center(
                          child: Text('No users found', style: TextStyle(fontSize: 13, color: Colors.grey.shade400)),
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
        ),
      ),
    );
  }

  // ==========================================
  // HEADER BUILDERS (COMPACT)
  // ==========================================

  Widget _buildDesktopHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Users Management',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Colors.black87),
            ),
            const SizedBox(height: 2),
            Text('Manage roles and access', style: TextStyle(fontSize: 12, color: Colors.grey.shade500)),
          ],
        ),
        Row(
          children: [
            _buildSearchField(width: 220),
            const SizedBox(width: 10),
            _buildRoleFilterButton(),
            const SizedBox(width: 10),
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
        const SizedBox(width: 8),
        _buildRoleFilterButton(iconOnly: true),
        const SizedBox(width: 8),
        _buildAddButton(iconOnly: true),
      ],
    );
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
          hintText: 'Search user...',
          prefixIcon: Icon(Remix.search_line, color: Colors.grey.shade400, size: 16),
          borderRadius: 8,
          bgColor: Colors.white,
        ).copyWith(isDense: true),
      ),
    );
  }

  Widget _buildRoleFilterButton({bool iconOnly = false}) {
    final bool hasFilter = controller.roleFilter.value != 'all';

    return Container(
      height: 40,
      decoration: BoxDecoration(
        color: hasFilter ? _primarySoft.withOpacity(0.1) : Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: hasFilter ? _primarySoft.withOpacity(0.5) : Colors.grey.shade200),
      ),
      child: InkWell(
        onTap: _showRoleFilterBottomSheet,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(hasFilter ? Remix.filter_3_fill : Remix.filter_3_line, size: 16, color: hasFilter ? _primarySoft : Colors.grey.shade600),
              if (!iconOnly && hasFilter) ...[
                const SizedBox(width: 8),
                Text(
                  tr(controller.roleFilter.value).toTitleCase(),
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: _primarySoft),
                ),
              ] else if (!iconOnly && !hasFilter) ...[
                const SizedBox(width: 8),
                Text(
                  'Role',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Colors.grey.shade600),
                ),
              ],
            ],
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
          await pushGlobalScreen(widget: SchoolUserFormPage(school: widget.school));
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
                const Text(
                  'New User',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Colors.white),
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  // ==========================================
  // VIEW BUILDERS
  // ==========================================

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
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: _tableHeaderBg,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(9)),
      ),
      child: Row(
        children: [
          _tableCell('User Info', flex: 4, isHeader: true),
          _tableCell('Role', flex: 2, isHeader: true),
          _tableCell('Status', flex: 1, isHeader: true),
          _tableCell('', width: 50, isHeader: true, align: Alignment.center),
        ],
      ),
    );
  }

  Widget _buildMobileListItem(UserModel user) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _buildUserImage(user.image),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user.name ?? 'Unknown',
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.black87),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      user.email ?? '-',
                      style: TextStyle(fontSize: 9, color: Colors.grey.shade500),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              _buildActionPopupMenu(user),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildStatusBadge(UserModel.userStatusString(user.status)?.toTitleCase()),
              Text(
                tr(user.role ?? '').toTitleCase(),
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: _primarySoft),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDesktopTableRow(UserModel user) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Expanded(
            flex: 4,
            child: Row(
              children: [
                _buildUserImage(user.image),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        user.name ?? 'Unknown',
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.black87),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        user.email ?? '-',
                        style: TextStyle(fontSize: 10, color: Colors.grey.shade500),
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
            child: Text(
              tr(user.role ?? '').toTitleCase(),
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: _primarySoft),
            ),
          ),
          Expanded(
            flex: 1,
            child: Align(alignment: Alignment.centerLeft, child: _buildStatusBadge(UserModel.userStatusString(user.status)?.toTitleCase())),
          ),
          SizedBox(
            width: 50,
            child: Center(child: _buildActionPopupMenu(user)),
          ),
        ],
      ),
    );
  }

  Widget _buildActionPopupMenu(UserModel user) {
    return PopupMenuButton<int>(
      icon: Icon(Remix.more_2_fill, color: Colors.grey.shade500, size: 18),
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 4,
      shadowColor: Colors.black.withOpacity(0.05),
      offset: const Offset(0, 35),
      onSelected: (val) async {
        if (val == 1) {
          await pushGlobalScreen(
            widget: SchoolUserFormPage(user: user, school: widget.school),
          );
          controller.refreshData();
        } else if (val == 2) {
          NotificationWidget(title: 'Delete User', description: 'Are you sure want to delete this user?').deleteAlert(
            context: context,
            onConfirm: () {
              // Delete logic
            },
          );
        }
      },
      itemBuilder: (context) => [
        PopupMenuItem(
          value: 1,
          height: 35,
          child: Row(
            children: [
              Icon(Remix.edit_line, color: Colors.grey.shade700, size: 16),
              const SizedBox(width: 10),
              const Text('Edit User', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
            ],
          ),
        ),
        PopupMenuDivider(color: Colors.grey.shade100, height: 1),
        PopupMenuItem(
          value: 2,
          height: 35,
          child: Row(
            children: [
              Icon(Remix.delete_bin_line, color: _dangerSoft, size: 16),
              const SizedBox(width: 10),
              Text(
                'Delete',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: _dangerSoft),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ==========================================
  // COMPACT & COLORFUL STATS MODAL
  // ==========================================

  void _showCompactColorfulStats() {
    // Config colors & icons untuk Grid
    final Map<String, dynamic> roleConfig = {
      'student': {'color': const Color(0xFF10B981), 'icon': Remix.contacts_book_2_fill}, // Teal/Emerald
      'teacher': {'color': Colors.amber, 'icon': Remix.presentation_fill},
      'parent': {'color': Colors.pinkAccent, 'icon': Remix.parent_fill},
      'staff': {'color': Colors.blueAccent, 'icon': Remix.admin_fill},
    };

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.5,
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(10)),
              ),
            ),
            const Text(
              'User Statistics',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Colors.black87),
            ),
            const SizedBox(height: 4),
            Text('Overview of roles in this school', style: TextStyle(fontSize: 12, color: Colors.grey.shade500)),
            const SizedBox(height: 20),
            Expanded(
              child: FutureBuilder<QuerySnapshot>(
                future: dbRefs.userRef.where('schoolId', isEqualTo: widget.school.id).get(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) return Center(child: CircularProgressIndicator(color: _primarySoft));

                  Map<String, int> data = {};
                  for (var doc in snapshot.data!.docs) {
                    String r = doc.get('role') ?? 'unknown';
                    data[r] = (data[r] ?? 0) + 1;
                  }

                  return GridView.builder(
                    physics: const BouncingScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2, // 2 Kolom
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 2.3, // Rasio lebar/pendek (Kompak)
                    ),
                    itemCount: roleConfig.length,
                    itemBuilder: (context, index) {
                      String role = roleConfig.keys.elementAt(index);
                      Color c = roleConfig[role]['color'];
                      IconData icon = roleConfig[role]['icon'];
                      int count = data[role] ?? 0;

                      return Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: c.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: c.withOpacity(0.15)),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(color: c.withOpacity(0.2), shape: BoxShape.circle),
                              child: Icon(icon, color: c, size: 14), // Ikon diperkecil
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    '$count',
                                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: c),
                                  ),
                                  Text(
                                    tr(role).toTitleCase(),
                                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: c.withOpacity(0.8)),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showRoleFilterBottomSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Center(
              child: Container(
                margin: const EdgeInsets.symmetric(vertical: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(10)),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Filter by Role', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                  TextButton(
                    onPressed: () {
                      controller.setRoleFilter('all');
                      Navigator.pop(context);
                    },
                    child: Text(
                      'Reset',
                      style: TextStyle(color: _dangerSoft, fontSize: 13, fontWeight: FontWeight.w500),
                    ),
                  ),
                ],
              ),
            ),
            Divider(color: Colors.grey.shade100, height: 1),
            ..._roles.map((r) {
              bool isSelected = controller.roleFilter.value == r;
              return ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 24),
                title: Text(
                  tr(r).toTitleCase(),
                  style: TextStyle(fontSize: 13, fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500, color: isSelected ? _primarySoft : Colors.black87),
                ),
                trailing: isSelected ? Icon(Remix.check_line, color: _primarySoft, size: 18) : null,
                onTap: () {
                  controller.setRoleFilter(r);
                  Navigator.pop(context);
                },
              );
            }),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // HELPERS
  // ==========================================

  Widget _buildUserImage(String? imageUrl) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(color: const Color(0xFFF4F7FC), borderRadius: BorderRadius.circular(8)),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: (imageUrl != null && imageUrl.isNotEmpty) ? ImageNetworkWidget(imageUrl: imageUrl) : Icon(Remix.user_3_line, color: _primarySoft, size: 18),
      ),
    );
  }

  Widget _buildStatusBadge(String? status) {
    bool active = status == 'active';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: active ? const Color(0xFFE8FAF0) : Colors.orange.shade50,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(active ? Remix.checkbox_circle_fill : Remix.error_warning_fill, size: 12, color: active ? _successSoft : Colors.orange),
          const SizedBox(width: 4),
          Text(
            status?.toTitleCase() ?? 'Unknown',
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: active ? _successSoft : Colors.orange),
          ),
        ],
      ),
    );
  }

  Widget _tableCell(String text, {int? flex, double? width, bool isHeader = false, Alignment align = Alignment.centerLeft}) {
    final textWidget = Align(
      alignment: align,
      child: Text(
        text,
        style: TextStyle(fontSize: 12, fontWeight: isHeader ? FontWeight.w500 : FontWeight.normal, color: isHeader ? Colors.grey.shade500 : Colors.black87),
      ),
    );
    if (width != null) return SizedBox(width: width, child: textWidget);
    return Expanded(flex: flex ?? 1, child: textWidget);
  }
}
