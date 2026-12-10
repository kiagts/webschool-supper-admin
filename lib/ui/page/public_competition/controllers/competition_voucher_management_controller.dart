import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:teraschool/model/marketplace/competition/competition_voucher_model.dart';
import 'package:teraschool/model/marketplace/competition/public_competition_model.dart';
import 'package:teraschool/reference/firebase_reference.dart';
import 'package:teraschool/widget/notification_widget.dart';

class CompetitionVoucherManagementController extends GetxController {
  final PublicCompetitionModel competition;
  CompetitionVoucherManagementController({required this.competition});

  final dbRefs = Get.find<FirestoreReferences>();

  final vouchers = RxList<CompetitionVoucherModel>([]);
  final isLoading = RxBool(true);
  final isGenerating = RxBool(false);
  final isDeleting = RxBool(false);

  // 🔹 STATE FILTER & SELEKSI 🔹
  final currentFilter = RxString('All'); // 'All', 'Available', 'Used'
  final selectedCodes = RxSet<String>({});

  // 🔹 COMPUTED PROPERTY UNTUK FILTER LIST 🔹
  List<CompetitionVoucherModel> get filteredVouchers {
    if (currentFilter.value == 'Available') return vouchers.where((v) => v.isUsed == false).toList();
    if (currentFilter.value == 'Used') return vouchers.where((v) => v.isUsed == true).toList();
    return vouchers.toList();
  }

  @override
  void onInit() {
    super.onInit();
    fetchVouchers();
  }

  void fetchVouchers() {
    dbRefs
        .competitionVoucherRef(competition.id!)
        .orderBy('created_at', descending: true)
        .snapshots()
        .listen(
          (snapshot) {
            final data = snapshot.docs.map((doc) => CompetitionVoucherModel.fromFirestore(doc)).toList();
            vouchers.assignAll(data);
            isLoading.value = false;

            // Membersihkan seleksi jika voucher yang dipilih sudah tidak ada/terhapus
            selectedCodes.removeWhere((code) => !data.any((v) => v.code == code));
          },
          onError: (e) {
            debugPrint('Error fetching vouchers: $e');
            isLoading.value = false;
          },
        );
  }

  // 🔹 FUNGSI FILTER & SELEKSI 🔹
  void setFilter(String filter) {
    if (currentFilter.value == filter) return;
    currentFilter.value = filter;
    selectedCodes.clear(); // Bersihkan seleksi saat ganti filter
  }

  void toggleSelection(String code) {
    if (selectedCodes.contains(code)) {
      selectedCodes.remove(code);
    } else {
      selectedCodes.add(code);
    }
  }

  void toggleSelectAll() {
    if (selectedCodes.length == filteredVouchers.length) {
      selectedCodes.clear();
    } else {
      selectedCodes.assignAll(filteredVouchers.map((v) => v.code!));
    }
  }

  Future<void> generateVouchers(BuildContext context, int quantity) async {
    if (quantity <= 0 || quantity > 500) {
      NotificationWidget(title: 'Error', description: 'Jumlah harus 1-500.').error(context);
      return;
    }

    isGenerating.value = true;
    try {
      final db = FirebaseFirestore.instance;
      final batch = db.batch();

      const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
      final rnd = Random();

      for (int i = 0; i < quantity; i++) {
        String code = 'TERA-${String.fromCharCodes(Iterable.generate(6, (_) => chars.codeUnitAt(rnd.nextInt(chars.length))))}';
        DocumentReference ref = dbRefs.competitionVoucherRef(competition.id!).doc(code);

        batch.set(ref, {
          'competition_id': competition.id,
          'is_used': false,
          'used_by_user_id': null,
          'created_at': FieldValue.serverTimestamp(),
        });
      }

      await batch.commit();
      if (context.mounted) {
        NotificationWidget(title: 'Sukses', description: '$quantity voucher digenerate.').success(context);
      }
    } catch (e) {
      if (context.mounted) {
        NotificationWidget(title: 'Error', description: 'Gagal membuat voucher: $e').error(context);
      }
    } finally {
      isGenerating.value = false;
    }
  }

