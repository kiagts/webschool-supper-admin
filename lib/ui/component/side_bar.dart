// side_bar.dart
import 'package:eva_icons_flutter/eva_icons_flutter.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';
import 'package:remixicon_updated/remixicon_updated.dart';
import 'package:teraschool/controller/navigation_controller.dart';
import 'package:teraschool/model/model.dart';
import 'package:teraschool/routes/url.dart';

import '../../controller/controllers.dart';

class SideBar extends StatefulWidget {
  final String fullPath;
  final Function() changeDrawer;
  const SideBar({super.key, required this.fullPath, required this.changeDrawer});

  @override
  State<SideBar> createState() => _SideBarState();
}

class _SideBarState extends State<SideBar> {
  final Rxn<UserModel> user = Get.find<UserController>().userData;
  final NavigationController navController = Get.find<NavigationController>();
  final Set<String> _expandedGroups = {};

  static const Color _accent = Color(0xFF4F46E5);
  static const Color _inkPrimary = Color(0xFF1E293B);
  static const Color _inkMuted = Color(0xFF64748B);
  static const Color _inkSubtle = Color(0xFF94A3B8);
  static const Color _surfaceHover = Color(0xFFF8FAFC);

  @override
  void initState() {
    super.initState();
    _syncExpandedGroupWithRoute(widget.fullPath);
  }

