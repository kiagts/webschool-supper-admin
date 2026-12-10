import 'package:dotted_border/dotted_border.dart';
import 'package:material_ui/material_ui.dart';
import 'package:image_picker/image_picker.dart';
import 'package:remixicon_updated/remixicon_updated.dart';
import 'package:teraschool/widget/widget.dart';

import '../utility/color_scheme.dart';

class ImageFieldWidget extends StatelessWidget {
  final Function() onTap;
  final String imageUrl;
  final double? width;
  final double? height;
  final double? borderRadius;
  final XFile? fileImage;
  const ImageFieldWidget({super.key, required this.onTap, required this.imageUrl, this.width, this.height, this.fileImage, this.borderRadius});

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: DottedBorder(
          options: RoundedRectDottedBorderOptions(dashPattern: const [8], strokeWidth: 1, color: primary, radius: Radius.circular(borderRadius ?? 45), padding: const EdgeInsets.all(3)),
          child: Stack(
            children: [
              Container(
                width: width ?? 90,
                height: height ?? 90,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(borderRadius ?? 45),
                  border: Border.all(color: primary, width: 1),
                  color: Colors.blueGrey.shade50,
                ),
                child: const Icon(Remix.camera_line, color: primary),
              ),
              if (fileImage != null)
                ClipRRect(
                  borderRadius: BorderRadius.circular(borderRadius ?? 45),
                  child: SizedBox(
                    width: width ?? 90,
                    height: height ?? 90,
                    child: FutureBuilder(
                      future: fileImage!.readAsBytes(),
                      builder: (context, snapshot) {
                        if (snapshot.hasData && snapshot.data != null) {
                          return Image.memory(snapshot.data!, fit: BoxFit.cover);
                        }
                        return const SizedBox();
                      },
                    ),
                  ),
                ),
              if (fileImage == null && imageUrl != '')
                ClipRRect(
                  borderRadius: BorderRadius.circular(borderRadius ?? 45),
                  child: SizedBox(
                    width: width ?? 90,
                    height: height ?? 90,
                    child: ImageNetworkWidget(imageUrl: imageUrl),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
