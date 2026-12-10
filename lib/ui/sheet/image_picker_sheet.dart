import 'package:material_ui/material_ui.dart';
import 'package:remixicon_updated/remixicon_updated.dart';

class ImagePickerSheet extends StatelessWidget {
  final Function()? cameraTap;
  final Function()? galleryTap;
  const ImagePickerSheet({super.key, this.cameraTap, this.galleryTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            IconButton(onPressed: cameraTap, icon: const Icon(Remix.camera_line)),
            IconButton(onPressed: galleryTap, icon: const Icon(Remix.image_line)),
          ],
        ),
      ),
    );
  }
}