  // 🔹 FUNGSI BULK DELETE (DENGAN CHUNKING AMAN 500 PER BATCH) 🔹
  Future<void> bulkDeleteVouchers(BuildContext context) async {
    if (selectedCodes.isEmpty) return;
    isDeleting.value = true;

    try {
      final db = FirebaseFirestore.instance;
      final codes = selectedCodes.toList();

      // Chunking: Potong array max 500 item per batch transaksi Firestore
      for (var i = 0; i < codes.length; i += 500) {
        final batch = db.batch();
        final chunk = codes.sublist(i, min(i + 500, codes.length));

        for (String code in chunk) {
          DocumentReference ref = dbRefs.competitionVoucherRef(competition.id!).doc(code);
          batch.delete(ref);
        }
        await batch.commit();
      }

      selectedCodes.clear();
      if (context.mounted) {
        NotificationWidget(title: 'Sukses', description: '${codes.length} voucher berhasil dihapus.').success(context);
      }
    } catch (e) {
      if (context.mounted) {
        NotificationWidget(title: 'Error', description: 'Gagal menghapus voucher bulk.').error(context);
      }
    } finally {
      isDeleting.value = false;
    }
  }

  // 🔹 FUNGSI CETAK VOUCHER MINIMALIS 🔹
  Future<void> printVouchers() async {
    // Print yang di-filter (Misal hanya print "Available")
    final itemsToPrint = filteredVouchers.isEmpty ? vouchers : filteredVouchers;
    if (itemsToPrint.isEmpty) return;

    final doc = pw.Document();

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (pw.Context context) {
          return [
            pw.Text(
              competition.title?.toUpperCase() ?? 'EVENT VOUCHERS',
              style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold, letterSpacing: 1.0),
            ),
            pw.SizedBox(height: 4),
            pw.Text(
              'Generated on: ${DateTime.now().toString().split(' ')[0]} | Filter: ${currentFilter.value}',
              style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey600),
            ),
            pw.SizedBox(height: 24),
            pw.Wrap(
              spacing: 16,
              runSpacing: 16,
              children: itemsToPrint.map((v) => _buildPdfTicket(v)).toList(),
            ),
          ];
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => doc.save(),
      name: 'Vouchers_${competition.title}.pdf',
    );
  }

  // 🔹 DESAIN TIKET PDF MINIMALIS & PROFESSIONAL 🔹
  pw.Widget _buildPdfTicket(CompetitionVoucherModel v) {
    final bool isUsed = v.isUsed == true;

    return pw.Container(
      width: 150,
      padding: const pw.EdgeInsets.all(12),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey400, width: 0.5),
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(4)),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.center,
        children: [
          pw.Text('ACCESS CODE', style: pw.TextStyle(fontSize: 8, color: PdfColors.grey600, letterSpacing: 1.0)),
          pw.SizedBox(height: 8),
          pw.BarcodeWidget(
            data: v.code ?? 'ERROR',
            barcode: pw.Barcode.code128(),
            width: 100,
            height: 30,
            drawText: false,
            color: isUsed ? PdfColors.grey400 : PdfColors.black,
          ),
          pw.SizedBox(height: 8),
          pw.Text(
            v.code ?? '',
            style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold, letterSpacing: 1.2, color: isUsed ? PdfColors.grey600 : PdfColors.black),
          ),
          pw.SizedBox(height: 8),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.center,
            children: [
              pw.Container(
                width: 6,
                height: 6,
                decoration: pw.BoxDecoration(
                  shape: pw.BoxShape.circle,
                  color: isUsed ? PdfColors.grey : PdfColors.green,
                ),
              ),
              pw.SizedBox(width: 4),
              pw.Text(
                isUsed ? 'USED' : 'AVAILABLE',
                style: pw.TextStyle(fontSize: 8, color: PdfColors.grey700),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
