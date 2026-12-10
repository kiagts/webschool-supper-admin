// user_list_page.dart
import 'dart:ui';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:remixicon_updated/remixicon_updated.dart';
import 'package:teraschool/model/model.dart';
import 'package:teraschool/reference/cloud_function_reference.dart';
import 'package:teraschool/routes/go_routes_config.dart';
import 'package:teraschool/widget/app_snackbar.dart';
import 'package:teraschool/widget/institution_filter_bottom_sheet.dart';
import 'package:teraschool/widget/loading_animation_widget.dart';

import '../controllers/user_list_controller.dart';
import 'user_profile_page.dart';

class UserListPage extends StatefulWidget {
  const UserListPage({super.key});

  @override
  State<UserListPage> createState() => _UserListPageState();
}

class _UserListPageState extends State<UserListPage> {
  late final UserListController controller;
  final TextEditingController _searchCtrl = TextEditingController();
  final DateFormat _dateFmt = DateFormat('dd MMM yyyy');
  final DateFormat _dateTimeFmt = DateFormat('dd MMM yyyy, HH:mm');

  String? _selectedAgencyName;
  String? _selectedSchoolName;

  static const Color _bgScaffold = Color(0xFFF6F8FC);
  static const Color _surface = Colors.white;
  static const Color _surfaceSoft = Color(0xFFF3F5FA);
  static const Color _hairline = Color(0xFFF1F5F9);
  static const Color _inkPrimary = Color(0xFF1E293B);
  static const Color _inkMuted = Color(0xFF64748B);
  static const Color _inkSubtle = Color(0xFF94A3B8);

  static const Color _indigo = Color(0xFF4F46E5);
  static const Color _emerald = Color(0xFF10B981);
  static const Color _amber = Color(0xFFF59E0B);
  static const Color _purple = Color(0xFF8B5CF6);
  static const Color _cyan = Color(0xFF06B6D4);
  static const Color _rose = Color(0xFFEF4444);

  @override
  void initState() {
    super.initState();
    controller = Get.put(UserListController(context: context));
    _searchCtrl.addListener(() => controller.search(_searchCtrl.text));
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    Get.delete<UserListController>();
    super.dispose();
  }

