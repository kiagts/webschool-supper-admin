// user_profile_page.dart
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:remixicon_updated/remixicon_updated.dart';
import 'package:intl/intl.dart';
import 'package:teraschool/model/model.dart';
import 'package:teraschool/model/user/user_fcm_token.dart';
import 'package:teraschool/reference/cloud_function_reference.dart';
import 'package:teraschool/reference/firebase_reference.dart';
import 'package:teraschool/widget/dynamic_button.dart';
import 'package:teraschool/widget/app_snackbar.dart';

class UserProfilePage extends StatelessWidget {
  final UserModel user;
  final String agencyName;
  final String schoolName;

  const UserProfilePage({
    super.key,
    required this.user,
    required this.agencyName,
    required this.schoolName,
  });

  // Palet Warna Khas Teranos
  final Color _bgScaffold = const Color(0xFFF8F9FA);
  final Color _primarySoft = const Color(0xFF5B8DEF);
  final Color _dangerSoft = const Color(0xFFE56A63);
  final Color _successSoft = const Color(0xFF23C16B);
  final Color _warningSoft = const Color(0xFFF6C23E);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgScaffold,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Remix.arrow_left_s_line, color: Colors.black87),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'User Profile',
          style: TextStyle(color: Colors.black87, fontSize: 16, fontWeight: FontWeight.bold),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: Colors.grey.shade200, height: 1),
        ),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 800), // Max width untuk tampilan desktop
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildProfileHeader(),
                const SizedBox(height: 20),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: _buildContactActions(context)),
                  ],
                ),
                const SizedBox(height: 20),
                // Layout responsif: 2 kolom di layar besar, 1 kolom di layar kecil
                LayoutBuilder(
                  builder: (context, constraints) {
                    if (constraints.maxWidth > 600) {
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: _buildInstitutionCard()),
                          const SizedBox(width: 20),
                          Expanded(child: _buildSubscriptionCard()),
                        ],
                      );
                    }
                    return Column(
                      children: [
                        _buildInstitutionCard(),
                        const SizedBox(height: 20),
                        _buildSubscriptionCard(),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 20),
                _buildTransactionHistory(),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ==========================================
  // WIDGET BUILDERS
  // ==========================================

  Widget _buildProfileHeader() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: _cardDecoration(),
      child: Row(
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(color: _primarySoft.withOpacity(0.1), shape: BoxShape.circle),
            child: ClipOval(
              child: (user.image != null && user.image!.isNotEmpty)
                  ? Image.network(
                      user.image!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Icon(Remix.user_3_fill, color: _primarySoft, size: 36),
                    )
                  : Icon(Remix.user_3_fill, color: _primarySoft, size: 36),
            ),
          ),
          const SizedBox(width: 24),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.name ?? 'Unknown User',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
                ),
                const SizedBox(height: 4),
                Text(
                  (user.role ?? 'User').capitalizeFirst ?? 'User',
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600, fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _buildStatusBadge(user.status == UserStatus.active),
                    const SizedBox(width: 12),
                    _buildTierBadge(user.subscriptionTier),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContactActions(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Contact Information', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          _infoRow(Remix.mail_line, 'Email', user.email ?? 'Not provided'),
          const SizedBox(height: 12),
          _infoRow(Remix.phone_line, 'Phone', user.phone ?? 'Not provided'),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: DynamicButton(
                  onTap: () {
                    AppSnackbar.info(context, 'Coming soon!');
                  },
                  backgroundColor: _successSoft,
                  borderRadius: BorderRadius.circular(10),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  builder: (_) => Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: const [
                      Icon(Remix.whatsapp_line, color: Colors.white, size: 18),
                      SizedBox(width: 8),
                      Text(
                        'WhatsApp',
                        style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: DynamicButton(
                  onTap: () => _showNotificationDialog(context),
                  backgroundColor: _primarySoft,
                  borderRadius: BorderRadius.circular(10),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  builder: (_) => Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: const [
                      Icon(Remix.notification_4_line, color: Colors.white, size: 18),
                      SizedBox(width: 8),
                      Text(
                        'Send Push Notif',
                        style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInstitutionCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Institution', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          _infoRow(Remix.building_3_line, 'Agency', agencyName),
          const SizedBox(height: 16),
          _infoRow(Remix.home_smile_line, 'School', schoolName),
          if (user.teacherCode != null && user.teacherCode!.isNotEmpty) ...[
            const SizedBox(height: 16),
            _infoRow(Remix.qr_code_line, 'Teacher Code', user.teacherCode!),
          ],
        ],
      ),
    );
  }

  Widget _buildSubscriptionCard() {
    final bool isPremium = user.isPremiumActive;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Subscription Plan', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isPremium ? _warningSoft.withOpacity(0.1) : Colors.grey.shade100,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: isPremium ? _warningSoft.withOpacity(0.3) : Colors.grey.shade200),
            ),
            child: Row(
              children: [
                Icon(isPremium ? Remix.vip_crown_fill : Remix.user_smile_line, size: 28, color: isPremium ? _warningSoft : Colors.grey.shade500),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isPremium ? (user.subscriptionDetails?.packageName ?? 'Premium Plan') : 'Free Tier',
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: isPremium ? _warningSoft : Colors.black87),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        isPremium ? 'Valid until: ${user.subscriptionEndDate != null ? DateFormat('dd MMM yyyy').format(user.subscriptionEndDate!.toDate()) : 'Lifetime'}' : 'Basic access without premium features',
                        style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionHistory() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Transaction History', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              Text(
                'See All',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: _primarySoft),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: 3,
            separatorBuilder: (_, _) => Divider(height: 24, color: Colors.grey.shade100),
            itemBuilder: (context, index) {
              return Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(color: _successSoft.withOpacity(0.1), shape: BoxShape.circle),
                    child: Icon(Remix.arrow_right_down_line, size: 16, color: _successSoft),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Premium Upgrade (1 Year)',
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.black87),
                        ),
                        const SizedBox(height: 4),
                        Text('12 May 2026 • Success', style: TextStyle(fontSize: 11, color: Colors.grey.shade500)),
                      ],
                    ),
                  ),
                  const Text(
                    '+\$50.00',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.black87),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  // ==========================================
  // SEND NOTIFICATION DIALOG LOGIC
  // ==========================================
  void _showNotificationDialog(BuildContext context) {
    final titleCtrl = TextEditingController();
    final messageCtrl = TextEditingController();
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (context) {
        bool isSending = false;

        return StatefulBuilder(
          builder: (context, setState) {
            return Dialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              backgroundColor: Colors.white,
              elevation: 0,
              child: Container(
                width: 400,
                padding: const EdgeInsets.all(24),
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(color: _primarySoft.withOpacity(0.1), shape: BoxShape.circle),
                            child: Icon(Remix.notification_4_line, color: _primarySoft, size: 24),
                          ),
                          const SizedBox(width: 16),
                          const Expanded(
                            child: Text(
                              'Send Notification',
                              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      Text(
                        'Title',
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.grey.shade700),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: titleCtrl,
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                        decoration: _inputDecoration('Enter notification title'),
                        validator: (value) => value == null || value.isEmpty ? 'Title is required' : null,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Message',
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.grey.shade700),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: messageCtrl,
                        maxLines: 3,
                        style: TextStyle(fontSize: 13),
                        decoration: _inputDecoration('Enter notification message'),
                        validator: (value) => value == null || value.isEmpty ? 'Message is required' : null,
                      ),
                      const SizedBox(height: 32),
                      Row(
                        children: [
                          Expanded(
                            child: TextButton(
                              onPressed: isSending ? null : () => Navigator.pop(context),
                              style: TextButton.styleFrom(
                                padding: const EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                backgroundColor: Colors.grey.shade100,
                              ),
                              child: Text(
                                'Cancel',
                                style: TextStyle(color: Colors.grey.shade700, fontWeight: FontWeight.w600, fontSize: 13),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextButton(
                              onPressed: isSending
                                  ? null
                                  : () async {
                                      if (!formKey.currentState!.validate()) return;

                                      setState(() => isSending = true);

                                      try {
                                        final dbRefs = Get.find<FirestoreReferences>();

                                        // 1. Ambil token dari koleksi user_fcm_token
                                        final tokenSnap = await dbRefs.userFcmTokenRef.where('userId', isEqualTo: user.id).get();

                                        final tokens = tokenSnap.docs.map((doc) => UserFcmTokenModel.fromFirestore(doc).token).where((token) => token != null && token.isNotEmpty).toList();

                                        if (tokens.isEmpty) {
                                          AppSnackbar.error(context, 'This user has no active devices to receive notifications.');
                                          setState(() => isSending = false);
                                          return;
                                        }

                                        // 2. Panggil Cloud Function
                                        await sendMultipleNotification.call({
                                          'tokens': tokens,
                                          'title': titleCtrl.text.trim(),
                                          'message': messageCtrl.text.trim(),
                                          'routes': '',
                                          'bigPictureUrl': '',
                                          'largeIconUrl': '',
                                        });

                                        Navigator.pop(context);
                                        AppSnackbar.success(context, 'Notification sent successfully');
                                      } catch (e) {
                                        setState(() => isSending = false);
                                        debugPrint('Send Notif Error: $e');
                                        AppSnackbar.error(context, 'Failed to send notification');
                                      }
                                    },
                              style: TextButton.styleFrom(
                                padding: const EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                backgroundColor: _primarySoft,
                              ),
                              child: isSending
                                  ? const SizedBox(height: 16, width: 16, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                                  : const Text(
                                      'Send',
                                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                                    ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 13),

      filled: true,
      fillColor: Colors.grey.shade50,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: Colors.grey.shade200),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: Colors.grey.shade200),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: _primarySoft.withOpacity(0.5)),
      ),
    );
  }

  // ==========================================
  // HELPER STYLES
  // ==========================================

  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: Colors.grey.shade200),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: Colors.grey.shade400),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: TextStyle(fontSize: 12, color: Colors.grey.shade500)),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.black87),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStatusBadge(bool isActive) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: isActive ? _successSoft.withOpacity(0.1) : Colors.red.shade50, borderRadius: BorderRadius.circular(6)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(isActive ? Remix.checkbox_circle_fill : Remix.close_circle_fill, size: 12, color: isActive ? _successSoft : _dangerSoft),
          const SizedBox(width: 6),
          Text(
            isActive ? 'Active' : 'Inactive',
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: isActive ? _successSoft : _dangerSoft),
          ),
        ],
      ),
    );
  }

  Widget _buildTierBadge(String? tier) {
    final isPremium = tier == 'premium';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: isPremium ? _warningSoft.withOpacity(0.15) : Colors.grey.shade100,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: isPremium ? _warningSoft.withOpacity(0.5) : Colors.grey.shade200),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(isPremium ? Remix.vip_crown_fill : Remix.user_smile_line, size: 12, color: isPremium ? _warningSoft : Colors.grey.shade600),
          const SizedBox(width: 6),
          Text(
            isPremium ? 'PREMIUM' : 'FREE',
            style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 0.5, color: isPremium ? _warningSoft : Colors.grey.shade600),
          ),
        ],
      ),
    );
  }
}
