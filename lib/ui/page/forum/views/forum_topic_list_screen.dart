// forum_topic_list_screen.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:remixicon_updated/remixicon_updated.dart';
import 'package:teraschool/widget/dynamic_button.dart';
import 'package:teraschool/widget/loading_animation_widget.dart';
import 'package:teraschool/widget/notification_widget.dart';

import '../../../../model/forum/forum_topic_model.dart';
import '../../../../model/user/user_model.dart';
import '../controllers/forum_topic_list_controller.dart';

class ForumTopicListScreen extends StatefulWidget {
  const ForumTopicListScreen({super.key});

  @override
  State<ForumTopicListScreen> createState() => _ForumTopicListScreenState();
}

class _ForumTopicListScreenState extends State<ForumTopicListScreen> {
  late ForumTopicListController controller;
  final TextEditingController _searchCtrl = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  // === Smooth Futuristic Palette ===
  final Color _bgScaffold = const Color(0xFFF4F7FC);
  final Color _primarySoft = const Color(0xFF5B8DEF);
  final Color _dangerSoft = const Color(0xFFE56A63);
  final Color _tableHeaderBg = const Color(0xFFF1F4F8);

  @override
  void initState() {
    super.initState();
    controller = Get.put(ForumTopicListController(context: context));
    _searchCtrl.addListener(() => controller.search(_searchCtrl.text));

    _scrollController.addListener(() {
      if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent * 0.9 && controller.hasMorePages.value && !controller.isLoadingMore.value) {
        controller.clientPaginate();
      }
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _scrollController.dispose();
    Get.delete<ForumTopicListController>();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isMobile = MediaQuery.of(context).size.width < 600;

    return Scaffold(
      backgroundColor: _bgScaffold,
      appBar: AppBar(
        backgroundColor: _bgScaffold,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Remix.arrow_left_line, color: Colors.black87),
          onPressed: () => Navigator.of(context).pop(),
        ),
        centerTitle: true,
        title: const Text(
          'FORUM TOPICS',
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.black54, letterSpacing: 1.5),
        ),
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: isMobile ? _buildMobileHeader() : _buildDesktopHeader(),
              ),
              const SizedBox(height: 20),

