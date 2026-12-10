// lib/screens/export_firestore_collection_screen.dart

import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:file_saver/file_saver.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart'; // Only for Rx/Obx (you can remove if you prefer setState)

class ExportFirestoreCollectionScreen extends StatefulWidget {
  const ExportFirestoreCollectionScreen({super.key});

  @override
  State<ExportFirestoreCollectionScreen> createState() => _ExportFirestoreCollectionScreenState();
}

class _ExportFirestoreCollectionScreenState extends State<ExportFirestoreCollectionScreen> {
  final TextEditingController _collectionController = TextEditingController();
  final RxBool _isLoading = false.obs;
  final RxString _status = 'Ready'.obs;

  Future<void> _exportCollection() async {
    final String collectionName = _collectionController.text.trim();

    if (collectionName.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a collection name'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    _isLoading.value = true;
    _status.value = 'Fetching "$collectionName"...';

    try {
      final QuerySnapshot querySnapshot = await FirebaseFirestore.instance.collection(collectionName).get();

      final List<Map<String, dynamic>> documents = querySnapshot.docs.map((doc) {
        // Firestore gives Map<String, dynamic>, but sometimes Dart treats it as dynamic keys
        final Map<String, dynamic> rawData = (doc.data() as Map<String, dynamic>?) ?? <String, dynamic>{};

        final Map<String, dynamic> cleanedData = _deepClean(rawData);

        return <String, dynamic>{
          'id': doc.id,
          ...cleanedData,
        };
      }).toList();

      final Map<String, dynamic> exportPayload = {
        'collection': collectionName,
        'exported_at': DateTime.now().toIso8601String(),
        'total_documents': documents.length,
        'data': documents,
      };

      final String prettyJson = const JsonEncoder.withIndent('  ').convert(exportPayload);
      final Uint8List bytes = utf8.encode(prettyJson);

      final String fileName = '${collectionName}_export_${DateTime.now().millisecondsSinceEpoch}.json';

      if (kIsWeb) {
        await FileSaver.instance.saveFile(
          name: fileName,
          bytes: bytes,
          fileExtension: 'json',
          mimeType: MimeType.json,
        );
      } else {
        final String? path = await FileSaver.instance.saveAs(
          name: fileName,
          bytes: bytes,
          fileExtension: 'json',
          mimeType: MimeType.json,
        );
        if (path == null) {
          _status.value = 'Export cancelled';
          return;
        }
      }

      _status.value = 'Success! $fileName';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Successfully exported ${documents.length} documents!'),
          backgroundColor: Colors.green,
          duration: const Duration(seconds: 5),
        ),
      );
    } catch (e, stack) {
      debugPrint('Export error: $e\n$stack');
      _status.value = 'Error: $e';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Export failed: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      _isLoading.value = false;
    }
  }

  /// Recursively converts Firestore types to JSON-serializable values
  /// Handles: Timestamp, DocumentReference, GeoPoint, nested maps/lists
  dynamic _deepClean(dynamic value) {
    if (value is Timestamp) {
      return value.toDate().toIso8601String();
    }
    if (value is DocumentReference) {
      return value.path;
    }
    if (value is GeoPoint) {
      return {
        'latitude': value.latitude,
        'longitude': value.longitude,
      };
    }
    if (value is List) {
      return value.map(_deepClean).toList();
    }
    if (value is Map) {
      return value.map((k, v) => MapEntry(k.toString(), _deepClean(v)));
    }
    return value;
  }

  @override
  void dispose() {
    _collectionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Export Firestore Collection'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        elevation: 4,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Enter the name of the Firestore collection you want to export as JSON:',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _collectionController,
              decoration: InputDecoration(
                hintText: 'e.g. users, classrooms, studyPrograms',
                prefixIcon: const Icon(
                  Icons.storage,
                ),
              ),
              textInputAction: TextInputAction.go,
              onSubmitted: (_) => _exportCollection(),
            ),
            const SizedBox(height: 32),
            Obx(
              () => ElevatedButton.icon(
                onPressed: _isLoading.value ? null : _exportCollection,
                icon: _isLoading.value
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.download),
                label: Text(
                  _isLoading.value ? 'Exporting...' : 'Export as JSON File',
                  style: const TextStyle(fontSize: 18),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 32),
            Obx(
              () => Text(
                _status.value,
                style: const TextStyle(fontSize: 15, color: Colors.blueGrey),
                textAlign: TextAlign.center,
              ),
            ),
            const Spacer(),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 24),
              child: Text(
                '• All Timestamps → ISO 8601 strings\n'
                '• DocumentReference → full path (e.g. users/abc123)\n'
                '• GeoPoint → {latitude, longitude}\n'
                '• Includes document IDs',
                style: TextStyle(color: Colors.grey, fontSize: 13),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
