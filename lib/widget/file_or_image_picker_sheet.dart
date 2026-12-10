import 'dart:typed_data';
import 'package:material_ui/material_ui.dart';
import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';
import 'package:teraschool/helper/helper.dart';
import 'package:teraschool/service/storage_service.dart';
import 'package:teraschool/utility/constant.dart';
import 'package:universal_platform/universal_platform.dart';

class FileOrImagePickerSheet extends StatelessWidget {
  final Function(XFile file) onImagePicked;
  final Function(Uint8List bytes, String name) onFilePicked;

  const FileOrImagePickerSheet({
    super.key,
    required this.onImagePicked,
    required this.onFilePicked,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      margin: EdgeInsets.all(kSpacing),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(kBorderRadius),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!UniversalPlatform.isWeb)
            ElevatedButton.icon(
              onPressed: () async {
                final img = await StorageService.getImage(
                  source: ImageSource.camera,
                  context: context,
                  disableCrop: true,
                );
                if (img != null) onImagePicked(img);
                Navigator.pop(context);
              },
              icon: const Icon(Icons.camera_alt),
              label: Text(AppHelper.translate('camera').toTitleCase()),
            ),

          if (!UniversalPlatform.isWeb)
            ElevatedButton.icon(
              onPressed: () async {
                final img = await StorageService.getImage(
                  source: ImageSource.gallery,
                  context: context,
                  disableCrop: true,
                );
                if (img != null) onImagePicked(img);
                Navigator.pop(context);
              },
              icon: const Icon(Icons.photo_library),
              label: Text(AppHelper.translate('gallery').toTitleCase()),
            ),

          ElevatedButton.icon(
            onPressed: () async {
              // 1. Gunakan FilePicker.pickFile langsung (tanpa .platform)
              final PlatformFile? file = await FilePicker.pickFile(
                type: FileType.custom,
                allowedExtensions: ['png', 'jpg', 'jpeg', 'svg'],
              );

              if (file != null) {
                // 2. Baca data bytes menggunakan method baru
                final bytes = await file.readAsBytes();

                // 3. Pastikan bytes tidak kosong sebelum memanggil callback
                if (bytes.isNotEmpty) {
                  onFilePicked(bytes, file.name);
                }
              }

              // 4. Cek context.mounted sebelum melakukan pop (Best practice Flutter)
              if (context.mounted) {
                Navigator.pop(context);
              }
            },
            icon: const Icon(Icons.attach_file),
            label: Text(AppHelper.translate('choose_file').toTitleCase()),
          ),

          const SizedBox(height: 16),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(AppHelper.translate('cancel').toTitleCase()),
          ),
        ],
      ),
    );
  }
}