              Expanded(
                child: Obx(() {
                  if (controller.firstLoading.value) {
                    return const Center(child: LoadingAnimationWidget());
                  }

                  if (controller.filteredItems.isEmpty) {
                    return Center(
                      child: Text('No topics found', style: TextStyle(fontSize: 13, color: Colors.grey.shade400)),
                    );
                  }

                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 40),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 15, offset: const Offset(0, 5))],
                      ),
                      child: isMobile ? _buildMobileListView() : _buildDesktopTableView(),
                    ),
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ==========================================
  // BOTTOM SHEETS
  // ==========================================

  void _showTopicBottomSheet({ForumTopicModel? existingTopic}) {
    final bool isEdit = existingTopic != null;
    final nameCtrl = TextEditingController(text: existingTopic?.name ?? '');
    final descCtrl = TextEditingController(text: existingTopic?.description ?? '');
    String statusValue = existingTopic?.status ?? 'active';
    final RxBool isSaving = false.obs;

    InputDecoration futuristicInputDecoration(String hint) {
      return InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 13),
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
      );
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Container(
              padding: EdgeInsets.only(left: 24, right: 24, top: 24, bottom: MediaQuery.of(ctx).viewInsets.bottom + 24),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        isEdit ? 'Edit Topic' : 'New Topic',
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.black87),
                      ),
                      IconButton(
                        icon: const Icon(Remix.close_line, color: Colors.black54),
                        onPressed: () => Navigator.pop(ctx),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  Text(
                    'Topic Name',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Colors.grey.shade600),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: nameCtrl,
                    style: const TextStyle(fontSize: 14, color: Colors.black87),
                    decoration: futuristicInputDecoration('e.g. General Discussion'),
                  ),
                  const SizedBox(height: 16),

                  Text(
                    'Description',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Colors.grey.shade600),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: descCtrl,
                    maxLines: 3,
                    style: const TextStyle(fontSize: 14, color: Colors.black87),
                    decoration: futuristicInputDecoration('Write a short description...'),
                  ),
                  const SizedBox(height: 16),

                  Text(
                    'Status',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Colors.grey.shade600),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(color: const Color(0xFFF9FAFB), borderRadius: BorderRadius.circular(8)),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: statusValue,
                        isExpanded: true,
                        icon: Icon(Remix.arrow_down_s_line, color: Colors.grey.shade500),
                        style: const TextStyle(fontSize: 14, color: Colors.black87, fontWeight: FontWeight.w500),
                        items: const [
                          DropdownMenuItem(value: 'active', child: Text('Active')),
                          DropdownMenuItem(value: 'inactive', child: Text('Inactive')),
                        ],
                        onChanged: (val) {
                          if (val != null) setState(() => statusValue = val);
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),

                  SizedBox(
                    width: double.infinity,
                    child: Obx(
                      () => DynamicButton(
                        isLoading: isSaving.value,
                        onTap: () async {
                          if (nameCtrl.text.trim().isEmpty) return;
                          isSaving.value = true;

                          final topicToSave = ForumTopicModel(
                            id: existingTopic?.id,
                            name: nameCtrl.text.trim(),
                            description: descCtrl.text.trim(),
                            status: statusValue,
                            coverImage: existingTopic?.coverImage ?? '',
                            moderatorIds: existingTopic?.moderatorIds ?? [],
                            createdAt: existingTopic?.createdAt ?? Timestamp.now(),
                          );

                          final success = await controller.saveTopic(topic: topicToSave, isEdit: isEdit);
                          isSaving.value = false;

                          if (success && ctx.mounted) Navigator.pop(ctx);
                        },
                        builder: (_) => const Text(
                          'SAVE TOPIC',
                          style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 1.0),
                        ),
                        backgroundColor: _primarySoft,
                        hoverColor: _primarySoft.withOpacity(0.85),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // === NEW: ASSIGN MODERATOR BOTTOM SHEET ===
  void _showAssignModeratorBottomSheet(ForumTopicModel topic) {
    final RxString query = ''.obs;
    final RxBool isSearching = false.obs;
    final RxList<UserModel> searchResults = <UserModel>[].obs;
    final RxList<String> assignedModIds = List<String>.from(topic.moderatorIds).obs;
    final RxBool isSaving = false.obs;
    Worker? debounceWorker;

    // Menangani pencarian ketika teks berubah
    debounceWorker = debounce(query, (String q) async {
      if (q.trim().length >= 3) {
        isSearching.value = true;
        searchResults.assignAll(await controller.searchUsers(q.trim()));
        isSearching.value = false;
      } else {
        searchResults.clear();
      }
    }, time: const Duration(milliseconds: 500));

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.75, // 75% dari layar
          padding: EdgeInsets.only(left: 24, right: 24, top: 24, bottom: MediaQuery.of(ctx).viewInsets.bottom + 24),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Assign Moderators',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.black87),
                  ),
                  IconButton(
                    icon: const Icon(Remix.close_line, color: Colors.black54),
                    onPressed: () {
                      debounceWorker?.dispose();
                      Navigator.pop(ctx);
                    },
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Input Pencarian
              TextField(
                onChanged: (val) => query.value = val,
                style: const TextStyle(fontSize: 14, color: Colors.black87),
                decoration: InputDecoration(
                  hintText: 'Search user by name (min 3 chars)...',
                  hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 13),
                  prefixIcon: Icon(Remix.search_line, color: Colors.grey.shade400, size: 18),
                  filled: true,
                  fillColor: const Color(0xFFF9FAFB),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  isDense: true,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: _primarySoft.withOpacity(0.5), width: 1.5),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              Expanded(
                child: Obx(() {
                  if (query.value.trim().isNotEmpty && query.value.trim().length < 3) {
                    return Center(
                      child: Text('Type at least 3 characters to search', style: TextStyle(color: Colors.grey.shade500, fontSize: 13)),
                    );
                  }
                  if (isSearching.value) {
                    return const Center(child: LoadingAnimationWidget());
                  }
                  if (query.value.isNotEmpty && searchResults.isEmpty) {
                    return Center(
                      child: Text('No users found', style: TextStyle(color: Colors.grey.shade500, fontSize: 13)),
                    );
                  }
                  if (searchResults.isEmpty && assignedModIds.isEmpty) {
                    return Center(
                      child: Text('Search to add moderators.', style: TextStyle(color: Colors.grey.shade500, fontSize: 13)),
                    );
                  }

                  // Tampilkan hasil
                  return ListView.separated(
                    physics: const BouncingScrollPhysics(),
                    itemCount: searchResults.length,
                    separatorBuilder: (_, _) => Divider(height: 1, color: Colors.grey.shade100),
                    itemBuilder: (context, index) {
                      final user = searchResults[index];
                      final isAssigned = assignedModIds.contains(user.id);

                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: CircleAvatar(
                          backgroundColor: _primarySoft.withOpacity(0.1),
                          backgroundImage: user.image != null ? NetworkImage(user.image!) : null,
                          child: user.image == null ? Icon(Remix.user_line, color: _primarySoft, size: 18) : null,
                        ),
                        title: Text(
                          user.name ?? 'Unknown',
                          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.black87),
                        ),
                        subtitle: Text(user.email ?? 'No email', style: TextStyle(fontSize: 12, color: Colors.grey.shade500)),
                        trailing: DynamicButton(
                          onTap: () {
                            if (isAssigned) {
                              assignedModIds.remove(user.id);
                            } else {
                              assignedModIds.add(user.id!);
                            }
                          },
                          backgroundColor: isAssigned ? Colors.red.shade50 : _primarySoft.withOpacity(0.1),
                          hoverColor: isAssigned ? Colors.red.shade100 : _primarySoft.withOpacity(0.2),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          borderRadius: BorderRadius.circular(6),
                          builder: (_) => Text(
                            isAssigned ? 'Remove' : 'Assign',
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: isAssigned ? Colors.red : _primarySoft),
                          ),
                        ),
                      );
                    },
                  );
                }),
              ),

              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: Obx(
                  () => DynamicButton(
                    isLoading: isSaving.value,
                    onTap: () async {
                      isSaving.value = true;
                      final success = await controller.updateModerators(topic, assignedModIds.toList());
                      isSaving.value = false;
                      if (success && ctx.mounted) {
                        debounceWorker?.dispose();
                        Navigator.pop(ctx);
                      }
                    },
                    builder: (_) => const Text(
                      'SAVE MODERATORS',
                      style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 1.0),
                    ),
                    backgroundColor: _primarySoft,
                    hoverColor: _primarySoft.withOpacity(0.85),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // === NEW: VIEW MODERATORS LIST BOTTOM SHEET ===
  void _showModeratorsListBottomSheet(ForumTopicModel topic) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.5,
          padding: const EdgeInsets.all(24),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Topic Moderators',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.black87),
                  ),
                  IconButton(
                    icon: const Icon(Remix.close_line, color: Colors.black54),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              Expanded(
                child: FutureBuilder<List<UserModel>>(
                  future: controller.getModeratorsDetails(topic.moderatorIds),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: LoadingAnimationWidget());
                    }
                    if (snapshot.hasError || !snapshot.hasData || snapshot.data!.isEmpty) {
                      return Center(
                        child: Text('No moderators found or assigned.', style: TextStyle(color: Colors.grey.shade500, fontSize: 13)),
                      );
                    }

                    final mods = snapshot.data!;
                    return ListView.separated(
                      physics: const BouncingScrollPhysics(),
                      itemCount: mods.length,
                      separatorBuilder: (_, _) => Divider(height: 1, color: Colors.grey.shade100),
                      itemBuilder: (context, index) {
                        final user = mods[index];
                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: CircleAvatar(
                            backgroundColor: _primarySoft.withOpacity(0.1),
                            backgroundImage: user.image != null ? NetworkImage(user.image!) : null,
                            child: user.image == null ? Icon(Remix.shield_user_line, color: _primarySoft, size: 18) : null,
                          ),
                          title: Text(
                            user.name ?? 'Unknown Mod',
                            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.black87),
                          ),
                          subtitle: Text(user.email ?? 'No email', style: TextStyle(fontSize: 12, color: Colors.grey.shade500)),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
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
            const Text(
              'Manage Topics',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: Colors.black87),
            ),
            const SizedBox(height: 4),
            Text('Create and organize forum categories', style: TextStyle(fontSize: 13, color: Colors.grey.shade500)),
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
        controller: _searchCtrl,
        style: const TextStyle(fontSize: 13, color: Colors.black87),
        decoration: InputDecoration(
          hintText: 'Search topic...',
          hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 13),
          prefixIcon: Icon(Remix.search_line, color: Colors.grey.shade400, size: 16),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: _primarySoft.withOpacity(0.5), width: 1.5),
          ),
        ),
      ),
    );
  }

  Widget _buildAddButton({bool iconOnly = false}) {
    return SizedBox(
      height: 40,
      child: DynamicButton(
        onTap: () => _showTopicBottomSheet(),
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
                  'New Topic',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: Colors.white),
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
      padding: EdgeInsets.zero,
      physics: const BouncingScrollPhysics(),
      itemCount: controller.filteredItems.length + (controller.isLoadingMore.value ? 1 : 0),
      separatorBuilder: (_, _) => Divider(height: 1, color: Colors.grey.shade100),
      itemBuilder: (ctx, idx) {
        if (idx == controller.filteredItems.length) {
          return const Center(
            child: Padding(padding: EdgeInsets.all(12), child: CircularProgressIndicator()),
          );
        }
        return _buildMobileListItem(controller.filteredItems[idx]);
      },
    );
  }

  Widget _buildDesktopTableView() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildTableHeader(),
        Expanded(
          child: ListView.separated(
            controller: _scrollController,
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.zero,
            itemCount: controller.filteredItems.length + (controller.isLoadingMore.value ? 1 : 0),
            separatorBuilder: (_, _) => Divider(height: 1, color: Colors.grey.shade100),
            itemBuilder: (ctx, idx) {
              if (idx == controller.filteredItems.length) {
                return const Center(
                  child: Padding(padding: EdgeInsets.all(12), child: CircularProgressIndicator()),
                );
              }
              return _buildDesktopTableRow(controller.filteredItems[idx]);
            },
          ),
        ),
      ],
    );
  }

  // ==========================================
  // COMPONENTS
  // ==========================================

  Widget _buildMobileListItem(ForumTopicModel topic) {
    final bool isActive = topic.status.toLowerCase() == 'active';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  topic.name,
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.black87),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(color: isActive ? const Color(0xFFE8FAF0) : Colors.orange.shade50, borderRadius: BorderRadius.circular(4)),
                child: Text(
                  topic.status.toUpperCase(),
                  style: TextStyle(fontSize: 9, fontWeight: FontWeight.w700, color: isActive ? const Color(0xFF23C16B) : Colors.orange.shade600),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            topic.description.isNotEmpty ? topic.description : 'No description',
            style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // === KLIK UNTUK MELIHAT MODERATOR ===
              InkWell(
                onTap: () => _showModeratorsListBottomSheet(topic),
                borderRadius: BorderRadius.circular(6),
                child: Padding(
                  padding: const EdgeInsets.all(4.0),
                  child: Text(
                    '${topic.moderatorIds.length}',
                    style: TextStyle(fontSize: 12, color: _primarySoft, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
              _buildPopupMenuAction(topic), // Popup Menu
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTableHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: _tableHeaderBg,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
      ),
      child: Row(
        children: [
          _tableCell('Topic Details', flex: 3, isHeader: true),
          _tableCell('Moderators', flex: 1, isHeader: true),
          _tableCell('Status', flex: 1, isHeader: true),
          _tableCell('Created Date', flex: 1, isHeader: true),
          _tableCell('Action', width: 60, isHeader: true, align: Alignment.center),
        ],
      ),
    );
  }

  Widget _buildDesktopTableRow(ForumTopicModel topic) {
    final bool isActive = topic.status.toLowerCase() == 'active';
    final String createdDate = topic.createdAt != null ? DateFormat('dd MMM yyyy').format(topic.createdAt!.toDate()) : '-';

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
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(8),
                    image: topic.coverImage.isNotEmpty ? DecorationImage(image: NetworkImage(topic.coverImage), fit: BoxFit.cover) : null,
                  ),
                  child: topic.coverImage.isEmpty ? Icon(Remix.ri_folder_image_line, size: 18, color: Colors.grey.shade400) : null,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        topic.name,
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.black87),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        topic.description.isNotEmpty ? topic.description : 'No description',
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
            flex: 1,
            // === KLIK UNTUK MELIHAT MODERATOR ===
            child: Align(
              alignment: Alignment.topCenter,
              child: InkWell(
                onTap: () => _showModeratorsListBottomSheet(topic),
                borderRadius: BorderRadius.circular(6),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
                  child: Text(
                    '${topic.moderatorIds.length}',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: _primarySoft),
                  ),
                ),
              ),
            ),
          ),

          Expanded(
            flex: 1,
            child: Align(
              alignment: Alignment.centerLeft,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(color: isActive ? const Color(0xFFE8FAF0) : Colors.orange.shade50, borderRadius: BorderRadius.circular(4)),
                child: Text(
                  topic.status.toUpperCase(),
                  style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: isActive ? const Color(0xFF23C16B) : Colors.orange.shade600),
                ),
              ),
            ),
          ),

          Expanded(
            flex: 1,
            child: Text(createdDate, style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
          ),

          SizedBox(
            width: 60,
            child: Center(
              child: _buildPopupMenuAction(topic), // Popup Menu
            ),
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
        style: TextStyle(fontSize: 12, fontWeight: isHeader ? FontWeight.w600 : FontWeight.normal, color: isHeader ? Colors.grey.shade600 : Colors.black87),
      ),
    );
    if (width != null) return SizedBox(width: width, child: textWidget);
    return Expanded(flex: flex ?? 1, child: textWidget);
  }

  // === NEW: POPUP MENU ACTION ===
  Widget _buildPopupMenuAction(ForumTopicModel topic) {
    return PopupMenuButton<String>(
      icon: Icon(Remix.more_2_fill, color: Colors.grey.shade500, size: 20),
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 3,
      offset: const Offset(0, 40),
      onSelected: (value) {
        if (value == 'assign') {
          _showAssignModeratorBottomSheet(topic);
        } else if (value == 'edit') {
          _showTopicBottomSheet(existingTopic: topic);
        } else if (value == 'delete') {
          NotificationWidget(title: 'Delete Topic', description: 'Are you sure want to delete this topic?').deleteAlert(
            context: context,
            onConfirm: () async => await controller.deleteData(data: topic, context: context),
          );
        }
      },
      itemBuilder: (context) => [
        PopupMenuItem(
          value: 'assign',
          child: Row(
            children: [
              Icon(Remix.user_add_line, size: 16, color: Colors.grey.shade700),
              const SizedBox(width: 8),
              const Text('Assign Moderator', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'edit',
          child: Row(
            children: [
              Icon(Remix.edit_line, size: 16, color: Colors.grey.shade700),
              const SizedBox(width: 8),
              const Text('Edit Topic', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'delete',
          child: Row(
            children: [
              Icon(Remix.delete_bin_line, size: 16, color: _dangerSoft),
              const SizedBox(width: 8),
              Text(
                'Delete Topic',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: _dangerSoft),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