  BoxDecoration _softCard({double radius = 14}) => BoxDecoration(
    color: _surface,
    borderRadius: BorderRadius.circular(radius),
    boxShadow: [BoxShadow(color: const Color(0xFF0F172A).withValues(alpha: 0.032), blurRadius: 16, offset: const Offset(0, 4))],
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgScaffold,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isMobile = constraints.maxWidth < 860;
          final isTablet = constraints.maxWidth >= 860 && constraints.maxWidth < 1180;

          return Obx(
            () => RefreshIndicator(
              onRefresh: controller.refreshData,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.symmetric(horizontal: isMobile ? 14 : 22, vertical: 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(isMobile),
                    const SizedBox(height: 14),
                    _buildKpiRibbon(isMobile, isTablet),
                    const SizedBox(height: 14),
                    _buildTableCard(isMobile),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeader(bool isMobile) {
    final title = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(color: _indigo.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(9)),
              child: const Icon(Remix.group_line, size: 16, color: _indigo),
            ),
            const SizedBox(width: 10),
            const Text(
              'User Management',
              style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.w600, color: _inkPrimary, letterSpacing: -0.2),
            ),
          ],
        ),
        const SizedBox(height: 3),
        const Text('Kelola akun pengguna lintas sekolah, tier langganan, dan broadcast notifikasi', style: TextStyle(fontSize: 11.5, color: _inkMuted)),
      ],
    );

    final hasInstFilter = controller.selectedAgencyId.value != null || controller.selectedSchoolId.value != null;
    String instLabel = 'Filter Sekolah / Agency';
    if (controller.selectedSchoolId.value != null) {
      instLabel = _selectedSchoolName ?? controller.schools[controller.selectedSchoolId.value]?.name ?? 'Sekolah Dipilih';
    } else if (controller.selectedAgencyId.value != null) {
      instLabel = _selectedAgencyName ?? controller.agencies[controller.selectedAgencyId.value]?.name ?? 'Agency Dipilih';
    }

    final actions = Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        _actionBtn(icon: Remix.building_2_line, label: instLabel, isActive: hasInstFilter, onTap: _openInstitutionBottomSheet),
        _actionBtn(
          icon: Remix.refresh_line,
          label: controller.isResyncing.value ? 'Syncing...' : 'Resync',
          onTap: controller.isResyncing.value ? () {} : controller.resynchronizeData,
        ),
        _actionBtn(icon: Remix.broadcast_line, label: 'Broadcast', isPrimary: true, onTap: () => _showBroadcastDialog(context)),
      ],
    );

    if (isMobile) return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [title, const SizedBox(height: 10), actions]);
    return Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [title, actions]);
  }

  Widget _actionBtn({required IconData icon, required String label, required VoidCallback onTap, bool isPrimary = false, bool isActive = false}) {
    final bg = isPrimary ? _indigo : (isActive ? _indigo.withValues(alpha: 0.09) : _surface);
    final fg = isPrimary ? Colors.white : (isActive ? _indigo : _inkPrimary);
    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(9),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(9),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8.5),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 14, color: fg),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: fg),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildKpiRibbon(bool isMobile, bool isTablet) {
    final nf = NumberFormat('#,###', 'id_ID');
    final cards = [
      _kpiCard('Total Users', nf.format(controller.totalUsers.value), '${controller.activeRatePercent.toStringAsFixed(1)}% aktif', Remix.group_line, _indigo),
      _kpiCard('Active Users', nf.format(controller.totalActive.value), '${nf.format(controller.totalInactive)} nonaktif', Remix.checkbox_circle_line, _emerald),
      _kpiCard('Premium Tier', nf.format(controller.totalPremium.value), 'Pengguna berlangganan', Remix.vip_crown_2_line, _purple),
      _kpiCard('Students & Teachers', '${nf.format(controller.totalStudents.value)} / ${nf.format(controller.totalTeachers.value)}', 'Staff: ${nf.format(controller.totalStaff.value)} • Parent: ${nf.format(controller.totalParents.value)}', Remix.graduation_cap_line, _cyan),
    ];

    if (isMobile || isTablet) {
      return Wrap(
        spacing: 10,
        runSpacing: 10,
        children: cards.map((c) => SizedBox(width: isMobile ? 168 : 220, child: c)).toList(),
      );
    }
    return Row(
      children: [
        for (int i = 0; i < cards.length; i++) ...[Expanded(child: cards[i]), if (i < cards.length - 1) const SizedBox(width: 12)],
      ],
    );
  }

  Widget _kpiCard(String label, String value, String sub, IconData icon, Color accent) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: _softCard(radius: 13),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: _inkMuted),
                ),
              ),
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(color: accent.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
                child: Icon(icon, size: 14, color: accent),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 17.5, fontWeight: FontWeight.w600, color: _inkPrimary, fontFeatures: [FontFeature.tabularFigures()]),
          ),
          const SizedBox(height: 2),
          Text(
            sub,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 10.5, color: _inkSubtle),
          ),
        ],
      ),
    );
  }

  Widget _buildTableCard(bool isMobile) {
    return Container(
      decoration: _softCard(),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(14),
            child: _buildToolbar(isMobile),
          ),
          const Divider(height: 1, color: _hairline),

          if (controller.isLoadingPage.value)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 56),
              child: Center(child: LoadingAnimationWidget()),
            )
          else if (controller.items.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 52),
              child: Column(
                children: [
                  Icon(Remix.group_line, size: 38, color: _inkSubtle),
                  SizedBox(height: 8),
                  Text('Tidak ada user ditemukan', style: TextStyle(color: _inkMuted, fontSize: 12.5)),
                ],
              ),
            )
          else if (isMobile)
            ListView.separated(
              padding: EdgeInsets.zero,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: controller.items.length,
              separatorBuilder: (_, _) => const Divider(height: 1, color: _hairline),
              itemBuilder: (_, i) => _buildMobileRow(controller.items[i]),
            )
          else
            LayoutBuilder(
              builder: (_, c) {
                final width = c.maxWidth > 1140 ? c.maxWidth : 1140.0;
                return SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: SizedBox(
                    width: width,
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                          color: _surfaceSoft.withValues(alpha: 0.75),
                          child: const Row(
                            children: [
                              Expanded(
                                flex: 3,
                                child: Text(
                                  'USER',
                                  style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600, color: _inkMuted, letterSpacing: 0.5),
                                ),
                              ),
                              Expanded(
                                flex: 2,
                                child: Text(
                                  'SEKOLAH / AGENCY',
                                  style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600, color: _inkMuted, letterSpacing: 0.5),
                                ),
                              ),
                              Expanded(
                                flex: 2,
                                child: Text(
                                  'ROLE, TIER & EXPIRED',
                                  style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600, color: _inkMuted, letterSpacing: 0.5),
                                ),
                              ),
                              Expanded(
                                flex: 2,
                                child: Text(
                                  'DIBUAT & AKTIVITAS',
                                  style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600, color: _inkMuted, letterSpacing: 0.5),
                                ),
                              ),
                              Expanded(
                                flex: 1,
                                child: Text(
                                  'STATUS',
                                  style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600, color: _inkMuted, letterSpacing: 0.5),
                                ),
                              ),
                              SizedBox(
                                width: 104,
                                child: Text(
                                  'AKSI',
                                  textAlign: TextAlign.right,
                                  style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600, color: _inkMuted, letterSpacing: 0.5),
                                ),
                              ),
                            ],
                          ),
                        ),
                        ListView.separated(
                          padding: EdgeInsets.zero,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: controller.items.length,
                          separatorBuilder: (_, _) => const Divider(height: 1, color: _hairline),
                          itemBuilder: (_, i) => _buildDesktopRow(controller.items[i], i),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),

          _buildPaginationBar(),
        ],
      ),
    );
  }

  Widget _buildToolbar(bool isMobile) {
    final searchField = SizedBox(
      width: isMobile ? double.infinity : 260,
      height: 36,
      child: TextField(
        controller: _searchCtrl,
        style: const TextStyle(fontSize: 12.5, color: _inkPrimary),
        decoration: InputDecoration(
          hintText: 'Cari nama atau email user...',
          hintStyle: const TextStyle(fontSize: 12, color: _inkSubtle),
          prefixIcon: const Icon(Remix.search_line, size: 15, color: _inkSubtle),
          filled: true,
          fillColor: _surfaceSoft,
          contentPadding: const EdgeInsets.symmetric(horizontal: 10),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(9), borderSide: BorderSide.none),
        ),
      ),
    );

    final pills = SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _tierPill('Semua Tier', null),
          _tierPill('Free', 'free'),
          _tierPill('Premium', 'premium'),
          if (controller.selectedAgencyId.value != null || controller.selectedSchoolId.value != null || controller.selectedTier.value != null)
            TextButton.icon(
              onPressed: () {
                _searchCtrl.clear();
                setState(() {
                  _selectedAgencyName = null;
                  _selectedSchoolName = null;
                });
                controller.selectedTier.value = null;
                controller.applyInstitutionFilter(agencyId: null, schoolId: null);
              },
              icon: const Icon(Remix.close_line, size: 13, color: _rose),
              label: const Text(
                'Reset',
                style: TextStyle(fontSize: 11.5, color: _rose, fontWeight: FontWeight.w500),
              ),
            ),
        ],
      ),
    );

    if (isMobile) return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [searchField, const SizedBox(height: 10), pills]);
    return Row(
      children: [
        searchField,
        const SizedBox(width: 12),
        Expanded(child: pills),
      ],
    );
  }

  Widget _tierPill(String label, String? tier) {
    final active = controller.selectedTier.value == tier;
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: InkWell(
        onTap: () => controller.setTierFilter(tier),
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6.5),
          decoration: BoxDecoration(color: active ? _indigo.withValues(alpha: 0.1) : _surfaceSoft, borderRadius: BorderRadius.circular(8)),
          child: Text(
            label,
            style: TextStyle(fontSize: 11.5, fontWeight: active ? FontWeight.w600 : FontWeight.w400, color: active ? _indigo : _inkMuted),
          ),
        ),
      ),
    );
  }

  Widget _buildExpirySubtitle(UserModel user) {
    final Timestamp? endTs = user.subscriptionEndDate;
    if (endTs == null) {
      return const Text('Exp: -', style: TextStyle(fontSize: 10.5, color: _inkSubtle));
    }
    final endDate = endTs.toDate();
    final daysLeft = endDate.difference(DateTime.now()).inDays;
    final Color color = daysLeft < 0 ? _rose : (daysLeft <= 7 ? _amber : _emerald);
    final String suffix = daysLeft < 0 ? ' (Lewat ${daysLeft.abs()}h)' : (daysLeft <= 7 ? ' (${daysLeft}h lagi)' : '');
    return Text(
      'Exp: ${_dateFmt.format(endDate)}$suffix',
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontSize: 10.5,
        fontWeight: FontWeight.w500,
        color: color,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    );
  }

  Widget _buildDesktopRow(UserModel user, int index) {
    final isActive = user.status == UserStatus.active;
    final createdStr = user.createdAt != null ? _dateFmt.format(user.createdAt!.toDate()) : '-';
    final lastActStr = user.lastActivity != null ? _dateTimeFmt.format(user.lastActivity!.toDate()) : '-';

    return InkWell(
      onTap: () => pushGlobalScreen(
        widget: UserProfilePage(user: user, agencyName: controller.agencyNameFor(user), schoolName: controller.schoolNameFor(user)),
      ),
      hoverColor: _indigo.withValues(alpha: 0.025),
      child: Container(
        color: index.isOdd ? _surfaceSoft.withValues(alpha: 0.35) : Colors.transparent,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
        child: Row(
          children: [
            Expanded(
              flex: 3,
              child: Padding(
                padding: const EdgeInsets.only(right: 10),
                child: Row(
                  children: [
                    _userAvatar(user.image, user.name),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user.name ?? 'Unknown',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500, color: _inkPrimary),
                          ),
                          Text(
                            user.email ?? user.phone ?? '-',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 11, color: _inkMuted),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.only(right: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      controller.schoolNameFor(user),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: _inkPrimary),
                    ),
                    Text(
                      controller.agencyNameFor(user),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 10.5, color: _inkSubtle),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.only(right: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            (user.role ?? 'User').capitalizeFirst ?? 'User',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 12, color: _inkPrimary),
                          ),
                        ),
                        const SizedBox(width: 6),
                        _tierBadge(user.subscriptionTier),
                      ],
                    ),
                    const SizedBox(height: 3),
                    _buildExpirySubtitle(user),
                  ],
                ),
              ),
            ),
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.only(right: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Remix.calendar_line, size: 11.5, color: _inkSubtle),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            'Dibuat: $createdStr',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 11, color: _inkPrimary, fontFeatures: [FontFeature.tabularFigures()]),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        const Icon(Remix.time_line, size: 11.5, color: _inkSubtle),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            'Aktif: $lastActStr',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 10.5, color: _inkMuted, fontFeatures: [FontFeature.tabularFigures()]),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              flex: 1,
              child: Align(alignment: Alignment.centerLeft, child: _statusBadge(isActive)),
            ),
            SizedBox(
              width: 104,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  _rowAction(
                    Remix.user_settings_line,
                    _indigo,
                    'Profil',
                    () => pushGlobalScreen(
                      widget: UserProfilePage(user: user, agencyName: controller.agencyNameFor(user), schoolName: controller.schoolNameFor(user)),
                    ),
                  ),
                  const SizedBox(width: 6),
                  _rowAction(
                    isActive ? Remix.forbid_line : Remix.checkbox_circle_line,
                    isActive ? _rose : _emerald,
                    isActive ? 'Nonaktifkan' : 'Aktifkan',
                    () => _showStatusConfirmationDialog(user),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMobileRow(UserModel user) {
    final isActive = user.status == UserStatus.active;
    final createdStr = user.createdAt != null ? _dateFmt.format(user.createdAt!.toDate()) : '-';
    final lastActStr = user.lastActivity != null ? _dateTimeFmt.format(user.lastActivity!.toDate()) : '-';

    return InkWell(
      onTap: () => pushGlobalScreen(
        widget: UserProfilePage(user: user, agencyName: controller.agencyNameFor(user), schoolName: controller.schoolNameFor(user)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _userAvatar(user.image, user.name),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user.name ?? 'Unknown',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: _inkPrimary),
                  ),
                  Text(
                    user.email ?? user.phone ?? '-',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 11, color: _inkMuted),
                  ),
                  const SizedBox(height: 5),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      _statusBadge(isActive),
                      _tierBadge(user.subscriptionTier),
                      _buildExpirySubtitle(user),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Dibuat: $createdStr • Aktif: $lastActStr',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 10.5, color: _inkSubtle, fontFeatures: [FontFeature.tabularFigures()]),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            _rowAction(isActive ? Remix.forbid_line : Remix.checkbox_circle_line, isActive ? _rose : _emerald, 'Toggle', () => _showStatusConfirmationDialog(user)),
          ],
        ),
      ),
    );
  }

  Widget _rowAction(IconData icon, Color color, String tooltip, VoidCallback onTap) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: color.withValues(alpha: 0.09),
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Icon(icon, size: 15, color: color),
          ),
        ),
      ),
    );
  }

  Widget _userAvatar(String? url, String? name) {
    if (url != null && url.isNotEmpty) {
      return ClipOval(
        child: CachedNetworkImage(imageUrl: url, width: 34, height: 34, fit: BoxFit.cover, errorWidget: (_, _, _) => _avatarInitial(name)),
      );
    }
    return _avatarInitial(name);
  }

  Widget _avatarInitial(String? name) {
    final letter = (name != null && name.isNotEmpty) ? name[0].toUpperCase() : 'U';
    return CircleAvatar(
      radius: 17,
      backgroundColor: _indigo.withValues(alpha: 0.1),
      child: Text(
        letter,
        style: const TextStyle(color: _indigo, fontSize: 12, fontWeight: FontWeight.w600),
      ),
    );
  }

  Widget _tierBadge(String tier) {
    final isPrem = tier.toLowerCase() != 'free';
    final color = isPrem ? _purple : _inkMuted;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(6)),
      child: Text(
        tier.toUpperCase(),
        style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w600, color: color),
      ),
    );
  }

  Widget _statusBadge(bool active) {
    final color = active ? _emerald : _rose;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2.5),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(20)),
      child: Text(
        active ? 'ACTIVE' : 'INACTIVE',
        style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w600, color: color),
      ),
    );
  }

  Widget _buildPaginationBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: _hairline)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Halaman ${controller.currentPage.value} dari ${controller.totalPages.value}',
            style: const TextStyle(fontSize: 11.5, color: _inkMuted, fontFeatures: [FontFeature.tabularFigures()]),
          ),
          Row(
            children: [
              IconButton(onPressed: controller.currentPage.value > 1 ? () => controller.goToPage(controller.currentPage.value - 1) : null, icon: const Icon(Remix.arrow_left_s_line, size: 18), visualDensity: VisualDensity.compact),
              IconButton(onPressed: controller.currentPage.value < controller.totalPages.value ? () => controller.goToPage(controller.currentPage.value + 1) : null, icon: const Icon(Remix.arrow_right_s_line, size: 18), visualDensity: VisualDensity.compact),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _openInstitutionBottomSheet() async {
    final result = await InstitutionFilterBottomSheet.show(
      context,
      initialAgencyId: controller.selectedAgencyId.value,
      initialAgencyName: _selectedAgencyName,
      initialSchoolId: controller.selectedSchoolId.value,
      initialSchoolName: _selectedSchoolName,
    );
    if (result != null) {
      setState(() {
        _selectedAgencyName = result.agencyName;
        _selectedSchoolName = result.schoolName;
      });
      controller.applyInstitutionFilter(agencyId: result.agencyId, schoolId: result.schoolId);
    }
  }

  void _showStatusConfirmationDialog(UserModel user) {
    final isActive = user.status == UserStatus.active;
    final actionText = isActive ? 'Deactivate' : 'Activate';
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('$actionText User', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
        content: Text('Are you sure you want to ${actionText.toLowerCase()} ${user.name ?? 'this user'}?', style: const TextStyle(fontSize: 13, color: _inkMuted)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await controller.toggleUserStatus(user);
            },
            style: ElevatedButton.styleFrom(backgroundColor: isActive ? _rose : _emerald, foregroundColor: Colors.white, elevation: 0),
            child: Text(actionText),
          ),
        ],
      ),
    );
  }

  void _showBroadcastDialog(BuildContext context) {
    final titleCtrl = TextEditingController();
    final messageCtrl = TextEditingController();
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (ctx) {
        bool isSending = false;
        return StatefulBuilder(
          builder: (ctx, setModalState) => Dialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Container(
              width: 420,
              padding: const EdgeInsets.all(22),
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(color: _indigo.withValues(alpha: 0.1), shape: BoxShape.circle),
                          child: const Icon(Remix.broadcast_line, color: _indigo, size: 18),
                        ),
                        const SizedBox(width: 10),
                        const Text(
                          'Broadcast ke Semua User',
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: _inkPrimary),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: titleCtrl,
                      validator: (v) => (v == null || v.trim().isEmpty) ? 'Judul wajib diisi' : null,
                      decoration: InputDecoration(
                        labelText: 'Judul Notifikasi',
                        filled: true,
                        fillColor: _surfaceSoft,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: messageCtrl,
                      maxLines: 3,
                      validator: (v) => (v == null || v.trim().isEmpty) ? 'Pesan wajib diisi' : null,
                      decoration: InputDecoration(
                        labelText: 'Isi Pesan',
                        filled: true,
                        fillColor: _surfaceSoft,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(onPressed: isSending ? null : () => Navigator.pop(ctx), child: const Text('Batal')),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          onPressed: isSending
                              ? null
                              : () async {
                                  if (!formKey.currentState!.validate()) return;
                                  setModalState(() => isSending = true);
                                  try {
                                    await sendTopicNotification.call({
                                      'topic': 'all_users',
                                      'title': titleCtrl.text.trim(),
                                      'message': messageCtrl.text.trim(),
                                      'routes': '',
                                      'bigPictureUrl': '',
                                      'largeIconUrl': '',
                                    });
                                    if (ctx.mounted) Navigator.pop(ctx);
                                    if (context.mounted) AppSnackbar.success(context, 'Broadcast sent successfully to all users');
                                  } catch (e) {
                                    setModalState(() => isSending = false);
                                    if (context.mounted) AppSnackbar.error(context, 'Failed to send broadcast');
                                  }
                                },
                          style: ElevatedButton.styleFrom(backgroundColor: _indigo, foregroundColor: Colors.white, elevation: 0),
                          child: isSending ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) : const Text('Kirim Semua'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
