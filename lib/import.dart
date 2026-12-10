// lib/screens/import_firestore_collection_screen.dart

import 'dart:convert';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';

class ImportFirestoreCollectionScreen extends StatefulWidget {
  const ImportFirestoreCollectionScreen({super.key});

  @override
  State<ImportFirestoreCollectionScreen> createState() => _ImportFirestoreCollectionScreenState();
}

class _ImportFirestoreCollectionScreenState extends State<ImportFirestoreCollectionScreen> {
  final RxBool _isLoading = false.obs;
  final RxString _status = 'Tap the button below to select your exported JSON file'.obs;

  String? _collectionName;
  List<Map<String, dynamic>>? _documents;

  Future<void> _pickJsonFile() async {
    _isLoading.value = true;
    _status.value = 'Opening file picker...';

    try {
      // 1. Panggil pickFile() secara langsung (tanpa .platform)
      // Parameter withData dan allowMultiple sudah tidak direkomendasikan/diperlukan di v12
      final PlatformFile? file = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: ['json'],
      );

      if (file == null) {
        _status.value = 'No file selected';
        _isLoading.value = false;
        return;
      }

      // 2. Baca bytes menggunakan metode baru dari PlatformFile di v12
      final Uint8List bytes = await file.readAsBytes();

      if (bytes.isEmpty) {
        _status.value = 'Failed to read file content';
        _isLoading.value = false;
        return;
      }

      // 3. Decode bytes menjadi string JSON
      final String jsonString = utf8.decode(bytes);
      final Map<String, dynamic> jsonData = jsonDecode(jsonString);

      // Dart 3 pattern matching (sudah tepat)
      if (jsonData case {'collection': String collection, 'data': List docs}) {
        _collectionName = collection;
        _documents = docs.cast<Map<String, dynamic>>();

        _status.value = 'Ready! Collection: "$_collectionName"\n${_documents!.length} documents loaded';
      } else {
        throw Exception('Invalid backup file format');
      }
    } catch (e) {
      _status.value = 'Error: $e';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Cannot read file: $e'), backgroundColor: Colors.red),
      );
    } finally {
      setState(() {});
      _isLoading.value = false;
    }
  }

  Future<void> _startImport() async {
    if (_documents == null || _collectionName == null) return;

    _isLoading.value = true;
    int success = 0;
    int failed = 0;

    WriteBatch batch = FirebaseFirestore.instance.batch();
    int batchSize = 0;

    _status.value = 'Importing 0/${_documents!.length}...';

    for (final docMap in _documents!) {
      try {
        final String docId = (docMap['id'] as String?) ?? DateTime.now().millisecondsSinceEpoch.toString();

        final dataWithoutId = Map<String, dynamic>.from(docMap)..remove('id');
        final firestoreData = _convertToFirestoreTypes(dataWithoutId);

        final docRef = FirebaseFirestore.instance.collection(_collectionName!).doc(docId);

        batch.set(docRef, firestoreData);
        batchSize++;

        if (batchSize == 500) {
          await batch.commit();
          batch = FirebaseFirestore.instance.batch();
          batchSize = 0;
        }

        success++;
        _status.value = 'Importing $success/${_documents!.length}...';
      } catch (e) {
        failed++;
        debugPrint('Import error: $e');
      }
    }

    if (batchSize > 0) await batch.commit();

    _status.value = 'Finished! Success: $success | Failed: $failed';

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Import complete! $success documents restored'),
        backgroundColor: success > 0 ? Colors.green : Colors.orange,
        duration: const Duration(seconds: 8),
      ),
    );

    _isLoading.value = false;
  }

  dynamic _convertToFirestoreTypes(dynamic value) {
    if (value is String) {
      try {
        final dt = DateTime.parse(value);
        if (dt.year > 1900) return Timestamp.fromDate(dt);
      } catch (_) {}

      if (value.contains('/') && value.split('/').length == 2) {
        try {
          return FirebaseFirestore.instance.doc(value);
        } catch (_) {}
      }
    }

    if (value is Map<String, dynamic> && value.containsKey('latitude') && value.containsKey('longitude')) {
      final lat = value['latitude'];
      final lng = value['longitude'];
      if (lat is num && lng is num) {
        return GeoPoint(lat.toDouble(), lng.toDouble());
      }
    }

    if (value is Map) {
      return value.map((k, v) => MapEntry(k.toString(), _convertToFirestoreTypes(v)));
    }
    if (value is List) {
      return value.map(_convertToFirestoreTypes).toList();
    }

    return value;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Import Firestore Collection'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // 1. Pick file button
            ElevatedButton.icon(
              onPressed: _isLoading.value ? null : _pickJsonFile,
              icon: const Icon(Icons.folder_open, size: 28),
              label: const Text('Select Exported JSON File', style: TextStyle(fontSize: 18)),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 32),
              ),
            ),

            const SizedBox(height: 32),

            // Status text
            Obx(
              () => Text(
                _status.value,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: _status.value.contains('Error') || _status.value.contains('Failed') ? Colors.red : Colors.blueGrey[800],
                ),
              ),
            ),

            const Spacer(),

            // 2. IMPORT BUTTON — Always visible when file is loaded
            _documents != null
                ? Obx(
                    () => Column(
                      children: [
                        ElevatedButton.icon(
                          onPressed: _isLoading.value ? null : _startImport,
                          icon: _isLoading.value
                              ? const SizedBox(
                                  width: 28,
                                  height: 28,
                                  child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3),
                                )
                              : const Icon(Icons.cloud_upload, size: 36),
                          label: Text(
                            _isLoading.value ? 'Importing... Please wait' : 'Start Import to Firestore',
                            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 50),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Will import $_collectionName\n${_documents!.length} documents',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 15, color: Colors.grey[700]),
                        ),
                      ],
                    ),
                  )
                : const SizedBox.shrink(),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}