  @override
  void didUpdateWidget(covariant SideBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.fullPath != widget.fullPath) {
      _syncExpandedGroupWithRoute(widget.fullPath);
    }
  }

  void _syncExpandedGroupWithRoute(String path) {
    if (path == Url.questionBank) _expandedGroups.add('academic');
    if (path == Url.competitions || path == Url.courses || path == Url.ebooks) {
      _expandedGroups.add('public_content');
    }
    if (path == Url.generalSettings || path == Url.paymentGatewaySettings) {
      _expandedGroups.add('system');
    }
    if (path == Url.homePageSettings ||
        path == Url.featurePageSettings ||
        path == Url.aboutPageSettings ||
        path == Url.faqPageSettings) {
      _expandedGroups.add('frontend');
    }
  }

  void _goTo(String url) {
    navController.navigateTo(url: url, context: context);
    Future.delayed(const Duration(milliseconds: 220)).then((_) => widget.changeDrawer());
  }

  void _toggleGroup(String groupKey) {
    setState(() {
      _expandedGroups.contains(groupKey) ? _expandedGroups.remove(groupKey) : _expandedGroups.add(groupKey);
    });
  }

  bool _isGroupExpanded(String key) => _expandedGroups.contains(key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 236,
      height: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 16,
            offset: const Offset(2, 0),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 14),
          Expanded(
            child: ListView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              children: [
                _sectionLabel('OVERVIEW'),
                _navItem(icon: Remix.dashboard_3_line, activeIcon: Remix.dashboard_3_fill, text: 'Dashboard', isActive: widget.fullPath == Url.admin, onTap: () => _goTo(Url.admin)),
                _navItem(icon: Remix.group_line, activeIcon: Remix.group_fill, text: 'Users', isActive: widget.fullPath == Url.userManagement, onTap: () => _goTo(Url.userManagement)),
                _navItem(icon: Remix.ticket_line, activeIcon: Remix.ticket_fill, text: 'Packages', isActive: widget.fullPath == Url.packages, onTap: () => _goTo(Url.packages)),
                _navItem(icon: Remix.global_line, activeIcon: Remix.global_fill, text: 'Agency', isActive: widget.fullPath == Url.agencyAdmin, onTap: () => _goTo(Url.agencyAdmin)),
                _navItem(icon: Remix.building_2_line, activeIcon: Remix.building_2_fill, text: 'School', isActive: widget.fullPath == Url.school, onTap: () => _goTo(Url.school)),
                _navItem(icon: Remix.file_add_line, activeIcon: Remix.file_add_fill, text: 'Registrations', isActive: widget.fullPath == Url.schoolRegistrations, onTap: () => _goTo(Url.schoolRegistrations)),

                _sectionLabel('FINANCE & REPORTS', topGap: 16),
                _navItem(
                  icon: Remix.vip_crown_2_line,
                  activeIcon: Remix.vip_crown_2_fill,
                  text: 'User Subscriptions',
                  isActive: widget.fullPath == Url.userSubscriptions,
                  onTap: () => _goTo(Url.userSubscriptions),
                ),
                _navItem(
                  icon: Remix.exchange_dollar_line,
                  activeIcon: Remix.exchange_dollar_fill,
                  text: 'Global Transactions',
                  isActive: widget.fullPath == Url.globalTransactions,
                  onTap: () => _goTo(Url.globalTransactions),
                ),

                _sectionLabel('CONTENT & ACADEMIC', topGap: 16),
                _navItem(icon: Remix.article_line, activeIcon: Remix.article_fill, text: 'Article', isActive: widget.fullPath == Url.articleManagement, onTap: () => _goTo(Url.articleManagement)),
                _navItem(icon: Remix.discuss_line, activeIcon: Remix.discuss_fill, text: 'Forum', isActive: widget.fullPath == Url.forumManagement, onTap: () => _goTo(Url.forumManagement)),
                _navItem(icon: Remix.flask_line, activeIcon: Remix.flask_fill, text: 'Lab & Game', isActive: widget.fullPath == Url.addons, onTap: () => _goTo(Url.addons)),
                _expandableGroup(
                  icon: Remix.book_open_line,
                  title: 'Academic',
                  groupKey: 'academic',
                  hasActiveChild: widget.fullPath == Url.questionBank,
                  children: [
                    _subNavItem(text: 'Question Bank', isActive: widget.fullPath == Url.questionBank, onTap: () => _goTo(Url.questionBank)),
                  ],
                ),
                _expandableGroup(
                  icon: Remix.earth_line,
                  title: 'Public Content',
                  groupKey: 'public_content',
                  hasActiveChild: widget.fullPath == Url.competitions || widget.fullPath == Url.courses || widget.fullPath == Url.ebooks,
                  children: [
                    _subNavItem(text: 'Competitions', isActive: widget.fullPath == Url.competitions, onTap: () => _goTo(Url.competitions)),
                    _subNavItem(text: 'Courses', isActive: widget.fullPath == Url.courses, onTap: () => _goTo(Url.courses)),
                    _subNavItem(text: 'Ebooks', isActive: widget.fullPath == Url.ebooks, onTap: () => _goTo(Url.ebooks)),
                  ],
                ),

                _sectionLabel('SYSTEM', topGap: 16),
                _expandableGroup(
                  icon: Remix.settings_3_line,
                  title: 'General Settings',
                  groupKey: 'system',
                  hasActiveChild: widget.fullPath == Url.generalSettings || widget.fullPath == Url.paymentGatewaySettings,
                  children: [
                    _subNavItem(text: 'Configuration', isActive: widget.fullPath == Url.generalSettings, onTap: () => _goTo(Url.generalSettings)),
                    _subNavItem(text: 'Payment Gateway', isActive: widget.fullPath == Url.paymentGatewaySettings, onTap: () => _goTo(Url.paymentGatewaySettings)),
                  ],
                ),
                _expandableGroup(
                  icon: EvaIcons.browserOutline,
                  title: 'Frontend Editor',
                  groupKey: 'frontend',
                  hasActiveChild: widget.fullPath == Url.homePageSettings ||
                      widget.fullPath == Url.featurePageSettings ||
                      widget.fullPath == Url.aboutPageSettings ||
                      widget.fullPath == Url.faqPageSettings,
                  children: [
                    _subNavItem(text: 'Home Page', isActive: widget.fullPath == Url.homePageSettings, onTap: () => _goTo(Url.homePageSettings)),
                    _subNavItem(text: 'Feature Page', isActive: widget.fullPath == Url.featurePageSettings, onTap: () => _goTo(Url.featurePageSettings)),
                    _subNavItem(text: 'About Page', isActive: widget.fullPath == Url.aboutPageSettings, onTap: () => _goTo(Url.aboutPageSettings)),
                    _subNavItem(text: 'FAQ Page', isActive: widget.fullPath == Url.faqPageSettings, onTap: () => _goTo(Url.faqPageSettings)),
                  ],
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionLabel(String title, {double topGap = 4}) {
    return Padding(
      padding: EdgeInsets.only(left: 10, top: topGap, bottom: 6),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: _inkSubtle,
          letterSpacing: 1.1,
        ),
      ),
    );
  }

  Widget _navItem({
    required IconData icon,
    IconData? activeIcon,
    required String text,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Material(
        color: isActive ? _accent.withOpacity(0.08) : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          onTap: onTap,
          hoverColor: _surfaceHover,
          borderRadius: BorderRadius.circular(10),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 10),
            child: Row(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 3,
                  height: isActive ? 16 : 0,
                  margin: const EdgeInsets.only(right: 8),
                  decoration: BoxDecoration(
                    color: _accent,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                Icon(
                  isActive ? (activeIcon ?? icon) : icon,
                  color: isActive ? _accent : _inkMuted,
                  size: 17,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    text,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
                      color: isActive ? _accent : _inkPrimary,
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

  Widget _expandableGroup({
    required IconData icon,
    required String title,
    required String groupKey,
    required bool hasActiveChild,
    required List<Widget> children,
  }) {
    final bool isExpanded = _isGroupExpanded(groupKey);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 2),
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            child: InkWell(
              onTap: () => _toggleGroup(groupKey),
              hoverColor: _surfaceHover,
              borderRadius: BorderRadius.circular(10),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 10),
                child: Row(
                  children: [
                    const SizedBox(width: 11),
                    Icon(icon, color: hasActiveChild ? _accent : _inkMuted, size: 17),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: hasActiveChild ? FontWeight.w500 : FontWeight.w400,
                          color: hasActiveChild ? _accent : _inkPrimary,
                        ),
                      ),
                    ),
                    AnimatedRotation(
                      turns: isExpanded ? 0.5 : 0.0,
                      duration: const Duration(milliseconds: 200),
                      child: const Icon(Remix.arrow_down_s_line, size: 15, color: _inkSubtle),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        AnimatedCrossFade(
          firstChild: const SizedBox.shrink(),
          secondChild: Padding(
            padding: const EdgeInsets.only(left: 28, bottom: 4, top: 2),
            child: Column(children: children),
          ),
          crossFadeState: isExpanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
          duration: const Duration(milliseconds: 200),
        ),
      ],
    );
  }

  Widget _subNavItem({required String text, required bool isActive, required VoidCallback onTap}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Material(
        color: isActive ? _accent.withOpacity(0.06) : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          onTap: onTap,
          hoverColor: _surfaceHover,
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 7.5, horizontal: 10),
            child: Row(
              children: [
                Container(
                  width: 5,
                  height: 5,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isActive ? _accent : const Color(0xFFCBD5E1),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    text,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: isActive ? FontWeight.w500 : FontWeight.w400,
                      color: isActive ? _accent : _inkMuted,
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
}
